{ hostname, ... }:
let
  scale = 4;
in
{
  imports = [
    ./.
    ./${hostname}_hw-config.nix
    ../modules/disko.nix
    ../modules/niri.nix
    ../modules/proxi.nix
  ];

  hardware = {
    disk = "/dev/nvme0n1";
    ram = "16G";
    system = "40G";
    efi = true;
  };

  networking.firewall = {
    allowedTCPPorts = [ 3847 ];
    allowedUDPPorts = [ 3847 ];
  };

  autoLogin = "its-movie-time";
  wheelUsers = [ "its-movie-time" ];
  plymouth-theme = "colorful_sliced";
  screenScale = scale;
  startupCommands = [
    "wlr-randr --output HDMI-A-1 --mode 3840x2160 --scale ${builtins.toString scale}"
    "env XDG_SESSION_TYPE=wayland proxi"
  ];

  system.stateVersion = "25.05";
}
