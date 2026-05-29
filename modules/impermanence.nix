{ pkgs, ... }:
{
  boot.initrd.systemd = {
    extraBin.btrfs = "${pkgs.btrfs-progs}/bin/btrfs";

    services.erase-darlings = {
      description = "Rollback root Btrfs subvolume";

      wantedBy = [ "initrd.target" ];

      requires = [ "dev-nixos-system.device" ];
      after = [ "dev-nixos-system.device" ];

      before = [ "sysroot.mount" ];

      unitConfig.DefaultDependencies = false;

      serviceConfig = {
        Type = "oneshot";
        RemainAfterExit = true;
      };

      script = ''
        mkdir -p /btrfs_tmp
        mount -t btrfs -o defaults /dev/nixos/system /btrfs_tmp

        if [ -d /btrfs_tmp/root ]; then
          timestamp=$(date +%Y%m%d-%H%M%S)
          btrfs subvolume snapshot /btrfs_tmp/root /btrfs_tmp/root-old-$timestamp
        fi

        delete_subvolume_recursively() {
          IFS=$'\n'
          for i in $(btrfs subvolume list -o "$1" | cut -f 9- -d ' '); do
            delete_subvolume_recursively "/btrfs_tmp/$i"
          done
          btrfs subvolume delete "$1"
        }

        if btrfs subvolume show /btrfs_tmp/root > /dev/null 2>&1; then
          delete_subvolume_recursively "/btrfs_tmp/root"
        fi

        for i in $(ls -1d /btrfs_tmp/root-old-* 2>/dev/null | sort | head -n -10); do
          btrfs subvolume delete "$i"
        done

        btrfs subvolume create /btrfs_tmp/root

        umount /btrfs_tmp
        rmdir /btrfs_tmp
      '';
    };
  };

  environment.persistence."/persist" = {
    hideMounts = true;

    directories = [
      "/var/log"
      "/var/lib/nixos"
      "/var/lib/systemd"
      "/var/lib/bluetooth"
      "/etc/NetworkManager/system-connections"
    ];

    files = [
      "/etc/machine-id"
      "/etc/ssh/ssh_host_ed25519_key"
      "/etc/ssh/ssh_host_ed25519_key.pub"
      "/etc/ssh/ssh_host_rsa_key"
      "/etc/ssh/ssh_host_rsa_key.pub"
    ];
  };
}
