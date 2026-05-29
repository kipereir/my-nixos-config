{
  lib,
  config,
  hostname,
  ...
}:
{
  disko.devices = {
    disk.main = {
      device = config.hardware.disk;
      type = "disk";

      content = {
        type = "gpt";

        partitions = {
          boot = {
            size = "512M";
            type = "EF00";

            content = {
              type = "filesystem";
              format = "vfat";
              mountpoint = "/boot";
              mountOptions = [ "umask=0077" ];
            };
          };

          luks = {
            size = "100%";

            content = {
              type = "luks";
              name = "cryptroot";

              settings.allowDiscards = true;

              additionalKeyFiles = [ "/boot/${hostname}-nixos.key" ];

              content = {
                type = "lvm_pv";
                vg = "nixos";
              };
            };
          };
        }
        // lib.optionalAttrs (!config.hardware.efi) {
          boot-grub = {
            size = "1M";
            type = "EF02";
          };
        };
      };
    };

    lvm_vg.nixos = {
      type = "lvm_vg";

      lvs = {
        swap = {
          size = config.hardware.ram;

          content = {
            type = "swap";
            resumeDevice = true;
          };
        };

        system = {
          size = config.hardware.system;

          content = {
            type = "btrfs";
            extraArgs = [ "-f" ];

            subvolumes = lib.genAttrs [ "root" "nix" ] (v: {
              mountpoint = "/${lib.optionalString (v != "root") v}";

              mountOptions = [
                "compress=zstd"
                "noatime"
                "subvol=${v}"
              ];
            });
          };
        };

        persist = {
          size = "100%FREE";

          content = {
            type = "filesystem";
            format = "ext4";
            mountpoint = "/persist";
            mountOptions = [
              "defaults"
              "noatime"
            ];
          };
        };
      };
    };
  };

  fileSystems."/persist".neededForBoot = true;
}
