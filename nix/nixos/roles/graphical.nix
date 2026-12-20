# nix/nixos/roles/graphical.nix
{ pkgs, ... }:

# Shared by every machine with a screen (desktop + laptop roles).
{
  imports = [
    ../desktop/hyprland.nix
    ../desktop/greeter-monitors.nix
    ../desktop/thunar.nix
    ../desktop/openrgb.nix
    ../desktop/firefox.nix
    ../desktop/audio.nix
    ../desktop/keyring.nix
    ../hardware/logitech.nix
    ../hardware/copilot-key.nix
  ];

  # enable graphics
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
    extraPackages = with pkgs; [
      /*
        Video Acceleration API (Intel-originated)
        ↑↓
        Video Decode and Presentation API for Unix (NVIDIA-originated)
      */
      libva-vdpau-driver # VA-API → VDPAU translation
      libvdpau-va-gl # VDPAU → VA-API translation via OpenGL
    ];
  };

  hardware.bluetooth.enable = true;
  services.blueman.enable = true;

  # boot loading screen
  boot.plymouth = {
    enable = true;
    # Criticality: our own theme (pkgs/criticality-boot-theme, a submodule)
    theme = "criticality";
    themePackages = [ pkgs.criticality-boot-theme.plymouth ];
    # for the LUKS prompt and boot messages; the theme's own text is baked
    # into its PNGs
    font = "${pkgs.hack-font}/share/fonts/truetype/Hack-Regular.ttf";
  };

  # Quiet boot, so kernel/udev/initrd text isn't drawn over the splash
  # (the initrd is systemd-based, which "quiet" also silences).
  # Errors still show (log level 3 = errors and worse); to see a whole boot
  # log, press Esc on the splash or remove "quiet" at the GRUB menu (e).
  boot.consoleLogLevel = 3;
  boot.kernelParams = [
    "quiet"
    "rd.udev.log_level=3"
    "udev.log_priority=3"
  ];
}
