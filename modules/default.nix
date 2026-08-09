{ lib, users, ... }:
{
  imports = [
    ./disko.nix
    ./boot.nix
    ./impermanence.nix
    ./networking.nix
    ./nix-settings.nix
  ];

  options = {
    wheelUsers = lib.mkOption {
      type = with lib.types; listOf (enum users);
      default = [ ];
      description = "Users to be added to wheel group (sudoers).";
    };

    hardware = {
      disk = lib.mkOption {
        type = lib.types.strMatching "/dev/[a-z]+.*";
        description = "Target installation disk device.";
      };

      efi = lib.mkOption {
        type = lib.types.bool;
        description = "Whether to use EFI boot.";
      };

      ram = lib.mkOption {
        type = lib.types.strMatching "[0-9]+[G]$";
        description = "Swap partition size (should equal system RAM).";
      };

      system = lib.mkOption {
        type = lib.types.strMatching "[0-9]+[G]$";
        description = "System Btrfs volume size.";
      };
    };

    plymouth-theme = lib.mkOption {
      type = lib.types.enum [
        "abstract_ring"
        "circle_alt"
        "colorful_sliced"
      ];
      default = "abstract_ring";
      description = "Selected boot splash theme (https://github.com/adi1090x/plymouth-themes).";
    };
  };
}
