{ hostname, ... }:
{
  programs.bash = {
    enable = true;
    enableCompletion = true;
    shellAliases = {
      ll = "ls -alF";
      la = "ls -A";
      copy = "rsync -ah --no-i-r --info=progress2";
      alock = "udisksctl lock -b";
      ulock = "udisksctl unlock -b";
      unlock = "udisksctl unlock --key-file ~/files/keys/${hostname}-nixos.key -b";
      amount = "udisksctl mount -b";
      unmount = "udisksctl unmount -b";
      noreboot = "sudo nixos-rebuild boot --flake .";
      noreswitch = "sudo nixos-rebuild switch --flake .";
    };

    initExtra = ''
      bind 'set completion-ignore-case on'
      eval "$(devenv hook bash)"
    '';
  };
}
