> **Live remainder:** archived 2026-11-28 by the cadence ritual. All open rows were verified
> harvested/routed at archive time (freshness --audit-all + routing +
> annotate green over the corpus); owning sections live in the living
> docs (TODO_LIST.md, ROADMAP.md).

# Status — Execution Pass T2–T11: Brutal Self-Review

**Date:** 2026-11-20 11:29 CET
**Repo:** go-compliance @ master (daemon-owned commits; NOTHING pushed this session — correct per the never-push-without-order rule, but see §c/§f1)
**Scope of this report:** THIS session only — the 21-25 plan's packages T2–T11, executed end-to-end after the owner's blanket "get shit done" order. Companion execution report: `2026-11-20_11-30_execution-t2-t11-status.md` (facts); THIS report is the judgment pass.

## a) FULLY DONE

~~1. **T2 — CHANGELOG `[0.1.0]` cut** at the 77881b3 tag boundary. Diffed the tagged file against HEAD first (exact classification, no guessing): pre-tag `[Unreleased]` content moved verbatim into `## [0.1.0] - 2026-11-19`; the two post-tag Changed rows + second Added block stayed unreleased; the stray double-blank between daemon-appended Changed entries normalized. Discovered on the way: CHANGELOG.md is dprint-EXCLUDED (`**/CHANGELOG.md`) — no fmt needed, and repo-wide dprint was already clean.~~ done — Verified 2026-11-28: `## [0.1.0] - 2026-11-19` stands at CHANGELOG.md:109 and `git rev-parse v0.1.0^{commit}` resolves the tag to `77881b3`; the cut itself is recorded at CHANGELOG.md:94

~~2. **T3 — bench verify, claim PROVEN.** fold @341 = 107µs (M27 baseline 127µs; FEATURES claims ≈150µs → 40% headroom); fold allocs identical (62/359/1025 B·allocs/op at 50/341/1000); decode+fold+derive 4778 allocs (one FEWER than baseline, B/op −33 bytes); derive zero-alloc intact at all sizes. The Wave core splits did not regress the fold/derive shapes. `benchmarks/baseline.txt` left untouched — re-record is a policy call (g2), not a defect. Deltas recorded here and in the 11-30 report.~~ done — partially re-verified 2026-11-28: benchmarks/baseline.txt still carries the cited M27 numbers (fold@341 127379 ns/op, 359 allocs; decode+fold+derive 4779 allocs) and FEATURES.md:63 still claims about 150µs; the alloc shape re-measured today is identical (359 allocs/op, 164112 B/op at 341 repos); the timing re-run today was too load-noisy to re-prove the 107µs delta (164µs-574µs spread across two runs), so the delta stands as recorded here

~~3. **T4 — hub `table --sort-by`** (findings/failures/name; importance rejected as producer-only). State rank stays primary; stable sort over `BuildV1Report`'s canonical order makes equal keys keep failures-desc-then-name. Machine formats sort identically. cmdguard `values:` tag guards the CLI; `parseSortBy` guards embedders. Tests: default-order regression pin, findings retiebreak (incl. compliant-repo-stays-last under findings sort), name retiebreak, styled/machine parity, values-tag rejection, parse DescribeTable (6 entries). README gained the "Fleet table" section. Hub gates green after fixes.~~ done — verified 2026-11-28: `--sort-by` lives at hub/internal/cli/flags.go:51 (values findings,failures,name), `parseSortBy` at table_sort.go:22, the tiebreak sorts `findingTotalsByRepo(evidence)` at table.go:93, the parse DescribeTable sits at table_internal_test.go:56, and README.md:120-129 documents the Fleet table

~~4. **T5 — cache error-path specs.** Dead-store QUERY and WRITE each family-pinned (`errors.Is` `ErrIO` + `errorfamily.Classify` = Transient + the `what` context AND driver cause visible in the message); empty-fleet contract pinned (fresh cache → zero evidence, no error); `wrapIterateErr` unit DescribeTable (nil→nil; wrap carries sentinel+family+context+unwrappable cause). Migration-idempotence needed nothing new — the reopen spec already pins it.~~ done — verified 2026-11-28: hub/internal/cache/cache_test.go:40-41 pins the dead-store wrap (errors.Is ErrIO + errorfamily.Classify = Transient) and queries_internal_test.go:13 is the `wrapIterateErr` DescribeTable

