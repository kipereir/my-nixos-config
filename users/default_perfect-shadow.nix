{ lib, pkgs, ... }:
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
}
