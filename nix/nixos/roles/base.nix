{
  config,
  pkgs,
  options,
  settings,
  ...
}:

# Every host gets this role (added by mkHost in flake.nix).
{
  imports = [
    ../system/boot.nix
    ../system/users.nix
    ../system/nix.nix
    ../system/fonts.nix
    ../system/packages.nix
    ../apps/gaming.nix
    ../services/networking.nix
    ../services/i2p.nix
    ../services/dashboard.nix
    ../services/netmon.nix
    ../hardware/upower.nix
    ../hardware/fwupd.nix
  ];

  # time zone, locales, console keymap: settings.json
  time.timeZone = settings.timeZone;

  i18n.defaultLocale = settings.locale;
  i18n.extraLocaleSettings = {
    LC_ADDRESS = settings.locale;
    LC_IDENTIFICATION = settings.locale;
    LC_MEASUREMENT = settings.locale;
    LC_MONETARY = settings.locale;
    LC_NAME = settings.locale;
    LC_NUMERIC = settings.locale;
    LC_PAPER = settings.locale;
    LC_TELEPHONE = settings.locale;
    # C.UTF-8 here: a 24-hour clock (keeps month-first dates, unlike en_GB)
    LC_TIME = settings.timeLocale;
  };

  console.keyMap = settings.consoleKeyMap;

  services.openssh = {
    enable = true;
    openFirewall = false; # opened on tailscale0 only, see networking.nix
    settings = {
      PermitRootLogin = "no";
      # TODO: set to false once each machine's key is in
      # users.users.<you>.openssh.authorizedKeys.keys
      PasswordAuthentication = true;
      KbdInteractiveAuthentication = false;
    };
  };
  services.locate.enable = true; # enables 'locate' command

  # Hopefully fix dynamically linked executables (mostly)
  programs.nix-ld = {
    enable = true;
    libraries =
      options.programs.nix-ld.libraries.default
      ++ (with pkgs; [
        # extra libs go here as you need them
      ]);
  };

  # AppImages: appimage-run, and binfmt so ./Some.AppImage runs directly
  programs.appimage = {
    enable = true;
    binfmt = true;
  };

  system.stateVersion = "25.11";
}
