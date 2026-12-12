{ pkgs, ... }:

# Internal speakers: ALC287 codec (tweeters) + two CS35L41 amps (woofers).
{
  # Speaker volume: the ALC287's "Speaker" control only drives the tweeters;
  # the woofers hang off the two CS35L41 amps, which tap the signal before
  # that control. With hardware volume, PipeWire moved only "Speaker", so
  # volume keys changed the tweeter/woofer balance (louder = more treble) and
  # the woofers only went quiet on mute. Use software volume instead, so the
  # whole signal is scaled before it splits, and pin "Speaker" at 0 dB.
  # Match by vendor/product ID, not device.name: the name embeds the PCI bus
  # number, which shifts between boots (c3:00.6 -> c2:00.6), and when it
  # missed, PipeWire silently fell back to hardware volume. 0x15e3 is the
  # Ryzen HD Audio Controller; the HDMI audio card has a different ID.
  services.pipewire.wireplumber.extraConfig."51-legion-soft-mixer" = {
    "monitor.alsa.rules" = [
      {
        matches = [ { "device.vendor.id" = "0x1022"; "device.product.id" = "0x15e3"; } ];
        actions.update-props."api.alsa.soft-mixer" = true;
      }
    ];
  };

  # Speaker EQ: without Windows' Dolby tuning the speakers sound thin. A
  # WirePlumber "smart filter" slots this in front of the speaker sink only:
  # the speaker stays the default device (volume keys unchanged), and
  # headphones/Bluetooth bypass it.
  # Curve (net): +9 dB at 100-120 Hz, -2.7 dB around 600 Hz (boxiness),
  # -3 dB at 3.5 kHz (snare crack) and -2.5 dB above 7 kHz (cymbals), which
  # tames the bright tweeters so they sit with the bass. The high-pass keeps
  # the woofers from wasting excursion below what they can reproduce, and the
  # preamp cut (0.35 = -9.1 dB) matches the biggest boost so nothing clips.
  # Tune live: pw-cli s <id of effect_input.speaker_eq> Props \
  #   '{ params = [ "bass:Gain" 8.0 "preamp:Mult" 0.4 ] }'
  services.pipewire.extraConfig.pipewire."60-speaker-eq" = {
    "context.modules" = [
      {
        name = "libpipewire-module-filter-chain";
        args = {
          "node.description" = "Speaker EQ";
          "media.name" = "Speaker EQ";
          "filter.graph" = {
            nodes = [
              { type = "builtin"; name = "preamp"; label = "linear";      control = { Mult = 0.35; }; }
              { type = "builtin"; name = "hp";       label = "bq_highpass"; control = { Freq = 70.0;   Q = 0.707; }; }
              { type = "builtin"; name = "bass";     label = "bq_lowshelf"; control = { Freq = 170.0;  Q = 0.707; Gain = 9.0; }; }
              { type = "builtin"; name = "punch";    label = "bq_peaking";  control = { Freq = 120.0;  Q = 1.2;   Gain = 2.5; }; }
              { type = "builtin"; name = "mid";      label = "bq_peaking";  control = { Freq = 550.0;  Q = 1.0;   Gain = -3.0; }; }
              { type = "builtin"; name = "presence"; label = "bq_peaking";  control = { Freq = 3500.0; Q = 0.9;   Gain = -3.0; }; }
              { type = "builtin"; name = "treble";   label = "bq_highshelf"; control = { Freq = 7000.0; Q = 0.707; Gain = -2.5; }; }
            ];
            links = [
              { output = "preamp:Out";   input = "hp:In"; }
              { output = "hp:Out";       input = "bass:In"; }
              { output = "bass:Out";     input = "punch:In"; }
              { output = "punch:Out";    input = "mid:In"; }
              { output = "mid:Out";      input = "presence:In"; }
              { output = "presence:Out"; input = "treble:In"; }
            ];
          };
          "audio.channels" = 2;
          "audio.position" = [ "FL" "FR" ];
          "capture.props" = {
            "node.name" = "effect_input.speaker_eq";
            "media.class" = "Audio/Sink";
            "filter.smart" = true;
            "filter.smart.name" = "speaker-eq";
            # Every key must match exactly (no regex), so avoid node.name,
            # which embeds the PCI bus number (see the soft-mixer note).
            "filter.smart.target" = {
              "alsa.mixer_name" = "Realtek ALC287";
              "device.profile.name" = "HiFi: Speaker: sink";
            };
          };
          "playback.props" = {
            "node.name" = "effect_output.speaker_eq";
            "node.passive" = true;
          };
        };
      }
    ];
  };

  # Nothing restores ALSA mixer state at boot, and with the soft mixer
  # PipeWire leaves the hardware controls alone. The codec comes up with
  # Master and Headphone muted, so pin every control on the output path
  # ("Master", then "Speaker"/"Headphone" per UCM) at 0 dB and unmuted once
  # the card is up. Speaker/headphone switching is left to the kernel's
  # Auto-Mute Mode. The card is found by its codec, since its index/id depends
  # on probe order.
  systemd.services.legion-speaker-0db = {
    description = "Pin the ALC287 output controls at 0 dB";
    wantedBy = [ "sound.target" ];
    after = [ "sound.target" ];
    serviceConfig.Type = "oneshot";
    path = [ pkgs.alsa-utils pkgs.gnugrep ];
    script = ''
      for c in /proc/asound/card[0-9]*; do
        if grep -qs 'ALC287' "$c"/codec#*; then
          for ctl in Master Speaker Headphone; do
            amixer -q -c "''${c##*card}" sset "$ctl" 100% unmute
          done
        fi
      done
    '';
  };
}
