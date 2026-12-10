{ pkgs, ... }:

{
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # One app per role: Celluloid, Loupe and Decibels cover video, images and
  # local audio, and Chrome is the browser, so GNOME's own alternatives are
  # dropped.
  environment.gnome.excludePackages = with pkgs; [
    showtime
    gnome-music
    epiphany
  ];

  # Qt apps (qbittorrent, obs) follow the GTK theme — replaces the old
  # QT_QPA_PLATFORMTHEME=cosmic session variable.
  qt = {
    enable = true;
    platformTheme = "gnome";
    style = "adwaita-dark";
  };

  programs.dconf.enable = true;

  services.system76-scheduler.enable = true;

  environment.sessionVariables.NIXOS_OZONE_WL = "1";
}
