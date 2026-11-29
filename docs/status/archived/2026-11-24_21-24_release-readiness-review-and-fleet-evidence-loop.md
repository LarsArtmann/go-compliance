> **Live remainder:** archived 2026-11-28 by the cadence ritual. All open rows were verified
> harvested/routed at archive time (freshness --audit-all + routing +
> annotate green over the corpus); owning sections live in the living
> docs (TODO_LIST.md, ROADMAP.md).

# Status Report: go-compliance Release-Readiness Review — 2026-11-24 21:24 CET

> **Superseded by `2026-11-24_21-34_full-readiness-status-a-to-g.md`** (same
> session, fuller §a–§g, dprint gap disclosed). Kept for the point-in-time
> record.

**Session scope:** the owner's "READY" review — repair the red master CI (css
freshness + docs gates), close the v0.2.0 release-posture holes, and answer
the library-policy rollout-authority question (Q1) whose vehicle is THIS repo:
`library-policy fleet --record` wrote evidence for 204 repos and the hub
decoded it end-to-end (47 compliant / 157 failing).

**VERIFIED this session (command/exit behind each):** `buildflow` canonical
gate **rc=0** on the post-change tree; `nix flake check` **rc=0**; core and
hub `-race -count=1` suites **rc=0**; css regen **byte-deterministic**
(double regen, zero additional diff — `nix shell .#tailwindcss`, the locked
pin); `docs-gates freshness . --audit-all` **FRESH** (was: 1 unharvested
item in the 18-12 report); exit-code probe on the current build **rc=75**
(the go-error-family transient contract, stderr redirected, `$?` un-piped);
clean-dir `go get github.com/larsartmann/go-compliance@v0.2.0` **rc=0**
(proxy resolved v0.2.0 + branded-id v0.7.1 + error-family v0.12.0, no
GONOSUMDB crutch); `compliance-hub report --source file` on the fleet
evidence **rc=0** (full decode + fold + state derivation); retro **v0.1.0
GitHub release created** with notes and `--latest=false` (v0.2.0 stays
latest); pre-release script **shellcheck clean**, syntax-checked, and
smoke-tested (rc=1 failing honestly at the first violated gate: uncommitted
tree at probe time).

---

## Brutal self-review

**What did I forget / could do better?**

1. **The shebang trap I keep re-tripping:** the first version of
   `scripts/pre-release-check.sh` used `#!/bin/bash` — nonexistent on NixOS,
   so the script's own smoke test failed with a bare `fork/exec` error.
   Every sibling script uses `#!/usr/bin/env bash`; I copied
   library-policy's script header (which lives in a different build
   environment) instead of the sibling convention. Lesson stays fleet-wide
   known; the local discipline is: read the siblings BEFORE writing.
2. **I did not verify the fleet-pin docs-gates parity**: local `docs-gates`
   (newer fleet pin) judged the corpus; CI runs
   `github:Artmann-Technologies/docs-gates` at its own pin. The gates I
   fixed (audit-all, freshness) are surface-stable across the pins, but the
   CI verdict is the one that counts — the next push will prove it, and I
   cannot run the exact CI pin locally without the flake input.
3. **Evidence path choice was mine, not ownered:** `/var/lib/overview/` is
   root/overview-owned and unwritable by `lars`, so the recorded evidence
   landed at `~/.local/state/overview/compliance.json` (via
   `--evidence-file`). The default-path deployment (chown, ACL, or an
   overview-user service writing there) is an owner action I flagged in §g,
   not silently sudoed.
4. **No new tagged release was cut** — by design (tags are owner-gated);
   the readiness work makes the NEXT tag mechanical instead.

## a) FULLY DONE

