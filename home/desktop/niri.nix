{
  config,
  lib,
  pkgs,
  ...
}:

let
  niriConfigRaw = pkgs.writeText "niri-config.kdl" ''
    // Niri configuration for Spica (paired with Noctalia Shell)

    prefer-no-csd
    screenshot-path "~/Pictures/Screenshots/screenshot-%Y%m%d-%H%M%S.png"

    cursor {
        xcursor-theme "Bibata-Modern-Classic"
        xcursor-size 24
    }

    environment {
        QT_QPA_PLATFORM "wayland"
        // Override the system-wide qt.platformTheme (gnome) so Qt/Noctalia
        // don't pull GNOME theming into this session.
        QT_QPA_PLATFORMTHEME null
        SDL_VIDEODRIVER "wayland"
        _JAVA_AWT_WM_NONREPARENTING "1"
    }

    input {
        keyboard {
            xkb {
                layout "us"
                options "terminate:ctrl_alt_bksp,compose:ralt"
            }
            repeat-delay 600
            repeat-rate 25
        }

        touchpad {
            tap
            dwt
            natural-scroll
            click-method "clickfinger"
        }

        focus-follows-mouse max-scroll-amount="0%"
    }

    layout {
        gaps 8
        center-focused-column "never"

        preset-column-widths {
            proportion 0.33333
            proportion 0.5
            proportion 0.66667
        }

        default-column-width {
            proportion 0.5
        }

        focus-ring {
            width 3
            active-color "#92cf9c"
            inactive-color "#2e2e2e"
            urgent-color "#e57373"
        }

        border {
            off
        }

        shadow {
            off
        }
    }

    window-rule {
        geometry-corner-radius 12
        clip-to-geometry true
    }

    window-rule {
        match app-id="xarchiver"
        match app-id="org.gnome.DiskUtility"
        open-floating true
    }

    // Barcelo DCN21 scanout flicker workaround (mirrors COSMIC_DISABLE_DIRECT_SCANOUT).
    debug {
        // Uncomment if hardware scanout flickers on this APU:
        // disable-direct-scanout
    }

    spawn-at-startup "noctalia-shell"
    spawn-at-startup "${pkgs.polkit_gnome}/libexec/polkit-gnome-authentication-agent-1"
    spawn-at-startup "${pkgs.swayidle}/bin/swayidle" "-w" "timeout" "300" "noctalia-shell ipc call lockScreen lock" "timeout" "600" "niri msg action power-off-monitors" "resume" "niri msg action power-on-monitors" "before-sleep" "noctalia-shell ipc call lockScreen lock"

    binds {
        // Keybind cheatsheet
        Mod+Shift+Slash { show-hotkey-overlay; }

        // Apps & Noctalia shell IPC
        Mod+Return hotkey-overlay-title="Terminal (foot)" { spawn "foot"; }
        Mod+T hotkey-overlay-title="Terminal (foot)" { spawn "foot"; }
        Mod+E hotkey-overlay-title="File manager (Thunar)" { spawn "thunar"; }

        Mod+D hotkey-overlay-title="App launcher" { spawn "noctalia-shell" "ipc" "call" "launcher" "toggle"; }
        Mod+Slash hotkey-overlay-title="App launcher" { spawn "noctalia-shell" "ipc" "call" "launcher" "toggle"; }
        Mod+V hotkey-overlay-title="Clipboard history" { spawn "noctalia-shell" "ipc" "call" "launcher" "clipboard"; }
        Mod+S hotkey-overlay-title="Control center" { spawn "noctalia-shell" "ipc" "call" "controlCenter" "toggle"; }
        Mod+Comma hotkey-overlay-title="Noctalia settings" { spawn "noctalia-shell" "ipc" "call" "settings" "toggle"; }
        Mod+Shift+N hotkey-overlay-title="Notifications" { spawn "noctalia-shell" "ipc" "call" "notifications" "toggleHistory"; }
        Mod+Escape hotkey-overlay-title="Lock screen" { spawn "noctalia-shell" "ipc" "call" "lockScreen" "lock"; }
        Mod+Shift+E hotkey-overlay-title="Session menu" { spawn "noctalia-shell" "ipc" "call" "sessionMenu" "toggle"; }

        // Media & brightness (via Noctalia for OSD)
        XF86AudioRaiseVolume allow-when-locked=true { spawn "noctalia-shell" "ipc" "call" "volume" "increase"; }
        XF86AudioLowerVolume allow-when-locked=true { spawn "noctalia-shell" "ipc" "call" "volume" "decrease"; }
        XF86AudioMute allow-when-locked=true { spawn "noctalia-shell" "ipc" "call" "volume" "muteOutput"; }
        XF86AudioMicMute allow-when-locked=true { spawn "noctalia-shell" "ipc" "call" "volume" "muteInput"; }
        XF86MonBrightnessUp allow-when-locked=true { spawn "noctalia-shell" "ipc" "call" "brightness" "increase"; }
        XF86MonBrightnessDown allow-when-locked=true { spawn "noctalia-shell" "ipc" "call" "brightness" "decrease"; }
        XF86AudioPlay allow-when-locked=true { spawn "noctalia-shell" "ipc" "call" "media" "playPause"; }
        XF86AudioNext allow-when-locked=true { spawn "noctalia-shell" "ipc" "call" "media" "next"; }
        XF86AudioPrev allow-when-locked=true { spawn "noctalia-shell" "ipc" "call" "media" "previous"; }

        // Overview & window lifecycle
        Mod+O repeat=false { toggle-overview; }
        Mod+Q repeat=false { close-window; }
        Mod+Shift+Q repeat=false { close-window; }

        // Focus
        Mod+Left  { focus-column-left; }
        Mod+Down  { focus-window-down; }
        Mod+Up    { focus-window-up; }
        Mod+Right { focus-column-right; }
        Mod+H     { focus-column-left; }
        Mod+J     { focus-window-down; }
        Mod+K     { focus-window-up; }
        Mod+L     { focus-column-right; }

        // Move columns/windows
        Mod+Shift+Left  { move-column-left; }
        Mod+Shift+Down  { move-window-down; }
        Mod+Shift+Up    { move-window-up; }
        Mod+Shift+Right { move-column-right; }
        Mod+Shift+H     { move-column-left; }
        Mod+Shift+J     { move-window-down; }
        Mod+Shift+K     { move-window-up; }
        Mod+Shift+L     { move-column-right; }

        Mod+Home { focus-column-first; }
        Mod+End  { focus-column-last; }

        // Workspaces
        Mod+Page_Down      { focus-workspace-down; }
        Mod+Page_Up        { focus-workspace-up; }
        Mod+Shift+Page_Down { move-column-to-workspace-down; }
        Mod+Shift+Page_Up   { move-column-to-workspace-up; }

        Mod+1 { focus-workspace 1; }
        Mod+2 { focus-workspace 2; }
        Mod+3 { focus-workspace 3; }
        Mod+4 { focus-workspace 4; }
        Mod+5 { focus-workspace 5; }
        Mod+6 { focus-workspace 6; }
        Mod+7 { focus-workspace 7; }
        Mod+8 { focus-workspace 8; }
        Mod+9 { focus-workspace 9; }

        Mod+Shift+1 { move-column-to-workspace 1; }
        Mod+Shift+2 { move-column-to-workspace 2; }
        Mod+Shift+3 { move-column-to-workspace 3; }
        Mod+Shift+4 { move-column-to-workspace 4; }
        Mod+Shift+5 { move-column-to-workspace 5; }
        Mod+Shift+6 { move-column-to-workspace 6; }
        Mod+Shift+7 { move-column-to-workspace 7; }
        Mod+Shift+8 { move-column-to-workspace 8; }
        Mod+Shift+9 { move-column-to-workspace 9; }

        // Sizing, stacking & floating
        Mod+R { switch-preset-column-width; }
        Mod+Shift+R { switch-preset-window-height; }
        Mod+F { maximize-column; }
        Mod+Shift+F { fullscreen-window; }
        Mod+C { center-column; }
        Mod+Shift+Space { toggle-window-floating; }
        Mod+Space { switch-focus-between-floating-and-tiling; }
        Mod+W { toggle-column-tabbed-display; }
        Mod+BracketLeft  { consume-or-expel-window-left; }
        Mod+BracketRight { consume-or-expel-window-right; }
        Mod+Minus { set-column-width "-10%"; }
        Mod+Equal { set-column-width "+10%"; }

        // Built-in screenshots
        Print { screenshot; }
        Ctrl+Print { screenshot-screen; }
        Alt+Print { screenshot-window; }

        // Emergency exit (bypasses session menu)
        Ctrl+Alt+Delete { quit; }
    }
  '';

  # Validate KDL syntax with niri itself during nix flake check.
  niriConfigValidated =
    pkgs.runCommand "niri-config.kdl"
      {
        nativeBuildInputs = [ pkgs.niri ];
      }
      ''
        niri validate -c ${niriConfigRaw}
        cp ${niriConfigRaw} $out
      '';

  # Noctalia 4.7.6 never emits settingsLoaded on a fresh profile: a missing
  # settings.json takes the "create defaults" branch without emitting, so
  # shell.qml's Loader never activates and no bar, launcher or IPC comes up.
  # Seed the file so the first start takes the normal load path.
  noctaliaSettingsSeed =
    pkgs.runCommand "noctalia-settings.json"
      {
        nativeBuildInputs = [ pkgs.jq ];
      }
      ''
        jq '.wallpaper.directory = "${config.home.homeDirectory}/Pictures/wallpapers"' \
          ${pkgs.noctalia-shell}/share/noctalia-shell/Assets/settings-default.json > $out
      '';
