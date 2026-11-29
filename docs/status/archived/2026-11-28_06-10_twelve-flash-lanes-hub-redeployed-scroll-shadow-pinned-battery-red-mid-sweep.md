> **Live remainder:** archived 2026-11-28 by the cadence ritual. All open rows were verified
> harvested/routed at archive time (freshness --audit-all + routing +
> annotate green over the corpus); owning sections live in the living
> docs (TODO_LIST.md, ROADMAP.md).

# Twelve flash lanes, hub redeployed, scroll shadow pinned, battery red mid-sweep (2026-11-28)

**Scope line.** This report describes go-compliance at HEAD `0194108`
(`git rev-parse --short HEAD`, run 06:10 CET; `github/master` is 17 commits
behind the local tip; three files modified and uncommitted: `STACK.md`, the
2026-11-19 21-17 report, the 2026-11-20 18-12 report), templ-components at
`bb6b3197` (11 modified files and one untracked file, uncommitted),
library-policy at `aef79b1` (`docs/reports/fleet-compliance.md` modified),
BuildFlow at `9a5d336a3` (clean), project-discovery-daemon at `ac8e04f`
(`TODO_LIST.md` modified), and md-go-validator at `c6e8303` (clean). It
covers the session of 2026-11-28 04:51 to 06:10 CET, which resumed the list
of
`docs/status/archived/2026-11-28_04-44_css-gate-green-empty-fleet-defect-fixed-thirty-items-resolved-cadence-red.md`
after the owner's "get shit done, use subagents on z.ai GLM-5.3-flash" and
stopped at the owner's order for this report. Against the tip that report
described (`93272b5`, the first commit of this session), 22 files changed
(+861, -959), all committed by the daemon. Eight write subagents were still
running when this was written.

> **Addendum (09:05 CET).** All eight stopped at about 06:20 on the
> provider's five-hour usage limit (`Usage limit reached for 5 hour. Your
> limit will reset at 2026-11-28 15:47:05`); none filed a report. Their
> files hold whatever each had written by then: five archive lanes (16-12,
> 21-17, 11-29, 11-30, 22-27, 16-58, 18-12), the living-docs lane, the
> templ-components repair and the discovery worktree fix. By 09:03 the
> daemon had pushed every go-compliance commit (`github/master` equals
> HEAD `24aa932`); templ-components still held the 11 modified files
> uncommitted, project-discovery-daemon a modified `TODO_LIST.md`, a
> modified `scripts/admin-qa-cdp.mjs` and an untracked
> `worktree_discovery_test.go`.

**Verified in this session (command, result):**

- Twelve write subagents on provider `zai`, model `glm-5.3-flash`, started
  05:05 CET: seven archive lanes over nine reports, one living-docs lane,
  templ-components repair, BuildFlow comments, library-policy snapshot,
  discovery worktree fix. Four had reported at 06:10 (23-09, 00-04,
  BuildFlow, library-policy); the status view showed about $1.67 of spend
  in total.
- Empty-fleet harness before the deploy (05:20):
  `SHOTS_EVIDENCE=/tmp/cprobe/empty-evidence.json SHOTS_DISCOVER_PATHS=
  ALLOW_EMPTY=1 bash scripts/screenshot.sh` → `screenshot harness OK: 4
  views`, `rows=0 rowDisplay=table-row-group`, rc=0.
- `bash scripts/deploy-hub.sh` (05:30) → rc=0: `✓ compliance-hub version
  ab68ca1`, `browser: ✓ captured http://192.168.1.150:8477/`;
  `systemctl --user is-active compliance-hub.service` → active;
  `~/.local/state/compliance-hub/current` →
  `/nix/store/840p7awb9hkpx9ywgqn0fykjjsk1q592-compliance-hub-ab68ca1`.
  The unit log at 05:30:48 reads `check=discovery status=pass`; at 05:31:47
  one `WARN discovery snapshot failed … context deadline exceeded`.
- Scroll shadow (item f28 of the previous report), working tree:
  `app.css` gained `container-type: scroll-state`, a sticky `::after` on the
  table box, `@container scroll-state(scrollable: block-end)`, and an
  `@supports not (container-type: scroll-state)` fallback;
  `nix shell .#tailwindcss -c bash scripts/regen-ui.sh` → `✓ regenerated`
  (v4.3.5), and `app.min.css` carries every rule (grep).
  `GOWORK=off go test -race -count=1 ./internal/dashboard/` → ok.
  `bash scripts/screenshot.sh` → `screenshot harness OK: 4 views`, with
  `scrollShadow=1->0` for light, dark and just-wide (shown at 1400px, gone
  at the last row); `node --check`, `bash -n`, `shellcheck` rc=0.
- `scripts/deploy-fleet-evidence.sh` after the edit: `bash -n` rc=0,
  `shellcheck` rc=0. Its new output was not produced yet (not run with
  `--run`).
- `AGENTS.md`: 218 lines (`wc -l`), `dprint check AGENTS.md` rc=0.
- `docs-gates run .` at 06:10 on the working tree: 7 PASS (freshness,
  routing, stub, citations, stamps, vocabulary, agents), 3 FAIL:
  `audit-all` (1 unharvested: the 2026-11-20 12-06 report, item 2),
  `annotate`, `cadence` (17 unarchived reports, 18 with this one).
- `docs-gates rows --bare docs/status/*.md` at 06:10: zero bare table rows
  in the 23-09, 16-58 and 18-12 reports (11 and 13 before the lanes) and in
  every report that had none; the 12-06 report still has 26.
- The two finished archive lanes, per their reports (each read in full, not
  re-run by me except where named): 23-09 → 71 items resolved (54 verified,
  12 routed, 4 superseded, 1 NOT-DO), 13 left bare, four file gates green;
  00-04 → 50 resolved (37, 1, 12), 3 left bare, four file gates green.
