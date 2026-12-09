# dotfiles-linux

Dotfiles and setup scripts for Fedora KDE. Mirrors the organization of `../dotfiles-windows`.

## Structure

```
dotfiles-linux/
├── bootstrap.sh        # Symlinks configs to their correct system locations
├── deps.sh             # Installs all packages and tools
├── kde.sh              # KDE Plasma look & feel (theme, fonts, icons, blur, panels)
├── hyprland.sh         # Installs Hyprland + Waybar, Mako, Fuzzel, etc. (COPR lionheartp/Hyprland)
├── themes/             # Colour themes for Hyprland, one palette per file (SUPER + SHIFT + Y)
├── exports.sh          # Environment variables (sourced by zshrc.zsh)
├── aliases.sh          # Shell aliases (sourced by zshrc.zsh)
├── functions.sh        # Shell functions (sourced by zshrc.zsh)
├── zshrc.zsh           # Main zsh entry point — sources everything above
├── components/
│   └── git.sh          # Git prompt/completion helpers
├── home/               # Dotfiles symlinked into $HOME
│   ├── .gitconfig
│   ├── .gitignore
│   ├── .gitattributes
│   ├── .npmrc
│   ├── .gemrc
│   ├── .p10k.zsh
│   └── fastfetch.config.jsonc
├── espanso/            # base.yml (snippets) + config.yml (settings, Alt+Space search off)
├── kde/                # kglobalshortcutsrc (KDE global shortcuts) → ~/.config
├── hypr/               # hyprland.lua, hypridle, hyprlock, hyprpaper, hyprsunset, scripts/ → ~/.config/hypr; pam.d/hyprlock → /etc/pam.d
├── waybar/             # Waybar bar config + style → ~/.config/waybar
├── mako/               # Notification daemon config → ~/.config/mako
├── fuzzel/             # App launcher config → ~/.config/fuzzel
├── rofi/               # Clipboard picker config → ~/.config/rofi
├── konsole/            # Konsole profile + Adwaita colours → ~/.local/share/konsole
├── kitty/              # kitty config → ~/.config/kitty
├── nvim/               # Neovim config → ~/.config/nvim
└── yazi/               # Yazi config → ~/.config/yazi
```

## First-time setup

### Step 1 — Install dependencies

```bash
./deps.sh
```

**Run as your normal user, not root.** The script calls `sudo` internally where elevation is needed (dnf, flatpak, chsh). Running it as root would install tools into `/root` instead of your home directory and change root's shell instead of yours.

This script:
- Enables RPM Fusion (free + nonfree) for additional packages
- Adds the official Brave Browser dnf repo
- Enables the Joplin community COPR
- Installs CLI tools and GUI apps via `dnf`: `git`, `neovim`, `fastfetch`, `yazi`, `gh`, `zsh`, `btop`, `firefox`, `brave-browser`, `celluloid`, `bottles`, `flatseal`, `joplin`, etc.
- Installs Obsidian and Slack via Flatpak (no stable RPM path)
- Installs Powerlevel10k (via oh-my-zsh) and the MesloLGM Nerd Font
- Installs `nvm` and the latest Node LTS
- Installs the Yazi Dracula flavor
- Checks for an existing SSH key in `~/.ssh` — generates one if none is found
- Sets `zsh` as your default shell

Log out and back in after this step so the shell change takes effect.

### Step 2 — Link config files

```bash
./bootstrap.sh
```

Run as your normal user. This symlinks all configs to their correct locations:

| Config | Destination |
|---|---|
| `home/.*` | `~/.gitconfig`, `~/.gitignore`, etc. |
| `home/fastfetch.config.jsonc` | `~/.config/fastfetch/config.jsonc` |
| `espanso/base.yml` | `~/.config/espanso/match/base.yml` |
| `espanso/config.yml` | `~/.config/espanso/config/default.yml` |
| `kde/kglobalshortcutsrc` | `~/.config/kglobalshortcutsrc` (log out and back in to apply) |
| `konsole/` | `~/.local/share/konsole/` |
| `kitty/` | `~/.config/kitty/` |
| `hypr/` | `~/.config/hypr/` (`hyprland.lua`, `hypridle.conf`, `hyprlock.conf`, `hyprpaper.conf`, `hyprsunset.conf`, `scripts/`) |
| `waybar/`, `mako/`, `fuzzel/`, `rofi/` | `~/.config/<name>/` |
| `nvim/` | `~/.config/nvim/` |
| `yazi/` | `~/.config/yazi/` |
| `zshrc.zsh` | sourced from `~/.zshrc` |

Any existing files that would be overwritten are backed up with a `.bak` extension first.

### Step 3 — KDE look & feel

```bash
./kde.sh            # theme, fonts, icons, blur, Konsole default profile
./kde.sh --panels   # also: translucent panels, clock on every top bar, dock on every screen
```

Fedora Light / Breeze Light with the accent colour from the wallpaper, Papirus icons, Adwaita Sans/Mono with slight hinting, blur, and matching GTK fonts so Chrome/Slack fit in. Safe to re-run: it only sets individual keys, and `--panels` only adds docks/clocks that are missing. Log out and back in afterwards. To switch to dark, change the four theme variables at the top of `kde.sh`.

### Step 4 (optional) — Hyprland

```bash
./hyprland.sh       # enables COPR lionheartp/Hyprland, installs Hyprland + bar, notifications, launcher, lock/idle, screenshot tools
./bootstrap.sh      # (re)link hypr/, waybar/, mako/, fuzzel/, rofi/
```

Hyprland 0.57+ uses a **Lua** config (`hypr/hyprland.lua`), so Fedora's own (older) package won't read it — hence the COPR. Log out and pick **Hyprland** on the login screen; KDE stays available. Press `SUPER + K` for all shortcuts. `SUPER + SHIFT + W` picks a wallpaper from `~/Pictures/Wallpapers` and Fedora's backgrounds. `SUPER + SHIFT + Y` picks a colour theme (19 of them: Kanagawa + Dragon/Lotus, Catppuccin Mocha/Macchiato/Frappé/Latte, Tokyo Night + Storm/Day, JetBrains Dark/Darcula/Light, Dracula, Carbonfox, Duskfox, Melange, Gruvbox Dark Soft, Zenburn) and recolours window borders, Waybar, Mako, Fuzzel, the lock screen, kitty and GTK apps at once. To add a theme, copy a file in `themes/` and change the colours; `hypr/scripts/theme.sh` writes the generated colour files outside the repo. On login it autostarts Waybar, Mako, hypridle, the polkit agent, tray applets, clipboard history, the wallpaper (hyprpaper), night light from 20:00 (hyprsunset), volume/brightness popups (SwayOSD) and USB auto-mount (udiskie), then Slack, Chrome, Firefox and kitty (edit the `AUTOSTART` block in `hyprland.lua`). Use **nwg-look** for GTK theme/cursor settings.

## After setup

Open a new terminal. Your zsh prompt will load `powerlevel10k`. Konsole uses the `GNOME` profile (Adwaita Mono); prompt icons fall back to the Nerd Font. If they show as boxes, set the profile font to **MesloLGM Nerd Font** (installed under `~/.local/share/fonts/MesloLGM`).

To update everything at once:

```bash
update
```

This runs `dnf upgrade`, `flatpak update`, gem/npm updates, and syncs Neovim plugins.
