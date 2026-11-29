# Status: every status report swept and archived (2026-11-29 07:30 CET)

**Scope line.** This report describes go-compliance HEAD `526ff0c` (re-pin: the
auto-commit daemon moves HEAD). It covers the session from 2026-11-28 19:20 to
2026-11-29 07:30 CET: the TODO-list sweep of every open status report, run
with lanes on `zai/glm-5.3-flash`, plus the gates re-run at the tip.

**Verified this session (command or artifact per claim):**

- Core and hub suites: `GOWORK=off go test -race -count=1 ./...` green in
  both modules (2026-11-28 19:3x).
- `nix flake check`: "all checks passed" for both modules (2026-11-29 06:0x).
- CSS determinism: `scripts/regen-ui.sh` and `go tool templ generate` (from
  `hub/`) left the three artifacts byte-identical (`git status` clean on them).
- Exit-code contract on a fresh build: `report --db /nonexistent/x.db` exits 75.
- Docs battery: annotate CLEAN, freshness `--audit-all` FRESH, routing 0
  unrouted, `dprint check` rc 0, `rows --strict` and `rows --bare` clean on
  every archived report (the `docs-gates run .` verdict is in §a).

**Not verified:** CI on the current tip (16 commits are local only, the daemon
has not pushed since 2026-11-28 15:40); the templ-components chip patch beyond
its earlier build/test/lint run; the hub binary against HEAD byte for byte (the
unit runs `f530768`; the tree changed in docs only since).

---

## a) Fully done

| Item                                                                                                                                                                                                                             | Evidence                                                                                                                                                                                       |
| -------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| ~~Sixteen reports swept and archived: 23-09, 16-12, 11-29, 12-06, 16-58, 18-12, 21-34, 00-01, 17-11, 11-52, 04-44, 06-10, 13-55, 17-05, 18-55~~                                                                                  | ~~`ls docs/status/archived`: 37 files; the manifest in `docs/status/archived/README.md` has 36 rows, sorted by date~~ done 2026-11-29: standing record of this session                         |
| ~~Every open item of those reports carries a verdict: done with evidence, superseded, NOT-DO, or routed to an existing row~~                                                                                                     | ~~`docs-gates annotate` CLEAN over 45 files; `docs-gates archive` dry-run lists nothing left to move~~ done 2026-11-29: standing record of this session                                        |
| ~~Owner items routed to real homes: about 20 new TODO_LIST rows, 7 digest rows, 4 ROADMAP sections, one STACK.md decision~~                                                                                                      | ~~`TODO_LIST.md` (High 3, Medium 2, Low 29 rows), `docs/status/owner-decisions-digest.md`, `ROADMAP.md`, `STACK.md` decision log 2026-11-29~~ done 2026-11-29: standing record of this session |
| ~~Living-doc gaps closed in place: the `--sort-by` FEATURES row, the Retiebreak glossary term, the digest lifecycle sentence, the disk-wins and NixOS-path rules in AGENTS.md, the evidence-schema note in the release runbook~~ | ~~`FEATURES.md`, `docs/DOMAIN_LANGUAGE.md`, the digest header, `AGENTS.md` (219 lines), `docs/notes/release-runbook.md`~~ done 2026-11-29: standing record of this session                     |
| ~~Citations repointed after every archive step: about 90 `docs/status/<report>.md` paths now name `docs/status/archived/`~~                                                                                                      | ~~`node ~/.cache/gsd-lanes/repoint.mjs` after each archive; annotate path check CLEAN~~ done 2026-11-29: standing record of this session                                                       |
| ~~Manifest rows sorted chronologically~~                                                                                                                                                                                         | ~~`node ~/.cache/gsd-lanes/sort-manifest.mjs`; `rows --strict` clean on the ledger~~ done 2026-11-29: standing record of this session                                                          |

## b) Partially done

