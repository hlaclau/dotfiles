{
  description = "niz's dotfiles: macOS (nix-darwin), NixOS, and Arch (standalone home-manager)";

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
    # Secure Boot on NixOS (signed UKIs on systemd-boot), NixOS host only.
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = { nixpkgs, home-manager, nix-darwin, lanzaboote, ... }:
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
              ./nix/modules/common.nix
              ./nix/modules/darwin.nix
            ];
          }
        ];
      };

      # Arch (or any non-NixOS Linux): home-manager switch --flake .#arch
      homeConfigurations.arch = home-manager.lib.homeManagerConfiguration {
        pkgs = import nixpkgs { system = "x86_64-linux"; config.allowUnfree = true; };
        extraSpecialArgs = { inherit user; };
        modules = [
          ./nix/modules/common.nix
          ./nix/modules/linux.nix
        ];
      };

      # NixOS: sudo nixos-rebuild switch --flake .#nixos
      nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
        system = "x86_64-linux";
        specialArgs = { inherit user; };
        modules = [
          ./nix/hosts/nixos/configuration.nix
          lanzaboote.nixosModules.lanzaboote
          home-manager.nixosModules.home-manager
          {
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.backupFileExtension = "hm-bak";
            home-manager.extraSpecialArgs = { inherit user; };
            home-manager.users.${user}.imports = [
              ./nix/modules/common.nix
              ./nix/modules/linux.nix
              ./nix/modules/linux-desktop.nix
            ];
          }
        ];
      };
    };
}
