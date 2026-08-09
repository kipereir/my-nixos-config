{
  lib,
  inputs,
  pkgs,
  users,
  ...
}:
{
  environment.systemPackages = [
    inputs.proxi.packages.${pkgs.stdenv.hostPlatform.system}.default
    pkgs.ydotool
  ];

  users.users = lib.genAttrs users (u: {
    extraGroups = lib.mkAfter [
      "uinput"
      "input"
    ];
  });

  hardware.uinput.enable = true;

  boot.kernelModules = [ "uinput" ];

  services.udev.extraRules = ''
    KERNEL=="uinput", MODE="0660", GROUP="uinput", OPTIONS+="static_node=uinput"
  '';

  users.groups.uinput = { };
}
