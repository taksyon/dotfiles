{
  config,
  lib,
  pkgs,
  ...
}:

# Lenovo Legion 7a Gen 11 — AMD Ryzen (Radeon iGPU) + NVIDIA RTX 5070 Laptop
{
  imports = [
    ../../nixos/roles/laptop.nix
    ./hardware-configuration.nix
    ./hardware.nix
    ../../nixos/hardware/bigscreen-beyond
    ./audio.nix
    ../../nixos/hardware/face.nix
    ../../nixos/apps/star-citizen.nix
  ];

  boot.kernelPackages = pkgs.linuxPackages_latest;

  # The Beyond brings in apps/vr.nix for Monado; its ALVR (a Quest over
  # Wi-Fi) isn't wanted on a laptop, nor the ports it opens.
  programs.alvr.enable = lib.mkForce false;

  # Render on the RTX 5070; the iGPU drives the desktop (PRIME offload, see hardware.nix).
  # star-citizen.nix also sets the large vm.max_map_count SC and newer Proton titles want.
  programs.rsi-launcher.launchCommand = "nvidia-offload %command%";

  # XWayland apps aren't scaled by Hyprland here (force_zero_scaling), and wine
  # ignores Xft.dpi: it reads its own DPI from the prefix, 96 by default, so the
  # launcher came out at 1/1.6 size. 154 = 96 * the panel's 1.6 scale, the same
  # value as xftDpi in programs/hyprland/monitors/legion7a.lua. Raise it for bigger text.
  programs.rsi-launcher.preCommands = ''
    wine reg add 'HKCU\Control Panel\Desktop' /v LogPixels /t REG_DWORD /d 154 /f
  '';

  hardware.enableAllFirmware = true;

  services.tlp.settings = {
    # Legions use the same ideapad_acpi battery conservation mode as the Yoga:
    # 1 = hold the battery at ~80% while on AC, 0 = charge to 100%
    STOP_CHARGE_THRESH_BAT0 = 1;
  };

  # the panel's native size: GRUB hands off to Plymouth in place
  local.grubResolution = "2560x1600";
}
