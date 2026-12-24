# nix/hosts/legion7a/hardware.nix
{ config, lib, pkgs, ... }:

{
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = true;

  # Load amdgpu in the initrd so the internal panel (driven by the iGPU in
  # hybrid mode) gets early KMS and Plymouth shows at native resolution
  hardware.amdgpu.initrd.enable = true;

  # Panel Replay off (0x400; 0x10 = PSR, which this panel doesn't do anyway).
  # With it on, the OLED dims for a split second every time it wakes up to
  # draw a change, e.g. a subtle flicker on each keypress, visible in the dark.
  # Costs a little battery.
  boot.kernelParams = [ "amdgpu.dcdebugmask=0x410" ];

  # Brightness: the NVIDIA driver also registers a backlight (nvidia_0) that
  # controls nothing here; brightnessctl is wrapped to skip it, see
  # pkgs/brightnessctl.nix.

  # The keyboard RGB is an ITE 8258 USB controller (048d:c176, "Legion
  # Spectrum"). OpenRGB has no entry for this id, but the keyboard also speaks
  # the standard HID LampArray protocol, which OpenRGB drives per key as "HID
  # LampArray Device" (modes: Direct, and Autonomous = back to the firmware).
  #
  # OpenRGB's server (enabled for every host in nixos/desktop/openrgb.nix)
  # grabs it at boot, and the lights went dark the moment it first started
  # (probably Direct mode with every key black). So no server here; the firmware keeps
  # the keyboard (Fn+Space cycles off/low/high) until the `openrgb` GUI is
  # opened to set colours by hand.
  services.hardware.openrgb.enable = lib.mkForce false;
  services.udev.packages = [
    # ...but keep its udev rules (i2c and the like)
    pkgs.openrgb-with-all-plugins
    # Those rules go by USB id and don't list c176, so the GUI couldn't open
    # the keyboard without root. Named 60- because uaccess has to be tagged
    # before 73-seat-late.rules (services.udev.extraRules lands at 99-).
    (pkgs.writeTextDir "lib/udev/rules.d/60-legion7a-keyboard-rgb.rules" ''
      SUBSYSTEMS=="usb|hidraw", ATTRS{idVendor}=="048d", ATTRS{idProduct}=="c176", TAG+="uaccess"
    '')
  ];

  # amdgpu drives the desktop; nvidia is loaded for PRIME render offload
  services.xserver.videoDrivers = [
    "amdgpu"
    "nvidia"
  ];

  hardware.nvidia = {
    modesetting.enable = true;

    # Save VRAM across suspend (avoids corruption after resume)
    powerManagement.enable = true;
    # Power the dGPU down when nothing is using it (needs offload mode)
    powerManagement.finegrained = true;

    # Blackwell (RTX 50xx) is only supported by the open kernel module
    open = true;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.latest;

    prime = {
      offload = {
        enable = true;
        # Adds `nvidia-offload <cmd>` to run a program on the RTX 5070
        # (Steam: `nvidia-offload %command%` in launch options)
        enableOffloadCmd = true;
      };
      # From `lspci`, hex bus -> decimal:
      #   c2:00.0 NVIDIA GB206M (RTX 5070)  -> PCI:194:0:0
      #   c3:00.0 AMD Strix (Radeon 880M)   -> PCI:195:0:0
      nvidiaBusId = "PCI:194:0:0";
      amdgpuBusId = "PCI:195:0:0";
    };
  };

  environment.systemPackages = with pkgs; [
    hyprmon # for configuring external monitors
    nvtop # GPU monitor for both AMD and NVIDIA
  ];
}
