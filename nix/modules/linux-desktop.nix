# Linux desktop (Hyprland) packages for home-manager, NixOS only. System-level pieces (Hyprland itself, SDDM,
# NVIDIA, fonts, portals, bluetooth...) live in nix/hosts/nixos/configuration.nix.
# Packages shared with macOS are in common.nix.
{ pkgs, ... }:
{
  home.packages = with pkgs; [
    # CLI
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
    (callPackage ../pkgs/helium.nix { })
    (callPackage ../pkgs/t3code.nix { })
    vscode.fhs # FHS env so marketplace extensions with prebuilt binaries run
    discord
    jellyfin-mpv-shim
    qbittorrent
    thunar
    pavucontrol
    playerctl
    networkmanagerapplet
    nwg-look
    (tesseract.override { enableLanguages = [ "eng" "fra" ]; })

    spotify
    obsidian
    mangohud # launch option: mangohud %command%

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
    bibata-cursors
    rnnoise-plugin # noise-suppression-for-voice
    unicode-emoji
  ];

  # App launcher and command palette (SUPER + SPACE). Started by hyprland.lua once the session
  # variables are imported. Settings changed in its GUI stay writable; these ones win.
  programs.vicinae = {
    enable = true;
    mutableSettings = true;
    systemd = {
      enable = true;
      autoStart = false;
    };
    settings.theme = {
      dark.name = "catppuccin-mocha";
      light.name = "catppuccin-mocha";
    };
  };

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
