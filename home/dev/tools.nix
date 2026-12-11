{ pkgs, ... }:

{
  home.packages = with pkgs; [
    fd
    ripgrep
    shellcheck
    curl
    jq
    wget
    htop

    # _7zz is the only one that reads AES-encrypted zips.
    _7zz
    zip
    unzip
    unrar

    lm_sensors
    libva-utils

    # internal panel; needs the udev rule in modules/hardware/amd.nix
    brightnessctl

    # clipboard access for scripts and agents on Wayland
    wl-clipboard

    unstable.antigravity-cli

    # unfree (unstable input has allowUnfree)
    unstable.claude-code
  ];
}
