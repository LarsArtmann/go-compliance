#!/usr/bin/env bash
# check-citations.sh — mechanical verification of file:line citations in the
# library-utilization reports (docs/review/libs/*.md) and, by default, the
# top-level status and guide documents (docs/status/*.md, docs/guides/*.md;
# docs/status/archived/ is frozen history and stays out of scope).
#
# What it does: extracts every `file.ext:LINE` / `file.ext:LINE-LINE`
# citation and checks it against the repository tree. A citation whose file
# resolves in this repo must have its cited line(s) inside the file's
# current bounds — the exact drift class the 2026-11 Wave refactors
# (file splits, handler extraction, package moves) produce.
#
# Resolution rules:
#   - `path/with/slashes.go:12` must exist at that repo-relative path
#     (a path citation that vanished is stale by definition).
#   - bare `file.go:12` resolves against every in-repo file with that
#     basename; the citation passes if ANY match still covers the range
#     (prose usually names just the basename).
#   - a `*.go` citation with NO in-repo match is a library-side cite and
#     is verified in the ONE library it names: a citation prefixed with
#     `<lib>/` against that lib; a bare `file.go` (or one with a `vX.Y.Z/`
#     prefix) against the report's own library from its filename, so a
#     report never borrows a same-basename file from another required
#     library. docs/status and docs/guides have no own library and cannot
#     attribute a bare basename. The checkout is /home/lars/projects/<name>,
#     counted as a sibling only when a git-tracked go.mod there declares a
#     module path containing `/larsartmann/<name>` (case-insensitive),
#     and only files that are git-tracked there count (bare `file.go` by
#     basename; `<pkg>/file.go` only against a path equal to it / ending
#     in it, after dropping a leading `<name>/` or `vX.Y.Z/`). Found with
#     >= LINE lines => EXTERNAL-VERIFIED (listed under its own heading).
#     Checkout exists but the file is absent or the line is out of range
#     => STALE; the hint also names same-basename files in other
#     libraries' checkouts, the likely shadow.
#   - with no library to attribute the citation to, or with no sibling
#     checkout (or for non-Go files) the citation is reported as presumed
#     LIBRARY-side cite; info only, never a failure.
#
# Usage:  scripts/check-citations.sh [report.md ...]   (default: all reports)
# Output: TSV lines  <status>\t<doc>\t<citation>\t<detail>
# Exit:   0 = no stale citations, 1 = stale found, 2 = usage error.
#
# Accepted drift: docs/review/libs/.citations-baseline lists citations whose
# in-range drift is adjudicated (file splits moved the code, or the basename
# is shadowed by an unrelated in-repo file). Entries: <doc>\t<citation>\t<note>.
# Baselined citations print ACCEPTED and never fail — the ratchet only
# litigates NEW drift, like the art-dupl baseline in this repo.
set -euo pipefail

root="$(git rev-parse --show-toplevel)"
cd "$root"

baseline_file="docs/review/libs/.citations-baseline"
declare -A ACCEPTED
if [ -f "$baseline_file" ]; then
	while IFS=$'\t' read -r bdoc bcite _; do
		[ -z "${bdoc:-}" ] && continue
		case "$bdoc" in \#*) continue ;; esac
		ACCEPTED["$bdoc|$bcite"]=1
	done <"$baseline_file"
fi

if [ $# -gt 0 ]; then
	targets=("$@")
else
	targets=()
	for g in docs/review/libs/*.md docs/status/*.md docs/guides/*.md; do
		if [ -f "$g" ]; then
			targets+=("$g")
		fi
	done
	if [ ${#targets[@]} -eq 0 ]; then
		echo "no reports found under docs/review/libs, docs/status or docs/guides" >&2
		exit 2
	fi
fi

# Library names this repo requires (github.com/larsartmann/<name> in go.mod
# and hub/go.mod): the candidate sibling checkouts. A citation is only
# ever verified in the one library it names (see check_one); the full
# list also feeds the stale hints that name same-basename shadows.
sibling_root="/home/lars/projects"
MODULE_LIBS=""
extract_all() { # $1=regex $2..=files -> matches on stdout
	local re="$1"
	shift
	if command -v rg >/dev/null 2>&1; then
		rg -o -N --no-filename "$re" "$@" || true
	else
		grep -ohE "$re" "$@" || true
	fi
}
# (case-insensitive: some go.mod lines spell the owner `LarsArtmann`)
for m in $(extract_all 'github\.com/[Ll]ars[Aa]rtmann/[A-Za-z0-9_.-]+' go.mod hub/go.mod | sort -u); do
	MODULE_LIBS="$MODULE_LIBS${MODULE_LIBS:+ }$(printf '%s' "${m#*/*/}" | tr '[:upper:]' '[:lower:]')"
done

# Membership in the required libraries, either as the module itself or as
# the checkout a nested module (cmdguard/v5, go-output/d2) belongs to.
is_module_lib() { # $1=library name -> 0 when <name> is a required library
	local m
	# shellcheck disable=SC2048  # MODULE_LIBS is a deliberate word list
	for m in ${MODULE_LIBS}; do
		if [ "$1" = "$m" ] || [ "$1" = "${m%%/*}" ]; then
			return 0
		fi
	done
	return 1
}

