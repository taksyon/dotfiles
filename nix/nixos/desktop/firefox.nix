# nix/nixos/desktop/firefox.nix
{ ... }:

{
  imports = [ ./renewedtab-sync ];

  # Default browser. The per-user side (userChrome.css, autoscale) is in
  # home/main-user/programs/firefox.
  programs.firefox = {
    enable = true;
    policies = {
      DisableTelemetry = true;
      DisableFirefoxStudies = true;
      EnableTrackingProtection = {
        Value = true;
        Locked = false;
        Cryptomining = true;
        Fingerprinting = true;
      };
      DontCheckDefaultBrowser = true;
      DisplayBookmarksToolbar = "never"; # alternatives: "always" or "newtab"
      DisplayMenuBar = "default-off"; # alternatives: "always", "never" or "default-on"
      SearchBar = "unified"; # alternative: "separate"

      # ---- PREFERENCES ----
      # Check about:config for options.
      Preferences = {
        # set dark theme for firefox
        "browser.theme.content-theme" = 0;
        "browser.theme.toolbar-theme" = 0;
        # load chrome/userChrome.css (see home/main-user/programs/firefox)
        "toolkit.legacyUserProfileCustomizations.stylesheets" = true;
        # don't draw tabs/window buttons in a client-side titlebar (Hyprland
        # manages windows) — removes close/max/min from the nav bar
        "browser.tabs.inTitlebar" = 0;
        /*
          "browser.contentblocking.category" = {
                Value = "strict";
                Status = "locked";
              };
        */
        # "extensions.pocket.enabled" = false;
        # "extensions.screenshots.disabled" = true;
        # "browser.topsites.contile.enabled" = false;
        # "browser.formfill.enable" = false;
        # "browser.search.suggest.enabled" = false;
        #
        "browser.search.suggest.enabled.private" = false;
        # "browser.urlbar.suggest.searches" = false;
        "browser.urlbar.showSearchSuggestionsFirst" = false;
        "browser.newtabpage.activity-stream.feeds.section.topstories" = false;
        "browser.newtabpage.activity-stream.feeds.snippets" = false;
        "browser.newtabpage.activity-stream.section.highlights.includePocket" = false;
        "browser.newtabpage.activity-stream.section.highlights.includeBookmarks" = false;
        "browser.newtabpage.activity-stream.section.highlights.includeDownloads" = false;
        "browser.newtabpage.activity-stream.section.highlights.includeVisited" = false;
        "browser.newtabpage.activity-stream.showSponsored" = false;
        "browser.newtabpage.activity-stream.system.showSponsored" = false;
        "browser.newtabpage.activity-stream.showSponsoredTopSites" = false;
      };

      # ---- EXTENSIONS ----
      # Check about:support for extension/add-on ID strings.
      # install_url: "https://addons.mozilla.org/firefox/downloads/latest/<APP-ID>/latest.xpi"
      # installation_mode options: "allowed", "blocked","force_installed" and "normal_installed".
      ExtensionSettings = {
        # "*".installation_mode = "blocked"; # blocks all addons except the ones specified below
        # uBlock Origin:
        "uBlock0@raymondhill.net" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/latest/uBlock0@raymondhill.net/latest.xpi";
          installation_mode = "normal_installed";
          private_browsing = true;
        };
        /*
          # Microsoft outlook bugs out from this extension's dynamic tracking protection
          # Privacy Badger:
               "jid1-MnnxcxisBPnSXQ@jetpack" = {
                 install_url = "https://addons.mozilla.org/firefox/downloads/latest/jid1-MnnxcxisBPnSXQ@jetpack/latest.xpi";
                 installation_mode = "normal_installed";
                 private_browsing = true;
               };
        */
        # Dark Reader:
        "addon@darkreader.org" = {
          install_url = "https://addons.mozilla.org/firefox/downloads/file/4638146/darkreader-4.9.118.xpi";
          installation_mode = "normal_installed";
        };
        /*
          # Criticality theme (home/main-user/programs/firefox/theme, a submodule of
          # taksyon/criticality-firefox-theme). Release Firefox only installs
          # signed add-ons: enable this once the theme is live on AMO.
          "criticality-theme@taksyon" = {
            install_url = "https://addons.mozilla.org/firefox/downloads/latest/criticality-theme@taksyon/latest.xpi";
            installation_mode = "force_installed";
          };
        */
      };
    };

    # Set via autoconfig rather than policies.Preferences, which only accepts
    # an allowlist of pref prefixes.
    preferences = {
      # No momentum scrolling after lifting off the touchpad. When a 3/4-finger
      # gesture starts with two fingers, libinput begins a scroll, then ends
      # it as the gesture is recognised; Firefox turned that end into a fling.
      "apz.gtk.kinetic_scroll.enabled" = false;
    };
    preferencesStatus = "default"; # still changeable in about:config
  };

  environment.sessionVariables = {
    # Firefox: improves touchscreen support and enables more touchpad gestures
    MOZ_USE_XINPUT2 = "1";
  };
}