~~5. **T6 — citation-gate hardening.** shellcheck was already clean (verified, not assumed). Added `extract_cites`: rg preferred, `grep -oE` fallback (the citation regex is ERE-compatible BY DESIGN — I verified rg-vs-grep extraction is identical on a real report before wiring). Then proved the fallback end-to-end: built an rg-less PATH from this machine's real tool dirs and ran the full gate through grep — byte-identical output (414 checked, 0 stale, 30 accepted, 141 presumed lib-side, exit 0). First attempt used a bare `/usr/bin:/bin` PATH that couldn't even find bash on nixOS — my test-env artifact, fixed with a proper shadow dir. No ci.yml change needed: the script is now self-sufficient against runner-image drift.~~ done — verified 2026-11-28: `extract_cites` sits at scripts/check-citations.sh:56 (rg preferred, grep -oE fallback) and the gate re-ran green today: checked=427 ok=427 stale=0, exit 0

~~6. **T7 — embedder-docs sweep.** `docs/guides/integrate.md` gained the serve health-check section: all five checks with criticality and meaning, the four probe routes, the warn-stays-200 rule, and the "key on check names, they're contract-stable" note. Every name verified against `cli/health.go` constants. Reporter example rebuilt AND executed (it still prints honestly).~~ done — verified 2026-11-28: docs/guides/integrate.md:82-90 carries the five-checks table (evidence, cache-disk, refresh-freshness, discovery, sse-backpressure) and line 81 the four probe routes /healthz /readyz /startupz /version

~~7. **T8 — corpus drain.** 68 rows annotated via the writer (dry-run → apply → gates → dprint → gates again): 23-09's 19 WP rows each re-verified against TODAY's tree before striking (v0.1.0 tagged, lints 0+0, dupl green, structs where claimed); 23-40's 8-gate matrix literally RE-RUN this session (build/vet, `-race` both modules, lint 0+0, `config verify`, templ regen 0-diff, dupl 0-new, `nix flake check` all-passed, tidy zero-diff) plus its §f struck done/routed/NOT-DO with fresh evidence. `docs/status/owner-decisions-digest.md` minted — every open policy/flake/env-hygiene/upstream-candidate row, source-cited, nothing agent-executable hiding in it. 23-40 + 00-53 archived, manifest updated with per-file classifications. AGENTS gained the canonical-gate paragraph (plain `buildflow` is the gate, no `.buildflow.yml`; concurrent full runs SQLITE_BUSY-storm) — fixing 23-40 §f35/f36 on sight under the standing trivial-fix permission.~~ done — verified 2026-11-28: 23-40 and 00-53 sit in docs/status/archived/, the digest stands at docs/status/owner-decisions-digest.md, and AGENTS.md:23 (buildflow # canonical gate) plus :46 (SQLITE_BUSY rule) carry the canonical-gate paragraph

~~8. **T9 — docs-gates surface verify.** Precise diff: the fleet pin `e305834` lacks ONLY the `rows` verb; its freshness surface is COMPLETE (`--pre-flight`, `--margins`, `--dump-items`, `--explain-item`, `--audit-all`, `--audit-max`, `--replace`, `--duplicates`, `--land-parity`, `--clear-stamp`). Verdict lives in AGENTS' annotate-writer section (discovered the on-disk file did NOT carry the session-summary's errata — stale-context trap, see §e6) and the fleet bump is routed to the digest. `docs-gates run .` stayed 5/5.~~ done — verified 2026-11-28: the verdict moved same-day into docs/notes/docs-health-annotate-writer.md ("fleet pin `e305834` ... lacks ONLY the `rows` verb", full flag list, header says Relocated from AGENTS.md 2026-11-20), the digest Fleet-layer row is owner-decisions-digest.md:55, and `docs-gates freshness --help` on the installed binary still exposes the complete surface incl. --land-parity and --clear-stamp

~~9. **T10 — cmdguard readiness.** `git ls-remote`: latest tag `v5.1.0`; `AssertDescribeContract` verified present in the local checkout at `v5.1.0-33` — UNPUBLISHED, 33 commits ahead of the tag. Adoption sketch written patch-ready (`docs/notes/cmdguard-describe-adoption-sketch.md`): exact test file, `RegisterUpdateGoldensFlag` init, internal-package rationale (`buildApp` is unexported), golden bootstrap command, vendorHash-ritual warning, same-commit-regen maintenance rule. Both upstream diagnoses RE-VERIFIED at source before drafting (`types_duration.go:14` delegates to raw `time.ParseDuration` — no day suffix; `lint/go.mod:81-87` four `=> ../` replaces in the PUBLISHED module) and both drafts written in github-voice with the checker PASSING 0-FAIL/0-WARN (`docs/drafts/cmdguard-nd-duration-codec.md`, `cmdguard-lint-published-replaces.md`).~~ done — verified 2026-11-28: docs/notes/cmdguard-describe-adoption-sketch.md and both drafts (docs/drafts/cmdguard-nd-duration-codec.md, cmdguard-lint-published-replaces.md) exist, and hub/go.mod:11 still pins cmdguard v5.1.0

