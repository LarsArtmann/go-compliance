# Status: TODO sweep executed, 21 items landed in the tree, release blocked on commits (2026-12-06 10:38 CET, first written 07:47)

**Scope line.** This report describes go-compliance at HEAD `503447c` (2026-12-05
18:11) plus the UNCOMMITTED working tree on top of it (35 entries in
`git status --short` at 10:38; this report is one of them). It covers the
session of 2026-12-05 18:04 to 2026-12-06 10:38 CET, which ran the TODO_LIST as
a manager-only sweep (subagents on zai, one item per prompt) after the owner's
"get it all done and release v0.1.0". It is one report, updated at 10:38 with
the pma-daemon result that arrived after the first write. It reports only what
this session did and noticed. Nothing in this report is committed, pushed,
tagged or deployed.

**Release premise correction.** `git tag` shows `v0.1.0` (2026-11-19) and
`v0.2.0` already exist. A v0.1.0 release cannot be cut. The pending owner-gated
release is v0.2.1; it was NOT prepared (no CHANGELOG section, no notes file).

**Verified this session (command or artifact per claim):**

- Canonical gate: `buildflow` rc=69, 93/109, "110 success, 1 failed" at the
  uncommitted tree. Red causes: nix steps fail with "Path
  'scripts/battery.sh' ... is not tracked by Git" (the daemon did not commit
  the untracked file); `docs gate annotate` and `docs gate audit-all` red
  (not diagnosed: `~/go/bin/docs-gates` does not exist on this host, contrary
  to AGENTS.md; this report itself adds an unarchived report).
- pma-daemon (projects-management-automation): `go build ./...`, `go vet`,
  `go test -p 1 -count=1 ./...` rc 0; `golangci-lint run` rc 1 on one finding
  in a file the subagent did not touch. buildflow and `nix build` NOT run (four
  buildflow processes were running; the vendorHash is stale after the edit).
- Per-item gates are listed in section a) and were run by the owning subagent
  with true exit codes; the coordinator did not re-run them.
- Not run after the sweep: `nix flake check`, `nix run .#battery`, the full
  hub `-race` suite, `scripts/screenshot.sh` (it was green inside the
  dashboard item only), `docs-gates run .`, `scripts/check-citations.sh`
  after the last doc edits beyond the go-datastar fix (443 checked, stale=0).

---

## a) Fully done (in the working tree, uncommitted)

