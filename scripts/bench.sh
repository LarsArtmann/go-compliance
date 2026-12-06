#!/usr/bin/env bash
# bench.sh — the local benchmark ritual for the core module (ritual and
# policy: benchmarks/README.md). Runs the core benchmarks sequentially
# (GOWORK=off go test -run '^$' -bench . -benchmem -count=6 ./... from the
# repo root), stores the raw output under /tmp, and compares the median
# ns/op per benchmark against benchmarks/baseline.txt. Default mode exits 1
# when a benchmark regressed by more than 15%; --record rewrites the
# baseline (an owner-gated policy choice — the FEATURES.md performance
# claims and the baseline are re-recorded together); --help prints usage.
# Exit codes: 0 = within threshold, 1 = regression, 2 = usage/environment error.
set -euo pipefail

cd "$(dirname "$0")/.." || exit 2

usage() {
	cat <<'EOF'
scripts/bench.sh — local benchmark ritual for the core module

Usage:
  scripts/bench.sh            Compare median ns/op against benchmarks/baseline.txt;
                              exit 1 when a benchmark regressed by more than 15%.
  scripts/bench.sh --record   Re-record benchmarks/baseline.txt from a fresh run.
                              Owner-gated policy choice — see benchmarks/README.md;
                              FEATURES.md performance claims move together with it.
  scripts/bench.sh --help     This text.

Every run stores its raw go test output under /tmp (the path is printed).
Run benchmarks sequentially: one scripts/bench.sh at a time, idle machine if possible.
EOF
}

mode="compare"
case "${1:-}" in
"") ;;
--record) mode="record" ;;
--help | -h)
	usage
	exit 0
	;;
*)
	usage >&2
	echo "bench.sh: unknown argument '$1'" >&2
	exit 2
	;;
esac

if ! command -v go >/dev/null 2>&1; then
	echo "bench.sh: go not found on PATH" >&2
	exit 2
fi

baseline="benchmarks/baseline.txt"
if [ "$mode" = "compare" ] && [ ! -f "$baseline" ]; then
	echo "bench.sh: missing $baseline — nothing to compare against" >&2
	exit 2
fi

raw="/tmp/bench-go-compliance-$(date +%Y%m%d-%H%M%S).txt"
echo "Running core benchmarks sequentially (count=6, -benchmem); under load this takes minutes..."
if ! GOWORK=off go test -run '^$' -bench . -benchmem -count=6 ./... >"$raw" 2>&1; then
	echo "bench.sh: benchmark run FAILED — raw output kept at $raw" >&2
	tail -n 20 "$raw" >&2
	exit 2
fi
echo "Raw output stored at $raw"

IFS='' read -r -d '' median_awk <<'AWKPROG' || true
/^Benchmark/ {
	ns = ""
	for (i = 2; i <= NF; i++) {
		if ($i == "ns/op") { ns = $(i - 1); break }
	}
	if (ns != "") { vals[$1] = vals[$1] " " ns }
}
END {
	for (b in vals) {
		m = split(vals[b], a, " ")
		for (i = 2; i <= m; i++) {
			v = a[i]
			for (j = i - 1; j >= 1 && a[j] > v; j--) a[j + 1] = a[j]
			a[j + 1] = v
		}
		med = (m % 2) ? a[(m + 1) / 2] : (a[m / 2] + a[m / 2 + 1]) / 2
		printf "%s\t%.1f\n", b, med
	}
}
AWKPROG

if [ "$mode" = "record" ]; then
	staged="/tmp/bench-go-compliance-baseline.$$.txt"
	grep -E '^(goos|goarch|pkg|cpu|Benchmark)' "$raw" >"$staged" || true
	if [ ! -s "$staged" ]; then
		echo "bench.sh: no benchmark lines in the fresh run — leaving $baseline untouched (raw: $raw)" >&2
		exit 2
	fi
	mv "$staged" "$baseline"
	echo "Recorded fresh baseline in $baseline:"
	awk "$median_awk" "$baseline" | sort | awk -F '\t' 'BEGIN { printf "%-42s %12s\n", "benchmark", "median ns/op" } { printf "%-42s %12s\n", $1, $2 }'
	echo ""
	echo "REMINDER: benchmarks/baseline.txt and the FEATURES.md performance claims are re-recorded TOGETHER — update the FEATURES.md figure to quote this run now. Re-recording is an owner-gated policy choice (TODO_LIST row \"Re-record benchmarks/baseline.txt\"); contributors run the default comparison instead of --record."
	exit 0
