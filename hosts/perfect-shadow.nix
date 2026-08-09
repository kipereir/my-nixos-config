{
  pkgs,
  hostname,
  lib,
  ...
}:
{
  imports = [
    ./.
    ./${hostname}_hw-config.nix
    ../modules/niri.nix
    ../modules/zenbook-duo-kb-bk.nix
  ];

  hardware = {
    efi = true;
    bluetooth.enable = true;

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

  boot = {
    # NOTE: in order to set charge thresholds at boot https://linrunner.de/tlp/faq/battery.html#faq-asus-threshold-not-set-on-boot
    kernelModules = [ "asus_wmi" ];

    kernelParams = [
      "i915.force_probe=!7d55"
      "xe.force_probe=7d55"
    ];
  };

  services = {
    tlp = {
      enable = true;
      settings.STOP_CHARGE_THRESH_BAT0 = 80;
    };

    upower.enable = true;
    openssh.settings.PasswordAuthentication = lib.mkForce false;
  };

  wheelUsers = [ "daydreamer" ];
  plymouth-theme = "abstract_ring";
  startupCommands = [ "wlr-randr --output eDP-2 --off" ];

  system.stateVersion = "25.05";
}
