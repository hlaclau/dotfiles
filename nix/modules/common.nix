# Shared between macOS, Arch and (later) NixOS.
# Dotfiles themselves are still managed by stow for now; this only installs packages.
# Migrate configs gradually with xdg.configFile / programs.* once a tool is ready.
{ pkgs, lib, user, ... }:
{
  home.username = user;
  home.homeDirectory = lib.mkDefault (
    if pkgs.stdenv.hostPlatform.isDarwin then "/Users/${user}" else "/home/${user}"
  );
  home.stateVersion = "25.05";
  programs.home-manager.enable = true;

  home.packages = with pkgs; [
    atuin
    bat
    btop
    eza
    fastfetch
    fd
    fzf
    gdu
    gh
    gnupg
    lazydocker
    lazygit
    mise
    mpv
    neovim
    ripgrep
    rtk
    starship
    stow
    tree-sitter
    yazi
    zoxide
    zsh-autosuggestions
    zsh-syntax-highlighting

    # containers (colima replaces Docker Desktop on macOS)
    docker
    docker-compose
    docker-credential-helpers
  ];
}
