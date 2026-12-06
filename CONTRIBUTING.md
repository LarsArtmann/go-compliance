# Contributing

Thanks for your interest in contributing!

## How to Contribute

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Submit a pull request

## Development Setup

Two modules: the repo root is the publishable core library, `hub/` is the
server + CLI. A `go.work` workspace sits at the root; per-module work runs
with `GOWORK=off`, so a command sees what CI and a consumer of the tagged
core see, not the working tree.

    GOWORK=off go test -race -count=1 ./...             # core module
    cd hub && GOWORK=off go test -race -count=1 ./...   # hub module

Run `go test` invocations sequentially (a shared build cache produces
transient failures under concurrency). The quality gate is BuildFlow
(`buildflow --dry-run --verbose` lists what it would run); it owns linting
and formatting for both modules, so there is no separate lint command.
`nix flake check` builds and checks both modules sandboxed.

After editing a dashboard `.templ` file, format and generate from `hub/`
(never from the repo root, which rewrites the paths inside the generated
files), then rebuild the stylesheet from the repo root:

    cd hub && go tool templ fmt -fail ./internal/dashboard/ && go tool templ generate ./internal/dashboard/
    nix shell .#tailwindcss -c bash scripts/regen-ui.sh

Commit the generated `*_templ.go` diff together with the edit (generated
files are committed deliberately), and the three CSS artifacts
`scripts/regen-ui.sh` rewrites: CI regenerates them and fails on any
difference. Anything visual also goes through the real-browser gate,
`scripts/screenshot.sh` (themes, a narrow and a just-wide layout, contrast,
keyboard, filters), before it ships.

## Fork and Pull Requests

Beyond the workflow above, two conventions apply to every pull request.

Hub CLI commands declare their flags as per-command structs in
`hub/internal/cli/flags.go`: typed `flag:`, `default:`, `help:` tags,
`values:` for enumerations, and shared groups composed by embedding
(`ServeFlags` and `TableFlags` embed `QueryFlags`). Commands register the
zero value of their struct with a dependency-injected handler closure —
`v5.NewCommand("serve", ServeFlags{}, runServe(out, errW))` in
`hub/internal/cli/app.go` — which receives the parsed flags typed
(`func(context.Context, *Config, ServeFlags) error`), so there are no
package-level flag vars and no manual string parsing:

    type ServeFlags struct {
        QueryFlags
        Addr string `default:"127.0.0.1:8477" flag:"addr" help:"Listen address (localhost-only default by policy)"`
    }

A pull request that adds, bumps, or removes a dependency also writes a
dated entry in the `Decision log` section of `STACK.md`, updating or
deleting the matching `Chosen foundation` row when its reason changes or
the dependency goes.

## Reporting Issues

Please use GitHub Issues to report bugs or request features.
