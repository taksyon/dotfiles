# nix/nixos/apps/sunshine.nix
{ ... }:

# Sunshine: streams this machine's games to Moonlight on the others
# (moonlight-qt, home/main-user/packages.nix). It starts with the session.
# Pair a new client at https://localhost:47990 on this machine. Imported by
# the hosts that stream; each sets its encoder in hosts/<host>/sunshine.nix.
{
  services.sunshine = {
    enable = true;
    # With settings here the web UI can't change them; its applications and
    # PINs still work.
    #
    # Hyprland's screencopy. Left to choose, Sunshine also asks the desktop
    # portal for a RemoteDesktop session, which ours doesn't have, and
    # hangs there before it gets to an encoder (2026.914).
    settings.capture = "wlr";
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