fi

base_med="/tmp/bench-go-compliance-medians-baseline.$$.txt"
fresh_med="/tmp/bench-go-compliance-medians-fresh.$$.txt"
awk "$median_awk" "$baseline" | sort >"$base_med"
awk "$median_awk" "$raw" | sort >"$fresh_med"
if [ ! -s "$base_med" ]; then
	echo "bench.sh: no benchmark lines parsed from $baseline — malformed baseline? (raw: $raw)" >&2
	exit 2
fi
if [ ! -s "$fresh_med" ]; then
	echo "bench.sh: no benchmark lines parsed from the fresh run — see $raw" >&2
	exit 2
fi

if ! diff -bq <(grep -E '^(goos|goarch|pkg|cpu)' "$baseline" || true) <(grep -E '^(goos|goarch|pkg|cpu)' "$raw" || true) >/dev/null 2>&1; then
	echo "WARNING: machine/package header differs from the baseline — absolute ns/op numbers are only comparable on the machine that recorded the baseline:"
	echo "--- baseline"
	grep -E '^(goos|goarch|pkg|cpu)' "$baseline" || true
	echo "--- fresh"
	grep -E '^(goos|goarch|pkg|cpu)' "$raw" || true
fi

benchstat_done=0
if command -v benchstat >/dev/null 2>&1; then
	echo ""
	echo "benchstat comparison (old = $baseline, new = $raw):"
	if benchstat "$baseline" "$raw"; then benchstat_done=1; fi
else
	echo ""
	echo "benchstat not on PATH; trying 'GOWORK=off go run golang.org/x/perf/cmd/benchstat@latest' (first fetch needs network)..."
	if command -v timeout >/dev/null 2>&1; then
		if GOWORK=off timeout 300 go run golang.org/x/perf/cmd/benchstat@latest "$baseline" "$raw"; then benchstat_done=1; fi
	else
		if GOWORK=off go run golang.org/x/perf/cmd/benchstat@latest "$baseline" "$raw"; then benchstat_done=1; fi
	fi
fi
if [ "$benchstat_done" -eq 0 ]; then
	echo ""
	echo "benchstat comparison unavailable (not installed and the module fetch failed — network likely blocked); using the plain median table below only."
fi

IFS='' read -r -d '' merge_awk <<'AWKPROG' || true
BEGIN {
	FS = "\t"
	printf "%-42s %12s %12s %9s  %s\n", "benchmark", "base ns/op", "fresh ns/op", "delta", "verdict"
}
NR == FNR {
	base[$1] = $2
	next
}
{
	fresh = $2
	if ($1 in base) {
		delta = (fresh - base[$1]) / base[$1] * 100
		if (delta > 15) {
			printf "%-42s %12.1f %12.1f %+8.1f%%  %s\n", $1, base[$1], fresh, delta, "REGRESSED"
			names = names "  " $1 "\n"
			reg = 1
		} else {
			printf "%-42s %12.1f %12.1f %+8.1f%%  %s\n", $1, base[$1], fresh, delta, "ok"
		}
	} else {
		printf "%-42s %12s %12.1f %9s  %s\n", $1, "-", fresh, "-", "no baseline entry (new benchmark)"
	}
	seen[$1] = 1
}
END {
	for (b in base) {
		if (!(b in seen)) {
			printf "%-42s %12.1f %12s %9s  %s\n", b, base[b], "-", "-", "missing from fresh run (skipped or failed)"
		}
	}
	print ""
	if (reg) {
		print "REGRESSION: these benchmarks regressed their baseline median by more than 15%:"
		printf "%s", names
		print ""
		print "Next: re-run scripts/bench.sh on an idle machine — load skews ns/op hard, and the"
		print "numbers are only comparable on the machine that recorded the baseline (see"
		print "benchmarks/README.md). If it still reproduces idle, fix the regression; re-recording"
		print "the baseline with --record is an owner-gated call and must move together with the"
		print "FEATURES.md performance claims."
		exit 1
	}
	print "OK: no benchmark regressed its baseline median by more than 15%."
}
AWKPROG

regressed=0
awk "$merge_awk" "$base_med" "$fresh_med" || regressed=1
exit "$regressed"
