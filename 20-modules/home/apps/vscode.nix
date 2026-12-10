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
    profiles.default.extensions = with pkgs.vscode-extensions; [
      anthropic.claude-code

    ];
  };

}
