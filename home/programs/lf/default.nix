{ lib, pkgs, ... }:

let
  previewer = pkgs.writeShellApplication {
    name = "lf-previewer";
    bashOptions = [
      "nounset"
      "noglob"
    ];
    runtimeInputs = with pkgs; [
      _7zz
      bat
      chafa
      coreutils
      file
      gnutar
      unrar
      unzip
    ];
    text = lib.removePrefix "#!/usr/bin/env bash\n" (builtins.readFile ./previewer.sh);
  };

  lfOnCd = pkgs.writeShellApplication {
    name = "lf-on-cd";
    runtimeInputs = [
      pkgs.git
      pkgs.lf
    ];
    text = ''
      id="''${1:-}"
      [ -n "$id" ] || exit 0

      branch=$(git symbolic-ref --short HEAD 2>/dev/null || true)
      if [ -n "$branch" ]; then
        branch="''${branch//\\/\\\\}"
        branch="''${branch//\"/\\\"}"
        fmt="\033[34;1m%d\033[0m \033[32;1m[$branch]\033[0m %f"
      else
        fmt="\033[34;1m%d\033[0m %f"
      fi

      lf -remote "send $id set promptfmt \"$fmt\""
    '';
  };

  lfOnLoad = pkgs.writeShellApplication {
    name = "lf-on-load";
    runtimeInputs = [
      pkgs.coreutils
      pkgs.git
      pkgs.lf
    ];
    text = ''
      id="''${1:-}"
      shift || exit 0
      [ -n "$id" ] && [ $# -gt 0 ] || exit 0

      dir=$(dirname -- "$1")
      cd -- "$dir" || exit 1
      [ "$(git rev-parse --is-inside-git-dir 2>/dev/null || true)" = false ] || exit 0

      top=$(git rev-parse --show-toplevel 2>/dev/null) || exit 0
      real_dir=$(pwd -P)

      declare -A statuses=()
      while IFS= read -r -d "" entry; do
        [ -n "$entry" ] || continue
        xy="''${entry:0:2}"
        path="''${entry:3}"
        case "$xy" in
          R* | C* | ?R | ?C)
            IFS= read -r -d "" _ || true
            ;;
        esac
        path="''${path%/}"
        abs="$top/$path"
        rel="''${abs#"''${real_dir%/}"/}"
        child="''${dir%/}/''${rel%%/*}"
        if [ -z "''${statuses[$child]+x}" ]; then
          statuses["$child"]="$xy"
        fi
      done < <(git status --porcelain --ignored -z -- . 2>/dev/null || true)

      for file in "$@"; do
        case "$file" in
          */.git | */.git/*) continue ;;
        esac

        esc_file="''${file//\\/\\\\}"
        esc_file="''${esc_file//\"/\\\"}"
        status="''${statuses[$file]:-}"
        lf -remote "send $id addcustominfo \"$esc_file\" \"$status\""
      done
    '';
  };
in
{
  home.packages = [
    pkgs.bat
    pkgs.chafa
  ];

  xdg.configFile."lf/icons".source = ./icons;

  programs.lf = {
    enable = true;
    settings = {
      preview = true;
      hidden = false;
      ignorecase = true;
      dirfirst = true;
      scrolloff = 4;
      drawbox = true;
      icons = true;
      ifs = "\\n";
      info = [
        "custom"
        "size"
      ];
    };

    previewer = {
      source = lib.getExe previewer;
      keybinding = "i";
    };

    commands = {
      trash = "%set -f; ${lib.getBin pkgs.glib}/bin/gio trash -- $fx";
      on-cd = "&${lib.getExe lfOnCd} \"$id\"";
      on-load = "&${lib.getExe lfOnLoad} \"$id\" \"$@\"";
    };

    keybindings = {
      "." = "set hidden!";
      "~" = "set hidden!";
      D = "trash";
      "<delete>" = "trash";
      e = "$$EDITOR -- \"$f\"";
      E = "$set -f; $EDITOR -- $fs";
    };

    extraConfig = "on-cd";
  };
}
