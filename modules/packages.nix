{ pkgs, ... }:

let
  tela = pkgs.tela-circle-green;
  telaIcon = name: "${tela}/share/icons/Tela-circle-green-dark/scalable/apps/${name}.svg";

  # Tela-circle glyphs for apps the theme has no icon for. They have to live in
  # the hicolor theme: that is what XDG consumers fall back to, and an icon
  # theme installed under ~/.local/share without an index.theme is never loaded.
  telaAppIcons = pkgs.runCommand "tela-circle-app-icons" { } ''
    icons=$out/share/icons/hicolor/scalable/apps
    install -Dm644 ${telaIcon "file-manager"} $icons/com.system76.CosmicFiles.svg
    install -Dm644 ${telaIcon "terminal"} $icons/com.system76.CosmicTerm.svg
    install -Dm644 ${telaIcon "preferences-system"} $icons/com.system76.CosmicSettings.svg
    install -Dm644 ${telaIcon "text-editor"} $icons/com.system76.CosmicEdit.svg
    install -Dm644 ${telaIcon "accessories-document-viewer"} $icons/com.system76.CosmicReader.svg
    install -Dm644 ${telaIcon "accessories-image-viewer"} $icons/com.system76.CosmicViewer.svg
    install -Dm644 ${telaIcon "utilities-system-monitor"} $icons/com.system76.CosmicMonitor.svg
    # Circular OpenCode, Herdr and Antigravity marks; no themed equivalent exists.
    install -Dm644 ${../home/desktop/opencode-desktop.svg} $icons/opencode-desktop.svg
    install -Dm644 ${../home/desktop/herdr-app.svg} $icons/herdr-app.svg
    install -Dm644 ${../home/desktop/antigravity.svg} $icons/antigravity.svg
    install -Dm644 ${../home/desktop/antigravity.svg} $icons/antigravity-ide.svg
  '';
in
{
  environment.systemPackages = with pkgs; [
    tela-circle-green
    telaAppIcons

    # video thumbnails in file managers
    ffmpegthumbnailer
  ];
}
