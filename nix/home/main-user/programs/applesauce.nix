# nix/home/main-user/programs/applesauce.nix
{ pkgs, inputs, ... }:
{
  # Apple Music has no Linux program. applesauce (github:taksyon/applesauce)
  # opens its website in a Firefox window of its own (Firefox brings the DRM;
  # `firefox` is the system's, nixos/desktop/firefox.nix) and runs a core
  # beside it: an MPRIS player with playlists and lyrics, Discord presence,
  # and a local API on 127.0.0.1:10767. The package brings its launcher entry
  # and icon. Its window's class is `applesauce`, which conf/rules.lua sends
  # to the music special workspace (SUPER + M).
  #
  # Settings are state, not built here: ~/.config/applesauce/config.toml.
  # `profile` there names the Firefox profile that holds the sign-in; the one
  # from before applesauce is ~/.local/share/apple-music. Log in once in it.
  home.packages = [
    inputs.applesauce.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
