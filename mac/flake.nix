{
  description = "Apple Silicon macOS dotfiles";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

    nix-darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = inputs@{ nixpkgs, nix-darwin, home-manager, ... }:
    let
      local =
        if builtins.pathExists ./local.nix
        then import ./local.nix
        else throw "mac/local.nix is missing. Copy local.example.nix and edit it first.";
    in
    {
      darwinConfigurations.${local.hostname} = nix-darwin.lib.darwinSystem {
        specialArgs = { inherit inputs local; };
        modules = [
          { nixpkgs.hostPlatform = "aarch64-darwin"; }
          ./modules/darwin.nix
          home-manager.darwinModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.extraSpecialArgs = { inherit inputs local; };
            home-manager.users.${local.username} = import ./modules/home.nix;
          }
        ];
      };
    };
}