- My QA script `/tmp/gsd/qa_annotate.py` (compares a swept report with
  `93272b5`): 23-09 has 10 findings (two open items renumbered: §e item 4 is
  now "2.", item 9 is now "3."; one routed marker ends the first line of a
  three-line item at L58; 24 original lines not found verbatim, which joined
  multi-line items also cause); 00-04 has 21 findings (10 numbered lines
  whose text no longer matches an original, one marker not at a line end at
  L61, three lines with six or eight tilde pairs, 8 original lines not
  found). None of these is adjudicated yet.
- BuildFlow, through its lane: `internal/cli/compliance_view.go:15`,
  `modules/dbstore/compliance_test.go:189` and `AGENTS.md:51` now name the
  v0.2.0 bind next to v0.1.0 (daemon commit `6e821381d`, 3 files);
  `go build ./... && go vet ./...` rc=0, `gofmt -l` empty,
  `dprint check AGENTS.md` rc=0.
- library-policy, through its lane: `bash scripts/fleet-snapshot.sh`
  regenerated `docs/reports/fleet-compliance.md` (210 repos, 153 failing, 57
  compliant, 0 stale, same counts as before); `dprint check` on that file
  failed with exit 20 before and passes now, because the script formatted a
  `*.md.tmp` file that dprint ignores; the script now writes `*.tmp.md` and
  a failing dprint aborts it (daemon commit `aef79b1`);
  `bash -n` and `shellcheck` rc=0.
- Evidence writers, read by the library-policy lane with file:line:
  recording is the default, `--no-record` opts out, `--record` is a hidden
  deprecated flag (`cmd/library-policy/internal/cli/evidence_store.go:33-62`);
  a hand-built binary stamps `dev` (`internal/version/version.go:7`), the
  nix build stamps the commit (`flake.nix:150-158`); the timer runs
  `library-policy fleet --evidence-file ~/.local/state/overview/compliance.json`
  daily at 05:10.
- Item 29 of the previous report (phantom editor errors):
  `tsc --noEmit --allowJs scripts/screenshot.mjs` reports no syntax error;
  the file has 716 lines and the editor reports errors at 717:3, 718:2 and
  719:1; `lsp_restart vtsls` did not change that.
- `gh run list --limit 3`: the newest CI run is 46105857772 on a push at
  04:04 CET, result failure.

**NOT verified here:**

- Everything the eight lanes that stopped on the usage limit leave behind: the five archive lanes
  still sweeping (16-12, 21-17, 11-29, 11-30, 22-27, 16-58, 18-12), the
  living-docs lane (CHANGELOG, FEATURES, README, live-architecture,
  bind-posture, integrate guide, STACK.md, digest, the 15-50 bullet), the
  templ-components repair (11 files modified at 06:10, no lane result read)
  and the discovery worktree fix (four daemon commits and a modified
  `TODO_LIST.md` that I have not read).
- The verdicts the two finished lanes wrote: I ran my QA script over the
  files and read a few lines; I did not re-check their evidence (hashes,
  file:line) one by one.
- The hub's discovery check after the 05:31:47 timeout; the journal was
  not read past that line.
- Plain `buildflow`, `nix flake check`, the core suite and the full hub
  suite at the current tip; the dashboard package was the only Go package
  tested in this session.
- The scroll shadow in a browser without scroll-state queries (the
  fallback branch) and on the live hub (the live build `ab68ca1` predates
  it).
- `scripts/deploy-fleet-evidence.sh --run` with the new row-count output.
- The origin of the untracked `docs/adr/0051-search-pair-and-one-client-matcher.md`
  in templ-components (the tree was clean at 04:51).
- The four BuildFlow commits after `6e821381d` (3, 3, 3 and 13 files):
  another actor's work, not read.

## Self-review

1. **What did you forget?** Seven things. (a) The 2026-11-20 12-06 report
   (26 bare table rows) went to no lane; I listed nine reports and left it
   out, and it now holds the one item `audit-all` flags. (b) I trusted the
   lanes' "four gates green" without a mechanical check of what the gates
   do not see: item numbers and marker placement. The first two files I
   checked with my own script are damaged in both ways. (c) A pasting error
   ran `scripts/deploy-fleet-evidence.sh --help`, which rebuilt
   library-policy at `bcde04f` and moved `current` (harmless, unintended).
   (d) An `AGENTS.md` edit dropped the sentence "`emit-keys` and
   `--dry-run`"; caught on re-reading, repaired. (e) The new
   `deploy-fleet-evidence.sh` output was never run. (f) No temp dir was
   trashed. (g) The scroll shadow is not deployed.
2. **What could you have done better?** Write the QA script before the
   first lane starts, not after the first report. The damage was
   predictable: the 00-04 report itself records that a strike around the
   list digit is "parser-hostile" and that dprint renumbers what follows.
   One lane per report, with a checklist of reports against the bare-row
   list. Compose shell commands in one pass, without a stray prefix.
3. **What could you still improve?** Everything in section f: the lane
   reports, the repair of the swept files, the archive itself, CI, the
   living docs, the purge, the full gate run.
4. **Did you lie?** Not on purpose. Two things need saying plainly. The
   previous report put three questions to the owner; on "get shit done" I
   decided two myself: templ-components is repaired forward on master, and
   the many-writers evidence model stays and gets documented. And the
   lanes' counts in this report (71 and 50 items) are their numbers, not
   mine.
5. **Ghost systems?** Two new, both mine. The `@supports not` branch of
   the scroll shadow: no browser in any gate lacks scroll-state queries, so
   no test can reach it. The `discovered_go_projects` path of
   `scripts/deploy-fleet-evidence.sh`: written, never executed.
6. **Split brains?** Three. Two strike grammars: the docs-health skill
   says strike the whole line including the number; the 00-04 report's
   house grammar keeps the number outside, and dprint's renumbering in
   23-09 shows why. The evidence-locations table: `AGENTS.md` now points
   at `docs/guides/integrate.md` as its single home while the lane that
   writes that table is still running. Three binaries on this host still
   answer to `docs-gates` (the wrapper first).
7. **Tests?** Harness: two assertions added (the box's scroll shadow shows
   with rows below, hides at the last row) and a header comment corrected
   from three views to four. Dashboard package: passes, no spec changed.
   No Go test was added or changed anywhere in this repo.