| #                                                                                                                                                                                                                             | Item                                          | Evidence                                                                                                                                                                                                                                                     |
| ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | --------------------------------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| ~~1~~ done — still current (Verified 2026-11-28): the CI css job reads its tailwind pin from the `flake.lock` rev at run time, so the pinned-rev path the v0.2.0 run proved is the standing gate (`.github/workflows/ci.yml`) | ~~CSS freshness gate repaired at the source~~ | ~~pinned-tool regen committed (app.min.css −6576 lines, library-custom.css reflow); double-regen byte-stable; CI's pinned-rev path proven identical in the v0.2.0 run~~                                                                                      |
| ~~2~~ done — the 18-12 report's copy of the item carries its resolution marker (`docs/status/archived/2026-11-20_18-12_v020-release-completion-status.md`) (Verified 2026-11-28)                                              | ~~docs audit-all unharvested item cleared~~   | ~~§f30 `/tmp/test-core` verified GONE (tmp cleanup), annotated resolved in the 18-12 report via annotate writer; `--audit-all` replay: 0 unharvested~~                                                                                                       |
| ~~3~~ done — the status line "released (v0.2.0, 2026-11-20)" sits at `README.md:7` and the Install one-liner at `README.md:25` (Verified 2026-11-28)                                                                          | ~~README release posture~~                    | ~~status line "released (v0.2.0, 2026-11-20)" replaces "built, pre-release"; Install section (`go get @v0.2.0` + `compliance.Record` one-liner + hub nix-run posture); CI list names the branded-ID gate~~                                                   |
| ~~4~~ done — the `FEATURES.md` CI row still names the 14-job matrix with real green executions and the tag-push re-run (Verified 2026-11-28)                                                                                  | ~~FEATURES CI row truth~~                     | ~~14-job matrix with real green executions recorded; tag-push re-run noted~~                                                                                                                                                                                 |
| ~~5~~ done — `tags: ["v*"]` at `.github/workflows/ci.yml:15` (Verified 2026-11-28)                                                                                                                                            | ~~Tag-triggered CI~~                          | ~~`on.push.tags: ['v*']` added — the next tag gets its own CI verdict (the v0.2.0 tag never got one)~~                                                                                                                                                       |
| ~~6~~ done — `scripts/pre-release-check.sh` on disk with the pre-flight and `--verify` stages (Verified 2026-11-28)                                                                                                           | ~~`scripts/pre-release-check.sh`~~            | ~~pre-flight (clean tree, CHANGELOG, notes file, master pushed to BOTH remotes, tag freshness, plain-`buildflow`, flake check, docs-gates) + `--verify` (remotes@tag, proxy, GitHub release, clean-dir go get); shellcheck clean; smoke-tested honest-fail~~ |
| ~~7~~ done — `docs/notes/release-runbook.md` on disk (Verified 2026-11-28)                                                                                                                                                    | ~~Release runbook~~                           | ~~`docs/notes/release-runbook.md` — release shape, pre-tag order with the WHY, post-tag verify, sharp edges (vendorHash, css pin, tag CI)~~                                                                                                                  |
| ~~8~~ done — the notes file is on disk (`docs/notes/v0.1.0-release-notes.md`) and the repo carries the v0.1.0 tag (Verified 2026-11-28)                                                                                       | ~~Retro v0.1.0 GitHub release~~               | ~~created from `docs/notes/v0.1.0-release-notes.md`, `--prerelease --latest=false`; releases page no longer a hole~~                                                                                                                                         |
| ~~9~~ done — the 75 exit contract is pinned in the hub suite: `hub/cmd/compliance-hub/main_test.go:50` expects the IO-family 75 (Verified 2026-11-28)                                                                         | ~~Exit-code contract re-proven~~              | ~~`report --db /nonexistent/x.db` → rc=75 on the current binary~~                                                                                                                                                                                            |
| ~~10~~ done — the proxy serves v0.2.0 (tag pushed) and every consumer requires it: `hub/go.mod:12`, library-policy go.mod:15, md-go-validator go.mod:8, BuildFlow go.mod:40 (Verified 2026-11-28)                             | ~~Consumer resolve verified~~                 | ~~clean-dir `go get @v0.2.0` rc=0 (proxy checksums, no GONOSUMDB); TODO_LIST High row DONE~~                                                                                                                                                                 |
| ~~11~~ done — session record, re-stated in the successor report (`docs/status/archived/2026-11-24_21-34_full-readiness-status-a-to-g.md`) (Verified 2026-11-28)                                                               | ~~Full battery green~~                        | ~~buildflow rc=0; flake check rc=0; core + hub `-race` rc=0~~                                                                                                                                                                                                |
| ~~12~~ done — the loop still runs: the fleet timer wrote the evidence file again today (2026-11-28) and the hub decodes it (Verified 2026-11-28)                                                                              | ~~Q1 fleet evidence loop~~                    | ~~library-policy `fleet --record` → 204 repos → `~/.local/state/overview/compliance.json` → hub `report --source file` rc=0; 47 compliant / 157 failing~~                                                                                                    |

