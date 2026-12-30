# NixOS system config for the desktop (replaces Arch).
{
  lib,
  pkgs,
  user,
  ...
}:
{
  imports = [ ./hardware-configuration.nix ];

  system.stateVersion = "25.05";
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
  nix.settings.auto-optimise-store = true;
  nixpkgs.config.allowUnfree = true;

  # Weekly garbage collection of old generations
  programs.nh = {
    enable = true;
    flake = "/home/${user}/dotfiles";
    clean = {
      enable = true;
      extraArgs = "--keep-since 2w --keep 10";
    };
  };

  networking.hostName = "nixos";
  networking.networkmanager.enable = true;
  time.timeZone = "Europe/Paris"; # TODO: set yours
  i18n.defaultLocale = "en_US.UTF-8";

  # Secure Boot: lanzaboote replaces the systemd-boot installer and signs UKIs on every
  # rebuild. Keys live in /var/lib/sbctl (create them with `sudo sbctl create-keys`
  # BEFORE switching to this config; see the Secure Boot notes in the Zettelkasten).
  boot.loader.systemd-boot.enable = lib.mkForce false;
  boot.lanzaboote = {
    enable = true;
    pkiBundle = "/var/lib/sbctl";
    # Boot menu entries to keep (older generations stay rollbackable until garbage collected)
    configurationLimit = 3;
  };
  boot.loader.efi.canTouchEfiVariables = true;
  environment.systemPackages = [
    pkgs.sbctl
    (pkgs.catppuccin-sddm.override {
      flavor = "mocha";
      accent = "mauve";
      font = "JetBrainsMono Nerd Font";
      fontSize = "11";
    })
  ];
  zramSwap.enable = true;

  # The user must match Arch exactly so existing /home files stay owned by you.
  users.groups.${user}.gid = 1000;
  users.users.${user} = {
    isNormalUser = true;
    uid = 1000;
    group = user;
    extraGroups = [
      "wheel"
      "networkmanager"
      "docker"
      "video"
      "input"
      "gamemode"
    ];
  };
  # Completions of the packages in the per-user profile
  environment.pathsToLink = [ "/share/bash-completion" ];

  # gpg-agent with a graphical pinentry, so signed commits can prompt for the passphrase
  programs.gnupg.agent = {
    enable = true;
    pinentryPackage = pkgs.pinentry-qt;
  };

  # NVIDIA RTX 4070 Ti
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.graphics.enable = true;
  hardware.nvidia = {
    open = true;
    modesetting.enable = true;
  };

  programs.hyprland = {
    enable = true;
    withUWSM = true;
  };
  security.polkit.enable = true;
  programs.dconf.enable = true;
  # Electron apps (VS Code, Discord, ...) run on Wayland instead of Xwayland
  environment.sessionVariables.NIXOS_OZONE_WL = "1";
  # Secret service (pass-cli, browsers, ...): unlocked with your password at the SDDM login
  services.gnome.gnome-keyring.enable = true;
  security.pam.services.sddm.enableGnomeKeyring = true;
  services.gvfs.enable = true; # thunar: trash, mounts
  programs.thunar.enable = true;
  programs.firefox.enable = true;
  services.flatpak.enable = true;
  hardware.cpu.intel.updateMicrocode = true;
  hardware.graphics.extraPackages = [ pkgs.intel-media-driver ];
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk ];
  };
  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-cjk-sans
    noto-fonts-color-emoji
    dejavu_fonts
    liberation_ttf
    corefonts
    nerd-fonts.jetbrains-mono
  ];
  # TODO: SF Mono (AUR nerd-fonts-sf-mono) is not in nixpkgs: add it from a local font file if you want it.

  # The dotfiles reference Arch paths (/usr/share/unicode/emoji, ...): provide them.
  systemd.tmpfiles.rules = [
    "d /usr/share 0755 root root -"
    "L+ /usr/share/unicode - - - - ${pkgs.unicode-emoji}/share/unicode"
  ];
  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
    package = pkgs.kdePackages.sddm;
    theme = "catppuccin-mocha-mauve";
    extraPackages = [ pkgs.kdePackages.qtsvg ];
  };

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
  };
  hardware.bluetooth.enable = true;
  services.printing.enable = true;
  virtualisation.docker.enable = true;
  services.fstrim.enable = true;
  # Monthly checksum verification of both btrfs filesystems
  services.btrfs.autoScrub = {
    enable = true;
    fileSystems = [
      "/"
      "/home"
    ];
  };
  services.fwupd.enable = true; # firmware updates: fwupdmgr

  # Gaming. The Steam module also enables 32-bit graphics libraries.
  programs.steam = {
    enable = true;
    gamescopeSession.enable = true;
    extraCompatPackages = [ pkgs.proton-ge-bin ];
  };
  programs.gamemode.enable = true; # launch option: gamemoderun %command%

  # nix-ld lets foreign binaries (venvs, ~/.local/bin leftovers from Arch) run.
  programs.nix-ld.enable = true;
}
