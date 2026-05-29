{
  inputs,
  osConfig,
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
    file.".cache/noctalia/wallpapers.json" = lib.optionalAttrs (config.wallpaper != null) {
      text = builtins.toJSON {
        defaultWallpaper = config.wallpaper;
      };
    };

    persistence."/persist" = {
      directories = [
        ".config/noctalia"
        ".cache/noctalia"
      ];
    };
  };

  programs.fastfetch.enable = true;

  programs.niri = {
    enable = true;

    settings = {
      hotkey-overlay.skip-at-startup = true;
      prefer-no-csd = true;

      spawn-at-startup = [
        { argv = [ "noctalia-shell" ]; }
      ]
      ++ (map (c: { argv = lib.splitString " " c; }) osConfig.startupCommands);

      cursor.hide-after-inactive-ms = 1000;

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

      layout = {
        background-color = "transparent";
        preset-column-widths = [
          { proportion = 0.33333; }
          { proportion = 0.5; }
          { proportion = 0.66667; }
          { proportion = 1.0; }
        ];
        preset-window-heights = [
          { proportion = 0.33333; }
          { proportion = 0.5; }
          { proportion = 0.66667; }
          { proportion = 1.0; }
        ];
        default-column-width = {
          proportion = 1.0;
        };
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
        "Mod+apostrophe".action.spawn = "librewolf";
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
        "Mod+Shift+Left".action.consume-or-expel-window-left = { };
        "Mod+Shift+Ctrl+Left".action.move-column-left = { };
        "Mod+Shift+Down".action.move-window-down-or-to-workspace-down = { };
        "Mod+Shift+Ctrl+Down".action.move-column-to-workspace-down = { };
        "Mod+Shift+Up".action.move-window-up-or-to-workspace-up = { };
        "Mod+Shift+Ctrl+Up".action.move-column-to-workspace-up = { };
        "Mod+Shift+Right".action.consume-or-expel-window-right = { };
        "Mod+Shift+Ctrl+Right".action.move-column-right = { };
        "Mod+Shift+H".action.consume-or-expel-window-left = { };
        "Mod+Shift+Ctrl+H".action.move-column-left = { };
        "Mod+Shift+J".action.move-window-down-or-to-workspace-down = { };
        "Mod+Shift+Ctrl+J".action.move-column-to-workspace-down = { };
        "Mod+Shift+K".action.move-window-up-or-to-workspace-up = { };
        "Mod+Shift+Ctrl+K".action.move-column-to-workspace-up = { };
        "Mod+Shift+L".action.consume-or-expel-window-right = { };
        "Mod+Shift+Ctrl+L".action.move-column-right = { };
        "Mod+Home".action.focus-column-first = { };
        "Mod+End".action.focus-column-last = { };
        "Mod+Shift+Home".action.move-column-to-first = { };
        "Mod+Shift+End".action.move-column-to-last = { };
        "Mod+Page_Down".action.focus-workspace-down = { };
        "Mod+Page_Up".action.focus-workspace-up = { };
        "Mod+Shift+Page_Down".action.move-column-to-workspace-down = { };
        "Mod+Shift+Page_Up".action.move-column-to-workspace-up = { };
        "Mod+Shift+Ctrl+Page_Down".action.move-workspace-down = { };
        "Mod+Shift+Ctrl+Page_Up".action.move-workspace-up = { };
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
              id = "ActiveWindow";
            }
            {
              id = "MediaMini";
            }
          ];
          center = [
            {
              id = "Workspace";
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
      appLauncher.viewMode = "grid";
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
    };
  };
}
