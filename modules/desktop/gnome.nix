{ pkgs, ... }:

{
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # One app per role: Celluloid, Loupe and Spotify cover video, images and
  # music, and Chrome is the browser, so GNOME's own alternatives are dropped.
  environment.gnome.excludePackages = with pkgs; [
    showtime
    gnome-music
    decibels
    epiphany
  ];

  programs.dconf.enable = true;

  services.system76-scheduler.enable = true;

  environment.sessionVariables.NIXOS_OZONE_WL = "1";
}
