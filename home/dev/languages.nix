{ pkgs, ... }:

{
  home.packages = with pkgs; [
    (aspellWithDicts (
      dicts: with dicts; [
        en
        es
      ]
    ))

    # eglot server for nix-ts-mode; other servers come from project devShells.
    nixd
  ];
}
