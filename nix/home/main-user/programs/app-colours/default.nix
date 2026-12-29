# nix/home/main-user/programs/app-colours/default.nix
{ lib, pkgs, ... }:

# The colours of the programs outside the shell, fixed: criticality's dark
# scheme, as the Caelestia CLI (gone since 2026-12-29) last wrote it.
#   gtk.css, thunar.css     GTK 3 and 4, and Thunar
#   criticality.colors      Qt, through qtengine
#   ../hyprland/conf/colours.lua   Hyprland's borders and shadow
# They do not follow the shell's scheme. When the shell sets these colours
# itself (its shift log has the order), take out here what it writes: a file
# linked from the store can't be written over.
let
  # (files of the old CLI's may lie there: these take their place)
  fixed = file: file // { force = true; };
  json = pkgs.formats.json { };
in
{
  # Hyprland's env sets QT_QPA_PLATFORMTHEME=qtengine. Without the plugin
  # itself Qt falls back to no icon theme, so themed icons in Qt menus (e.g.
  # the Blueman tray menu in the bar) render as magenta/black "missing"
  # squares.
  home.packages = [ pkgs.qtengine ];

  xdg.configFile = lib.mapAttrs (_: fixed) {
    "gtk-3.0/gtk.css".source = ./gtk.css;
    "gtk-3.0/thunar.css".source = ./thunar.css;
    "gtk-4.0/gtk.css".source = ./gtk.css;
    "gtk-4.0/thunar.css".source = ./thunar.css;

    "qtengine/criticality.colors".source = ./criticality.colors;
    "qtengine/config.json".source = json.generate "qtengine-config.json" {
      theme = {
        colorScheme = "~/.config/qtengine/criticality.colors";
        iconTheme = "Papirus-Dark";
        style = "Darkly";
        font = {
          family = "Sans Serif";
          size = 12;
          weight = -1;
        };
        fontFixed = {
          family = "Monospace";
          size = 12;
          weight = -1;
        };
      };
      misc = {
        menusHaveIcons = true;
        singleClickActivate = false;
        shortcutsForContextMenus = true;
      };
    };
  };
}
