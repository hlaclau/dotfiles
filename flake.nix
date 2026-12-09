{
  description = "niz's dotfiles: macOS (nix-darwin) now, Arch (standalone home-manager) and NixOS later";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, home-manager, nix-darwin, ... }:
    let
      user = "niz";
    in
    {
      # macOS: darwin-rebuild switch --flake .#macbook
      darwinConfigurations.macbook = nix-darwin.lib.darwinSystem {
        system = "aarch64-darwin";
        specialArgs = { inherit user; };
        modules = [
          ./nix/hosts/mac/darwin.nix
          home-manager.darwinModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "hm-bak";
            home-manager.extraSpecialArgs = { inherit user; };
            home-manager.users.${user}.imports = [
              ./nix/home/common.nix
              ./nix/home/darwin.nix
            ];
          }
        ];
      };

      # Arch (or any non-NixOS Linux): home-manager switch --flake .#arch
      homeConfigurations.arch = home-manager.lib.homeManagerConfiguration {
        pkgs = nixpkgs.legacyPackages.x86_64-linux;
        extraSpecialArgs = { inherit user; };
        modules = [
          ./nix/home/common.nix
          ./nix/home/linux.nix
        ];
      };

      # NixOS later: add nixosConfigurations.<host> importing the same ./nix/home modules.
    };
}
