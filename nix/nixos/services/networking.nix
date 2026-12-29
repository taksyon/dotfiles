# nix/nixos/services/networking.nix
{ lib, pkgs, ... }:

{
  networking.networkmanager.enable = true;
  # A made-up MAC address on Wi-Fi, the same one each time for a given
  # network and a different one for every other: a network can't follow the
  # card from place to place. A profile can still say otherwise (its
  # cloned-mac-address: "permanent" for a router that knows the real one).
  networking.networkmanager.wifi.macAddress = "stable";
  # OpenVPN profiles (an .ovpn imported from the shell's Network settings or
  # nmcli); WireGuard needs no plugin
  networking.networkmanager.plugins = [ pkgs.networkmanager-openvpn ];

  networking.useDHCP = false;

  networking.firewall = {
    enable = true;
    allowedTCPPorts = [ ];
    allowedUDPPorts = [ ];
    # SSH is only reachable over the tailnet, not the LAN/internet
    interfaces.tailscale0.allowedTCPPorts = [ 22 ];
  };

  services.tailscale.enable = true; # VPN
  # tailscaled waits for the network, and as part of multi-user.target it made
  # the login wait too: uwsm holds the desktop back until graphical.target is
  # reached. A timer starts it at the same moment, with nothing waiting on it.
  systemd.services.tailscaled.wantedBy = lib.mkForce [ ];
  systemd.timers.tailscaled = {
    description = "Start Tailscale at boot without holding up the login";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnBootSec = "1s";
      AccuracySec = "1s";
    };
  };
}
