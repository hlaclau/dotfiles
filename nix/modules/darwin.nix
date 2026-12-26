# macOS-only home-manager config.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    colima
    pinentry_mac
    zsh-autosuggestions
    zsh-syntax-highlighting
  ];
}
