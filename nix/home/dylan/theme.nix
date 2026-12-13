{ config, pkgs, ... }:

let
  # KDE Plasma's Ocean sound theme, plus aliases for the XDG event names it
  # lacks. Ocean has no Inherits line, so libcanberra would play the old
  # freedesktop sound for those (generic "message", window-attention, etc.).
  # This theme inherits Ocean and maps each gap to the closest Ocean sound.
  # Left out on purpose: screen-capture/camera-shutter (Ocean has no shutter),
  # the audio-channel-* speaker-test voices and the phone-* call tones.
  ocean = pkgs.kdePackages.ocean-sound-theme;
  soundTheme = "ocean-plus";
  soundThemePackage = pkgs.runCommand "${soundTheme}-sound-theme" { } ''
    dir=$out/share/sounds/${soundTheme}
    mkdir -p $dir/stereo
    cat > $dir/index.theme <<EOF
    [Sound Theme]
    Name=Ocean+
    Comment=KDE Ocean with the missing freedesktop events filled in
    Inherits=ocean
    Directories=stereo

    [stereo]
    OutputProfile=stereo
    EOF
    alias() { ln -s ${ocean}/share/sounds/ocean/stereo/$2.oga $dir/stereo/$1.oga; }
    alias message                          message-new-instant
    alias window-attention                 message-attention
    alias window-question                  dialog-question
    alias complete                         completion-success
    alias suspend-error                    dialog-error
    alias network-connectivity-established device-added
    alias network-connectivity-lost        device-removed
    # fail the build if an Ocean update renames a file
    for f in $dir/stereo/*; do test -e "$f"; done
  '';
in
{

  # Cursor for everything outside Hyprland's own env vars: writes
  # ~/.icons/default/index.theme, Xcursor.* in Xresources (XWayland apps
  # like Steam read these) and the GTK cursor settings. Same slim package
  # as the system one (pkgs/sweet-cursors.nix: just the cursors out of
  # sweet-nova); name/size must match cursorTheme/cursorSize in hypr-vars.lua.
  home.pointerCursor = {
    enable = true;
    name = "Sweet-cursors";
    size = 24;
    package = pkgs.sweet-cursors;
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
    gtk3.extraConfig.gtk-sound-theme-name = soundTheme;
    gtk4.extraConfig.gtk-sound-theme-name = soundTheme;
  };

  # KDE Plasma's sound theme, in place of the stock freedesktop one
  home.packages = [
    ocean
    soundThemePackage
  ];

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
    theme-name = soundTheme;
    event-sounds = true;
  };

  # Polkit authentication agent: shows the password / fingerprint prompt when an
  # app asks for privileges (fprintd-enroll, mounting drives, pkexec, 1Password
  # system unlock...). Without one, polkit silently denies those requests.
  # Runs as a user service on graphical-session.target (started by UWSM).
  services.hyprpolkitagent.enable = true;
}