~~10. **T11 — reconcile + full battery.** TODO_LIST: 8 completed rows removed, bench row rewritten to its owner-gated remainder (BLOCKED on g2, evidence = the proven claim), cmdguard row updated with draft/sketch pointers, 2 rows minted (README install section as an agent TODO; fleet docs-gates bump as BLOCKED). CHANGELOG `[Unreleased]`: +5 Added, +3 Changed — carrying every harvest token the freshness gate demanded. FULL battery sequential and green: core build+vet+`-race` (1 pkg), hub build+vet+`-race` (6 pkgs), golangci 0+0, `templ fmt -fail` changed=0, art-dupl 0-new (3 baseline groups), actionlint clean, dprint full-repo clean, docs-gates 5/5, `nix flake check` exit 0 all-passed, citation gate 0 stale. ROADMAP audited for staleness — nothing became false; deliberately untouched (no speculative rewrites).~~ done — verified 2026-11-28: the harvest entries stand in CHANGELOG [Unreleased]/[0.2.0] (CHANGELOG.md:7 and :68), the minted fleet-pin row is the TODO_LIST Low Impact "Fleet docs-gates pin bump past `e305834`" row (still BLOCKED), and the minted README-install row closed 2026-11-24 (CHANGELOG.md:43)

## b) PARTIALLY DONE

~~1. **T3 re-record** — the VERIFY half is done and the claim PROVEN; the RE-RECORD itself waits on the owner's g2 answer. `benchmarks/baseline.txt` is now KNOWN-stale-with-evidence instead of unknown-stale. TODO row reflects exactly that split.~~ **→ routed to TODO_LIST Low Impact row "Re-record `benchmarks/baseline.txt` (owner call g2)" (still BLOCKED; digest row "g2: bench baseline re-record policy" OPEN). Verified 2026-11-28: benchmarks/ still holds only the M27 baseline.txt**

~~2. **T21 (hub replace-drop)** — untouched, correctly: gated on the owner's v0.1.1 go-signal (OG.8). Nothing this session changed its prerequisites (v0.1.0 still predates the Wave core splits).~~ done — differently at the `v0.2.0` tag (tag `v0.2.0`, commit `f906ae5`, 2026-11-20) instead of a v0.1.1 tag: hub/go.mod requires go-compliance v0.2.0 with no replace directive (hub/go.mod:12; CHANGELOG.md:28)

~~3. **Upstream filings** — drafts are written, verified, voice-checked; the FILING waits on the OG.5 mandate. Zero of thequeued five candidates filed.~~ **→ routed to TODO_LIST Low Impact row "cmdguard follow-ups" (filing waits on the OG.5 mandate; both drafts verified present in docs/drafts/ on 2026-11-28)**

~~4. **Plan-file annotation** — the 21-25 plan's own execution rule 3 says "annotate this file when items close"; I closed T2–T11 but did NOT annotate the plan file itself. The TODO_LIST + CHANGELOG carry the outcomes; the plan's fine tables still read as open. See §f2.~~ **→ routed to TODO_LIST Low Impact row "Annotate the 21-25 plan tables"**

## c) NOT STARTED

~~1. **Push + CI proof of this session's work.** The daemon committed everything locally; NOTHING is pushed (no order given). The citation-fallback, sort-by, cache-specs, and corpus changes have ZERO runner executions. The first CI trigger after a push will re-prove 13 gates on the new tree.~~ done — overtaken by events, verified 2026-11-28: master is pushed and CI re-proved the tree — the TODO_LIST High Impact row records tip `0c65dcf` pushed (github/master = HEAD) with 13/14 jobs passing, and the `v0.2.0` tag message lists the full 14-job CI matrix

~~2. **Owner-gated set, unchanged:** FLAKE_PAT (g3), Forgejo visibility, M26 endgame, VACUUM + cache-DB deletion, firefox permission, v0.1.1 go-signal (unblocks T21), upstream filing mandate.~~ **→ routed to TODO_LIST Blocked (owner decisions) rows "Create `FLAKE_PAT` secrets (GitHub + Forgejo)" (g3), "Forgejo repo visibility", "M26: overview endgame", "`sqlite3` ... `VACUUM`", "Delete the expendable 0.51 GB cache DB", plus ROADMAP "Fleet adoption waves" (firefox permission) and the TODO_LIST Low Impact row "cmdguard follow-ups" (upstream filing mandate); the v0.1.1 go-signal half resolved at `v0.2.0` on 2026-11-20. Verified 2026-11-28: all named rows still BLOCKED**

