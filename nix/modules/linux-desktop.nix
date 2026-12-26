# Linux desktop (Hyprland) packages for home-manager, NixOS only. System-level pieces (Hyprland itself, SDDM,
# NVIDIA, fonts, portals, bluetooth...) live in nix/hosts/nixos/configuration.nix.
# Packages shared with macOS are in common.nix.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # CLI
    git
    jq
    wget
    blesh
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
    (callPackage ../pkgs/helium.nix { })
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

  # Helium is the default browser
  xdg.mimeApps = {
    enable = true;
    defaultApplications = let helium = "helium.desktop"; in {
      "text/html" = helium;
      "application/xhtml+xml" = helium;
      "x-scheme-handler/http" = helium;
      "x-scheme-handler/https" = helium;
      "x-scheme-handler/about" = helium;
      "x-scheme-handler/unknown" = helium;
    };
  };
}
