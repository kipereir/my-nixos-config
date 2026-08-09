{ ... }:
{
  programs.librewolf = {
    enable = true;

    policies = {
      ExtensionSettings = {
        "*" = {
          "blocked_install_message" =
            "Installing extensions disabled on this machine, please modify home-manager configuration instead.";
          "installation_mode" = "blocked";
        };
        "uBlock0@raymondhill.net" = {
          "install_url" = "https://addons.mozilla.org/firefox/downloads/latest/ublock-origin/latest.xpi";
          "installation_mode" = "force_installed";
        };
        "CookieAutoDelete@kennydo.com" = {
          "install_url" = "https://addons.mozilla.org/firefox/downloads/latest/cookie-autodelete/latest.xpi";
          "installation_mode" = "force_installed";
        };
        "jid1-BoFifL9Vbdl2zQ@jetpack" = {
          "install_url" = "https://addons.mozilla.org/firefox/downloads/latest/decentraleyes/latest.xpi";
          "installation_mode" = "force_installed";
        };
        "7esoorv3@alefvanoon.anonaddy.me" = {
          "install_url" = "https://addons.mozilla.org/firefox/downloads/latest/libredirect/latest.xpi";
          "installation_mode" = "force_installed";
        };
        "{2e5ff8c8-32fe-46d0-9fc8-6b8986621f3c}" = {
          "install_url" = "https://addons.mozilla.org/firefox/downloads/latest/search_by_image/latest.xpi";
          "installation_mode" = "force_installed";
        };
      };

      SearchEngines = {
        "Default" = "Startpage";
        "Add" = [
          {
            "Name" = "Startpage";
            "URLTemplate" = "https://www.startpage.com/sp/search?query={searchTerms}";
            "Method" = "GET";
            "IconURL" = "https://cdn.startpage.com/sp/cdn/favicons/mobile/apple-icon-57x57.png";
            "SuggestURLTemplate" = "https://www.startpage.com/osuggestions?q={searchTerms}";
          }
          {
            "Name" = "Wikipedia (en)";
            "URLTemplate" = "https://en.wikipedia.org/wiki/Special:Search?search={searchTerms}";
            "Method" = "GET";
            "IconURL" = "https://en.wikipedia.org/static/favicon/wikipedia.ico";
            "Alias" = "@w";
          }
          {
            "Name" = "OpenStreetMap";
            "URLTemplate" = "https://www.openstreetmap.org/search?query={searchTerms}";
            "Method" = "GET";
            "IconURL" =
              "https://www.openstreetmap.org/assets/favicon-194x194-79d3fb0152c735866e64b1d7535d504483cd13c2fad0131a6142bd9629d30de2.png";
            "Alias" = "@map";
          }
          {
            "Name" = "YouTube";
            "URLTemplate" = "https://www.youtube.com/results?search_query={searchTerms}";
            "Method" = "GET";
            "IconURL" = "https://www.youtube.com/s/desktop/8194554b/img/favicon.ico";
            "Alias" = "@yt";
          }
          {
            "Name" = "OneLook";
            "URLTemplate" = "https://www.onelook.com/?w={searchTerms}";
            "Method" = "GET";
            "IconURL" = "https://www.onelook.com/favicon.ico";
            "Alias" = "@dic";
          }
          {
            "Name" = "Wolfram | Alpha";
            "URLTemplate" = "https://www.wolframalpha.com/input?i={searchTerms}";
            "Method" = "GET";
            "IconURL" =
              "https://www.wolframalpha.com/_next/static/images/favicon_b48d893b991ff67016124a4d51822e63.ico";
            "Alias" = "@wa";
          }
        ];
      };

      SearchSuggestEnabled = true;

      Preferences = {
        "browser.uiCustomization.state" = ''
          {"placements":{"widget-overflow-fixed-list":[],"unified-extensions-area":["jid1-bofifl9vbdl2zq_jetpack-browser-action","_2e5ff8c8-32fe-46d0-9fc8-6b8986621f3c_-browser-action"],"nav-bar":["back-button","forward-button","vertical-spacer","stop-reload-button","urlbar-container","downloads-button","fxa-toolbar-menu-button","unified-extensions-button","ublock0_raymondhill_net-browser-action","cookieautodelete_kennydo_com-browser-action","7esoorv3_alefvanoon_anonaddy_me-browser-action"],"toolbar-menubar":["menubar-items"],"TabsToolbar":["tabbrowser-tabs","new-tab-button"],"vertical-tabs":[],"PersonalToolbar":["personal-bookmarks"]},"seen":["developer-button","ublock0_raymondhill_net-browser-action","jid1-bofifl9vbdl2zq_jetpack-browser-action","_2e5ff8c8-32fe-46d0-9fc8-6b8986621f3c_-browser-action","7esoorv3_alefvanoon_anonaddy_me-browser-action","cookieautodelete_kennydo_com-browser-action","screenshot-button"],"dirtyAreaCache":["nav-bar","PersonalToolbar","unified-extensions-area","toolbar-menubar","TabsToolbar","vertical-tabs"],"currentVersion":24,"newElementCount":1}
        '';
        "browser.download.autohideButton" = true;
        "browser.urlbar.shortcuts.actions" = false;
        "browser.urlbar.shortcuts.bookmarks" = false;
        "browser.urlbar.shortcuts.history" = false;
        "browser.urlbar.shortcuts.tabs" = false;
        "browser.urlbar.suggest.engines" = false;
        "browser.urlbar.suggest.history" = false;
        "browser.urlbar.suggest.openpage" = false;
        "browser.urlbar.suggest.recentsearches" = false;
        "browser.urlbar.suggest.topsites" = false;
      };
    };
  };

  home.persistence."/persist" = {
    directories = [
      ".librewolf"
    ];
  };
}