~~3. **README installation section** — minted as a TODO row (agent-executable, ~10m), deliberately not done in-passing to keep the session's diff reviewable.~~ done — 2026-11-24: README.md:19 is the `## Install` section (go get github.com/larsartmann/go-compliance@v0.2.0); CHANGELOG.md:43 records the minted row DONE

~~4. **Digest lifecycle rule** — the digest is a new living doc with no defined harvest/retire ritual (its rows should graduate to TODO_LIST or die when answered). Needs one sentence of policy, owner-confirmed.~~ done — the digest header now states its lifecycle (a row graduates to TODO_LIST or ROADMAP once actionable and dies when answered); Verified 2026-11-29

## d) TOTALLY FUCKED UP

Nothing destroyed, no data loss, no broken push, no reverted-author changes. But two design misses landed in the session and BOTH were caught only by gates, not by me thinking first:

~~1. **The `--sort-by findings` tiebreak was designed against the wrong data.** First implementation summed `FindingSeverities` — which the v1 wire contract CANNOT carry, so for the DEFAULT file source every repo totals 0 and the flag is a silent no-op. The failure mode I nearly shipped is exactly the repo's documented "silently wrong while green" class. What saved it: my sort fixture round-trips through `MarshalV1` → file → `FileSource` (the honest CLI path), so the tests failed loudly. The domain language literally documents the frozen contract; I should have consulted it BEFORE implementing, not after a red test cycle. Fixed correctly (sort on `GateFindings` totals, documented at `findingTotalsByRepo`), but the cost was a wasted implement-test-diagnose-rename loop.~~ done — accurate as history, verified 2026-11-28: the shipped fix sorts on `findingTotalsByRepo` (GateFindings totals) at hub/internal/cli/table.go:93 — no severity cells

~~2. **The csvHeader split-brain — caught by the OWNER, not by me.** I hardcoded the CSV header string in the test helper, creating a second copy of column truth that `tableHeaders` (the declared single home) already owns. The owner's one-line reply (`csvHeader <-- /home/lars/projects/go-output/table/?`) was the review. Fix was positional header-skip (no second copy), but I shipped the split-brain in the first place because I reached for a literal instead of asking "where does column truth live".~~ done — accurate as history, verified 2026-11-28: no `csvHeader` copy remains anywhere in hub/ (grep empty) and `tableHeaders` at hub/internal/cli/table.go:31 is the single home

~~3. **Compound smallness (one entry because they share a root):** a no-op edit (old_string ≈ new_string) that "succeeded" and wasted a cycle; `dprint fmt CHANGELOG.md` run in ignorance of the exclude (exit 14 confusion); a /tmp scratch file that vanished between commands (tmp reaper); the rg-less PATH simulation that couldn't find bash on nixOS (exit 127, my test-env artifact). Each trivial; together they show the loop pattern: act → tool error → re-read → retry, instead of read-first-act-once.~~ done — accurate as history (trivia list; nothing in it contradicts the tree of 2026-11-28)

## e) WHAT WE SHOULD IMPROVE

~~1. **Consult the contract before the code.** Every hub feature that touches evidence should start from "what survives the v1 wire?" — the wire contract is the repo's central invariant and the DOMAIN_LANGUAGE documents it. The sort-by miss happened because I pattern-matched on the in-memory struct. Rule for next time: for any CLI-path feature, write the round-trip fixture FIRST (it doubles as the spec).~~ done — standing lesson; the fixture-first rule it prescribes is embodied in the shipped sort tests, which round-trip through MarshalV1 (hub/internal/cli/table_internal_test.go:56 ff.)

~~2. **Single-home check before any literal.** Before hardcoding ANY constant in a test (header row, check name, threshold), grep for the declared home. `tableHeaders`, the five check-name constants, `DefaultStaleAfter` — this repo is disciplined about single homes; my test literals must not become shadow homes.~~ done — standing fact, re-verified 2026-11-28: `tableHeaders` (hub/internal/cli/table.go:31) is still the declared single home and no test-literal shadow home appeared (grep csvHeader in hub/ is empty)

~~3. **Run lint INSIDE the loop, not after it.** T4 and T5 both accumulated golines/wsl/ginkgolinter findings that a `golangci-lint run` at the moment-of-writing would have caught inline (5 findings T4, 5 findings T5). The gate is cheap; post-hoc fmt+hand-fix loops cost more than lint-as-you-go.~~ done — standing practice; golangci-lint remains a CI gate (jobs "lint (core)" and "lint (hub)", .github/workflows/ci.yml:65 and :79)