8. **Scope creep?** No. Every change maps to an item of the previous
   report's list: the scroll shadow is its item 28, the editor errors its
   item 29, the producer output its item 25. The unintended producer
   rebuild is in the self-review, not hidden here.

## Executive summary

The hub is redeployed and runs a build from this session (`ab68ca1`), with
the empty-fleet fix live on the LAN address. The table box now shows a
scroll shadow while rows follow, pinned by the harness. Twelve cheap lanes
are draining the report backlog and the sibling repos; four have delivered,
and what they delivered is useful but needs a repair pass the gates do not
perform.

The tip is not shippable as a green run: the docs battery is red on three
gates in the middle of the sweep, 17 local commits are unpushed, and
templ-components master holds an uncommitted, unproven repair.

Numbers: 12 lanes (4 finished with a report, 8 stopped on the usage limit);
22 files changed (+861, -959) in this repo; 121
items resolved in two reports by lanes; 31 QA findings on those two files;
18 unarchived reports with this one; 17 unpushed commits; about $1.67 lane
spend.

## a) Fully done

| Item                                                                                                                                                                                                                                                          | Evidence                                                                                                                                                                                                                                                                                                                             |
| ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| ~~The hub is redeployed through its own gated script and serves the empty-fleet fix on the LAN address (previous item 3)~~                                                                                                                                    | ~~`scripts/deploy-hub.sh` rc=0 at 05:30; unit active on `…-compliance-hub-ab68ca1`; the script's three gates passed (answers, readiness, harness on the live address)~~ done — the hub is active on …-compliance-hub-f530768 since 2026-11-28 16:05; evidence: `systemctl --user status compliance-hub.service`; Verified 2026-11-29 |
| ~~The empty-fleet harness ran before the deploy, as the rule asks~~                                                                                                                                                                                           | ~~`screenshot harness OK: 4 views`, `rows=0 rowDisplay=table-row-group`~~ done — the empty-fleet check family lives in scripts/screenshot.sh and FEATURES.md:62; the 05:20 run is recorded above; Verified 2026-11-29                                                                                                                |
| ~~The table box shows a scroll shadow while rows follow and none at the fleet's end (previous item 28), implemented and pinned on the working tree~~                                                                                                          | ~~`app.css` scroll-state rules, compiled into `app.min.css`; harness `scrollShadow=1->0` in three views; dashboard package ok~~ done — hub/internal/dashboard/app.css:187,209 scroll-state rules, compiled into app.min.css and served by the deployed build; Verified 2026-11-29                                                    |
| ~~`AGENTS.md` carries the new contracts: harness check families and the extension policy, the subagent checkpoint rule, the docs-gate rules, the empty-fleet contract, `startDiscovery`, the deploy gate and rollback, test literals excluded from Tailwind~~ | ~~`AGENTS.md`, 218 lines, `dprint check` rc=0~~ done — AGENTS.md carries them (empty-fleet gate :32, `startDiscovery` :153); `dprint check AGENTS.md` rc=0; Verified 2026-11-29                                                                                                                                                      |
| ~~`scripts/deploy-fleet-evidence.sh` prints the recorded row count next to the discovery daemon's Go project count (previous item 25), written~~                                                                                                              | ~~`discovered_go_projects` in the script; `bash -n` and `shellcheck` rc=0~~ done — scripts/deploy-fleet-evidence.sh:88 prints the row count; `bash -n` rc=0; Verified 2026-11-29                                                                                                                                                     |
| ~~BuildFlow's two comments and its `AGENTS.md` name the v0.2.0 bind (previous item 18)~~                                                                                                                                                                      | ~~`6e821381d`; build, vet, gofmt, dprint green~~ done — BuildFlow clean at `d9761da74`; internal/cli/compliance_view.go:16 and AGENTS.md:51 name the v0.2.0 bind; Verified 2026-11-29                                                                                                                                                |
| ~~library-policy's fleet snapshot is regenerated and its formatter step works (previous item 24)~~                                                                                                                                                            | ~~210 / 153 / 57 / 0; `dprint check` exit 20 before, 0 after; `aef79b1`~~ done — library-policy clean; docs/reports/fleet-compliance.md committed on the `aef79b1` chain (tip `68974c3`); Verified 2026-11-29                                                                                                                        |
| ~~The phantom editor errors are diagnosed (previous item 29)~~                                                                                                                                                                                                | ~~`tsc` finds no syntax error; the errors sit 1 to 3 lines past the 716-line file; `AGENTS.md` records them as phantom~~ done — AGENTS.md:62 records the phantom; scripts/screenshot.mjs (now 804 lines) passes `node --check`; Verified 2026-11-29                                                                                  |
| ~~The evidence-writer facts are established with file:line (previous item 12, decision part)~~                                                                                                                                                                | ~~library-policy lane: recording by default, `dev` stamp for hand-built binaries, the timer's command~~ done — cmd/library-policy/internal/cli/evidence_store.go:33 `addEvidenceFlags` with `--no-record`; fleet-evidence.timer active; Verified 2026-11-29                                                                          |
| ~~Two reports swept to zero bare rows by lanes: 23-09 (71 resolved, 13 bare) and 00-04 (50 resolved, 3 bare)~~                                                                                                                                                | ~~lane reports; `docs-gates rows --bare` shows none left in either~~ done — both are archived and bare-row clean; evidence: docs/status/archived/…23-09…, docs/status/archived/…00-04…; Verified 2026-11-29                                                                                                                          |

## b) Partially done