CITE_RE='[A-Za-z0-9_][A-Za-z0-9_./-]*\.(go|templ|md|yml|yaml|json|nix|sh|sql|css|ts|js):[0-9]+(-[0-9]+)?'

# Citation extractor: ripgrep preferred, grep -ERE fallback — the gate
# must survive runner-image drift. The regex is ERE-compatible by design
# and both tools emit -o matches identically for it.
extract_cites() { # $1=regex $2=file -> matches on stdout
	if command -v rg >/dev/null 2>&1; then
		rg -o "$1" "$2"
	else
		grep -oE "$1" "$2"
	fi
}

# Sibling checkouts: EXT_PRESENT[name]=1 when /home/lars/projects/<name> is
# a guarded checkout of that library; EXT_BY_BASENAME[basename] holds
# "<name>\t<path>" rows of its git-tracked Go files. Loaded lazily, once
# per library.
declare -A EXT_PRESENT EXT_LOADED EXT_BY_BASENAME
# The directory name alone is not proof of the library: an unrelated
# project may sit at /home/lars/projects/<name>, and verifying citations
# against it would launder foreign files into the library's report. One
# git-tracked go.mod there must declare a module path containing
# /larsartmann/<name> (case-insensitive; multi-module repos have several
# go.mod files, any one qualifies).
ext_module_ok() { # $1=library name -> 0 when the checkout declares its module
	local name="$1" m
	while IFS= read -r m; do
		if grep -iqE "^[[:space:]]*module[[:space:]]+[^[:space:]]*/larsartmann/$name" "$sibling_root/$name/$m" 2>/dev/null; then
			return 0
		fi
	done < <(git -C "$sibling_root/$name" ls-files -- go.mod '*go.mod' 2>/dev/null || true)
	return 1
}
ext_load() { # $1=library name -> 0 if the guarded sibling checkout exists
	local name="$1" dir="$sibling_root/$1" p b
	if [ -z "${EXT_LOADED[$name]:-}" ]; then
		EXT_LOADED[$name]=1
		if [ -d "$dir" ] && [ -e "$dir/.git" ] && ext_module_ok "$name"; then
			EXT_PRESENT[$name]=1
			while IFS= read -r p; do
				b="${p##*/}"
				EXT_BY_BASENAME[$b]="${EXT_BY_BASENAME[$b]:-}$name"$'\t'"$p"$'\n'
			done < <(git -C "$dir" ls-files -- '*.go' 2>/dev/null || true)
		fi
	fi
	[ -n "${EXT_PRESENT[$name]:-}" ]
}

declare -A BY_BASENAME
while IFS= read -r f; do
	b="${f##*/}"
	BY_BASENAME[$b]="${BY_BASENAME[$b]:-}$f"$'\n'
done < <(git ls-files)

