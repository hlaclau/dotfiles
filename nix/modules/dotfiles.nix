# Links the dotfiles in ./home into $HOME, replacing stow.
# Everything is an out-of-store symlink to the repo checkout, so edits apply immediately
# and tools (nvim, OmniWM) can still write to their config.
#
#   home/config/<app>             -> ~/.config/<app>        (whole directory)
#   home/platform/<os>/config/**  -> ~/.config/**           (file by file, per OS)
#   home/local/**                 -> ~/.local/**            (file by file)
#   home/platform/<os>/local/**   -> ~/.local/**            (file by file, per OS)
#   home/zshrc (macOS)            -> ~/.zshrc
#   home/bashrc, home/bash_profile (Linux) -> ~/.bashrc, ~/.bash_profile
#   home/ideavimrc                -> ~/.ideavimrc
{
  config,
  lib,
  pkgs,
  ...
}:
let
  os = if pkgs.stdenv.hostPlatform.isDarwin then "darwin" else "linux";

  # Apps in home/config that only exist on one OS.
  osOnly = {
    darwin = [ "omniwm" ];
    linux = [
      "hypr"
      "Kvantum"
      "qt6ct"
      "quickshell"
      "systemd"
      "gtk-3.0"
      "gtk-4.0"
      "xsettingsd"
    ];
  };
  # Apps whose directory is shared with other files (a platform overlay or other tools'
  # own files, e.g. gtk-3.0 bookmarks), so they are linked file by file instead of as a whole directory.
  perFile = [
    "ghostty"
    "systemd"
    "gtk-3.0"
  ];

  repo = config.dotfiles.path;
  link = rel: config.lib.file.mkOutOfStoreSymlink "${repo}/${rel}";

  # Regular files under a directory of the flake source, relative to it.
  filesUnder =
    dir:
    lib.optionals (builtins.pathExists dir) (
      map (p: lib.removePrefix "${toString dir}/" (toString p)) (lib.filesystem.listFilesRecursive dir)
    );

  configDir = ../../home/config;
  skipped = lib.concatLists (lib.attrValues (lib.filterAttrs (n: _: n != os) osOnly));
  apps = lib.filter (n: !(builtins.elem n skipped)) (builtins.attrNames (builtins.readDir configDir));
  dirApps = lib.filter (n: !(builtins.elem n perFile)) apps;
  fileApps = lib.filter (n: builtins.elem n perFile) apps;

  platformDir = ../../home/platform + "/${os}";
in
{
  options.dotfiles.path = lib.mkOption {
    type = lib.types.str;
    default = "${config.home.homeDirectory}/dotfiles";
    description = "Absolute path of the dotfiles checkout that the symlinks point to.";
  };

  config = {
    xdg.configFile = lib.mkMerge [
      (lib.genAttrs dirApps (n: {
        source = link "home/config/${n}";
      }))
      (lib.listToAttrs (
        lib.concatMap (
          n:
          map (f: lib.nameValuePair "${n}/${f}" { source = link "home/config/${n}/${f}"; }) (
            filesUnder (configDir + "/${n}")
          )
        ) fileApps
      ))
      (lib.listToAttrs (
        map (f: lib.nameValuePair f { source = link "home/platform/${os}/config/${f}"; }) (
          filesUnder (platformDir + "/config")
        )
      ))
    ];

    home.file = lib.mkMerge [
      {
        ".ideavimrc".source = link "home/ideavimrc";
      }
      (lib.optionalAttrs pkgs.stdenv.hostPlatform.isDarwin {
        ".zshrc".source = link "home/zshrc";
      })
      (lib.optionalAttrs pkgs.stdenv.hostPlatform.isLinux {
        ".bashrc".source = link "home/bashrc";
        ".bash_profile".source = link "home/bash_profile";
      })
      (lib.listToAttrs (
        map (f: lib.nameValuePair ".local/${f}" { source = link "home/local/${f}"; }) (
          filesUnder ../../home/local
        )
      ))
      (lib.listToAttrs (
        map (f: lib.nameValuePair ".local/${f}" { source = link "home/platform/${os}/local/${f}"; }) (
          filesUnder (platformDir + "/local")
        )
      ))
    ];
  };
}
