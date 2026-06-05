{
  pkgs,
  lib,
  config,
  users,
  ...
}:
{
  imports = [
    {
      options = {
        startupCommands = lib.mkOption {
          type = with lib.types; listOf str;
          default = [ ];
          description = "Run by graphical shell after login.";
        };

        screenScale = lib.mkOption {
          type = lib.types.numbers.between 0 10;
          default = 1;
          description = "Fractional scaling for all Wayland outputs.";
        };

        autoLogin = lib.mkOption {
          type = with lib.types; nullOr (enum users);
          default = null;
          description = "Autologin user.";
        };
      };
    }
  ];

  environment.systemPackages = [ pkgs.wlr-randr ];

  programs.niri = {
    enable = true;
    package = pkgs.niri-unstable;
  };

  services.keyd = {
    enable = true;

    keyboards = {
      default = {
        # NOTE: what goes into the [id] section, here we select all keyboards
        ids = [ "*" ];
        settings = {
          main = {
            leftmeta = "overload(meta, A-f1)";
            rightmeta = "overload(meta, A-f1)";
            compose = "overload(meta, A-f1)";
            scrolllock = "compose";
            pause = "escape";
          };
        };
      };
    };
  };

  services.greetd = {
    enable = true;

    settings = {
      default_session = {
        command = "${pkgs.tuigreet}/bin/tuigreet --time --cmd niri";
        user = "greeter";
      };
    }
    // lib.optionalAttrs (config.autoLogin != null) {
      initial_session = {
        command = "${pkgs.niri}/bin/niri";
        user = config.autoLogin;
      };
    };
  };
}
