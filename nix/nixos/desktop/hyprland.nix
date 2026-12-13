{
  config,
  pkgs,
  ...
}:

# The Hyprland session: compositor, SDDM login screen, lock screen, portals
# and the Wayland tools it needs. The config itself comes from Caelestia
# (home/dylan/programs/caelestia).
{
  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
    withUWSM = true;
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
    # Criticality's control room (pkgs/criticality-plymouth-theme), following
    # its GRUB menu and Plymouth splash; installed below. Qt 6 theme, which
    # matches the default (Qt 6) SDDM.
    theme = "criticality";
    # The greeter runs as the `sddm` user under Weston, which can only see
    # system-wide icon themes. Without one, the pointer is invisible.
    settings.Theme = {
      CursorTheme = "Sweet-cursors";
      CursorSize = 24;
    };
  };

  programs.qylock = {
    enable = true;
    # clockwork is a group of variants, not a theme: name one of
    # clockwork/orbital, clockwork/tape or clockwork/neo-orbital.
    theme = "clockwork/orbital";
    # theme = "pixel-night-city"; # any directory name under themes/
    # Not the login screen any more: SDDM uses Criticality (above). This
    # only drops qylock's SDDM theme; its quickshell lock is unaffected.
    sddm.enable = false;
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
    criticality-sddm-theme
    sddm-astronaut
    sweet-cursors # system-wide so both SDDM and Hyprland can find it (pkgs/)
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