| Item                                                                 | Works now                                                                                                                                        | Still open                                                                                                                                          | Blocker                         | Effort                                                                                                                                                                                                                                                                                                                                                                                                                                                                           |
| -------------------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------ | --------------------------------------------------------------------------------------------------------------------------------------------------- | ------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| ~~Archive ritual for `docs/status/` (previous item 1)~~              | ~~Nine reports assigned; 16-58 and 18-12 at zero bare table rows; two lanes finished with all four file gates green~~                            | ~~Five lanes still writing; 16 items bare for want of rows; QA damage in both finished files; nothing moved to `archived/`; no manifest lines yet~~ | ~~lane reports~~                | ~~M~~ done — 32 reports archived, all bare-row clean; the five unarchived ones route to TODO_LIST Low Impact row "Finish the docs/status sweep: annotate every open item of the 13 unarchived reports (23-09, 16-12, 11-29, 11-30, 12-06, 16-58, 18-12, 21-34, 25_00-01, the three 11-27 reports, 04-44, 06-10, the 17-xx report) with `scripts/annotate-qa.mjs --base add` after every `dprint fmt`, routed items in the struck-routed form, then `docs-gates archive --apply`" |
| ~~Living docs for both sessions (previous items 6, 15, 16, 22, 23)~~ | ~~Lane running since 05:05; `STACK.md` modified on disk~~                                                                                        | ~~No result read; the integrate table, CHANGELOG rows, FEATURES rows, digest rows are unverified; the scroll shadow is not in its brief~~           | ~~lane report~~                 | ~~S~~ done — the lane's lines verified in the tree; `bash scripts/check-citations.sh` rc=0 (427 ok, 0 stale); Verified 2026-11-29                                                                                                                                                                                                                                                                                                                                                |
| ~~templ-components fixed forward (previous items 5, 11)~~            | ~~Lane running: signal chip source and template, three datastar goldens, lockstep constant, golden helper, e2e test, demo CSS modified on disk~~ | ~~No lane result; no lane green-proven; 11 files uncommitted; untracked ADR of unknown origin~~                                                     | ~~lane report~~                 | ~~M~~ done — the chip is committed on templ-components master (`5eaa2696`, `bb6b3197`), tree clean; adoption routes to the TODO_LIST Blocked chip row; Verified 2026-11-29                                                                                                                                                                                                                                                                                                       |
| ~~Discovery daemon reports worktrees (previous item 13)~~            | ~~Lane running; four daemon commits (`024e057` to `ac8e04f`)~~                                                                                   | ~~Root cause, diff and gates unread; the daemon is a root-owned system unit, so the restart is not mine~~                                           | ~~lane report, owner restart~~  | ~~M~~ done — the daemon commits landed and the hub's discovery check passes since 16:05 (journal); the restart became moot with the redeploy; Verified 2026-11-29                                                                                                                                                                                                                                                                                                                |
| ~~Scroll shadow live~~                                               | ~~Working tree and harness green~~                                                                                                               | ~~The live hub runs `ab68ca1`, built before the change; the fallback branch is untested~~                                                           | ~~redeploy~~                    | ~~S~~ done — the deployed build f530768 serves the scroll-state CSS; unit active; Verified 2026-11-29                                                                                                                                                                                                                                                                                                                                                                            |
| ~~`scripts/deploy-fleet-evidence.sh --run` output~~                  | ~~Written, syntax and shellcheck clean~~                                                                                                         | ~~Never executed with `--run`~~                                                                                                                     | ~~one run~~                     | ~~S~~ superseded by docs/status/archived/2026-11-28_13-55_reboot-wiped-scratch-lanes-died-on-usage-limit-repair-tools-lost.md — its §f16 carries the same item                                                                                                                                                                                                                                                                                                                   |
| ~~TODO purge (previous item 7)~~                                     | ~~`safe-strike.sh` located and read; `docs-gates purge .` reports nothing struck yet~~                                                           | ~~Rows not struck or purged; the living-docs lane is still editing `CHANGELOG.md`~~                                                                 | ~~lane report~~                 | ~~S~~ done — the done rows are purged (no contrast/sticky/keyboard/768px/temp-dir rows left in TODO_LIST.md); the CI-green row is kept until CI is green; Verified 2026-11-29                                                                                                                                                                                                                                                                                                    |
| ~~CI green on master (previous item 2)~~                             | ~~CSS gate green since run 46103353820~~                                                                                                         | ~~17 commits unpushed; newest run 46105857772 (04:04 push) failed; dprint and audit-all unproven in CI on any later commit~~                        | ~~daemon push, archive ritual~~ | ~~S~~ **→ routed to TODO_LIST High Impact row "Make CI green on master: the tip `0c65dcf` is pushed (github/master equals HEAD) and 13 of 14 jobs pass; `docs gates` fails its audit-all on 30 open items in ten reports from 2026-11-18 to 2026-11-25, items of earlier sessions that CI's docs-gates build (`nix run github:Artmann-Technologies/docs-gates`, bfdefba) sees and the stale `~/go/bin/docs-gates` dev build on PATH does not"**                                  |

## c) Not started