| Item                                                                                                        | Evidence                                                                                                                                                                                                                   |
| ----------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| ~~FEATURES.md flake row note (`_core_only` retirement)~~                                                    | FEATURES.md:60; `dprint check` rc 0; `rg _core_only flake.nix` no hits                                                                                                                                                     |
| ~~CONTRIBUTING.md "Fork and Pull Requests" (cmdguard flag structs, STACK.md decision log)~~                 | CONTRIBUTING.md:42-64, 68 lines; dprint rc 0; pattern verified in hub/internal/cli/flags.go, app.go, STACK.md                                                                                                              |
| ~~docs/notes/federation-interop.md readiness sweep~~                                                        | five checks named from hub/internal/cli/health.go, plus the conditional sixth `evidence-watch`; dprint rc 0                                                                                                                |
| ~~health.go: one `ageCheck` factory for refresh-freshness and discovery~~                                   | hub/internal/cli/health.go:167-190, call sites :86 and :102; build, vet, `-race` cli package, golangci-lint all rc 0; art-dupl shows no clone                                                                              |
| ~~Dashboard raw palette classes replaced by semantic tokens~~                                               | 24 `--color-*` tokens in app.css `@theme`; severities.go, summary.go, view.go, rows/summary/view.templ; templ generate, regen-ui.sh, dashboard `-race`, lint, `scripts/screenshot.sh` all rc 0                             |
| ~~scripts/pre-release-check.sh smoke step (nix build, `serve --help`, report probe 75)~~                    | pre-release-check.sh:168-185; bash -n and shellcheck rc 0; throwaway run built the hub, report rc 75                                                                                                                       |
| ~~Tag-watch addenda go-daemon v0.5.0 and go-branded-id~~                                                    | docs/review/libs/go-daemon.md:172-246, go-branded-id.md:57-110; dprint rc 0; note: go-branded-id is pinned at v0.7.1 in both go.mod files, the v0.8.0 premise was wrong                                                    |
| ~~check-citations.sh: scope to docs/status and docs/guides, sibling-checkout verification~~                 | scripts/check-citations.sh; run prints `checked=443 ok=443 stale=0 external-verified=144`; shellcheck rc 0                                                                                                                 |
| ~~Two stale citations repaired; go-datastar audit row 6 corrected (ringStore adopted 2026-11-19)~~          | go-error-family.md:29, go-datastar.md:23/49/134; row 6 Missed -> Fully, score 58 -> 67, addendum 2026-12-05; stale=0                                                                                                       |
| ~~Benchmark ritual: scripts/bench.sh, benchmarks/README.md, runbook note~~                                  | bash -n, shellcheck, dprint rc 0; real run rc 1 (all 7 benchmarks "regressed" 95 to 999 percent at box load 100+, B/op and allocs/op identical to baseline)                                                                |
| ~~21-25 plan tables annotated (T1-T11, OG)~~                                                                | docs/planning/2026-11-19_21-25_corpus-drain-ci-activation-pareto-plan.md:101-113; writer `check-rows` rc 0; dprint rc 0; OG row written by hand (writer cannot key `OG`)                                                   |
| ~~AGENTS.md: replay recipe, trip-wire mutation rule, session rituals, bench lines~~                         | AGENTS.md lines 24-25, 42, 159-166, 185-201; 218 lines (limit 220 by `wc`, 219 by the linter's count); `buildflow -s go-structure-linter -q` rc 0                                                                          |
| ~~FileSource spec hardening (sliding TTL, concurrent readers, example, hermetic backoff)~~                  | adapter_backoff_test.go (the specs moved there from adapter_test.go at `5811036`), example_backoff_test.go; 112 specs green under `-race`; golangci-lint 0 issues; mutation A and B both RED; adapter.go identical to HEAD |
| ~~FLAKE_PAT gating claims corrected in FEATURES.md, live-architecture.md, STACK.md, AGENTS.md~~             | `rg FLAKE_PAT .github/workflows/ci.yml` no hits; AGENTS.md:205 now "four hash sites"; dprint rc 0                                                                                                                          |
| ~~Cross-repo: library-policy flake input go-compliance v0.1.0 -> v0.2.0, vendorHash re-derived~~            | /home/lars/projects/library-policy flake.nix:95, :146; `nix build .#default --no-link` rc 0; uncommitted there                                                                                                             |
| ~~Cross-repo: crush-config references/lessons.md (TODO_LIST-edit lesson, timing-spec lesson)~~              | /home/lars/projects/crush-config references/lessons.md:2332-2338; dprint rc 0; uncommitted there                                                                                                                           |
| ~~Cross-repo: canonical-gate paragraph in sibling AGENTS.md files~~                                         | 67 repos edited, 6 already compliant, rest skipped with reasons; uncommitted in each repo                                                                                                                                  |
| ~~Flake: system list x86_64-linux, aarch64-linux, aarch64-darwin plus evaluation-only `all-systems` check~~ | flake.nix:58-68, :190-279 (+115 lines); `nix flake show --all-systems` rc 0; darwin packages, checks and devShell evaluate rc 0                                                                                            |
| ~~scripts/battery.sh plus flake app `apps.battery`~~                                                        | 9 checks, real run `battery: 9 passed, 0 failed` rc 0 in 41 s; shellcheck rc 0; flake.nix +7 lines                                                                                                                         |
| ~~FileSource flake red replay~~                                                                             | inconclusive: old spec body (hub/internal/cli/watcher_internal_test.go, fix commit `73e0651`) 0 red in 5 loaded runs, new body 0 red in 5; worktree removed, no load leaked                                                |

## b) Partially done

| Item                                                                                      | State                                                                                                                                                                                                                                                                                                                                                                                                                                               |
| ----------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| pma-daemon: one commit per path group instead of one bundle (code done, gates incomplete) | pma-daemon/committer/group.go (new), committer.go at lines 256, 386, 413 and 641, config `commit.group_window` default 90s, 15 new tests green; uncommitted; buildflow and `nix build` not run, vendorHash stale; lint rc 1 on a foreign file; the subject format is unchanged (go-taskqueue anchors on it), each group commit adds an `Auto-Commit-Group: <label>` trailer; a dirty window can now yield several commits and one AI call per group |
| `nix run .#battery` and `nix build .#checks.x86_64-linux.all-systems`                     | both blocked by the untracked `scripts/battery.sh` (nix: "not tracked by Git"); evaluation of the app attribute is therefore unproven                                                                                                                                                                                                                                                                                                               |
| library-policy `nix flake check`                                                          | rc 1 on `checks.x86_64-linux.quality` (god-function gate, 61 violations vs baseline 58 in Go files the subagent did not touch); not confirmed pre-existing, other checks not reached                                                                                                                                                                                                                                                                |
| Canonical gate                                                                            | rc 69 at the tree: nix steps (untracked file), `docs gate annotate`, `docs gate audit-all`                                                                                                                                                                                                                                                                                                                                                          |
| Dashboard token sweep                                                                     | one raw palette class remains by design: summary_test.go:112 asserts the library chip's own unpressed class                                                                                                                                                                                                                                                                                                                                         |
| FileSource hardening                                                                      | the older spec `backs off repeated reads of a missing file` (adapter_test.go:93) overlaps the new hermetic spec and was left; the example is `ExampleFileSource_WithMissingBackoff` because `ExampleWithMissingBackoff` fails `go vet`                                                                                                                                                                                                              |
| Leftover                                                                                  | `.crush/newspecs.txt` (empty scratch file) could not be trashed (`trash` rc 74, cross-volume); still present                                                                                                                                                                                                                                                                                                                                        |

## c) Not started

- Release v0.2.1: CHANGELOG `## [0.2.1] - <date>` section, `docs/notes/v0.2.1-release-notes.md`, `scripts/pre-release-check.sh v0.2.1`, CI green watch, tag, both remotes, GitHub release, `--verify`.
- TODO_LIST.md rewrite: 19 rows are done in the tree and not struck; 3 rows carry stale premises (FLAKE_PAT secrets row, go-branded-id v0.8.0 row, health.go "baseline covers them" claim).
- CHANGELOG `[Unreleased]` entries for this session's work.
- AGENTS.md: `nix run .#battery` line and the all-systems fact are not recorded.
- `rg` of new terms in docs/DOMAIN_LANGUAGE.md (battery, age check, semantic tokens).
- `nix flake check`, full hub `-race` suite, `scripts/screenshot.sh` on the final tree, `docs-gates run .`, archiving this report.
- TODO rows left untouched: exit-code probe on a released archive binary (blocked on release artifacts); bench `--record` (owner call g2); every BLOCKED row (SystemNix, producer single-writer, M26, FLAKE_PAT, Forgejo visibility, VACUUM, cache DB deletion, LAN-trust sign-off, v0.2.1 tag itself).

## d) Totally fucked up

- **Nothing is committed.** The auto-commit daemon's last commit is `503447c` at 2026-12-05 18:11; 16.5 hours later 35 entries sit uncommitted here, plus 67 sibling AGENTS.md edits, library-policy (3 files), crush-config (1 file) and pma-daemon (11 modified, 2 new; the tree there also holds another actor's dirty files: flake.lock, a second CHANGELOG entry, batch.go, buildgate.go, flush.go, gatestamp_test.go). No `pma` commit process was visible to `pgrep`. Every "done" in a) exists only in working trees.
- **Usage limit.** Three subagents died at the 5-hour zai limit (FileSource specs, battery, fleet sweep) and left partial edits in the tree for 6h40m; they were resumed and finished, but the session stalled.
- **Wrong premises in the TODO rows I dispatched without checking first:** `go-commit` is not the daemon (it is `projects-management-automation/pma-daemon`); the FileSource flake fix lives in `hub/internal/cli`, not core; go-branded-id is pinned at v0.7.1, not v0.8.0; no art-dupl baseline entry ever covered the health.go bodies; the FLAKE_PAT CI gating no longer exists.
- **Benchmarks were run at load 100+** (my dispatch), so `scripts/bench.sh` has never had a meaningful green run.
- **The requested release cannot exist** (v0.1.0 already tagged); I did not stop to ask and spent the session on the TODO sweep instead.

