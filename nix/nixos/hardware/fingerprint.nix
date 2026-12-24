# nix/nixos/hardware/fingerprint.nix
{ pkgs, ... }:

{
  # Fingerprint auth via fprintd. The Yoga 9i Aura's Goodix 27c6:650c is a
  # match-on-chip sensor supported by mainline libfprint (goodixmoc driver),
  # so no proprietary TOD driver is needed.
  #
  # Enroll after switching (prints are stored on the sensor + /var/lib/fprint):
  #   fprintd-enroll            # right index finger by default
  #   fprintd-enroll -f left-index-finger
  #   fprintd-verify            # test
  services.fprintd.enable = true;

  # Increase max retries count for fprint auth
  # "rules" is experimental in NixOS, possible breaking changes
  security.pam.services = {
    sudo.rules.auth.fprintd.settings.max-tries = 10;
  };

  # Enabling fprintd turns on pam_fprintd for every PAM service by default,
  # placed *before* pam_unix. Fine for sudo / su / polkit (touch OR type), but
  # not for the plain tty login.
  security.pam.services.login.fprintAuth = false;

  # The criticality-shell lock screen checks the finger in a PAM conversation
  # of its own, beside the password one, so this stack is the finger alone,
  # with no limit on tries or time (the lock stops it when it opens). Named
  # in shell.json's lock.fingerprintPamService; hosts without it, or without
  # an enrolled finger, never start it.
  security.pam.services.criticality-fingerprint.text = ''
    auth required ${pkgs.fprintd}/lib/security/pam_fprintd.so max-tries=-1 timeout=-1
  '';

  # A scan still running when the machine goes to sleep (the lock screen's,
  # with the lid shut on it) is cancelled by fprintd, but the release that
  # follows is refused while the reader counts as suspended. fprintd then
  # holds the reader open, and after the wake every claim fails ("already
  # open") until fprintd exits, which it only does after 30 s unused. So it
  # is stopped on waking; the next scan starts a fresh one over D-Bus.
  powerManagement.resumeCommands = ''
    ${pkgs.systemd}/bin/systemctl stop fprintd.service || true
  '';

  # SDDM is left password-only: its PAM stack is built with
  # useDefaultRules = false (just `auth substack login`), so fprintd never
  # gets added there.
}
