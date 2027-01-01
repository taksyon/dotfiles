# nix/pkgs/hypr-kinetic-scroll/default.nix
# hypr-kinetic-scroll (github.com/savonovv/hypr-kinetic-scroll): a Hyprland
# plugin that keeps a touchpad scroll going after the fingers lift, in every
# app window. Built against the `hyprland` it is given, since a plugin only
# loads into that exact Hyprland. Loaded by programs/hyprland/conf/input.lua,
# from the path home/main-user/programs/hyprland writes down.
# A new version: the rev and the hash, and see that the patch still applies.
{
  lib,
  hyprlandPlugins,
  hyprland,
  fetchFromGitHub,
}:

hyprlandPlugins.mkHyprlandPlugin {
  pluginName = "hypr-kinetic-scroll";
  inherit hyprland;
  version = "0.1-unstable-2026-12-21";

  src = fetchFromGitHub {
    owner = "savonovv";
    repo = "hypr-kinetic-scroll";
    rev = "12ad6bf07dee69c6e794ad3aa548d1b0932e646d";
    hash = "sha256-jslk8NadYywa35jgKtu1kcutom3V/kK8+ARtqX86MUY=";
  };

  patches = [
    # Nothing over a layer surface. The plugin goes by the class of the last
    # window the pointer was on, so over criticality-shell's bar and panels
    # it would add its own coast to the one they already have.
    ./layer-surfaces.patch
  ];

  installPhase = ''
    runHook preInstall
    install -Dm755 hypr-kinetic-scroll.so $out/lib/libhypr-kinetic-scroll.so
    runHook postInstall
  '';

  meta = {
    description = "Hyprland plugin: kinetic (inertial) touchpad scrolling in every app";
    homepage = "https://github.com/savonovv/hypr-kinetic-scroll";
    license = lib.licenses.mit;
    platforms = lib.platforms.linux;
  };
}
