# my dotfiles

Dotfiles for macOS, NixOS and Arch Linux, themed with Catppuccin Mocha by default and switchable with `mise run theme`. Packages and the dotfile symlinks are managed by a Nix flake (nix-darwin + Home Manager on macOS, standalone Home Manager on Arch), and [mise](https://mise.jdx.dev) tasks wrap the common commands.

## Layout

```
home/config/      every app config, linked to ~/.config/<app>: nvim, ghostty, starship, lazygit, fastfetch, btop, bat, mpv, yazi, mise, omniwm (mac), hypr, quickshell, qt6ct, Kvantum, systemd (Arch)
home/platform/    per-OS files linked file by file: darwin/ and linux/ (ghostty and zsh platform files, Arch ~/.local)
home/local/       scripts linked into ~/.local/bin
home/zshrc, home/ideavimrc   linked to ~/.zshrc and ~/.ideavimrc
nix/              flake modules (nix/modules: common, darwin, linux) and the hosts (nix/hosts/mac, nix/hosts/nixos)
packages/         package lists (not linked): arch/pacman.txt, arch/aur.txt
system/           system files (not linked): sddm login theme config, reflector, zram
scripts/          helper scripts used by the mise tasks
wallpapers/       wallpapers submodule
```

The symlinks point at this checkout (`~/dotfiles`, see `dotfiles.path` in `nix/modules/dotfiles.nix`), so editing a file here applies right away and tools can still write to their config.

When a tool needs per-OS settings, the shared config includes a `platform` file that `home/platform/darwin` and `home/platform/linux` each provide:

- **zsh**: `home/zshrc` sources `~/.config/zsh/platform.zsh` (PNPM path, plugin locations, OS-specific aliases).
- **ghostty**: `home/config/ghostty/config` includes `~/.config/ghostty/platform` (font, window decorations, macOS option-as-alt).

macOS is the source of truth: when both systems configure the same tool, the macOS version goes in `home/config`.

## Themes

`mise run theme` lists the themes and `mise run theme <name>` switches to one: Catppuccin (mocha, latte), Rosé Pine, Gruvbox, Tokyo Night, Nord, Dracula, Everforest, Kanagawa, Ayu Mirage, Poimandres, Osaka Jade, Void, One Dark Pro, Blue Hour and Magical Girl (a pastel white theme made for this repo). `mise run theme:apply` applies the current theme (Catppuccin Mocha on a fresh checkout).

- `themes/palettes/<name>.palette` holds the colors of a theme, using the Catppuccin slot names (`base`, `text`, `mauve`, ...). quickshell switches to the theme's wallpaper: `wallpapers/themes/<theme>.<ext>` (in the submodule) if you put one there, otherwise the file in `wallpapers/` named by the `wallpaper` line of the palette (`THEME_NO_WALLPAPER=1 mise run theme <name>` keeps the current one). To add a theme, copy a palette and change the hex values and the wallpaper.
- The checked-in configs are Catppuccin Mocha. `scripts/theme.sh` swaps every Mocha color for the same slot of the new palette and writes the result to `~/.config/theme/` (starship, lazygit, fastfetch, fzf, ghostty, nvim palette) or to gitignored files in the config dir of tools that only read their own (bat, btop, yazi). `.zshrc` and the ghostty config pick these up and fall back to Mocha when they are missing.
- neovim installs the colorscheme plugin of the current theme on its next start, which updates `lazy-lock.json`.
- Open a new shell for the prompt, lazygit and fzf. ghostty and btop reload on their own, nvim and yazi need a restart.
- On Arch it also themes: quickshell (reads `~/.config/theme/palette.json` and follows changes live), hyprland (borders and shadow, reloaded with `hyprctl reload`), hyprlock (recolored copy, started with `-c`), Kvantum (the Mocha Kvantum theme recolored into the gitignored `theme-current`). SDDM is themed by `mise run arch:sddm`, which recolors its config for the current theme.
- GTK (Thunar, GTK 3 and 4 apps): the built-in Adwaita theme recolored from the palette, no GTK theme package needed. GTK 3 ignores color overrides on its Adwaita, so `themes/templates/gtk3.css` (written in Mocha, recolored like the other configs) becomes the generated `gtk.css` with real widget rules; GTK 4 / libadwaita take named colors. The `gsettings` GTK theme is set to Adwaita and the icons switch between Papirus-Dark and Papirus-Light. Apps pick it up when they start (`thunar -q` restarts Thunar); the cursor and the arch:sddm wallpaper stay as they are.

## Neovim

`home/config/nvim` is a [LazyVim](https://www.lazyvim.org) config with the colorscheme of the current theme (Catppuccin Mocha by default). Language extras (LSP, treesitter, formatters, linters) are imported in `lua/config/lazy.lua`: Markdown, JavaScript/TypeScript, JSON, Go, Rust, C# and Terraform. Mason installs the language servers on first launch, which needs `node`/`npm`, `go`, `cargo` and `dotnet` on the `PATH` (e.g. through mise). `:LazyHealth` and `:Mason` show what is missing.

## Prerequisites

- Git and [mise](https://mise.jdx.dev) (on macOS, mise comes from the flake)
- macOS: [Determinate Nix](https://determinate.systems/nix-installer) and [Homebrew](https://brew.sh) (nix-darwin installs casks through it)
- Arch: `base-devel` (used to bootstrap `yay`)

## Installation

1. Clone this repository with its submodules into your home directory:

   ```sh
   git clone --recursive git@github.com:hlaclau/dotfiles.git ~/dotfiles
   cd ~/dotfiles
   mise trust
   ```

2. Install packages and link the dotfiles. On macOS this applies the flake (first run: `sudo nix run nix-darwin/master#darwin-rebuild -- switch --flake ~/dotfiles#macbook`, afterwards `mise run install`). Existing symlinks or files in the way make Home Manager stop, so remove them first. On Arch, install the pacman and AUR packages, then link the dotfiles with Home Manager (`home-manager switch --flake .#arch`, not tested yet):

   ```sh
   mise run install
   ```

3. Apply the current theme and fetch the submodules:

   ```sh
   mise run theme:apply
   ```

4. On Arch, apply the login screen theme (needs [SilentSDDM](https://github.com/uiriansan/SilentSDDM) installed):

   ```sh
   mise run arch:sddm
   ```

   Then the system services (mirror refresh, zram, trim, snapper snapshots of a btrfs `/`):

   ```sh
   mise run arch:system
   ```

## NixOS

`nixosConfigurations.nixos` (`nix/hosts/nixos`) is the whole desktop: system config in `configuration.nix`, the same home-manager modules as the other hosts (`common.nix` + `linux.nix`), dotfiles linked by `dotfiles.nix`. `mise run nix:build` builds it, `mise run nix:switch` applies it.

**Moving an Arch machine to NixOS without touching `/home`** (when `/home` is its own partition):

1. Back up `/home`, push this repo, and note the `/home` partition UUID (`lsblk -f`). Use UUIDs, `nvmeXnY` names can swap between boots.
2. Boot the NixOS ISO, format only the root and boot partitions, mount root at `/mnt`, boot at `/mnt/boot` and the existing `/home` at `/mnt/home`. Never format the home partition.
3. `nixos-generate-config --root /mnt`, copy its `/` and `/boot` entries into `nix/hosts/nixos/hardware-configuration.nix` (the `/home` entry is already there by UUID).
4. `nixos-install --flake /mnt/home/niz/dotfiles#nixos` (the repo is already in `/home`), then `nixos-enter --root /mnt -c 'passwd niz'` and reboot.
5. The user keeps uid/gid 1000 so existing files stay yours; home-manager moves conflicting dotfiles to `*.hm-bak`.

**Adding a machine**: copy `nix/hosts/nixos` to `nix/hosts/<name>`, adjust `hardware-configuration.nix`, and add a `nixosConfigurations.<name>` entry in `flake.nix` (copy `nixos`). `HOST=<name> mise run nix:switch` applies it. Packages every machine shares go in `nix/modules/common.nix`, Linux desktop packages in `linux.nix`, machine specifics in the host's `configuration.nix`.

Arch-only leftovers: `packages/arch`, `system/` (reflector, zram) and the `arch:*` tasks are not used on NixOS (zram, trim, snapshots and the udev rule are in `configuration.nix`). The SilentSDDM theme (`arch:sddm`) is not ported, NixOS uses the default SDDM theme.

## Hyprland desktop

The Arch setup runs Hyprland with a Lua config (`home/config/hypr/hyprland.lua`, binds in `bindings.lua`) and a [Quickshell](https://quickshell.org) shell in `home/config/quickshell`:

- **Dynamic island** hanging from the top of each screen: clock, now playing, notifications (it replaces a notification daemon), volume popup and a REC timer. Click it or press `SUPER + I` to open the control center, a dimmed overlay with a dock at the top and Home, Audio, Network, Clipboard, Hyprland, Screens, Resources, Calendar (with weather), Emoji, Music (spectrum), Floating image and Crosshair panels you can drag, resize and pin (pinned ones stay on screen, clickable, after the overlay closes). Open panels, pins and positions are remembered. A pinned floating image drops its frame and lets clicks through; the crosshair is drawn at the middle of the screen (`qs ipc call island toggleCrosshair`), and `qs ipc call island panel <id>` opens or closes any panel, so both can have a key.
- **Workspace overview** with live window previews: `SUPER + Tab`.
- **Top bar**: a solid strip the island grows out of, with rounded screen corners. Workspaces with app icons, the focused window, weather, CPU/RAM/GPU rings, tray, network/audio/notifications and the date. Hover a chip for details: graphs, a forecast, volume sliders, a calendar.
- **App launcher**: a full-screen grid of every app with search, most used first: `SUPER + Space`. Prefixes switch modes: `=` calc, `>` run, `?` web, `:` emoji, `/` files, `@` windows.
- **Wallpaper picker**: your collection plus wallhaven.cc search; downloads go to `~/Pictures/Wallpapers`, and the choice per screen is remembered: `SUPER + W`.
- **Theme picker**: cards with the palette of every theme, Enter or a click applies it with `scripts/theme.sh` (see Themes): `SUPER + SHIFT + W`, or `qs ipc call themes set <id>`.
- **Screens** (overlay panel, `SUPER + SHIFT + P`): switch each monitor on or off, keep only one, or mirror one on another (for a console or a work pc). It applies live through `hyprctl eval` and `Restore` goes back to `hyprland.lua`; the last screen can't be turned off.

Press `SUPER + /` for a searchable list of every keybind.

Quickshell runs as a systemd user service (`home/config/systemd/user/quickshell.service`) so it comes back if it crashes: `systemctl --user restart quickshell` restarts it, `journalctl --user -u quickshell` shows its logs.

## Tasks

Run `mise tasks` to list all available tasks.

| Task | Description |
|------|-------------|
| `mise run submodules` | Fetch git submodules (recursive) |
| `mise run theme:apply` | Fetch submodules, then apply the current theme |
| `mise run install` | Install packages for the current OS (on macOS: `nix:switch`) |
| `mise run nix:switch` | Apply the Nix config (nix-darwin on macOS, nixos-rebuild on NixOS) |
| `mise run nix:build` | Build the NixOS config without activating it |
| `mise run arch:install` | Install pacman and AUR packages |
| `mise run arch:sddm` | Apply the Catppuccin config to the SilentSDDM login theme |

## Updating

```sh
cd ~/dotfiles
git pull
mise run theme:apply   # also updates submodules
mise run install
```
