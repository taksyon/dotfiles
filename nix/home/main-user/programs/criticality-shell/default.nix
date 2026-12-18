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
    # settings left empty: shell.json is linked below so it hot-reloads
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
      # crash, which has no arguments left for the pgrep pattern
      shell=$(LC_ALL=C.UTF-8 "$new/bin/crit-shell" list --all --json 2>/dev/null \
        | ${lib.getExe pkgs.jq} -r 'first(.[] | select(.shell_id == "criticality")) | "\(.pid) \(.config_path)"' || true)
      if [ -n "$shell" ]; then
        pid=''${shell%% *}
        old=$(dirname "''${shell#* }")
      else
        pid=$(${pkgs.procps}/bin/pgrep -u "$(id -u)" -f '[q]uickshell.*/share/criticality-shell' | head -n 1)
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
