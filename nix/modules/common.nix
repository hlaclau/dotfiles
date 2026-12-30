# Shared between macOS and NixOS.
# Packages here; the dotfile symlinks live in ./dotfiles.nix.
{
  pkgs,
  lib,
  user,
  ...
}:
{
  imports = [
    ./dotfiles.nix
    ./git.nix
  ];

  home.username = user;
  home.homeDirectory = lib.mkDefault (
    if pkgs.stdenv.hostPlatform.isDarwin then "/Users/${user}" else "/home/${user}"
  );
  home.stateVersion = "25.05";
  programs.home-manager.enable = true;

  # Per-project environments from a flake.nix or .envrc; the shell hooks are in bashrc and zshrc
  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };
  # `, <command>` runs a program from nixpkgs without installing it
  programs.nix-index-database.comma.enable = true;
  programs.delta = {
    enable = true;
    enableGitIntegration = true;
    options.navigate = true;
  };

  home.packages = with pkgs; [
    atuin
    bat
    btop
    claude-code
    codex
    eza
    fastfetch
    fd
    fzf
    gdu
    gh
    gnupg
    just
    lazydocker
    lazygit
    mise
    mpv
    neovim
    proton-pass-cli
    ripgrep
    rtk
    starship
    tree-sitter
    yazi
    zoxide

    # containers (colima replaces Docker Desktop on macOS)
    docker
    docker-compose
    docker-credential-helpers
  ];
}
