{
  description = "NixOS configuration for the apocalypse...";

  inputs = {
    # FIXME: only on this branch because of a weird rust bug literally the day i deployed... remove in a bit
    # https://github.com/NixOS/nixpkgs/pull/524985
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable-small";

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

    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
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

    proxi.url = "github:kipereir/proxi";
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      treefmt-nix,
      ...
    }:
    let
      inherit (nixpkgs) lib;

      systems = [ "x86_64-linux" ];
      forAllSystems = lib.genAttrs systems;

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
        // mkHost "monkeys-corner" "x86_64-linux" [ "its-movie-time" ];

      formatter = forAllSystems (
        system:
        (treefmt-nix.lib.evalModule nixpkgs.legacyPackages.${system} {
          projectRootFile = "flake.nix";
          programs.nixfmt.enable = true;
        }).config.build.wrapper
      );

      devShells = forAllSystems (system: {
        default = nixpkgs.legacyPackages.${system}.mkShell {
          packages = with nixpkgs.legacyPackages.${system}; [
            nixfmt
            nil
            statix
            deadnix
            # NOTE: install.sh dependencies
            ripgrep
            sops
            age
            ssh-to-age
          ];
        };
      });
    };
}