## e) What we should improve

- Verify each TODO row's premise with one `rg` before dispatching; five of ~25 rows were stale.
- Check the daemon is alive (`git log -1`, `pgrep`) before a long sweep; an untracked new file blocks nix and the whole release path.
- Subagent prompts should name the load budget: no benchmark or timing-sensitive run while load is above ~20.
- check-citations.sh sibling verification still "verifies" same-basename files in the wrong library (go-atomic-write `plugin.go` -> samber-do-auditlog, go-sse `store.go` -> go-datastar); restrict by module path prefix.
- The art-dupl CI-form check reports 5 new clone groups against a 3-entry baseline locally (v0.9.1 vs CI's v0.10.0); one group is in dashboard templ files this session touched. Ratchet or accept before CI decides.
- `.buildflow.yml` opts into shfmt; the buildflow log shows shfmt rewriting a `fail()` helper in a script. Which script was not confirmed. Run `buildflow --fix` once the tree is committed.
- AGENTS.md names `~/go/bin/docs-gates` as the only working docs-gates binary; it is absent, so the two red docs gates cannot be diagnosed from this host until the binary is rebuilt or the path in AGENTS.md is corrected.
- pma-daemon: the grouping has no path-prefix-to-actor tier (the config has none), an untracked new directory counts as one entry, and a group pre-staged before a failing AI call stays staged until the next whole-tree commit.
- TODO_LIST.md is formatter-padded; strike rows with asserted replaces only (the lesson written into crush-config this session).

## f) Next (ranked)

1. Decide the commit path (question 2); commit this tree, library-policy, crush-config and the 67 sibling AGENTS.md edits.
2. Fix `docs gate annotate` and `docs gate audit-all` findings (run `docs-gates annotate .` and `docs-gates freshness . --audit-all`).
3. Re-run `buildflow` to green on the committed tree.
4. `nix flake check` (now includes `all-systems`), `nix run .#battery`.
5. Cut CHANGELOG `[0.2.1]` and `docs/notes/v0.2.1-release-notes.md`.
6. `scripts/pre-release-check.sh v0.2.1` through every stage, including the new smoke step.
7. CI green watch on the tip, then tag v0.2.1, push both remotes, GitHub release, `--verify`.
8. Rewrite TODO_LIST.md: strike the 19 done rows with evidence, correct the 3 stale-premise rows.
9. pma-daemon: refresh the vendorHash (`buildflow -s nix-hash-fix --fix`, no other buildflow running), run the full gate, review the grouping change, then decide on redeploy.
10. library-policy: confirm the `quality` check failure predates the pin bump; fix or baseline it.
11. AGENTS.md: add `nix run .#battery`, the three-system flake list, the all-systems check (stay under 220 lines).
12. DOMAIN_LANGUAGE.md: add Battery, Age check, Semantic color token if the `rg` shows them missing.
13. Full hub `-race` suite and `scripts/screenshot.sh` on the final tree.
14. Empty-fleet harness run (`SHOTS_EVIDENCE=... ALLOW_EMPTY=1 scripts/screenshot.sh`) before any deploy.
15. Redeploy the hub (`scripts/deploy-hub.sh`) so the dashboard tokens ship.
16. Exit-code probe on the released v0.2.1 archive binary (unblocks that TODO row).
17. Ratchet `.art-dupl-baseline.json` or add accepts for the 5 new clone groups.
18. Restrict check-citations.sh sibling lookup by module path prefix.
19. Merge or delete the overlapping backoff spec at adapter_test.go:93.
20. ~~Remove `.crush/newspecs.txt`.~~ done 2026-12-06 (trashed into a user-owned trash directory on the same volume, `/mnt/hot/crush/.Trash-1000`, because the volume root refuses a `.Trash-1000`)
21. Re-run `scripts/bench.sh` on a quiet box; decide `--record` (owner call g2).
22. Adopt `ClassifyTransportError` in the discovery error path (go-daemon addendum recommendation).
23. Correct go-daemon.md body lines that still say v0.4.1 pseudo-version (header says v0.5.0).
24. Bump go-branded-id v0.7.1 -> v0.8.0 in a routine dependency sweep (no API change).
25. library-policy god-function gate: 3 new functions over 30 lines.
26. Sibling repos skipped for line caps (index, pim-sync, webphone, go-structure-linter, docs-gates, go-health, graph-features-language, journal, lead-engineer, pbx-lens, smart-configs): add the gate paragraph after a slimming pass.
27. Siblings skipped because AGENTS.md was modified by another actor (ai-meter, cqrs-htmx, crm-stage-reasons2, go-appkit, go-htmx, go-service-template, google-domain-detector, library-policy): revisit once committed.
28. bimi-lens AGENTS.md line 15 says "No .buildflow.yml exists yet" while one exists.
29. bank-sync and wise-go: decide whether the gate paragraph belongs in AGENTS/*.md.
30. `--all-systems` real build coverage: a macOS runner or a documented statement that darwin is evaluation-only.
31. CI bench job (the ritual is local only today).
32. Tag-watch: post-tag commits in go-daemon (32) and go-branded-id (5) are unreviewed.
33. Evidence-watch readiness check: integrate.md and the contract test pin five checks while a live serve can show six.
34. hub `serve` inherits all seven report/table flags through embedded `QueryFlags` (noticed in CONTRIBUTING work); decide if intended.
35. TODO_LIST: route the cmdguard `Nd` codec and lint-bug drafts (still waiting on OG.5).
36. Blocked rows needing an owner word: SystemNix, producer single-writer, M26, Forgejo visibility, VACUUM, cache DB deletion, LAN-trust sign-off.
37. Check CI's docs-gates build (`nix run github:Artmann-Technologies/docs-gates`) against the local one before pushing.
38. `flake.lock` was already modified before this session (12 lines); confirm it is another actor's and intended.
39. Verify `scripts/regen-ui.sh` artifacts are byte-stable after commit (css-freshness gate).
40. Archive this report into docs/status/archived after harvest.

## g) Owner questions

1. **Version.** v0.1.0 is already tagged (as is v0.2.0). Cut v0.2.1 from this tree, or a different version?
2. **Commits.** The auto-commit daemon has committed nothing since 2026-12-05 18:11 and the release path needs a clean, pushed tree across four repos plus 67 AGENTS.md edits. May I commit and push myself, or do you restart the daemon?
3. **pma-daemon.** The per-path-group commit change is written and unit-tested in projects-management-automation (uncommitted, vendorHash stale). Deploy and restart the live daemon once its full gate is green, or leave it as code only?
