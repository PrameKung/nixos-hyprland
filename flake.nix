{
  description = "Modular multi-host NixOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    helium = {
      url = "github:oxcl/nix-flake-helium-browser";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { helium, nixpkgs, unstable, ... }:
    let
      system = "x86_64-linux";
    in
    {
      nixosConfigurations.luna = nixpkgs.lib.nixosSystem {
        inherit system;

        specialArgs = {
          heliumPackage = helium.packages.${system}.default;
          unstable = unstable.legacyPackages.${system};
        };

        modules = [
          ./hosts/tuf-a14/configuration.nix
        ];
      };
    };
}
