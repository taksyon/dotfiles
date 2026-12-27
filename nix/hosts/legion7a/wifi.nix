# nix/hosts/legion7a/wifi.nix
{ lib, ... }:

# Wi-Fi is a Realtek RTL8922AE (rtw89_8922ae). With power saving on it joined
# the network but nothing got through: not even the router answered until
# power saving was turned off (2026-12). So it is off everywhere it can be
# set, at the cost of some battery.
{
  networking.networkmanager.wifi.powersave = false;

  # TLP sets it as well, and roles/laptop.nix has it on when on battery
  services.tlp.settings.WIFI_PWR_ON_BAT = lib.mkForce "off";

  # The driver's own low power mode, and the PCIe link's sleep states
  boot.extraModprobeConfig = ''
    options rtw89_core disable_ps_mode=y
    options rtw89_pci disable_aspm_l1=y disable_aspm_l1ss=y disable_clkreq=y
  '';
}
