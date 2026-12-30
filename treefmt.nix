# Formatters run by `nix fmt` and the pre-commit hook
{
  projectRootFile = "flake.nix";
  programs.nixfmt.enable = true;
  programs.shfmt = {
    enable = true;
    indent_size = 2;
  };
  # On top of *.sh and *.bash: scripts and bash files without an extension. zsh is left alone.
  settings.formatter.shfmt.includes = [
    "home/bashrc"
    "home/bash_profile"
    "home/local/bin/*"
  ];
}
