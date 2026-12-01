{ pkgs, ... }:

let
  telaIcons = pkgs.tela-circle-green;
  iconPath = name: "${telaIcons}/share/icons/Tela-circle-green-dark/scalable/apps/${name}.svg";
in
{
  xdg.dataFile = {
    "icons/Tela-circle-green-dark/scalable/apps/com.system76.CosmicFiles.svg".source =
      iconPath "file-manager";
    "icons/Tela-circle-green-dark/scalable/apps/com.system76.CosmicTerm.svg".source =
      iconPath "terminal";
    "icons/Tela-circle-green-dark/scalable/apps/com.system76.CosmicSettings.svg".source =
      iconPath "preferences-system";
    "icons/Tela-circle-green-dark/scalable/apps/com.system76.CosmicEdit.svg".source =
      iconPath "text-editor";
    "icons/Tela-circle-green-dark/scalable/apps/com.system76.CosmicReader.svg".source =
      iconPath "accessories-document-viewer";
    "icons/Tela-circle-green-dark/scalable/apps/com.system76.CosmicViewer.svg".source =
      iconPath "accessories-image-viewer";
    # Circular OpenCode mark (white code-window frame + bar on dark ground),
    # generated to match the Tela-circle style; no official themed icon exists.
    "icons/Tela-circle-green-dark/scalable/apps/opencode-desktop.svg".source = ./opencode-desktop.svg;
    # Upstream Herdr tile (ivory ground + ram mark) clipped to the same circle
    # geometry; no official themed icon exists.
    "icons/Tela-circle-green-dark/scalable/apps/herdr-app.svg".source = ./herdr-app.svg;
    # Antigravity's levitating mark (antigravity.google/favicon.svg) clipped to
    # the Tela circle; the IDE and Hub ship different icon names.
    "icons/Tela-circle-green-dark/scalable/apps/antigravity-ide.svg".source = ./antigravity.svg;
    "icons/Tela-circle-green-dark/scalable/apps/antigravity.svg".source = ./antigravity.svg;
    "icons/Tela-circle-green-dark/scalable/apps/com.system76.CosmicMonitor.svg".source =
      iconPath "utilities-system-monitor";
  };
}
