# Owner-Decisions Digest

> Every still-open policy, hygiene, and environment item routed out of the
> drained status reports (2026-11-20 corpus drain: 23-40 + 00-53 archived,
> 23-09 WP rows struck). One row each, source-cited. Nothing here is
> agent-executable: each row needs owner time, credentials, or a policy
> verdict. Living queues that already own rows are referenced, not
> duplicated (ROADMAP owner-decision queue, TODO_LIST blocked rows).
> Lifecycle: a row graduates to TODO_LIST or ROADMAP once it becomes
> actionable and dies when the owner answers it.

## Linter / policy verdicts (each gates recurring BuildFlow findings)

| Item                                                                | Source                          | What it needs                                                                                                                                                                                                                                         |
| ------------------------------------------------------------------- | ------------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| samber/lo adopt-or-suppress                                         | 23-40 §f14; ROADMAP owner queue | STACK.md decision-log entry; ~25 withheld rewrites                                                                                                                                                                                                    |
| go-humanize adopt/accept-with-reason                                | 23-40 §f15; ROADMAP owner queue | ADOPTED (reworded 2026-11-28): `hub/go.mod` requires `github.com/dustin/go-humanize` and STACK.md has the Chosen-foundation row; nothing owner-gated left (the three `humanize.Time` call sites' standing findings live in that row's revisit column) |
| branching-flow mixin suggestions: accept-with-reason, recorded once | 23-40 §f19                      | SETTLED 2026-11-27: deliberate non-fix, per the BuildFlow warning triage in AGENTS.md "Gates and Notes" (style in both modules; the wire-contract mirroring is intentional) — that triage paragraph is the record; do not "fix" it again              |
| vendorHash inline-vs-`vendorHash.nix` convention                    | 23-40 §f20                      | SETTLED 2026-11-27: deliberate non-fix, per the same triage (hashes stay inline; `buildflow -s nix-hash-fix` rewrites them in place) — no fleet convention change                                                                                     |
| `gateJSON`/`severityJSON` branding vs accept                        | 23-40 §f18                      | type-branding decision at the cache scan seam                                                                                                                                                                                                         |

## Flake / repo-shape conventions

| Item                                                                                | Source          | What it needs                                                       |
| ----------------------------------------------------------------------------------- | --------------- | ------------------------------------------------------------------- |
| `homepage` in the flake meta block                                                  | 23-40 §f21      | a URL decision (docs site does not exist yet)                       |
| `flake-parts` duplicate input → `follows` go-nix-helpers, or silence                | 23-40 §f22      | input-graph decision                                                |
| structure-linter layout items (`assets/`, root `internal/`, README install section) | 23-40 §f23      | accept-with-reason record; README install section is the cheap half |
| minimal `.buildflow.yml` (documented skips) vs permanent auto-detection             | 23-40 §f24, §g3 | canonical-gate policy call                                          |

## Environment hygiene (owner machine, BuildFlow-owned)

