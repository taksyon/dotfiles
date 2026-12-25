# nix/pkgs/proton-vpn.nix
# Proton VPN's GTK app with three fixes (proton-vpn.patch) for opening it while
# the copy that autostart launched minimized (hyprland/conf/autostart.lua) is
# in the tray.
#
# 1. Opening it again did nothing. Every activation re-applied "start
#    minimized" (from --start-minimized or the app's own setting), so the
#    window was shown and hidden again at once. Now only the first one does.
#
# 2. The second process, which hands over to the running one and quits,
#    segfaulted on the way out: OpenSSL's exit-time cleanup runs while the
#    Rust (tokio) worker threads of the local agent are still using it. It
#    now runs Python's own exit handlers, flushes, and leaves with os._exit,
#    skipping the C-level cleanup. The tray copy quitting gets the same.
#
# 3. Its tray icon vanished whenever the shell restarted. It registered with
#    the StatusNotifierWatcher (crit-shell's) once at startup; it now
#    registers again each time a watcher appears on the bus.
{ proton-vpn }:

proton-vpn.overrideAttrs (old: {
  patches = (old.patches or [ ]) ++ [ ./proton-vpn.patch ];
  # nixpkgs' new metadata check wants pname to match the project's own name
  # (proton-vpn-gtk-app) and fails the build otherwise. It only checks names.
  dontCheckPythonMetadata = true;
})
