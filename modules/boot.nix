{ ... }:

{
  boot.loader = {
    systemd-boot = {
      enable = true;
      configurationLimit = 10;
      editor = false;
    };
    efi.canTouchEfiVariables = true;
    # the menu was 5 of the 24 s boot time
    timeout = 1;
  };

  boot.kernel.sysctl = {
    "vm.swappiness" = 160;

    # zram: one page at a time is cheaper than eight
    "vm.page-cluster" = 0;
  };

  zramSwap = {
    enable = true;
    algorithm = "zstd";
  };

  # OOM guard for dev loads: with 14 GiB visible the kernel OOM-killer would
  # pick the biggest process — usually chrome, or gnome-shell taking the
  # session with it.
  # earlyoom SIGTERMs the hungriest process before the kernel gets there.
  services.earlyoom = {
    enable = true;
    freeMemThreshold = 5;
    freeSwapThreshold = 10;
  };
  # one OOM policy: earlyoom is the tuned one
  systemd.oomd.enable = false;
}
