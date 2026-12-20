# nix/nixos/services/dashboard.nix
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.dashy;
  local = config.local.dashy;

  # Glances feeds the "System" widgets. Nginx proxies it at /glances on the
  # Dashy vhost, so the browser calls it same-origin (no CORS, no extra port).
  glancesPort = config.services.glances.port;
  glancesHost = "/glances";

  # Small helper so every widget section has the same shape
  widgetSection = name: icon: cols: widgets: {
    inherit name icon widgets;
    displayData = {
      inherit cols;
    };
  };

  hasWeatherKey = local.weather.apiKey != null;
  weatherOpts = {
    inherit (local.weather) apiKey city units;
  };

  # "Midnight glass" theme: dark ink background, frosted cards, indigo accent.
  # Registered under appConfig.cssThemes and selected as the default theme.
  themeName = "midnight-glass";
  customCss = ''
    html[data-theme='${themeName}'] {
      --primary: #a5b4fc;
      --secondary: #67e8f9;
      --background: #0a0d14;
      --background-darker: #06080d;
      --font-body: "Inter", "Geist", "Segoe UI", system-ui, sans-serif;
      --font-headings: "Inter", "Geist", "Segoe UI", system-ui, sans-serif;
      --curve-factor: 14px;
      --curve-factor-navbar: 999px;

      --heading-text-color: #f1f5f9;
      --item-group-outer-background: rgba(148, 163, 184, 0.055);
      --item-group-background: transparent;
      --item-group-shadow: inset 0 1px 0 rgba(255, 255, 255, 0.05), 0 12px 32px rgba(0, 0, 0, 0.35);
      --item-group-heading-text-color: #94a3b8;
      --item-group-heading-text-color-hover: #e0e7ff;
      --item-group-padding: 0.75rem;

      --item-background: rgba(255, 255, 255, 0.035);
      --item-background-hover: rgba(129, 140, 248, 0.12);
      --item-text-color: #cbd5e1;
      --item-text-color-hover: #ffffff;
      --item-shadow: none;
      --item-hover-shadow: 0 8px 24px rgba(99, 102, 241, 0.22);
      --item-icon-transform-hover: scale(1.08);

      --widget-text-color: #cbd5e1;
      --widget-accent-color: #818cf8;

      --nav-link-text-color: #cbd5e1;
      --nav-link-text-color-hover: #ffffff;
      --nav-link-background-color: rgba(255, 255, 255, 0.04);
      --nav-link-background-color-hover: rgba(129, 140, 248, 0.16);
      --nav-link-border-color: rgba(255, 255, 255, 0.07);
      --nav-link-border-color-hover: rgba(165, 180, 252, 0.45);
      --nav-link-shadow: none;
      --nav-link-shadow-hover: 0 4px 16px rgba(99, 102, 241, 0.25);

      --search-container-background: transparent;
      --search-field-background: rgba(255, 255, 255, 0.05);
      --search-label-color: #94a3b8;
      --settings-background: transparent;
      --settings-text-color: #94a3b8;
      --footer-background: transparent;
      --footer-text-color: #475569;
      --footer-text-color-link: #818cf8;

      --description-tooltip-background: #111827;
      --description-tooltip-color: #e2e8f0;
      --status-check-tooltip-background: #111827;
      --status-check-tooltip-color: #e2e8f0;
      --context-menu-background: #111827;
      --context-menu-secondary-color: #1f2937;
      --config-settings-background: #0f1422;
      --config-settings-color: #e2e8f0;

      --outline-color: #818cf8;
      --highlight-background: #818cf8;
      --highlight-color: #0a0d14;
      --scroll-bar-color: #334155;
      --scroll-bar-background: transparent;
    }

    /* Soft aurora glow behind everything */
    html[data-theme='${themeName}'] body {
      background-color: var(--background);
      background-image:
        radial-gradient(60rem 40rem at 10% -10%, rgba(99, 102, 241, 0.18), transparent 60%),
        radial-gradient(50rem 35rem at 110% 10%, rgba(34, 211, 238, 0.10), transparent 60%),
        radial-gradient(45rem 30rem at 50% 120%, rgba(168, 85, 247, 0.10), transparent 60%);
      background-attachment: fixed;
    }
    html[data-theme='${themeName}'] .home,
    html[data-theme='${themeName}'] header,
    html[data-theme='${themeName}'] .settings-outer {
      background: transparent;
    }

    /* Title: gradient wordmark */
    html[data-theme='${themeName}'] .page-titles h1 {
      font-weight: 800;
      letter-spacing: -0.02em;
      background: linear-gradient(90deg, #e0e7ff, #a5b4fc 45%, #67e8f9);
      -webkit-background-clip: text;
      background-clip: text;
      color: transparent;
    }
    html[data-theme='${themeName}'] .page-titles span.subtitle {
      color: #64748b;
    }

    /* Sections: frosted glass cards */
    html[data-theme='${themeName}'] .collapsable {
      border: 1px solid rgba(255, 255, 255, 0.06);
      backdrop-filter: blur(16px) saturate(140%);
      -webkit-backdrop-filter: blur(16px) saturate(140%);
      transition: border-color 0.2s ease;
    }
    html[data-theme='${themeName}'] .collapsable:hover {
      border-color: rgba(165, 180, 252, 0.18);
    }
    html[data-theme='${themeName}'] .collapsable label.lbl-toggle h3 {
      font-size: 0.8rem;
      font-weight: 600;
      text-transform: uppercase;
      letter-spacing: 0.12em;
    }
    html[data-theme='${themeName}'] .collapsable .content-inner {
      border-top: 1px solid rgba(255, 255, 255, 0.05);
    }

    /* Link tiles */
    html[data-theme='${themeName}'] .item {
      border: 1px solid rgba(255, 255, 255, 0.05);
      transition: transform 0.15s ease, background 0.15s ease, border-color 0.15s ease, box-shadow 0.15s ease;
    }
    html[data-theme='${themeName}'] .item:hover {
      transform: translateY(-2px);
      border-color: rgba(165, 180, 252, 0.35);
    }

    /* Nav pills */
    html[data-theme='${themeName}'] .nav-outer nav .nav-item {
      border-width: 1px;
      backdrop-filter: blur(8px);
    }

    /* Widgets: tabular numbers so tickers and gauges don't jitter */
    html[data-theme='${themeName}'] .widget-base {
      font-variant-numeric: tabular-nums;
    }
    html[data-theme='${themeName}'] .clock .time {
      font-weight: 200;
      letter-spacing: -0.03em;
      color: #f1f5f9;
    }

    /* Feeds: compact rows, no inline images, 3-line summaries */
    html[data-theme='${themeName}'] .rss-wrapper .meta-container,
    html[data-theme='${themeName}'] .rss-wrapper .post-body img,
    html[data-theme='${themeName}'] .rss-wrapper .continue-reading-btn {
      display: none;
    }
    html[data-theme='${themeName}'] .rss-wrapper .post-row {
      padding: 0.6rem 0;
      border-bottom: 1px solid rgba(255, 255, 255, 0.05);
    }
    html[data-theme='${themeName}'] .rss-wrapper .post-title {
      color: #e2e8f0;
      font-weight: 600;
    }
    html[data-theme='${themeName}'] .rss-wrapper .post-date {
      color: #64748b;
    }
    html[data-theme='${themeName}'] .rss-wrapper .post-body {
      color: #94a3b8;
      font-size: 0.85rem;
      display: -webkit-box;
      -webkit-line-clamp: 3;
      -webkit-box-orient: vertical;
      overflow: hidden;
    }
    /* GitHub Trending items embed the whole README: keep only the tagline */
    html[data-theme='${themeName}'] .section_github-trending .post-body > :not(:first-child) {
      display: none;
    }
  '';
in
{
  options.local.dashy.weather = {
    apiKey = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      description = "OpenWeatherMap API key (set per-host; keep out of git). Weather widgets are skipped when null.";
    };
    city = lib.mkOption {
      type = lib.types.str;
      default = "Boston";
      description = "City name passed to OpenWeatherMap.";
    };
    units = lib.mkOption {
      type = lib.types.enum [
        "imperial"
        "metric"
      ];
      default = "imperial";
    };
  };

  # Master switch: Glances, the nginx vhost and the dashy.local hosts entry
  # below all follow this.
  config.services.dashy = {
    enable = false;

    # Generic settings for all hosts
    settings = {
      pageInfo = {
        title = "Dashboard";
        description = "Local portal: links, services, and infra.";
        navLinks = [
          {
            title = "Docs";
            path = "https://dashy.to/docs";
          }
          {
            title = "Workspace";
            path = "http://dashy.local/workspace";
          }
          {
            title = "NixOS Options";
            path = "https://search.nixos.org/options";
          }
          {
            title = "Nixpkgs";
            path = "https://search.nixos.org/packages";
          }
        ];
      };

      appConfig = {
        theme = themeName;
        cssThemes = [ themeName ];
        inherit customCss;
        layout = "auto";
        iconSize = "medium";
        language = "en";
        statusCheck = true;
        statusCheckInterval = 60;

        # Nice defaults
        openingMethod = "newtab";
        disableConfiguration = true; # static build anyway; hides edit UI bits
      };

      sections = [
        # Widgets ____________________

        (widgetSection "Now" "fas fa-clock" 1 (
          [
            {
              type = "clock";
              options = {
                format = "en-GB"; # 24-hour clock, "Tuesday 24 Nov 2026" date
                use12Hour = false;
                hideSeconds = true;
                customCityName = local.weather.city;
              };
            }
          ]
          ++ lib.optionals hasWeatherKey [
            {
              type = "weather";
              updateInterval = 900;
              options = weatherOpts // {
                hideDetails = false;
              };
            }
            {
              type = "weather-forecast";
              updateInterval = 1800;
              options = weatherOpts // {
                numDays = 4;
              };
            }
          ]
        ))

        (widgetSection "System" "fas fa-microchip" 1 [
          {
            type = "gl-current-cpu";
            label = "CPU";
            updateInterval = 5;
            options.hostname = glancesHost;
          }
          {
            type = "gl-current-mem";
            label = "Memory";
            updateInterval = 5;
            options.hostname = glancesHost;
          }
        ])

        (widgetSection "Sensors" "fas fa-temperature-half" 1 [
          {
            type = "gl-cpu-temp";
            updateInterval = 10;
            options.hostname = glancesHost;
          }
        ])

        (widgetSection "Storage" "fas fa-hard-drive" 1 [
          {
            type = "gl-disk-space";
            updateInterval = 120;
            options.hostname = glancesHost;
          }
        ])

        (widgetSection "Activity" "fas fa-wave-square" 2 [
          {
            type = "gl-cpu-history";
            label = "CPU history";
            updateInterval = 10;
            options = {
              hostname = glancesHost;
              limit = 60;
            };
          }
          {
            type = "gl-network-traffic";
            label = "Network";
            updateInterval = 10;
            options = {
              hostname = glancesHost;
              limit = 60;
            };
          }
          {
            type = "gl-load-history";
            label = "Load average";
            updateInterval = 30;
            options.hostname = glancesHost;
          }
        ])

        (widgetSection "Crypto Watchlist" "fab fa-bitcoin" 1 [
          {
            type = "crypto-watch-list";
            updateInterval = 300;
            options = {
              currency = "USD";
              assets = [
                "bitcoin"
                "ethereum"
                "solana"
                "monero"
                "chainlink"
              ];
            };
          }
        ])

        (widgetSection "Hacker News" "fab fa-hacker-news" 1 [
          {
            type = "hackernews-trending";
            updateInterval = 900;
            options = {
              stories = "topstories";
              limit = 7;
            };
          }
        ])

        # Dashy's github-trending-repos widget depends on a dead third-party API
        # (trend.doforce.xyz), so this reads the GitHubTrendingRSS feed instead.
        (widgetSection "GitHub Trending" "fab fa-github" 1 [
          {
            type = "rss-feed";
            updateInterval = 3600;
            options = {
              rssUrl = "https://mshibanami.github.io/GitHubTrendingRSS/daily/all.xml";
              parseLocally = true; # feed sends CORS headers; skips rss2json
              limit = 7;
            };
          }
        ])

        # Latest high/critical CVEs. Dashy's cve-vulnerabilities widget can't be
        # used here: its NVD request triggers a CORS preflight that NVD rejects,
        # and this static build has no Dashy server to proxy it.
        (widgetSection "Vulnerabilities" "fas fa-shield-halved" 1 [
          {
            type = "rss-feed";
            updateInterval = 1800;
            options = {
              rssUrl = "https://cvefeed.io/rssfeed/severity/high.xml";
              parseLocally = true;
              limit = 7;
            };
          }
        ])

        # RSS instead of news-headlines: that widget needs a Currents API key
        (widgetSection "Headlines" "fas fa-newspaper" 2 [
          {
            type = "rss-feed";
            label = "World";
            updateInterval = 1800;
            options = {
              rssUrl = "https://feeds.bbci.co.uk/news/world/rss.xml";
              limit = 5;
            };
          }
          {
            type = "rss-feed";
            label = "Tech";
            updateInterval = 1800;
            options = {
              rssUrl = "https://feeds.arstechnica.com/arstechnica/index";
              limit = 5;
            };
          }
        ])
      ]
      ++ lib.optionals (!hasWeatherKey) [
        {
          name = "Weather";
          icon = "fas fa-cloud-sun";
          items = [
            {
              title = "Weather";
              description = "Weather widget";
              icon = "fas fa-cloud";
              url = "https://home.openweathermap.org/api_keys";
              statusCheck = false;
            }
          ];
        }
      ]
      ++ [
        # Links ____________________
        # Section ____________________
        {
          name = "Top Sites";
          icon = "fas fa-star";
          displayData = {
            cols = 4;
          };
          items = [
            {
              title = "GitHub";
              icon = "si-github";
              url = "https://github.com";
            }
            {
              title = "Gmail";
              icon = "si-gmail";
              url = "https://mail.google.com";
            }
            {
              title = "Calendar";
              icon = "mdi-calendar-blank-outline";
              url = "https://icloud.com/calendar";
            }
            {
              title = "iCloud";
              icon = "mdi-cloud";
              url = "https://icloud.com";
            }
          ];
        }

        # Section ____________________
        {
          name = "NixOS";
          icon = "fas fa-snowflake";
          displayData = {
            cols = 4;
          };
          items = [
            {
              title = "NixOS Wiki";
              icon = "fas fa-book";
              url = "https://nixos.wiki";
            }
            {
              title = "Options Search";
              icon = "fas fa-sliders";
              url = "https://search.nixos.org/options";
            }
            {
              title = "Package Search";
              icon = "fas fa-box";
              url = "https://search.nixos.org/packages";
            }
            {
              title = "Home Manager Manual";
              icon = "fas fa-house";
              url = "https://nix-community.github.io/home-manager/";
            }
          ];
        }

        # Section ____________________
        {
          name = "Local Services (common ports)";
          icon = "fas fa-server";
          displayData = {
            cols = 3;
          };
          items = [
            {
              title = "Dashy";
              icon = "fas fa-table-cells";
              url = "http://127.0.0.1/";
            }
            {
              title = "ntopng";
              description = "Network traffic + alerts (laptop: `netmon on`)";
              icon = "fas fa-network-wired";
              url = "http://127.0.0.1:${toString config.local.netmon.port}";
            }
            {
              title = "Grafana";
              icon = "fas fa-chart-area";
              url = "http://127.0.0.1:3002";
            }
            {
              title = "Uptime Kuma";
              icon = "fas fa-heartbeat";
              url = "http://127.0.0.1:3001";
            }
            {
              title = "Prometheus";
              icon = "fas fa-fire";
              url = "http://127.0.0.1:9090";
            }
            {
              title = "Glances";
              description = "Full system monitor (feeds the System widgets)";
              icon = "fas fa-gauge-high";
              url = "http://127.0.0.1:${toString glancesPort}";
            }
            {
              title = "Netdata";
              icon = "fas fa-wave-square";
              url = "http://127.0.0.1:19999";
            }
            {
              title = "Syncthing";
              icon = "fas fa-sync";
              url = "http://127.0.0.1:8384";
            }
            {
              title = "Gitea/Forgejo";
              icon = "fab fa-git-alt";
              url = "http://127.0.0.1:3003";
            }
            {
              title = "Portainer";
              icon = "fab fa-docker";
              url = "http://127.0.0.1:9000";
            }
          ];
        }

        # Section ____________________
        {
          name = "Homelab (placeholders)";
          icon = "fas fa-network-wired";
          displayData = {
            cols = 3;
          };
          items = [
            {
              title = "Router";
              icon = "fas fa-network-wired";
              url = "http://192.168.1.1";
              statusCheck = false;
            }
            {
              title = "NAS";
              icon = "fas fa-hard-drive";
              url = "http://nas.local";
              statusCheck = false;
            }
            {
              title = "Home Assistant";
              icon = "fas fa-house";
              url = "http://homeassistant.local:8123";
              statusCheck = false;
            }
          ];
        }

        # Section ____________________
        {
          name = "Crypto Links";
          icon = "fab fa-bitcoin";
          displayData = {
            cols = 3;
          };
          items = [
            {
              title = "CoinGecko";
              icon = "fas fa-coins";
              url = "https://www.coingecko.com";
            }
            {
              title = "CoinMarketCap";
              icon = "fas fa-chart-line";
              url = "https://coinmarketcap.com";
            }
            {
              title = "TradingView";
              icon = "fas fa-chart-candlestick";
              url = "https://www.tradingview.com";
            }
          ];
        }

        # Section ____________________
        {
          name = "Notes";
          icon = "fas fa-note-sticky";
          displayData = {
            cols = 2;
          };
          items = [
            {
              title = "Roadmap";
              icon = "fas fa-list-check";
              url = "https://dashy.to/docs/configuring/";
              description = "Later: per-host overrides, NAS links, Grafana embeds, auth via nginx.";
            }
          ];
        }
      ];
    };

    # nginx front (domain can be overridden per-host later if you want)
    virtualHost = {
      enableNginx = true;
      domain = "dashy.local";
    };
  };

  # Local-only on port 80 (safe baseline across all hosts; the firewall keeps 80 closed anyway).
  # default = true makes it answer for http://localhost and http://127.0.0.1 too,
  # not only for the dashy.local hostname.
  # System metrics API for the Glances widgets, loopback only.
  # python-jose (JWT auth only, optional in Glances) is marked insecure in
  # nixpkgs, so it's dropped; Glances logs that JWT auth is disabled and runs fine.
  config.services.glances = lib.mkIf cfg.enable {
    enable = true;
    package = pkgs.glances.overridePythonAttrs (old: {
      dependencies = builtins.filter (d: (d.pname or "") != "python-jose") old.dependencies;
    });
    extraArgs = [
      "--webserver"
      "--bind"
      "127.0.0.1"
    ];
  };

  config.services.nginx.virtualHosts = lib.mkIf cfg.enable {
    ${cfg.virtualHost.domain} = {
      locations."${glancesHost}/" = {
        proxyPass = "http://127.0.0.1:${toString glancesPort}/";
      };
      default = true;
      listen = [
        {
          addr = "127.0.0.1";
          port = 80;
        }
      ];
    };
  };

  # so http://dashy.local resolves on this machine
  config.networking.hosts = lib.mkIf cfg.enable { "127.0.0.1" = [ cfg.virtualHost.domain ]; };
}
