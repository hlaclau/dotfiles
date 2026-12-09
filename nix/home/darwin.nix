# macOS-only home-manager config.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    colima
  ];
}