| Item                                                                                 | Source     |
| ------------------------------------------------------------------------------------ | ---------- |
| `VACUUM` the 1.04 GB BuildFlow state DB                                              | 23-40 §f25 |
| Delete the expendable 0.51 GB cache DB                                               | 23-40 §f26 |
| Rebuild the BuildFlow binary from HEAD; verify PATH precedence (BuildFlow#81)        | 23-40 §f27 |
| `buildflow doctor` after the reinstall                                               | 23-40 §f28 |
| `buildflow format` once (stale formatter fingerprint)                                | 23-40 §f29 |
| Re-run `buildflow -s lychee` + `-s vulnix` (both failed on the old hash)             | 23-40 §f4  |
| On-demand scans once the devShell builds: gitleaks, codespell, markdown-lint         | 23-40 §f40 |
| Confirm lychee's 4 path-excluded files are intentional                               | 23-40 §f41 |
| Full `buildflow --build-mode=full` re-run: target 114/114, 0 error-severity findings | 23-40 §f32 |

## BuildFlow upstream candidates (verify-before-filing, then github-voice; needs the upstream mandate from ROADMAP)

| Candidate                                                                                                                                | Source                              |
| ---------------------------------------------------------------------------------------------------------------------------------------- | ----------------------------------- |
| Root-module go-auto-upgrade scan including `hub/` files (scan-boundary gap)                                                              | 23-40 §f42                          |
| Resume-checkpoint SQLITE_BUSY resilience (lost timings, unusable `--resume` under lock contention)                                       | 23-40 §f43                          |
| structure-linter FP feedback path (fixture script in `scripts/`, `docs/assets` as `assets/`)                                             | 23-40 §f44                          |
| BuildFlow failure-log retention: upload the full gomega diff of a failed step so flake diagnoses never start from a truncated paste      | 16-58 §f29, §e4 (routed 2026-11-29) |
| io_metrics churn-normalized expectation (per-run `files_hashed` expectation tracks tree churn; an upstream idea, not this repo's to fix) | 16-12 §f17 (routed 2026-11-28)      |

## Fleet-layer (outside this repo)

| Item                                                                                | Source                                               | What it needs                                                                                      |
| ----------------------------------------------------------------------------------- | ---------------------------------------------------- | -------------------------------------------------------------------------------------------------- |
| docs-gates fleet pin bump past `e305834` (adds the `rows` verb the skill documents) | AGENTS annotate-writer errata, T9 verdict 2026-11-20 | crush-config / fleet nix pin bump; in-repo writer aliases cover the gap                            |
| go-idempotency Q2 parent exemption + Q3 idemtest release prep                       | 22-27 §f37 (routed 2026-11-28)                       | owner verdict in the go-idempotency repo; library-policy's companion rule already demands idemtest |

## Still-gated from the CI-activation report (00-04 §g)

| Question                                                                   | State                                                                                                                                                                                                                              |
| -------------------------------------------------------------------------- | ---------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| g2: bench baseline re-record policy                                        | VERIFY done 2026-11-20 — claim PROVEN on the current tree (fold @341 = 107µs vs the ≈150µs FEATURES claim; alloc shapes identical). `benchmarks/baseline.txt` stays M27-era; re-record is the owner's call and otherwise optional. |
| g3: FLAKE_PAT creation (GitHub + Forgejo, read-only Contents on go-daemon) | OPEN — un-skips the CI hub/flake jobs (currently green-but-skipping).                                                                                                                                                              |

## Operator surface and tooling hygiene (routed 2026-11-28)

| Item                                                                                                                                                                       | Source                                   | What it needs                                                                                                   |
| -------------------------------------------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------- | --------------------------------------------------------------------------------------------------------------- |
| `/readyz` warn surface: banner on the dashboard page, or JSON and logs only (who reads warnings)                                                                           | 23-09 §f7, §f22, §f3 (routed 2026-11-28) | owner verdict on the intended operator surface; a banner is a follow-up TODO row only if the verdict says so    |
| gopls stale diagnostics (editor reports lines that no longer exist; `node --check` is the truth for scripts)                                                               | 23-09 §f33 (routed 2026-11-28)           | if it persists next session: file against the crush-config LSP config (verify-before-filing, then github-voice) |
| Crush hook proposal (owner mandate needed): block `$?` reads after pipelines in the crush rc, or a lint for shell snippets; post-mortem sketch of the pipe-masking pattern | 18-12 §f21, §f50 (routed 2026-11-29)     | owner mandate for a crush-config change (sibling repo, not this one)                                            |

## Flake and test-clock decisions (routed 2026-11-29)

| Item                                                                                                               | Source                                        | What it needs                                                     |
| ------------------------------------------------------------------------------------------------------------------ | --------------------------------------------- | ----------------------------------------------------------------- |
| Ginkgo `FlakeAttempts` policy (recommendation on record: banned, it masks real flakes)                             | 16-58 §f10 (routed 2026-11-29)                | owner verdict; one AGENTS.md line once the file has room          |
| Deterministic clock seam for `FileSource` (`now func() time.Time` field plus an internal spec) versus margins-only | 16-58 §f11, §f43, §c, §g2 (routed 2026-11-29) | owner decision (Q2); the decision then goes into AGENTS.md        |
| Scheduled flake-hunt job (suite times N seeds): run it or not, with the cost/benefit call written down             | 16-58 §f30 (routed 2026-11-29)                | owner call; a CI job follows only from a yes                      |
| docs-gates pre-commit hook for AGENTS.md edits (the battery runs on demand only today)                             | 16-58 §f47 (routed 2026-11-29)                | policy call: hook cost versus the CI gate that already catches it |

~~1. T2/CHANGELOG-cut timing
execution order; the `[0.1.0]` cut landed same-day at the 77881b3 boundary.~~ done — resolved by the owner's 2026-11-20 blanket