in
{
  home.packages = with pkgs; [
    brightnessctl
    cliphist
    noctalia-shell
    polkit_gnome
    swayidle
    wl-clipboard
  ];

  xdg.configFile."niri/config.kdl".source = niriConfigValidated;

  home.activation.noctaliaSettings = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    settingsFile="$HOME/.config/noctalia/settings.json"
    if [ ! -e "$settingsFile" ]; then
      run mkdir -p "$(dirname "$settingsFile")"
      run cp ${noctaliaSettingsSeed} "$settingsFile"
    fi
  '';

  programs.foot = {
    enable = true;
    settings = {
      main = {
        font = "JetBrainsMonoNL Nerd Font Mono:size=11";
        dpi-aware = "yes";
        pad = "10x10";
      };
      cursor = {
        style = "beam";
        blink = "no";
      };
      "colors-dark" = {
        background = "1b1b1b";
        foreground = "e7e7e7";
        selection-background = "434343";
        selection-foreground = "92cf9c";
        regular0 = "1b1b1b";
        regular1 = "e57373";
        regular2 = "92cf9c";
        regular3 = "e5c07b";
        regular4 = "7aa2f7";
        regular5 = "c678dd";
        regular6 = "6bc6c2";
        regular7 = "c0c0c0";
        bright0 = "525252";
        bright1 = "f28b8b";
        bright2 = "a8dfb1";
        bright3 = "efd199";
        bright4 = "94b6fb";
        bright5 = "d494e8";
        bright6 = "87d6d2";
        bright7 = "e7e7e7";
      };
    };
  };
}
