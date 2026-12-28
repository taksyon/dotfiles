# nix/nixos/roles/laptop.nix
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
  # TLP's own stand-in for it: the power-profiles D-Bus API
  # (org.freedesktop.UPower.PowerProfiles), so profile switches in the shell's
  # battery panel reach TLP. Its profiles map onto TLP's settings:
  # performance = *_AC, balanced = *_BAT, power-saver = *_SAV (TLP's
  # defaults: energy policy "power", platform profile "low-power", Intel
  # GPU "power_saving"; anything without a _SAV falls back to _BAT). TLP
  # still picks performance on AC and balanced on battery when the power
  # source changes.
  services.tlp.pd.enable = true;

  # logind
  services.logind = {
    settings = {
      Login = {
        HandlePowerKey = "ignore";
        HandlePowerKeyLongPress = "poweroff";
        # The lid is handled by lid-debounce below, not by logind: logind
        # sleeps on the first "lid closed" event, and legion7a's lid sensor
        # blips closed for ~0.1-0.2 s when nudged with the charger in.
        # On AC too (HandleLidSwitchExternalPower falls back to this).
        HandleLidSwitch = "ignore";
        HandleLidSwitchDocked = "ignore";
        # After boot/resume logind ignores the lid for this long (default
        # 30 s) so docks and external monitors can show up first. At 30 s,
        # closing the lid right after unlocking did nothing: no sleep, no lock.
        HoldoffTimeoutSec = "5s";
      };
    };
  };

  # Lid: suspend-then-hibernate (the idle timeout's action, idle.sleepCommand in the shell's
  # shell.json, and the sleep gesture's) once the lid has stayed
  # closed for 1.5 s, so a sensor blip doesn't put the laptop to sleep, and
  # the hinge sensor, where there is one (yoga9i), doesn't say it is open.
  # Skipped while docked or while a handle-lid-switch inhibitor blocks, as
  # logind would. See lid-debounce.py; `journalctl -u lid-debounce` logs
  # each decision.
  systemd.services.lid-debounce = {
    description = "Suspend when the lid stays closed";
    wantedBy = [ "multi-user.target" ];
    after = [ "systemd-logind.service" ];
    path = [ pkgs.systemd ];
    environment.LID_DEBOUNCE = "1.5";
    serviceConfig = {
      ExecStart = "${pkgs.python3}/bin/python3 -I ${./lid-debounce.py}";
      Restart = "always";
      RestartSec = 2;
    };
  };

  # suspend-then-hibernate: hibernate after 10 min asleep, or sooner if the
  # battery hits 5%. Short on purpose: a closed laptop thrown in a bag should
  # end up fully off, not sitting in s2idle (where a stray wakeup can leave it
  # running hot). A quick close/reopen still resumes from suspend. Unset,
  # systemd waits for 5%, which on s2idle can take days. Resume needs no
  # resume= parameter: systemd-sleep records the swap partition in the
  # HibernateLocation EFI variable and the systemd initrd resumes from it.
  # The swap partition must be at least as large as RAM.
  systemd.sleep.settings.Sleep.HibernateDelaySec = "10min";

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
