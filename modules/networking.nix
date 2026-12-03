{ ... }:

{
  networking.networkmanager.enable = true;

  # Herdr Mobile reaches herdr-core via Tailscale SSH (`tailscale up --ssh`)
  services.tailscale = {
    enable = true;
    openFirewall = true;
  };

  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
  };
}
