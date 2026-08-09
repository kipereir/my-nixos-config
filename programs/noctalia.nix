{
  inputs,
  osConfig,
  pkgs,
  lib,
  config,
  ...
}:
let
  noctalia =
    cmd:
    [
      "noctalia-shell"
      "ipc"
      "call"
    ]
    ++ (lib.splitString " " cmd);
in
{
  imports = [
    inputs.niri.homeModules.niri
    inputs.noctalia.homeModules.default
    inputs.catppuccin.homeModules.catppuccin

    ./cursors.nix
    ./alacritty.nix
    ./librewolf.nix

    {
      options = {
        wallpaper = lib.mkOption {
          type = with lib.types; nullOr path;
          default = null;
          description = "Path to wallpaper in this repo.";
        };
        pfp = lib.mkOption {
          type = with lib.types; nullOr path;
          default = null;
          description = "Path to profile picture in this repo.";
        };
      };
    }
  ];

  home = {
    file = {
      ".cache/noctalia/wallpapers.json" = lib.optionalAttrs (config.wallpaper != null) {
        text = builtins.toJSON {
          defaultWallpaper = config.wallpaper;
        };
      };

      ".peaclock.sh" = {
        text = ''
          #!/usr/bin/env bash
          if ! pgrep peaclock; then
            alacritty --class peaclock -e peaclock
          else
            pkill peaclock
          fi
        '';

        executable = true;
      };
    };

    persistence."/persist" = {
      directories = [
        ".cache/noctalia"
      ];
    };

    packages = with pkgs; [
      swayimg
      kew
      mpv
      sioyek
      peaclock
    ];
  };

  catppuccin.enable = true;
  catppuccin.autoEnable = true;
  programs.fastfetch.enable = true;

  programs.niri = {
    enable = true;
    package = pkgs.niri-unstable;

    settings = {
      hotkey-overlay.skip-at-startup = true;
      prefer-no-csd = true;
      cursor.hide-after-inactive-ms = 1000;

      spawn-at-startup = [
        { argv = [ "noctalia-shell" ]; }
      ]
      ++ (map (c: { argv = lib.splitString " " c; }) osConfig.startupCommands);

      overview = {
        backdrop-color = "#000000";
        workspace-shadow.enable = false;
      };

      layer-rules = [
        {
          matches = [ { namespace = "^noctalia-wallpaper*"; } ];
          place-within-backdrop = true;
        }
      ];

      window-rules = [
        {
          matches = [ { app-id = "swayimg"; } ];
          open-fullscreen = true;
        }
        {
          matches = [ { app-id = "peaclock"; } ];
          open-floating = true;
          opacity = 0.5;

          default-floating-position = {
            x = 0;
            y = 0;
            relative-to = "top-left";
          };

          default-window-height = {
            proportion = 1.0;
          };

          default-column-width = {
            proportion = 1.0;
          };
        }
      ];

      layout = {
        empty-workspace-above-first = true;
        background-color = "transparent";
      };

      binds = {
        "Mod+Ctrl+L".action.spawn = noctalia "lockScreen lock";
        "XF86AudioLowerVolume".action.spawn = noctalia "volume decrease";
        "XF86AudioRaiseVolume".action.spawn = noctalia "volume increase";
        "XF86AudioMute".action.spawn = noctalia "volume muteOutput";
        "Alt+F1".action.spawn = noctalia "launcher toggle";
        "Mod+Shift+Slash".action.show-hotkey-overlay = { };
        "Mod+Return".action.spawn = "alacritty";
        "Ctrl+Alt+T".action.spawn = "alacritty";
        "Mod+Apostrophe".action.spawn = "librewolf";
        "Mod+C".action.spawn = "${config.home.homeDirectory}/.peaclock.sh";
        "XF86AudioPlay".action.spawn = noctalia "media play";
        "XF86AudioPause".action.spawn = noctalia "media pause";
        "XF86AudioPrev".action.spawn = noctalia "media previous";
        "XF86AudioNext".action.spawn = noctalia "media next";
        "XF86AudioStop" = {
          action.close-window = { };
          repeat = false;
        };
        "Mod+Shift+Q" = {
          action.close-window = { };
          repeat = false;
        };
        "Mod+Tab" = {
          action.toggle-overview = { };
          repeat = false;
        };
        "Mod+Backslash" = {
          action.toggle-overview = { };
          repeat = false;
        };
        "Mod+Left".action.focus-column-left = { };
        "Mod+Down".action.focus-window-or-workspace-down = { };
        "Mod+Up".action.focus-window-or-workspace-up = { };
        "Mod+Right".action.focus-column-right = { };
        "Mod+H".action.focus-column-left = { };
        "Mod+J".action.focus-window-or-workspace-down = { };
        "Mod+K".action.focus-window-or-workspace-up = { };
        "Mod+L".action.focus-column-right = { };
        "Mod+Shift+Left".action.move-column-left = { };
        "Mod+Shift+Ctrl+Left".action.consume-or-expel-window-left = { };
        "Mod+Shift+Down".action.move-column-to-workspace-down = { };
        "Mod+Shift+Ctrl+Down".action.move-window-down-or-to-workspace-down = { };
        "Mod+Shift+Up".action.move-column-to-workspace-up = { };
        "Mod+Shift+Ctrl+Up".action.move-window-up-or-to-workspace-up = { };
        "Mod+Shift+Right".action.move-column-right = { };
        "Mod+Shift+Ctrl+Right".action.consume-or-expel-window-right = { };
        "Mod+Shift+H".action.move-column-left = { };
        "Mod+Shift+Ctrl+H".action.consume-or-expel-window-left = { };
        "Mod+Shift+J".action.move-column-to-workspace-down = { };
        "Mod+Shift+Ctrl+J".action.move-window-down-or-to-workspace-down = { };
        "Mod+Shift+K".action.move-column-to-workspace-up = { };
        "Mod+Shift+Ctrl+K".action.move-window-up-or-to-workspace-up = { };
        "Mod+Shift+L".action.move-column-right = { };
        "Mod+Shift+Ctrl+L".action.consume-or-expel-window-right = { };
        "Mod+Home".action.focus-column-first = { };
        "Mod+End".action.focus-column-last = { };
        "Mod+Shift+Home".action.move-column-to-first = { };
        "Mod+Shift+End".action.move-column-to-last = { };
        "Mod+A".action.focus-monitor-next = { };
        "Mod+S".action.focus-monitor-previous = { };
        "Mod+Shift+A".action.move-workspace-to-monitor-next = { };
        "Mod+Shift+S".action.move-workspace-to-monitor-previous = { };
        "Mod+Shift+Ctrl+A".action.move-column-to-monitor-next = { };
        "Mod+Shift+Ctrl+S".action.move-column-to-monitor-previous = { };
        "Mod+Page_Down".action.focus-monitor-next = { };
        "Mod+Page_Up".action.focus-monitor-previous = { };
        "Mod+Shift+Page_Down".action.move-workspace-to-monitor-next = { };
        "Mod+Shift+Page_Up".action.move-workspace-to-monitor-previous = { };
        "Mod+Shift+Ctrl+Page_Down".action.move-column-to-monitor-next = { };
        "Mod+Shift+Ctrl+Page_Up".action.move-column-to-monitor-previous = { };
        "Mod+D".action.focus-monitor-next = { };
        "Mod+R".action.switch-preset-column-width = { };
        "Mod+Shift+R".action.expand-column-to-available-width = { };
        "Mod+Ctrl+R".action.switch-preset-window-height = { };
        "Mod+Ctrl+Shift+R".action.reset-window-height = { };
        "Mod+F".action.maximize-column = { };
        "Mod+Shift+F".action.fullscreen-window = { };
        "Mod+E".action.center-column = { };
        "Mod+Shift+E".action.center-visible-columns = { };
        "Mod+Minus".action.set-column-width = "-10%";
        "Mod+Equal".action.set-column-width = "+10%";
        "Mod+Ctrl+Minus".action.set-window-height = "-10%";
        "Mod+Ctrl+Equal".action.set-window-height = "+10%";
        "Mod+Q".action.toggle-window-floating = { };
        "Mod+Space".action.switch-focus-between-floating-and-tiling = { };
        "Mod+W".action.toggle-column-tabbed-display = { };
        "Print".action.screenshot = { };
        "Ctrl+Print".action.screenshot-screen = { };
        "Alt+Print".action.screenshot-window = { };
        "Mod+Escape" = {
          allow-inhibiting = false;
          action.toggle-keyboard-shortcuts-inhibit = { };
        };
        "Mod+X".action.spawn = noctalia "sessionMenu toggle";
        "Ctrl+Alt+Delete".action.spawn = noctalia "sessionMenu toggle";
        "Mod+V".action.spawn = noctalia "launcher clipboard";
        "Mod+Period".action.spawn = noctalia "launcher emoji";
      };
    };
  };

  # INFO: to compare with default config
  # nix shell nixpkgs#json-diff -c bash -c "json-diff <(jq -S . ~/.config/noctalia/settings.json) <(noctalia-shell ipc call state all | jq -S .settings)"
  programs.noctalia-shell = {
    enable = true;

    settings = {
      colorSchemes = {
        useWallpaperColors = true;
        generationMethod = "vibrant";
      };
      bar = {
        barType = "floating";
        displayMode = "auto_hide";
        showOnWorkspaceSwitch = false;
        widgets = {
          left = [
            {
              id = "Launcher";
            }
            {
              id = "Clock";
            }
            {
              id = "MediaMini";
            }
          ];
          center = [
            {
              id = "AudioVisualizer";
              colorName = "primary";
              hideWhenIdle = true;
              width = 800 / osConfig.screenScale;
            }
          ];
          right = [
            {
              id = "Tray";
            }
            {
              id = "NotificationHistory";
            }
            {
              id = "Battery";
              displayMode = "graphic";
            }
            {
              id = "Volume";
            }
            {
              id = "Brightness";
            }
            {
              id = "SystemMonitor";
            }
            {
              id = "ControlCenter";
            }
          ];
        };
      };
      dock.enabled = false;
      appLauncher = {
        enableClipboardHistory = true;
        viewMode = "grid";
      };
      general = {
        avatarImage = lib.optionalAttrs (config.pfp != null) config.pfp;
        compactLockScreen = true;
        passwordChars = true;
        lockScreenBlur = 0.25;
        lockScreenTint = 0.25;
      };
      controlCenter.cards = [
        {
          enabled = true;
          id = "profile-card";
        }
        {
          enabled = true;
          id = "shortcuts-card";
        }
        {
          enabled = true;
          id = "weather-card";
        }
      ];
      calendar = {
        cards = [
          {
            enabled = true;
            id = "calendar-header-card";
          }
          {
            enabled = true;
            id = "calendar-month-card";
          }
        ];
      };
      nightLight = {
        enabled = true;
        autoSchedule = true;
      };
    };
  };
}
