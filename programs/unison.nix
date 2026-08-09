{
  config,
  hostname,
  pkgs,
  ...
}:
{
  home = {
    packages = [ pkgs.unison ];

    file.".unison/raid.prf" = {
      text = ''
        root = /persist/home/${config.home.username}
        root = /run/media/${config.home.username}/central-access/unison/${config.home.username}
        auto = true

        path = .ssh
        path = .gnupg
        path = files
        path = media
        path = projects

        ignore = Name .devenv
        ignore = Name node_modules
        ignore = Name __pycache__

        backup = Name *
        backuplocation = central
        backupdir = /run/media/${config.home.username}/central-access/unison/${config.home.username}/backups
        maxbackups = 2

        moves-experimental = true
        mountpoint = files/keys/${hostname}-nixos.key
      '';
    };

    persistence."/persist" = {
      directories = [ ".unison" ];
    };
  };
}
