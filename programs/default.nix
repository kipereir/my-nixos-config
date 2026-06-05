{ lib, config, ... }:
{
  imports = [
    ./bash.nix
    ./git.nix
    ./helix.nix
  ];

  options = {
    git = {
      name = lib.mkOption {
        type = lib.types.str;
        default = config.home.username;
        description = "Git name.";
      };

      email = lib.mkOption {
        type = lib.types.str;
        default = "";
        description = "Github account email.";
      };
    };
  };
}
