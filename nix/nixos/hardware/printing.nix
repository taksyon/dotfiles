# nix/nixos/hardware/printing.nix
{ pkgs, settings, ... }:

{
  # CUPS. Most network printers from the last ~10 years speak IPP Everywhere /
  # AirPrint and need no driver: cups-browsed picks them up via mDNS automatically.
  services.printing = {
    enable = true;
    # fallback drivers for printers that aren't driverless
    drivers = with pkgs; [
      cups-filters
      gutenprint # Canon, Epson, and many others
      hplip # HP
      brlaser # Brother laser
    ];
  };

  # mDNS discovery of network printers (and .local hostname resolution).
  # openFirewall opens UDP 5353 so replies from printers get through.
  services.avahi = {
    enable = true;
    nssmdns4 = true;
    openFirewall = true;
  };

  # mDNS only on networks marked as trusted. On any other (a cafe, a
  # campus) the daemon is stopped, so the machine neither announces its name
  # nor answers. A network is trusted when its NetworkManager profile has
  # connection.zone set to "trusted" (the shell's network settings, the
  # CONNECTION tab; or `nmcli connection modify <name> connection.zone
  # trusted`): the mark is kept on the machine, not in this repo.
  networking.networkmanager.dispatcherScripts = [
    {
      type = "basic";
      source = pkgs.writeShellScript "mdns-on-trusted-networks" ''
        case "$2" in
          up | down | vpn-up | vpn-down | connectivity-change) ;;
          *) exit 0 ;;
        esac
        nmcli=${pkgs.networkmanager}/bin/nmcli
        systemctl=${pkgs.systemd}/bin/systemctl
        trusted=no
        for uuid in $($nmcli -t -f UUID connection show --active); do
          if [ "$($nmcli -g connection.zone connection show uuid "$uuid")" = trusted ]; then
            trusted=yes
          fi
        done
        if [ "$trusted" = yes ]; then
          $systemctl start --no-block avahi-daemon.socket avahi-daemon.service
        else
          $systemctl stop --no-block avahi-daemon.socket avahi-daemon.service
        fi
      '';
    }
  ];

  # GUI for adding/managing printers (no GNOME/KDE settings app on Hyprland)
  programs.system-config-printer.enable = true;

  # lets you add/modify printers without sudo
  users.users.${settings.user.name}.extraGroups = [ "lpadmin" ];
}
