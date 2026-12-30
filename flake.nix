{
  description = "NixOS-BTW";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.11";
    nixpkgs-unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
    home-manager = {
      url = "github:nix-community/home-manager/release-26.11";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    umbriel.url = "github:noctalia-dev/umbriel/cachix";
    # noctalia-greeter.url = "github:noctalia-dev/noctalia-greeter";
    fx607-wake = {
      url = "github:KermitEmperor/asus-fx607-wake";
      flake = false;
    };
    cardwire.url = "github:OpenGamingCollective/cardwire";
    sonora.url = "github:sonorahq/sonora/stable";
    polymc = {
      url = "github:PolyMC/PolyMC";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, home-manager, ... }@inputs:
    let
      mkHost = { hostName, system ? "x86_64-linux", username, repoRelPath ? "nixos-dotfiles" }:
        nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs username repoRelPath; };
          modules = [
            ./hosts/${hostName}/configuration.nix
            ./hosts/${hostName}/desktop.nix
            home-manager.nixosModules.home-manager
            {
              home-manager.useGlobalPkgs = true;
              home-manager.useUserPackages = true;
              home-manager.backupFileExtension = "backup";
              home-manager.extraSpecialArgs = { inherit inputs username repoRelPath; };
              home-manager.users.${username} = import ./modules/home.nix;
            }
          ];
        };
    in {
      nixosConfigurations = {
        nixos-btw = mkHost {
          hostName = "nixos-btw";
          username = "hrittik";
        };
      };
    };
}