#!/usr/bin/env bash
# One-command local battery: runs every check, sums failures, never pipes a gated command.
# The repository root is this script's parent directory unless BATTERY_REPO_ROOT
# names it: the flake app (`nix run .#battery`) runs a store copy and passes the
# caller's working tree, so uncommitted edits are what gets judged.
set -uo pipefail

repo_root="${BATTERY_REPO_ROOT:-$(cd "$(dirname "$0")/.." && pwd)}"
if [ ! -f "$repo_root/flake.nix" ]; then
	echo "battery: $repo_root is not the repository root (no flake.nix there)" >&2
	if [ -n "${BATTERY_REPO_ROOT:-}" ]; then
		echo "battery: start nix run .#battery from the repository root" >&2
	fi
	exit 2
fi
cd "$repo_root" || exit 1

passed=0
failed=0
skipped=0

pass() {
	printf 'PASS %s\n' "$1"
	passed=$((passed + 1))
}
fail() {
	printf 'FAIL %s: %s\n' "$1" "$2"
	failed=$((failed + 1))
}
skip() {
	printf 'SKIP %s: %s\n' "$1" "$2"
	skipped=$((skipped + 1))
}

need() { command -v "$1" >/dev/null 2>&1; }

# 1. exit-code probes on a freshly built hub binary
if need go; then
	tmpdir="$(mktemp -d)"
	if (cd hub && GOWORK=off go build -o "$tmpdir/compliance-hub" ./cmd/compliance-hub >/dev/null 2>&1); then
		rc=0
		"$tmpdir/compliance-hub" report --db /nonexistent/x.db >/dev/null 2>&1 || rc=$?
		if [ "$rc" -eq 75 ]; then pass "hub report --db /nonexistent/x.db exits 75"; else fail "hub report --db /nonexistent/x.db exits 75" "got exit $rc"; fi

		help_out="$tmpdir/help.txt"
		rc=0
		"$tmpdir/compliance-hub" --help >"$help_out" 2>&1 || rc=$?
		if [ "$rc" -eq 0 ] && [ -s "$help_out" ] && rg -qi 'usage' "$help_out"; then
			pass "hub --help exits 0 and prints usage"
		else
			fail "hub --help exits 0 and prints usage" "exit $rc, output bytes $(wc -c <"$help_out")"
		fi

		rc=0
		"$tmpdir/compliance-hub" --definitely-not-a-flag >/dev/null 2>&1 || rc=$?
		if [ "$rc" -ne 0 ]; then pass "hub unknown flag exits non-zero"; else fail "hub unknown flag exits non-zero" "exit 0"; fi
	else
		fail "hub build (GOWORK=off go build ./cmd/compliance-hub)" "build failed; run it by hand for the compiler errors"
	fi
	trash "$tmpdir" 2>/dev/null || true
else
	skip "hub exit-code probes" "go not found"
fi

# 2. branded-ID gate (brandid-lint BD003, both modules) via buildflow's single-step filter
if need buildflow; then
	rc=0
	buildflow --step brandid-lint --no-tui --progress plain --color never --no-summary >/tmp/battery-brandid.log 2>&1 || rc=$?
	if [ "$rc" -eq 0 ]; then
		pass "brandid-lint BD003 (buildflow --step brandid-lint)"
	else
		fail "brandid-lint BD003 (buildflow --step brandid-lint)" "exit $rc; log: /tmp/battery-brandid.log"
	fi
else
	skip "brandid-lint BD003" "buildflow not on PATH"
fi

# 3. stack drift: every direct larsartmann require in either go.mod needs a Chosen foundation row
stack_errors=0
if [ -f STACK.md ]; then
	choices="$(awk '/^## Chosen foundation/{f=1;next} /^## /{f=0} f && /^\|/{print}' STACK.md | awk -F'|' 'NR>2{print $3}')"
	for mod in go.mod hub/go.mod; do
		while IFS= read -r line; do
			path="$(printf '%s\n' "$line" | awk '{print $1}')"
			ver="$(printf '%s\n' "$line" | awk '{print $2}')"
			name="${path#github.com/larsartmann/}"
			base="${name%%/*}"
			base="${base%%@*}"
			[ "$path" = "github.com/larsartmann/go-compliance" ] && continue
			if ! printf '%s\n' "$choices" | rg -q -- "${base}([ /\`(]|$)"; then
				printf 'FAIL stack-drift: %s (%s) has no row in STACK.md Chosen foundation\n' "$name" "$mod"
				stack_errors=$((stack_errors + 1))
				continue
			fi
			row="$(printf '%s\n' "$choices" | rg -- "${base}([ /\`(]|$)" || true)"
			stated="$(printf '%s\n' "$row" | rg -o 'v[0-9]+\.[0-9]+\.[0-9]+' || true)"
			for sv in $stated; do
				if [ "$sv" != "$ver" ]; then
					printf 'FAIL stack-drift: %s pinned %s in %s, STACK.md row says %s\n' "$name" "$ver" "$mod" "$sv"
					stack_errors=$((stack_errors + 1))
				fi
			done
		done < <(awk '/^require \(/{f=1;next} f && /^\)/{f=0} f && /larsartmann\// && !/\/\/ indirect/{print}' "$mod")
	done
	if [ "$stack_errors" -eq 0 ]; then pass "stack-drift (STACK.md vs go.mod + hub/go.mod)"; else fail "stack-drift (STACK.md vs go.mod + hub/go.mod)" "$stack_errors finding(s)"; fi
else
	skip "stack-drift" "STACK.md missing"
fi

# 4. shell syntax + shellcheck over scripts/*.sh
sh_syntax=0
for f in scripts/*.sh; do
	rc=0
	bash -n "$f" >/dev/null 2>&1 || rc=$?
	if [ "$rc" -ne 0 ]; then
		printf 'FAIL shell-syntax: %s (bash -n exit %s)\n' "$f" "$rc"
		sh_syntax=$((sh_syntax + 1))
	fi
done
if [ "$sh_syntax" -eq 0 ]; then pass "bash -n scripts/*.sh"; else fail "bash -n scripts/*.sh" "$sh_syntax file(s)"; fi

if need shellcheck; then
	rc=0
	shellcheck scripts/*.sh >/tmp/battery-shellcheck.log 2>&1 || rc=$?
	if [ "$rc" -eq 0 ]; then pass "shellcheck scripts/*.sh"; else fail "shellcheck scripts/*.sh" "exit $rc; log: /tmp/battery-shellcheck.log"; fi
else
	skip "shellcheck scripts/*.sh" "shellcheck not on PATH"
fi

# 5. bash -n + dprint check on the whole repo
rc=0
find . -name .git -prune -o -name node_modules -prune -o -name '*.sh' -type f -print0 | xargs -0 -r bash -n >/dev/null 2>&1 || rc=$?
if [ "$rc" -eq 0 ]; then pass "bash -n all *.sh in repo"; else fail "bash -n all *.sh in repo" "exit $rc"; fi

if need dprint; then
	rc=0
	dprint check >/tmp/battery-dprint.log 2>&1 || rc=$?
	if [ "$rc" -eq 0 ]; then pass "dprint check"; else fail "dprint check" "exit $rc; log: /tmp/battery-dprint.log"; fi
else
	skip "dprint check" "dprint not on PATH"
fi

printf 'battery: %d passed, %d failed (%d skipped)\n' "$passed" "$failed" "$skipped"
[ "$failed" -eq 0 ]
