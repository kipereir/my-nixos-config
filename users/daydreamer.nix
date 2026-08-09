{
  inputs,
  pkgs,
  lib,
  config,
  ...
}:
{
  imports = [
    ./.
    ../programs/noctalia.nix
    ../programs/unison.nix
    ../programs/my-vm-launcher.nix
  ];

  git = {
    name = "Kyle Pereira";
    email = "kipereir@uwaterloo.ca";
  };

  pfp = ../assets/soul-eater-sun_by_AtsushiOhkubo.png;
  cursor-color = "dark";
  catppuccin.autoEnable = lib.mkForce false;

  programs.librewolf.policies.Preferences = {
    "privacy.resistFingerprinting" = false;
    "privacy.fingerprintingProtection" = true;
    "privacy.fingerprintingProtection.overrides" = "+AllTargets,-CSSPrefersColorScheme";
  };

  programs.noctalia-shell.settings = {
    location.name = "Waterloo, ON";
  };

  programs.niri.settings = {
    window-rules = [
      {
        matches = [ { app-id = "zen"; } ];
        open-fullscreen = true;
      }
    ];
  };

  home = {
    packages = [ inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default ];

    activation.patchNiriConfig = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
      mv /home/daydreamer/.config/niri/config.kdl /home/daydreamer/.config/niri/base_config.kdl
      mv /home/daydreamer/.config/niri/modified_config.kdl /home/daydreamer/.config/niri/config.kdl
    '';

    file = {
      ".config/niri/modified_config.kdl" = {
        text = config.programs.niri.finalConfig + "\ninclude optional=true \"noctalia.kdl\"";
      };
    };

    persistence."/persist" = {
      directories = [ ".config/zen" ];
    };

    stateVersion = "25.05";
  };
}
