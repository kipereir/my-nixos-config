{
  pkgs,
  lib,
  osConfig,
  config,
  ...
}:
let
  getCursor =
    {
      url,
      hash,
      name,
    }:
    {
      gtk.enable = true;
      x11.enable = true;
      name = name;
      package = pkgs.runCommand "moveUp" { } ''
        mkdir -p $out/share/icons
        ln -s ${
          pkgs.fetchzip {
            url = url;
            hash = hash;
          }
        } $out/share/icons/${name}
      '';
    };
  # INFO: to get hash:
  # hash=$(nix-prefetch-url --unpack "$url")
  # nix hash convert --hash-algo sha256 "$hash"
  fuchsia-cursors = {
    "fuchsia" = getCursor {
      url = "https://github.com/ful1e5/fuchsia-cursor/releases/download/v2.0.1/Fuchsia.tar.xz";
      hash = "sha256-TuhU8UFo0hbVShqsWy9rTKnMV8/WHqsxmpqWg1d9f84=";
      name = "Fuchsia";
    };
    "amber" = getCursor {
      url = "https://github.com/ful1e5/fuchsia-cursor/releases/download/v2.0.1/Fuchsia-Amber.tar.xz";
      hash = "sha256-EtUxqAtMqvfQwrlA90Qcm8ffThD1OAmOSeFECF1uwrE=";
      name = "Fuchsia-Amber";
    };
    "red" = getCursor {
      url = "https://github.com/ful1e5/fuchsia-cursor/releases/download/v2.0.1/Fuchsia-Red.tar.xz";
      hash = "sha256-YkOXzVxlEU22n1Zta7plAkvUEcPoTBXdGjew9Dl5vP0=";
      name = "Fuchsia-Red";
    };
    "pop" = getCursor {
      url = "https://github.com/ful1e5/fuchsia-cursor/releases/download/v2.0.1/Fuchsia-Pop.tar.xz";
      hash = "sha256-rjeDa/hRZVOS8XeTWEG0Uzf3nTWPd2leWQ2krQFVKks=";
      name = "Fuchsia-Pop";
    };
  };
in
{
  imports = [
    {
      options.cursor-color = lib.mkOption {
        type = with lib.types; nullOr str;
        default = null;
        description = "Choose from https://github.com/ful1e5/fuchsia-cursor or https://github.com/catppuccin/cursors";
      };
    }
  ];

  home.pointerCursor = {
    enable = true;
    size = 24 * osConfig.screenScale;
  }
  // lib.optionalAttrs (
    config.cursor-color != null && builtins.hasAttr config.cursor-color fuchsia-cursors
  ) fuchsia-cursors."${config.cursor-color}";

  catppuccin.cursors = lib.optionalAttrs (config.cursor-color != null) {
    enable = !builtins.hasAttr config.cursor-color fuchsia-cursors;
    accent = config.cursor-color;
  };
}
