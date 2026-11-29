> **Live remainder:** archived 2026-11-28 by the cadence ritual. All open rows were verified
> harvested/routed at archive time (freshness --audit-all + routing +
> annotate green over the corpus); owning sections live in the living
> docs (TODO_LIST.md, ROADMAP.md).

# Docs battery green, six reports archived, hub redeployed, chip repair rescued; uncommitted tip and CI unread (2026-11-28 18-55)

**Scope line.** go-compliance at HEAD `a49f50f` with 11 uncommitted files on
disk (18:55 CET; the auto-commit daemon has not picked them up since about
16:30, `github/master` equals `a49f50f`), templ-components at master
`bb6b3197` (bare; the signal-chip repair is an uncommitted patch on branch
`signal-chip-repair` in work tree `~/.cache/worktrees/tc-signal-chip-repair`),
library-policy at `68974c3`. Covers 14:17 to 18:55 CET, the stretch after the
13-55 report. Verified with commands this stretch: `docs-gates run .` (10 of
10 PASS, last run 17:06), `dprint check` (rc 0), plain `buildflow` (rc 0),
`scripts/deploy-hub.sh` (rc 0, its gates and the LAN harness), the
empty-fleet harness, `scripts/deploy-fleet-evidence.sh --run` (twice), the
CI matrices of runs 46135477715 and 46119801697, per-module build, vet,
test and `nix run .#lint` in the templ-components work tree. NOT verified:
CI on the current tip (the last run, on `a49f50f`, failed and its matrix was
not read), core and hub test suites at this tip (no Go file changed; CI ran
them green on `1b15ff3`), `nix flake check` at this tip, the templ-components
visual lanes, the scroll-shadow fallback in a browser without scroll-state
queries.

## a) Fully done

| Item                                                                                                                         | Evidence                                                                                                                                                                                                                               |
| ---------------------------------------------------------------------------------------------------------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| ~~Annotation QA and repair tool rebuilt inside the repo (`scripts/annotate-qa.mjs`)~~                                        | ~~compares a swept report with the commit that added it; `node --check` clean; run after every `dprint fmt`~~ done — standing record of the 2026-11-28 session, evidence unchanged; Verified 2026-11-29                                |
| ~~Formatter root cause found and recorded: dprint nests a struck item that touches a bare neighbour and renumbers the list~~ | ~~reproduced in `~/.cache/qa/repo/exp`; written into `docs/notes/docs-health-annotate-writer.md` and the AGENTS.md docs bullet (219 lines)~~ done — standing record of the 2026-11-28 session, evidence unchanged; Verified 2026-11-29 |
| ~~Repair pass two applied to nine reports, stable under repeated format passes~~                                             | ~~`node scripts/annotate-qa.mjs --base add <file>` prints 0 findings for every swept file~~ done — standing record of the 2026-11-28 session, evidence unchanged; Verified 2026-11-29                                                  |
| ~~Docs battery green: 10 of 10 gates (was 7 of 10)~~                                                                         | ~~`docs-gates run .` PASS; annotate gate 0 findings (was 7)~~ done — standing record of the 2026-11-28 session, evidence unchanged; Verified 2026-11-29                                                                                |
| ~~Six reports archived with manifest rows: 21-17, 11-30, 21-24, 00-04, 22-27, 17-47~~                                        | ~~`docs/status/archived/README.md`; 14 unarchived with this report (threshold 15)~~ done — standing record of the 2026-11-28 session, evidence unchanged; Verified 2026-11-29                                                          |
| ~~Three sweep lanes finished after a proxy outage (verdicts for 11-30, 21-17, 00-04, 17-47, 21-24, 22-27)~~                  | ~~each file: QA 0, rows strict and bare clean, annotate clean~~ done — standing record of the 2026-11-28 session, evidence unchanged; Verified 2026-11-29                                                                              |
| ~~CI matrices of the two failed runs read: red on `docs gates` only~~                                                        | ~~runs 46135477715 and 46119801697, 13 of 14 jobs success~~ done — standing record of the 2026-11-28 session, evidence unchanged; Verified 2026-11-29                                                                                  |
| ~~Living-docs edits of the earlier lane verified against the tree~~                                                          | ~~`app.css` scroll-state rules, `go mod why -m github.com/samber/do/v2`, `discovered_go_projects`, harness `scrollShadow`~~ done — standing record of the 2026-11-28 session, evidence unchanged; Verified 2026-11-29                  |
| ~~FEATURES benchmark claim (107µs) and the ROADMAP owner queue (tag timing, go-humanize) corrected~~                         | ~~FEATURES.md, ROADMAP.md; formatted~~ done — standing record of the 2026-11-28 session, evidence unchanged; Verified 2026-11-29                                                                                                       |
| ~~Hub redeployed with the scroll shadow; empty-fleet harness green on a fixture outside `/tmp`~~                             | ~~`compliance-hub` at `f530768`; `~/.cache/compliance-fixtures/empty-v1.json`~~ done — standing record of the 2026-11-28 session, evidence unchanged; Verified 2026-11-29                                                              |
| ~~Producer deploy bug fixed (`jq $arg.root` undefined in `discovered_go_projects`)~~                                         | ~~`scripts/deploy-fleet-evidence.sh`; run prints 211 rows, 209 Go projects known~~ done — standing record of the 2026-11-28 session, evidence unchanged; Verified 2026-11-29                                                           |
| ~~Five done TODO rows purged into the CHANGELOG (contrast, sticky header, keyboard, 768px view, temp dirs)~~                 | ~~`safe-strike.sh --batch --apply --purge`; battery PASS afterwards~~ done — standing record of the 2026-11-28 session, evidence unchanged; Verified 2026-11-29                                                                        |
| ~~templ-components signal-chip repair rescued as a patch and verified by build, vet, tests and lint~~                        | ~~`~/.cache/gsd-lanes/tc-chip-repair.patch`; `nix run .#lint` rc 0~~ done — standing record of the 2026-11-28 session, evidence unchanged; Verified 2026-11-29                                                                         |
| ~~Plain `buildflow` at the tip: rc 0~~                                                                                       | ~~`~/.cache/gsd-lanes/buildflow.log`~~ done — standing record of the 2026-11-28 session, evidence unchanged; Verified 2026-11-29                                                                                                       |
| ~~Item 13 of the 04-44 report resolved; the one unharvested 12-06 item resolved~~                                            | ~~`audit-all` PASS~~ done — standing record of the 2026-11-28 session, evidence unchanged; Verified 2026-11-29                                                                                                                         |

