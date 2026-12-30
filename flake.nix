{
  description = "niz's dotfiles: macOS (nix-darwin) and NixOS";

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
    # Prebuilt nix-index database, for comma
    nix-index-database = {
      url = "github:nix-community/nix-index-database";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Formatters behind `nix fmt`, and the git hooks
    treefmt-nix = {
      url = "github:numtide/treefmt-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    git-hooks = {
      url = "github:cachix/git-hooks.nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    # Secure Boot on NixOS (signed UKIs on systemd-boot), NixOS host only.
    lanzaboote = {
      url = "github:nix-community/lanzaboote/v1.2.0";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      nix-darwin,
      lanzaboote,
      nix-index-database,
      treefmt-nix,
      git-hooks,
      ...
    }:
    let
      user = "niz";

      # Formatting, linting and commit checks for this repo, on both hosts' systems
      forAllSystems =
        f:
        nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-darwin" ] (
          system: f system nixpkgs.legacyPackages.${system}
        );
      treefmt = pkgs: (treefmt-nix.lib.evalModule pkgs ./nix/treefmt.nix).config.build.wrapper;
    in
    {
      formatter = forAllSystems (_: treefmt);

      checks = forAllSystems (
        system: pkgs: {
          git-hooks = git-hooks.lib.${system}.run {
            src = ./.;
            hooks = import ./nix/git-hooks.nix { treefmt = treefmt pkgs; };
          };
        }
      );

      # Entering it installs the git hooks (.envrc loads it through direnv)
      devShells = forAllSystems (
        system: pkgs:
        let
          hooks = self.checks.${system}.git-hooks;
        in
        {
          default = pkgs.mkShellNoCC {
            inherit (hooks) shellHook;
            packages = hooks.enabledPackages;
          };
        }
      );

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
              nix-index-database.homeModules.nix-index
              ./nix/modules/common.nix
              ./nix/modules/darwin.nix
            ];
          }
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
              nix-index-database.homeModules.nix-index
              ./nix/modules/common.nix
              ./nix/modules/linux-desktop.nix
            ];
          }
        ];
      };
    };
}
