{
  description = "Home Manager for macOS and Linux, with nix-darwin on macOS";

  inputs = {
    # scripts/with-host.sh supplies the local account as data, never Nix code.
    host = {
      url = "path:./host.json";
      flake = false;
    };
    nixpkgs.url = "https://channels.nixos.org/nixpkgs-unstable/nixexprs.tar.zst";
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      host,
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
      pkgsFor =
        system:
        import nixpkgs {
          inherit system;
          overlays = [ (import ./releases.nix) ];
        };
      mkHomes =
        {
          system,
          username,
          homeDirectory,
          isNixOS,
        }:
        let
          pkgs = pkgsFor system;
          mkHome =
            modules:
            home-manager.lib.homeManagerConfiguration {
              inherit pkgs;
              modules = [ { home = { inherit username homeDirectory; }; } ] ++ modules;
            };
        in
        {
          default = mkHome [
            ./home.nix
            { targets.genericLinux.enable = pkgs.stdenv.hostPlatform.isLinux && !isNixOS; }
          ];
          uninstall = mkHome [ { uninstall = true; } ];
        };
      darwin = nix-darwin.lib.darwinSystem {
        modules = [
          (
            { pkgs, ... }:
            {
              nixpkgs.hostPlatform = darwinPlatform;
              system.stateVersion = 6;
              nix = {
                package = pkgs.nixVersions.latest;
                settings.experimental-features = [
                  "nix-command"
                  "flakes"
                ];
                gc = {
                  automatic = true;
                  interval = {
                    Hour = 23;
                    Minute = 0;
                  };
                };
              };
            }
          )
        ];
      };
    in
    {
      darwinConfigurations.default = darwin;
      homeConfigurations = mkHomes (nixpkgs.lib.importJSON host);
      checks = forEachSystem (
        system:
        let
          testHost = {
            inherit system;
            username = "example";
            homeDirectory = if system == darwinPlatform then "/Users/example" else "/home/example";
            isNixOS = false;
          };
          homes = mkHomes testHost;
        in
        {
          home = homes.default.activationPackage;
          uninstall = homes.uninstall.activationPackage;
        }
        // (
          if system == darwinPlatform then
            { darwin = darwin.system; }
          else
            { nixos = (mkHomes (testHost // { isNixOS = true; })).default.activationPackage; }
        )
      );
      formatter = forEachSystem (system: (pkgsFor system).nixfmt-tree);
      packages = forEachSystem (
        system:
        {
          inherit (pkgsFor system) jq nixfmt-tree statix;
          home-manager = home-manager.packages.${system}.default;
        }
        // nixpkgs.lib.optionalAttrs (system == darwinPlatform) {
          inherit (nix-darwin.packages.${system}) darwin-rebuild;
        }
      );
    };
}
