{ pkgs, ... }:

{
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # One app per role: Celluloid and Loupe cover video and images, Chrome is
  # the browser, and audio falls back to those, so GNOME's own alternatives are
  # dropped; tour, help and docs offer a single-user desktop nothing.
  environment.gnome.excludePackages = with pkgs; [
    showtime
    gnome-music
    decibels
    epiphany
    gnome-tour
    yelp
    gnome-user-docs
  ];

  # Sushi gives Nautilus its space-bar previews (video, image, pdf). It is not
  # part of the default app set, so — unlike the ones above — it has to be
  # added rather than excluded.
  environment.systemPackages = [ pkgs.sushi ];

  # Single-user desktop: no first-run setup, remote desktop, DLNA or WebDAV.
  services.gnome.gnome-initial-setup.enable = false;
  services.gnome.gnome-remote-desktop.enable = false;
  services.gnome.gnome-user-share.enable = false;
  services.gnome.rygel.enable = false;
  services.dleyna.enable = false;

  programs.dconf.enable = true;

  environment.sessionVariables.NIXOS_OZONE_WL = "1";
}
