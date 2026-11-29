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
            vendorHash = "sha256-VxBPnjKyaZVrPJCfD4c3q2FZNL5MpuV6vp/VusdyQZ4=";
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
          };
        };
    };
}
