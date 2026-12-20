# nix/nixos/services/ids.nix
{
  config,
  lib,
  pkgs,
  settings,
  ...
}:

# Packet-level detector feed for the shell's effluent monitor, and firewall
# logging for its annunciator.
#
# - Suricata in IDS mode (af-packet, nothing dropped) with the ET Open rules,
#   refreshed daily by suricata-update. Alerts only, to
#   /var/log/suricata/eve.json, readable by the "suricata" group (the owner is
#   in it), rotated daily.
# - Refused inbound connections logged by the firewall to the kernel log,
#   prefix "refused connection: " (journalctl -k), one line per refused SYN.
let
  cfg = config.local.ids;
  suricata = config.services.suricata.package;
  logDir = config.services.suricata.settings."default-log-dir";

  # The capture interfaces: the option's, or else every interface holding a
  # default route in any table when the service starts: the physical link
  # (Wi-Fi on the laptops) and, with a VPN up, its tunnel. On the physical
  # link a VPN's traffic is ciphertext no rule can read; on the tunnel it is
  # the plain traffic. Dummies (Proton's kill-switch interface) are skipped.
  defaultIfaces = pkgs.writeShellApplication {
    name = "suricata-default-ifaces";
    runtimeInputs = [
      pkgs.iproute2
      pkgs.gawk
      pkgs.coreutils
    ];
    text = ''
      # every routing table: Proton and wg-quick keep the tunnel's default
      # route in a table of their own
      ip -o route show default table all | awk '{for (i=1;i<NF;i++) if ($i=="dev") print $(i+1)}' |
        sort -u | while read -r d; do
          if [ -e "/sys/class/net/$d/device" ]; then
            echo "$d" # physical: Wi-Fi, ethernet
          elif ip -d -o link show dev "$d" 2>/dev/null | grep -qE ' (wireguard|tun) '; then
            echo "$d" # a VPN tunnel: the decrypted traffic
          fi
        done
    '';
  };

  # What the running Suricata captures on, for the dispatcher to compare.
  capturing = "/run/suricata-capture";

  start = pkgs.writeShellApplication {
    name = "suricata-start";
    runtimeInputs = [
      pkgs.iproute2
      pkgs.gawk
      pkgs.coreutils
    ];
    text = ''
      ifaces=(${lib.escapeShellArgs cfg.interfaces})
      if [ ''${#ifaces[@]} -eq 0 ]; then
        for _ in $(seq 60); do
          mapfile -t ifaces < <(${lib.getExe defaultIfaces})
          [ ''${#ifaces[@]} -gt 0 ] && break
          sleep 5
        done
      fi
      if [ ''${#ifaces[@]} -eq 0 ]; then
        echo "no default-route interface to capture on" >&2
        exit 1
      fi
      # readable by the group, not the world (the module's tmpfiles make it
      # 755 at boot; overriding tmpfiles.rules would need mkForce on the list
      # every module shares)
      chmod 0750 ${logDir}
      # one af-packet entry per interface, each with a fanout group of its
      # own: two interfaces in one group is refused ("failed to set fanout
      # mode"), and the static config can't know the interfaces
      inc=/run/suricata-interfaces.yaml
      {
        echo "%YAML 1.1"
        echo "---"
        echo "af-packet:"
        n=0
        for i in "''${ifaces[@]}"; do
          echo "  - interface: $i"
          echo "    cluster-id: $((99 - n))"
          echo "    threads: ${toString cfg.threads}"
          echo "    cluster-type: cluster_flow"
          echo "    defrag: yes"
          echo "    use-mmap: yes"
          echo "    tpacket-v3: yes"
          echo "    ring-size: 2048"
          n=$((n + 1))
        done
      } > "$inc"
      chmod 0644 "$inc"
      printf '%s\n' "''${ifaces[@]}" | sort -u > ${capturing}
      # read by the shell's network panel (the service's umask is 0027)
      chmod 0644 ${capturing}
      echo "capturing on: ''${ifaces[*]}"
      exec ${suricata}/bin/suricata -c ${config.services.suricata.configFile} --include "$inc" --af-packet
    '';
  };
in
{
  options.local.ids = {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Suricata IDS (ET Open) and firewall refused-connection logging.";
    };
    interfaces = lib.mkOption {
      type = lib.types.listOf lib.types.str;
      default = [ ];
      example = [ "wlp0s20f3" ];
      description = "Interfaces Suricata captures on. Empty: the physical default-route ones at start.";
    };
    threads = lib.mkOption {
      type = lib.types.ints.positive;
      default = 2;
      description = "af-packet capture/detect threads per interface.";
    };
  };

  config = lib.mkIf cfg.enable {
    networking.firewall = {
      logRefusedConnections = true; # SYNs only: "refused connection: "
      logRefusedPackets = false; # every packet floods the journal
      logRefusedUnicastsOnly = true;
    };

    services.suricata = {
      enable = true;
      enabledSources = [ "et/open" ];
      reloadOnRulesetUpdate = true;
      settings = {
        "host-mode" = "sniffer-only";
        # "default" holds the settings; the interfaces come from suricata-start
        af-packet = [
          {
            interface = "default";
            threads = cfg.threads;
            cluster-id = 99;
            cluster-type = "cluster_flow";
            defrag = "yes";
            use-mmap = "yes";
            tpacket-v3 = "yes";
            ring-size = 2048;
          }
        ];
        # pcre2 JIT, no unbounded flow tables: lean on a laptop
        runmode = "workers";
        max-pending-packets = 1024;
        detect.profile = "low";
        # ET Open and Suricata's own rules carry Modbus signatures, and
        # Suricata refuses the whole rule set (its -T check fails, the service
        # never starts) while the Modbus parser is off, which is its default.
        # It only looks at port 502, so it costs nothing here.
        # the stock suricata.yaml's 1 MB per stream; unset it is unlimited
        stream.reassembly.depth = "1mb";
        app-layer.protocols.modbus = {
          enabled = "yes";
          detection-ports.dp = 502;
        };
        outputs = [
          {
            eve-log = {
              enabled = true;
              filetype = "regular";
              filename = "eve.json";
              community-id = true;
              types = [
                {
                  alert = {
                    # the bytes that tripped the rule, to tell a false positive
                    # from the real thing (alerted packets only)
                    payload = "yes";
                    payload-printable = "yes";
                    payload-buffer-size = "4kb";
                    packet = "no";
                    metadata = true;
                  };
                }
              ];
            };
          }
        ];
        logging.outputs = {
          console.enable = true;
          file.enable = false;
          syslog.enable = false;
        };
      };
    };

    # nixpkgs' rule-update timer has no wantedBy, so it never ran on its
    # own: only the boot-time service did
    systemd.timers.suricata-update.wantedBy = [ "timers.target" ];

    # The reload fires (OnSuccess of the rule update) while Suricata is still
    # loading ~54k rules, which takes ~15 s after systemd calls it active
    # (Type=simple). Its command socket isn't there yet, suricatasc fails and
    # the unit stays "failed". Wait for the socket first.
    systemd.services.suricata-blocking-reload.serviceConfig.ExecStartPre =
      "${pkgs.runtimeShell} -c 'for _ in $(seq 120); do [ -S /var/run/suricata/suricata-command.socket ] && exit 0; sleep 1; done; exit 1'";

    systemd.services.suricata.serviceConfig = {
      ExecStart = lib.mkForce "!${lib.getExe start}";
      RestartSec = 30;
      UMask = "0027"; # eve.json 640 suricata:suricata
      Nice = 10;
      CPUWeight = 20;
      IOSchedulingClass = "idle";
    };

    services.logrotate.settings.suricata = {
      files = "${logDir}/*.json";
      frequency = "daily";
      rotate = 7;
      compress = true;
      delaycompress = true;
      missingok = true;
      notifempty = true;
      su = "suricata suricata";
      create = "0640 suricata suricata";
      sharedscripts = true;
      postrotate = "${pkgs.systemd}/bin/systemctl kill -s HUP --kill-whom=main suricata.service || true";
    };

    # Automatic capture follows the network: when NetworkManager brings a
    # connection up or down and the physical default-route interfaces are no
    # longer the ones Suricata captures on (Wi-Fi to ethernet, a dock), restart
    # it, and likewise when a VPN tunnel comes up or goes, so the detector
    # reads the tunnel's plain traffic rather than the link's ciphertext.
    # Losing every interface leaves it on the old one (af-packet
    # just sees nothing) rather than failing; the next up moves it.
    networking.networkmanager.dispatcherScripts = lib.mkIf (cfg.interfaces == [ ]) [
      {
        type = "basic";
        source = pkgs.writeShellScript "suricata-follow-interface" ''
          case "$2" in
            up | down | vpn-up | vpn-down | dhcp4-change | dhcp6-change) ;;
            *) exit 0 ;;
          esac
          now=$(${lib.getExe defaultIfaces})
          [ -n "$now" ] || exit 0
          [ "$now" = "$(cat ${capturing} 2>/dev/null)" ] && exit 0
          echo "suricata: capture interfaces now $(echo $now), restarting"
          ${pkgs.systemd}/bin/systemctl restart --no-block suricata.service
        '';
      }
    ];

    users.users.${settings.user.name}.extraGroups = [
      "suricata" # eve.json
      "systemd-journal" # journalctl -k, for the refused-connection lines
    ];
  };
}
