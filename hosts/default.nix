{
  pkgs,
  lib,
  config,
  users,
  ...
}:
{
  imports = [ ../modules ];

  environment.systemPackages = with pkgs; [
    vim
    git
    wget
    curl
    btop
    tree
    pciutils
    usbutils
  ];

  sops.secrets = lib.genAttrs (map (u: "users/${u}/hashedPassword") (users ++ [ "root" ])) (_: {
    neededForUsers = true;
  });

  users = {
    mutableUsers = false;

    users =
      lib.genAttrs users (u: {
        isNormalUser = true;
        home = "/home/${u}";

        extraGroups = [
          "networkmanager"
        ]
        ++ (if builtins.elem u config.wheelUsers then [ "wheel" ] else [ ]);

        hashedPasswordFile = config.sops.secrets."users/${u}/hashedPassword".path;
      })
      // {
        "root".hashedPasswordFile = config.sops.secrets."users/root/hashedPassword".path;
      };
  };

  services.openssh = {
    enable = true;

    settings = {
      # WARNING: do not expose on public network without overriding!
      PasswordAuthentication = true;
      PermitRootLogin = "yes";
    };
  };

  services.udisks2.enable = true;

  console = {
    font = "Lat2-Terminus16";
    keyMap = "us";
  };

  time.timeZone = "America/New_York";

  i18n.defaultLocale = "en_US.UTF-8";
  i18n.extraLocaleSettings = {
    LC_TIME = "en_US.UTF-8";
  };
}
