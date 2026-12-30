# Linux desktop (Hyprland) packages for home-manager, NixOS only. System-level pieces (Hyprland itself, SDDM,
# NVIDIA, fonts, portals, bluetooth...) live in nix/hosts/nixos/configuration.nix.
# Packages shared with macOS are in common.nix.
{ pkgs, ... }:
let
  # Monthly cleanup of caches and old tool versions; everything here can be downloaded or rebuilt
  clean-caches = pkgs.writeShellApplication {
    name = "clean-caches";
    runtimeInputs = with pkgs; [
      coreutils
      findutils
      mise
      uv
    ];
    text = ''
      mise prune --yes || echo "mise prune failed" >&2
      uv cache prune || echo "uv cache prune failed" >&2
      rm -rf "$HOME/.npm/_cacache" "$HOME/.bun/install/cache" "$HOME/.cache/node-gyp"

      # npx packages and Cargo build output with nothing written for 30 days
      for dir in "$HOME"/.npm/_npx/* "$HOME"/.cargo/build/*; do
        if [ -d "$dir" ] && [ -z "$(find "$dir" -newermt '30 days ago' -print -quit)" ]; then
          rm -rf "$dir"
        fi
      done

      # Codex keeps every release it has installed: drop all but the current one
      for pkg in "$HOME"/.codex/packages/*/; do
        current=$(readlink -f "$pkg/current") || continue
        [ -d "$current" ] || continue
        for release in "$pkg"releases/*; do
          [ "$(readlink -f "$release")" = "$current" ] || rm -rf "$release"
        done
      done
    '';
  };
in
{
  systemd.user.services.clean-caches = {
    Unit.Description = "Clean caches and old tool versions";
    Service = {
      Type = "oneshot";
      ExecStart = "${clean-caches}/bin/clean-caches";
    };
  };
  systemd.user.timers.clean-caches = {
    Unit.Description = "Monthly cache cleanup";
    Timer = {
      OnCalendar = "monthly";
      Persistent = true; # run at next login if the machine was off
    };
    Install.WantedBy = [ "timers.target" ];
  };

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

    # terminal / apps
    ghostty
    firefox
    (callPackage ../pkgs/helium.nix { })
    (callPackage ../pkgs/t3code.nix { })
    vscode.fhs # FHS env so marketplace extensions with prebuilt binaries run
    discord-phoenix
    jellyfin-mpv-shim
    qbittorrent
    thunar
    pavucontrol
    playerctl
    networkmanagerapplet
    nwg-look
    (tesseract.override {
      enableLanguages = [
        "eng"
        "fra"
      ];
    })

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
    defaultApplications =
      let
        helium = "helium.desktop";
      in
      {
        "text/html" = helium;
        "application/xhtml+xml" = helium;
        "x-scheme-handler/http" = helium;
        "x-scheme-handler/https" = helium;
        "x-scheme-handler/about" = helium;
        "x-scheme-handler/unknown" = helium;
      };
  };
}
