# Git hooks, installed by the dev shell. CI runs the file checks from the same list.
{ treefmt }:
{
  treefmt = {
    enable = true;
    package = treefmt;
  };

  statix.enable = true;
  deadnix.enable = true;
  shellcheck = {
    enable = true;
    # Matched by path, as the bash files have no extension or shebang. zsh is not supported.
    types = [ "file" ];
    files = "(\\.(sh|bash)|^home/(bashrc|bash_profile|local/bin/[^/]+))$";
    args = [
      "--shell=bash"
      "--exclude=SC1091" # sourced files live in $HOME, not in the repo
    ];
  };
  actionlint.enable = true;

  gitleaks.enable = true;
  convco.enable = true; # commit-msg: Conventional Commits
}
