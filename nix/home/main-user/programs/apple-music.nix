# nix/home/main-user/programs/apple-music.nix
{ pkgs, ... }:
let
  # Apple Music has no Linux program. Its website plays in Firefox (Widevine,
  # which Firefox fetches itself), and Firefox says what plays over MPRIS, so
  # the shell's media source lists it. This is that website in a Firefox of
  # its own: a profile apart from the browser's, started under the window
  # name `apple-music`, which conf/rules.lua sends to the music special
  # workspace (SUPER + M). Log in once in it.
  userJs = pkgs.writeText "apple-music-user.js" ''
    // DRM, without which nothing plays
    user_pref("media.eme.enabled", true);
    user_pref("media.gmp-widevinecdm.enabled", true);
    // the page it opens on, and nothing brought back from the last time
    user_pref("browser.startup.homepage", "https://music.apple.com/");
    user_pref("browser.startup.page", 1);
    user_pref("browser.sessionstore.resume_from_crash", false);
    user_pref("browser.shell.checkDefaultBrowser", false);
    user_pref("browser.aboutwelcome.enabled", false);
    user_pref("datareporting.policy.dataSubmissionEnabled", false);
    // chrome/userChrome.css below
    user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
  '';

  # A program's window, not a browser's: no tabs, no address bar. Ctrl+L,
  # Ctrl+R and the rest of Firefox's keys still work.
  userChrome = pkgs.writeText "apple-music-userChrome.css" ''
    #TabsToolbar,
    #nav-bar,
    #PersonalToolbar {
      visibility: collapse !important;
    }
  '';

  # `firefox` is the system's (nixos/desktop/firefox.nix), with its policies.
  apple-music = pkgs.writeShellScriptBin "apple-music" ''
    profile="''${XDG_DATA_HOME:-$HOME/.local/share}/apple-music"
    # one window: a second start would open a tab nobody can see
    if ${pkgs.procps}/bin/pgrep -u "$(id -u)" -f -- "--name apple-music" >/dev/null; then
      exit 0
    fi
    mkdir -p "$profile/chrome"
    ln -sfn ${userJs} "$profile/user.js"
    ln -sfn ${userChrome} "$profile/chrome/userChrome.css"
    exec firefox --profile "$profile" --no-remote --name apple-music "''${1:-https://music.apple.com/}"
  '';
in
{
  home.packages = [ apple-music ];

  xdg.desktopEntries.apple-music = {
    name = "Apple Music";
    genericName = "Music player";
    comment = "Apple Music's website in a Firefox window of its own";
    exec = "apple-music";
    icon = "multimedia-audio-player";
    categories = [
      "AudioVideo"
      "Audio"
      "Player"
    ];
    settings.StartupWMClass = "apple-music";
  };
}
