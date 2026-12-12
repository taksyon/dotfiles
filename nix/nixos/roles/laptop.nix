{ pkgs, ... }:

{
  imports = [
    ../apps/virtualisation.nix
    ../hardware/printing.nix
    ./graphical.nix
  ];

  hardware.bluetooth.powerOnBoot = true;

  # ntopng is installed but off at boot to save battery; toggle with `netmon on|off`
  local.netmon.autostart = false;

  powerManagement.enable = true;
  # No `powertop --auto-tune` at boot: it turns on USB autosuspend for every
  # device, keyboards and mice included, overriding TLP (which keeps HID
  # devices awake). Asleep, the Legion's built-in keyboard (ITE 048d:c176)
  # mangled the keypress that woke it (Super+W arrived as a bare Super tap,
  # opening the launcher) and mouse receivers lagged. TLP does the power
  # tuning; powertop stays installed (below) for reading power use.
  # Known issue left: the PRO X 2 DEX's high-speed receiver (046d:c54d),
  # kept awake, stalls the keyboard when the mouse goes quiet — likely its
  # 8 kHz polling; lower its report rate in Solaar.
  powerManagement.powertop.enable = false;
  services.power-profiles-daemon.enable = false; # conflicts with TLP

  # logind
  services.logind = {
    settings = {
      Login = {
        HandlePowerKey = "ignore";
        HandlePowerKeyLongPress = "poweroff";
        HandleLidSwitch = "suspend";
        HandleLidSwitchDocked = "ignore";
      };
    };
  };

  # Power management
  services.tlp.enable = true;
  services.tlp.settings = {
    CPU_SCALING_GOVERNOR_ON_BAT = "powersave";
    CPU_SCALING_GOVERNOR_ON_AC = "performance";
    WIFI_PWR_ON_BAT = "on";
    WIFI_PWR_ON_AC = "off";
    # START_CHARGE_THRESH_BAT0 = 0;
    # STOP_CHARGE_THRESH_BAT0 = 80; # vendor specific. see sudo tlp-stat -b
  };

  # generic laptop tools
  environment.systemPackages = with pkgs; [
    powertop
    acpi
  ];

}
