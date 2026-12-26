{
  description = "Home Manager for macOS and Linux, with nix-darwin on macOS";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-26.11/nixexprs.tar.zst";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/nix-darwin-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      nixpkgs,
      nix-darwin,
      home-manager,
      ...
    }:
    let
      darwinPlatform = "aarch64-darwin";
      forEachSystem = nixpkgs.lib.genAttrs [
        darwinPlatform
        "aarch64-linux"
        "x86_64-linux"
      ];
      homes = forEachSystem (
        system:
        home-manager.lib.homeManagerConfiguration {
          pkgs = nixpkgs.legacyPackages.${system};
          modules = [ ./home.nix ];
        }
      );
      darwin = nix-darwin.lib.darwinSystem {
        modules = [
          {
            nixpkgs.hostPlatform = darwinPlatform;
            system.stateVersion = 6;
            nix.settings.experimental-features = [
              "nix-command"
              "flakes"
            ];
            nix.gc = {
              automatic = true;
              interval = {
                Hour = 23;
                Minute = 0;
              };
            };
          }
        ];
      };
    in
    {
      darwinConfigurations.default = darwin;
      homeConfigurations.default = homes.${builtins.currentSystem};
      homeConfigurations.uninstall = home-manager.lib.homeManagerConfiguration {
        pkgs = nixpkgs.legacyPackages.${builtins.currentSystem};
        modules = [
          {
            uninstall = true;
            home.username = builtins.getEnv "USER";
            home.homeDirectory = builtins.getEnv "HOME";
          }
        ];
      };
      checks = forEachSystem (
        system:
        {
          home = homes.${system}.activationPackage;
        }
        // nixpkgs.lib.optionalAttrs (system == darwinPlatform) {
          darwin = darwin.system;
        }
      );
      formatter = forEachSystem (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);
      packages = forEachSystem (
        system:
        {
          inherit (nixpkgs.legacyPackages.${system}) nixfmt-tree statix;
          home-manager = home-manager.packages.${system}.default;
        }
        // nixpkgs.lib.optionalAttrs (system == darwinPlatform) {
          inherit (nix-darwin.packages.${system}) darwin-rebuild;
        }
      );
    };
}
