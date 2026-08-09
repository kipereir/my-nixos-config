{ inputs, lib, ... }:
{
  imports = [
    ./.
    ../programs/noctalia.nix
    ../programs/my-vm-launcher.nix
  ];

  wallpaper = ../assets/wallpapers/alphacoders-1026346_retro-wave-dream_by_visualdon.jpg;
  pfp = ../assets/twitter-1561125464369795073_RidiculouslyDetailedMoonPictureInFull_by_AJamesMcCarthy_edited.png;
  cursor-color = "pop";
  catppuccin = {
    flavor = "mocha";
    accent = "peach";
  };

  programs.noctalia-shell.settings = {
    idle.enabled = false;
    location.name = "Waterloo, ON";
    nightLight.enabled = lib.mkForce false;
  };

  programs.niri.settings = {
    spawn-at-startup = [
      {
        argv = [
          "bash"
          "-c"
          "/home/its-movie-time/.launch-proxi.sh"
        ];
      }
    ];

    window-rules = [
      {
        matches = [ { app-id = "librewolf"; } ];
        open-fullscreen = true;
      }
      {
        matches = [ { app-id = "electron"; } ];
        default-floating-position = {
          x = 30;
          y = 30;
          relative-to = "bottom-right";
        };
      }
    ];

    layout = {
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
  };

  xdg.desktopEntries = {
    proxi = {
      type = "Application";
      icon = "${inputs.proxi}/build/icon.png";
      exec = "env XDG_SESSION_TYPE=wayland proxi";
      genericName = "Remote Mouse";
      name = "Proxi";
      terminal = false;
      categories = [
        "Network"
        "RemoteAccess"
      ];
    };
  };

  home = {
    file = {
      ".launch-proxi.sh" = {
        text = ''
          sleep 5
          env XDG_SESSION_TYPE=wayland proxi
        '';

        executable = true;
      };

      ".config/proxi/config.yaml" = {
        text = ''
          mouseSensitivity: 1.0

          scrollSensitivity: 1.0

          shortcuts:
            - title: Apps
              color: "#F66187"
              target: "noctalia-shell ipc call launcher toggle"

            - title: Movies
              color: "#E47C5A"
              target: "librewolf https://fmhy.net/video#:~:text=Auto-Next"

            - title: ▶️ / ⏸️
              color: "#E4C15A"
              target: "noctalia-shell ipc call media playPause"

            - title: Power
              color: "#E0587B"
              target: "noctalia-shell ipc call sessionMenu toggle"
        '';
      };
    };

    stateVersion = "25.05";
  };
}
