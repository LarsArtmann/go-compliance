> **Live remainder:** archived 2026-11-28 by the cadence ritual. All open rows were verified
> harvested/routed at archive time (freshness --audit-all + routing +
> annotate green over the corpus); owning sections live in the living
> docs (TODO_LIST.md, ROADMAP.md).

# Docs battery green, six reports archived, hub redeployed with the scroll shadow (2026-11-28 17-05)

**Scope line.** go-compliance at HEAD `a49f50f` plus uncommitted edits (run
17:02 CET; the auto-commit daemon commits them), templ-components at master
`bb6b3197` (bare repository; the signal-chip repair now lives as a patch on
branch `signal-chip-repair`, work tree `~/.cache/worktrees/tc-signal-chip-repair`,
uncommitted and unpushed), library-policy at `68974c3`. Covers 14:17 to
17:05 CET, the stretch after the 13-55 report. Verified with commands:
`docs-gates run .` (10 of 10 PASS), `dprint check` (rc 0),
`scripts/deploy-hub.sh` (rc 0, its own gates and the LAN harness),
the empty-fleet harness on a fixture outside `/tmp`, `scripts/deploy-fleet-evidence.sh --run`
(twice), the CI job matrices of runs 46135477715 and 46119801697, per-module
build, vet, test and `nix run .#lint` in the templ-components work tree.
NOT verified: the templ-components visual lanes (`nix run .#visual`,
website), CI on the final tip, the scroll-shadow fallback in a browser
without scroll-state queries.

## a) Fully done

| Item                                                                                                 | Evidence                                                                                                                                                                                                        |
| ---------------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| ~~Annotation QA and repair tool rebuilt inside the repo~~                                            | ~~`scripts/annotate-qa.mjs`; `node --check` clean; rules in `docs/notes/docs-health-annotate-writer.md`~~ done — standing record of the 2026-11-28 session, evidence unchanged; Verified 2026-11-29             |
| ~~Formatter root cause found and pinned (dprint nests a struck item that touches a bare neighbour)~~ | ~~reproduced in `~/.cache/qa/repo/exp`, recorded in the writer note and the AGENTS.md docs bullet (219 lines)~~ done — standing record of the 2026-11-28 session, evidence unchanged; Verified 2026-11-29       |
| ~~Repair pass two applied to nine reports, stable under repeated `dprint fmt`~~                      | ~~`node scripts/annotate-qa.mjs --base add` prints 0 findings for every swept file~~ done — standing record of the 2026-11-28 session, evidence unchanged; Verified 2026-11-29                                  |
| ~~Docs battery green: 10 of 10 gates~~                                                               | ~~`docs-gates run .` PASS at 16:5x~~ done — standing record of the 2026-11-28 session, evidence unchanged; Verified 2026-11-29                                                                                  |
| ~~Six reports archived with manifest rows: 21-17, 11-30, 21-24, 00-04, 22-27, 17-47~~                | ~~`docs/status/archived/README.md`; 13 unarchived (threshold 15)~~ done — standing record of the 2026-11-28 session, evidence unchanged; Verified 2026-11-29                                                    |
| ~~Annotate gate clean (was 7 findings)~~                                                             | ~~`docs-annotate: 0 finding(s)`~~ done — standing record of the 2026-11-28 session, evidence unchanged; Verified 2026-11-29                                                                                     |
| ~~CI matrices read: both failed runs were red on `docs gates` only~~                                 | ~~13 of 14 jobs success on runs 46135477715 and 46119801697~~ done — standing record of the 2026-11-28 session, evidence unchanged; Verified 2026-11-29                                                         |
| ~~Living-docs edits of the earlier lane verified against the tree~~                                  | ~~`app.css` selectors, `go mod why -m github.com/samber/do/v2`, `discovered_go_projects`, harness `scrollShadow`~~ done — standing record of the 2026-11-28 session, evidence unchanged; Verified 2026-11-29    |
| ~~FEATURES benchmark claim and ROADMAP owner queue corrected~~                                       | ~~FEATURES.md 107µs note; ROADMAP.md tag-timing and go-humanize lines~~ done — standing record of the 2026-11-28 session, evidence unchanged; Verified 2026-11-29                                               |
| ~~Hub redeployed with the scroll shadow; empty-fleet harness green~~                                 | ~~`compliance-hub` at `f530768`, `scripts/deploy-hub.sh` rc 0, fixture `~/.cache/compliance-fixtures/empty-v1.json`~~ done — standing record of the 2026-11-28 session, evidence unchanged; Verified 2026-11-29 |
| ~~Producer deploy bug fixed (`jq $arg.root` undefined)~~                                             | ~~`scripts/deploy-fleet-evidence.sh`; second run prints 211 rows, 209 Go projects known~~ done — standing record of the 2026-11-28 session, evidence unchanged; Verified 2026-11-29                             |
| ~~Five done TODO rows purged into the CHANGELOG~~                                                    | ~~`safe-strike.sh --batch --apply --purge`, battery PASS afterwards~~ done — standing record of the 2026-11-28 session, evidence unchanged; Verified 2026-11-29                                                 |
| ~~templ-components signal-chip repair rescued from the orphaned directory~~                          | ~~`~/.cache/gsd-lanes/tc-chip-repair.patch`; build, vet, tests, lint green on the branch~~ done — standing record of the 2026-11-28 session, evidence unchanged; Verified 2026-11-29                            |

