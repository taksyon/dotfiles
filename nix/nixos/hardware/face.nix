# nix/nixos/hardware/face.nix
{ config, ... }:

{
  # Face unlock via Howdy, on the laptop's infrared camera.
  #
  # After switching:
  #   v4l2-ctl --list-devices              # find the IR camera's /dev/videoN
  #   sudo linux-enable-ir-emitter configure   # make its IR lamp fire
  #   sudo howdy add                       # enrol a face
  #   sudo howdy test                      # what the camera sees
  # If the IR camera isn't /dev/video2, set
  # services.howdy.settings.video.device_path in the host's config.
  #
  # A face is weaker than a password or a finger: a good infrared photo can
  # pass. It is only ever an alternative here, never the sole check.
  services.howdy = {
    enable = true;
    # the module's default is "required": a face AND the password
    control = "sufficient";
  };
  services.linux-enable-ir-emitter.enable = true;

  # Enabling Howdy turns it on for every PAM service. Here it is asked for
  # by name instead: sudo, and the lock screen below. Logging in (SDDM, the
  # tty) stays password-only, which is also what unlocks the keyring.
  security.pam.howdy.enable = false;
  security.pam.services.sudo.howdy.enable = true;

  # The criticality-shell lock screen checks the face in a PAM conversation
  # of its own, beside the password one, so this stack is the face alone.
  # Named in shell.json's lock.facePamService; hosts without it never start
  # it.
  security.pam.services.criticality-face.text = ''
    auth required ${config.services.howdy.package}/lib/security/pam_howdy.so
  '';
}
