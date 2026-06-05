{ ... }:
{
  programs.bash = {
    enable = true;
    enableCompletion = true;

    shellAliases = {
      ll = "ls -alF";
      la = "ls -A";
      l = "ls -CF";
      ".." = "cd ..";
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