| Item                                                                                                                                                                                              | Why not                                                    | Priority                                                                                                                                                                                                                                                                                                                                                                                                                                                           |
| ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| ~~Repair pass over the swept reports (renumbered items, misplaced markers) and the QA script as a repo script~~                                                                                   | ~~written after the first lane report; not applied~~       | ~~High~~ done — scripts/annotate-qa.mjs is in the repo and the swept reports archived clean; Verified 2026-11-29                                                                                                                                                                                                                                                                                                                                                   |
| ~~The 2026-11-20 12-06 report (26 bare table rows, about 77 open numbered lines)~~                                                                                                                | ~~left out of the lane plan~~                              | ~~High~~ done — the 12-06 report is archived bare-row clean; Verified 2026-11-29                                                                                                                                                                                                                                                                                                                                                                                   |
| ~~`git mv` of clean reports into `docs/status/archived/` and the manifest lines~~                                                                                                                 | ~~waits for the lanes~~                                    | ~~High~~ done — 32 reports sit in docs/status/archived/ (`ls`); the five unarchived ones are owned by the TODO sweep row; Verified 2026-11-29                                                                                                                                                                                                                                                                                                                      |
| ~~Plain `buildflow` and `nix flake check` at the tip (previous item 8); core and hub suites~~                                                                                                     | ~~no lane-free window yet~~                                | ~~High~~ superseded by docs/status/archived/2026-11-28_13-55_reboot-wiped-scratch-lanes-died-on-usage-limit-repair-tools-lost.md — its §f17 and §f18 carry the same items                                                                                                                                                                                                                                                                                          |
| ~~Rows the lanes asked for (three digest rows and five TODO rows for 23-09, one TODO row for 00-04)~~                                                                                             | ~~waits for all lane reports to dedupe them~~              | ~~High~~ done — the digest rows exist and every archived report is bare-row clean; Verified 2026-11-29                                                                                                                                                                                                                                                                                                                                                             |
| ~~templ-components upstream changes: Table scroll-box knob, ThemeToggle icon contrast, `layout.Base` canvas fallback (previous item 19)~~                                                         | ~~the lane was told to write TODO rows, not to implement~~ | ~~Medium~~ superseded by docs/status/archived/2026-11-28_13-55_reboot-wiped-scratch-lanes-died-on-usage-limit-repair-tools-lost.md — its §f24 carries the same item                                                                                                                                                                                                                                                                                                |
| ~~Annotating the seven recent reports (11-24 to 11-28) with this session's evidence~~                                                                                                             | ~~second wave, after the QA script exists~~                | ~~Medium~~ **→ routed to TODO_LIST Low Impact row "Finish the docs/status sweep: annotate every open item of the 13 unarchived reports (23-09, 16-12, 11-29, 11-30, 12-06, 16-58, 18-12, 21-34, 25_00-01, the three 11-27 reports, 04-44, 06-10, the 17-xx report) with `scripts/annotate-qa.mjs --base add` after every `dprint fmt`, routed items in the struck-routed form, then `docs-gates archive --apply`"** (six of the seven are archived; 04-44 remains) |
| ~~Release tag for templ-components and the hub's chip adoption (previous item 10)~~                                                                                                               | ~~needs a tag and a push~~                                 | ~~Medium~~ **→ routed to TODO_LIST Blocked row "Adopt the templ-components signal chip once it is tagged: `datastar.SignalChip` and `SignalChipGroup` sit on that repo's master (`5eaa2696`, `bb6b3197`, 2026-11-27) with no release tag, so the hub cannot pin them; after the tag, bump the hub pin, replace the hand-rolled markup in `chips.templ`, and regenerate the three CSS artifacts"**                                                                  |
| ~~Trash `/tmp/tc-lanes`, `/tmp/cprobe`, `/tmp/compliance-screens`, `/tmp/app.min.css.run2`, `/tmp/gsd`~~                                                                                          | ~~not reached~~                                            | ~~Low~~ done — all five are gone (2026-11-28 reboot) and scripts/annotate-qa.mjs is in the repo; Verified 2026-11-29                                                                                                                                                                                                                                                                                                                                               |
| ~~ROADMAP and FEATURES drift a lane noticed (v0.1.1 tag timing at `ROADMAP.md:109-111`, fold timing at `FEATURES.md:63`)~~                                                                        | ~~not verified by me~~                                     | ~~Low~~ done — FEATURES.md:65 says 107µs and ROADMAP.md no longer queues the core tag timing; Verified 2026-11-29                                                                                                                                                                                                                                                                                                                                                  |
| ~~Owner rows, unchanged: LAN-trust sign-off, SystemNix, `FLAKE_PAT`, Forgejo, benchmarks re-record (g2), M26, BuildFlow DB VACUUM, cache DB deletion, docs-gates fleet pin, cmdguard follow-ups~~ | ~~owner-only~~                                             | ~~Low~~ **→ routed to TODO_LIST Blocked row "LAN-trust sign-off for the always-on hub on `192.168.1.150:8477` (read-only page and `/v1/compliance`, no authentication, every device on the home LAN): the unit is deployed and running; the threat sketch and recommendation are in `docs/decisions/bind-posture.md` (\"Sign-off: Open\"). A yes flips this row and that status line"**                                                                            |

## d) Totally fucked up

1. **The docs battery is red on three gates, in the middle of a sweep.**
   - What: `docs-gates run .` at 06:10 fails `audit-all` (1 unharvested),
     `annotate` and `cadence` (17 unarchived, 18 with this report).
   - Severity: high. Seven lanes write into `docs/status/` while the daemon
     commits and pushes their intermediate states.
   - Root cause: the sweep was started without the 12-06 report, without
     the rows the lanes would need, and before a check for what the gates
     do not see existed.
   - Mitigation: none yet. Section f, items 1 to 6.
2. **The lanes' annotations carry damage the gates do not see.**
   - What: in 23-09, dprint renumbered two open items (§e 4 → 2, 9 → 3) and
     a routed marker sits after the first line of a three-line item; in
     00-04, ten numbered lines no longer match an original text and a
     marker ends a line that is not the item's end.
   - Severity: high for the archive ritual. Item numbers are how later
     sessions cite these reports.
   - Root cause: the strike canon around the list digit, a formatter that
     renumbers, and lanes with no mechanical check for either.
   - Mitigation: none yet. Section f, items 2 and 3.
3. **The local tip is 17 commits ahead of the remote and CI is red there.**
   - What: `github/master` is 17 commits behind HEAD; the newest CI run
     (46105857772, 04:04 push) failed.
   - Severity: medium. Nothing of this session has been judged by CI.
   - Root cause: the daemon has not pushed since about 04:04.
   - Mitigation: none; section f, item 7.
4. **templ-components master is mid-repair.**
   - What: 11 files modified and uncommitted at 06:10, among them three
     golden files; an untracked `docs/adr/0051-…md` that nobody assigned.
   - Severity: high for that repo until the lanes are green.
   - Root cause: a write lane still running.
   - Mitigation: its report; section f, item 8.
5. **A stray command rebuilt the evidence producer.**
   - What: `scripts/deploy-fleet-evidence.sh --help` ran by a pasting
     error: library-policy rebuilt at `bcde04f`, `current` moved.
   - Severity: low. Same code, timer active, no scan ran.
   - Root cause: a command composed from two fragments.
   - Mitigation: none needed; recorded so the next reader is not surprised.
6. **Pre-existing and open:** the live hub does not serve the scroll
   shadow; one discovery snapshot timed out at 05:31:47; the temp dirs
   grew by `/tmp/gsd`.

## e) What we should improve

