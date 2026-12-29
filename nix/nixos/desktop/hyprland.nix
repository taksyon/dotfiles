# nix/nixos/desktop/hyprland.nix
{
  config,
  pkgs,
  ...
}:

# The Hyprland session: compositor, SDDM login screen, lock screen, portals
# and the Wayland tools it needs. The config itself is ours, in Lua
# (home/main-user/programs/hyprland), with criticality-shell as the shell.
{
  # The shell's system side (pkgs/criticality-shell/nix/nixos-module.nix):
  # the GPU sampler for the performance page, a wrapper with CAP_PERFMON;
  # the power panel's charge limit, whose sysfs files it hands to users; and
  # DDC brightness for external screens (hardware.i2c; users.nix already
  # puts everyone in the i2c group).
  # It wants its flake's `self` only for a default package, set here.
  imports = [
    (import ../../pkgs/criticality-shell/nix/nixos-module.nix {
      packages = throw "criticality-shell: set programs.criticality-shell.gpuSampler.package";
    })
  ];
  programs.criticality-shell.gpuSampler = {
    enable = true;
    package = pkgs.criticality-shell;
  };
  programs.criticality-shell.chargeLimit.enable = true;
  programs.criticality-shell.turbo.enable = true;
  programs.criticality-shell.ddc.enable = true;
  # other applications' open and save dialogs in the shell's file picker
  # (shell.json's files.portal; GTK's while the shell is away)
  programs.criticality-shell.filePortal = {
    enable = true;
    package = pkgs.criticality-shell;
  };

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
    # Criticality's control room (pkgs/criticality-boot-theme), following
    # its GRUB menu and Plymouth splash; installed below. Qt 6 theme, which
    # matches the default (Qt 6) SDDM.
    theme = "criticality";
    # The greeter runs as the `sddm` user under Weston, which can only see
    # system-wide icon themes. Without one, the pointer is invisible.
    settings.Theme = {
      CursorTheme = "Sweet-cursors";
      CursorSize = 24;
    };
    # Criticality's input module: the three-finger swipe between the console
    # and the plant overview (SDDM's KWin runs without global shortcuts, so it
    # passes those swipes on to the greeter), and the Caps/Num Lock lamps,
    # which SDDM only tracks under X11.
    extraPackages = [ pkgs.criticality-boot-theme.sddm ];
  };

  qt = {
    enable = true;
    # No `style`: it sets QT_STYLE_OVERRIDE, which wins over the style that
    # qtengine names (home/main-user/programs/app-colours), and Adwaita's
    # paints its own dark grey whatever the colours are.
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
    criticality-boot-theme.sddm
    sweet-cursors # system-wide so both SDDM and Hyprland can find it (pkgs/)
    foot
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
    playerctl # media scrubbing gesture (programs/hyprland/conf/gestures.lua)
  ];
}
