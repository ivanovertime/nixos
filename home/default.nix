{ ... }:

{
  imports = [
    ./shell/bash.nix
    ./shell/tools.nix
    ./editors/antigravity.nix
    ./editors/helix.nix
    ./editors/vscodium.nix
    ./editors/emacs.nix
    ./dev/tools.nix
    ./dev/nix.nix
    ./dev/languages.nix
    ./gui/default.nix
    ./desktop/gtk.nix
    ./desktop/icons.nix
    ./desktop/mime.nix
    ./desktop/niri.nix
    ./programs/celluloid
    ./programs/pi
    ./programs/herdr
    ./programs/lf
    ./programs/opencode
    ./programs/rclone
  ];

  home.username = "ivan";
  home.homeDirectory = "/home/ivan";
  home.stateVersion = "25.05";

  programs.git = {
    enable = true;
    settings = {
      init.defaultBranch = "trunk";
      user = {
        name = "Ivan Alvarez";
        email = "20419834+ivanovertime@users.noreply.github.com";
      };
    };
  };

  programs.gh = {
    enable = true;
    gitCredentialHelper.enable = true;
  };

  programs.starship.enable = true;
}
