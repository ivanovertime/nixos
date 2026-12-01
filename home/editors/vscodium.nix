{ pkgs, ... }:

{
  programs.vscodium = {
    enable = true;
    package = pkgs.unstable.vscodium.fhs;

    # extensions installed from the UI live under ~/.vscode-oss
    mutableExtensionsDir = true;

    profiles.default = {
      # settings.json stays user-owned (no userSettings/keybindings declared)
      extensions = with pkgs.vscode-extensions; [
        bierner.github-markdown-preview
        bierner.markdown-checkbox
        bierner.markdown-emoji
        bierner.markdown-footnotes
        bierner.markdown-mermaid
        bierner.markdown-preview-github-styles
        dbaeumer.vscode-eslint
        elixir-lsp.vscode-elixir-ls
        file-icons.file-icons
        github.vscode-github-actions
        jnoortheen.nix-ide
        jock.svg
        mkhl.direnv
        redhat.vscode-yaml
        tomoki1207.pdf
        vue.volar
        yzhang.markdown-all-in-one
      ];
    };
  };

  # Local theme extension, symlinked the same way home-manager links store
  # extensions. The folder name must stay <publisher>.<name>-<version>.
  home.file.".vscode-oss/extensions/kurotake.kurotake-theme-1.0.0".source = ./themes/kurotake;
}
