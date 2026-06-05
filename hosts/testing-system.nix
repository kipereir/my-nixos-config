{ hostname, ... }:
{
  imports = [
    ./.
    ./${hostname}_hw-config.nix
  ];

  hardware = {
    disk = "/dev/vda";
    ram = "8G";
    system = "20G";
    efi = true;
  };

  system.stateVersion = "25.05";
}
