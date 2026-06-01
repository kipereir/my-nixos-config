{ inputs, ... }:
{
  imports = [
    ./.
    ../programs/noctalia.nix
  ];

  wallpaper = ../assets/wallpapers/alphacoders-1026346_retro-wave-dream_by_visualdon.jpg;

  pfp = ../assets/twitter-1561125464369795073_RidiculouslyDetailedMoonPictureInFull_by_AJamesMcCarthy_edited.png;

  cursor-color = "pop";

  catppuccin.flavor = "mocha";

  programs.noctalia-shell.settings = {
    idle.enabled = false;
    location.name = "Waterloo, ON";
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
  };

  xdg.desktopEntries = {
    proxi = {
      categories = [
        "Network"
        "RemoteAccess"
      ];
      type = "Application";
      icon = "${inputs.proxi}/build/icon.png";
      exec = "env XDG_SESSION_TYPE=wayland proxi";
      genericName = "Remote Mouse";
      name = "Proxi";
      terminal = false;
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
