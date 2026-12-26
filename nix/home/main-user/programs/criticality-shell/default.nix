# nix/home/main-user/programs/criticality-shell/default.nix
{
  liveSource,
  config,
  lib,
  pkgs,
  ...
}:
let
  # The owner's link into the checkout (edits apply live, no rebuild);
  # anyone else's copy (liveSource in home/main-user/default.nix).
  live = liveSource;
in
{
  # The shell's own Home Manager module (pkgs/criticality-shell/nix). It wants
  # its flake's `self` only for the default package, which is set below from
  # our overlay instead.
  imports = [
    (import ../../../../pkgs/criticality-shell/nix/hm-module.nix {
      packages = throw "criticality-shell: set programs.criticality-shell.package";
    })
  ];

  # The desktop shell. Hyprland starts it (criticality.lua's setup, called
  # from programs/hyprland/conf/keybinds.lua, which also binds its keys);
  # README in pkgs/criticality-shell.
  programs.criticality-shell = {
    enable = true;
    package = pkgs.criticality-shell;
    systemd.enable = false;
    # ~/.config/hypr/criticality.lua, for that require("criticality")
    hyprland.enable = true;
    # the SCRAM window close (a Hyprland plugin, built against our patched
    # Hyprland from the same pkgs); shell.json's closeEffect drives it
    hyprland.plugin.enable = true;
    # recording one window: the portal takes the window picked in the
    # shell's switcher instead of asking again (writes hypr/xdph.conf)
    hyprland.sharePicker.enable = true;
    # settings left empty: shell.json is linked below so it hot-reloads
  };

  # The assistant's dictation: whisper.cpp's base English model, where
  # shell.json's assistant.dictation looks for it (whisper-cli itself comes
  # with the shell package).
  home.file.".local/share/whisper/ggml-base.en.bin".source = pkgs.fetchurl {
    url = "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-base.en.bin";
    hash = "sha256-oDd5yG3zMjB19eeWyyzlAp8A7Ihp7uP9+4l6/jbG0AI=";
  };

  # The effluent monitor's blocklist (netmon.blocklist in shell.json):
  # FireHOL's level 1 set, known-bad addresses from several feeds merged,
  # fetched once a day (and at login if a day was missed). A download that
  # fails or comes back short leaves the last good copy; the shell watches
  # the file and reads a new one as it lands.
  systemd.user.services.firehol-blocklist = {
    Unit.Description = "Fetch the FireHOL level 1 blocklist for the effluent monitor";
    Service = {
      Type = "oneshot";
      ExecStart = toString (
        pkgs.writeShellScript "firehol-blocklist" ''
          set -eu
          dir="''${XDG_DATA_HOME:-$HOME/.local/share}/criticality"
          mkdir -p "$dir"
          tmp=$(mktemp "$dir/.firehol.XXXXXX")
          trap 'rm -f "$tmp"' EXIT
          ${lib.getExe pkgs.curl} -fsSL --max-time 120 --retry 3 -o "$tmp" \
            https://raw.githubusercontent.com/firehol/blocklist-ipsets/master/firehol_level1.netset
          # a real list has thousands of ranges; an error page has none
          [ "$(grep -c '^[0-9]' "$tmp")" -ge 1000 ] || { echo "short list, kept the old one" >&2; exit 1; }
          chmod 644 "$tmp"
          mv -f "$tmp" "$dir/firehol_level1.netset"
        ''
      );
    };
  };
  systemd.user.timers.firehol-blocklist = {
    Unit.Description = "Daily FireHOL blocklist refresh";
    Timer = {
      OnCalendar = "daily";
      RandomizedDelaySec = "1h";
      Persistent = true;
    };
    Install.WantedBy = [ "timers.target" ];
  };

  # A rebuild that changes the shell restarts the one on screen, so the new
  # build shows without Ctrl+Super+Alt+R. Activation runs outside the session
  # (home-manager-<user>.service), so the restart is handed to Hyprland, which
  # starts the shell as it does at login; nothing happens at boot, on a
  # console, or when the shell on screen is already this build. The
  # package's crit-shell-restart keeps the old shell's picture on screen
  # until the new one is drawn, and raises a toast when it is. A locked
  # screen is locked again once the new shell is up (as restoreLock does).
  home.activation.restartCriticalityShell = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    (
      new=${config.programs.criticality-shell.package}
      export XDG_RUNTIME_DIR="''${XDG_RUNTIME_DIR:-/run/user/$(id -u)}"
      hyprctl=/run/current-system/sw/bin/hyprctl
      # Quickshell's list by shell ID finds a shell it relaunched after a
      # crash, which has no arguments left for the pgrep pattern (whose end
      # leaves out the shell's apps, .../criticality-shell/apps/NAME)
      shell=$(LC_ALL=C.UTF-8 "$new/bin/crit-shell" list --all --json 2>/dev/null \
        | ${lib.getExe pkgs.jq} -r 'first(.[] | select(.shell_id == "criticality")) | "\(.pid) \(.config_path)"' || true)
      if [ -n "$shell" ]; then
        pid=''${shell%% *}
        old=$(dirname "''${shell#* }")
      else
        pid=$(${pkgs.procps}/bin/pgrep -u "$(id -u)" -f '[q]uickshell.*/share/criticality-shell( |$)' | head -n 1)
        [ -z "$pid" ] || old=$(tr '\0' '\n' < "/proc/$pid/cmdline" | grep -m 1 '/share/criticality-shell$' || true)
      fi
      [ -n "$pid" ] && [ -x "$hyprctl" ] || exit 0
      [ -n "$old" ] && [ "$old" != "$new/share/criticality-shell" ] || exit 0

      relock=
      if [ "$("/proc/$pid/exe" ipc -p "$old" call lock isLocked 2>/dev/null)" = true ]; then
        relock="; sleep 2; $new/bin/crit-shell ipc call lock lock"
      fi
      for sock in "$XDG_RUNTIME_DIR"/hypr/*/.socket.sock; do
        [ -S "$sock" ] || continue
        sig=$(basename "$(dirname "$sock")")
        if run "$hyprctl" -i "$sig" eval "hl.exec_cmd([==[$new/bin/crit-shell-restart $new/bin/crit-shell -d$relock]==])" >/dev/null; then
          verboseEcho "criticality-shell: restarted on $sig"
          break
        fi
      done
    ) || true
  '';

  # Every key optional; defaults in pkgs/criticality-shell/README.md
  xdg.configFile."criticality/shell.json".source = live ./shell.json;
}
