{ config, ... }:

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

  # SDDM: password first, fingerprint second. The default order would block
  # on the sensor before a typed password is even checked. Instead:
  #   - type password + Enter      -> pam_unix succeeds, done
  #   - leave it empty + Enter     -> pam_unix fails (no nullok), then
  #                                   pam_fprintd waits for a finger
  #   - finger times out / fails   -> falls through to the normal login
  #                                   substack, which fails as usual
  # SDDM's module builds its stack with useDefaultRules = false (just
  # `auth substack login`), so fprintAuth is a no-op there; add rules directly.
  security.pam.services.sddm.rules.auth = {
    unix-first = {
      order = config.security.pam.services.sddm.rules.auth.login.order - 20;
      control = "sufficient";
      modulePath = "${config.security.pam.package}/lib/security/pam_unix.so";
      settings = {
        likeauth = true;
        try_first_pass = true;
      };
    };
    fprintd = {
      order = config.security.pam.services.sddm.rules.auth.login.order - 10;
      control = "sufficient";
      modulePath = "${config.services.fprintd.package}/lib/security/pam_fprintd.so";
    };
  };
}