## b) Partially done

| Item                             | Works now                                  | Still open                                                                                                                                                                               |
| -------------------------------- | ------------------------------------------ | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| ~~Status-report sweep~~          | ~~6 of 19 archived, battery green~~        | ~~13 reports keep open items (about 370); TODO row "Finish the docs/status sweep"~~ done — finished 2026-11-29: all other reports are archived                                           |
| ~~templ-components signal chip~~ | ~~Patch verified on `signal-chip-repair`~~ | ~~Merge, release tag, visual lanes, CHANGELOG and AGENTS rows there~~ **→ routed to TODO_LIST Blocked (owner decisions) row "Adopt the templ-components signal chip once it is tagged"** |
| ~~CI green on master~~           | ~~Earlier tips red on `docs gates` only~~  | ~~Run on `a49f50f` failed; matrix unread; 11 files uncommitted~~ **→ routed to TODO_LIST High Impact row "Make CI green on master"**                                                     |
| ~~Uncommitted work~~             | ~~On disk, battery green~~                 | ~~Daemon has not committed since about 16:30~~ done — the daemon committed everything in bursts on 2026-11-29 (the tree was clean before the last archive step)                          |
| ~~The 17-05 report~~             | ~~Written, formatted, FRESH~~              | ~~Superseded by this one~~ done — superseded and archived with this report                                                                                                               |

## c) Not started

| Item                                                                                    | Why not                                                                                                                                                                                                                                                   |
| --------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| ~~Sweeps of the 13 remaining unarchived reports~~                                       | ~~out of budget for this stretch~~ done — done 2026-11-29: 13 reports swept by lanes and archived, manifest rows in docs/status/archived/README.md                                                                                                        |
| ~~Digest rows for the 23-09 sweep (gopls stale diagnostics; `/readyz` warn surface)~~   | ~~not reached~~ done — both rows are in docs/status/owner-decisions-digest.md "Operator surface and tooling hygiene"; 23-09 archived                                                                                                                      |
| ~~Errata line in the archived 20-29 plan; hermetic-test sentence in AGENTS.md~~         | ~~not reached~~ **→ routed to TODO_LIST Low Impact row "Add a mutation-verify-trip-wires rule to AGENTS.md Testing Conventions"** (nearest home; the errata line and the hermetic sentence are still owed)                                                |
| ~~templ-components docs and TODO rows (CHANGELOG, `AGENTS.md:93`, ROADMAP enum count)~~ | ~~waits for the landing answer~~ **→ routed to TODO_LIST Blocked (owner decisions) row "Adopt the templ-components signal chip once it is tagged"**                                                                                                       |
| ~~Scroll-shadow fallback check in a browser without scroll-state queries~~              | ~~no such browser at hand~~ **→ routed to ROADMAP section "Dashboard/UI raw ideas (2026-11-19 self-review)" row "a visual smoke (screenshot diff) for unstyled-class regressions"** (nearest home; no browser without scroll-state queries was available) |
| ~~Visual lanes for the chip patch (`nix run .#visual`, website)~~                       | ~~not run~~ **→ routed to TODO_LIST Blocked (owner decisions) row "Adopt the templ-components signal chip once it is tagged"**                                                                                                                            |

