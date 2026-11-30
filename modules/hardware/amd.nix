{ pkgs, ... }:

{
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = true;

  # APU: sg_display=0 avoids scatter-gather glitches with shared VRAM
  boot.kernelParams = [ "amdgpu.sg_display=0" ];

  hardware.graphics = {
    enable = true;
  };

  # systemd's seat tag grants no ACL on backlight sysfs; hand it to video
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="backlight", RUN+="${pkgs.coreutils}/bin/chgrp video /sys/class/backlight/%k/brightness", RUN+="${pkgs.coreutils}/bin/chmod g+w /sys/class/backlight/%k/brightness"
  '';
}
