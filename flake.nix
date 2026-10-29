{
  description = "Modular multi-host NixOS configuration";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-26.05";
    unstable.url = "github:NixOS/nixpkgs/nixos-unstable";

    # Upstream's compatible source revision for Hyprland 0.55.4.
    scrolloverview-src = {
      url = "github:yayuuu/hyprland-scroll-overview/cfc23b194ba9378d1606c7aa73060f6ffbe38445";
      flake = false;
    };

    helium = {
      url = "github:oxcl/nix-flake-helium-browser";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { helium, nixpkgs, unstable, scrolloverview-src, ... }:
    let
      system = "x86_64-linux";
    in
    {
      nixosConfigurations.luna = nixpkgs.lib.nixosSystem {
        inherit system;

        specialArgs = {
          scrolloverviewSource = scrolloverview-src;
          heliumPackage = helium.packages.${system}.default;
          unstable = unstable.legacyPackages.${system};
        };

        modules = [
          ./hosts/tuf-a14/configuration.nix
        ];
      };
    };
}
