{
  config,
  pkgs,
  ...
}:

let
  # Only the cursor theme out of sweet-nova (which also ships an SDDM theme,
  # Kvantum, Plasma look-and-feel, etc. that we don't want installed).
  sweet-cursors = pkgs.runCommand "sweet-cursors" { } ''
    mkdir -p $out/share/icons
    cp -r ${pkgs.sweet-nova}/share/icons/Sweet-cursors $out/share/icons/
  '';
in
{
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
    withUWSM = true;
  };

  programs.thunar = {
    enable = true;
    plugins = with pkgs; [
      thunar-archive-plugin
      thunar-volman
      thunar-vcs-plugin # adds git to thunar
      thunar-media-tags-plugin
    ];
  };

  programs.xfconf.enable = true; # settings for thunar?
  services.gvfs.enable = true; # Mount, trash, and other functionalities
  services.tumbler.enable = true; # Thumbnail support for images

  services.hardware.openrgb = {
    enable = true;
    # optional if you want plugins:
    package = pkgs.openrgb-with-all-plugins;
  };

  services.xserver = {
    enable = true;

  };

  services.displayManager.sddm = {
    enable = true;
    enableHidpi = true;
    wayland.enable = true;
    # Weston (the NixOS default) never draws the pointer on the real screen
    # here; KWin is SDDM's upstream default and handles cursors properly.
    wayland.compositor = "kwin";
    # The greeter runs as the `sddm` user under Weston, which can only see
    # system-wide icon themes. Without one, the pointer is invisible.
    settings.Theme = {
      CursorTheme = "Sweet-cursors";
      CursorSize = 24;
    };
  };

  programs.qylock = {
    enable = true;
    theme = "pixel-night-city"; # any directory name under themes/
    # sddm.enable = true;             # installs theme + sets it active (default)
    # quickshell.enable = true;       # adds `qylock-lock` to PATH (default)

    # Optional per-theme tweaks (replaces the interactive prompts):
    themeOptions = {
      terraria.backgroundMode = "time"; # time | random | static
      Genshin.backgroundMode = "time";
      clockwork.orbital = {
        themeMode = "dark";
        enableWindup = true;
      };
      osu.gameMode = "menu"; # menu | game
    };
  };

  qt = {
    enable = true;
    style = "adwaita-dark";
    # platformTheme = "qt5ct";
    platformTheme = "kde";
  };

  environment.sessionVariables = {
    XDG_CURRENT_DESKTOP = "Hyprland";
    XDG_SESSION_TYPE = "wayland";
    NIXOS_OZONE_WL = "1";
  };

  # Wayland portals (screenshare, file pickers, etc.)
  xdg.portal = {
    enable = true;
    lxqt = {
      enable = true;
      /*
        styles = [
             pkgs.libsForQt5.qtstyleplugin-kvantum
           ];
      */
    };
    # extraPortals = [ pkgs.xdg-desktop-portal-hyprland ];
  };

  environment.systemPackages = with pkgs; [
    sddm-astronaut
    sweet-cursors # system-wide so both SDDM and Hyprland can find it
    foot
    hypridle
    hyprlock
    kdePackages.qt6ct
    wl-clipboard
    grim

    # Qt
    kdePackages.qtbase
    kdePackages.qt5compat
    /*
      libsForQt5.qt5.qtimageformats
       libsForQt5.qt5.qtmultimedia
       libsForQt5.qt5.qtsvg
       libsForQt5.qt5.qtbase
    */

    slurp
    playerctl # media scrubbing gesture (caelestia/gestures.lua)
  ];
}
