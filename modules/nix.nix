{ pkgs, ... }:

{
  nixpkgs.config.allowUnfree = true;

  nix.settings = {
    experimental-features = [
      "nix-command"
      "flakes"
    ];
    trusted-users = [ "ivan" ];
    auto-optimise-store = true;

    extra-substituters = [ "https://herdr.cachix.org" ];
    extra-trusted-public-keys = [ "herdr.cachix.org-1:3nH7IStRsS0ASfdonA0DCRR2ZrSCeWitZ7Kwew0cR4I=" ];
  };

  programs.nix-ld = {
    enable = true;
    # safety net for ad-hoc binaries; `ldd` names what to add
    libraries = with pkgs; [
      stdenv.cc.cc.lib
      openssl
      curl
      zlib
      expat
    ];
  };

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 14d";
  };

  # store is optimised on write; no periodic timer needed

  # no system.autoUpgrade: it rebuilt from the pushed remote, rolling back
  # unpushed local switches and skipping the flake-check gate. Upgrades go
  # through `nix update` + `nix upgrade` only.
}
