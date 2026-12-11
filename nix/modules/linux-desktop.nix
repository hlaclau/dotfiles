# Linux desktop (Hyprland) packages for home-manager, NixOS only: on Arch these come from
# pacman, because GUI apps built by Nix lack the host GL/NVIDIA drivers. System-level pieces (Hyprland itself, SDDM,
# NVIDIA, fonts, portals, bluetooth...) live in nix/hosts/nixos/configuration.nix.
#
# Arch package -> here: see packages/arch/pacman.txt. Packages shared with macOS are in common.nix.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # CLI
    git
    jq
    wget
    tmux
    vim
    clang
    pay-respects # thefuck replacement
    libqalculate
    vips
    ffmpegthumbnailer
    cava
    spicetify-cli

    # terminal / apps
    ghostty
    firefox
    discord
    qbittorrent
    thunar
    pavucontrol
    playerctl
    networkmanagerapplet
    nwg-look
    (tesseract.override { enableLanguages = [ "eng" "fra" ]; })

    # hyprland ecosystem
    quickshell
    hypridle
    hyprlock
    hyprpaper
    hyprpicker
    hyprshot
    hyprsunset
    cliphist
    grim
    slurp
    swappy
    wf-recorder
    wl-clipboard
    xdg-utils

    # theming
    kdePackages.qt6ct
    kdePackages.qtstyleplugin-kvantum
    kdePackages.polkit-kde-agent-1
    papirus-icon-theme
    capitaine-cursors
    rnnoise-plugin # noise-suppression-for-voice
    unicode-emoji
  ];
}
