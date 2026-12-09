{
  description = "Bootstrap";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/0239e8531fa85b5e6c75eb4bac462c20a9aae230";

    disko = {
      url = "github:nix-community/disko/de5708739256238fb912c62f03988815db89ec9a";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    { self, nixpkgs, ... }@inputs:
    {
      nixosConfigurations.topc = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        # specialArgs = { inherit cfg; };
        modules = [
          inputs.disko.nixosModules.disko
          ./disko.nix
          ./hardware-configuration.nix
          (
            {
              config,
              pkgs,
              lib,
              ...
            }:
            {
             
            }
          )
        ];
      };
    };
}