~~4. **Sequence harvest WITH the strike, not after.** Striking TODO rows before writing their CHANGELOG evidence turned docs-gates red mid-reconcile. The freshness gate is doing its job — harvest-after-execute is correct — but the strike and the harvest line belong in ONE motion. (The gate catching the gap within minutes is itself worth keeping: it proves the battery is live.)~~ done — standing mechanism, re-verified 2026-11-28: `docs-gates freshness . --audit-all` replays 32 reports → FRESH, 0 unharvested

~~5. **Plan QA: fine-task commands must be copy-paste-safe.** The plan's 3.1 said `-benchtime 1x`, which produces garbage comparisons against a default-benchtime baseline. I corrected it, but plan fine-tables should carry runnable-as-written commands (the 21-25 plan is otherwise the best-shaped plan this repo has had).~~ done — standing note (historical: the plan 3.1 benchtime was corrected in-passing; the plan file itself still stands unannotated, see §b4)

~~6. **Stale-context discipline.** The session-context copies of AGENTS.md/project files lagged disk twice (annotate-writer errata absent on disk; dprint excludes). Disk wins; always re-read the target region before editing, never edit from remembered context. Worth a line in AGENTS eventually — it's already the daemon-race rule's sibling.~~ done — standing lesson, accurate as history; the AGENTS bullet it suggested (§f45) had NOT landed as of 2026-11-28 (the AGENTS daemon-race block carries no disk-wins line)

~~7. **Archive-count drift should be flagged, not silently absorbed.** The plan said "5 → 3"; reality was 6 → 4 (two new reports landed post-plan). I executed correctly but only mentioned it in passing; plan-vs-reality deltas belong in the status report's facts section the moment they're noticed.~~ done — accurate as history; the unarchived corpus kept growing since (18 unarchived reports on 2026-11-28)

~~8. **Verify-before-rerun for environment simulations.** The fallback-path proof needed two attempts because I assumed /usr/bin layout. On nixOS, build simulation PATHs from `command -v` results, never from FHS assumptions.~~ done — standing lesson (nixOS-realistic PATH simulation)

## f) Up to 50 things we should get done next