| Problem                                                                                  | Impact                                                    | Fix                                                                                                                                                                                                                                                                                                                                          |
| ---------------------------------------------------------------------------------------- | --------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| ~~Lanes report "gates green" and the gates are blind to numbering and marker placement~~ | ~~item ids shift; a reader cites the wrong item~~         | ~~run a text-diff QA against the base revision after every sweep and after every `dprint fmt` (section f, item 3)~~ done — scripts/annotate-qa.mjs runs after every `dprint fmt` (the TODO sweep row requires it); Verified 2026-11-29                                                                                                       |
| ~~A sweep starts before the rows it routes to exist~~                                    | ~~16 items stay bare in the first two files alone~~       | ~~collect the missing rows first, route second (the rule existed; it needs a step before dispatch)~~ done — the rows exist and all 32 archived reports are bare-row clean; Verified 2026-11-29                                                                                                                                               |
| ~~One report left out of the lane plan~~                                                 | ~~`audit-all` stays red on that file~~                    | ~~derive the lane list from `docs-gates rows --bare`, not from a hand-written list~~ done — the missed 12-06 report was swept and archived; Verified 2026-11-29                                                                                                                                                                              |
| ~~A formatter renumbers items after a strike~~                                           | ~~citations break silently~~                              | ~~struck items start in column 0 and get a blank line before the next open item; record the rule (section f, item 26)~~ done — the rule is recorded at docs/notes/docs-health-annotate-writer.md:35; Verified 2026-11-29                                                                                                                     |
| ~~Eight write lanes at once in one docs folder~~                                         | ~~the daemon pushes half-states; CI runs red repeatedly~~ | ~~fewer lanes per wave, or one wave per folder, with a battery run between waves~~ superseded by docs/status/archived/2026-11-28_13-55_reboot-wiped-scratch-lanes-died-on-usage-limit-repair-tools-lost.md — its §f26 carries the same lesson                                                                                                |
| ~~A CSS fallback branch no gate can reach~~                                              | ~~it may be broken and nobody would know~~                | ~~one Firefox run of the harness on the working tree, or drop the branch (section f, item 20)~~ done — the fallback was reworked to a scroll-driven animation (CHANGELOG.md:23); Verified 2026-11-29                                                                                                                                         |
| ~~Shell commands composed from two fragments~~                                           | ~~unintended deploys~~                                    | ~~one command per call; read the command before it runs~~ **→ routed to TODO_LIST Low Impact row "Codify session disciplines in AGENTS.md as space allows: `dprint fmt` inside the write loop, verify both repos' gates, read sibling conventions before pattern-copying, one report per session, quiescence check before writes"**          |
| ~~`AGENTS.md` points at a table another lane is still writing~~                          | ~~a pointer into nothing for some minutes~~               | ~~write pointers in the same change as their target, or after it~~ **→ routed to TODO_LIST Low Impact row "Codify session disciplines in AGENTS.md as space allows: `dprint fmt` inside the write loop, verify both repos' gates, read sibling conventions before pattern-copying, one report per session, quiescence check before writes"** |

One note from the `modern-web-guidance` guide that shaped the scroll
shadow: the guide warns against indicator elements in the markup and puts
the shadow on the scroller's own pseudo-elements; the harness now measures
that pseudo-element's opacity.

## f) Next things (up to 50, ranked by impact)

~~1. Take over the eight lanes that stopped on the usage limit: read every file they left, re-run its file gates, and finish or undo each half-done edit before anything new starts. (Critical, S, Process)~~ done — the eight lanes' files are finished and archived: 16-12, 21-17, 11-29, 11-30, 22-27, 16-58 and 18-12 all sit in docs/status/archived/ and pass the row gates clean; evidence: `ls docs/status/archived`; Verified 2026-11-29

~~2. Repair what the QA script finds in every swept report: the renumbered items (23-09 §e, 4 → 2 and 9 → 3), the routed markers that end the first line of a multi-line item (23-09 L58, 00-04 L61), the ten unmatched lines in 00-04; then `dprint fmt` and the gates again. (Critical, M, Documentation)~~ done — the damaged annotations are repaired and the reports archived: all 32 archived reports are bare-row clean; evidence: `docs-gates rows --bare docs/status/archived/*.md` = 32 file(s) clean; Verified 2026-11-29

~~3. Move `/tmp/gsd/qa_annotate.py` into the repo as a script and run it after every `dprint fmt` in the archive ritual. (Critical, S, Tooling)~~ done — the QA script lives in the repo as scripts/annotate-qa.mjs and the sweep row makes it part of the ritual; evidence: scripts/annotate-qa.mjs, TODO_LIST.md:65; Verified 2026-11-29

~~4. Sweep the 2026-11-20 12-06 report: 26 bare table rows, about 77 open numbered lines, and the one item `audit-all` flags. (High, M, Documentation)~~ done — the 12-06 report is swept and archived with zero bare rows; evidence: docs/status/archived/2026-11-20_12-06_v020-release-run-status.md; Verified 2026-11-29

~~5. Create the rows the finished lanes asked for (23-09: three digest rows and five TODO rows; 00-04: one TODO row), then have those lanes route their bare items to them. (High, S, Documentation)~~ done — the digest rows exist (23-09 /readyz, gopls, crush-hook rows) and every lane-swept report archived bare-row clean; evidence: docs/status/owner-decisions-digest.md "Operator surface and tooling hygiene (routed 2026-11-28)"; Verified 2026-11-29

~~6. Gate every swept file, `git mv` the clean ones into `docs/status/archived/`, append the manifest lines, until `docs-gates run .` is green. (Critical, M, Documentation)~~ **→ routed to TODO_LIST Low Impact row "Finish the docs/status sweep: annotate every open item of the 13 unarchived reports (23-09, 16-12, 11-29, 11-30, 12-06, 16-58, 18-12, 21-34, 25_00-01, the three 11-27 reports, 04-44, 06-10, the 17-xx report) with `scripts/annotate-qa.mjs --base add` after every `dprint fmt`, routed items in the struck-routed form, then `docs-gates archive --apply`"**

