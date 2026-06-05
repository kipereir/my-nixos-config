{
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

  hardware.efi = true;
  hardware.bluetooth.enable = true;

  # NOTE: in order to set charge thresholds at boot https://linrunner.de/tlp/faq/battery.html#faq-asus-threshold-not-set-on-boot
  boot.kernelModules = [ "asus_wmi" ];

  services.tlp = {
    enable = true;
    settings.STOP_CHARGE_THRESH_BAT0 = 80;
  };
  services.upower.enable = true;
  services.openssh.settings.PasswordAuthentication = lib.mkForce false;

  wheelUsers = [ "daydreamer" ];
  plymouth-theme = "abstract_ring";
  startupCommands = [
    "wlr-randr --output eDP-2 --off"
  ];

  system.stateVersion = "25.05";
}
