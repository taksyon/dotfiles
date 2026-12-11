{ config, pkgs, ... }:

{

  # Cursor for everything outside Hyprland's own env vars: writes
  # ~/.icons/default/index.theme, Xcursor.* in Xresources (XWayland apps
  # like Steam read these) and the GTK cursor settings. Same slim package
  # as the system one in nixos/desktop/visual.nix (just the cursors out of
  # sweet-nova); name/size must match cursorTheme/cursorSize in hypr-vars.lua.
  home.pointerCursor = {
    enable = true;
    name = "Sweet-cursors";
    size = 24;
    package = pkgs.runCommand "sweet-cursors" { } ''
      mkdir -p $out/share/icons
      cp -r ${pkgs.sweet-nova}/share/icons/Sweet-cursors $out/share/icons/
    '';
    x11.enable = true;
    gtk.enable = true;
  };

  gtk = {
    enable = true;

    colorScheme = "dark";
    font = {
      name = "Rubik";
      size = 16;
    };
    # Caelestia (cli.settings.theme.enableGtk) owns GTK styling: it hard-codes
    # adw-gtk3-dark + Papirus in dconf and writes wallpaper-matched colours to
    # ~/.config/gtk-{3,4}.0/gtk.css. These just have to match and be installed.
    theme = {
      name = "adw-gtk3-dark";
      package = pkgs.adw-gtk3;
    };
    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };
    # don't let HM write gtk-4.0/gtk.css; Caelestia writes that file
    gtk4.theme = null;
    # XDG sound theme for event sounds (libcanberra / GTK); see dconf below
    gtk3.extraConfig.gtk-sound-theme-name = "ocean";
    gtk4.extraConfig.gtk-sound-theme-name = "ocean";
  };

  # KDE Plasma's sound theme, in place of the stock freedesktop one
  home.packages = [ pkgs.kdePackages.ocean-sound-theme ];

  fonts = {
    fontconfig.defaultFonts = {
      sansSerif = [
        "Rubik"
      ];
      serif = [ "Rubik" ];
      monospace = [ "Hack Nerd Font" ]; # whatever you use now
    };
  };

  dconf.settings."org/gnome/desktop/interface" = {
    gtk-theme = "adw-gtk3-dark";
    icon-theme = "Papirus-Dark";
    color-scheme = "prefer-dark";
  };
  dconf.settings."org/gnome/desktop/sound" = {
    theme-name = "ocean";
    event-sounds = true;
  };

  # Polkit authentication agent: shows the password / fingerprint prompt when an
  # app asks for privileges (fprintd-enroll, mounting drives, pkexec, 1Password
  # system unlock...). Without one, polkit silently denies those requests.
  # Runs as a user service on graphical-session.target (started by UWSM).
  services.hyprpolkitagent.enable = true;
}
