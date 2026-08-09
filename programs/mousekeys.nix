{
  lib,
  pkgs,
  config,
  ...
}:
let
  home = config.home.homeDirectory;
in
lib.mkIf config.programs.noctalia-shell.enable {
  programs.niri.settings = {
    spawn-at-startup = [ { argv = [ "dotoold" ]; } ];
    binds = {
      "KP_Home".action.spawn = lib.splitString " " "${home}/.dotool.sh mousemove -10 -10";
      "KP_Up".action.spawn = lib.splitString " " "${home}/.dotool.sh mousemove 0 -10";
      "KP_Prior".action.spawn = lib.splitString " " "${home}/.dotool.sh mousemove 10 -10";
      "KP_Left".action.spawn = lib.splitString " " "${home}/.dotool.sh mousemove -10 0";
      "KP_Right".action.spawn = lib.splitString " " "${home}/.dotool.sh mousemove 10 0";
      "KP_End".action.spawn = lib.splitString " " "${home}/.dotool.sh mousemove -10 10";
      "KP_Down".action.spawn = lib.splitString " " "${home}/.dotool.sh mousemove 0 10";
      "KP_Next".action.spawn = lib.splitString " " "${home}/.dotool.sh mousemove 10 10";
      "Ctrl+KP_Home".action.spawn = lib.splitString " " "${home}/.dotool.sh mousemove -50 -50";
      "Ctrl+KP_Up".action.spawn = lib.splitString " " "${home}/.dotool.sh mousemove 0 -50";
      "Ctrl+KP_Prior".action.spawn = lib.splitString " " "${home}/.dotool.sh mousemove 50 -50";
      "Ctrl+KP_Left".action.spawn = lib.splitString " " "${home}/.dotool.sh mousemove -50 0";
      "Ctrl+KP_Right".action.spawn = lib.splitString " " "${home}/.dotool.sh mousemove 50 0";
      "Ctrl+KP_End".action.spawn = lib.splitString " " "${home}/.dotool.sh mousemove -50 50";
      "Ctrl+KP_Down".action.spawn = lib.splitString " " "${home}/.dotool.sh mousemove 0 50";
      "Ctrl+KP_Next".action.spawn = lib.splitString " " "${home}/.dotool.sh mousemove 50 50";
      "KP_Begin".action.spawn = lib.splitString " " "${home}/.dotool.sh click left";
      "Ctrl+KP_Begin".action.spawn = lib.splitString " " "${home}/.dotool.sh click left";
      "KP_Insert".action.spawn = lib.splitString " " "${home}/.dotool.sh buttondown left";
      "KP_Delete".action.spawn = lib.splitString " " "${home}/.dotool.sh buttonup left";
      "Alt+KP_Begin".action.spawn = lib.splitString " " "${home}/.dotool.sh click right";
      "Alt+KP_Insert".action.spawn = lib.splitString " " "${home}/.dotool.sh buttondown right";
      "Alt+KP_Delete".action.spawn = lib.splitString " " "${home}/.dotool.sh buttonup right";
      "Ctrl+Alt+KP_Left".action.spawn = lib.splitString " " "${home}/.dotool.sh hwheel -1";
      "Ctrl+Alt+KP_Right".action.spawn = lib.splitString " " "${home}/.dotool.sh hwheel 1";
      "Ctrl+Alt+KP_Up".action.spawn = lib.splitString " " "${home}/.dotool.sh wheel 1";
      "Ctrl+Alt+KP_Down".action.spawn = lib.splitString " " "${home}/.dotool.sh wheel -1";
      "Mod+G".action.spawn = "wl-kbptr";
    };
  };

  home = {
    packages = with pkgs; [
      wl-kbptr
      dotool
    ];

    file.".dotool.sh" = {
      text = ''
        #!/usr/bin/env bash
        echo "$@" | dotoolc
      '';
      executable = true;
    };
  };
}
