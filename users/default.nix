{
  hostname,
  lib,
  pkgs,
  ...
}:
{
  imports = [
    ../programs
  ]
  ++ lib.optionals (builtins.pathExists ./default_${hostname}.nix) [
    ./default_${hostname}.nix
  ];

  config = {
    programs.home-manager.enable = true;

    home = {
      packages = with pkgs; [
        ripgrep
        devenv
        yazi
        fd
        bat
        eza
        jq
        unzip
        zip
      ];

      persistence."/persist" = {
        files = [ ];
        directories = [
          ".ssh"
          ".gnupg"
          ".config/nixpkgs"
          ".local/share/nix"
          ".local/state/nix"
          "files"
          "immobile"
          "media"
          "projects"
        ];
      };
    };

    xdg.enable = true;
  };
}
