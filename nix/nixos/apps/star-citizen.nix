# nix/nixos/apps/star-citizen.nix
{ inputs, ... }:

# Star Citizen through nix-citizen's RSI Launcher module. Besides the
# launcher it raises vm.max_map_count / fs.file-max and the nofile limit,
# loads ntsync, and adds lug-helper's joystick udev rules.
# The game installs into ~/Games/rsi-launcher on first launch.
{
  imports = [ inputs.nix-citizen.nixosModules.StarCitizen ];

  # Prebuilt wine/launcher, so a rebuild doesn't compile wine
  nix.settings = {
    substituters = [ "https://nix-citizen.cachix.org" ];
    trusted-public-keys = [ "nix-citizen.cachix.org-1:lPMkWc2X8XD4/7YPEEwXKKBg+SVbYTVrAaLA2wQTKCo=" ];
  };

  # The module unconditionally loads snd-aloop, a virtual ALSA loopback card.
  # It shows up as a dead "Loopback Analog Stereo" sink/source that WirePlumber
  # falls back to when headphones disconnect; the game doesn't need it.
  boot.blacklistedKernelModules = [ "snd_aloop" ];

  programs.rsi-launcher = {
    enable = true;
    # Take wine etc. from nix-citizen's own package set rather than overlaying them
    # onto ours: those builds are on the cache above, ours would compile wine
    includeOverlay = false;
    # Use XWayland: the native wine wayland driver misaligns the mouse cursor in-game
    enforceWaylandDrv = false;
  };
}
