{ pkgs, ... }:

let
  # current-generation Chrome feature names; verify at chrome://gpu
  google-chrome-vaapi = pkgs.unstable.google-chrome.override {
    commandLineArgs = "--enable-features=VaapiVideoDecoder,AcceleratedVideoDecodeLinuxGL";
  };

  # Spotify's bundled Chromium defaults to X11; the ozone hint keeps it on
  # Wayland under GNOME.
  spotify-wayland = pkgs.symlinkJoin {
    name = "spotify-${pkgs.spotify.version}";
    paths = [ pkgs.spotify ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/spotify --add-flags "--ozone-platform-hint=auto"
    '';
  };
in
{
  home.packages = with pkgs; [
    google-chrome-vaapi
    unstable.antigravity-hub
    unstable.dbeaver-bin
    qbittorrent
    unstable.inkscape
    obs-studio
    gnome-disk-utility
    gnome-extension-manager
    spotify-wayland
  ];

  # The herdr and opencode-desktop packages ship their own icons under the same
  # names, and the user profile takes precedence over the system profile (and an
  # exact-size PNG beats a scalable SVG). Give the Tela icons their own names and
  # point the launchers at them, keeping the original fields for window matching.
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
