{ pkgs, ... }:

let
  themeName = "adw-gtk3-dark";
  iconThemeName = "Tela-circle-green-dark";
  cursorName = "Bibata-Modern-Classic";
  cursorSize = 24;
in
{
  # adw-gtk3 is a GTK3 port of libadwaita. libadwaita apps (GNOME Settings,
  # Nautilus, Text Editor) deliberately ignore gtk-theme-name and always build
  # on Adwaita with dark mode from color-scheme. Injecting the theme's
  # gtk-4.0 CSS over them (home-manager's gtk4.theme) breaks their color
  # variables, so GTK4 is left to Adwaita here.
  gtk = {
    enable = true;
    theme = {
      package = pkgs.adw-gtk3;
      name = themeName;
    };
    # Home-manager <26.05 defaults gtk4.theme to gtk.theme; pin it off so the
    # adw-gtk3 CSS is not injected over libadwaita apps.
    gtk4.theme = null;
    # the theme is installed system-wide (modules/packages.nix); only the
    # name is pinned here
    iconTheme.name = iconThemeName;
  };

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
