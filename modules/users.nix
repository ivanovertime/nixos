{ pkgs-unstable, ... }:

{
  users.users.ivan = {
    isNormalUser = true;
    description = "Ivan Alvarez";
    extraGroups = [
      "networkmanager"
      "wheel"
      "docker"
      "video"
    ];
    # herdr-core runs as a user unit; keep it (and its agents) past logout
    linger = true;
  };

  programs.direnv = {
    enable = true;
    silent = true;
    nix-direnv.enable = true;
  };

  home-manager = {
    useGlobalPkgs = true;
    useUserPackages = true;
    backupFileExtension = "hm-backup";
    extraSpecialArgs = { inherit pkgs-unstable; };
    users.ivan = import ../home;
  };
}
