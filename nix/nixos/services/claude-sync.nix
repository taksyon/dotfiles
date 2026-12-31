# nix/nixos/services/claude-sync.nix
{
  config,
  lib,
  settings,
  ...
}:

# Claude Code's conversations (~/.claude/projects) kept the same on every
# host that imports this, by Syncthing over Tailscale, so `claude --resume`
# finds a conversation on any of them. Work on a conversation on one
# machine at a time: if both write the same file before they sync, Syncthing
# keeps one and renames the other to <name>.sync-conflict-<date>-<device>.
#
# The shift log's work orders go the same way, in a folder of their own
# (`shiftlog-orders` below; the shell's shiftlog.syncFolder in shell.json
# names the same path). There each host writes only its own file,
# shiftlog-<host>.json, and the shell merges them: several hosts may change
# the log at once. The orders' pictures are WebP files in its shots/, each
# put there once, by one host, under a name no other uses.
#
# Only the tailnet can reach it: Syncthing listens on TCP 22000, which the
# firewall opens on tailscale0 alone (like SSH, networking.nix), and talks
# to the peers by their MagicDNS names. No discovery servers, relays, LAN
# broadcasts or usage reports. The web GUI stays on 127.0.0.1:8384.
#
# ~/Shared goes the same way (`shared` below): a folder for the user's own
# files.
#
# Adding a host: start Syncthing there once (rebuild with this imported, or
# run `syncthing generate --home ~/.local/state/syncthing` from the pinned
# package), read its device ID, add it to `peers` and rebuild every host.
let
  home = "/home/${settings.user.name}";
  host = config.networking.hostName;

  # Each host's Syncthing device ID: a hash of the certificate in
  # ~/.local/state/syncthing, not a secret (it lets nothing in by itself).
  # null: not known yet, left out until it is.
  peers = {
    legion7a = "IYFZQML-JQDQNP3-AJ5T4TV-ZQXYH55-PTK365Z-BYZ7TK2-S3YCJ4F-VUUOOAC";
    yoga9i = "4UWJZ7L-EHV45C5-3JMCRL4-PBQRWLX-CGA7SK5-QVOLGL4-GH7LUTT-Y2NIQQL";
    vengeance = "XAPVHJF-YHBB7QH-2MGCDWE-S4BWLZI-5XIHBAJ-2ONS46O-JL44JKW-N7IMKQA";
  };

  others = lib.filterAttrs (name: id: name != host && id != null) peers;

  # Claude Code names a project's folder after its path (programs/claude.nix):
  # the dotfiles project's memory there is a Home Manager link into the
  # checkout, which git carries, so Syncthing leaves it alone.
  dotfilesProject = lib.stringAsChars (
    c: if builtins.match "[A-Za-z0-9]" c != null then c else "-"
  ) "${home}/${settings.dotfiles}";
in
{
  assertions = [
    {
      assertion = peers ? ${host};
      message = "claude-sync.nix: add ${host} to `peers`";
    }
  ];

  networking.firewall.interfaces.tailscale0.allowedTCPPorts = [ 22000 ];

  home-manager.users.${settings.user.name}.services.syncthing = {
    enable = true;
    settings = {
      options = {
        listenAddresses = [ "tcp://:22000" ];
        globalAnnounceEnabled = false;
        localAnnounceEnabled = false;
        relaysEnabled = false;
        natEnabled = false;
        urAccepted = -1;
        crashReportingEnabled = false;
      };

      devices = lib.mapAttrs (name: id: {
        inherit id;
        addresses = [ "tcp://${name}:22000" ];
      }) others;

      folders.claude-projects = {
        path = "${home}/.claude/projects";
        label = "Claude projects";
        devices = lib.attrNames others;
        ignorePatterns = [ "/${dotfilesProject}/memory" ];
        # What another machine replaced or deleted here, last copy of each
        # file, kept 14 days outside the folder (inside it Claude Code would
        # see .stversions as a project).
        versioning = {
          type = "trashcan";
          fsPath = "${home}/.local/state/syncthing/versions/claude-projects";
          params.cleanoutDays = "14";
        };
      };

      folders.shiftlog-orders = {
        path = "${home}/.local/state/criticality/shiftlog-sync";
        label = "Shift log work orders";
        devices = lib.attrNames others;
        # The shell's half-written files, an order set's and a picture's,
        # renamed into place when they are whole (services/shiftlog-folder.sh,
        # plugin/src/shotstore.cpp).
        ignorePatterns = [ "(?d)/.shiftlog-sync.*" ];
        # Small files, whole each time: no need for the usual 10 s wait for
        # more changes.
        fsWatcherDelayS = 1;
        # A picture deleted on one host goes from them all: what another
        # host took away here is kept 90 days, outside the folder. (Of the
        # order files, which are replaced all day, the last copy of each.)
        versioning = {
          type = "trashcan";
          fsPath = "${home}/.local/state/syncthing/versions/shiftlog-orders";
          params.cleanoutDays = "90";
        };
      };

      # ~/Shared: the user's own files, the same on every host. Syncthing
      # makes the directory on a host that has none.
      folders.shared = {
        path = "${home}/Shared";
        label = "Shared";
        devices = lib.attrNames others;
        # What another machine replaced or deleted here, last copy of each
        # file, kept 30 days outside the folder. Not a backup: a deletion
        # still reaches every host.
        versioning = {
          type = "trashcan";
          fsPath = "${home}/.local/state/syncthing/versions/shared";
          params.cleanoutDays = "30";
        };
      };
    };
  };
}
