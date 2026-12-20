# nix/nixos/system/boot.nix
{ config, lib, pkgs, ... }:

let
  grubTheme =
    (pkgs.criticality-boot-theme.override {
      grubResolution = config.local.grubResolution;
    }).grub;
in
{
  # GRUB's Criticality theme uses absolute pixel positions, so it comes
  # pre-built per resolution; each host picks the one that suits its screen.
  # GRUB runs in that video mode too (falling back to the firmware's preferred
  # mode if it isn't offered, where the layout would be off).
  options.local.grubResolution = lib.mkOption {
    type = lib.types.enum [
      "1920x1080"
      "1920x1200"
      "2560x1600"
      "2880x1800"
    ];
    default = "1920x1080";
    description = "Resolution of the Criticality GRUB theme and GRUB's video mode.";
  };

  config.boot = {
    kernel.sysctl."kernel.sysrq" = 176; # enables magic REISUB clutch

    loader = {
      grub = {
        enable = true;
        efiSupport = true;
        device = "nodev"; # UEFI: install to the ESP, not an MBR
        configurationLimit = 10;
        useOSProber = true; # picks up Windows / other OSes if present
        memtest86.enable = true; # adds a memtest86+ entry to the boot menu

        # Criticality: the Plymouth splash with the reactor cold, so the
        # boot menu hands off to Plymouth in place (pkgs/criticality-boot-theme)
        theme = grubTheme;
        # The console's background too: booting an entry drops into GRUB's
        # console, which the theme spans across the whole screen with no box,
        # so this shows the same cold screen there instead of a black box.
        splashImage = "${grubTheme}/background.png";
        # Leave grub.font unset: NixOS only applies these two while it's the
        # default, and loads the theme's own .pf2 fonts by itself.
        gfxmodeEfi = "${config.local.grubResolution},auto";
        # carry GRUB's video mode into the kernel, so there's no flash or mode
        # switch before Plymouth
        gfxpayloadEfi = "keep";
      };
      efi.canTouchEfiVariables = true;
      timeout = 5;
    };
  };
}
