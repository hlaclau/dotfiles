# Git config shared by both hosts, written to ~/.config/git/config.
# A leftover ~/.gitconfig takes precedence over it: remove that file.
{ ... }:
{
  programs.git = {
    enable = true;
    signing = {
      format = "openpgp";
      key = "1CB68D8112FA30B2B5FD687D79994353D79F9B5D";
      signByDefault = true;
    };
    settings = {
      user = {
        name = "hlaclau";
        email = "hugo.laclau@gmail.com";
      };
      init.defaultBranch = "main";
      push = {
        default = "current";
        autoSetupRemote = true;
      };
      pull.rebase = true;
      rebase = {
        autoSquash = true;
        autoStash = true;
      };
      fetch.prune = true;
      diff.algorithm = "histogram";
      rerere = {
        enabled = true;
        autoUpdate = true;
      };
    };
  };
}
