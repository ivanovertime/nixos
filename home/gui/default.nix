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
}