# External lookup in one sibling checkout: "<name>/<path> (N lines)" when a
# git-tracked Go file covers the cited range; exit 1 = no such file there,
# exit 2 = file there but out of range. A slashed citation
# prefers paths ending in that suffix; otherwise every basename match counts.
ext_find() { # $1=library $2=file $3=start $4=end
	local name="$1" file="$2" start="$3" end="$4"
	local lib path lines h stem="$file"
	local -a sfx=() bas=()
	# `<pkg>/file.go` paths are written three ways in the reports: as the
	# checkout-relative path, prefixed with the library (`go-output/x.go`) or
	# with a version (`v0.12.0/x.go`); strip those prefixes for matching.
	if [[ "$stem" == "$name/"* || "$stem" == v[0-9]*/* ]]; then
		stem="${stem#*/}"
	fi
	while IFS=$'\t' read -r lib path; do
		[ "$lib" = "$name" ] || continue
		[ -f "$sibling_root/$name/$path" ] || continue
		lines=$(wc -l <"$sibling_root/$name/$path")
		if [[ "$file" == */* && ("$path" == "$stem" || "$path" == *"/$stem") ]]; then
			sfx+=("$name/$path:$lines")
		else
			bas+=("$name/$path:$lines")
		fi
	done <<<"${EXT_BY_BASENAME[${file##*/}]:-}"
	local -a hit=()
	if [ ${#sfx[@]} -gt 0 ]; then
		hit=("${sfx[@]}")
	elif [[ "$file" == */* ]]; then
		return 1 # `<pkg>/file.go` names a path; a bare basename elsewhere is another file
	else
		hit=("${bas[@]}")
	fi
	for h in "${hit[@]}"; do
		lines="${h##*:}"
		if [ "$start" -le "$lines" ] && [ "$end" -le "$lines" ]; then
			printf '%s (%s lines)' "${h%:*}" "$lines"
			return 0
		fi
	done
	if [ ${#sfx[@]} -gt 0 ] || [ ${#bas[@]} -gt 0 ]; then
		return 2 # file exists in this checkout but is shorter than cited
	fi
	return 1
}

# Diagnostic for a stale external: "<name>/<path>:<lines>" for every basename
# match across the sibling checkouts, so a same-basename shadow in another
# library is visible to the reader (empty when the file is absent there).
ext_hint() { # $1=file basename $2=library the cite was checked against
	local name path out=""
	# A cite is only verified in its own library, but the reader still
	# needs to see where else the basename lives; load every known
	# sibling so other libraries' rows show up.
	# shellcheck disable=SC2048  # MODULE_LIBS is a deliberate word list
	for name in $2 ${MODULE_LIBS}; do
		ext_load "$name" >/dev/null 2>&1 || true
	done
	while IFS=$'\t' read -r name path; do
		[ -f "$sibling_root/$name/$path" ] || continue
		out="$out $name/$path:$(wc -l <"$sibling_root/$name/$path")"
	done <<<"${EXT_BY_BASENAME[$1]:-}"
	printf '%s' "${out:- (no basename match in sibling checkouts)}"
}

stale=0
checked=0
external=0
ext_verified=0
ext_verified_lines=""
ok=0
accepted=0

check_one() { # $1=doc $2=citation
	local doc="$1" cite="$2" file part start end
	file="${cite%%:*}"
	part="${cite#*:}"
	start="${part%%-*}"
	if [[ "$part" == *-* ]]; then end="${part#*-}"; else end="$start"; fi

	local -a candidates=()
	if [[ "$file" == */* ]]; then
		[ -f "$file" ] && candidates=("$file")
	else
		while IFS= read -r m; do
			[ -n "$m" ] && candidates+=("$m")
		done <<<"${BY_BASENAME[$file]:-}"
	fi

	if [ ${#candidates[@]} -eq 0 ]; then
		local found="" present=0 target="" own_lib="" prefix="" rc=0
		if [[ "$file" == *.go ]]; then
			# A library-utilization report owns its library; status and
			# guide docs have none, so a bare basename there cannot be
			# attributed to any checkout at all.
			case "$doc" in
			docs/review/libs/*.md)
				own_lib="${doc##*/}"
				own_lib="${own_lib%.md}"
				;;
			esac
			if [[ "$file" == */* ]]; then
				prefix="${file%%/*}"
			fi
			# A cite may only be verified in the library it names: a path
			# prefix naming a required library (or this report's own) pins
			# that checkout; a bare basename is checked against the report's
			# own library only, never against every required library that
			# happens to have a file with the same name.
			if [ -n "$prefix" ] && { [ "$prefix" = "$own_lib" ] || is_module_lib "$prefix"; }; then
				target="$prefix"
			elif [ -n "$own_lib" ]; then
				target="$own_lib"
			fi
			if [ -n "$target" ] && ext_load "$target"; then
				present=1
				found="$(ext_find "$target" "$file" "$start" "$end")" || rc=$?
				[ "$rc" -eq 0 ] || found=""
			fi
		fi
		if [ -n "$found" ]; then
			ext_verified_lines+="$(printf 'EXTERNAL-VERIFIED\t%s\t%s\t%s' "$doc" "$cite" "$found")"$'\n'
			ext_verified=$((ext_verified + 1))
			return
		fi
		if [ "$present" -eq 1 ]; then
			printf 'STALE\t%s\t%s\tno in-repo file; library-side cite absent or out of range in sibling checkout: %s\n' \
				"$doc" "$cite" "$(ext_hint "$file" "$target")"
			stale=$((stale + 1))
			checked=$((checked + 1))
			return
		fi
		printf 'EXTERNAL\t%s\t%s\tno in-repo file; presumed library-side cite\n' "$doc" "$cite"
		external=$((external + 1))
		return
	fi

	if [ -n "${ACCEPTED[$doc | $cite]:-}" ]; then
		printf 'ACCEPTED\t%s\t%s\tbaseline entry (adjudicated drift)\n' "$doc" "$cite"
		accepted=$((accepted + 1))
		return
	fi

	local best="" c lines
	for c in "${candidates[@]}"; do
		lines=$(wc -l <"$c")
		if [ "$start" -le "$lines" ] && [ "$end" -le "$lines" ]; then
			best="$c ($lines lines)"
			break
		fi
	done
	if [ -n "$best" ]; then
		ok=$((ok + 1))
	else
		printf 'STALE\t%s\t%s\tresolved candidates out of range: %s\n' \
			"$doc" "$cite" "$(printf '%s ' "${candidates[@]}")"
		stale=$((stale + 1))
	fi
	checked=$((checked + 1))
}

for doc in "${targets[@]}"; do
	[ -f "$doc" ] || {
		echo "no such report: $doc" >&2
		exit 2
	}
	while IFS= read -r cite; do
		[ -n "$cite" ] && check_one "$doc" "$cite"
	done < <(extract_cites "$CITE_RE" "$doc" | sort -u)
done

if [ "$ext_verified" -gt 0 ]; then
	echo "# verified-external: library-side citations confirmed in sibling checkouts ($ext_verified)"
	printf '%s' "$ext_verified_lines"
fi

echo "--"
echo "checked=$checked ok=$ok stale=$stale accepted=$accepted external-verified=$ext_verified external(presumed lib-side)=$external"
[ "$stale" -eq 0 ]
