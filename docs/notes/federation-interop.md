# Federation Interop: compliance hub ↔ go-health-dashboard

**Status: research note (M25/F103-F104). No code commitment.**
**Date: 2026-11-18.**

## What go-health-dashboard federation actually is

Verified against the go-health-dashboard repo (2026-11-18 checkout):

- The **`aggregate` package** (`github.com/larsartmann/go-health/aggregate`)
  merges N local `Prober` instances into one surface `dashboard.New` renders
  (`aggregate.Source{Name, Probe}`). It is an IN-PROCESS merge, not a wire
  protocol.
- The **`health-hub` binary** (`cmd/health-hub`) is the cross-machine
  federator: it scrapes each remote service's `/health` (and
  `/health/export`) JSON — the "byte-stable scrapes" determinism exists
  exactly for this — and renders one dashboard. Ingestion is typed to
  go-health's shape (`SourceStatuses`, per-check metadata, `StatusSince`);
  it does not parse arbitrary JSON.
- Federation hubs deliberately drop per-process scalars (instance IDs)
  because they would lie about a merged view — same instinct as our
  snapshot identity work.

## The two domains (why direct interop is not automatic)

|                   | go-health-dashboard           | compliance hub                    |
| ----------------- | ----------------------------- | --------------------------------- |
| Question answered | "is service X up, right now?" | "did repo Y comply, this window?" |
| Time model        | instant probes, `StatusSince` | evidence windows, staleness       |
| Unit              | service / check               | repository / step                 |
| Update cadence    | seconds                       | per-run (minutes to days)         |

A repo going stale-for-14-days is NORMAL compliance signal; a service
silent for 14 days is an incident. Naively mapping states
(failing→unhealthy) would page people for old evidence.

## Interop options

### A. Passive scrape (today, zero work)

The compliance hub already builds a go-health self-probe (serve.go): the
probe answers `/healthz` `/readyz` `/startupz` `/version`. A fleet
health-hub ingests the hub as one remote: operators see "compliance-hub
is up" next to their services. No fleet states cross over — the probe
speaks process health only, never per-repo compliance states.

`/readyz` carries five named checks (contract-tested and stable for
exactly this kind of consumer; the full table lives in
`docs/guides/integrate.md`, "Health checks (serve)"):

- `evidence` — the one CRITICAL check: 503 until the hub has folded
  evidence and published its first snapshot.
- `refresh-freshness`, `discovery` — warn-only after 10 minutes without
  progress (stalled re-derive loop, silent discovery daemon): the served
  view degrades to stale truth but the process still serves.
- `sse-backpressure` — warn-only dropped dashboard patches, counted as a
  delta since the last evaluation so a past burst self-clears.
- `cache-disk` — free-space floor for the SQLite cache; reports off
  without `--db` and never gates readiness.

The warn-only rule is option B's stale-must-not-page instinct, already
built into the probe: stale evidence keeps `/readyz` at
200-with-warnings, never 503. (A conditional sixth check,
`evidence-watch`, joins when the configured source watches evidence
files; it is warn-only like the rest of the non-critical set.)

- Cost: zero. Coupling: go-health probe only. **This is the default.**

### B. Compliance-as-a-source inside health-hub

A `Prober` adapter (living in go-health-dashboard or health-hub, NOT
here) that scrapes the compliance hub's `Accept: application/json` page
route and maps each repo row to a check. Tradeoffs:

- One pane for everything (the actual want behind every federation ask).
- State semantics must be translated with intent: `failing` maps to a
  degraded check ONLY if the last run is fresh; `stale`/`never-covered`
  must map to informational, never unhealthy — otherwise old evidence
  pages on-call.
- Hub readiness is a different question from repo compliance: a `/readyz`
  503 means the critical `evidence` check failed (hub not ready, see A),
  not that repos fail — the warn-only checks must stay informational
  here, never map to unhealthy.
- Version skew risk: the compliance JSON surface is v1-frozen, so the
  adapter pins cleanly; v2 (docs/decisions/v2-wire-design.md) is additive.

**Gate: owner decision — nobody has asked for one pane yet.**

### C. Link-level federation (cheap, honest)

Both UIs are templ + templ-components: converge the visual language
(severity chips, statcards) and cross-link (health dashboard links to the
compliance hub and back). Domains stay separate; operators get one
bookmark bar, not one pane.

### D. Library convergence (ongoing, already happening)

Both stacks independently chose go-datastar + go-sse + templ-components +
cmdguard. Component-level reuse (chips, live badges) benefits both without
any wire coupling. The STACK.md exclusion of importing go-health-dashboard
stands: same architecture, different domain.

## Recommendation

A now (it exists), C whenever the visual gap annoys, B only behind an
owner ask with the stale-must-not-page rule written into the adapter, D as
background convergence. Record any B decision in both repos' STACK files.
