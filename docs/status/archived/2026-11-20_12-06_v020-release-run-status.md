> **Live remainder:** archived 2026-11-28 by the cadence ritual. All open rows were verified
> harvested/routed at archive time (freshness --audit-all + routing +
> annotate green over the corpus); owning sections live in the living
> docs (TODO_LIST.md, ROADMAP.md).

# Status Report: v0.2.0 Release Run — 2026-11-20 12:06 CET

**Session scope:** "Publish a new version!" → go-release skill run on go-compliance (multi-module: core root + hub/).

**VERIFIED this session (with command/artifact):** core+hub `GOWORK=off go build/vet/test -race -count=1` all green; golangci 0+0 both modules; `templ fmt -fail` green; art-dupl "no new clones"; docs-gates 5/5; dprint was clean pre-subagent and is NOW **2 files unformatted**; `nix build .#compliance-hub` converged on new vendorHash `sha256-t1Kx9BVBgHbwRf4nO9Bqwen8eiNm6iAXCEql9oeZHbE=`; `nix flake check` all passed; BD003 brandid-lint exit 0; proxy `@v/list` = `[v0.1.0]`; core exported API v0.1.0→HEAD = 15→15 symbols (additive, via grep over `^(func|type) [A-Z]`).

**NOT verified:** no tag pushed, no proxy v0.2.0 (release NOT published yet); citation gate still RED (stale 30→15, subagent mid-work); CI red on master (latest runs failed on citation gate; a new run is queued on the daemon's partial citation commit); I did NOT run the canonical plain `buildflow` full gate (AGENTS.md calls it canonical; I ran per-tool drill-downs only); stack-drift-check NOT run locally (CI-only in my battery); exit-code probe (75 contract) not re-run.

---

## Session narrative (what happened)

1. Loaded go-release skill + multi-module reference. Counted go.mod files → multi-module shape; checked tag history: **only `v0.1.0` exists, core-only** (hub deliberately untagged; binary via nix).
2. Assessment: 62 commits since v0.1.0; real Go delta = 37 files +1871/−688; hub gained features (filewatcher adoption, `--format`, `--sort-by`, 404/dark-mode/compiled-CSS, sysexits, nosniff). Version call: **v0.2.0** (MINOR; core API verified additive — reporter.go's −208 lines was a pure `FileStore`→filestore.go split, 15 exported symbols before and after).
3. **Discovered CI red on master** (citation gate + css-freshness, broken ~1h before the session by the earlier T2–T11 execution's daemon commits). A red tag commit stays red forever → repair became release-blocking step 1.
4. Fixed css-freshness myself: ran `scripts/regen-ui.sh` (same tailwindcss_4 as CI), regenerated `app.min.css` + `library-custom.css`, daemon committed (199d349).
5. Dispatched `roberto-citation-adjudicator` (write subagent) for the 30 drifted citations across 12 lib reports — root-caused to T9/T11 file splits (reporter.go, cache.go→queries.go, events.go→handler.go, etc.).
6. Found the recorded TODO_LIST row: **"Drop hub `replace` directive — execute with the NEXT core tag"**. This reshaped the plan: bump hub require → tag → THEN drop replace as post-tag commit (avoids the chicken-and-egg of tidy-before-tag).
7. Cut CHANGELOG `[0.2.0] - 2026-11-20` from `[Unreleased]` (empty placeholders left).
8. `go mod edit` hub require v0.1.0 → v0.2.0; tidy both modules zero-diff (go.sum untouched — replace posture confirmed).
9. vendorHash bootstrap ritual: fake hash → `got: sha256-t1Kx9BVB…` → pasted → rebuild converged → `nix flake check` all passed. Core hash (L202) stable as predicted.
10. Full local battery green (see scope line).
11. **Parallel-session collisions observed:** 80afd3a (daemon) mixed MY flake.nix hash with ANOTHER session's `ci.yml` (new brandid-lint job) + `.buildflow.yml` (BD003 opt-in). I pre-verified BD003 locally (exit 0) instead of reverting (unexpected ≠ wrong).
12. Drafted GitHub release notes at `/tmp/release-notes.md`. Fetched proxy baseline (`v0.1.0` only).

## Brutal self-review

**What did I forget?**

- The release-notes draft says "13-job matrix" — the parallel session made it **14** (brandid-lint). The CHANGELOG 0.2.0 section was cut BEFORE their commits, so it misses the brandid gate + the css-regen fix + the citation re-adjudication. A release cut on a live daemon-committed tip is stale the moment another session is active.
- Did not give the citation subagent a **dprint/formatting constraint** — its edits currently leave 2 files unformatted, which will keep the dprint CI job red even after citations pass.
- Did not check for an ACTIVE parallel session before planning (the untracked brutal-self-review status doc in the env snapshot was the tell; the 11:51 `.buildflow.yml` was the confirmation).
- Ran the canonical-gate drill-downs but never plain `buildflow` (the AGENTS.md canonical gate); the 2026-11-18 incident proved manual-green sweeps miss findings.
- `gh run list` came third in my assessment order; CI-red should have been checked first — it invalidates everything else.

**Did I lie?** No. Every green claim above has a command behind it from this session. The one soft claim — "core hash stable as predicted" — was confirmed by `nix flake check` passing, not assumed.

**Ghost systems?** None created. Existing one noticed: `examples/reporter` demos the reporter SDK and is the only consumer-shaped doc for it — fine, wired via docs/guides/integrate.md.

**Split brains found (this session):**

1. hub/go.mod `require v0.2.0` + `replace => ../` + flake `postPatchExtra` sed repointing that replace at `_core_only` — THREE places encoding "how core resolves". The post-tag replace-drop collapses all three (already planned).
2. TODO_LIST says "v0.1.1-class tag", I shipped v0.2.0 — number drift inside a recorded row (class ≠ pin, but the row text is now wrong).
3. CHANGELOG/release-notes "13 jobs" vs ci.yml's 14 jobs.
4. Release notes live in /tmp (ephemeral) while the in-repo CHANGELOG is canonical — after `gh release create` the /tmp copy should die.

**Stupid things we do anyway:** CI has NO tag-triggered workflow — a tag can freeze a tree whose CI state nobody will ever see red-or-green on the tag ref itself; the flake-check CI job silently no-ops without FLAKE_PAT, so vendorHash has ZERO CI coverage (only my local ritual protects it); release prep can never form a clean dedicated commit under the continuous daemon (69bc125 got lucky with 3/3 my files, 80afd3a mixed theirs).

**Fucked up (d) honestly:** Nothing destroyed, no re-tags, no proxy poisoning, no data loss. The genuinely bad: **the tree was NOT release-ready when the user asked** — CI had been red for ~1.5h from earlier sessions, and ~1h into the "publish" run we are still gated on citation adjudication. The release is late because it inherited debt, not because this session broke anything — but it's late.

---

## a) FULLY DONE

| #                                                                                                                                                                   | Item                                                                                              | Evidence                                                               |
| ------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------- |
| ~~1~~ done — stayed fixed: the css-freshness gate is green on CI run 46105857772 (2026-11-28), tool derived from flake.lock                                         | ~~CSS-freshness gate repaired (regenerated `app.min.css` + `library-custom.css`)~~                | ~~committed 199d349; regen rerun byte-stable~~                         |
| ~~2~~ done — shipped as v0.2.0: `git tag -l` shows v0.2.0 (verified 2026-11-28)                                                                                     | ~~Version determination: **v0.2.0 MINOR**~~                                                       | ~~62-commit delta reviewed; core API 15→15 exported symbols verified~~ |
| ~~3~~ done — `## [0.2.0] - 2026-11-20` is CHANGELOG.md:83 today, with the three in-window rows added                                                                | ~~CHANGELOG `[0.2.0] - 2026-11-20` cut, `[Unreleased]` reset with placeholders~~                  | ~~committed 69bc125~~                                                  |
| ~~4~~ done — hub/go.mod requires v0.2.0 (the replace was then dropped entirely, §f14)                                                                               | ~~hub require → `go-compliance v0.2.0` via `go mod edit`~~                                        | ~~committed 69bc125; tidy zero-diff~~                                  |
| ~~5~~ done — hash re-bootstrapped again at the replace-drop (1kgpZQVp…, CHANGELOG.md:36)                                                                            | ~~Hub vendorHash bootstrapped (both build passes + convergence)~~                                 | ~~`nix build` green; hash `t1Kx9BVB…` in flake.nix, committed~~        |
| ~~6~~ done — re-proven rc=0 on 2026-11-24 (docs/status/archived/2026-11-24_21-34_full-readiness-status-a-to-g.md:12)                                                | ~~`nix flake check` ALL PASSED (hub package + core-build + templ-gen + devShell)~~                | ~~command output this session~~                                        |
| ~~7~~ done — re-proven rc=0 on 2026-11-24 (docs/status/archived/2026-11-24_21-34_full-readiness-status-a-to-g.md:13,96)                                             | ~~Full test battery: core+hub build/vet/test `-race -count=1`~~                                   | ~~all ok, sequential~~                                                 |
| ~~8~~ done — golangci 0+0 stands; the canonical buildflow gate went green round 3 (docs/status/archived/2026-11-20_18-12_v020-release-completion-status.md:47)      | ~~Lint: golangci 0 issues both modules; templ fmt -fail; art-dupl no new clones; docs-gates 5/5~~ | ~~all run this session~~                                               |
| ~~9~~ done — the job works on CI: brandid-lint green on runs 44776039902 + 44776935858 (docs/status/archived/2026-11-20_18-12_v020-release-completion-status.md:50) | ~~BD003 brandid gate pre-verified for the parallel session's new CI job~~                         | ~~`go run …brandid-lint@linter/v0.5.1 -rules BD003 .` exit 0~~         |
| ~~10~~ done — landed in-repo as docs/notes/v0.2.0-release-notes.md, matching the live release body                                                                  | ~~GitHub release notes drafted~~                                                                  | ~~`/tmp/release-notes.md`~~                                            |
| ~~11~~ done — fix landed (325c012 + ee20610 + 596d21b); the gate re-verified stale=0 (2026-11-28)                                                                   | ~~Citation drift root-caused and fix dispatched~~                                                 | ~~subagent `roberto-citation-adjudicator`, stale 30→15 and falling~~   |
| ~~12~~ done — superseded by the shipped release: the proxy now serves v0.1.0 and v0.2.0 (fetched 2026-11-28)                                                        | ~~Proxy baseline established~~                                                                    | ~~`@v/list` = v0.1.0 only~~                                            |

## b) PARTIALLY DONE

| #                                                                                                                                                      | Item                                       | State                                                                                      |
| ------------------------------------------------------------------------------------------------------------------------------------------------------ | ------------------------------------------ | ------------------------------------------------------------------------------------------ |
| ~~1~~ done — v0.2.0 published end-to-end: annotated tag f906ae5, GitHub Release, proxy serves v0.2.0                                                   | ~~**The release itself**~~                 | ~~All prep committed (69bc125); NOT tagged, NOT pushed, NOT published~~                    |
| ~~2~~ done — the gate is green: exit 0, checked=427 ok=427 stale=0 (re-run 2026-11-28)                                                                 | ~~Citation gate repair~~                   | ~~30→15 stale; subagent still running; dprint-clean pass still needed after~~              |
| ~~3~~ done — master CI green with true exit capture (runs 44776039902 + 44776935858 success; the tag run's 13/14 caveat documented as fixed-on-master) | ~~CI green-on-tag-commit precondition~~    | ~~Red master; queued run on partial citation commit will fail; need push-after-fix cycle~~ |
| ~~4~~ done — notes fixed to "14 jobs", moved in-repo, matching CHANGELOG and the live release body                                                     | ~~Release-notes accuracy~~                 | ~~Drafted but contains the stale "13 jobs" claim; CHANGELOG missing 3 in-window items~~    |
| ~~5~~ done — executed: hub/go.mod requires v0.2.0 with no replace (eb00cb4, 2026-11-20; §f14)                                                          | ~~hub replace-drop (TODO_LIST row)~~       | ~~Planned + sequenced (post-tag), NOT executed~~                                           |
| ~~6~~ done — landed: replace-drop row ticked DONE and purged (CHANGELOG.md:50); ROADMAP's v0.1.1 line is gone                                          | ~~Post-tag TODO_LIST/ROADMAP row updates~~ | ~~Planned, not started~~                                                                   |

## c) NOT STARTED

| #                                                                                                                   | Item                                                                                                               |
| ------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------ |
| ~~1~~ done — annotated tag v0.2.0 cut and pushed (tag-ref run 44771245828 exists; `git show v0.2.0`)                | ~~Push master (github + forgejo) → CI green → annotated tag `v0.2.0` → push tag both remotes~~                     |
| ~~2~~ done — proxy .info hash f906ae5 == tag (fetched 2026-11-28); pkg.go.dev renders v0.2.0; clean-dir go get rc=0 | ~~Post-push verification: proxy `.info`, pkg.go.dev fetch, clean-dir `go get`~~                                    |
| ~~3~~ done — gh release list: v0.2.0, Pre-release, 2026-11-20T16:15:03Z (--prerelease decided)                      | ~~`gh release create v0.2.0` (notes + `--prerelease` decision pending)~~                                           |
| ~~4~~ done — gh release list: v0.1.0 retro release published 2026-11-24T20:18:41Z                                   | ~~Retro-create v0.1.0 GitHub Release (v0.1.0 shipped tag-only, zero notes on GitHub)~~                             |
| ~~5~~ done — md-go-validator/go.mod:8 and BuildFlow/go.mod:40 require v0.2.0 (read 2026-11-28)                      | ~~Consumer propagation: md-go-validator + BuildFlow bound core at v0.1.0 → bump to v0.2.0 (go-ecosystem-upgrade)~~ |
| ~~6~~ done — canonical buildflow went green pre-tag (8 findings fixed; tag f906ae5 came after)                      | ~~Canonical plain `buildflow` full run (AGENTS.md canonical gate — skipped this session)~~                         |
| ~~7~~ done — docs/notes/release-runbook.md:68 (vendorHash lesson) and :28-31 (protocol); AGENTS.md:201              | ~~AGENTS.md memory updates: require-bump-vendorHash lesson; release-on-live-repo protocol~~                        |
| ~~8~~ done — this §f is fully annotated (2026-11-28) and owner-bound items live as TODO_LIST rows                   | ~~docs-health HARVEST of this report's §f into TODO_LIST (blocked: "wait for instructions")~~                      |

## d) TOTALLY FUCKED UP

Nothing destroyed or corrupted. The honest entries:

1. **Release latency:** ~1h into "publish", still untagged — inherited red CI + live parallel sessions, but the run is objectively late.
2. **The frozen-tag blind spot:** CI never runs on tag refs and flake-check no-ops without FLAKE_PAT — the ecosystem's two hardest invariants (tag CI green, vendorHash correct) have NO mechanical protection. v0.2.0 relies entirely on my local ritual.
3. **Release-notes/CHANGELOG cut on a moving tip** — already stale by one feature (brandid gate).

## e) WHAT WE SHOULD IMPROVE

1. **Pre-flight collision check** for every task on a daemon-committed repo: `git status`, last-3 commits w/ files, recent mtimes, active-session tells BEFORE the first edit. The env snapshot's untracked status doc was the warning; I read it and moved on.
2. **CI-first release ordering:** `gh run list` before anything else; Phase 4.4 exists precisely for this.
3. **Subagent briefs need explicit constraints:** time budget, dprint/format gate, "rerun gate X to exit 0" acceptance. The citation brief had acceptance but not formatting.
4. **Cut release content LAST:** notes/CHANGELOG after all gates and all sessions quiesce — not in parallel with repair work.
5. **Tag-triggered CI** (see §f) so the #1 rule (tag green) is mechanical, not ritual.
6. **Canonical gate discipline:** run plain `buildflow` once before tagging; drill-downs are not a substitute (2026-11-18: manual sweep missed 79 findings).
7. **Questions first, work second** — §g below contains a ship/window decision I guessed at (tag tip as-is, absorbing the parallel session's unreviewed-by-me CI change) when I could have asked.

## f) Up to 50 things to get done next (ordered: in-flight → release path → follow-ups → hardening)

**In-flight (finish before anything else):**

~~1. Citation subagent completes → verify stale=0, exit 0~~ done — the adjudication landed (commits 325c012 + ee20610 + 596d21b, 2026-11-20) and the gate is green today: exit 0, checked=427 ok=427 stale=0 (re-run 2026-11-28), with evidence: git show 596d21b --stat + docs/status/archived/2026-11-20_18-12_v020-release-completion-status.md:48-49, Verified 2026-11-28

~~2. `dprint fmt` pass over the subagent's edited reports (dprint gate currently 2 files unformatted)~~ done — `dprint check` exits 0 over the corpus (verified 2026-11-28); the two unformatted files were formatted on 2026-11-20

~~3. Re-run citation gate + dprint + docs-gates together post-fix~~ done — the post-fix sweep ran green together: canonical buildflow rc=0, docs-gates 10/10 PASS, dprint rc=0 after fmt (2026-11-24), with evidence: docs/status/archived/2026-11-24_21-34_full-readiness-status-a-to-g.md:11-15, Verified 2026-11-28

~~4. CHANGELOG 0.2.0: add the 3 in-window items (brandid-lint gate, css-regen repair, citation re-adjudication)~~ done — `## [0.2.0]` carries all three: the branded-ID gate row, the compiled-CSS pipeline row and the citation-integrity repair row, with evidence: CHANGELOG.md:92,101,114 (inside `## [0.2.0]` at :83), Verified 2026-11-28

~~5. Fix release-notes "13 jobs" → 14, and re-verify every claim against the final CHANGELOG~~ done — docs/notes/v0.2.0-release-notes.md:35 says "CI matrix activated: 14 jobs green" (rg finds no "13 jobs" left) and the notes match the CHANGELOG rows and the live release body, with evidence: rg "13 jobs|14 job" docs/notes/v0.2.0-release-notes.md + CHANGELOG.md:101,113-114, Verified 2026-11-28

~~6. Confirm the parallel session is quiescent (no new daemon commits for ~10 min) before tagging~~ done — the annotated tag was cut 2026-11-20 17:14 after the parallel work was adjudicated, and the ~10-minute quiet window is codified as runbook step 2, with evidence: git show v0.2.0 + docs/notes/release-runbook.md:28-30, Verified 2026-11-28

~~7. Push master to github; watch CI to green (14 jobs); push forgejo for parity~~ done — master pushed and CI ran green with true exit capture (runs 44776039902 + 44776935858 = success; both remotes synced through 3473337), with evidence: gh run view 44776039902 + docs/status/archived/2026-11-20_18-12_v020-release-completion-status.md:55, Verified 2026-11-28

~~8. Create annotated tag `v0.2.0` at the green commit; push tag to both remotes~~ done — annotated tag v0.2.0 exists at f906ae5 ("Release v0.2.0", 2026-11-20 17:14) and its GitHub push is proven by tag-ref run 44771245828 (that run froze 13/14 — css-freshness red at tag time, immutable, documented as fixed-on-master), with evidence: git show v0.2.0 + gh run view 44771245828 + docs/status/archived/2026-11-20_18-12_v020-release-completion-status.md:87, Verified 2026-11-28

~~9. Post-push: proxy `.info` shows v0.2.0 (wait 2–10 min propagation)~~ done — the proxy serves v0.2.0: fetched @v/list = v0.1.0, v0.2.0 and @v/v0.2.0.info Hash f906ae5 == the tagged commit, with evidence: fetch proxy.golang.org/github.com/larsartmann/go-compliance/@v/list and @v/v0.2.0.info, Verified 2026-11-28

~~10. pkg.go.dev fetch trigger + render check~~ done — pkg.go.dev renders the module at v0.2.0, published 2026-11-20 (README, examples, and godoc verified by fetch on 2026-11-28)

~~11. Clean-dir `go get github.com/larsartmann/go-compliance@v0.2.0` (GONOSUMDB='*' then without)~~ done — clean-dir go get rc=0 without GONOSUMDB (proxy checksums; branded-id v0.7.1 + error-family v0.12.0; verified 2026-11-24), with evidence: CHANGELOG.md:35 + docs/status/archived/2026-11-24_21-34_full-readiness-status-a-to-g.md:17-19, Verified 2026-11-28

~~12. `gh release create v0.2.0` with notes — decide `--prerelease` (§g)~~ done — shipped as a pre-release with notes: gh release list shows v0.2.0, Pre-release, 2026-11-20T16:15:03Z; body sourced from docs/notes/v0.2.0-release-notes.md, with evidence: gh release list, Verified 2026-11-28

~~13. Retro-create v0.1.0 GitHub Release so the releases page isn't a hole~~ done — the retro v0.1.0 release exists (gh release list: v0.1.0, Pre-release, 2026-11-24T20:18:41Z; notes at docs/notes/v0.1.0-release-notes.md), with evidence: gh release list + ls docs/notes/, Verified 2026-11-28

**Post-tag (the recorded row):**
~~14. Drop `replace github.com/larsartmann/go-compliance => ../` from hub/go.mod~~ done — hub/go.mod requires v0.2.0 with no replace directive (dropped in eb00cb4, 2026-11-20), with evidence: cat hub/go.mod + docs/status/archived/2026-11-20_18-12_v020-release-completion-status.md:52, Verified 2026-11-28

~~15. `go mod tidy` hub (now resolves core v0.2.0 from proxy; go.sum gains checksums)~~ done — hub/go.sum carries the proxy checksums for go-compliance v0.2.0 (module and /go.mod hashes), with evidence: hub/go.sum:117-118, Verified 2026-11-28

~~16. vendorHash ritual #2 (fake → got → paste → converge) at the hub site~~ done — vendorHash re-bootstrapped at the replace-drop (hash 1kgpZQVp…), `nix flake check` all-green, with evidence: CHANGELOG.md:36 + docs/status/archived/2026-11-20_18-12_v020-release-completion-status.md:52, Verified 2026-11-28

~~17. Simplify flake `postPatchExtra` `_core_only` story (replace-drop makes the sed dead)~~ done — the `_core_only` postPatchExtra is retired; flake.nix injects only the go-daemon `_local_deps` replace now, with evidence: flake.nix:146-152 + rg "_core_only" flake.nix (only the "no _core_only copy needed" comment), Verified 2026-11-28

~~18. Full battery re-run after replace-drop (tests, lint, `nix flake check`)~~ done — hub standalone `-race` green and `nix flake check` "all checks passed" post-replace-drop; canonical buildflow re-proven rc=0 on 2026-11-24, with evidence: docs/status/archived/2026-11-20_18-12_v020-release-completion-status.md:5,52 + docs/status/archived/2026-11-24_21-34_full-readiness-status-a-to-g.md:11-13, Verified 2026-11-28

~~19. Update the flake comment about "replace => ../ resolves core in-tree" (now lies)~~ done — the comment now reads "The hub resolves core v0.2.0 from the module proxy (replace dropped at the v0.2.0 release); no _core_only copy needed", with evidence: flake.nix:149-150, Verified 2026-11-28

~~20. STACK.md decision-log entry for the replace-drop~~ done — recorded 2026-11-28 in the STACK.md decision log ("The hub consumes the released core, not a replace"), together with the stale wiring note

~~21. AGENTS.md Module Rules rewrite: go-daemon/_local_deps + replace wiring text goes stale~~ superseded by docs/status/archived/2026-11-20_18-12_v020-release-completion-status.md — its §f15 carries the same item

~~22. TODO_LIST: tick the replace-drop row (also fix its "v0.1.1-class" text → done-as-v0.2.0)~~ done — the row was ticked DONE at the v0.2.0 tag and purged from TODO_LIST in the 2026-11-27 DONE-row purge (no replace-drop row remains), with evidence: CHANGELOG.md:50, Verified 2026-11-28

~~23. ROADMAP: update the "core v0.1.1 tag" owner-decision line to shipped-v0.2.0~~ done — no "v0.1.1" text remains in ROADMAP.md or TODO_LIST.md (rewritten in the post-release doc sweep), with evidence: rg -n "v0.1.1" ROADMAP.md TODO_LIST.md (0 hits), Verified 2026-11-28

~~24. go.work: re-verify `use .` + `use ./hub` still keeps local dev live post-replace (it should)~~ done — go.work is `use .` + `use ./hub`; workspace mode resolves the core to the working tree while hub/go.mod (no replace) resolves v0.2.0 from the proxy under GOWORK=off, with evidence: go.work:4-5 + docs/status/archived/2026-11-20_18-12_v020-release-completion-status.md:145, Verified 2026-11-28

~~25. Exit-code contract probe: `compliance-hub report --db /nonexistent/x.db; echo $?` → 75~~ done — re-run on the released binary: nix run .#compliance-hub -- report --db /nonexistent/x.db exits 75 (un-piped capture), with evidence: docs/status/archived/2026-11-20_18-12_v020-release-completion-status.md:121, Verified 2026-11-28

~~26. Built-binary smoke: `nix build .#compliance-hub && ./result/bin/compliance-hub --help`~~ done — the nix-built binary runs end-to-end: `compliance-hub report --source file` rc=0 on recorded fleet evidence (2026-11-24), the exit-code probe via nix run exits 75 (2026-11-28), and the deployed unit built from the committed tree is active, with evidence: systemctl --user is-active compliance-hub + docs/status/archived/2026-11-24_21-34_full-readiness-status-a-to-g.md:22-23, Verified 2026-11-28

**Consumer + docs propagation:**
~~27. md-go-validator bump to core v0.2.0 (go-ecosystem-upgrade)~~ done — the sibling repo requires go-compliance v0.2.0, with evidence: rg "go-compliance" /home/lars/projects/md-go-validator/go.mod (go.mod:8), Verified 2026-11-28

~~28. BuildFlow core binding bump v0.1.0 → v0.2.0~~ done — the sibling repo requires go-compliance v0.2.0, with evidence: rg "go-compliance" /home/lars/projects/BuildFlow/go.mod (go.mod:40), Verified 2026-11-28

~~29. README install/`go get` snippets → v0.2.0~~ done — README.md:7-8 and README.md:25 carry `go get github.com/larsartmann/go-compliance@v0.2.0`, with evidence: rg -n "v0.2.0" README.md, Verified 2026-11-28

~~30. docs/guides/integrate.md version references~~ done — the guide pins no core version (rg for v0.1.0/v0.2.0 = 0 hits; git log -S'v0.1.0' on the file is empty, so it never carried one — nothing to bump); its evidence-path defaults were aligned with the README on 2026-11-27, with evidence: rg "v0.1.0|v0.2.0" docs/guides/integrate.md + CHANGELOG.md:32, Verified 2026-11-28

~~31. FEATURES.md CI-gate row → 14 jobs~~ done — FEATURES.md:60 carries the 14-job matrix row (branded-ID, tag re-runs on v*, FLAKE_PAT skip), with evidence: FEATURES.md:60, Verified 2026-11-28

~~32. AGENTS.md: record require-bump-vendorHash lesson (modules.txt version string flips hub hash; core hash stable)~~ done — recorded: docs/notes/release-runbook.md:68 ("vendorHash after ANY root-module Go-file edit"), AGENTS.md:201, and scripts/pre-release-check.sh:152 gates it, with evidence: docs/notes/release-runbook.md:68 + AGENTS.md:201, Verified 2026-11-28

~~33. AGENTS.md: record release-on-live-repo protocol (collision check, cut-last, CI-first)~~ done — the protocol lives in docs/notes/release-runbook.md: the ~10-minute quiet window (:28-30), "Watch CI green on the tip commit BEFORE tagging" (:31), "Tag and push BOTH remotes" (:46), with scripts/pre-release-check.sh encoding the same gates, with evidence: docs/notes/release-runbook.md:28-31,46, Verified 2026-11-28

~~34. docs-health HARVEST of this report's §f into TODO_LIST/ROADMAP~~ done — the harvest exists: this §f is fully annotated (every item struck, 2026-11-28) and its owner-bound items live as rows today (FLAKE_PAT secrets, bench g2, cmdguard follow-ups, docs-gates pin bump, Forgejo visibility), with evidence: TODO_LIST.md:36-38,54-55 + this file's §f, Verified 2026-11-28

~~35. Verify release-notes claims == CHANGELOG exactly (no invented claims shipped)~~ done — docs/notes/v0.2.0-release-notes.md rows (citation gate :27, humanize :30, 14-job CI matrix :35) match the `## [0.2.0]` CHANGELOG rows, and the in-repo notes file is the single source for the live release body, with evidence: docs/notes/v0.2.0-release-notes.md:27,30,35 + CHANGELOG.md:101,113-114 + docs/status/archived/2026-11-20_18-12_v020-release-completion-status.md:176, Verified 2026-11-28

**Hardening (release machinery):**
~~36. Add tag-triggered CI workflow (`on: push: tags: v*`) running the battery on the frozen tag~~ done — .github/workflows/ci.yml:15 declares `tags: ["v*"]`; tag pushes re-run the matrix (the v0.2.0 tag run 44771245828 exists), with evidence: .github/workflows/ci.yml:15, Verified 2026-11-28

~~37. Investigate FLAKE_PAT: deliberate absence or missing secret? If added, hub vendorHash gains CI coverage~~ **→ routed to TODO_LIST Blocked (owner decisions) row "Create `FLAKE_PAT` secrets (GitHub + Forgejo) for CI hub/flake jobs"**

~~38. Make the stack-drift-check + exit-code probe part of my local battery script (CI-only today)~~ superseded by docs/status/archived/2026-11-20_18-12_v020-release-completion-status.md — its §f47 carries the same item

~~39. Run plain `buildflow` canonical gate once pre-tag (this session's skipped step)~~ done — the canonical gate ran green before the tag: plain buildflow surfaced 8 error findings, the fixes landed (ffade0e, 061ab8f, 7322b07), round 3 was green, and tag f906ae5 (2026-11-20 17:14) came after them, with evidence: docs/status/archived/2026-11-20_18-12_v020-release-completion-status.md:47,91 + git show v0.2.0, Verified 2026-11-28

~~40. Release runbook doc: distill this session into docs/notes/release-runbook.md (collision check → CI first → battery → tag → post-push → replace-drop)~~ done — docs/notes/release-runbook.md exists ("distilled from the v0.2.0 run (2026-11-20)"), with evidence: ls docs/notes/release-runbook.md, Verified 2026-11-28

~~41. Consider a `scripts/pre-release-check.sh` in-repo (the go-release skill assumes one; this repo has none)~~ done — scripts/pre-release-check.sh exists (177 lines, pre-flight + --verify halves, shellcheck-clean), with evidence: ls scripts/pre-release-check.sh + docs/status/archived/2026-11-24_21-34_full-readiness-status-a-to-g.md:92, Verified 2026-11-28

~~42. Baseline-vs-ratchet hygiene: after replace-drop moves cited code again, rerun check-citations (accept-directives are line-proximity fragile)~~ done — the ratchet re-ran green well after the 2026-11-20 replace-drop: bash scripts/check-citations.sh exits 0 with checked=427 ok=427 stale=0 (re-run 2026-11-28), with evidence: docs/status/archived/2026-11-20_18-12_v020-release-completion-status.md:48, Verified 2026-11-28

~~43. Tag-watch: check go-daemon/go-filewatcher for new tags → executed-addenda to lib reports (AGENTS.md hook)~~ superseded by docs/status/archived/2026-11-20_18-12_v020-release-completion-status.md — its §f27 carries the same item

~~44. cmdguard DescribeContract sketch still gates on unpublished cmdguard tag (upstream watch)~~ superseded by docs/status/archived/2026-11-20_18-12_v020-release-completion-status.md — its §f24 carries the same item

~~45. Benchmark re-record decision (107µs vs 127µs baseline; owner g2 call, evidence already in CHANGELOG)~~ **→ routed to TODO_LIST Low Impact row "Re-record `benchmarks/baseline.txt` (owner call g2)"**

~~46. Decide Forgejo release mirroring (releases exist on GitHub only today; §g)~~ superseded by docs/status/archived/2026-11-24_21-34_full-readiness-status-a-to-g.md — its §f16 carries the same item

~~47. Sum-check `.buildflow.yml` under dprint (yml formatting; landed mid-session from parallel work)~~ done — dprint.json carries the pretty_yaml plugin (so .buildflow.yml is in scope) and `dprint check .buildflow.yml` exits 0 today, with evidence: dprint check .buildflow.yml, Verified 2026-11-28

~~48. Consider pinning CI to `--all-systems` flake check or an aarch64 runner eventually (current check omits both darwin/arm64)~~ superseded by docs/status/archived/2026-11-20_18-12_v020-release-completion-status.md — its §f22 carries the same item

~~49. Retire /tmp/release-notes.md into the release object (single source: CHANGELOG → notes)~~ done — /tmp/release-notes.md is gone (ls: No such file or directory) and the single source is in-repo: docs/notes/v0.2.0-release-notes.md matches the live v0.2.0 release body, with evidence: ls /tmp/release-notes.md + docs/status/archived/2026-11-20_18-12_v020-release-completion-status.md:176, Verified 2026-11-28

~~50. Post-release: annotate THIS report + the release-run status into docs-health cadence~~ done — this §f is now fully annotated (every item struck with a verdict, 2026-11-28 docs-health pass), as the completion report's §f31 records, with evidence: this file's §f + docs/status/archived/2026-11-20_18-12_v020-release-completion-status.md:168, Verified 2026-11-28

## g) Questions I can NOT figure out myself

1. **Ship window:** The parallel session's brandid-lint job + `.buildflow.yml` landed mid-release. Tag v0.2.0 with them included (I verified BD003 green locally), or hold the tag until that session confirms it's done? I cannot see whether their work is finished.
2. **GitHub Release semantics for 0.x:** fleet convention — `--prerelease` flag on all v0.x (go-release skill default), or full release? v0.1.0 shipped tag-only with no release object, so there is no precedent to follow.
3. **Replace-drop timing:** execute the recorded TODO_LIST row (drop hub replace, vendorHash ritual #2, flake simplification) immediately in THIS session right after tagging, or leave it for a fresh session? The row says "execute with the NEXT core tag" — that moment is now, but it's a second hash-bootstrap cycle and a flake edit 30 minutes after a release.
