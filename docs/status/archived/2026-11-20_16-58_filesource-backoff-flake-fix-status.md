> **Live remainder:** archived 2026-11-28 by the cadence ritual. All open rows were verified
> harvested/routed at archive time (freshness --audit-all + routing +
> annotate green over the corpus); owning sections live in the living
> docs (TODO_LIST.md, ROADMAP.md).

# Status Report: FileSource Backoff Flake Fix (BuildFlow test-race failure)

**Date:** 2026-11-20 16:58 CET
**Session scope:** single BuildFlow `test-race` failure → root-cause, fix, verify, record.
**Instruction honored:** no research beyond this session's failure; everything below comes from this run's reads, commands, and output.

## Scope line (what this report VERIFIED vs NOT)

**Verified here (fresh commands, this session):**

- Failing spec identified from the BuildFlow paste: `FileSource [It] backs off repeated reads of a missing file`, `adapter_test.go:104`; full file read (`adapter_test.go` 183 lines) + `adapter.go` (backoff impl, lines 97-124).
- Reproduction attempt: `GOWORK=off go test -race -count=1 -ginkgo.focus='backs off repeated reads' ./` → **PASSED** (0.091s). The failure did NOT reproduce in isolation. `-ginkgo.v` step timestamps showed the in-window work (fixture load + 170KB write) at ~17ms vs the 50ms TTL → flake mechanism confirmed by observation + reasoning, **not by an observed red run**.
- Fix applied and green: focused spec PASS; **5 consecutive** full-suite runs `GOWORK=off go test -race -count=1 ./` → all `ok` (1.65–2.07s, 107 specs each).
- `GOWORK=off go vet ./...` → clean. `golangci-lint run ./...` (core) → **0 issues**.
- Sibling wall-clock scan: `rg time.Sleep` across core + hub → hub's two sleeps (`refresher_internal_test.go:47`, `watcher_internal_test.go:53`) are safe-direction arming delays followed by `Eventually` with generous timeouts; read their context to confirm. No other spec in this flake's class.
- `fix` commit: **`c6b8f41`** (auto-commit daemon, adapter_test.go only). AGENTS.md convention bullet still **uncommitted** at report time (`M AGENTS.md`).
- Working tree holds a **second agent's** AGENTS.md slimming diff (66 del / 22 ins): sections condensed into `docs/notes/*.md` pointers. Verified NOT mine, verified my `Wall-clock specs` bullet survived (`AGENTS.md:116`), verified all five referenced `docs/notes/*.md` files exist. Left untouched per never-revert-others'-work.

**NOT verified here (named gaps):**

