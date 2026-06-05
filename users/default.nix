{ pkgs, ... }:
{
  imports = [ ../programs ];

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
        directories = [
          ".ssh"
          ".gnupg"
          ".config/nixpkgs"
          ".local/share/nix"
          ".local/state/nix"
          "files"
          "media"
          "projects"
        ];

        files = [ ];
      };
    };

    xdg.enable = true;
  };
}
