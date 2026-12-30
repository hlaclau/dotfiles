# NixOS host to build or switch (override with HOST=name)
host := env("HOST", "nixos")

_default:
    @just --list

# Once per clone: install the git hooks and let direnv load the dev shell
setup:
    nix develop -c true
    direnv allow

# Fetch git submodules (wallpapers)
submodules:
    git submodule update --init --recursive

# Apply the Nix config: nix-darwin on macOS, nixos-rebuild on NixOS
switch:
    {{ if os() == "macos" { "sudo darwin-rebuild switch --flake .#macbook" } else { "nh os switch . -H " + host } }}

# Build the NixOS config without activating it
build:
    nix build --no-link .#nixosConfigurations.{{ host }}.config.system.build.toplevel

# Update flake inputs (flake.lock), then apply the config
update:
    nix flake update
    just switch
