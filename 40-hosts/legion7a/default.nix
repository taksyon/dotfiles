{ config, pkgs, ... }:

# Lenovo Legion 7a Gen 11 — AMD Ryzen (Radeon iGPU) + NVIDIA RTX 5070 Laptop
{
  imports = [
    ../common/boot.nix
    ../common/nixos.nix
    ../common/roles/laptop.nix
    ./hardware-configuration.nix
    ./modules.nix
  ];

  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Some games (Star Citizen, newer Proton titles) want a large map count
  boot.kernel.sysctl."vm.max_map_count" = 16777216;

  hardware.enableAllFirmware = true;

  networking.hostName = "legion7a";

  services.tlp.settings = {
    # Legions use the same ideapad_acpi battery conservation mode as the Yoga:
    # 1 = hold the battery at ~80% while on AC, 0 = charge to 100%
    STOP_CHARGE_THRESH_BAT0 = 1;
  };
}
