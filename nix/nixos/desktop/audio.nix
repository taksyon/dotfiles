# nix/nixos/desktop/audio.nix
{ config, pkgs, ... }:

{

  services.pulseaudio.enable = false;

  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    audio.enable = true;
    # wireplumber.enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # jack.enable = true;

    # Make a newly connected output/input (USB dongle, Bluetooth) the default
    # as soon as it appears, like PulseAudio's module of the same name. It
    # sets the *configured* default, so when the device goes away WirePlumber
    # falls back to the previous choice from its history (e.g. the speakers).
    # Virtual nodes (the speaker EQ filter) are ignored by default, and the
    # blocklist regex (default "hdmi") keeps monitors that wake up from
    # stealing the output.
    extraConfig.pipewire-pulse."92-switch-on-connect" = {
      "pulse.cmd" = [
        { cmd = "load-module"; args = "module-switch-on-connect"; }
      ];
    };
  };

  environment.systemPackages = with pkgs; [
    # TODO: move this somewhere more user-centric
    strawberry # Music collection organizer
  ];
}
