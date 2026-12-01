{ config, pkgs, ... }:

let
  flakeDir = "${config.home.homeDirectory}/Source/nixos";
  herdrCompletions = pkgs.runCommand "herdr-bash-completions" { } ''
    ${pkgs.herdr}/bin/herdr completion bash > $out
  '';
in
{
  programs.bash = {
    enable = true;
    enableCompletion = true;
    # also for herdr's non-login panes
    initExtra = ''
      export EDITOR="hx"
      export VISUAL="hx"
      source ${herdrCompletions}

      lf() {
        local tmp dir
        tmp="$(mktemp)"
        command lf -last-dir-path="$tmp" "$@"
        if [ -s "$tmp" ]; then
          dir="$(cat "$tmp")"
          [ -d "$dir" ] && cd -- "$dir"
        fi
        rm -f -- "$tmp"
      }

      # Wrapper: `nix update` bumps inputs, verifies, and auto-reverts the lock on
      # failure; `nix upgrade` checks the flake, then activates (skipping the check
      # on `--rollback` so a broken flake never blocks recovery). /etc/nixos
      # symlinks to ~/Source/nixos, so the bare switch works from any cwd
      # (--flake .#spica only resolves inside the repo).
      nix() {
        case "''${1:-}" in
          upgrade)
            shift
            local rollback=0 arg
            for arg in "$@"; do
              [ "$arg" = "--rollback" ] && rollback=1
            done
            if [ "$rollback" = 1 ]; then
              sudo nixos-rebuild switch "$@"
            else
              command nix flake check "${flakeDir}" && sudo nixos-rebuild switch "$@"
            fi
            ;;
          update)
            shift
            command nix flake update --flake "${flakeDir}" "$@" || return 1
            if command nix flake check "${flakeDir}"; then
              echo "flake.lock updated and verified"
            else
              git -C "${flakeDir}" checkout -- flake.lock
              echo "check failed — flake.lock reverted" >&2
              return 1
            fi
            ;;
          *)
            command nix "$@"
            ;;
        esac
      }
    '';
    shellAliases = {
      hd = "herdr";
      cpr = "pkill cosmic-panel";
      oc = "opencode";
      cc = "claude";
    };
  };
}
