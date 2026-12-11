{ config, lib, pkgs, ... }:

{
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = true;

  # Load amdgpu in the initrd so the internal panel (driven by the iGPU in
  # hybrid mode) gets early KMS and Plymouth shows at native resolution
  hardware.amdgpu.initrd.enable = true;

  # Internal OLED (Samsung ATNA60HU02) glitching: bars/blocks in the middle of
  # the screen that vanish as soon as the whole screen redraws (e.g. a web page
  # changing colour). That's the panel self-refresh feature showing a stale
  # frame; Strix Point + OLED is a known-bad combo for it. dcdebugmask bits:
  #   0x10  = disable PSR            (already reported as unsupported here)
  #   0x400 = disable Panel Replay   (what Strix uses on this panel)
  # Costs a little battery. To test whether it's still needed, remove it,
  # rebuild, reboot, and see if the bars come back.
  boot.kernelParams = [ "amdgpu.dcdebugmask=0x410" ];

  # Brightness: the NVIDIA driver also registers a backlight (nvidia_0) that
  # controls nothing here; brightnessctl is wrapped to skip it, see the
  # overlay in 20-modules/nixos/common/nixpkgs.nix.

  # The keyboard RGB is an ITE 8258 USB controller (048d:c176, "Legion
  # Spectrum"). OpenRGB's server (enabled for every host in visual.nix) grabs
  # it at boot; the lights went dark the moment it first started. Leave the
  # keyboard to the firmware (Fn+Space cycles off/low/high). The `openrgb` GUI
  # is still installed if you want to set colours by hand.
  services.hardware.openrgb.enable = lib.mkForce false;
  # ...but keep its udev rules so the GUI can reach the device without root
  services.udev.packages = [ pkgs.openrgb-with-all-plugins ];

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
    nvtopPackages.full # GPU monitor for both AMD and NVIDIA
  ];
}
