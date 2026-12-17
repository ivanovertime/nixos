{ ... }:

{
  imports = [
    ./shell/bash.nix
    ./shell/tools.nix
    ./editors/vim.nix
    ./editors/vscodium.nix
    ./editors/emacs.nix
    ./dev/tools.nix
    ./dev/nix.nix
    ./dev/languages.nix
    ./gui/default.nix
    ./desktop/gnome.nix
    ./desktop/gtk.nix
    ./desktop/mime.nix
    ./programs/celluloid
    ./programs/hex
    ./programs/lf
    ./programs/opencode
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
