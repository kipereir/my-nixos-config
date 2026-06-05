{
  inputs,
  pkgs,
  lib,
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
    ./.
    ../programs/noctalia.nix
  ];

  git = {
    name = "Kyle Pereira";
    email = "kipereir@uwaterloo.ca";
  };

  pfp = ../assets/soul-eater-sun_by_AtsushiOhkubo.png;
  cursor-color = "dark";

  catppuccin.autoEnable = false;

  programs.alacritty.settings.window.opacity = lib.mkForce 0.2;

  programs.librewolf.policies.Preferences = {
    "privacy.resistFingerprinting" = false;
    "privacy.fingerprintingProtection" = true;
    "privacy.fingerprintingProtection.overrides" = "+AllTargets,-CSSPrefersColorScheme";
  };

  programs.helix = {
    themes = {
      ayu_transparent = {
        inherits = "ayu_evolve";
        "ui.background" = { };
      };
    };

    settings.theme = "ayu_transparent";
  };

  programs.noctalia-shell.settings = {
    idle = {
      enabled = true;
      screenOffTimeout = 150;
      screenOffCommand = "zenbook-duo-kb-bk 0";
      lockTimeout = 180;
      lockCommand = "systemctl suspend-then-hibernate";
    };

    brightness = {
      enforceMinimum = true;

      backlightDeviceMappings = [
        {
          device = "/sys/class/backlight/intel_backlight";
          output = "eDP-1";
        }
        {
          device = "/sys/class/backlight/card1-eDP-2-backlight";
          output = "eDP-2";
        }
      ];
    };

    bar.monitors = [ "eDP-1" ];
    location.name = "Waterloo, ON";
    colorSchemes.generationMethod = lib.mkForce "rainbow";
    general.showHibernateOnLockScreen = true;
  };

  programs.niri.settings = {
    # TODO: still waiting on https://github.com/niri-wm/niri/pull/1856
    # inputs = { }
    switch-events.lid-close.action.spawn = [
      "bash"
      "-c"
      "noctalia-shell ipc call lockScreen lock; zenbook-duo-kb-bk 0; systemctl suspend-then-hibernate"
    ];

    window-rules = [
      {
        matches = [ { app-id = "zen"; } ];
        open-fullscreen = true;
      }
    ];

    outputs = {
      "eDP-1" = {
        position = {
          x = 1536;
          y = 0;
        };
      };

      "eDP-2" = {
        position = {
          x = 1536;
          y = 960;
        };
      };
    };

    binds = {
      "Mod+F1".action.spawn = noctalia "volume muteOutput";
      "Mod+F2".action.spawn = noctalia "volume decrease";
      "Mod+F3".action.spawn = noctalia "volume increase";
      "Mod+F4".action.spawn = [ "zenbook-duo-kb-bk" ];
      "Mod+F5".action.spawn = noctalia "brightness decrease";
      "Mod+F6".action.spawn = noctalia "brightness increase";
      "Mod+F7".action.spawn = noctalia "settings openTab display";
      "Mod+F8".action.spawn = noctalia "settings openTab connections";
      "Mod+F9".action.spawn = noctalia "volume muteInput";
      "Mod+F10".action.spawn = noctalia "bluetooth toggle";
      "Mod+F11".action.spawn = noctalia "launcher emoji";
      "Mod+F12".action.spawn = noctalia "settings toggle";
    };
  };

  systemd.user.services.watch-duo-monitors = {
    Unit = {
      Description = "Automatically toggle bottom monitor on keyboard disconnect";
      After = [ "graphical-session.target" ];
      PartOf = [ "graphical-session.target" ];
    };

    Service = {
      ExecStart = pkgs.writeShellScript "watch-duo-monitors" ''
        #!/usr/bin/env bash
        set -euo pipefail
        current_state="unknown"

        apply_state() {
            local desired

            if lsusb | grep -q "0b05:1b2c"; then
                desired="off"
            else
                desired="on"
            fi

            [[ "$desired" == "$current_state" ]] && return

            current_state=$desired
            echo "Setting state to $desired"

            case "$desired" in
                off)
                    wlr-randr --output eDP-2 --off
                    ;;
                on)
                    wlr-randr --output eDP-2 --on
                    ;;
            esac
        }

        udevadm monitor --udev --subsystem-match=usb --property | while read -r line; do
          if echo "$line" | grep "b05/1b2c" ; then
            apply_state
          fi
        done
      '';

      Restart = "always";
      RestartSec = 5;
      Environment = "WAYLAND_DISPLAY=wayland-1";
    };

    Install = {
      WantedBy = [ "default.target" ];
    };
  };

  home = {
    packages = [ inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default ];

    file.".cache/noctalia/wallpapers.json" = {
      text =
        let
          wall1 = ../assets/wallpapers/alphacoders-905217_soul-eater_by_AtsushiOhkubo_cropped.png;
          wall2 = ../assets/wallpapers/alphacoders-905217_soul-eater_by_AtsushiOhkubo_cropped+reflected.png;
        in
        builtins.toJSON {
          defaultWallpaper = wall1;
          wallpapers = {
            eDP-1 = {
              dark = wall1;
              light = wall1;
            };
            eDP-2 = {
              dark = wall2;
              light = wall2;
            };
          };
        };
    };

    persistence."/persist" = {
      directories = [ ".config/zen" ];
    };

    stateVersion = "25.05";
  };
}