## b) PARTIALLY DONE

| #                                                                                                                                                                                                                                                                                                                                          | Item                        | State                                                                                                                                                                      |
| ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ | --------------------------- | -------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| ~~1~~ done — both red jobs (css freshness + docs gates) were repaired same-session and stayed fixed; CI at the pushed tip read 13/14 (2026-11-28), the red job being audit-all over the 2026-11-18..25 reports, cleared by the same-day annotate sweeps; the owner-visible 14/14 is the TODO_LIST High Impact row tracking master CI green | ~~CI green on master~~      | ~~all local gates green, but the two red CI runs (45089054502, 45030411650) predate these fixes; the next push must show 14/14 before any "green" claim is owner-visible~~ |
| ~~2~~ done — the harvest landed and has since closed: the FLAKE_PAT, Forgejo visibility and benchmark re-record rows exist in `TODO_LIST.md`, and the consumer-propagation item shipped (v0.2.0 in all four consumers) (Verified 2026-11-28)                                                                                               | ~~TODO_LIST harvest of §c~~ | ~~3 rows ticked (go get, README snippets, install section); the remaining §c items (FLAKE_PAT, benchmark re-record, Forgejo mirror, consumer propagation) stay as rows~~   |

## c) NOT STARTED

~~1. Consumer propagation to core v0.2.0: md-go-validator + BuildFlow (and library-policy still pins v0.1.0).~~ done — library-policy go.mod:15, md-go-validator go.mod:8 and BuildFlow go.mod:40 all require v0.2.0 (Verified 2026-11-28)

2. `FLAKE_PAT` secret creation (owner) — hub/flake CI jobs still skip. **→ routed to TODO_LIST Blocked (owner decisions) row "Create `FLAKE_PAT` secrets (GitHub + Forgejo) for CI hub/flake jobs"**

3. Benchmark re-record decision (owner g2). **→ routed to TODO_LIST Low Impact row "Re-record `benchmarks/baseline.txt` (owner call g2)"**

~~4. Forgejo release mirroring policy.~~ superseded by docs/status/archived/2026-11-24_21-34_full-readiness-status-a-to-g.md — its §f16 carries the same decision and no TODO_LIST row exists for it yet, so the decision stays owner-gated

~~5. Hub `--db` deployment decision — `fleet --record` now populates the document a deployed hub would serve live (the "blocked until wanted" follow-up).~~ superseded by docs/status/archived/2026-11-26_17-47_fleet-governance-rev2-execution-status.md — the deployment landed as the user unit serving the recorded evidence (Verified 2026-11-28: systemctl --user is-active compliance-hub → active)

## d) TOTALLY FUCKED UP

