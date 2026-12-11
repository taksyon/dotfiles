{
  host,
  inputs,
  config,
  lib,
  pkgs,
  ...
}:
let
  src = "${inputs.self}/30-home/dylan/source";
  liveSrc = "${config.home.homeDirectory}/.dotfiles/nix/30-home/dylan/source";

  # isYoga9Intel = host == "yoga9intel";
  # isVengeance = host == "vengeance";

  hyprVars = "${src}/caelestia/hypr-vars.lua";
  /*
    if isYoga9Intel then
       "${src}/caelestia/yoga9intel-vars.hl"
     else if isVengeance then
       "${src}/caelestia/vengeance-vars.hl"
     else
       "${src}/caelestia/hypr-vars.hl";
  */
  hyprUser = "${src}/caelestia/hypr-user.lua";
  /*
    if isYoga9Intel then
       "${src}/caelestia/hypr-user.lua"
     else if isVengeance then
       "${src}/caelestia/vengeance-user.hl"
     else
       "${src}/caelestia/hypr-user.lua";
  */

  # Built-in screen config per host (every laptop's panel is "eDP-1"):
  # source/caelestia/monitors/<host>.lua, or default.lua if there isn't one.
  # Checked against the flake copy, linked to the live copy.
  hyprMonitors =
    if builtins.pathExists "${src}/caelestia/monitors/${host}.lua" then
      "monitors/${host}.lua"
    else
      "monitors/default.lua";

  system = pkgs.stdenv.hostPlatform.system;

  dotsHypr = "${inputs.caelestia-dots}/hypr";

  # Caelestia CLI with our own colour schemes added next to the bundled
  # ones (it only searches its package's data/schemes dir). Layout:
  # caelestia-schemes/<name>/<flavour>/<mode>.txt
  caelestiaCli = inputs.caelestia-shell.inputs.caelestia-cli.packages.${system}.default.overrideAttrs (old: {
    postInstall = (old.postInstall or "") + "\n" + ''
      for d in $out/lib/python*/site-packages/caelestia/data/schemes; do
        cp -r --no-preserve=mode ${./caelestia-schemes}/. "$d/"
      done
    '';
  });
in

{
  programs.caelestia = {
    enable = true;

    # Touchpad fixes: faster launcher scrolling and dashboard tab swiping
    # (Hyprland's 0.3 touchpad scroll_factor makes Qt's 1:1 Flickable
    # scrolling crawl), and one workspace per swipe on the bar.
    # QML-only patches, so the C++ plugin isn't rebuilt.
    package =
      # The shell calls its own bundled CLI (launcher scheme picker), so
      # swap in the one with our schemes. The C++ plugin is a separate
      # derivation and isn't rebuilt by this.
      (inputs.caelestia-shell.packages.${system}.with-cli.override {
        caelestia-cli = caelestiaCli;
        # Our wrapped brightnessctl (skips NVIDIA's dummy backlight, see the
        # overlay in 20-modules/nixos/common/nixpkgs.nix); the shell puts its
        # own copy on its PATH, so the system one alone wouldn't reach it
        inherit (pkgs) brightnessctl;
      }).overrideAttrs
        (old: {
          patches = (old.patches or [ ]) ++ [
            ./caelestia-patches/launcher-touchpad-scroll.patch
            ./caelestia-patches/dashboard-touchpad-swipe.patch
            ./caelestia-patches/workspaces-touchpad-swipe.patch
          ];
        });

    systemd = {
      enable = false;
      target = "graphical-session.target";
      environment = [ ];
    };

    # Shell settings live in source/caelestia/shell.json (linked below)
    # so they hot-reload. Leaving `settings` empty stops the module from
    # generating its own store copy.

    cli = {
      enable = true;
      package = caelestiaCli;
      settings.theme = {
        enableBtop = false;
        enableDiscord = true;
        enableHypr = true;
        enableTerm = true;
        enableGtk = true;
        enableQt = true;
      };
    };
  };

  # Caelestia's Hyprland env sets QT_QPA_PLATFORMTHEME=qtengine and the CLI
  # (enableQt) writes ~/.config/qtengine/config.json (icon theme Papirus-Dark,
  # wallpaper colours). Without the plugin itself Qt falls back to no icon
  # theme, so themed icons in Qt menus (e.g. the Blueman tray menu in the
  # bar) render as magenta/black "missing" squares.
  home.packages = [ pkgs.qtengine ];

  # Caelestia's Hyprland config, from the dots repo (the shell flake doesn't
  # include it). Linked file by file so hypr/scheme/ stays a real directory:
  # the CLI writes scheme/current.lua there on every theme change.
  # Our own tweaks go in ~/.config/caelestia/hypr-*.lua (below), which this
  # config loads.
  xdg.configFile."hypr/hyprland.lua".source = "${dotsHypr}/hyprland.lua";
  xdg.configFile."hypr/variables.lua".source = "${dotsHypr}/variables.lua";
  xdg.configFile."hypr/hyprland".source = "${dotsHypr}/hyprland";
  xdg.configFile."hypr/utils".source = "${dotsHypr}/utils";
  xdg.configFile."hypr/scheme/default.lua".source = "${dotsHypr}/scheme/default.lua";

  # Out-of-store symlinks: edits in the repo apply live, no rebuild needed.
  xdg.configFile."caelestia/hypr-user.lua".source =
    config.lib.file.mkOutOfStoreSymlink "${liveSrc}/caelestia/hypr-user.lua";
  xdg.configFile."caelestia/hypr-vars.lua".source =
    config.lib.file.mkOutOfStoreSymlink "${liveSrc}/caelestia/hypr-vars.lua";
  # Loaded from hypr-user.lua via require("hypr-monitors")
  xdg.configFile."caelestia/hypr-monitors.lua".source =
    config.lib.file.mkOutOfStoreSymlink "${liveSrc}/caelestia/${hyprMonitors}";
  # Loaded from hypr-user.lua via require("gestures")
  xdg.configFile."caelestia/gestures.lua".source =
    config.lib.file.mkOutOfStoreSymlink "${liveSrc}/caelestia/gestures.lua";
  # Keybind/gesture cheatsheet: data (loaded from hypr-user.lua) and the
  # quickshell widget that shows it (`qs -c cheatsheet`, kbCheatsheet)
  xdg.configFile."caelestia/cheatsheet.lua".source =
    config.lib.file.mkOutOfStoreSymlink "${liveSrc}/caelestia/cheatsheet.lua";
  xdg.configFile."quickshell/cheatsheet".source =
    config.lib.file.mkOutOfStoreSymlink "${liveSrc}/quickshell/cheatsheet";
  xdg.configFile."caelestia/shell.json".source =
    config.lib.file.mkOutOfStoreSymlink "${liveSrc}/caelestia/shell.json";
}
