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
  # arrives as a bare Super tap, which opens the launcher instead. Keep just
  # that keyboard awake. Not every HID device: with the Logitech Lightspeed
  # receiver (046d:c54d) forced awake too, the ITE keyboard's reports stall
  # in the USB controller until the mouse sends something (keys stick and
  # repeat, SDDM takes no input unless the mouse is moving).
  powerManagement.powertop.postStart = ''
    for dev in /sys/bus/usb/devices/*; do
      if [ "$(cat "$dev/idVendor" 2>/dev/null):$(cat "$dev/idProduct" 2>/dev/null)" = 048d:c176 ]; then
        echo on > "$dev/power/control"
      fi
    done
  '';
  # powertop only runs at boot, and a USB device plugged in later stays
  # awake (power/control=on) by default. Let the Logitech receiver sleep
  # when it's hot-plugged too, or the stall above comes back.
  services.udev.extraRules = ''
    ACTION=="add", SUBSYSTEM=="usb", ATTR{idVendor}=="046d", ATTR{idProduct}=="c54d", TEST=="power/control", ATTR{power/control}="auto"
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
