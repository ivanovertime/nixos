{
  description = "NixOS configuration for Spica";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    home-manager = {
      url = "github:nix-community/home-manager/release-26.05";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    herdr-nix = {
      url = "github:herdrdev/herdr-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    kurotake-theme = {
      url = "github:ivanovertime/kurotake-theme";
      flake = false;
    };

    # Hex's Cargo.lock needs rustc >= 1.97 (oxc crates), which stable 26.05
    # lacks — build it against unstable, the toolchain upstream CI uses.
    hex = {
      url = "github:anomalyco/hex";
      inputs.nixpkgs.follows = "nixpkgs-unstable";
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-unstable,
      home-manager,
      git-hooks,
      herdr-nix,
      hex,
      kurotake-theme,
      ...
    }:
    let
      system = "x86_64-linux";
      pkgs = nixpkgs.legacyPackages.${system};
      pkgs-unstable = import nixpkgs-unstable {
        inherit system;
        config.allowUnfree = true;
      };
      herdr = herdr-nix.packages.${system}.default;

      hosts = [ "spica" ];

      mkSystem =
        host:
        nixpkgs.lib.nixosSystem {
          specialArgs = { inherit hex; };
          modules = [
            {
              nixpkgs.overlays = [
                (_: prev: {
                  unstable = pkgs-unstable;

                  # no local patch — upstream prunes its dangling symlinks.
                  tela-circle-green = prev.tela-circle-icon-theme.override {
                    colorVariants = [ "green" ];
                  };

                  inherit herdr;
                  inherit kurotake-theme;
                })
              ];
            }
            home-manager.nixosModules.home-manager
            ./hosts/${host}
          ];
        };

      hooks = git-hooks.lib.${system}.run {
        src = ./.;
        hooks = {
          nixfmt = {
            enable = true;
            entry = "${pkgs.nixfmt}/bin/nixfmt";
            files = "\\.nix$";
          };

          statix = {
            enable = true;
            entry = "${pkgs.statix}/bin/statix check -c ${./statix.toml}";
            pass_filenames = false;
            files = "\\.nix$";
          };

          deadnix = {
            enable = true;
            entry = "${pkgs.deadnix}/bin/deadnix --fail";
            files = "\\.nix$";
            excludes = [ "^hosts/spica/hardware\\.nix$" ];
          };

          # Gate: never let a broken flake.lock reach trunk. Runs on pre-push,
          # only when the lock changed; CI re-runs the same check.
          flake-lock-gate = {
            enable = true;
            entry = "${pkgs.nix}/bin/nix flake check";
            pass_filenames = false;
            files = "flake\\.lock$";
            stages = [ "pre-push" ];
          };
        };
      };
    in
    {
      formatter.${system} = pkgs.writeShellApplication {
        name = "nixfmt-flake";
        runtimeInputs = [
          pkgs.git
          pkgs.nixfmt
        ];
        text = ''
          has_path=0
          for arg in "$@"; do
            case "$arg" in
              -*) ;;
              *)
                has_path=1
                break
                ;;
            esac
          done

          if [ "$has_path" = 1 ]; then
            exec nixfmt "$@"
          fi

          root="$(git rev-parse --show-toplevel 2>/dev/null || pwd)"
          cd "$root"
          mapfile -d "" -t files < <(git ls-files -z '*.nix')
          if [ "''${#files[@]}" -eq 0 ]; then
            exit 0
          fi
          exec nixfmt "$@" -- "''${files[@]}"
        '';
      };

      devShells.${system}.default = pkgs.mkShell {
        packages = [
          pkgs.deadnix
          pkgs.nixfmt
          pkgs.statix
        ];
        inherit (hooks) shellHook;
      };

      checks.${system} =
        builtins.listToAttrs (
          builtins.concatMap (
            host:
            let
              cfg = self.nixosConfigurations.${host}.config;
            in
            [
              {
                name = "${host}-system";
                value = cfg.system.build.toplevel;
              }
            ]
            ++ map (user: {
              name = "${host}-home-${user}";
              value = cfg.home-manager.users.${user}.home.activationPackage;
            }) (builtins.attrNames cfg.home-manager.users)
          ) hosts
        )
        // {
          # Single source of truth for nixfmt, statix, and deadnix across
          # pre-commit hooks and `nix flake check`.
          pre-commit = hooks;
        };

      nixosConfigurations = nixpkgs.lib.genAttrs hosts mkSystem;
    };
}
