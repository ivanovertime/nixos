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
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-unstable,
      home-manager,
      git-hooks,
      herdr-nix,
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

      # COSMIC packages from unstable; stable pins older releases.
      cosmicNames = builtins.filter (
        n: builtins.match "^(cosmic|xdg-desktop-portal-cosmic).*" n != null
      ) (builtins.attrNames pkgs-unstable);

      mkSystem =
        host:
        nixpkgs.lib.nixosSystem {
          modules = [
            {
              nixpkgs.overlays = [
                (
                  _: prev:
                  (nixpkgs.lib.genAttrs cosmicNames (n: pkgs-unstable.${n}))
                  // {
                    unstable = pkgs-unstable;

                    # stable's COSMIC module still uses the pre-rename name.
                    cosmic-applibrary = pkgs-unstable.cosmic-app-library;

                    # no local patch — upstream prunes its dangling symlinks.
                    tela-circle-green = prev.tela-circle-icon-theme.override {
                      colorVariants = [ "green" ];
                    };

                    inherit herdr;

                    # Clipboard applet isn't in nixpkgs; packaged locally to avoid
                    # pulling the stale nixos-cosmic flake input.
                    cosmic-ext-applet-clipboard-manager =
                      prev.callPackage ./packages/cosmic-ext-applet-clipboard-manager.nix
                        { };
                  }
                )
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
