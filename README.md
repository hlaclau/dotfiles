# my dotfiles

Dotfiles for macOS and NixOS, themed with Catppuccin Mocha. A Nix flake manages packages and symlinks, [just](https://just.systems) runs the common commands, and mise manages language toolchains.

## Layout

```
home/        configs and scripts linked into your home directory
nix/         flake modules and hosts
wallpapers/  wallpapers submodule
```

## Install

On macOS, install [Determinate Nix](https://determinate.systems/nix-installer) and [Homebrew](https://brew.sh) first.

```sh
git clone --recursive git@github.com:hlaclau/dotfiles.git ~/dotfiles
cd ~/dotfiles
```

Remove any existing files where the symlinks will go, then run the first switch:

```sh
# macOS
sudo nix run nix-darwin/master#darwin-rebuild -- switch --flake ~/dotfiles#macbook

# NixOS
sudo nixos-rebuild switch --flake ~/dotfiles#nixos
```

## Checks

Run `just setup` once per clone. It installs the git hooks (formatting, linting, secret scan and Conventional Commits) and lets direnv keep them up to date. `nix fmt` formats everything.

## Commands

| Command | Description |
|---------|-------------|
| `just setup` | Install the git hooks and allow direnv |
| `just switch` | Apply the Nix config |
| `just build` | Build the NixOS config without applying it |
| `just update` | Update flake inputs, then apply |
| `just submodules` | Fetch git submodules |
