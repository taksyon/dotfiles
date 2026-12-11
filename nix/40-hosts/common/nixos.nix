{
  config,
  pkgs,
  options,
  ...
}:

{
  imports = [
    ../../20-modules/nixos/common/users.nix
    ../../20-modules/nixos/common/nixpkgs.nix
    ../../20-modules/nixos/common/fonts.nix
    ../../20-modules/nixos/common/packages.nix
    ../../20-modules/nixos/apps/gaming.nix
    ../../20-modules/nixos/services/networking.nix
    ../../20-modules/nixos/services/i2p.nix
    ../../20-modules/nixos/services/dashboard.nix
    ../../20-modules/nixos/services/netmon.nix
    ../../20-modules/nixos/services/power.nix
    ../../20-modules/nixos/services/audio.nix
    ../../20-modules/nixos/services/services.nix
    ../../20-modules/nixos/services/keyring.nix
    ../../20-modules/nixos/desktop/visual.nix
  ];

  time.timeZone = "America/New_York";

  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "C.UTF-8"; # 24-hour clock (keeps month-first dates, unlike en_GB)
  };

  console.keyMap = "us";

  services.openssh = {
    enable = true;
    openFirewall = false; # opened on tailscale0 only, see networking.nix
    settings = {
      PermitRootLogin = "no";
      # TODO: set to false once each machine's key is in
      # users.users.dylan.openssh.authorizedKeys.keys
      PasswordAuthentication = true;
      KbdInteractiveAuthentication = false;
    };
  };
  services.locate.enable = true; # enables 'locate' command

  # Default browser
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
        # load chrome/userChrome.css (see 20-modules/home/apps/firefox.nix)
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

  nix = {
    # Garbage collection
    gc = {
      automatic = true;
      dates = "weekly";
      options = "--delete-older-than 14d";

    };
  };

  # Hopefully fix dynamically linked executables (mostly)
  programs.nix-ld = {
    enable = true;
    libraries =
      options.programs.nix-ld.libraries.default
      ++ (with pkgs; [
        # extra libs go here as you need them
      ]);
  };

  system.stateVersion = "25.11";
}
