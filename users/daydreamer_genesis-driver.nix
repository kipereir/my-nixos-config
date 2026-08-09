{
  lib,
  pkgs,
  config,
  ...
}:
{
  imports = [ ../programs/mousekeys.nix ];

  programs.helix = {
    themes = {
      latte_transparent = {
        inherits = "catppuccin_latte";
        "ui.background" = { };
      };
      frappe_transparent = {
        inherits = "catppuccin_frappe";
        "ui.background" = { };
      };
    };

    settings.theme = "frappe_transparent";
  };

  programs.bash.initExtra = ''
    unalias noreswitch
    noreswitch() {
      sudo nixos-rebuild switch --flake .
      /home/daydreamer/.config/noctalia/syncTheme.sh 1
    }
  '';

  programs.niri.settings.spawn-at-startup = [
    {
      argv = [
        "bash"
        "-c"
        "/home/daydreamer/.config/noctalia/syncTheme.sh"
      ];
    }
  ];

  programs.noctalia-shell.settings = {
    wallpaper.linkLightAndDarkWallpapers = false;

    templates.activeTemplates = [
      {
        enabled = true;
        id = "niri";
      }
    ];

    hooks = {
      enabled = true;
      darkModeChange = "/home/daydreamer/.config/noctalia/toggleTheme.sh $1";
    };

    colorSchemes.schedulingMode = "location";
    idle.enabled = true;
  };

  gtk = {
    enable = true;

    theme = {
      package = pkgs.adw-gtk3;
      name = "adw-gtk3";
    };

    gtk4.theme = config.gtk.theme;
  };

  home = {
    activation.patchColorschemes = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      mv /home/daydreamer/.config/alacritty/alacritty.toml /home/daydreamer/.config/alacritty/base_config.toml
      cp /home/daydreamer/.config/alacritty/base_config.toml /home/daydreamer/.config/alacritty/lightheme.toml
      chmod 644 /home/daydreamer/.config/alacritty/lightheme.toml
      cat <<EOF >> /home/daydreamer/.config/alacritty/lightheme.toml

      [general]
      import = ["${pkgs.alacritty-theme.catppuccin_latte}"]
      EOF
      cp /home/daydreamer/.config/alacritty/base_config.toml /home/daydreamer/.config/alacritty/darktheme.toml
      chmod 644 /home/daydreamer/.config/alacritty/darktheme.toml
      cat <<EOF >> /home/daydreamer/.config/alacritty/darktheme.toml

      [general]
      import = ["${pkgs.alacritty-theme.catppuccin_frappe}"]
      EOF
      cp /home/daydreamer/.config/alacritty/darktheme.toml /home/daydreamer/.config/alacritty/alacritty.toml

      mv /home/daydreamer/.config/helix/config.toml /home/daydreamer/.config/helix/base_config.toml
      cp /home/daydreamer/.config/helix/base_config.toml /home/daydreamer/.config/helix/config.toml
      chmod 644 /home/daydreamer/.config/helix/config.toml
    '';

    file = {
      ".config/noctalia/syncTheme.sh" = {
        text = ''
          #!/usr/bin/env bash
          sleep ''${1:-5}; dark=$(noctalia-shell ipc call state all | jq -r '.settings.colorSchemes.darkMode')
          /home/daydreamer/.config/noctalia/toggleTheme.sh $dark
        '';

        executable = true;
      };

      ".config/noctalia/toggleTheme.sh" = {
        text = ''
          #!/usr/bin/env bash
          if [ "$1" == false ]; then
            cp -f /home/daydreamer/.config/alacritty/lightheme.toml /home/daydreamer/.config/alacritty/alacritty.toml
            sed -i 's/frappe_transparent/latte_transparent/' /home/daydreamer/.config/helix/config.toml
            dconf write /org/gnome/desktop/interface/gtk-theme "'adw-gtk3'"
          else
            cp -f /home/daydreamer/.config/alacritty/darktheme.toml /home/daydreamer/.config/alacritty/alacritty.toml
            sed -i 's/latte_transparent/frappe_transparent/' /home/daydreamer/.config/helix/config.toml
            dconf write /org/gnome/desktop/interface/gtk-theme "'adw-gtk3-dark'"
          fi
          pkill -USR1 hx
        '';

        executable = true;
      };

      ".cache/noctalia/wallpapers.json" = {
        text =
          let
            wall1 = ../assets/wallpapers/pixiv-107085537_arona_by_kaka-23381353_cropped.jpg;
            wall2 = ../assets/wallpapers/pixiv-107348654_plana_by_kaka-23381353_cropped.jpg;
          in
          builtins.toJSON {
            defaultWallpaper = wall1;
            wallpapers = {
              DP-1 = {
                dark = wall2;
                light = wall1;
              };
            };
          };
      };
    };
  };
}
