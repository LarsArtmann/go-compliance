# go-branded-id

| Field            | Value                                                                                              |
| ---------------- | -------------------------------------------------------------------------------------------------- |
| Reviewed         | 2026-11-19 (T15 completion report — closes the audit's dep-graph coverage gap)                     |
| Group            | T15 (post-audit completion; sole-author verification, same contract as the 5-group fleet run)      |
| Consumer modules | core — **direct** (`go.mod` dep 1 of 2); hub — indirect via core                                   |
| Library version  | `v0.7.1` (pinned; equals latest tag — current)                                                     |
| Recent tags      | `v0.7.1`, `v0.7.0`, `v0.6.0`, …                                                                    |
| Modules          | single module `github.com/larsartmann/go-branded-id` (generic `ID[B, V]` + codecs, no sub-modules) |

## What the consumer uses (verified)

- **Two brands, two aliases, two constructors** — the entire domain-ID layer
  is `branded.go` (30 lines): `RepoBrand`/`SourceBrand` with `Name()`
  ("Repo:go-finding" rendering), `RepoName = id.ID[RepoBrand, string]`,
  `SourceName = id.ID[SourceBrand, string]`, `NewRepoName`/`NewSourceName`
  (`branded.go:14-30`).
- **The JSON codecs ARE the frozen v1 wire contract**: `MarshalV1` /
  `DecodeV1Report` serialize `RepoName` through the lib's JSON v1/v2
  implementations (`id_json_v1.go` / `id_json_v2.go`), including the
  documented zero-value-means-unset → `null` behavior the wire depends on
  (`branded.go:22-24`, pinned by the byte-exact golden fixture test).
- **Type-level separation actually earns its keep**: `WriteEvidence(ctx,
  repo RepoName, …)` (`reporter.go:48`, `filestore.go:40`) cannot be called
  with a source name; the hub's `OnWrite` hook carries `compliance.RepoName`
  across the module boundary (`hub/internal/cache/cache.go:61,90,100`).
- **String rendering in logs/errors** via `String()` (brand-prefixed), used
  throughout slog calls in the hub.

## What the consumer does not use (and why that is fine)

- `ValidateID` / `MustValidateID`: the frozen v1 wire tolerates the zero
  value by design (redacted/unknown repos in producer output); boundary
  validation would tighten `DecodeV1Report` against empty repo names, but
  that is a v2-wire decision, not a retrofit (see
  `docs/decisions/v2-wire-design.md`).
- `Compare` / `Or` / `FromPtr`: rows sort by derived state ranking, not ID
  order; no optional-ID fields exist.
- gob / binary / SQL / text codecs: the hub cache stores repo names as
  `TEXT` via its own scan (`queries.go:95,149` re-brands on read); the SQL
  `Valuer`/`Scanner` would only matter if the cache ever bound parameters
  as `RepoName` directly — it binds strings today.

## Verdict — **ADOPTED**

Utilization score **90** (4.5 of 5 weighted rows: the codec-and-brand core
is the product's type spine; the unused remainder is genuinely unneeded).
The library is doing exactly what a dep-light core wants: zero transitive
dependencies, one generic type, and codecs the wire contract leans on.

**Flip triggers:** a v2 wire that rejects empty/unknown repo names (adopt
`ValidateID` at the decode boundary); the cache binding `RepoName`
parameters directly (SQL codec becomes load-bearing); fleet-wide integer
IDs (out of scope for a repo-name domain).

---

## Addendum 2026-12-05 (tag watch): v0.8.0 exists — NOT a version bump for this repo; ADOPTED, unchanged

**Correction to the premise:** both consumer modules still pin `v0.7.1`
(`go.mod:6` direct; `hub/go.mod:77` indirect, same version in
`go.sum:27-28`). The newest tag in the library checkout is `v0.8.0`
(`git -C /home/lars/projects/go-branded-id tag`; 2026-11-21). This
addendum records what v0.8.0 would change if the pin were moved; it does
not move it.

- **Range reviewed:** `git log --oneline v0.7.1..v0.8.0` → 11 commits
  (1 release-cut, dependency/CI upkeep, auto-commits, docs).
  `git diff --stat v0.7.1..v0.8.0 -- '*.go'` is **EMPTY**: no Go source
  file changed. The diff touches `go.mod` (1 line), `CHANGELOG.md`,
  CI workflows, `flake.nix`/`flake.lock`, `scripts/pre-push-dual-test.sh`,
  docs and the website. The checkout HEAD (`b7c1056`) is 5 commits past
  the tag (linter `v0.6.1` chores); not reviewed.
- **What v0.8.0 changes** (`CHANGELOG.md:17-21` at the tag): the root Go
  directive rises `go 1.26` → `go 1.27` (the library's `go.mod` line 3 at
  the tag), because Go 1.27
  default-enables `goexperiment.jsonv2` while the jsonv2 API is
  language-gated at go1.27; the library's own v1 test legs now pin
  `GOEXPERIMENT=nojsonv2`. Consumers on Go 1.26 are told to stay on the
  previous release. Also the v0.7.1 CHANGELOG section was backfilled
  (that release had shipped without one).

### Effect on the symbols this repo uses

- **`ID[B, V]`, `NewID`** (`branded.go:14,17,27,30`): unchanged source.
  `id.go:55` and `id.go:58` at the tag are the same declarations.
- **JSON codecs behind `MarshalV1` / `DecodeV1Report`**: the two
  build-tagged files `id_json_v1.go` (`//go:build !goexperiment.jsonv2`,
  line 1) and `id_json_v2.go` (`//go:build goexperiment.jsonv2`, line 1)
  are byte-identical between the tags; the zero-value → `null` rule the
  wire depends on is in both (`id_json_v1.go:14-16`,
  `id_json_v2.go:14-16`).
- **Go floor:** this repo is already `go 1.27` (`go.mod:3`) and the hub
  `go 1.27.2` (`hub/go.mod:3`), above the new floor, so a bump is
  source- and toolchain-compatible.

**Nothing new to adopt:** v0.8.0 adds no API. The one takeaway is the
library's observation that on a 1.27 toolchain an unpinned "v1" build leg
silently compiles the json/v2 files — this repo's core builds with the
default toolchain settings, so whichever leg it compiles today it also
compiles after a bump; the byte-exact golden fixture test named above
would catch any wire change.

**Recommendation: do-not-adopt v0.8.0 now.** Zero benefit (no code
change), non-zero cost (a pin move in two `go.mod` files plus `go.sum`).
Pick it up with the next routine dependency sweep, not as its own change.

**Verdict: ADOPTED — unchanged** (no flip trigger fires; the report's
"equals latest tag" row is now stale — pinned `v0.7.1`, latest `v0.8.0`).
