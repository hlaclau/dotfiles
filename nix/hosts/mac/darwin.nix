# System-level macOS config (nix-darwin).
{ pkgs, user, ... }:
{
  # Determinate Nix manages the daemon and nix.conf itself.
  nix.enable = false;

  system.primaryUser = user;
  system.stateVersion = 6;
  nixpkgs.hostPlatform = "aarch64-darwin";
  nixpkgs.config.allowUnfree = true;

  users.users.${user}.home = "/Users/${user}";

  networking = {
    hostName = "macbook";
    computerName = "macbook";
    localHostName = "macbook";
  };

  programs.zsh.enable = true;

  # Link the zsh plugins into /etc/profiles/per-user/<user>/share (sourced by ~/.zshrc)
  environment.pathsToLink = [
    "/share/zsh-autosuggestions"
    "/share/zsh-syntax-highlighting"
  ];
  security.pam.services.sudo_local.touchIdAuth = true;

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.geist-mono
  ];

  system.defaults = {
    NSGlobalDomain = {
      ApplePressAndHoldEnabled = false;
      AppleInterfaceStyle = "Dark";
      AppleShowAllExtensions = true;
      # Fast key repeat (lower is faster)
      KeyRepeat = 2;
      InitialKeyRepeat = 15;
      # No auto-correct style text substitutions
      NSAutomaticCapitalizationEnabled = false;
      NSAutomaticPeriodSubstitutionEnabled = false;
      NSAutomaticQuoteSubstitutionEnabled = false;
      NSAutomaticDashSubstitutionEnabled = false;
      NSAutomaticSpellingCorrectionEnabled = false;
    };
    dock = {
      autohide = true;
      autohide-delay = 0.0;
      autohide-time-modifier = 0.0;
      wvous-br-corner = 14; # bottom-right hot corner: Quick Note
      tilesize = 48;
      persistent-apps = [ ]; # nothing pinned
      show-recents = false;
      mru-spaces = false; # keep spaces in a fixed order
    };
    screencapture = {
      location = "~/Pictures";
      type = "png";
    };
    menuExtraClock = {
      Show24Hour = true;
      ShowSeconds = true;
    };
    finder = {
      ShowExternalHardDrivesOnDesktop = true;
      ShowHardDrivesOnDesktop = false;
      ShowRemovableMediaOnDesktop = true;
      FXPreferredViewStyle = "Nlsv"; # list view
      ShowStatusBar = true;
      FXEnableExtensionChangeWarning = false;
      ShowPathbar = true;
      AppleShowAllFiles = true;
      _FXSortFoldersFirst = true;
      _FXSortFoldersFirstOnDesktop = true;
    };
    CustomUserPreferences = {
      "com.apple.desktopservices" = {
        DSDontWriteNetworkStores = true;
        DSDontWriteUSBStores = true;
      };
    };
    trackpad.Clicking = true;
  };

  # Brew stays for what nixpkgs lacks or ships badly on macOS (GUI apps, odd taps).
  # Nix does NOT install brew itself: keep the existing Homebrew install.
  homebrew = {
    enable = true;
    onActivation = {
      autoUpdate = false;
      # "none" while migrating. Switch to "zap" once the Brewfile is fully replaced
      # to remove anything not listed here.
      cleanup = "none";
    };
    taps = [ "atlassian/acli" ];
    brews = [ "atlassian/acli/acli" ];
    casks = [
      "discord"
      "claude-code"
      "visual-studio-code"
      "moonfin"
      "ghostty"
      "rider"
      "rustrover"
      "omniwm"
      "firefox"
      "obsidian"
      "raycast"
      "spotify"
    ];
  };
}
