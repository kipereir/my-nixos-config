{
  description = "NixOS configuration for the apocalypse...";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    disko = {
      url = "github:nix-community/disko";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    impermanence.url = "github:nix-community/impermanence";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    niri = {
      url = "github:sodiboo/niri-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    noctalia = {
      url = "github:noctalia-dev/noctalia-shell";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    catppuccin.url = "github:catppuccin/nix";

    zen-browser = {
      url = "github:youwen5/zen-browser-flake";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    proxi.url = "github:kipereir/proxi";

    zenbook-duo-kb-bk.url = "path:modules/zenbook-duo-kb-bk";
  };

  outputs =
    inputs@{ self, nixpkgs, ... }:
    let
      inherit (nixpkgs) lib;

      mkHost = hostname: system: users: {
        "${hostname}" = lib.nixosSystem {
          inherit system;

          specialArgs = {
            inherit
              self
              inputs
              hostname
              users
              ;
          };

          modules = [
            inputs.disko.nixosModules.disko
            inputs.impermanence.nixosModules.impermanence
            inputs.home-manager.nixosModules.home-manager
            inputs.sops-nix.nixosModules.sops

            ./hosts/${hostname}.nix

            {
              home-manager = {
                useGlobalPkgs = true;
                useUserPackages = true;

                extraSpecialArgs = { inherit self inputs hostname; };

                users = lib.genAttrs users (u: import ./users/${u}.nix);

                backupFileExtension = "backup";
                overwriteBackup = true;
              };

              sops = {
                defaultSopsFile = ./secrets/secrets.yaml;
                age.keyFile = "/persist/var/lib/sops-nix/key.txt";
              };
            }
          ];
        };
      };
    in
    {
      nixosConfigurations =
        mkHost "testing-system" "x86_64-linux" [ "testuser" ]
        // mkHost "monkeys-corner" "x86_64-linux" [ "its-movie-time" ]
        // mkHost "perfect-shadow" "x86_64-linux" [ "daydreamer" ];
    };
}