## d) Totally fucked up

1. **Eleven files are uncommitted on disk.** The daemon stopped committing
   around 16:30; the archived moves, the new report, the TODO and CHANGELOG
   purge, the script fix and the QA script exist only on disk.
   Severity: high (a reboot or a clean checkout loses the stretch).
   Root cause: daemon lag under IO pressure (AGENTS.md warns of 30+ minutes).
   Mitigation: none by me (I never commit); this report names it.
2. **CI is red on `a49f50f` and I did not read the matrix.** That tip was
   mid-sweep. Severity: medium. Mitigation: battery is green locally now.
3. **Three lanes died at 15:2x** (local model proxy refused connections);
   one had left a half-struck item that the formatter mangled. Restored from
   HEAD and resumed; cost about 40 minutes.
4. **The first QA script version was wrong three times** (strike offset,
   space insertion, list-index bug) and I applied it to the real files once
   before testing on a copy; restored from HEAD, then tested in a scratch
   repository under `~/.cache/qa/repo`.
5. **The templ-components directory is another actor's live workspace**
   (legal-pages recipes, demo, docs counts, a CSS regression to 4.3.3). I
   took the ten chip files only and touched nothing there.
6. **The producer count line was false in the 13-55 report** ("ready"): its
   jq was broken and printed 0 projects. Fixed and proven by a real run.

## e) What we should improve

| Problem                                                                            | Fix                                                                                                                                                                                                                                                   |
| ---------------------------------------------------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| ~~The archive gate counts routed arrows and number-outside strikes as open items~~ | ~~close routed §f items as `~~N. text~~ **→ routed …**`; write it into the writer note~~ done — rule in the writer note and AGENTS.md docs bullet; the archive gate passed 21 reports on 2026-11-28/29                                                |
| ~~Full-block strikes over paragraphs are not formatter-stable~~                    | ~~strike the first line only, end the verdict there, leave sub-bullets untouched~~ done — rule in the writer note "Formatter rules for swept reports"                                                                                                 |
| ~~A lane brief that forbids the only closure shape the archive gate accepts~~      | ~~put the struck-routed rule and the nested-list rule into the brief (done for the resumed lanes)~~ done — the lane brief (~/.cache/gsd-lanes/brief.md) carries the struck-routed rule, the nested-list rule and the 2026-11-29 archive-gate addendum |
| ~~The QA script grew by trial and error on real files~~                            | ~~test on a scratch repository first (now at `~/.cache/qa/repo`)~~ done — scripts/annotate-qa.mjs is in the repo and ran at 0 findings on every swept report                                                                                          |
| ~~No check that the daemon is keeping up~~                                         | ~~read `git status` after every step; the report must name uncommitted files~~ done — the daemon lagged again on 2026-11-28 night and caught up in bursts on 2026-11-29; each archive step re-read `git status` and `git log`                         |

## f) Next things (ranked by impact)

~~1. Get the 11 uncommitted files committed and pushed (daemon or owner), then read the CI matrix of that tip.~~ **→ routed to TODO_LIST High Impact row "Make CI green on master"**

~~2. Finish the sweep of the 13 unarchived reports and archive them.~~ **→ routed to TODO_LIST Low Impact row "Finish the docs/status sweep"**

~~3. Land the signal-chip repair (merge `signal-chip-repair`, tag, hub pin bump).~~ **→ routed to TODO_LIST Blocked row "Adopt the templ-components signal chip once it is tagged"**

~~4. Add the two digest rows the 23-09 sweep needs.~~ **→ routed to TODO_LIST Low Impact row "Finish the docs/status sweep"**

~~5. Run core and hub suites and `nix flake check` at the committed tip.~~ **→ routed to TODO_LIST High Impact row "Make CI green on master"**

## g) Questions I cannot answer myself

1. The daemon has not committed since about 16:30: do you restart it, or
   may I commit the 11 files myself this once?
2. templ-components: merge `signal-chip-repair` into master now, or redo it
   after `search-pair` landed, and who cuts the release tag?
3. Trash `~/.local/bin/docs-gates` and move the home-manager pin to the CI
   build's revision?
