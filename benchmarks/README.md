# Benchmark ritual (core module)

The benchmarks in `bench_test.go` pin the fleet-scale query path — the real
341-repo fixture shape — and `benchmarks/baseline.txt` is the comparison
anchor `scripts/bench.sh` judges every run against. The anchor rotted once
already: it was recorded in the M27 era and went stale, so FEATURES.md
claimed ≈150µs for the 341-repo fold while the real figure was ≈107µs
(measured 2026-11-20). This file is the ritual that stops that drift class
from recurring.

## When to run it

- **Before and after any change to `fold.go`, `state.go`, or `v1.go`** — the
  three files the benchmarked query path lives in.
- **Before a release** — the pre-tag sequence in
  `docs/notes/release-runbook.md` points here.

## The commands

```bash
scripts/bench.sh            # compare against benchmarks/baseline.txt (default)
scripts/bench.sh --record   # re-record the baseline — OWNER CALL, see below
scripts/bench.sh --help     # usage
```

Default mode runs the benchmarks sequentially from the repo root
(`GOWORK=off go test -run '^$' -bench . -benchmem -count=6 ./...` — run one
bench script at a time, never two bench runs in parallel), stores the raw
`go test` output under /tmp (the path is printed), and prints:

- a `benchstat` old-vs-new table when `benchstat` is available — found via
  `command -v benchstat`, else fetched on demand with
  `go run golang.org/x/perf/cmd/benchstat@latest` (needs network the first
  time; when neither works you get the plain median table with a note);
- the median table: per benchmark, the baseline median ns/op, the fresh
  median over the six runs, and the delta in percent;
- the verdict via exit code: `0` within threshold, `1` when any benchmark's
  median regressed by more than 15% (the regressed rows are marked and the
  "what next" is printed), `2` for usage or environment errors (missing
  baseline, failed run).

## How to read the output

The median (not the mean) is the comparison statistic: `-count=6` gives six
samples per benchmark and the median absorbs single-run noise. `B/op` and
`allocs/op` are in the raw output for the allocation shape; a regression in
allocs with stable ns/op is still a finding.

Watch the `goos:`/`goarch:`/`pkg:`/`cpu:` header lines: `scripts/bench.sh`
warns when they differ from the baseline, because the numbers underneath
are not comparable across machines — see below.

## The 15% threshold, and why same machine + idle load

Absolute ns/op numbers are only comparable on the same machine, under idle
load. CPU frequency scaling, scheduler contention, and co-tenant load move
the figures by tens of percent — this box regularly carries load ~20+ from
parallel sessions, so a benchmark run taken mid-storm is slow and noisy and
says nothing about the code. That is why the ritual compares against a
committed baseline recorded on the same machine, takes `-count=6` medians,
and tolerates 15% drift before calling it a regression. A >15% median
regression on an idle machine is real until proven otherwise: re-run once
idle first; if it reproduces, fix the regression — re-recording the
baseline to make a regression disappear is not a fix.

## `--record` is an owner policy choice

Re-recording `benchmarks/baseline.txt` moves the anchor every future
comparison is judged against, so it is an owner-gated policy decision — the
TODO_LIST row "Re-record `benchmarks/baseline.txt`" exists precisely to
keep that call with the owner. A contributor never passes `--record` on
their own call: run the default comparison, report the table, and let the
owner decide. When the owner does re-record, the baseline and the
FEATURES.md performance claims are updated TOGETHER — a `--record` that
leaves FEATURES.md quoting the old figure recreates the M27-era drift
(claimed ≈150µs, real ≈107µs) this ritual exists to prevent.
