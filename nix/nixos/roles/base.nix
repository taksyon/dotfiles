# nix/nixos/roles/base.nix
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
    ../services/ids.nix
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
      # Keys only, once settings.json lists any (user.sshKeys): a machine
      # whose key isn't there can no longer get in, so list each one you
      # log in from. With none listed a password still works, or nothing
      # could log in at all.
      PasswordAuthentication = (settings.user.sshKeys or [ ]) == [ ];
      KbdInteractiveAuthentication = false;
    };
  };
  users.users.${settings.user.name}.openssh.authorizedKeys.keys = settings.user.sshKeys or [ ];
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
