{ hex, ... }:

{
  imports = [ hex.homeManagerModules.default ];

  # GNOME binds the dictation key through the GlobalShortcuts portal
  # (Ctrl+Alt+Space on new setups), so no shortcut is declared; Parakeet v3
  # detects the language per utterance, so none is pinned.
  programs.hex = {
    enable = true;
    autostart = true;
    model = "parakeet_v3";
    installModel = true;
  };
}
