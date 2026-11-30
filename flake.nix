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

    nixos-cosmic = {
      url = "github:lilyinstarlight/nixos-cosmic";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  nixConfig = {
    extra-substituters = [ "https://herdr.cachix.org" ];
    extra-trusted-public-keys = [ "herdr.cachix.org-1:3nH7IStRsS0ASfdonA0DCRR2ZrSCeWitZ7Kwew0cR4I=" ];
  };

  outputs =
    {
      self,
      nixpkgs,
      nixpkgs-unstable,
      home-manager,
      git-hooks,
      herdr-nix,
      nixos-cosmic,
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
          inherit system;
          specialArgs = { inherit pkgs-unstable; };
          modules = [
            {
              nixpkgs.overlays = [
                (
                  final: prev:
                  (nixpkgs.lib.genAttrs cosmicNames (n: pkgs-unstable.${n}))
                  // {
                    # stable's COSMIC module still uses the pre-rename name.
                    cosmic-applibrary = pkgs-unstable.cosmic-app-library;

                    # no local patch — upstream prunes its dangling symlinks.
                    tela-circle-green = prev.tela-circle-icon-theme.override {
                      colorVariants = [ "green" ];
                    };

                    inherit herdr;

                    # Clipboard applet isn't in nixpkgs; sysinfo comes from
                    # unstable via cosmicNames, this one from nixos-cosmic.
                    inherit (nixos-cosmic.packages.${system}) cosmic-ext-applet-clipboard-manager;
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
      formatter.${system} = pkgs.writeShellScriptBin "nixfmt-flake" ''
        set -euo pipefail
        cd "''${PRJ_ROOT:-$(pwd)}"
        exec ${pkgs.nixfmt}/bin/nixfmt "$@" $(${pkgs.git}/bin/git ls-files '*.nix')
      '';

      devShells.${system}.default = pkgs.mkShell {
        packages = [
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
              {
                name = "${host}-home";
                value = cfg.home-manager.users.ivan.home.activationPackage;
              }
            ]
          ) hosts
        )
        // {
          statix = pkgs.runCommand "statix-check" { } ''
            ${pkgs.statix}/bin/statix check -c ${./statix.toml} ${self}
            touch $out
          '';
        };

      nixosConfigurations = nixpkgs.lib.genAttrs hosts mkSystem;
    };
}
