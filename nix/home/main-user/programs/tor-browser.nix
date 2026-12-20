# nix/home/main-user/programs/tor-browser.nix
{ pkgs, ... }:
{
  # Tor Browser: the official Tor Project build, repackaged by nixpkgs.
  # It ships its own tor daemon, so do NOT also enable services.tor or point
  # it at a system tor/proxy. Leave it stock; it is safe as configured here.
  #
  # Deliberately NOT done here (each one weakens anonymity):
  #   - extraPrefs / user.js / policies: every changed pref makes your
  #     fingerprint stand out from other Tor Browser users.
  #   - extensions, custom themes/fonts, programs.firefox management:
  #     same reason; Tor Browser keeps its own profile in
  #     ~/.local/share/torbrowser, separate from Firefox.
  #   - making it the default browser in xdg.mimeApps: links from other apps
  #     would open in Tor (or the reverse), which mixes identities.
  #   - disableContentSandbox / useIPCTorService overrides: keep defaults.
  #
  # Updates: the in-app updater is disabled because the Nix store is
  # read-only. Updates arrive only via `nix-update.sh` + rebuild. Tor Browser
  # security fixes land often, so update at least weekly and always before a
  # session. Check the version in the "About Tor Browser" menu.
  home.packages = [ pkgs.tor-browser ];
}
