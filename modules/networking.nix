{ ... }:

{
  networking.networkmanager.enable = true;

  # No cellular WWAN modem on this laptop.
  networking.modemmanager.enable = false;

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };
}
