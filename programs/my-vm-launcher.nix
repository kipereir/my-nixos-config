{ config, lib, ... }:
{
  imports = [
    {
      options = {
        vm = {
          cores = lib.mkOption {
            type = lib.types.int;
            default = 8;
            description = "Default CPU cores for my-vm-launcher VMs.";
          };

          ram = lib.mkOption {
            type = lib.types.int;
            default = 16;
            description = "Default RAM for my-vm-launcher VMs.";
          };

          vram = lib.mkOption {
            type = lib.types.int;
            default = 8;
            description = "Default VRAM for my-vm-launcher VMs.";
          };

          disk = lib.mkOption {
            type = lib.types.int;
            default = 20;
            description = "Default disk image size for my-vm-launcher VMs.";
          };
        };
      };
    }
  ];

  xdg.desktopEntries = {
    quick-vm = {
      type = "Application";
      icon = "nix-snowflake";
      exec = "${config.home.homeDirectory}/.quick-launch-vm.sh";
      genericName = "Virtual Machine";
      name = "Quick Launch VM";
      terminal = false;

      categories = [
        "Game"
        "Emulator"
      ];
    };
  };

  home = {
    file = {
      "immobile/vms/devenv.lock".source = ./my-vm-launcher/devenv.lock;
      "immobile/vms/devenv.yaml".source = ./my-vm-launcher/devenv.yaml;

      "immobile/vms/devenv.nix".text =
        builtins.replaceStrings
          [ "\"VM_LAUNCHER_SCRIPT\"" "DEF_CORES" "DEF_RAM" "DEF_VRAM" "DEF_DISK" ]
          [
            (toString ./my-vm-launcher/my-vm-launcher.sh)
            (toString config.vm.cores)
            (toString config.vm.ram)
            (toString config.vm.vram)
            (toString config.vm.disk)
          ]
          (builtins.readFile ./my-vm-launcher/devenv.nix);

      ".quick-launch-vm.sh" = {
        text = ''
          #!/usr/bin/env bash
          cd $HOME/immobile/vms
          devenv shell -- my-vm-launcher "$(find . -mindepth 1 -maxdepth 1 -type d ! -name ".*" -printf "%f\n" | LC_ALL=C sort | head -n1)"
        '';

        executable = true;
      };
    };
  };
}
