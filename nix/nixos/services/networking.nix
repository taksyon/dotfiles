# nix/nixos/services/networking.nix
{ config, pkgs, ... }:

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
}
