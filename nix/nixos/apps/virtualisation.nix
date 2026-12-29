# nix/nixos/apps/virtualisation.nix
{
  config,
  settings,
  ...
}:

let
  docker = "${config.virtualisation.docker.package}/bin/docker";
in
{
  virtualisation.virtualbox.host = {
    enable = true;
    enableExtensionPack = true;
  };
  virtualisation.docker = {
    enable = true;
    # Started by the timer below instead: dockerd waits for the network, and as
    # part of multi-user.target it made the login wait too (uwsm holds the
    # desktop back until graphical.target is reached).
    enableOnBoot = false;
  };
  systemd.timers.docker = {
    description = "Start Docker at boot without holding up the login";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnBootSec = "1s";
      AccuracySec = "1s";
    };
  };

  # WinBoat creates its container with `restart: on-failure`, and stopping it
  # exits 143 (SIGTERM), which dockerd counts as a failure: so dockerd boots
  # the Windows VM on every boot, ignoring WinBoat's own autostart setting.
  # Clear the policy at shutdown (this unit stops before docker.service, so
  # dockerd is still up) and at boot, in case WinBoat recreated the container
  # meanwhile. `-` because the container may not exist.
  systemd.services.winboat-no-autostart = {
    description = "Keep dockerd from starting the WinBoat container at boot";
    after = [ "docker.service" ];
    requires = [ "docker.service" ];
    wantedBy = [ "docker.service" ]; # not multi-user.target: it would pull dockerd back in
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "-${docker} update --restart=no WinBoat";
      ExecStop = "-${docker} update --restart=no WinBoat";
    };
  };

  users.users.${settings.user.name}.extraGroups = [
    "docker"
    "vboxusers"
  ];
}
