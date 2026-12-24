{
  description = "Home Manager configuration for macOS and Linux";

  inputs = {
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-26.11/nixexprs.tar.zst";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { nixpkgs, home-manager, ... }:
    let
      forEachSystem = nixpkgs.lib.genAttrs [
        "aarch64-darwin"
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
    in
    {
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
      checks = forEachSystem (system: {
        home = homes.${system}.activationPackage;
      });
      formatter = forEachSystem (system: nixpkgs.legacyPackages.${system}.nixfmt-tree);
      packages = forEachSystem (system: {
        inherit (nixpkgs.legacyPackages.${system}) nixfmt-tree statix;
        home-manager = home-manager.packages.${system}.default;
      });
    };
}