| Item                             | Works now                                                                                       | Still open                                                                                                                                                |
| -------------------------------- | ----------------------------------------------------------------------------------------------- | --------------------------------------------------------------------------------------------------------------------------------------------------------- |
| ~~CI green on master~~           | ~~Local battery green; 12 of 14 jobs green on the last pushed tip (run 46161095099)~~           | ~~`docs gates` and `dprint + actionlint` were red on mid-sweep commits; the fixed tip is not pushed yet~~ -> TODO_LIST.md row "Make CI green on master"   |
| ~~templ-components signal chip~~ | ~~Chip-only patch on branch `signal-chip-repair` (worktree), build, vet, tests and lint green~~ | ~~Merge, release tag, visual lanes: owner answer (TODO_LIST Blocked row)~~ -> TODO_LIST.md row "Adopt the templ-components signal chip once it is tagged" |

## c) Not started

| Item                                  | Why not                                                                                                                                               |
| ------------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------- |
| ~~Hub redeploy from the current tip~~ | ~~Not needed: the unit runs `f530768` and the tree changed only in docs and tests since~~ NOT-DO 2026-11-29: no code change since the deployed commit |

## d) What went wrong

1. **A helper struck by item number alone and hit 22 wrong lines** in the
   11-29 report (every list in the file shares numbers 1 to 50). Restored from
   HEAD and redone by line number; the helper now takes line numbers only.
2. **The archive gate counts `N. ~~text~~` (number outside the strike) as
   open.** Found by calling the extractor directly after two lanes reported
   "all resolved" while the gate still skipped their files; 40 items converted,
   the rule went into the lane brief.
3. **The freshness gate flipped to DRIFT twice** while rows were minted: its
   token matching is statistical, so new TODO rows can genericize a token that
   an old item matched by accident. Both exposed items were real open items
   (00-53 §11 and §12, 16-58 §f9); each got a real verdict or row.
4. **AGENTS.md hit its 220-line limit** twice while two rules were added; three
   bullets were compacted to fit. The file sits at 219 lines with no room left.
5. **Two manifest edits damaged the ledger** (a stray blank line, a dropped
   row) before the rows were rebuilt from HEAD plus one line each.
6. **The generic token match hid two open items for a day** (00-53 §11, §12
   counted as harvested by accident); fixed by verdicts, not by rewording.

## e) What to improve

1. Route by line number, never by item number: one file has up to eight lists
   that share numbers.
2. Read a gate's source when two gates disagree about "open": the answer was
   one `go run` away and cost an hour of guessing.
3. Mint the routing rows first, then dispatch the sweep lanes: every lane
   ended with a NEEDS A HOME list that only the coordinator could resolve.

## f) Next things (ranked by impact)

1. Wait for the daemon to push master (16 commits local), then read the CI
   matrix of the new tip: `docs gates` and `dprint + actionlint` must be green
   (TODO_LIST High Impact row "Make CI green on master").
2. templ-components: merge `signal-chip-repair` or redo it after `search-pair`
   landed, and cut the tag the hub needs (TODO_LIST Blocked row "Adopt the
   templ-components signal chip once it is tagged").
3. Trash the stale `~/.local/bin/docs-gates` or move the home-manager pin
   (digest row "docs-gates fleet pin bump past `e305834`").
4. Run `scripts/pre-release-check.sh <next-version>` once CI is 14 of 14
   (TODO_LIST High Impact row).
5. The 29 new Low rows are real developer work (spec hardening, AGENTS rules,
   citation scope, bench job): pick from the top when the owner gives the go.

## g) Questions I cannot answer myself

1. **Push authority:** the daemon has not pushed since 2026-11-28 15:40; may I
   push master once (it carries the green docs tree), or do you restart the
   daemon?
2. **templ-components:** merge the chip branch now, or redo after `search-pair`
   landed; who cuts the release tag?
3. **Stale `~/.local/bin/docs-gates`:** trash it, or move the home-manager pin
   in crush-config?