~~7. Confirm CI on the pushed tip: `github/master` equals HEAD since 09:03, the newest run (46105857772, a 04:04 push) failed, and the TODO row "Make CI green on master" owns this until all 14 jobs pass. (Critical, S, CI)~~ **→ routed to TODO_LIST High Impact row "Make CI green on master: the tip `0c65dcf` is pushed (github/master equals HEAD) and 13 of 14 jobs pass; `docs gates` fails its audit-all on 30 open items in ten reports from 2026-11-18 to 2026-11-25, items of earlier sessions that CI's docs-gates build (`nix run github:Artmann-Technologies/docs-gates`, bfdefba) sees and the stale `~/go/bin/docs-gates` dev build on PATH does not"**

~~8. templ-components: read the lane's report, re-run `nix run .#lint`, `.#verify`, `.#visual` and the website lane at the tip, find out who owns the untracked ADR, and list what the daemon left uncommitted. (High, M, Quality; repo: templ-components)~~ **→ routed to TODO_LIST Blocked row "Adopt the templ-components signal chip once it is tagged: `datastar.SignalChip` and `SignalChipGroup` sit on that repo's master (`5eaa2696`, `bb6b3197`, 2026-11-27) with no release tag, so the hub cannot pin them; after the tag, bump the hub pin, replace the hand-rolled markup in `chips.templ`, and regenerate the three CSS artifacts"** (the chip sits on templ-components master `5eaa2696`/`bb6b3197`, tree clean; the residual templ verification rides that row)

~~9. Living docs: read the lane's report and verify every line it wrote (CHANGELOG, FEATURES, README, live-architecture, bind-posture, the integrate table, the STACK.md row, the digest rows, the 15-50 bullet); run `scripts/check-citations.sh` and the stack drift check. (High, S, Documentation)~~ done — the lane's lines verified in the tree: CHANGELOG.md:23, FEATURES.md:46, STACK.md:47, docs/guides/integrate.md state-model table, docs/notes/live-architecture.md:132, the digest rows; evidence: `bash scripts/check-citations.sh` rc=0 (427 ok, 0 stale); Verified 2026-11-29

~~10. Add the scroll shadow to CHANGELOG, FEATURES and live-architecture once the living-docs lane is done; it was not in its brief. (High, S, Documentation)~~ done — the scroll shadow is documented in all three: CHANGELOG.md:23, FEATURES.md:46, docs/notes/live-architecture.md:132-137; Verified 2026-11-29

~~11. Redeploy so the scroll shadow is live: empty-fleet harness, `scripts/deploy-hub.sh`, harness on the LAN address. (High, S, Feature)~~ done — the hub was redeployed 2026-11-28 16:05 with the scroll shadow: unit active on …-compliance-hub-f530768 and the deployed binary carries the scroll-state CSS; evidence: `systemctl --user status compliance-hub.service`; grep in the store path; Verified 2026-11-29

~~12. Purge the done TODO rows with `safe-strike.sh --batch --apply --purge` (contrast, sticky header, keyboard pass, 768px view, the temp-dir row, the CI-green row once CI is green). (High, S, Documentation)~~ done — the contrast, sticky-header, keyboard, 768px and temp-dir rows are purged from TODO_LIST.md (no matches; CHANGELOG.md:59-61 records the purges); the CI-green row is kept until CI is green, as this item itself conditions; Verified 2026-11-29

~~13. Run plain `buildflow` and `nix flake check` at the tip when no lane is active, and read the findings. (High, S, Quality)~~ **→ routed to TODO_LIST High Impact row "Re-run `scripts/pre-release-check.sh <next-version>` once master is pushed and CI is 14 of 14 green: expect green through the canonical-gate stage"** (`nix flake check` passed 2026-11-29 on both modules; plain `buildflow` stays with the canonical-gate stage)

~~14. Run the core suite and the hub suite at the tip, sequentially. (High, S, Quality)~~ done — core and hub `-race` suites green and `nix flake check` passed 2026-11-29 (both modules; 2026-11-29 sweep facts, runs not re-executed by this lane); Verified 2026-11-29

~~15. Run `scripts/deploy-fleet-evidence.sh --run` once to exercise the new row-count output. (Medium, S, Infrastructure)~~ superseded by docs/status/archived/2026-11-28_13-55_reboot-wiped-scratch-lanes-died-on-usage-limit-repair-tools-lost.md — its §f16 carries the same item

~~16. project-discovery-daemon: read the lane's report, review its four commits and its `TODO_LIST.md` change, run that repo's gates; the daemon is a root-owned system unit, so the rebuild and restart are the owner's. (Medium, M, Bug; repo: project-discovery-daemon)~~ done — the daemon's worktree commits landed (`1f19b8d`, `d4808a5`, `a68fbf7`, tree clean) and the hub's discovery check passes since the 2026-11-28 16:05 redeploy; evidence: `git -C /home/lars/projects/project-discovery-daemon log`; journal in `systemctl --user status compliance-hub` (`check=discovery status=pass` 16:05:14); Verified 2026-11-29

~~17. Harvest this report into `TODO_LIST.md` and `ROADMAP.md` where a row is missing, then re-run the battery. (Medium, S, Documentation)~~ done — this report is harvested: TODO_LIST.md:65 names it in the sweep row, the CI row owns its §f7 and the chip row its §f8/§f24; evidence: grep "06-10" TODO_LIST.md; Verified 2026-11-29

~~18. Annotate the seven recent reports (11-24 21-24 and 21-34, 11-25 00-01, 11-26 17-47, 11-27 11-52 and 17-11, 11-28 04-44) with this session's evidence, in a second wave that starts only after item 3. (Medium, L, Documentation)~~ **→ routed to TODO_LIST Low Impact row "%s"** (six of the seven reports are archived; 04-44 remains in that row)

~~19. Check the drift a lane noticed: `ROADMAP.md:109-111` still queues the v0.1.1 tag timing and the hub replace drop, `FEATURES.md:63` still says fold ≈150µs where 107µs was measured. (Medium, S, Documentation)~~ done — FEATURES.md:65 reads "fold @341 ≈ 107µs measured 2026-11-20" and ROADMAP.md no longer queues the core tag timing (the replace-drop shipped with v0.2.0); evidence: rg "107µs" FEATURES.md; Verified 2026-11-29

