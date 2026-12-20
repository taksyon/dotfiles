# nix/nixos/apps/vr.nix
{ pkgs, ... }:

{
  programs.alvr = {
    enable = true;
    openFirewall = true;
    # ALVR builds its own patched ffmpeg 6.0, which doesn't compile against
    # svt-av1 4.x (nixpkgs 2026-12). ALVR encodes on the GPU (VAAPI/NVENC),
    # so the svt-av1 software encoder isn't used: build without it.
    package = pkgs.alvr.override {
      ffmpeg-alvr = pkgs.alvr.ffmpeg-alvr.override {
        ffmpeg_6 = pkgs.ffmpeg_6.override { withSvtav1 = false; };
      };
    };
  };

  services.monado = {
    enable = true;
    defaultRuntime = true; # Register as default OpenXR runtime
  };
  systemd.user.services.monado.environment = {
    STEAMVR_LH_ENABLE = "1";
    XRT_COMPOSITOR_COMPUTE = "1";
  };

  environment.systemPackages = with pkgs; [
    opencomposite
    xrizer
  ];
}
