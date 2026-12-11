{ config, pkgs, ... }:

{
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = true;

  # Load amdgpu in the initrd so the internal panel (driven by the iGPU in
  # hybrid mode) gets early KMS and Plymouth shows at native resolution
  hardware.amdgpu.initrd.enable = true;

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
      # TODO: check on the Legion with `lspci | grep -E 'VGA|3D'` and convert
      # the hex bus IDs to decimal, e.g. `c4:00.0` -> "PCI:196:0:0"
      nvidiaBusId = "PCI:1:0:0";
      amdgpuBusId = "PCI:6:0:0";
    };
  };

  environment.systemPackages = with pkgs; [
    hyprmon # for configuring external monitors
    nvtopPackages.full # GPU monitor for both AMD and NVIDIA
  ];
}
