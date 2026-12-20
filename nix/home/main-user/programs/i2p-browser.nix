# nix/home/main-user/programs/i2p-browser.nix
{ pkgs, ... }:

# "I2P Browser": Firefox launched in its own isolated profile that sends ALL
# traffic through the local i2pd HTTP proxy (nixos/services/i2p.nix).
# Kept separate from your normal Firefox profile so clearnet browsing never
# touches I2P and .i2p browsing never leaks to the clearnet, and separate
# from Tor Browser, which must stay stock.
#
# Run `i2p-browser` or pick "I2P Browser" in the app launcher. Only the
# prefs below are pinned (user.js is reapplied on every start); everything
# else in the profile is normal Firefox state.
let
  profileDir = ".local/share/i2p-browser";

  prefs = {
    # Route everything through i2pd; never fall back to a direct connection.
    "network.proxy.type" = 1;
    "network.proxy.http" = "127.0.0.1";
    "network.proxy.http_port" = 4444;
    "network.proxy.ssl" = "127.0.0.1";
    "network.proxy.ssl_port" = 4444;
    "network.proxy.share_proxy_settings" = true;
    "network.proxy.failover_direct" = false;
    "network.trr.mode" = 5; # no DNS-over-HTTPS

    # Treat "foo.i2p" typed in the URL bar as a site, not a search.
    "browser.fixup.domainsuffixwhitelist.i2p" = true;
    "keyword.enabled" = false;
    "browser.search.suggest.enabled" = false;
    "browser.urlbar.suggest.searches" = false;

    # Most eepsites are plain http (I2P encrypts end to end itself).
    "dom.security.https_only_mode" = false;
    "dom.security.https_first" = false;
    "dom.security.https_first_schemeless" = false;

    # JavaScript off: the biggest fingerprinting/exploit surface. To allow
    # it for one session, flip javascript.enabled in about:config; it resets
    # to false on the next launch because user.js is reapplied.
    "javascript.enabled" = false;

    # Firefox's built-in fingerprinting resistance (spoofs timezone, screen
    # size, fonts, etc.); letterboxing rounds the window size so tiling
    # layouts don't make your viewport unique.
    "privacy.resistFingerprinting" = true;
    "privacy.resistFingerprinting.letterboxing" = true;

    # Leak prevention.
    "media.peerconnection.enabled" = false; # WebRTC can expose your real IP
    "geo.enabled" = false;
    "network.dns.disablePrefetch" = true;
    "network.prefetch-next" = false;
    "network.predictor.enabled" = false;
    "browser.urlbar.speculativeConnect.enabled" = false;
    "network.http.referer.XOriginPolicy" = 2;
    "browser.safebrowsing.malware.enabled" = false;
    "browser.safebrowsing.phishing.enabled" = false;
    "browser.safebrowsing.downloads.enabled" = false;

    # Start on the router console (localhost is never proxied). It asks for
    # a login: user "admin", password from
    # `sudo cat /var/lib/i2pd-secrets/console-password`.
    "browser.startup.homepage" = "http://127.0.0.1:7070";
    "browser.startup.page" = 1;
  };

  userJs = pkgs.writeText "i2p-browser-user.js" (
    builtins.concatStringsSep "\n" (
      map (name: "user_pref(${builtins.toJSON name}, ${builtins.toJSON prefs.${name}});") (
        builtins.attrNames prefs
      )
    )
    + "\n"
  );

  launcher = pkgs.writeShellScriptBin "i2p-browser" ''
    profile="$HOME/${profileDir}"
    mkdir -p "$profile"
    ln -sfn ${userJs} "$profile/user.js"
    # The router is up only while this browser is (nixos/services/i2p.nix).
    # A second window started while one is open leaves it to the first.
    if systemctl is-active --quiet i2pd.service; then
      exec firefox --new-instance --profile "$profile" --name i2p-browser "$@"
    fi
    systemctl start i2pd.service
    firefox --new-instance --profile "$profile" --name i2p-browser "$@"
    systemctl stop i2pd.service
  '';
in
{
  home.packages = [ launcher ];

  xdg.desktopEntries.i2p-browser = {
    name = "I2P Browser";
    genericName = "Web Browser (I2P)";
    comment = "Firefox profile routed through the local i2pd router";
    exec = "i2p-browser %U";
    icon = "firefox";
    categories = [
      "Network"
      "WebBrowser"
    ];
    settings.StartupWMClass = "i2p-browser";
  };
}
