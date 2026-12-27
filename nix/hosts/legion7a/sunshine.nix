# nix/hosts/legion7a/sunshine.nix
{ ... }:

# Sunshine: streams this laptop's games to Moonlight on the others
# (moonlight-qt, home/main-user/packages.nix). It starts with the session.
# Pair a new client at https://localhost:47990 on this machine.
{
  services.sunshine = {
    enable = true;
    # With settings here the web UI can't change them; its applications and
    # PINs still work.
    settings = {
      # Hyprland's screencopy. Left to choose, Sunshine also asks the desktop
      # portal for a RemoteDesktop session, which ours doesn't have, and
      # hangs there before it gets to an encoder (2026.914).
      capture = "wlr";
      # Encode on the AMD iGPU, which drives the panel, so the frames stay on
      # one GPU and the RTX 5070 is left to the game (or asleep). The bus id
      # is amdgpuBusId's in hardware.nix, in hex.
      encoder = "vaapi";
      adapter_name = "/dev/dri/by-path/pci-0000:c3:00.0-render";
    };
  };

  # Reachable over the tailnet only, like SSH (nixos/services/networking.nix),
  # so not on a cafe's Wi-Fi. The web UI's port (47990) stays closed.
  networking.firewall.interfaces.tailscale0 = {
    allowedTCPPorts = [
      47984 # HTTPS
      47989 # HTTP
      48010 # RTSP
    ];
    allowedUDPPorts = [
      47998 # video
      47999 # control
      48000 # audio
    ];
  };
}