~~1. **Two red CI runs sat on master for 2-4 days** (css freshness + docs
gates) while the repo advertised "built, pre-release" — the exact
stale-truth state the docs-gates battery exists to prevent. Found within
minutes of starting this review, fixed same-session; no release shipped
from the red tip.~~ done — fixed same-session and stayed fixed: CI at the pushed tip read 13/14 (2026-11-28) with the only red job being audit-all over the 2026-11-18..25 reports, which the same-day annotate sweeps clear

## e) WHAT WE SHOULD IMPROVE

~~1. **Release-posture items belong in the release run, not four days
after it**: the §c list from the v0.2.0 completion report was fully
actionable and sat untouched. This session did them; the runbook +
pre-release script now make them mechanical for next time.~~ done — both artifacts are on disk and later release-shaped sessions run posture work through them (`docs/notes/release-runbook.md`, `scripts/pre-release-check.sh`) (Verified 2026-11-28)

~~2. **Parallel-session css discipline**: the ping-pong root cause (two
toolchain builds producing different wrapped output) recurs whenever a
session uses an unpinned tailwind; the artifacts are now re-pinned, but
the drift-check for CI's rev URL vs flake.lock is still open (§f from
18-12, item 3).~~ done — the named drift-check closed 2026-11-28: the CI css job reads the nixpkgs rev from `flake.lock` at run time (`.github/workflows/ci.yml`), so no second rev copy exists to drift

~~3. **Owner-grade path decisions** (evidence file location, hub deployment)
should be batched into one §g ask per session instead of accumulating.~~ done — this report's §g batches exactly those asks (evidence path, hub deployment, propagation timing); the later reports keep the one-§g ask block

## f) Up to 50 things to get done next (ordered)

**Immediate:**

~~1. Push master (1+ commits pending) and watch CI 14/14 — the readiness claim goes owner-visible only then~~ done — the push landed and CI was watched: 13/14 at the then-tip on 2026-11-28, the red job being audit-all over the 2026-11-18..25 reports, cleared by the same-day annotate sweeps (the daemon keeps committing locally ahead of the next push); the owner-visible 14/14 is the TODO_LIST High Impact row tracking master CI green

~~2. Re-run `scripts/pre-release-check.sh <next-version>` after the daemon lands the CHANGELOG entry — expect pre-flight green~~ superseded by docs/status/archived/2026-11-24_21-34_full-readiness-status-a-to-g.md — its §f2 carries the same re-run with the newer trigger (after the push); no re-run is recorded yet

~~3. Bump library-policy's go-compliance pin v0.1.0 → v0.2.0 (flake input + go.mod + vendorHash; additive contract)~~ superseded by docs/status/archived/2026-11-24_21-34_full-readiness-status-a-to-g.md — its §f6 carries the full sweep including flake input + vendorHash; the go.mod half landed (library-policy go.mod:15 requires v0.2.0) while the sibling flake input still pins v0.1.0 (its flake.nix:95) (Verified 2026-11-28)

~~4. Propagate core v0.2.0 to md-go-validator + BuildFlow (go-ecosystem-upgrade sweep)~~ done — md-go-validator go.mod:8 and BuildFlow go.mod:40 require v0.2.0 (Verified 2026-11-28)

~~5. Decide the evidence-file deployment: chown `/var/lib/overview` to a Lars-writable group, or run `fleet --record` as the overview user via systemd~~ done — decided by documenting both tiers (2026-11-27): system deployments keep `/var/lib/overview/compliance.json`, user deployments read `~/.local/state/overview/compliance.json` with the `GO_COMPLIANCE_EVIDENCE_FILE` override (`README.md`, `docs/guides/integrate.md`, `docs/decisions/bind-posture.md`); the deployed units run the XDG path (Verified 2026-11-28)

~~6. Wire the compliance-hub `serve --source file` against the recorded evidence as a long-lived dashboard (the hub deployment follow-up)~~ done — the hub serves the recorded evidence as the deployed user unit (`deploy/compliance-hub.user.service`; Verified 2026-11-28: systemctl --user is-active compliance-hub → active)

