# nix/home/main-user/programs/zen-browser.nix
{ pkgs, inputs, ... }:

# Zen Browser (a Firefox fork), from the community flake, as nixpkgs has no
# package for it. `default` is the release channel ("beta" upstream, the
# only stable one); `twilight` is the nightly. It keeps its own profile in
# ~/.zen, apart from Firefox's, and nothing here manages that: settings,
# add-ons and the theme are set up in the browser.
{
  home.packages = [
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
