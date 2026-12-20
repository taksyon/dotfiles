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

  # SDDM is left password-only: its PAM stack is built with
  # useDefaultRules = false (just `auth substack login`), so fprintd never
  # gets added there.
}
