# nix/nixos/services/i2p.nix
{ lib, settings, ... }:

# I2P router (i2pd, the C++ implementation). Browse .i2p sites with the
# separate `i2p-browser` launcher (home/main-user/programs/i2p-browser.nix),
# NOT Tor Browser: I2P is a different network, and pointing Tor Browser at
# another proxy breaks its anonymity guarantees.
#
# Local endpoints (all bound to 127.0.0.1 only):
#   http://127.0.0.1:7070  router web console (status, tunnels, addressbook)
#   127.0.0.1:4444         HTTP proxy  -> what the browser uses for .i2p
#   127.0.0.1:4447         SOCKS proxy -> for other apps
#
# The router runs only while it is wanted: `i2p-browser` starts it and stops
# it again when the browser is shut (the owner may start and stop this one
# unit without a password, below). It is not up at boot, so its port is not
# answering on every network the machine joins.
#
# A router needs ~5-10 minutes after it starts to integrate into the
# network before .i2p sites load reliably.
let
  # Console login password: generated once, root-only, and read by systemd
  # at service start, so it never lands in the world-readable Nix store.
  # View it with: sudo cat /var/lib/i2pd-secrets/console-password
  consolePassFile = "/var/lib/i2pd-secrets/console-password";

  # Fixed so the firewall can open it; i2pd otherwise picks a random port.
  # Being reachable inbound makes the router faster and more reliable.
  i2pPort = 24567;
in
{
  services.i2pd = {
    enable = true;
    settings = {
      port = i2pPort;
      # Shared bandwidth for routing other peers' traffic. Default is 32KBps,
      # which works but makes tunnels slow to build.
      bandwidth = "256KBps";
      # Password-protect the web console (user "admin").
      http = {
        auth = true;
        user = "admin";
        pass._secret = consolePassFile;
      };
      addressbook.subscriptions = [
        "http://reg.i2p/hosts.txt"
        "http://identiguy.i2p/hosts.txt"
        "http://stats.i2p/cgi-bin/newhosts.txt"
        "http://i2p-projekt.i2p/hosts.txt"
      ];
    };
  };

  systemd.services.i2pd-console-password = {
    description = "Generate i2pd web console password";
    wantedBy = [ "i2pd.service" ];
    before = [ "i2pd.service" ];
    unitConfig.ConditionPathExists = "!${consolePassFile}";
    serviceConfig.Type = "oneshot";
    script = ''
      umask 077
      mkdir -p "$(dirname ${consolePassFile})"
      tr -dc 'A-Za-z0-9' </dev/urandom | head -c 24 > ${consolePassFile}
    '';
  };
  systemd.services.i2pd.requires = [ "i2pd-console-password.service" ];
  # on demand, not at boot
  systemd.services.i2pd.wantedBy = lib.mkForce [ ];
  security.polkit.extraConfig = ''
    polkit.addRule(function(action, subject) {
      if (action.id == "org.freedesktop.systemd1.manage-units"
          && action.lookup("unit") == "i2pd.service"
          && (action.lookup("verb") == "start" || action.lookup("verb") == "stop")
          && subject.user == "${settings.user.name}") {
        return polkit.Result.YES;
      }
    });
  '';

  networking.firewall = {
    allowedTCPPorts = [ i2pPort ];
    allowedUDPPorts = [ i2pPort ];
  };
}