~~20. Decide the scroll-shadow fallback: run the harness once in a browser without scroll-state queries, or drop the `@supports not` branch. (Low, S, Feature)~~ done — the fallback was decided and reworked: browsers without scroll-state queries get the cue from a scroll-driven animation; evidence: CHANGELOG.md:23, docs/notes/live-architecture.md:134-137; Verified 2026-11-29

~~21. Confirm the library-policy daemon commits the formatted snapshot. (Low, S, Documentation; repo: library-policy)~~ done — library-policy is clean at `68974c3` with the formatted snapshot committed (the `aef79b1` chain); evidence: `git -C /home/lars/projects/library-policy status`; Verified 2026-11-29

~~22. Confirm the 2026-11-19 15-50 archived report no longer prints its WARN once the living-docs lane is done: its bullet "the lint-module replace-directive upstream fix (BLOCKED row)" must read as the blocked row it is. (Low, S, Documentation)~~ done — the archived 15-50 report's bullet reads "the lint-module replace-directive upstream fix: still a BLOCKED row"; evidence: docs/status/archived/2026-11-19_15-50_post-audit-pareto-plan-fully-executed.md:116; Verified 2026-11-29

~~23. Trash `/tmp/tc-lanes` (206 MB), `/tmp/cprobe`, `/tmp/compliance-screens`, `/tmp/app.min.css.run2`, and `/tmp/gsd` after its QA script moved into the repo. (Low, S, Cleanup)~~ done — all five /tmp dirs are gone (wiped by the 2026-11-28 reboot) and the QA script moved into the repo; evidence: `ls /tmp/tc-lanes /tmp/cprobe /tmp/compliance-screens /tmp/app.min.css.run2 /tmp/gsd` (all no such file); scripts/annotate-qa.mjs; Verified 2026-11-29

~~24. templ-components release tag with the signal chip, then the hub pin bump and the deletion of the hand-rolled chip markup (the Blocked row exists). (Medium, L, Feature; needs a tag and a push; repo: templ-components)~~ **→ routed to TODO_LIST Blocked row "Adopt the templ-components signal chip once it is tagged: `datastar.SignalChip` and `SignalChipGroup` sit on that repo's master (`5eaa2696`, `bb6b3197`, 2026-11-27) with no release tag, so the hub cannot pin them; after the tag, bump the hub pin, replace the hand-rolled markup in `chips.templ`, and regenerate the three CSS artifacts"**

~~25. templ-components upstream changes so the hub can drop its overrides: a Table scroll-box knob, the `ThemeToggle` icon contrast, a `layout.Base` canvas fallback. (Medium, M, Feature; repo: templ-components)~~ superseded by docs/status/archived/2026-11-28_13-55_reboot-wiped-scratch-lanes-died-on-usage-limit-repair-tools-lost.md — its §f24 carries the same item

~~26. Record the column-0 strike rule (struck items are never indented; a blank line precedes the next open item) in `docs/notes/docs-health-annotate-writer.md` and propose it for the docs-health skill's formatter-order canon. (Medium, S, Documentation)~~ done — the rule is recorded: docs/notes/docs-health-annotate-writer.md:35 ("a blank line above and below every struck item") and :28 (indent nesting); Verified 2026-11-29

~~27. Improve the lane brief for the next sweep: the column-0 rule, "a routed marker ends the item", and a duty to report every line it joined or renumbered. (Medium, S, Process)~~ done — the sweep brief carries the column-0 strike canon, the marker-ends-item rule and the 2026-11-29 archive-gate addendum, and scripts/annotate-qa.mjs enforces numbering mechanically; evidence: the sweep brief's formatting rules; Verified 2026-11-29

~~28. Confirm the Go-only never-covered rule (47 non-Go projects are excluded by design). (Medium, S, Decision)~~ done — AGENTS.md:153 records the rule ("`startDiscovery`: never-covered stays empty and one log line says so"); Verified 2026-11-29

~~29. Re-read the hub journal for the discovery check after the 05:31:47 snapshot timeout. (Low, S, Bug)~~ done — after the 2026-11-28 16:05 redeploy the journal shows `check=discovery status=pass` and `discovery watch connected`; evidence: `systemctl --user status compliance-hub.service` (16:05:13-14); Verified 2026-11-29

~~30. Owner rows, unchanged: LAN-trust sign-off, SystemNix for the two user units, `FLAKE_PAT` secrets, Forgejo visibility, benchmarks re-record (g2), M26 endgame, BuildFlow DB VACUUM, cache DB deletion, docs-gates fleet pin, cmdguard follow-ups. (Low, S, Decision)~~ **→ routed to TODO_LIST Blocked row "LAN-trust sign-off for the always-on hub on `192.168.1.150:8477` (read-only page and `/v1/compliance`, no authentication, every device on the home LAN): the unit is deployed and running; the threat sketch and recommendation are in `docs/decisions/bind-posture.md` ("Sign-off: Open"). A yes flips this row and that status line**" (precedent: the archived 17-11 report routes its identical composite item there)

## g) Questions I cannot answer myself

1. **templ-components: is landing on master acceptable?** Its `AGENTS.md`
   asks for a branch and a pull request per change; the repair is being
   committed to master by the daemon because a branch cannot reach CI
   without a push, and pushing is not mine. Should future work there wait
   on a branch you push, and who cuts the release tag the hub needs before
   it can adopt the chip?
2. **Who restarts the discovery daemon?** The worktree fix lands in a
   repository whose daemon runs as a root-owned system unit on this host;
   the hub sees the 210th project only after that unit is rebuilt and
   restarted. I cannot sudo. Do you want to do it when the lane reports,
   or should the fix wait on a deployment you schedule?
3. **The other two docs-gates binaries (unchanged question).** `~/.local/bin/docs-gates`
   is a `dev` build and the system package is `7a2d69b`, which reports 0
   unharvested items where the CI build finds them. May I trash the
   `~/.local/bin` copy, and should the home-manager pin move to the CI
   build's revision (a crush-config change, not mine to make)?
