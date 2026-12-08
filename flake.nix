{
  description = "go-compliance — Fleet compliance hub: state model, v1 wire contract, realtime dashboard";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    flake-parts = {
      url = "github:hercules-ci/flake-parts";
      inputs.nixpkgs-lib.follows = "nixpkgs";
    };

    go-nix-helpers = {
      url = "github:LarsArtmann/go-nix-helpers/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      self,
      flake-parts,
      ...
    }:
    let
      # LarsArtmann deps matching the private glob that are PUBLIC
      # (proxy.golang.org serves them). Base paths cover sub-modules and
      # /vN suffixes.
      publicDeps = [
        "github.com/LarsArtmann/go-daemon"
        "github.com/larsartmann/go-compliance"
        "github.com/larsartmann/go-branded-id"
        "github.com/larsartmann/go-error-family"
        "github.com/larsartmann/cmdguard"
        "github.com/larsartmann/go-datastar"
        "github.com/larsartmann/go-output"
        "github.com/larsartmann/go-sqlitestore"
        "github.com/larsartmann/go-sse"
        "github.com/larsartmann/templ-components"
      ];
    in
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [ inputs.go-nix-helpers.flakeModules.go-standard ];

      go-standard = {

        enableCompletions = true;

        completionStyle = "subcommand";
        pname = "compliance-hub";
        description = "Fleet compliance hub: realtime dashboard over BuildFlow evidence";
        goPkgAttr = "go_1_27";

        # Platform matrix: both Linux flavors plus Apple Silicon (aarch64).
        # Pinned explicitly rather than riding go-standard's default (which
        # is currently the same list) so the contract is visible and stable
        # HERE, and mapped onto flake-parts' systems INSIDE the module (the
        # composite forbids repeating that mapping — it's a concat list and
        # would duplicate entries). x86_64-darwin stays excluded on purpose:
        # nixpkgs 26.11 dropped it, so evaluation fails outright there.
        # Nothing in this flake is linux-locked (Go 1.27, templ, dprint,
        # actionlint, tailwindcss all have darwin/arm64 in this nixpkgs);
        # the one linux-only output class, container images, is disabled
        # (container.enable = false) and isLinux-guarded inside go-standard.
        systems = [
          "x86_64-linux"
          "aarch64-linux"
          "aarch64-darwin"
        ];

        # The PACKAGE is built manually below: go-standard's FOD glue
        # double-cds into modRoot (hub) when private deps are set — nixpkgs'
        # own phases already cd — which breaks for sub-module binaries
        # (go-nix-helpers upstream fix pending). Manual buildGoModule uses
        # the default FOD phases.
        enableDefaultPackage = false;
        inherit publicDeps;

        # Go formatting keeps a dedicated gate (dprint for md/json/yaml;
        # gofmt via the Go toolchain) — mirrors the bimi-lens decision to
        # not double-source Go formatting in treefmt. Nix files DO format.
        enableGofumpt = false;
        enableGoimports = false;
        enableNixfmt = true;

        devShellExtraPackages =
          ps:
          let
            # templ GENERATOR pinned to the go.mod tool directive (v0.3.1100):
            # pkgs.templ drifts behind the pin and its older parser can
            # mangle generated output (templ-components precedent). The tag
            # ships a stale vendor/ dir — remove and vendor from go.mod.
            templGen = (ps.buildGoModule.override { go = ps.go_1_27; }) {
              pname = "templ-gen";
              version = "v0.3.1100";
              src = ps.fetchFromGitHub {
                owner = "a-h";
                repo = "templ";
                rev = "v0.3.1100";
                hash = "sha256-QViQAMtCqaXS4GodlSCW/nE4Sox+EF49sbb7h9RBIS0=";
              };
              vendorHash = "sha256-MMAoHofeZzGNFsjxY4nrPRyaiKOk4fLYY+kIVmdAL3g=";
              postPatch = "rm -rf vendor";
              subPackages = [ "cmd/templ" ];
            };
          in
          [
            templGen
            ps.dprint
            ps.actionlint
            # Tailwind v4 CLI for the dashboard's compiled CSS pipeline
            # (scripts/regen-ui.sh; CI regenerates and diffs byte-fresh).
            ps.tailwindcss_4
          ];

        devShellHook = ''
          # Two-module workspace (go.work): go-standard forces GOWORK=off for
          # hermetic single-module builds; the workspace IS the dev surface
          # here (go test ./... spans core + hub). GOWORK=off stays available
          # per-command for module isolation checks.
          unset GOWORK
          echo "go-compliance dev shell — $(go version)"
          echo "Workspace: core + hub (go.work)"
        '';
      };

      perSystem =
        {
          pkgs,
          lib,
          ...
        }:
        let
          version = self.dirtyShortRev or self.shortRev or self.rev or "dev";

          compliance-hub = (pkgs.buildGoModule.override { go = pkgs.go_1_27; }) {
            pname = "compliance-hub";
            inherit version;
            src = self;
            # go.work spans core + hub; module-mode build of the hub module
            # (core resolves from the module proxy since v0.2.0).
            postPatch = "rm -f go.work";
            modRoot = "hub";
            subPackages = [ "./cmd/compliance-hub" ];
            vendorHash = "sha256-Jjo+N8OKt3TLxPt79EH4TMuN/fO7rLg49cIrhcazTTk=";
            ldflags = [
              "-s"
              "-w"
              "-X"
              "github.com/larsartmann/go-compliance/hub/internal/cli.Version=${version}"
            ];
            meta = {
              description = "Fleet compliance hub: realtime dashboard over BuildFlow evidence";
              homepage = "https://github.com/LarsArtmann/go-compliance";
              mainProgram = "compliance-hub";
              license = lib.licenses.mit;
              platforms = lib.platforms.unix;
              maintainers = [
                {
                  name = "Lars Artmann";
                  github = "LarsArtmann";
                }
              ];
            };
          };

          # Core module (root, library — public deps only): compile + test in
          # the sandbox so `nix flake check` covers BOTH modules.
          core-build = (pkgs.buildGoModule.override { go = pkgs.go_1_27; }) {
            pname = "go-compliance-core";
            inherit version;
            src = self;
            postPatch = "rm -f go.work";
            vendorHash = "sha256-KKGkAmStPL8De3sxGZUl6q54bk+v/Vw1zrWAvxxPFYo=";
            subPackages = [ "." ];
            doCheck = true;
          };
        in
        {
          packages = {
            default = compliance-hub;
            inherit compliance-hub;
            # Locked-nixpkgs tailwind for the css-freshness gate: the
            # registry-resolved `nix shell nixpkgs#tailwindcss_4` moved its
            # store build under the same 4.3.5 version and re-wrapped the
            # compiled CSS (2026-11-20 red-tag incident); pinning the tool
            # to this flake's lockfile makes regen byte-stable everywhere.
            tailwindcss = pkgs.tailwindcss_4;
          };

          checks = {
            hub-build = compliance-hub;
            inherit core-build;

            # Platform-matrix gate, EVALUATION ONLY (no builds): `nix flake
            # check` builds the CURRENT system's checks, so on Linux — this
            # host and the ubuntu CI runners — the aarch64-darwin and
            # aarch64-linux outputs were never even evaluated. Computing the
            # `evaluated` string below forces instantiation of every output
            # (packages, apps, checks, devShells, formatter) for EVERY system
            # the flake exposes — darwin included — while
            # unsafeDiscardStringContext keeps those paths out of the build
            # closure, so realising this check itself builds nothing:
            # evaluation is the whole point, and a system that cannot
            # evaluate (a package without darwin/arm64 support, a
            # linux-locked input) fails this check on Linux too, with the
            # offending output named in the audit file.
            #
            # Why not run `nix flake show --all-systems` inside the check:
            # sandboxed builds have no network, and the inner evaluation has
            # to fetch go-nix-helpers' transitive flake inputs (its own
            # treefmt-nix, nix2container, flake-parts) — --override-input
            # can only replace TOP-level inputs, so the inner run dies
            # offline (verified 2026-12-06). Forcing instantiation here is
            # the same guarantee without the network.
            #
            # (A darwin-hosted check cannot exist in this repo's CI — there
            # is no macOS runner — so per-run evaluation on Linux runners is
            # the honest ceiling for darwin coverage.)
            all-systems =
              let
                flakeOut = self.outputs;
                discard = s: builtins.unsafeDiscardStringContext s;
                systemsFound = builtins.attrNames flakeOut.packages;
                requiredSystems = [
                  "x86_64-linux"
                  "aarch64-linux"
                  "aarch64-darwin"
                ];
                evaluated = lib.concatStringsSep "\n" (
                  lib.flatten (
                    lib.mapAttrsToList (
                      tree: perSys:
                      if !(builtins.isAttrs perSys) then
                        [ ]
                      else
                        lib.concatMap (
                          sys:
                          let
                            v = perSys.${sys} or null;
                          in
                          if v == null || !(builtins.isAttrs v) then
                            [ ]
                          else if v.type or "" == "derivation" then
                            # leaf hanging directly off the system
                            # (formatter-style tree): instantiate it
                            [ "${tree}.${sys} = ${discard (toString v.outPath)}" ]
                          else
                            # named tree (packages/apps/checks/devShells):
                            # instantiate every leaf
                            lib.mapAttrsToList (
                              name: leaf:
                              # skip this check itself: referencing its
                              # own path would recurse forever
                              if tree == "checks" && name == "all-systems" then
                                [ ]
                              else if leaf ? outPath then
                                [ "${tree}.${sys}.${name} = ${discard (toString leaf.outPath)}" ]
                              else if leaf ? program then
                                [ "${tree}.${sys}.${name}: app (${leaf.type or "?"}) program = ${discard leaf.program}" ]
                              else
                                [ "${tree}.${sys}.${name}: ${builtins.typeOf leaf}" ]
                            ) v
                        ) systemsFound
                    ) flakeOut
                  )
                );
              in
              lib.throwIf (!(lib.all (s: lib.elem s systemsFound) requiredSystems))
                "checks.all-systems: platform matrix shrank — go-standard.systems must keep both Linux flavors AND aarch64-darwin (the darwin/arm64 gap this check closes); found: ${lib.concatStringsSep ", " systemsFound}"
                pkgs.runCommand
                "go-compliance-all-systems-eval"
                {
                  inherit evaluated;
                  preferLocalBuild = true;
                  allowSubstitutes = false;
                }
                ''
                  printf '%s\n' "$evaluated" >"$out"
                '';
          };

          # One-command local battery (scripts/battery.sh): exit-code probes,
          # BD003 gate, stack drift, shell syntax + shellcheck, dprint. The app
          # runs the caller's working tree ($PWD at `nix run`), never the store
          # copy, so uncommitted edits are judged too; buildflow stays on the
          # caller's PATH (the first-party gate is not in nixpkgs) and its
          # check skips when it is absent.
          apps.battery = {
            type = "app";
            meta.description = "Run the nine local compliance checks against the working tree";
            program = lib.getExe (
              pkgs.writeShellApplication {
                name = "compliance-battery";
                runtimeInputs = [
                  pkgs.bash
                  pkgs.go_1_27
                  pkgs.shellcheck
                  pkgs.dprint
                  pkgs.ripgrep
                  pkgs.gawk
                  pkgs.trash-cli
                ];
                text = ''
                  if [ ! -f "$PWD/scripts/battery.sh" ]; then
                    echo "nix run .#battery: start it from the repository root (no scripts/battery.sh under $PWD)" >&2
                    exit 2
                  fi
                  export BATTERY_REPO_ROOT="$PWD"
                  exec bash "$BATTERY_REPO_ROOT/scripts/battery.sh"
                '';
              }
            );
          };
        };
    };
}
