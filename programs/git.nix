{ config, ... }:
{
  programs.git = {
    enable = true;

    settings = {
      user = {
        name = config.git.name;
        email = config.git.email;
      };

      init.defaultBranch = "main";
      pull.rebase = true;
      push.autoSetupRemote = true;
      core.editor = "vim";

      alias = {
        hist = "log --pretty=format:'%C(yellow)[%ad]%C(reset) %C(green)[%h]%C(reset) | %C(red)%s %C(bold red){{%an}}%C(reset) %C(blue)%d%C(reset)' --graph --date=short";
      };
    };
  };
}
