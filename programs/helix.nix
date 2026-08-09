{ pkgs, ... }:
{
  home.packages = [ pkgs.lazygit ];

  programs.helix = {
    enable = true;
    defaultEditor = true;

    settings = {
      editor = {
        mouse = false;
        trim-final-newlines = true;
        trim-trailing-whitespace = true;

        statusline = {
          center = [
            "version-control"
            "spacer"
            "spacer"
            "total-line-numbers"
            "spacer"
            "position-percentage"
          ];

          mode = {
            normal = "🚽";
            insert = "💩";
            select = "🧻";
          };
        };
      };

      keys.normal = {
        C-g = [
          ":write-all"
          ":new"
          ":insert-output lazygit"
          ":buffer-close!"
          ":redraw"
          ":reload-all"
        ];

        space = {
          t = [
            ":write-all"
            ":insert-output treefmt"
            "delete_selection_noyank"
            ":reload-all"
          ];
        };

        z = {
          s = ":toggle soft-wrap.enable";
          w = ":toggle whitespace.render all none";
        };
      };
    };
  };
}
