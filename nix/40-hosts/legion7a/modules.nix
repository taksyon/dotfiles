{ config, lib, pkgs, ... }:

{
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = true;

  # Load amdgpu in the initrd so the internal panel (driven by the iGPU in
  # hybrid mode) gets early KMS and Plymouth shows at native resolution
  hardware.amdgpu.initrd.enable = true;

  # Panel Replay off (0x400; 0x10 = PSR, which this panel doesn't do anyway).
  # With it on, the OLED dims for a split second every time it wakes up to
  # draw a change, e.g. a subtle flicker on each keypress, visible in the dark.
  # Costs a little battery.
  boot.kernelParams = [ "amdgpu.dcdebugmask=0x410" ];

  # Brightness: the NVIDIA driver also registers a backlight (nvidia_0) that
  # controls nothing here; brightnessctl is wrapped to skip it, see the
  # overlay in 20-modules/nixos/common/nixpkgs.nix.

  # The keyboard RGB is an ITE 8258 USB controller (048d:c176, "Legion
  # Spectrum"). OpenRGB's server (enabled for every host in visual.nix) grabs
  # it at boot; the lights went dark the moment it first started. Leave the
  # keyboard to the firmware (Fn+Space cycles off/low/high). The `openrgb` GUI
  # is still installed if you want to set colours by hand.
  services.hardware.openrgb.enable = lib.mkForce false;
  # ...but keep its udev rules so the GUI can reach the device without root
  services.udev.packages = [ pkgs.openrgb-with-all-plugins ];

  # Speaker volume: the ALC287's "Speaker" control only drives the tweeters;
  # the woofers hang off the two CS35L41 amps, which tap the signal before
  # that control. With hardware volume, PipeWire moved only "Speaker", so
  # volume keys changed the tweeter/woofer balance (louder = more treble) and
  # the woofers only went quiet on mute. Use software volume instead, so the
  # whole signal is scaled before it splits, and pin "Speaker" at 0 dB.
  services.pipewire.wireplumber.extraConfig."51-legion-soft-mixer" = {
    "monitor.alsa.rules" = [
      {
        matches = [ { "device.name" = "alsa_card.pci-0000_c3_00.6"; } ];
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
            "filter.smart.target" = { "node.name" = "alsa_output.pci-0000_c3_00.6.HiFi__Speaker__sink"; };
          };
          "playback.props" = {
            "node.name" = "effect_output.speaker_eq";
            "node.passive" = true;
          };
        };
      }
    ];
  };

  # Nothing restores ALSA mixer state at boot, and PipeWire no longer touches
  # "Speaker", so set it to 0 dB once the card is up. The card is found by its
  # codec, since its index/id depends on probe order.
  systemd.services.legion-speaker-0db = {
    description = "Pin the ALC287 Speaker control at 0 dB";
    wantedBy = [ "sound.target" ];
    after = [ "sound.target" ];
    serviceConfig.Type = "oneshot";
    path = [ pkgs.alsa-utils pkgs.gnugrep ];
    script = ''
      for c in /proc/asound/card[0-9]*; do
        if grep -qs 'ALC287' "$c"/codec#*; then
          amixer -q -c "''${c##*card}" sset Speaker 100% unmute
        fi
      done
    '';
  };

  # amdgpu drives the desktop; nvidia is loaded for PRIME render offload
  services.xserver.videoDrivers = [
    "amdgpu"
    "nvidia"
  ];

  hardware.nvidia = {
    modesetting.enable = true;

    # Save VRAM across suspend (avoids corruption after resume)
    powerManagement.enable = true;
    # Power the dGPU down when nothing is using it (needs offload mode)
    powerManagement.finegrained = true;

    # Blackwell (RTX 50xx) is only supported by the open kernel module
    open = true;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.latest;

    prime = {
      offload = {
        enable = true;
        # Adds `nvidia-offload <cmd>` to run a program on the RTX 5070
        # (Steam: `nvidia-offload %command%` in launch options)
        enableOffloadCmd = true;
      };
      # From `lspci`, hex bus -> decimal:
      #   c2:00.0 NVIDIA GB206M (RTX 5070)  -> PCI:194:0:0
      #   c3:00.0 AMD Strix (Radeon 880M)   -> PCI:195:0:0
      nvidiaBusId = "PCI:194:0:0";
      amdgpuBusId = "PCI:195:0:0";
    };
  };

  environment.systemPackages = with pkgs; [
    hyprmon # for configuring external monitors
    nvtopPackages.full # GPU monitor for both AMD and NVIDIA
  ];
}
