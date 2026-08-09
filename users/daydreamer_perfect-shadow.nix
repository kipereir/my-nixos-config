{ lib, ... }:
{
  vm = {
    ram = 8;
    vram = 4;
  };

  programs.alacritty.settings.window.opacity = lib.mkForce 0.2;

  programs.helix = {
    themes = {
      ayu_transparent = {
        inherits = "ayu_evolve";
        "ui.background" = { };
      };
    };

    settings.theme = "ayu_transparent";
  };

  home = {
    file = {
      ".cache/noctalia/wallpapers.json" = {
        text =
          let
            wall1 = ../assets/wallpapers/alphacoders-905217_soul-eater_by_AtsushiOhkubo_cropped.png;
            wall2 = ../assets/wallpapers/alphacoders-905217_soul-eater_by_AtsushiOhkubo_cropped+reflected.png;
          in
          builtins.toJSON {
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
    };
  };
}
