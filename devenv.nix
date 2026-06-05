{ pkgs, ... }:
{
  packages = with pkgs; [
    ripgrep
    sops
    age
    ssh-to-age
  ];

  languages.nix = {
    enable = true;
    lsp.package = pkgs.nil;
  };

  treefmt = {
    enable = true;
    config.programs = {
      nixfmt.enable = true;
    };
  };

  git-hooks.hooks.treefmt.enable = true;
}
