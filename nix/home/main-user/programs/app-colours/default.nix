# nix/home/main-user/programs/app-colours/default.nix
{
  config,
  lib,
  pkgs,
  ...
}:

# The colours of the programs outside the shell. Fixed here, criticality's
# dark scheme:
#   gtk.css, thunar.css     GTK 3 and 4, and Thunar
#   criticality.colors      Qt, through qtengine
#   ../hyprland/conf/colours.lua   Hyprland's borders and shadow
#   ../../theme.nix         GTK's light or dark, its theme and the icons
# With `colours.apps` on in its shell.json, criticality-shell writes them
# too, for the scheme it shows, into its state directory (`shell` below; it
# can't write over what is linked from the store). Each of the files here
# takes the shell's in over its own colours where there is one, so these
# stand on a machine where the shell has not run yet, and with the setting
# off. Its manual has the whole of it ("The colours of other programs").
let
  # (files of the old CLI's may lie there: these take their place)
  fixed = file: file // { force = true; };
  json = pkgs.formats.json { };

  shell = "${config.xdg.stateHome}/criticality/app-colours";

  # an import of a file that is not there is a warning and no more
  gtkCss = ''
    ${builtins.readFile ./gtk.css}
    /* the shell's, over all of the above, while it writes them */
    @import url("file://${shell}/gtk.css");
  '';
  gtk = pkgs.writeText "gtk.css" gtkCss;
  # adw-gtk3's GTK 4 half pins its accent to a blue of its own, whatever
  # accent_bg_color is (GTK 3 has no such variables, and would grumble)
  gtk4 = pkgs.writeText "gtk4.css" ''
    ${gtkCss}
    :root { --accent-bg-color: @accent_bg_color; }
  '';
in
{
  # Hyprland's env sets QT_QPA_PLATFORMTHEME=qtengine. Without the plugin
  # itself Qt falls back to no icon theme, so themed icons in Qt menus (e.g.
  # the Blueman tray menu in the bar) render as magenta/black "missing"
  # squares. Darkly is the style config.json names (Qt 6; there is none for
  # Qt 5, which draws its own Fusion in the same colours).
  home.packages = [
    pkgs.qtengine
    pkgs.darkly
  ];

  xdg.configFile = lib.mapAttrs (_: fixed) {
    "gtk-3.0/gtk.css".source = gtk;
    "gtk-3.0/thunar.css".source = ./thunar.css;
    "gtk-4.0/gtk.css".source = gtk4;
    "gtk-4.0/thunar.css".source = ./thunar.css;

    "qtengine/config.json".source = json.generate "qtengine-config.json" {
      theme = {
        # one path, whoever wrote it (the activation script below, or the
        # shell): qtengine watches it, so open programs follow
        colorScheme = "${shell}/qt.colors";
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

  # qtengine takes one colour scheme and has nothing to fall back on: with
  # no file there Qt is KDE's light grey. So the fixed colours are put where
  # it looks (at every boot and rebuild) unless the shell's are there. The
  # first line of each says whose it is; the shell keeps this one beside its
  # own as qt.colors.default, and puts it back when the setting goes off.
  home.activation.appColours = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    appColour() {
      if ! ${pkgs.diffutils}/bin/cmp -s ${./criticality.colors} "$1"; then
        run mkdir -p "${shell}"
        run install -m 644 ${./criticality.colors} "$1.new"
        run mv -f "$1.new" "$1"
      fi
    }
    if [[ ! -s "${shell}/qt.colors" ]] || head -n 1 "${shell}/qt.colors" | grep -q "criticality-shell's default"; then
      appColour "${shell}/qt.colors"
    elif [[ -e "${shell}/qt.colors.default" ]]; then
      appColour "${shell}/qt.colors.default"
    fi
    unset -f appColour
  '';
}
