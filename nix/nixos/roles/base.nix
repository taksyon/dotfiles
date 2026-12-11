{
  config,
  pkgs,
  options,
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

  time.timeZone = "America/New_York";

  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "C.UTF-8"; # 24-hour clock (keeps month-first dates, unlike en_GB)
  };

  console.keyMap = "us";

  services.openssh = {
    enable = true;
    openFirewall = false; # opened on tailscale0 only, see networking.nix
    settings = {
      PermitRootLogin = "no";
      # TODO: set to false once each machine's key is in
      # users.users.dylan.openssh.authorizedKeys.keys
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

  system.stateVersion = "25.11";
}
