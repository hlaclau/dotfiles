# macOS-specific shell setup, sourced by ~/.bashrc

# Configure pnpm
export PNPM_HOME="$HOME/Library/pnpm"

# bash-completion (installed by nix-darwin) is not loaded by a system bashrc here, so ~/.bashrc sources it;
# completions of nix packages and of the remaining Homebrew packages (casks, brew itself) are found through XDG_DATA_DIRS
NIX_PROFILE_SHARE="/etc/profiles/per-user/$USER/share"
BASH_COMPLETION_FILE="$NIX_PROFILE_SHARE/bash-completion/bash_completion"
export XDG_DATA_DIRS="$NIX_PROFILE_SHARE:/opt/homebrew/share:${XDG_DATA_DIRS:-/usr/local/share:/usr/share}"

alias sb="brew services restart sketchybar"

# lazygit defaults to ~/Library/Application Support on macOS; use the stowed config
export LG_CONFIG_FILE="$HOME/.config/lazygit/config.yml"

# CLT 26.6's linker can't read the MacOSX27 SDK (breaks tree-sitter parser builds);
# pin to 26.5 until CLT 27 is installed, then remove this
_sdk="/Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk"
[[ -d "$_sdk" ]] && export SDKROOT="$_sdk"
unset _sdk
