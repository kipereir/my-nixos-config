{ pkgs, ... }:
{
  packages = with pkgs; [
    quickemu
    virtiofsd
    vulkan-loader
  ];

  enterShell = ''
    echo my-vm-launcher: command now available
  '';

  scripts.base-launcher-command.exec = "VM_LAUNCHER_SCRIPT";

  scripts.my-vm-launcher.exec = ''
    if ! [[ $(pwd) = "$HOME/immobile/vms" ]]; then
        echo "Please run in $HOME/immobile/vms"
        exit 1
    fi

    base-launcher-command DEF_CORES DEF_RAM DEF_VRAM DEF_DISK $@
  '';
}
