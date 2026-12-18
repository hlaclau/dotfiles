# Arch-specific shell setup, sourced by ~/.zshrc

# Configure pnpm
export PNPM_HOME="$HOME/.local/share/pnpm"

# Locations used by ~/.zshrc for completions and plugins
if [[ -d /etc/NIXOS || -d /run/current-system/sw ]]; then
  # NixOS: packages from home-manager end up in the per-user profile
  ZSH_SITE_FUNCTIONS="/etc/profiles/per-user/$USER/share/zsh/site-functions"
  ZSH_PLUGINS_DIR="/etc/profiles/per-user/$USER/share"
else
  ZSH_SITE_FUNCTIONS="/usr/share/zsh/site-functions"
  ZSH_PLUGINS_DIR="/usr/share/zsh/plugins"
fi

export EDITOR="nvim"

# pass-cli: store its key in the secret service (gnome-keyring), not the kernel keyring
export PROTON_PASS_LINUX_KEYRING=dbus

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"
[ -s "$BUN_INSTALL/_bun" ] && fpath=($BUN_INSTALL $fpath)

# Initialize thefuck (Arch) or pay-respects (NixOS)
if command -v thefuck &> /dev/null; then
  eval "$(thefuck --alias)" && alias f="fuck"
elif command -v pay-respects &> /dev/null; then
  eval "$(pay-respects zsh --alias f)"
fi

# Restart quickshell (bar, island, launcher...)
alias qsr="systemctl --user restart quickshell"
