# nix/hosts/yoga9i/default.nix
{
  config,
  lib,
  pkgs,
  settings,
  ...
}:

{
  imports = [
    ../../nixos/roles/laptop.nix
    ../../nixos/hardware/fingerprint.nix
    ./hardware-configuration.nix
    ./audio.nix
    ./hardware.nix
    ../../nixos/services/claude-sync.nix
  ];

  # Asleep for 15 min, then hibernate (roles/laptop.nix says 10, and why it
  # is short).
  systemd.sleep.settings.Sleep.HibernateDelaySec = lib.mkForce "15min";

  # change back to testing if sound no workey
  boot.kernelPackages = pkgs.linuxPackages_latest;
  boot.kernelModules = [
    "i2c_hid"
    "i2c_hid_acpi"
    "hid_multitouch"
    "btusb"
  ];

  # Panel Replay off, PSR capped at PSR1. The stutter after idle turned out to be
  # the GPU clock, not PSR/DC states (see INTEL_GPU_* below); if a hitch on the
  # first frame after a static screen ever shows up, try xe.enable_psr=0.
  boot.kernelParams = [
    "xe.enable_panel_replay=0"
    "xe.enable_psr=1"
    # Plymouth ignores simpledrm (the framebuffer GRUB hands over) until its
    # 8 s DeviceTimeout, waiting for xe instead; xe isn't in the initrd and
    # only registers after Plymouth has quit, so the splash never showed.
    # This draws it on GRUB's framebuffer at once, in place over GRUB's
    # background. Black for a moment when xe takes over, then SDDM.
    # (Alternative: boot.initrd.kernelModules = [ "xe" ], a mode switch first.)
    "plymouth.use-simpledrm"
  ];

  # Automatic screen brightness: wluma sets the backlight from the ambient
  # light sensor (the "als" iio device) only, and learns from every change
  # you make by hand (keys, the shell's slider), so it settles on your taste
  # over a few days. It does not look at the screen's contents (capturer
  # "none"): with them, scrolling a page moved the backlight every second. It sets the
  # brightness through logind, as brightnessctl does, so it needs no udev
  # rule. What it has learnt is in ~/.local/share/wluma; delete that to start
  # over. Only this laptop has the sensor.
  home-manager.users.${settings.user.name}.services.wluma = {
    enable = true;
    settings = {
      als.iio = {
        path = "/sys/bus/iio/devices";
        thresholds = {
          "0" = "night";
          "20" = "dark";
          "80" = "dim";
          "250" = "normal";
          "500" = "bright";
          "800" = "outdoors";
        };
      };
      output.backlight = [
        {
          name = "eDP-1";
          path = "/sys/class/backlight/intel_backlight";
          capturer = "none";
        }
      ];
    };
  };

  # The touchpad doesn't wake the laptop: with the lid shut it did (the log
  # of lid-debounce names its IRQ each time), about 4 s after each sleep, for
  # lid-debounce to put it back 10 s later, over and over. The lid, the keys
  # and the power button still wake it. (Any action but remove: the attribute
  # is there once the driver is, at "bind".) A rebuild only restarts udev, so
  # a change here counts from the next boot, or at once with
  # `sudo udevadm trigger -c change --sysname-match=i2c-SYNA2BA6:00`.
  services.udev.extraRules = ''
    ACTION!="remove", SUBSYSTEM=="i2c", KERNEL=="i2c-SYNA2BA6:00", TEST=="power/wakeup", ATTR{power/wakeup}="disabled"
  '';

  hardware.enableAllFirmware = true;

  # the GRUB theme's native size: matches Plymouth pixel for pixel at handoff
  local.grubResolution = "2880x1800";

  # LACT off: with no GPU config of its own, it "reapplies" stock clocks on every
  # DRM event (e.g. Hyprland starting), wiping TLP's INTEL_GPU_* settings below.
  services.lact.enable = false;
  services.tlp.settings = {
    STOP_CHARGE_THRESH_BAT0 = 1;
    # 120Hz stutter fix (Lunar Lake / xe). Input was clean; Hyprland missed frames
    # because the GPU idles near 100MHz while typing and ramps up too slowly when a
    # workspace swipe / animation starts (choppy, then suddenly smooth).
    # - "power_saving" (TLP's battery default) makes the downclocking even harsher
    # - raising the floor to 800MHz removes the ramp; RC6 still idles the GPU fully
    INTEL_GPU_POWER_PROFILE_ON_BAT = "base";
    # TLP only applies MIN when MAX is set too (else: "frequency invalid")
    INTEL_GPU_MIN_FREQ_ON_AC = 800;
    INTEL_GPU_MAX_FREQ_ON_AC = 1950;
    INTEL_GPU_MIN_FREQ_ON_BAT = 800;
    INTEL_GPU_MAX_FREQ_ON_BAT = 1950;
  };

  # force refresh rate back to 120hz after resume from sleep
  #  systemd.services.force-cpu-governor-resume = {
  #   description = "Force CPU governor after resume";
  #   wantedBy = [ "post-resume.target" ];

  #   serviceConfig = {
  #     Type = "oneshot";
  #     ExecStart = "${pkgs.bash}/bin/bash -c 'for g in /sys/devices/system/cpu/cpu*/cpufreq/scaling_governor; do echo schedutil > $g; done'";
  #   };
  # };
}
