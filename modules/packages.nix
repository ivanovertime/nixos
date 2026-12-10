{ pkgs, ... }:

let
  # Circular OpenCode, Herdr and Antigravity marks; no themed equivalent exists.
  # They have to live in the hicolor theme: that is what XDG consumers fall
  # back to, and an icon theme installed under ~/.local/share without an
  # index.theme is never loaded.
  appIcons = pkgs.runCommand "app-icons" { } ''
    icons=$out/share/icons/hicolor/scalable/apps
    install -Dm644 ${../home/desktop/opencode-desktop.svg} $icons/opencode-desktop-tela.svg
    install -Dm644 ${../home/desktop/herdr-app.svg} $icons/herdr-app-tela.svg
    install -Dm644 ${../home/desktop/antigravity.svg} $icons/antigravity.svg
    install -Dm644 ${../home/desktop/antigravity.svg} $icons/antigravity-ide.svg
  '';
in
{
  environment.systemPackages = with pkgs; [
    tela-circle-green
    appIcons

    # video thumbnails in file managers
    ffmpegthumbnailer
  ];
}
