# macOS-specific shell setup, sourced by ~/.zshrc

# Configure pnpm
export PNPM_HOME="$HOME/Library/pnpm"

# Locations used by ~/.zshrc for completions and plugins (installed by nix-darwin)
NIX_PROFILE_SHARE="/etc/profiles/per-user/$USER/share"
ZSH_SITE_FUNCTIONS="$NIX_PROFILE_SHARE/zsh/site-functions"
ZSH_PLUGINS_DIR="$NIX_PROFILE_SHARE"

# Completions of the remaining Homebrew packages (casks, brew itself)
[[ -d /opt/homebrew/share/zsh/site-functions ]] && fpath+=(/opt/homebrew/share/zsh/site-functions)

alias sb="brew services restart sketchybar"

# lazygit defaults to ~/Library/Application Support on macOS; use the stowed config
export LG_CONFIG_FILE="$HOME/.config/lazygit/config.yml"

# CLT 26.6's linker can't read the MacOSX27 SDK (breaks tree-sitter parser builds);
# pin to 26.5 until CLT 27 is installed, then remove this
_sdk="/Library/Developer/CommandLineTools/SDKs/MacOSX26.5.sdk"
[[ -d "$_sdk" ]] && export SDKROOT="$_sdk"
unset _sdk
