{ pkgs, ... }:

let
  themeName = "adw-gtk3-dark";
  iconThemeName = "Tela-circle-green-dark";
  cursorName = "Bibata-Modern-Classic";
  cursorSize = 24;
in
{
  gtk = {
    enable = true;
    theme = {
      package = pkgs.adw-gtk3;
      name = themeName;
    };
    gtk4.theme = {
      package = pkgs.adw-gtk3;
      name = themeName;
    };
    iconTheme = {
      package = pkgs.tela-circle-green;
      name = iconThemeName;
    };
  };

  xdg.configFile."gtk-4.0/gtk.css".force = true;

  home.pointerCursor = {
    gtk.enable = true;
    package = pkgs.bibata-cursors;
    name = cursorName;
    size = cursorSize;
  };

  dconf.settings = {
    "org/gnome/desktop/interface" = {
      cursor-theme = cursorName;
      cursor-size = cursorSize;
      gtk-theme = themeName;
      color-scheme = "prefer-dark";
      icon-theme = iconThemeName;
    };
  };
}
