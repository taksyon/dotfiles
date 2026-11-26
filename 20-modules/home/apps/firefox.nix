{ lib, ... }:
let
  userChrome = ../../../30-home/dylan/source/firefox/userChrome.css;
in
{
  # Firefox itself is installed/configured system-wide (programs.firefox in
  # 40-hosts/common/nixos.nix). Profiles aren't managed by Nix and their
  # directory names are random per machine, so link userChrome.css into every
  # existing profile on activation instead of hard-coding a profile path.
  home.activation.firefoxUserChrome = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    for profile in "$HOME"/.mozilla/firefox/*/; do
      [ -f "$profile/prefs.js" ] || continue
      run mkdir -p "$profile/chrome"
      run ln -sfn ${userChrome} "$profile/chrome/userChrome.css"
    done
  '';
}
