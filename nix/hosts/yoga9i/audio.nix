# nix/hosts/yoga9i/audio.nix
{ ... }:

{
  # The SOF SoundWire card is named "Graphics Card" by UCM, which makes every
  # sink and source read "Graphics Card ...". Give them plain names, and hide
  # HDMI 2 and 3 (the chip always exposes three digital outputs, whether or
  # not a monitor is attached).
  # Match by node.name suffix: the PCI address prefix is stable on this
  # machine, but the profile suffix is what identifies the port.
  services.pipewire.wireplumber.extraConfig."52-yoga-names" = {
    "monitor.alsa.rules" =
      let
        rename = suffix: name: {
          matches = [ { "node.name" = "~alsa_(output|input).*sof_sdw.HiFi__${suffix}"; } ];
          actions.update-props = {
            "node.description" = name;
            "node.nick" = name;
          };
        };
      in
      [
        (rename "Speaker__sink" "Speaker")
        (rename "HDMI1__sink" "HDMI-1 (Stereo)")
        (rename "Mic__source" "Microphone")
        (rename "Headset__source" "AUX")
        {
          matches = [
            { "node.name" = "~alsa_output.*sof_sdw.HiFi__HDMI[23]__sink"; }
          ];
          actions.update-props."node.disabled" = true;
        }
      ];
  };
}