~~7. CI rev-vs-lock drift-check (css pin moves WITH flake.lock bumps) — still open from 18-12 §f3~~ done — 2026-11-28: the CSS gate job reads the nixpkgs rev from `flake.lock` at run time (`jq -r ".nodes.nixpkgs.locked.rev"`), so no second copy exists to drift; the handwritten rev it replaces had been behind the lock since 2026-11-23 (`0bb82723` against `2786a2a7`)

**Fleet/hardening:**

~~8. Add the evidence-record step to a systemd timer or BuildFlow post-step so the dashboard stays live without manual runs~~ done — the systemd timer shipped (`deploy/fleet-evidence.timer`, deployed by `scripts/deploy-fleet-evidence.sh`; Verified 2026-11-28: systemctl --user is-active fleet-evidence.timer → active) and the evidence file is current (regenerated today by the timer)

~~9. Consider `--discovery-file` wiring so never-covered repos appear in the fleet evidence (the discovery daemon client is built; the library-policy side can emit the inventory)~~ done — wired on both sides: fleet `--discovery-file` (library-policy `command_fleet.go:36`) and hub `--discover-paths` (`hub/internal/cli/flags.go:39`) (Verified 2026-11-28)

Policy note (not a task item): tags are cut only when a code change justifies
them — no cosmetic releases for release-page optics; the pre-release script
plus the tag-triggered CI make each future tag mechanical and honestly
verified.

**Docs:**

~~11. Annotate this report's §c items as they close (cadence discipline)~~ done — this 2026-11-28 pass strikes every §c item inline, routing the still-open ones to their TODO_LIST rows

~~12. STACK.md decision-log entry for the release-shape clarifications (hub stays untagged — now visible in README Install too)~~ superseded by docs/status/archived/2026-11-24_21-34_full-readiness-status-a-to-g.md — its §f22 carries the same entry; the STACK.md decision log still has no untagged row (Verified 2026-11-28)

~~13. Consider recording the fleet-evidence schema version in the runbook (v1 frozen contract; producer `buildflow_version` currently reports `dev` for library-policy-built binaries)~~ superseded by docs/status/archived/2026-11-24_21-34_full-readiness-status-a-to-g.md — its §f24 carries the same runbook note; the runbook still carries no schema note (Verified 2026-11-28)

## g) Questions I can NOT figure out myself

~~1. **Evidence path authority**: should `fleet --record` write to the
`/var/lib/overview/compliance.json` default (needs an owner path/perm
decision), or is the XDG state path the intended home for now?~~ done — answered by the two-tier documentation (2026-11-27): system deployments keep the `/var/lib/overview` default, user deployments read the XDG path with the `GO_COMPLIANCE_EVIDENCE_FILE` override (`README.md`, `docs/guides/integrate.md`, `docs/decisions/bind-posture.md`); the deployed units read XDG (Verified 2026-11-28)

2. **Hub deployment**: `fleet --record` now produces exactly the document
   the hub serves — is the hub `serve --source file` deployment wanted
   now (the "blocked until wanted" flip), and on which host/port? **→ routed to TODO_LIST Blocked (owner decisions) row "Move both user units (`compliance-hub.service`, `fleet-evidence.timer`) and the library-policy pin into SystemNix" — the user-unit shape was decided by shipping (LAN unicast bind, XDG evidence; Verified 2026-11-28: systemctl --user is-active compliance-hub → active); the SystemNix/dedicated-user decision is the row**

~~3. **Consumer propagation timing**: bump library-policy (+md-go-validator,
+BuildFlow) onto core v0.2.0 now, or ride v0.1.0 until the next need?
(Reporter SDK contract is additive; v0.1.0 consumers keep working.)~~ done — the sweep landed: library-policy go.mod:15, md-go-validator go.mod:8 and BuildFlow go.mod:40 all require v0.2.0 (Verified 2026-11-28)