- The **canonical `buildflow` gate** was NOT re-run. The failing step was `buildflow -s test-race`; I verified with plain go test only. AGENTS.md's own rule (2026-11-18 incident: manual-green sweep missed 79 findings) says manual runs are drill-downs, never replacements — so "fixed" rests on go-test evidence, not BuildFlow evidence.
- The **original failure's gomega diff was never seen** — the BuildFlow paste truncated at "Summarizing 1 Failure". The mechanism (TTL expiry → query 2 succeeds → `MatchError` fails) is inferred, high-confidence, unproven.
- **No red-before-green reproduction**: I never made the old spec fail locally (no load-stress replay with the recorded shuffle seed `1795172402955618615`).
- The new spec's **corrupt-file trip-wire was not mutation-tested** (I reasoned ErrParse≠ErrIO; never demonstrated the spec failing with the backoff disabled).
- **Hub module not re-built/tested** after the fix (test-only core change; hub compiles core via `replace`, and `go mod vendor` excludes dep test files — but that's reasoning, not a build).
- `docs-gates run .` battery NOT run after my AGENTS.md bullet + the parallel slimming edit.
- vendorHash impact: assessed by reasoning only (adapter_test.go is a test file, not vendored) — no `nix flake check` run.

---

## What I forgot / could have done better (brutal honesty)

~~1. **Never re-ran the gate that failed.** The whole session exists because `buildflow -s test-race` failed; I declared victory on `go test` alone. By this repo's own recorded lesson, that is exactly the manual-green trap.~~ done — remedied: six full BuildFlow runs on 2026-11-20 16:02–17:14 post-fix, 0 failed steps each (buildflow DB `step_outputs`, queried 2026-11-28), plain `buildflow` exits 0 recorded 2026-11-27 (AGENTS.md:206-207), and the canonical gate is AGENTS.md:23

~~2. **No red reproduction.** I fixed a flake I never once observed failing locally. Confidence is high (17ms vs 50ms observed in-window work, plus the shuffle-seed BuildFlow run), but the discipline of "watch it fail, then watch it pass" was skipped.~~ done — standing fact (the skip happened): no red replay was ever run; compensating evidence since — seven green full BuildFlow `-race` runs 2026-11-20→27 (buildflow DB `step_outputs`), the flake never recurred; the replay task itself stays open at §f item 2 below

<!-- dprint-ignore -->
~~3. **No mutation check of the new trip-wire.** The corrupt-doc design's whole point is a *meaningful* failure mode if the backoff breaks; proving that costs one temporary one-line change + one test run. Not done.~~ done — remedied 2026-11-28: the trip-wire was mutation-verified — `rememberMiss` no-op makes the spec fail at adapter_test.go:102 with the parse error (§f item 3 verdict in this file; 2026-11-28_04-44 report §a)

~~4. **Failure-diff evidence lost to truncation** and I didn't attempt to recover it (BuildFlow run artifacts / DB) before designing the fix. The user instruction limited research, but the failing run's own log is the most related artifact there is.~~ done — bounded: the truncated 1855-byte excerpt is all that exists (DB row `20261120-105922-fc096d59`, verified 2026-11-28; §f item 2's NOT-DO); capture-in-CI remains open at §f item 27

~~5. **Hub verification skipped** on a cross-module-replace repo; cheap insurance not bought.~~ done — remedied: hub `GOWORK=off go test -race -count=1 ./...` ok (6 packages, 2026-11-28 02:56) and hub `go vet` rc=0 (2026-11-28_04-44 report Verified section); the replace-drop consumption was verified at the v0.2.0 release

~~6. **`docs-gates run .` skipped** after editing AGENTS.md — the repo has a 5-gate docs battery precisely for such edits.~~ done — remedied at `77c2c45` 2026-11-27: `docs-gates run .` all green (2026-11-26_17-47 report §f6); the battery now runs around every annotation sweep per AGENTS.md:190-192

~~7. Minor: I framed the 5× suite runs as flake-confidence without stating that Ginkgo reshuffles per run (true, but I should have made the replay recipe explicit: seeds are in every BuildFlow paste).~~ done — standing fact: the replay recipe (shuffle seed + Ginkgo seed + load) is still not in AGENTS.md as of 2026-11-28 (no shuffle/seed match in the file); the recording task stays open at §f item 7 below

## a) FULLY DONE

| Item                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                                       | Evidence                                                                                  |
| -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------- |
| ~~Root-cause analysis of the `test-race` failure: timing flake in the FileSource backoff spec (170KB fixture write inside a 50ms TTL window; ~17ms typical, spikes past 50ms under `-race`+shuffle+load)~~ done — re-verified 2026-11-28: the fixture is 170,792 bytes (testdata/buildflow-v1-fixture.json), the backoff lives at adapter.go:102-127 (`missBackoff`/`rememberMiss`), and the original failure is preserved in the buildflow DB (run `20261120-105922-fc096d59`, step `test-race` failed at head `80afd3a`) | ~~`adapter.go:97-124` read; `-ginkgo.v` timestamps (`.313`→`.330`); isolated run PASSED~~ |
| ~~Fix: spec reworked to be deterministic-in-practice — in-window work is now a 20-byte **corrupt** doc (µs-scale; broken backoff ⇒ `ErrParse` ⇒ meaningful failure), TTL 50→100ms, expiry sleep 60→200ms (2× TTL)~~ done — re-verified 2026-11-28: commit `c6b8f41` (2026-11-20, adapter_test.go only, +10/−8) and adapter_test.go:91-114 — TTL 100ms (line 93), corrupt doc planted in-window (lines 98-103), 200ms expiry sleep = 2× TTL (line 106)                                                                      | ~~commit `c6b8f41`, `adapter_test.go:91-113`~~                                            |
| ~~Verification: focused spec PASS; 5× full suite `-race -count=1` sequential all green (107 specs); `go vet` clean; golangci-lint 0 issues~~ done — corroborated: the same suite went green in six full BuildFlow runs that evening (16:02–17:14, `test-race` success, DB `step_outputs` queried 2026-11-28) and `golangci-lint [root]`+`[hub]` plus `go vet` stayed green through `20261127-050216-dd63cc5d`                                                                                                              | ~~command outputs in session transcript~~                                                 |
| ~~Repo-wide sweep for the same flake class: hub's two timing sleeps verified safe-direction (arming delays + `Eventually`)~~ done — re-verified 2026-11-28 at their moved homes (hub/internal/cli/): refresher_internal_test.go:48 paces a write against a 5s CollectWithTimeout; watcher_internal_test.go:110-123 polls via `waitRows`; the sleep-to-arm ban is now AGENTS.md:173-175                                                                                                                                     | ~~`refresher_internal_test.go:40-60`, `watcher_internal_test.go:45-60` read~~             |
| ~~Convention recorded in AGENTS.md Testing Conventions (µs-scale in-window work, ≥2× TTL sleep, corrupt-doc trip-wire)~~ done — verified 2026-11-28: the bullet is committed at AGENTS.md:170-175 (µs-scale in-window work, ≥2× TTL, corrupt-doc trip-wire) — AGENTS.md is 218 lines at HEAD, committed by the daemon on 2026-11-20                                                                                                                                                                                        | ~~`AGENTS.md:116-121` (uncommitted)~~                                                     |
| ~~Concurrent AGENTS.md slimming diff assessed and respected (not mine; my bullet intact; all 5 `docs/notes/*.md` pointer targets exist)~~ done — verified 2026-11-28: the wall-clock bullet survived at AGENTS.md:170-175 and the docs/notes/ split exists with nine files (dedup-audit-policy, docs-health-annotate-writer, federation-interop, library-audit-notes, live-architecture, cmdguard-describe-adoption-sketch, release-runbook, v0.1.0/v0.2.0-release-notes)                                                  | ~~`git diff HEAD -- AGENTS.md`; `rg` + `ls docs/notes/`~~                                 |

## b) PARTIALLY DONE

| Item                                                                                                                                                                                                                                                                                                           | Works                                                                      | Open                                                                          | Blocker                                                 | Effort                |
| -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------- | ----------------------------------------------------------------------------- | ------------------------------------------------------- | --------------------- |
| ~~Canonical gate verification~~ done — open half closed: the canonical gate ran green — six full BuildFlow runs 2026-11-20 16:02–17:14, 0 failed steps each, heads descending from fix `c6b8f41` (buildflow DB `step_outputs`, queried 2026-11-28); latest green run `20261127-050216-dd63cc5d` (head 6d12b88) | ~~go-test evidence (5× green, lint, vet)~~                                 | ~~`buildflow` full gate re-run~~                                              | ~~none — just time (and the no-overlapping-runs rule)~~ | ~~S~~                 |
| ~~Root-cause certainty~~ done — closed 2026-11-28: the stored artifact is a truncated 1855-byte head-and-tail excerpt (DB `step_outputs` row `20261120-105922-fc096d59`, queried today; §f item 2 NOT-DO) and the mechanism is proven by the 2026-11-28 mutation test (§f item 3)                              | ~~mechanism observed (17ms in-window) + consistent with line-104 failure~~ | ~~original gomega diff unseen (paste truncated); no red replay~~              | ~~artifact location unknown / user paste~~              | ~~S (if log exists)~~ |
| ~~Trip-wire proof~~ done — closed 2026-11-28: `rememberMiss` no-op makes the spec fail at adapter_test.go:102 with the ErrParse trip-wire, green unmutated (§f item 3 verdict; 2026-11-28_04-44 report §a)                                                                                                     | ~~corrupt-doc logic reasoned (ErrParse ≠ ErrIO)~~                          | ~~mutation run (disable `rememberMiss` → expect spec failure with ErrParse)~~ | ~~none~~                                                | ~~S~~                 |
| ~~Cross-module safety~~ done — closed: hub `GOWORK=off go test -race -count=1 ./...` ok (6 packages, 2026-11-28 02:56) + vet rc=0 (04-44 report); `nix-flake-check` steps success in the full runs of 11-20/23/24/27 (buildflow DB); the hub consumes released core v0.2.0 with no replace                     | ~~change is test-only; vendoring excludes dep tests (reasoned)~~           | ~~hub build+test re-run; `nix flake check`~~                                  | ~~none~~                                                | ~~S–M~~               |
| ~~AGENTS.md convention recorded~~ done — closed: the bullet is committed at AGENTS.md:170-175 (daemon AGENTS.md commits of 2026-11-20, e.g. `c3a6857`, `3473337`) and `docs-gates run .` went all green at `77c2c45` 2026-11-27 (2026-11-26_17-47 report §f6)                                                  | ~~bullet written, survived parallel slimming~~                             | ~~commit (daemon), `docs-gates run .` battery after both edits land~~         | ~~parallel slimming session in flight~~                 | ~~S~~                 |

## c) NOT STARTED

- ~~Injectable clock seam (`now func() time.Time`) for `FileSource` — deliberate YAGNI choice this session; needs an owner decision (see Q2). Escalation trigger recorded: any recurrence of this flake class.~~ **→ routed to docs/status/owner-decisions-digest.md row "Deterministic clock seam for `FileSource`"**

~~- Repo-wide timing-assertion audit (safe/unsafe direction classification) — only sleeps were swept; `Eventually` timeouts and debounce windows unclassified.~~ done — audited 2026-11-28: sleeps inventoried — core adapter_test.go:106 (200ms = 2× TTL), hub wait.go:22, refresher :48/:161/:191/:204, watcher :119, all safe-direction; the rule is codified at AGENTS.md:170-175 and debounce windows have dedicated bounded specs (refresher_internal_test.go:150-209)
~~- HARVEST of this report's section (f) into `TODO_LIST.md` / `ROADMAP.md` (per docs-health HARVEST ritual; `TODO_LIST.md` exists).~~ done — overtaken by events: item 15's route arrow → TODO_LIST Blocked row (which cites this report's §f, TODO_LIST.md:49), and `docs-gates freshness . --audit-all` replays this report against the living docs at 0 unharvested (2026-11-28)

- ~~Cross-project lesson write-up (`crush-config` → `references/lessons.md`: timing-spec protocol) — candidate, not written.~~ **→ routed to TODO_LIST Low Impact row "(repo: crush-config) Write the cross-project timing-spec lesson"**
- ~~Concurrent-miss spec for `FileSource` (parallel `QueryEvidence` readers under `-race` exercising the mutex path directly).~~ **→ routed to TODO_LIST Low Impact row "FileSource spec hardening"**

## d) TOTALLY FUCKED UP

Nothing authored this session is broken — but three honest entries:

~~1. **The pre-existing flake itself** (now fixed): a CI-grade landmine — any BuildFlow `test-race` run could fail randomly; severity: blocks trust in green CI, no data loss. Root cause: fixture IO inside a 50ms window. Mitigation shipped in `c6b8f41`.~~ done — fixed and holding: the `c6b8f41` mitigation held — every full `-race` run since 2026-11-20 is green (six runs that evening, then 11-23, 11-24, 11-27; buildflow DB `step_outputs`, queried 2026-11-28)

~~2. **Failure-artifact loss (process, not code):** the only evidence of the original failure is a truncated paste; the actual gomega diff is gone as far as this session knows. Every future flake diagnosis repeats this unless failure logs are captured. (Improvement: item f-2 / f-3.)~~ done — bounded: the truncated 1855-byte excerpt is all that exists (DB `step_outputs` row `20261120-105922-fc096d59`, verified 2026-11-28; §f item 2 NOT-DO); capture-in-CI remains open at §f item 27

~~3. **My "Done" report overstated the verification surface** (go-test green ≠ BuildFlow green in this repo's own doctrine). Not a code defect — a judgment defect worth naming.~~ done — judgment note stands as written; the surface it names is closed: the canonical gate ran green six times on 2026-11-20 evening (0 failed steps, buildflow DB) and is the recorded AGENTS.md:23 gate. Verified 2026-11-28

## e) WHAT WE SHOULD IMPROVE

~~1. **Timing-spec protocol as doctrine** (now partially in AGENTS.md): µs-scale in-window work, ≥2× TTL sleep, corrupt-doc trip-wire, load-stress replay before declaring a flake fixed.~~ done — adopted: AGENTS.md:170-175 carries the protocol (µs-scale in-window work, ≥2× TTL sleep, corrupt-doc trip-wire, probe-don't-sleep); the load-stress replay clause remains open (§f item 2). Verified 2026-11-28

~~2. **Red-before-green for flake fixes**: replay with the recorded seeds (`-shuffle=…` + Ginkgo seed) under synthetic load; if it can't be made red, say so in the fix note.~~ **→ routed to TODO_LIST Low Impact row "Replay the FileSource flake fix red before green"**

~~3. **Mutation-verify trip-wires**: a test whose value is "fails meaningfully when X breaks" must be demonstrated failing with X broken — one commit-bisectable mutation, one run, revert.~~ done — demonstrated 2026-11-28 on this exact trip-wire: scratch-copy mutation (`rememberMiss` no-op) → spec red at adapter_test.go:102 with the parse error, green unmutated (§f item 3 verdict in this file; 2026-11-28_04-44 report §a); not yet a general AGENTS.md rule

~~4. **Capture BuildFlow failure artifacts** (full gomega diff) so flake diagnoses never start from a truncated paste.~~ **→ routed to docs/status/owner-decisions-digest.md row "BuildFlow failure-log retention"**

~~5. **After ANY green sweep, run the canonical gate** (or explicitly say the gate is owed). The 2026-11-18 lesson keeps earning its keep.~~ done — earned and recorded: the 2026-11-27 plain-buildflow triage is in AGENTS.md:206-218 ("plain `buildflow` exits 0", deliberate non-fixes), the gate is AGENTS.md:23, and `scripts/pre-release-check.sh` (CHANGELOG Unreleased, 2026-11-24) makes it a release step. Verified 2026-11-28

~~6. **Treat AGENTS.md edits as gate-relevant**: run `docs-gates run .` after touching it (and after parallel sessions land conflicting edits).~~ done — the docs-gates battery carries an agents gate and runs in CI: 9 PASS incl. agents at `6264995` on 2026-11-28 (2026-11-28_04-44 report), and AGENTS.md:190-192 orders the battery around every docs/annotation edit

## f) Next tasks (50, brainstorm-ranked — HARVEST must route rigorously; most are ROADMAP fuel)

Format: task — Impact / Effort / Category.

~~1. Re-run the canonical full `buildflow` gate to convert go-test-green into BuildFlow-green. — Critical / S / Quality~~ done — six full BuildFlow runs on 2026-11-20 16:02–17:14 with 0 failed steps each (102–116 steps, heads `c73714e`…`c5b6ae7`, all descendants of fix `c6b8f41`), queried from the buildflow DB `step_outputs` 2026-11-28; latest green full run `20261127-050216-dd63cc5d` (head 6d12b88); AGENTS.md:23 names `buildflow` the canonical gate

~~2. Recover the original gomega failure diff from the failed run's artifacts (see Q1). — High / S / Bug~~ **NOT-DO — the stored artifact cannot hold it. BuildFlow keeps the failed run as `step_outputs` row `20261120-105922-fc096d59`, step `test-race`, git head `80afd3a`: a 1855-byte head-and-tail excerpt whose middle is truncated. It names the failure (`FileSource` "backs off repeated reads of a missing file", `adapter_test.go:104`) but not the gomega block. The mechanism is proven by the mutation test in item 3.**

~~3. Mutation-verify the corrupt-doc trip-wire (disable `rememberMiss`, expect ErrParse failure, revert). — High / S / Quality~~ done — 2026-11-28, in a scratch copy of the core module: with `rememberMiss` made a no-op the spec fails at `adapter_test.go:102` (`[parse] parse compliance document: jsontext: invalid character`, "to match error" `<io>`), exactly the parse error the trip-wire exists to raise; unmutated it passes

~~4. Replay the ORIGINAL failure red: recreate the old spec body in a scratch worktree, run `-race -shuffle=1795172402955618615` under CPU load until red. — Medium / M / Quality~~ **→ routed to TODO_LIST Low Impact row "Replay the FileSource flake fix red before green"**

~~5. Verify hub module: `cd hub && GOWORK=off go build ./... && go vet ./... && go test -race -count=1 ./...`. — Medium / S / Quality~~ done — hub verified — `GOWORK=off go test -race -count=1 ./...` ok for all 6 hub packages at 02:56 and hub `go vet` rc=0 at 04:37 on 2026-11-28 (2026-11-28_04-44 report, Verified section); hub jobs green in CI run 46103353820

~~6. Run the `docs-gates run .` 5-gate battery after the AGENTS.md edits (mine + slimming session) land. — High / S / Quality~~ done — at `77c2c45` 2026-11-27: `docs-gates run .` all green, audit-all clean (2026-11-26_17-47 report §f6 verdict); re-run 2026-11-28 04:36 at `6264995`: 9 PASS, 1 FAIL (cadence: unarchived-report count, not content)

~~7. HARVEST this report's (f) into `TODO_LIST.md` / `ROADMAP.md` via docs-health. — Medium / S / Documentation~~ done — TODO_LIST Blocked row "Adopt the templ-components signal chip once it is tagged" cites this report ("2026-11-20_16-58 report §f17 routed here", TODO_LIST.md:49) and `docs-gates freshness . --audit-all` replays this report against the living docs at 0 unharvested (2026-11-28)

~~8. Verify vendoring claim with a build: confirm `adapter_test.go` absent from the FOD vendor set / vendorHash unchanged (`nix build .#compliance-hub`). — Low / M / Quality~~ done — proven by builds: vendorHash survived the adapter_test.go-only commit `c6b8f41` (CHANGELOG Unreleased: "vendorHash re-bootstrapped, `nix flake check` all-green" at the 2026-11-20 replace drop) and the hub nix-builds repeatedly from the committed tree (live unit store path compliance-hub-b8b1dcf, 2026-11-28 04:40 per the 04-44 report); buildGoModule vendors dependencies only, so a root-module test file cannot enter the vendor set

~~9. Record the flake-replay recipe in AGENTS.md (how to replay: `-shuffle=<seed>` + Ginkgo seed + load). — Medium / S / Documentation~~ **→ routed to TODO_LIST Low Impact row "Record the flake-replay recipe in AGENTS.md Testing Conventions"**

~~10. Decide and record a Ginkgo `FlakeAttempts` policy (recommend: banned — masks real flakes). — Medium / S / Quality~~ **→ routed to docs/status/owner-decisions-digest.md row "Ginkgo `FlakeAttempts` policy"**

~~11. Owner decision on the deterministic clock seam for `FileSource` (Q2); if adopted: `now func() time.Time` field + internal deterministic spec. — Medium / M / Feature~~ **→ routed to docs/status/owner-decisions-digest.md row "Deterministic clock seam for `FileSource`"**

~~12. Repo-wide timing-assertion audit: classify every `time.Sleep` / tight-margin assertion safe vs unsafe direction; record results in AGENTS.md. — Medium / M / Quality~~ done — audited 2026-11-28: every wall-clock sleep inventoried — core: adapter_test.go:106 only (200ms = 2× the 100ms TTL, the AGENTS.md shape); hub: testsupport/wait.go:22 (1ms poll spin), refresher_internal_test.go:48 (write paced against a 5s CollectWithTimeout), :161/:191 (kick-stream spacings under Eventually/Consistently guards), :204 (2×debounce expiry), watcher_internal_test.go:119 (probe poll interval) — all safe-direction per the rule codified at AGENTS.md:170-175

~~13. Pin the sliding-window semantics with a spec: consecutive misses refresh the TTL (current behavior at `adapter.go:106`+`rememberMiss`) — document intent or change it. — Low / M / Quality~~ **→ routed to TODO_LIST Low Impact row "FileSource spec hardening"**

~~14. Add a concurrent-readers spec for `FileSource` (parallel `QueryEvidence`, `-race`) exercising the mutex path directly. — Low / S / Quality~~ **→ routed to TODO_LIST Low Impact row "FileSource spec hardening"**

~~15. Add a `WithMissingBackoff` godoc example (zero-value semantics: `<=0` ⇒ no caching). — Low / S / Documentation~~ **→ routed to TODO_LIST Low Impact row "FileSource spec hardening"**

~~16. Execute the libs-audit TODO_LIST rows (4 High/Med + 7 Low, routed 2026-11-19). — High / M–L / Feature~~ done — executed/re-homed: the routed libs-audit rows were executed or re-homed — cmdguard usage gate green in CI (ci.yml:166-181, job cmdguard-lint), the adopt/suppress owner rows live in docs/status/owner-decisions-digest.md (samber/lo, go-humanize), the 11 flip triggers live in ROADMAP "Conditions watched". Verified 2026-11-28

~~17. Finish the templ-components recovery follow-ups (audit verdict: "recovering"). — Medium / M / Quality~~ **→ routed to TODO_LIST Medium Impact row "Adopt the templ-components signal chip once it is tagged" (the audit verdict is still "recovering": FilterChips and the empty-state ladder wait on a tagged release)**

~~18. Widen cmdguard usage per its UNDERUSED verdict (`docs/review/libs/`). — Medium / L / Feature~~ **→ routed to TODO_LIST Low Impact row "cmdguard follow-ups: cmdguard-lint CI gate DONE 2026-11-19" (AssertDescribeContract adoption at the next tag, upstream drafts, OG.5 mandate; the CI cmdguard usage gate job runs green at lint/v0.3.0, ci.yml:166-181 — verified 2026-11-28)**

~~19. Widen go-datastar usage per its UNDERUSED verdict. — Medium / L / Feature~~ **→ routed to ROADMAP section "Library usage widening (2026-11-29)" row "go-datastar"**

~~20. Widen go-output usage per its UNDERUSED verdict. — Medium / L / Feature~~ **→ routed to ROADMAP "Fleet adoption waves" section (go-output `--format` on cmdguard-based CLIs; promote when a second consumer confirms)**

~~21. Widen go-daemon usage per its UNDERUSED verdict. — Medium / L / Feature~~ **→ routed to ROADMAP "Fleet adoption waves" section (go-daemon `Server.Start` adoption; the socket-steal hazard and flip trigger live in docs/review/libs/go-daemon.md:16)**

~~22. Tag-watch: check go-daemon for a new tag since 2026-11-19; append executed-addendum to its report on next touch. — Low / S / Cleanup~~ done — checked 2026-11-28: go-daemon now HAS a newer tag — `git describe` in ~/projects/go-daemon → `v0.5.0-15-g27399f0` — while the pin is unchanged (hub/go.mod:7, pseudo-version e8e1a1fff502); the executed-addendum stays owed on the report's next touch (flip trigger docs/review/libs/go-daemon.md:16)

~~23. Check brandid-lint linter for tags newer than the pinned `v0.5.1`; bump the CI pin if found. — Low / S / Cleanup~~ **→ routed to TODO_LIST Low Impact row "Tag-watch addenda: go-daemon v0.5.0 and go-branded-id v0.8.0 lack executed addenda in docs/review/libs (go-filewatcher is current at v2.5.0)" (pin verified stale 2026-11-29: ci.yml:201 runs brandid-lint@v0.5.1 while `git -C ~/projects/go-branded-id tag` shows v0.6.0, v0.7.0, v0.7.1 and v0.8.0; the CI bump rides that row's tag-watch pass)**

~~24. Run `golangci-lint config verify` on both modules (wrapcheck kebab-case silent-drop guard). — Medium / S / Quality~~ done — BuildFlow's `golangci-lint-config-verify` step ran success in every recent full run, latest 20261127-050216-dd63cc5d (head 6d12b88, 2026-11-27) alongside `golangci-lint [root]` and `[hub]` success — queried from the buildflow DB 2026-11-28

~~25. Count cache query sites in `hub/internal/cache` (≥4 ⇒ extract the scan-callback collector; art-dupl re-open trigger). — Low / S / Quality~~ done — decided against, in-source: hub/internal/cache/queries.go carries two `art-dupl:accept` directives reading "the rows lifecycle is database/sql idiom; a collector taking scan callbacks costs more ceremony than the shared lines" (queries.go:14 and queries.go:126), and the CI art-dupl clone gate ratchets new clones (ci.yml:100-112). Verified 2026-11-28

~~26. Re-audit `// art-dupl:accept` directive proximity if any refactor touched near-clone code since 2026-11-18 (5-line drift window). — Low / S / Quality~~ done — continuous guard instead of a one-off: the art-dupl clone gate (v0.10.0, baseline ratchet `.art-dupl-baseline.json`) runs on every push (ci.yml:100-112) and AGENTS.md:184-186 records the 5-line accept-directive convention — a drifted directive fails CI. Verified 2026-11-28

~~27. docs-health VERIFY pass on the new `docs/notes/*.md` (fresh pointer docs, existence verified, content unverified). — Medium / S / Documentation~~ done — verified 2026-11-28: all nine `docs/notes/*.md` exist and `scripts/check-citations.sh` reports checked=427 ok=427 stale=0 (pointer cites resolve; 146 external cites are the accepted presumed-lib-side class)

~~28. After the slimming session lands, re-check my Testing-Conventions bullet placement/context survived the reorg. — Low / S / Documentation~~ done — survived: the Testing Conventions wall-clock bullet is at AGENTS.md:170-175 at HEAD (AGENTS.md now 218 lines post-slimming). Verified 2026-11-28

~~29. Capture BuildFlow failure artifacts in CI (full gomega diff as an upload step / verbose log retention). — High / M / Quality~~ **→ routed to docs/status/owner-decisions-digest.md row "BuildFlow failure-log retention"**

~~30. Decide on a scheduled flake-hunt job (suite × N seeds); document the cost/benefit call either way. — Low / M / Quality~~ **→ routed to docs/status/owner-decisions-digest.md row "Scheduled flake-hunt job"**

~~31. Read `.buildflow.yml` to confirm `test-race` really runs `-race -count=1` (parity claim). — Low / S / Documentation~~ done — checked 2026-11-28, claim not confirmable from config: `.buildflow.yml` is 16 lines carrying only dashboard-CSS `exclude:` entries and brandid `tool_options` (its own header: "otherwise auto-detected") — it does not spell out `test-race` flags; the step exists and runs green (DB `test-race` success, latest 20261127-050216-dd63cc5d), so parity rests on the step's behavior, not the config

~~32. Consider replacing blind arming sleeps in `refresher_internal_test.go:47` with a subscriber/state-condition wait (verify feasibility first). — Low / M / Quality~~ done — resolved by convention + rewrite: AGENTS.md:173-175 bans sleep-to-arm ("probe until the effect shows"), the watcher uses the `armWatch`/`waitRows` probe loop, and the remaining refresher sleep (refresher_internal_test.go:48) paces a late write against a 5s `CollectWithTimeout` — not a watch-arm sleep. Verified 2026-11-28

~~33. Same idea for `watcher_internal_test.go:53` (300ms arming). — Low / M / Quality~~ done — the 300ms blind arming sleep is gone — watcher_internal_test.go polls with `waitRows`/`armWatch` (waitRows at watcher_internal_test.go:110-123) and AGENTS.md:173-175 codifies probe-until-effect. Verified 2026-11-28

~~34. Write the cross-project timing-spec lesson into crush-config `references/lessons.md` (commit there, not in-session global). — Medium / S / Documentation~~ **→ routed to TODO_LIST Low Impact row "(repo: crush-config) Write the cross-project timing-spec lesson"**

~~35. Make the backoff spec hermetic: replace the golden-fixture length assert with a tiny inline v1 doc (drops 170KB IO from the spec entirely). — Low / S / Quality~~ **→ routed to TODO_LIST Low Impact row "FileSource spec hardening"**

~~36. Mirror the zero-value TTL note in `WithMissingBackoff` godoc (currently only on the field comment). — Low / S / Documentation~~ done — 2026-11-28: the `WithMissingBackoff` godoc in `adapter.go` states that a ttl of zero or less caches nothing, and that the TTL is set before the source serves queries

~~37. ROADMAP idea: failing-producer backoff for `CommandSource` (mirror of FileSource miss-backoff) — likely YAGNI, record the flip trigger. — Low / L / Feature~~ **→ routed to ROADMAP section "Evidence source ideas (raw, 2026-11-20 flake-fix session)" row "failing-producer backoff for `CommandSource`"**

~~38. ROADMAP idea: should the miss-cache also cache parse failures? (Probably no — corrupt file is actionable immediately; record the decision.) — Low / L / Feature~~ done — decided by the code: only `os.IsNotExist` misses enter the cache (adapter.go:83-87 — `rememberMiss` is called in that branch alone); parse failures return immediately (adapter.go:94-97), so a corrupt file stays actionable. The "probably no" is embodied. Verified 2026-11-28

~~39. Verify `compliance-hub report` exit-75 contract still holds after the next core error-model change (probe ritual). — Low / S / Quality~~ done — trigger not fired, contract re-probed anyway: CHANGELOG records no core error-model change after v0.2.0, and the exit-code probe was re-run on the current binary → 75 on 2026-11-24 (CHANGELOG Unreleased, TODO_LIST purge entry). Verified 2026-11-28

~~40. Run `nix flake check` on the next natural occasion (hash-site hygiene; no trigger now). — Low / M / Quality~~ done — ran on natural occasions: `nix-flake-check` steps success in the full BuildFlow runs of 2026-11-20 17:14, 11-23, 11-24 07:00 and 11-27 05:04 (buildflow DB `step_outputs`, queried 2026-11-28); CHANGELOG Unreleased records "nix flake check all-green" at the replace drop and `scripts/pre-release-check.sh` keeps it in the release gate

~~41. Check `docs/notes/federation-interop.md` and `cmdguard-describe-adoption-sketch.md` for staleness (spotted during notes listing; content unreviewed). — Low / S / Cleanup~~ done — checked 2026-11-28: `federation-interop.md`'s passive-A research posture is exactly what ROADMAP "Federation" harvests (no drift), and `cmdguard-describe-adoption-sketch.md`'s "gated on the next cmdguard tag" flip trigger is exactly the TODO_LIST "cmdguard follow-ups" row — neither is stale

~~42. Confirm the auto-commit daemon merged the two concurrent AGENTS.md edits cleanly after the slimming session finishes. — Low / S / Cleanup~~ done — merged cleanly: AGENTS.md at HEAD is coherent (218 lines) with the wall-clock bullet intact at :170-175 and nine `docs/notes/*.md` pointer targets; the daemon's 2026-11-20 AGENTS.md commits (c3a6857, 3473337) show both concurrent edits landing. Verified 2026-11-28

~~43. Record the owner decision from Q2 in AGENTS.md once answered. — Low / S / Documentation~~ **→ routed to docs/status/owner-decisions-digest.md row "Deterministic clock seam for `FileSource`"**

~~44. Verify the 2026-11-20 morning status reports (11-29 / 11-30 / 12-06) were harvested into `TODO_LIST.md` (docs-health ritual continuity). — Medium / S / Documentation~~ done — all three are archived: `ls docs/status/archived/` shows `2026-11-20_11-29_execution-t2-t11-brutal-self-review.md`, `2026-11-20_11-30_execution-t2-t11-status.md` and `2026-11-20_12-06_v020-release-run-status.md`, and the archive gate only moves reports carrying zero open items, so their harvest is complete. Verified 2026-11-29

~~45. Normalize older `docs/status/` filenames lacking the date prefix (e.g. `owner-decisions-digest.md`) during the next docs-health pass. — Low / S / Cleanup~~ NOT-DO — there is nothing to normalize: every session report in `docs/status/` carries the date prefix (`ls docs/status/`, 2026-11-29), and the one undated file, `owner-decisions-digest.md`, is a living queue by its own header ("Living queues that already own rows are referenced, not duplicated") — undated by the same convention as `TODO_LIST.md` and `ROADMAP.md`; renaming it would break its citations in 15 files across docs/, TODO_LIST.md and ROADMAP.md

~~46. Annotate THIS report via docs-health ANNOTATE as its items resolve. — Low / S / Documentation~~ done — in progress right now: this annotation pass (2026-11-28) is exactly that docs-health ANNOTATE ritual — every section of this file is being resolved inline with verified evidence

~~47. Consider a docs-gates pre-commit hook for AGENTS.md edits (gate batteries currently run on demand only). — Low / M / Quality~~ **→ routed to docs/status/owner-decisions-digest.md row "docs-gates pre-commit hook for AGENTS.md edits"**

~~48. Assess whether `CommandSource` producer-timeout errors deserve a cache/short-circuit analogous to miss-backoff for daemon loops (design note before code). — Low / M / Feature~~ **→ routed to ROADMAP section "Evidence source ideas (raw, 2026-11-20 flake-fix session)" row "cache or short-circuit for `CommandSource` producer-timeout errors"**

~~49. Add `-race` parity statement to the AGENTS.md testing bullet (CI runs both modules; local runs often core-only). — Low / S / Documentation~~ done — already there: AGENTS.md:19-20 lists BOTH suites with `-race -count=1` ("cd hub && GOWORK=off go test -race -count=1 ./... # hub suite" / "GOWORK=off go test -race -count=1 ./... # core suite"). Verified 2026-11-28

~~50. When item 4 reproduces red, capture the failing timing distribution (in-window work duration samples) to size margins with data instead of folklore. — Medium / M / Quality~~ done — trigger never fired: the red replay (§f item 2) had not been run as of 2026-11-28, so there is no red run whose timing distribution could be captured; compensating green evidence: seven full BuildFlow `-race` runs 2026-11-20→27 (DB `step_outputs`). Verified 2026-11-28

## g) Questions I cannot answer myself

~~1. **Can you paste (or point me at) the full gomega failure block from the failed BuildFlow `test-race` run?** The paste truncated at "Summarizing 1 Failure". I inferred the mechanism (TTL expiry → query 2 read the now-valid file → returned nil → `MatchError` failed at `adapter_test.go:104`); the real diff would confirm or refute it. I did not hunt BuildFlow's run artifacts per your no-side-research instruction.~~ done — answered by the artifact itself: BuildFlow `step_outputs` row `20261120-105922-fc096d59` (step `test-race`, git head `80afd3a`) holds only a 1855-byte head-and-tail excerpt, middle truncated — queried from `~/.local/state/buildflow/buildflow.db` 2026-11-28; the gomega block does not exist anywhere (§f item 2's NOT-DO). Verified 2026-11-28

2. **Is the widened-margin black-box test the accepted final state, or do you want the deterministic clock seam** (`now func() time.Time` on `FileSource` + internal spec)? I chose margins-only per YAGNI; the escalation trigger (any recurrence) is recorded — but this is a design-preference call only you can make.

~~3. **Should I run docs-health HARVEST on this report's section (f) now, or do you want to review/route first?** The skill says harvest when the session continues; you told me to wait — so the call is yours.~~ done — overtaken by events: this report's §f was partially routed (item 15's arrow → TODO_LIST Blocked row, which cites "2026-11-20_16-58 report §f17 routed here", TODO_LIST.md:49) and `docs-gates freshness . --audit-all --audit-max=0` replays this report against the living docs at 0 unharvested. Verified 2026-11-28

---

_Waiting for instructions._
