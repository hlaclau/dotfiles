# my dotfiles

Dotfiles for macOS and NixOS, themed with Catppuccin Mocha. Packages and the dotfile symlinks are managed by a Nix flake (nix-darwin + Home Manager on macOS, NixOS + Home Manager on Linux), and [just](https://just.systems) recipes wrap the common commands.

## Layout

```
home/config/      every app config, linked to ~/.config/<app>: nvim, ghostty, starship, lazygit, fastfetch, btop, bat, mpv, yazi, mise, omniwm (mac), hypr, quickshell, qt6ct, Kvantum, systemd
home/platform/    per-OS files linked file by file: darwin/ and linux/ (ghostty and shell platform files)
home/local/       scripts linked into ~/.local/bin
home/zshrc (macOS), home/bashrc + home/bash_profile (Linux), home/ideavimrc   linked to ~/.zshrc, ~/.bashrc, ~/.bash_profile and ~/.ideavimrc
nix/              flake modules (nix/modules: common, git, darwin, linux-desktop) and the hosts (nix/hosts/mac, nix/hosts/nixos)
wallpapers/       wallpapers submodule
```

The symlinks point at this checkout (`~/dotfiles`, see `dotfiles.path` in `nix/modules/dotfiles.nix`), so editing a file here applies right away and tools can still write to their config.

When a tool needs per-OS settings, the shared config includes a `platform` file that `home/platform/darwin` and `home/platform/linux` each provide:

- **shell**: `home/zshrc` (macOS) and `home/bashrc` (Linux) source `~/.config/zsh/platform.zsh` / `~/.config/bash/platform.bash` (PNPM path, plugin locations, OS-specific aliases).
- **ghostty**: `home/config/ghostty/config` includes `~/.config/ghostty/platform` (font, window decorations, macOS option-as-alt).

macOS is the source of truth: when both systems configure the same tool, the macOS version goes in `home/config`.

## Theme

Everything is Catppuccin Mocha, written directly in each tool's config: starship, lazygit, fzf (`home/zshrc`, `home/bashrc`), ghostty, bat, btop, yazi (`flavors/catppuccin-mocha.yazi`), neovim, quickshell (`Theme.qml`), hyprland, hyprlock, Kvantum (`catppuccin-mocha-mauve`) and GTK (Adwaita recolored in `gtk-3.0/gtk.css` and `gtk-4.0/gtk.css`, no GTK theme package needed; icons are Papirus-Dark). The exception is fastfetch: a Homura Akemi text palette, with the OS logo in the Nix blues.

## Neovim

`home/config/nvim` is a [LazyVim](https://www.lazyvim.org) config with the Catppuccin Mocha colorscheme. Language extras (LSP, treesitter, formatters, linters) are imported in `lua/config/lazy.lua`: Markdown, JavaScript/TypeScript, JSON, Go, Rust, C# and Terraform. Mason installs the language servers on first launch, which needs `node`/`npm`, `go`, `cargo` and `dotnet` on the `PATH` (e.g. through mise). `:LazyHealth` and `:Mason` show what is missing.

## Prerequisites

- Git
- macOS: [Determinate Nix](https://determinate.systems/nix-installer) and [Homebrew](https://brew.sh) (nix-darwin installs casks through it)

## Installation

1. Clone this repository with its submodules into your home directory:

   ```sh
   git clone --recursive git@github.com:hlaclau/dotfiles.git ~/dotfiles
   cd ~/dotfiles
   ```

2. Install packages and link the dotfiles. On macOS this applies the flake (first run: `sudo nix run nix-darwin/master#darwin-rebuild -- switch --flake ~/dotfiles#macbook`, afterwards `just switch`). Existing symlinks or files in the way make Home Manager stop, so remove them first. On NixOS, the first run is `sudo nixos-rebuild switch --flake ~/dotfiles#nixos`; `just` is available after that:

   ```sh
   just switch
   ```

3. Fetch the submodules:

   ```sh
   just submodules
   ```

## NixOS

`nixosConfigurations.nixos` (`nix/hosts/nixos`) is the whole desktop: system config in `configuration.nix`, the same home-manager modules as the other hosts (`common.nix` and `linux-desktop.nix`), dotfiles linked by `dotfiles.nix`. `just build` builds it, `just switch` applies it.

**Gaming**: Steam (with Proton-GE and a gamescope session), GameMode and MangoHud. Per-game launch options: `gamemoderun mangohud %command%`.

**Adding a machine**: copy `nix/hosts/nixos` to `nix/hosts/<name>`, adjust `hardware-configuration.nix`, and add a `nixosConfigurations.<name>` entry in `flake.nix` (copy `nixos`). `HOST=<name> just switch` applies it. Packages every machine shares go in `nix/modules/common.nix`, Linux desktop packages in `linux-desktop.nix`, machine specifics in the host's `configuration.nix`.

## Hyprland desktop

The NixOS setup runs Hyprland with a Lua config (`home/config/hypr/hyprland.lua`, binds in `bindings.lua`) and a [Quickshell](https://quickshell.org) shell in `home/config/quickshell`:

- **Dynamic island** hanging from the top of each screen: clock, now playing, notifications (it replaces a notification daemon), volume popup and a REC timer. Click it or press `SUPER + I` to open the control center, a dimmed overlay with a dock at the top and Home, Audio, Network, Clipboard, Hyprland, Screens, Resources, Calendar (with weather), Emoji, Music (spectrum), Floating image and Crosshair panels you can drag, resize and pin (pinned ones stay on screen, clickable, after the overlay closes). Open panels, pins and positions are remembered. A pinned floating image drops its frame and lets clicks through; the crosshair is drawn at the middle of the screen (`qs ipc call island toggleCrosshair`), and `qs ipc call island panel <id>` opens or closes any panel, so both can have a key.
- **Workspace overview** with live window previews: `SUPER + Tab`.
- **Top bar**: a solid strip the island grows out of, with rounded screen corners. Workspaces with app icons, the focused window, weather, CPU/RAM/GPU rings, tray, network/audio/notifications and the date. Hover a chip for details: graphs, a forecast, volume sliders, a calendar.
- **Launcher**: [Vicinae](https://vicinae.com), a command palette for apps, calculator, clipboard history, emoji and file search: `SUPER + Space`.
- **Wallpaper picker**: your collection plus wallhaven.cc search; downloads go to `~/Pictures/Wallpapers`, and the choice per screen is remembered: `SUPER + W`.
- **Screens** (overlay panel, `SUPER + SHIFT + P`): switch each monitor on or off, keep only one, or mirror one on another (for a console or a work pc). It applies live through `hyprctl eval` and `Restore` goes back to `hyprland.lua`; the last screen can't be turned off.

Press `SUPER + /` for a searchable list of every keybind.

Quickshell runs as a systemd user service (`home/config/systemd/user/quickshell.service`) so it comes back if it crashes: `systemctl --user restart quickshell` restarts it, `journalctl --user -u quickshell` shows its logs.

## Recipes

Run `just` to list all recipes.

| Recipe | Description |
|------|-------------|
| `just submodules` | Fetch git submodules (recursive) |
| `just switch` | Apply the Nix config (nix-darwin on macOS, nixos-rebuild on NixOS) |
| `just build` | Build the NixOS config without activating it |
| `just update` | Update flake inputs, then apply the config |

## Updating

```sh
cd ~/dotfiles
git pull
just submodules
just switch
```
