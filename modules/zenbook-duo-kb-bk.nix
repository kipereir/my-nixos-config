{ inputs, pkgs, ... }:
{
  environment.systemPackages = [ inputs.zenbook-duo-kb-bk.packages.${pkgs.stdenv.system}.default ];

  services.udev.extraRules = ''
    SUBSYSTEM=="usb", ATTRS{idVendor}=="0b05", ATTRS{idProduct}=="1b2c", MODE="0660", GROUP="users"
  '';
}
