{
  inputs,
  pkgs,
  ...
}:
let
  system = pkgs.stdenv.hostPlatform.system;

  # Store name kept from the old caelestia-schemes/ folder, so moving the
  # folder didn't rebuild the CLI.
  schemes = builtins.path {
    path = ./schemes;
    name = "caelestia-schemes";
  };

  # Caelestia CLI with our own colour schemes added next to the bundled
  # ones (it only searches its package's data/schemes dir). Layout:
  # schemes/<name>/<flavour>/<mode>.txt. The CLI comes pinned by the
  # caelestia-shell flake input; its shell isn't used any more.
  caelestiaCli =
    inputs.caelestia-shell.inputs.caelestia-cli.packages.${system}.default.overrideAttrs
      (old: {
        postInstall =
          (old.postInstall or "")
          + "\n"
          + ''
            for d in $out/lib/python*/site-packages/caelestia/data/schemes; do
              cp -r --no-preserve=mode ${schemes}/. "$d/"
            done
          '';
      });
in

# The Caelestia CLI, for theming outside the shell: `caelestia scheme set`
# writes matching colours for GTK (~/.config/gtk-{3,4}.0/gtk.css), Qt
# (qtengine), terminals, Discord and Hyprland's borders
# (~/.config/hypr/scheme/current.lua, read by conf/colours.lua). Also the
# clipboard picker (`caelestia clipboard`, programs/hyprland's kbClipboard).
# criticality-shell is the desktop shell; Caelestia's own shell is gone.
{
  home.packages = [
    caelestiaCli
    # Hyprland's env sets QT_QPA_PLATFORMTHEME=qtengine and the CLI
    # (enableQt) writes ~/.config/qtengine/config.json (icon theme
    # Papirus-Dark, the scheme's colours). Without the plugin itself Qt falls
    # back to no icon theme, so themed icons in Qt menus (e.g. the Blueman
    # tray menu in the bar) render as magenta/black "missing" squares.
    pkgs.qtengine
  ];

  xdg.configFile."caelestia/cli.json".text = builtins.toJSON {
    theme = {
      enableBtop = false;
      enableDiscord = true;
      enableHypr = true;
      enableTerm = true;
      enableGtk = true;
      enableQt = true;
    };
  };
}
