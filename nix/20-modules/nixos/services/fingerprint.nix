{ ... }:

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

  # SDDM is left password-only: its PAM stack is built with
  # useDefaultRules = false (just `auth substack login`), so fprintd never
  # gets added there.
}
