{ pkgs, hostname, ... }:
{
  imports = [
    ./.
    ./${hostname}_hw-config.nix
    ../modules/niri.nix
    ../modules/proxi.nix
  ];

  hardware = {
    efi = true;
    bluetooth.enable = true;
    opentabletdriver.enable = true;
    graphics = {
      enable = true;

      extraPackages = with pkgs; [
        intel-media-driver
        vpl-gpu-rt
        intel-compute-runtime
      ];
    };
  };

  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "iHD";
  };

  boot.kernelParams = [
    "i915.force_probe=!56a1"
    "xe.force_probe=56a1"
  ];

  wheelUsers = [ "daydreamer" ];
  plymouth-theme = "circle_alt";
  startupCommands = [ "otd-daemon" ];

  system.stateVersion = "25.05";
}
