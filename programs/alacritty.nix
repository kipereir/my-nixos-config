{ pkgs, ... }:
{
  programs.alacritty = {
    enable = true;

    settings = {
      window.opacity = 0.8;
      font.normal = {
        family = "VictorMono Nerd Font";
      };
    };
  };

  catppuccin.alacritty.enable = true;

  fonts.fontconfig.enable = true;

  home.packages = with pkgs; [ nerd-fonts.victor-mono ];
}
