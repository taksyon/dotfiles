{
  host,
  inputs,
  livePath,
  config,
  lib,
  pkgs,
  ...
}:
let
  # Monitor config per host (every laptop's panel is "eDP-1"):
  # hypr/monitors/<host>.lua, or default.lua if there isn't one.
  hyprMonitors =
    if builtins.pathExists ./hypr/monitors/${host}.lua then
      ./hypr/monitors/${host}.lua
    else
      ./hypr/monitors/default.lua;

  # Out-of-store symlink into the checkout: edits apply live, no rebuild.
  live = path: config.lib.file.mkOutOfStoreSymlink (livePath path);

  system = pkgs.stdenv.hostPlatform.system;

  dotsHypr = "${inputs.caelestia-dots}/hypr";

  # Store name kept from the old caelestia-schemes/ folder, so moving the
  # folder didn't rebuild the CLI.
  schemes = builtins.path {
    path = ./schemes;
    name = "caelestia-schemes";
  };

  # Caelestia CLI with our own colour schemes added next to the bundled
  # ones (it only searches its package's data/schemes dir). Layout:
  # schemes/<name>/<flavour>/<mode>.txt
  caelestiaCli = inputs.caelestia-shell.inputs.caelestia-cli.packages.${system}.default.overrideAttrs (old: {
    postInstall = (old.postInstall or "") + "\n" + ''
      for d in $out/lib/python*/site-packages/caelestia/data/schemes; do
        cp -r --no-preserve=mode ${schemes}/. "$d/"
      done
    '';
  });
in

{
  programs.caelestia = {
    enable = true;

    # Touchpad fixes: coasting after a launcher scroll, snapping to a tab
    # after a dashboard swipe, and one workspace per swipe on the bar.
    # Scroll speed isn't patched: the shell's layer surfaces use Hyprland's
    # global touchpad scroll_factor, and app windows get their own via a
    # window rule (hypr/hypr-user.lua).
    # QML-only patches, so the C++ plugin isn't rebuilt.
    package =
      # The shell calls its own bundled CLI (launcher scheme picker), so
      # swap in the one with our schemes. The C++ plugin is a separate
      # derivation and isn't rebuilt by this.
      (inputs.caelestia-shell.packages.${system}.with-cli.override {
        caelestia-cli = caelestiaCli;
        # Our wrapped brightnessctl (skips NVIDIA's dummy backlight, see the
        # overlay in pkgs/brightnessctl.nix); the shell puts its
        # own copy on its PATH, so the system one alone wouldn't reach it
        inherit (pkgs) brightnessctl;
      }).overrideAttrs
        (old: {
          patches = (old.patches or [ ]) ++ [
            ./patches/launcher-touchpad-scroll.patch
            ./patches/dashboard-touchpad-swipe.patch
            ./patches/workspaces-touchpad-swipe.patch
            # Scratchpad on top of the bar's special workspace list, in the
            # same order as the special swipe ring in hypr/gestures.lua
            ./patches/special-workspaces-order.patch
          ];
        });

    systemd = {
      enable = false;
      target = "graphical-session.target";
      environment = [ ];
    };

    # Shell settings live in ./shell.json (linked below)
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
  # Our own tweaks (./hypr) go in ~/.config/caelestia/*.lua (below), which this
  # config loads.
  xdg.configFile."hypr/hyprland.lua".source = "${dotsHypr}/hyprland.lua";
  xdg.configFile."hypr/variables.lua".source = "${dotsHypr}/variables.lua";
  xdg.configFile."hypr/hyprland".source = "${dotsHypr}/hyprland";
  xdg.configFile."hypr/utils".source = "${dotsHypr}/utils";
  xdg.configFile."hypr/scheme/default.lua".source = "${dotsHypr}/scheme/default.lua";

  # Out-of-store symlinks: edits in the repo apply live, no rebuild needed.
  xdg.configFile."caelestia/hypr-user.lua".source = live ./hypr/hypr-user.lua;
  xdg.configFile."caelestia/hypr-vars.lua".source = live ./hypr/hypr-vars.lua;
  # Loaded from hypr-user.lua via require("hypr-monitors")
  xdg.configFile."caelestia/hypr-monitors.lua".source = live hyprMonitors;
  # Loaded from hypr-user.lua via require("gestures")
  xdg.configFile."caelestia/gestures.lua".source = live ./hypr/gestures.lua;
  # Keybind/gesture cheatsheet: data (loaded from hypr-user.lua) and the
  # quickshell widget that shows it (`qs -c cheatsheet`, kbCheatsheet)
  xdg.configFile."caelestia/cheatsheet.lua".source = live ./hypr/cheatsheet.lua;
  xdg.configFile."quickshell/cheatsheet".source = live ./cheatsheet;
  xdg.configFile."caelestia/shell.json".source = live ./shell.json;

  # Lock before sleep, reliably. The shell locks on logind's PrepareForSleep
  # (general.idle.lockBeforeSleep) but takes no delay inhibitor, so the
  # machine can suspend (and systemd freezes user.slice) before the lock
  # surface is up: the desktop shows for a moment on wake. hypridle holds a
  # delay inhibitor, sends `loginctl lock-session` (the shell locks on
  # logind's Lock signal), and with inhibit_sleep = 3 lets sleep go ahead
  # only once Hyprland reports the session locked. Idle timeouts stay in
  # shell.json; no listeners here.
  services.hypridle = {
    enable = true;
    settings.general = {
      before_sleep_cmd = "loginctl lock-session";
      inhibit_sleep = 3;
    };
  };
}
