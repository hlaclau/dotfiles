# Linux (NixOS) shell setup, sourced by ~/.bashrc

# Configure pnpm
export PNPM_HOME="$HOME/.local/share/pnpm"

export EDITOR="nvim"

# pass-cli: store its key in the secret service (gnome-keyring), not the kernel keyring
export PROTON_PASS_LINUX_KEYRING=dbus

# bun
export BUN_INSTALL="$HOME/.bun"
export PATH="$BUN_INSTALL/bin:$PATH"

# Initialize thefuck or pay-respects
if command -v thefuck &> /dev/null; then
  eval "$(thefuck --alias)" && alias f="fuck"
elif command -v pay-respects &> /dev/null; then
  eval "$(pay-respects bash --alias f)"
fi

# Restart quickshell (bar, island, launcher...)
alias qsr="systemctl --user restart quickshell"
