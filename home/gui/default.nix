{ pkgs, ... }:

{
  home.packages = with pkgs; [
    # va-api hw decode is default-on in current Chrome (verified on 158 via
    # chrome://gpu: h264/vp9/hevc entrypoints identical with and without
    # feature flags) — no command-line override needed
    unstable.google-chrome
    unstable.antigravity-hub
    unstable.dbeaver-bin
    transmission_4-gtk
    unstable.inkscape
    gnome-extension-manager
  ];

  # The herdr, opencode-desktop, and hex packages ship their own icons, and the
  # user profile takes precedence over the system profile (and an exact-size
  # PNG beats a scalable SVG). Give the Tela icons their own names and point
  # the launchers at them, keeping the original fields for window matching.
  xdg.desktopEntries = {
    "ai.opencode.desktop" = {
      name = "OpenCode";
      exec = "opencode-desktop %U";
      icon = "opencode-desktop-tela";
      categories = [ "Development" ];
      mimeType = [ "x-scheme-handler/opencode" ];
      settings.StartupWMClass = "ai.opencode.desktop";
    };
    "herdr-app" = {
      name = "Herdr";
      comment = "Terminals and coding agents that keep running";
      exec = "herdr-app";
      icon = "herdr-app-tela";
      categories = [ "Development" ];
      settings.StartupWMClass = "herdr-app";
    };
    "anomaly.hex" = {
      name = "Hex";
      comment = "Local voice dictation";
      exec = "hex";
      icon = "hex-tela";
      categories = [
        "Utility"
        "Accessibility"
      ];
      settings.StartupWMClass = "anomaly.hex";
    };
  };

  # The Extensions app ships inside the gnome-shell package, so it cannot be
  # excluded like a normal app; hide its launcher instead. Extension Manager
  # is the one that browses and installs extensions.
  xdg.dataFile."applications/org.gnome.Extensions.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=Extensions
    Hidden=true
  '';
}
