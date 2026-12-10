{ pkgs, ... }:

{
  programs.niri = {
    enable = true;
    # Use Thunar below instead of pulling in Nautilus + localsearch.
    useNautilus = false;
  };

  # Explicitly enabled (COSMIC pulls this in implicitly; power-state.service and
  # Noctalia's power-profile switcher both rely on it).
  services.power-profiles-daemon.enable = true;

  # Thunar + mount/trash/thumbnail support for Niri sessions.
  programs.thunar = {
    enable = true;
    plugins = with pkgs; [
      thunar-archive-plugin
      thunar-volman
    ];
  };
  programs.xfconf.enable = true;
  services.gvfs.enable = true;
  services.tumbler.enable = true;

  environment.systemPackages = with pkgs; [
    # Lightweight GTK archive backend for thunar-archive-plugin
    xarchiver
  ];
}
