{ ... }:
{
  programs.bash = {
    enable = true;
    enableCompletion = true;

    shellAliases = {
      ll = "ls -alF";
      la = "ls -A";
      l = "ls -CF";
      ".." = "cd ..";
      tree = "tree --gitignore -aL 3";
    };

    initExtra = "bind 'set completion-ignore-case on'";
  };
}