## b) Partially done

| Item                             | Works now                                     | Still open                                                                                                                                                                                                         |
| -------------------------------- | --------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| ~~Status-report sweep~~          | ~~6 of 19 archived; battery green~~           | ~~13 reports keep open items (row in TODO_LIST)~~ done — finished 2026-11-29: every report is archived except this one and its successor                                                                           |
| ~~templ-components signal chip~~ | ~~Patch verified by build, test, lint~~       | ~~Landing, release tag, visual lanes: owner answer~~ **→ routed to TODO_LIST Blocked (owner decisions) row "Adopt the templ-components signal chip once it is tagged"**                                            |
| ~~CI green on the final tip~~    | ~~Only `docs gates` was red on earlier tips~~ | ~~The runs for the final commits were not read~~ **→ routed to TODO_LIST High Impact row "Make CI green on master"** — 2026-11-29: `docs gates` and `dprint + actionlint` red on mid-sweep commits, 12 of 14 green |

## c) Not started

| Item                                                                            | Why not                                                                                                                                                                                                                                                   |
| ------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| ~~Sweeps of the 13 remaining unarchived reports~~                               | ~~out of this stretch; TODO row~~ done — done 2026-11-29: every remaining report was swept and archived (docs/status/archived/README.md)                                                                                                                  |
| ~~Scroll-shadow fallback in a browser without scroll-state queries~~            | ~~no such browser at hand~~ **→ routed to ROADMAP section "Dashboard/UI raw ideas (2026-11-19 self-review)" row "a visual smoke (screenshot diff) for unstyled-class regressions"** (nearest home; no browser without scroll-state queries was available) |
| ~~Errata line in the archived 20-29 plan; hermetic-test sentence in AGENTS.md~~ | ~~not reached~~ **→ routed to TODO_LIST Low Impact row "Add a mutation-verify-trip-wires rule to AGENTS.md Testing Conventions"** (nearest home; the errata line and the hermetic sentence are still owed)                                                |

## d) Totally fucked up

1. Three lanes died at 15:2x: the local model proxy (127.0.0.1:8107) refused
   connections. Their files were repaired mechanically, one was restored from
   HEAD, and all three resumed with their context and finished.
2. The orphaned templ-components directory also holds another actor's live
   legal-pages work (recipes, demo, docs counts, a CSS regression to 4.3.3).
   Only the ten signal-chip files were taken; the rest is not mine.
3. The first producer run printed "knows 0 Go project(s)" because of the jq
   bug; the claim in the 13-55 report that the line was ready was false.

## e) What we should improve

| Problem                                                                      | Fix                                                                                                                                                                                                        |
| ---------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| ~~The archive gate counts routed arrows and number-outside strikes as open~~ | ~~close routed §f items in the struck-routed form `~~N. text~~ **→ routed …**`~~ done — rule in AGENTS.md docs bullet and docs/notes/docs-health-annotate-writer.md; verified by 21 archives on 2026-11-29 |
| ~~Full-block strikes over paragraphs are not dprint-stable~~                 | ~~strike the first line only and end the verdict there (lane B and C finding)~~ done — rule in the writer note "Formatter rules for swept reports"; verified by the 2026-11-28/29 sweeps                   |
| ~~An item number followed by a digit (`192.168`) parsed as an item~~         | ~~`NUMBERED` refuses a digit after the dot~~ done — scripts/annotate-qa.mjs `NUMBERED` refuses a digit after the dot; stable across every swept report                                                     |

## f) Next things

~~1. Land the signal-chip repair: the patch is verified on branch `signal-chip-repair`; who merges it and who cuts the tag the hub needs is an owner call.~~ **→ routed to TODO_LIST Blocked row "Adopt the templ-components signal chip once it is tagged"**

~~2. Finish the sweep of the 13 unarchived reports with the QA script after every format pass, then archive them.~~ **→ routed to TODO_LIST Low Impact row "Finish the docs/status sweep"**

~~3. Read the CI matrix of the final tip once the daemon pushed it; the docs battery is green locally, so a red job there is a new finding.~~ **→ routed to TODO_LIST High Impact row "Make CI green on master"**

## g) Questions I cannot answer myself

1. templ-components: merge branch `signal-chip-repair` into master, or redo
   it after `search-pair` has landed? And who tags the release the hub needs
   before it can adopt the chip?
2. The other two docs-gates binaries: trash `~/.local/bin/docs-gates` and
   move the home-manager pin to the CI build's revision?
