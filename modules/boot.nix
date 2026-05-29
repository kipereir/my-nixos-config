{
  config,
  hostname,
  pkgs,
  ...
}:
{
  boot = {
    loader = {
      grub = {
        enable = true;
        efiSupport = config.hardware.efi;
        enableCryptodisk = true;
        useOSProber = true;
        device = "nodev";
      };

      timeout = 0;
      efi.canTouchEfiVariables = config.hardware.efi;
    };

    plymouth = {
      enable = true;
      theme = config.plymouth-theme;
      themePackages = with pkgs; [
        # NOTE: by default we would install all themes
        (adi1090x-plymouth-themes.override {
          selected_themes = [ config.plymouth-theme ];
        })
      ];
    };

    consoleLogLevel = 3;
    initrd.verbose = false;
    kernelParams = [
      "quiet"
      "splash"
      "udev.log_level=3"
      "systemd.show_status=auto"
    ];

    initrd = {
      systemd = {
        enable = true;

        extraBin.cryptsetup = "${pkgs.cryptsetup}/bin/cryptsetup";

        services.plymouth-start = {
          after = [ "systemd-modules-load.service" ];
          requires = [ "systemd-modules-load.service" ];
        };

        services.cryptroot-keyfile = {
          description = "Try LUKS keyfile unlock for cryptroot";

          wantedBy = [ "systemd-cryptsetup@cryptroot.service" ];
          before = [ "systemd-cryptsetup@cryptroot.service" ];

          wants = [ "dev-disk-by\\x2dpartlabel-disk\\x2dmain\\x2dboot.device" ];
          after = [ "dev-disk-by\\x2dpartlabel-disk\\x2dmain\\x2dboot.device" ];

          unitConfig = {
            DefaultDependencies = false;
            ConditionPathExists = "!/dev/mapper/cryptroot";
          };

          serviceConfig = {
            Type = "oneshot";
            RemainAfterExit = true;
          };

          script = ''
            mkdir -m 0755 -p /boot
            if mount -t vfat /dev/disk/by-partlabel/disk-main-boot /boot 2>/dev/null; then
              if [ -f /boot/${hostname}-nixos.key ]; then
                cryptsetup luksOpen /dev/disk/by-partlabel/disk-main-luks cryptroot \
                  --allow-discards \
                  --key-file /boot/${hostname}-nixos.key || true
              fi
              umount /boot
            fi
          '';
        };
      };

      availableKernelModules = [
        "dm_mod"
        "dm_crypt"
        "ext4"
        "btrfs"
        "vfat"
        "nls_cp437"
        "nls_iso8859-1"
      ];
    };
  };
}
