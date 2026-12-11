{ pkgs, ... }:

{
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # One app per role: Celluloid, Loupe and Spotify cover video, images and
  # music, and Chrome is the browser, so GNOME's own alternatives are dropped;
  # tour, help and docs offer a single-user desktop nothing.
  environment.gnome.excludePackages = with pkgs; [
    showtime
    gnome-music
    decibels
    epiphany
    gnome-tour
    yelp
    gnome-user-docs
  ];

  # Single-user desktop: no first-run setup, remote desktop, DLNA or WebDAV.
  services.gnome.gnome-initial-setup.enable = false;
  services.gnome.gnome-remote-desktop.enable = false;
  services.gnome.gnome-user-share.enable = false;
  services.gnome.rygel.enable = false;
  services.dleyna.enable = false;

  programs.dconf.enable = true;

  environment.sessionVariables.NIXOS_OZONE_WL = "1";
}
