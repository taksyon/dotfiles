# nix/hosts/legion7a/hardware.nix
{ config, lib, pkgs, ... }:

{
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = true;

  # Load amdgpu in the initrd so the internal panel (driven by the iGPU in
  # hybrid mode) gets early KMS and Plymouth shows at native resolution
  hardware.amdgpu.initrd.enable = true;

  # amdgpu display debug bits (DC_DEBUG_MASK in amd_shared.h):
  # - 0x400 Panel Replay off (0x10 = PSR, which this panel doesn't do
  #   anyway). With it on, the OLED dims for a split second every time it
  #   wakes up to draw a change, e.g. a subtle flicker on each keypress,
  #   visible in the dark. Costs a little battery.
  # - 0x40000 the firmware's custom brightness curve off. With it on
  #   ("Using custom brightness curve" at boot) the backlight took new
  #   values but now and then the panel stopped following them: the keys
  #   and the shell's slider did nothing, and actual_brightness read a
  #   different share of brightness for the same setting (0.47 against
  #   0.78) from one moment to the next. Upstream calls this the curve
  #   applied by two owners (dri-devel, "drm/amd/display: fix brightness
  #   ownership through power module", 2026-09). Without the curve the
  #   steps are plain linear: the low end may look a little brighter.
  #   That was not all of it: with the curve off the panel still stopped
  #   following now and then (2026-12-26). pkgs/brightnessctl.nix notices
  #   and writes the level again.
  boot.kernelParams = [ "amdgpu.dcdebugmask=0x40410" ];

  # Brightness: the NVIDIA driver also registers a backlight (nvidia_0) that
  # controls nothing here; brightnessctl is wrapped to skip it (and to
  # write again when the panel did not follow), see
  # pkgs/brightnessctl.nix.

  # The keyboard RGB is an ITE 8258 USB controller (048d:c176, "Legion
  # Spectrum"): 24 zones side by side, not per key. OpenRGB has no entry for
  # this id, so one is patched in. The keyboard speaks the Legion 5 Gen 10's
  # protocol (firmware effects, brightness, colours kept in the keyboard's own
  # profiles), but needs a pause after every command or it answers with the
  # previous reply. Patched on this host only, so the others keep the cached
  # build. It shows as "Lenovo Legion 7 Gen 11".
  #
  # It is listed a second time as "ITE Device(8258)", through its standard HID
  # LampArray interface: Direct mode only, nothing kept across a reboot.
  nixpkgs.overlays = [
    (final: prev: {
      openrgb = prev.openrgb.overrideAttrs (old: {
        patches = (old.patches or [ ]) ++ [ ./openrgb-legion7-gen11.patch ];
      });
    })
  ];

  # OpenRGB's server (enabled for every host in nixos/desktop/openrgb.nix)
  # grabs the keyboard at boot, and the lights went dark the moment it first
  # started. So no server here: colours set in the `openrgb` GUI are stored
  # in the keyboard and need nothing running (Fn+Space cycles off/low/high).
  services.hardware.openrgb.enable = lib.mkForce false;
  # ...but keep its udev rules so the GUI can reach the keyboard without root
  # (generated from OpenRGB's device list, so the patch adds c176 to them)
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
    nvtop # GPU monitor for both AMD and NVIDIA
    # local LLMs on the RTX 5070; CUDA is unfree, so it is built here, not cached
    (llama-cpp.override { cudaSupport = true; })
  ];
}
