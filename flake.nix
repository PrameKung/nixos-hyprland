{
  description = "Modular multi-host NixOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    unstable.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { nixpkgs, unstable, ... }:
    let
      system = "x86_64-linux";
    in
    {
      nixosConfigurations.luna = nixpkgs.lib.nixosSystem {
        inherit system;

        specialArgs = {
          unstable = unstable.legacyPackages.${system};
        };

        modules = [
          ./hosts/tuf-a14/configuration.nix
        ];
      };
    };
}
