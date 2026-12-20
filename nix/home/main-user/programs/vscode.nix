# nix/home/main-user/programs/vscode.nix
{ pkgs, ... }:
{
  programs.vscode = {
    enable = true;
    # Run under XWayland: Chromium's Wayland backend always turns the end of a
    # touchpad scroll into a momentum fling (no flag to disable it), so the
    # brief 2-finger scroll before a 3/4-finger gesture is recognised sent the
    # editor flying. The X11 backend has no touchpad fling. Appended after the
    # wrapper's NIXOS_OZONE_WL flags, and an explicit --ozone-platform beats
    # the --ozone-platform-hint=auto those add. Stays sharp thanks to
    # xwayland.force_zero_scaling + Xft.dpi in hypr-user.lua.
    package = pkgs.vscode.override { commandLineArgs = "--ozone-platform=x11"; };

    # No extensions or settings here on purpose: each user installs their own
    # and carries them between machines with VS Code's Settings Sync.
    # Declaring extensions also had a cost: whenever the list or a version
    # changed, home-manager regenerated extensions.json, and an open VS Code
    # took that as every extension being uninstalled and re-enabled them all.
    # Marketplace extensions with bundled binaries (rust-analyzer, cpptools,
    # ...) run thanks to nix-ld (nixos/roles/base.nix). For the Qt QML
    # extension, point qt-qml.qmlls.customExePath at
    # /etc/profiles/per-user/<user>/bin/qmlls (qml-tools, packages.nix).
  };
}
