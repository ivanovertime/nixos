{ lib, ... }:

{
  dconf.settings = {
    "org/gnome/desktop/interface" = {
      accent-color = "green";
      show-battery-percentage = false;
    };

    "org/gnome/desktop/input-sources" = {
      xkb-options = [ "compose:ralt" ];
    };

    "org/gnome/desktop/wm/preferences" = {
      button-layout = "icon:minimize,maximize,close";
    };

    "org/gnome/mutter" = {
      center-new-windows = true;
    };

    "org/gnome/settings-daemon/plugins/color" = {
      night-light-enabled = true;
      night-light-schedule-automatic = true;
      night-light-temperature = lib.hm.gvariant.mkUint32 3646;
    };

    "org/gnome/settings-daemon/plugins/power" = {
      # Keep the machine awake on AC (replaces Caffeine); battery still
      # auto-suspends on idle. No ambient light sensor on this laptop.
      sleep-inactive-ac-type = "nothing";
      ambient-enabled = false;
    };
  };
}
