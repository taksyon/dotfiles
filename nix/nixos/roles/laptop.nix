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
  powerManagement.powertop.enable = true;
  # `powertop --auto-tune` turns on USB autosuspend for every device,
  # keyboards included. The Legion's built-in keyboard (ITE 048d:c176) then
  # sleeps after 2s idle and the keypress that wakes it is mangled: Super+W
  # arrives as a bare Super tap, which opens the launcher instead. Keep
  # anything with a HID interface (keyboards, mice, receivers) awake.
  powerManagement.powertop.postStart = ''
    for dev in /sys/bus/usb/devices/*; do
      if grep -qx 03 "$dev"/*:*/bInterfaceClass 2>/dev/null; then
        echo on > "$dev/power/control"
      fi
    done
  '';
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