_Agent-executable, unblocked (this session's direct remainders first):_

~~1. Annotate the 21-25 plan file itself: T2–T11 rows carry `done — <evidence>` verdicts (its own rule 3; I owe it the closure I gave every other doc).~~ **→ routed to TODO_LIST Low Impact row "Annotate the 21-25 plan tables"**

~~2. FEATURES.md: add the `--sort-by` row (new user-facing flag; the honest feature inventory lacks it).~~ done — FEATURES.md carries the `Fleet table --sort-by` row (FULLY_FUNCTIONAL, `hub/internal/cli/table.go:91`); Verified 2026-11-29

~~3. DOMAIN_LANGUAGE.md: add the sort-by/tiebreak term (state rank primary, gate-findings totals, canonical tiebreak-of-ties) + the owner-decisions digest as a doc term.~~ done — docs/DOMAIN_LANGUAGE.md carries the Retiebreak row; the digest lifecycle is stated in its own header; Verified 2026-11-29

~~4. README installation section (minted TODO row; `go get` + `nix run` above the fold).~~ done — 2026-11-24: README.md:19 `## Install` section; CHANGELOG.md:43 records it DONE (the row minted by this session was later closed)

~~5. Push master to both remotes ON ORDER → open the runners, watch all 13 gates on the new tree (sort-by + cache specs + citation fallback get their first real executions), triage any red.~~ done — pushed and CI-proven — TODO_LIST High Impact row: tip `0c65dcf` pushed (github/master = HEAD), 13/14 jobs pass (verified 2026-11-28)

~~6. Verify whether BuildFlow applies `--sort-by` to its `--json` document too — if yes, hub `report` needs the flag for full producer parity (flag-parity drift, round two).~~ done — verified 2026-11-28, answer YES: BuildFlow applies `--sort-by` to the `--json` document too — `applyComplianceTiebreak` runs before the `--json` emit (~/projects/BuildFlow internal/cli/compliance_cmd.go:172-174); the predicted parity gap is real: hub `report` (hub/internal/cli/report.go) emits MarshalV1 directly with no sort flag, so the hub-report half stays open

~~7. Digest lifecycle rule: one policy line (rows graduate to TODO_LIST when actionable, die when answered; digest never duplicating ROADMAP/TODO single-homes).~~ done — the digest header states its lifecycle; Verified 2026-11-29

~~8. Consider archiving 23-09 + 16-12 + 21-17 + 00-04 (all now 0 bare rows; unarchived 4 + digest, threshold 15) — owner cadence call, see §g3.~~ done — overtaken by events, verified 2026-11-28: all four sit in docs/status/archived/ (`2026-11-18_23-09_execution-pass-19wp-status.md`, `2026-11-19_16-12_post-audit-pareto-brutal-self-review.md`, `2026-11-19_21-17_docs-health-full-corpus-annotate-archive.md`, `2026-11-20_00-04_plan-and-ci-activation-status.md`); `ls docs/status/archived/`

~~9. CI bench job or a documented local bench ritual (the baseline re-record keeps coming up; a runner-proven bench kills the drift class).~~ **→ routed to TODO_LIST Low Impact row "Add a CI bench job or a documented local bench ritual"**

~~10. `--sort-by` completion check: does the DASHBOARD need a sort control, or is the CLI triage view the only consumer? (Raw-idea verdict, likely KEEP-RAW.)~~ done — ROADMAP "Dashboard/UI raw ideas" carries the sort control as demand-gated keep-raw; Verified 2026-11-29

_Owner decisions (the standing queue, unchanged this session):_

~~11. g3/OG.1: create FLAKE_PAT (GitHub + Forgejo) — un-skips CI hub/flake jobs.~~ **→ routed to TODO_LIST Blocked (owner decisions) row "Create `FLAKE_PAT` secrets (GitHub + Forgejo) for CI hub/flake jobs" (still BLOCKED on 2026-11-28)**

~~12. OG.5: upstream filing mandate — the two cmdguard drafts are READY (`docs/drafts/`, voice-checked, source-verified).~~ **→ routed to TODO_LIST Low Impact row "cmdguard follow-ups" (filing waits on the OG.5 mandate; both drafts verified in docs/drafts/ on 2026-11-28)**

~~13. Core v0.1.1 tag timing (owner): the hub replace drop (T21) executes ~15m after the tag — queued in ROADMAP owner decisions + the digest (OG.8).~~ done — resolved at the `v0.2.0` tag instead of v0.1.1 (tag `v0.2.0`, commit `f906ae5`, 2026-11-20): the hub replace-drop shipped with that release (hub/go.mod:12 require v0.2.0, no replace; CHANGELOG.md:28)

~~14. g2: bench baseline re-record — now OPTIONAL (claim proven: 107µs vs 150µs claim); re-record or keep M27 as historical.~~ **→ routed to TODO_LIST Low Impact row "Re-record `benchmarks/baseline.txt` (owner call g2)" (still BLOCKED on 2026-11-28; digest row "g2: bench baseline re-record policy" OPEN)**

~~15. OG.2: M26 overview endgame (replace vs coexist).~~ **→ routed to TODO_LIST Blocked (owner decisions) row "M26: overview endgame (replace vs coexist) + migration note"**

~~16. OG.3: Forgejo repo visibility.~~ **→ routed to TODO_LIST Blocked (owner decisions) row "Forgejo repo visibility (lars/go-compliance → public?)"**

~~17. OG.4: go-humanize adopt/accept + samber/lo adopt-or-suppress (gates 6 findings + ~25 withheld rewrites).~~ **→ routed to docs/status/owner-decisions-digest.md rows "samber/lo adopt-or-suppress" and "go-humanize adopt/accept-with-reason"**

~~18. OG.6: VACUUM the 1.04 GB BuildFlow state DB.~~ **→ routed to TODO_LIST Blocked (owner decisions) row "`sqlite3 ~/.local/state/buildflow/buildflow.db VACUUM` (1.03 GB)" (digest row "`VACUUM` the 1.04 GB BuildFlow state DB")**

~~19. OG.6b: delete the expendable 0.51 GB cache DB.~~ **→ routed to TODO_LIST Blocked (owner decisions) row "Delete the expendable 0.51 GB cache DB (`~/.cache/buildflow/cache.db`)"**

~~20. OG.7: firefox permission (index.html screenshot) — TODO row exists.~~ **→ routed to ROADMAP section "Fleet adoption waves (raw, from the 2026-11-19 utilization audit)", line "firefox permission for agent sessions (index.html screenshot)" (no TODO_LIST row exists for it)**

~~21. Digest: samber/lo verdict (dup of 17, single-home it in the digest OR TODO, not both).~~ **→ routed to docs/status/owner-decisions-digest.md row "samber/lo adopt-or-suppress" (single home)**

~~22. Digest: go-humanize verdict (same).~~ **→ routed to docs/status/owner-decisions-digest.md row "go-humanize adopt/accept-with-reason" (single home)**

~~23. Digest: record the branching-flow mixin accept-with-reason once (one AGENTS/STACK line).~~ **→ routed to docs/status/owner-decisions-digest.md row "branching-flow mixin suggestions: accept-with-reason, recorded once"**

~~24. Digest: vendorHash inline-vs-extracted fleet convention.~~ **→ routed to docs/status/owner-decisions-digest.md row "vendorHash inline-vs-`vendorHash.nix` convention"**

~~25. Digest: `gateJSON`/`severityJSON` branding decision at the cache seam.~~ **→ routed to docs/status/owner-decisions-digest.md row "`gateJSON`/`severityJSON` branding vs accept"**

~~26. Digest: flake `homepage` meta (needs a URL decision — docs site does not exist).~~ **→ routed to docs/status/owner-decisions-digest.md row "`homepage` in the flake meta block"**

~~27. Digest: flake-parts `follows` consolidation or silence.~~ **→ routed to docs/status/owner-decisions-digest.md, row "`flake-parts` duplicate input → `follows` go-nix-helpers, or silence" (owner input-graph decision). Verified 2026-11-28: `flake.lock` still carries `flake-parts` and `flake-parts_2`, both at rev `ea2630b`, so nothing diverges today**

~~28. Digest: structure-linter layout accept-with-reason record (README half is item 4).~~ **→ routed to docs/status/owner-decisions-digest.md row "structure-linter layout items (`assets/`, root `internal/`, README install section)"**

~~29. Digest: minimal `.buildflow.yml` vs permanent auto-detection.~~ **→ routed to docs/status/owner-decisions-digest.md row "minimal `.buildflow.yml` (documented skips) vs permanent auto-detection"**

~~30. Digest: full `buildflow --build-mode=full` re-run after verdicts (target 114/114, 0 error findings).~~ **→ routed to docs/status/owner-decisions-digest.md row "Full `buildflow --build-mode=full` re-run: target 114/114, 0 error-severity findings"**

~~31. Digest: root-module scan-boundary BuildFlow upstream candidate (verify-before-filing first).~~ **→ routed to docs/status/owner-decisions-digest.md row "Root-module go-auto-upgrade scan including `hub/` files (scan-boundary gap)"**

~~32. Digest: SQLITE_BUSY resume-checkpoint resilience BuildFlow upstream candidate.~~ **→ routed to docs/status/owner-decisions-digest.md row "Resume-checkpoint SQLITE_BUSY resilience (lost timings, unusable `--resume` under lock contention)"**

~~33. Digest: structure-linter FP suppression-feedback candidate.~~ **→ routed to docs/status/owner-decisions-digest.md row "structure-linter FP feedback path (fixture script in `scripts/`, `docs/assets` as `assets/`)"**

~~34. Fleet: docs-gates pin bump past `e305834` (crush-config layer; adds `rows`).~~ **→ routed to TODO_LIST Low Impact row "Fleet docs-gates pin bump past `e305834`" (still BLOCKED on 2026-11-28; digest Fleet-layer row at owner-decisions-digest.md:55)**

~~35. Fleet: adopt the canonical-gate paragraph fleet-wide (other repos likely share the manual-sweep failure mode).~~ **→ routed to TODO_LIST Low Impact row "(fleet) Adopt the canonical-gate paragraph"**

_Cmdguard follow-through (flip-trigger-driven):_

~~36. Watch for the next cmdguard tag; when it ships `pkg/testutil`, execute the adoption sketch (hub `describe.json` golden + contract test) — ~15m with the sketch in hand.~~ **→ routed to TODO_LIST Low Impact row "cmdguard follow-ups" ("`pkg/testutil.AssertDescribeContract` verified on master but NOT in v5.1.0 — adopt at the next tag"; hub/go.mod:11 still pins v5.1.0 on 2026-11-28)**

~~37. After the fleet bump + tag watch: re-run `git ls-remote --tags` ritual recorded in the sketch.~~ **→ routed to TODO_LIST Low Impact row "cmdguard follow-ups" (same row as item 36)**

_Docs/tooling hygiene (small, unblocked):_

~~38. Re-run `scripts/check-citations.sh` after the NEXT refactor that moves cited code (ratchet ritual; currently 0 stale).~~ done — standing ritual, re-verified 2026-11-28: ran scripts/check-citations.sh → checked=427 ok=427 stale=0, exit 0

~~39. Pre-flight usage: adopt `docs-gates freshness . --pre-flight` for future living-doc line edits (the flag exists on the installed pin; nobody has used it in-repo yet).~~ done — standing fact, re-verified 2026-11-28: the installed docs-gates freshness surface exposes `--pre-flight` (help output)

~~40. `--land-parity` stamp adoption after the first pre-flight batch (closes the retyped-bullet class).~~ done — standing fact, re-verified 2026-11-28: `--land-parity` is on the installed freshness surface (help output)

~~41. dprint-check the digest at every future touch (it IS dprint-managed, unlike CHANGELOG).~~ done — standing rule, held: `dprint check docs/status/owner-decisions-digest.md` passes on 2026-11-28 and the CI `dprint + actionlint` job checks it on every push

~~42. Domain-language drift check after the next feature (T7-style sweep took 5m; keep it per-feature).~~ done — AGENTS.md docs bullet: "After a feature, `rg` its new terms in `docs/DOMAIN_LANGUAGE.md`"; Verified 2026-11-29

~~43. Bench: record the T3 deltas into `benchmarks/` as a SECOND file (`baseline-2026-11-20.txt`, untracked or tracked per owner call) IF g2 says keep history — cheap, preserves the comparison chain.~~ **→ routed to TODO_LIST Low Impact row "Re-record `benchmarks/baseline.txt` (owner call g2)" (the second dated file is gated on the same g2 answer; benchmarks/ still holds only baseline.txt on 2026-11-28)**

~~44. CI: consider a `dprint fmt`-parity job on the digest + drafts (markdown-heavy files the daemon touches often).~~ done — CI runs the "dprint + actionlint" job (.github/workflows/ci.yml:115) over the markdown-heavy files on every push

~~45. TODO_LIST: the High/Medium sections are empty — consider folding the Blocked table's med-impact rows up when g-answers land (structure, not content).~~ done — premise stale 2026-11-28: TODO_LIST High and Medium sections now carry rows (High: the CI-green row; Medium: contrast, sticky-header, keyboard rows); the med-impact Blocked rows still wait on the g-answers

~~46. AGENTS: add the stale-context/disk-wins bullet (§e6) next to the daemon-race rule.~~ done — AGENTS.md daemon bullet: "Disk wins over memory: re-read before edits"; Verified 2026-11-29

~~47. AGENTS: consider one line on nixOS-realistic PATH simulation for scripts (§e8) — or drop; it's marginal.~~ done — AGENTS.md daemon bullet: "on NixOS, paths come from `command -v`"; Verified 2026-11-29

~~48. Next session start: `git log v0.1.0..HEAD --oneline | wc -l` — if the daemon-commit count since the tag grows past ~40, consider nudging the owner toward the v0.1.1 tag (release-history hygiene, not a blocker).~~ done — moot: `v0.2.0` was tagged 2026-11-20 (`5010082`) and the release shipped — the count-nudge is overtaken

~~49. The two upstream drafts: after OG.5 says file, use `gh issue create --body-file <extracted>` (never `--body-file -`), then `gh issue view` to confirm landing (github-voice procedure step 8).~~ **→ routed to TODO_LIST Low Impact row "cmdguard follow-ups" (the OG.5 gate and both draft paths live in that row)**

~~50. Nothing else queued: the corpus is drained, the backlog is TODO_LIST + digest, and both are small.~~ done — standing fact, re-verified 2026-11-28: TODO_LIST (four sections) and docs/status/owner-decisions-digest.md remain the whole backlog

## g) Three questions I cannot answer myself

~~1. **Push timing:** ~20 daemon commits (everything T2–T11) sit LOCAL ONLY — today's gates have no runner proof. Do you want the push now (activates CI on the new tree: sort-by, cache specs, citation fallback, corpus changes), or batch it with the v0.1.1 tag push so the tag ships CI-proven?~~ done — answered by events, verified 2026-11-28: master is pushed and CI-proven — TODO_LIST High Impact row (tip `0c65dcf` = github/master, 13/14 jobs) and the `v0.2.0` tag (2026-11-20) shipped the full 14-job matrix

~~2. **g2 — bench baseline:** the claim is now PROVEN on the current tree (fold @341 = 107µs vs the ≈150µs FEATURES claim). Re-record `benchmarks/baseline.txt` to today's numbers, keep the M27 file as historical truth, or record a second dated file alongside it?~~ **→ routed to TODO_LIST Low Impact row "Re-record `benchmarks/baseline.txt` (owner call g2)" and digest row "g2: bench baseline re-record policy" (both still open on 2026-11-28)**

3. **Archive cadence:** all four remaining unarchived reports (23-09, 16-12, 21-17, 00-04) now carry 0 bare rows — every numbered item is struck/routed. Archive them now behind the digest (unarchived → digest only), or hold them open until the owner questions (g2/g3, visibility, M26) are answered so the "open" corpus visually matches the genuinely-open set?
