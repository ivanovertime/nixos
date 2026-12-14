{ pkgs, ... }:

let
  # Emacs looks for libtree-sitter-<lang>.so in ~/.config/emacs/tree-sitter.
  # nixpkgs grammars ship the shared object as $out/parser, so the link farm
  # renames every parser to the name Emacs expects.
  treesitLanguages = [
    "bash"
    "css"
    "dockerfile"
    "elixir"
    "heex"
    "html"
    "java"
    "javascript"
    "json"
    "nix"
    "php"
    "toml"
    "tsx"
    "typescript"
    "yaml"
  ];

  treesitGrammars = pkgs.linkFarm "emacs-treesit-grammars" (
    map (lang: {
      name = "libtree-sitter-${lang}.so";
      path = "${pkgs.tree-sitter-grammars."tree-sitter-${lang}"}/parser";
    }) treesitLanguages
  );
in
{
  programs.emacs = {
    enable = true;
    package = pkgs.emacs30-pgtk;
    extraPackages =
      epkgs: with epkgs; [
        agent-shell
        apheleia
        cape
        consult
        consult-denote
        corfu
        dashboard
        denote
        denote-journal
        diff-hl
        doom-modeline
        envrc
        hl-todo
        magit
        marginalia
        markdown-mode
        nerd-icons
        nix-ts-mode
        orderless
        org-modern
        persp-mode
        rainbow-delimiters
        svelte-mode
        vertico
        web-mode
      ];
  };

  # init.el lives in this repo; link it like the vscodium theme. The kurotake
  # theme itself is generated in its own repo and consumed from the flake input.
  xdg.configFile."emacs/init.el".source = ./emacs/init.el;
  xdg.configFile."emacs/early-init.el".source = ./emacs/early-init.el;
  xdg.configFile."emacs/banner.txt".source = ./emacs/banner.txt;
  xdg.configFile."emacs/themes/kurotake-theme.el".source =
    "${pkgs.kurotake-theme}/ports/emacs/kurotake-theme.el";
  xdg.configFile."emacs/tree-sitter".source = treesitGrammars;
}
