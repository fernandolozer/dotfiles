#!/usr/bin/env bash
set -euo pipefail

DOTFILES_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

# Create symlink helper: backup existing file, then symlink
link() {
    local src="$1"
    local dest="$2"

    if [ -e "$dest" ] && [ ! -L "$dest" ]; then
        echo "Backing up existing $dest -> ${dest}.bak"
        mv "$dest" "${dest}.bak"
    fi

    mkdir -p "$(dirname "$dest")"
    ln -sfn "$src" "$dest"  # -n: on re-run, replace a dir symlink instead of linking inside it
    echo "Linked: $dest -> $src"
}

### Home dotfiles
echo "Linking home dotfiles..."
link "$DOTFILES_DIR/home/.gitconfig"              "$HOME/.gitconfig"
link "$DOTFILES_DIR/home/.gitignore"              "$HOME/.gitignore"
link "$DOTFILES_DIR/home/.gitattributes"          "$HOME/.gitattributes"
link "$DOTFILES_DIR/home/.npmrc"                  "$HOME/.npmrc"
link "$DOTFILES_DIR/home/.gemrc"                  "$HOME/.gemrc"
link "$DOTFILES_DIR/home/.p10k.zsh"               "$HOME/.p10k.zsh"

### direnv
# ~/projects uses a separate Claude Code install/config (CLAUDE_CONFIG_DIR)
echo "Linking direnv project config..."
link "$DOTFILES_DIR/direnv/projects.envrc"        "$HOME/projects/.envrc"
if command -v direnv &>/dev/null; then
    direnv allow "$HOME/projects"
    echo "direnv: allowed $HOME/projects/.envrc"
fi

### Terminals
echo "Linking Konsole and kitty configs..."
link "$DOTFILES_DIR/konsole/Adwaita.colorscheme"  "$HOME/.local/share/konsole/Adwaita.colorscheme"
link "$DOTFILES_DIR/konsole/GNOME.profile"        "$HOME/.local/share/konsole/GNOME.profile"
if command -v kwriteconfig6 &>/dev/null; then
    kwriteconfig6 --file konsolerc --group "Desktop Entry" --key DefaultProfile GNOME.profile
    echo "Konsole default profile: GNOME.profile"
fi
link "$DOTFILES_DIR/kitty/kitty.conf"             "$HOME/.config/kitty/kitty.conf"

### Espanso
echo 'Linking espanso base file and config'
link "$DOTFILES_DIR/espanso/base.yml"                  "$HOME/.config/espanso/match/base.yml"
link "$DOTFILES_DIR/espanso/config.yml"                "$HOME/.config/espanso/config/default.yml"

### KDE global shortcuts
echo "Linking KDE global shortcuts..."
link "$DOTFILES_DIR/kde/kglobalshortcutsrc"       "$HOME/.config/kglobalshortcutsrc"

### Hyprland (+ Waybar, Mako, Fuzzel)
echo "Linking Hyprland configs..."
link "$DOTFILES_DIR/hypr/hyprland.lua"            "$HOME/.config/hypr/hyprland.lua"
link "$DOTFILES_DIR/hypr/hypridle.conf"           "$HOME/.config/hypr/hypridle.conf"
link "$DOTFILES_DIR/hypr/hyprlock.conf"           "$HOME/.config/hypr/hyprlock.conf"
link "$DOTFILES_DIR/hypr/hyprpaper.conf"          "$HOME/.config/hypr/hyprpaper.conf"
link "$DOTFILES_DIR/hypr/hyprsunset.conf"         "$HOME/.config/hypr/hyprsunset.conf"
# Wallpaper in use (changed with SUPER+SHIFT+W); start with Fedora's default if none is set yet.
[ -e "$HOME/.config/hypr/current-wallpaper" ] || ln -sfn /usr/share/backgrounds/f45/default/f45-01-night.jxl "$HOME/.config/hypr/current-wallpaper"
link "$DOTFILES_DIR/hypr/scripts"                 "$HOME/.config/hypr/scripts"
link "$DOTFILES_DIR/hypr/hosts"                   "$HOME/.config/hypr/hosts"
# hyprlock's PAM stack without pam_fprintd (it blocks the password ~30s; hyprlock does fingerprint itself).
# Copied as root, not linked: a user-writable PAM file would let anything running as you rewrite login rules.
if ! cmp -s "$DOTFILES_DIR/hypr/pam.d/hyprlock" /etc/pam.d/hyprlock; then
    sudo install -m 644 -o root -g root "$DOTFILES_DIR/hypr/pam.d/hyprlock" /etc/pam.d/hyprlock
    echo "Installed: /etc/pam.d/hyprlock"
fi
link "$DOTFILES_DIR/dbus/org.freedesktop.secrets.service" "$HOME/.local/share/dbus-1/services/org.freedesktop.secrets.service"  # KDE wallet answers password requests, not gnome-keyring
link "$DOTFILES_DIR/waybar/config.jsonc"          "$HOME/.config/waybar/config.jsonc"
link "$DOTFILES_DIR/waybar/style.css"             "$HOME/.config/waybar/style.css"
link "$DOTFILES_DIR/waybar/worldclock.sh"         "$HOME/.config/waybar/worldclock.sh"
link "$DOTFILES_DIR/mako/config"                  "$HOME/.config/mako/config"
link "$DOTFILES_DIR/fuzzel/fuzzel.ini"            "$HOME/.config/fuzzel/fuzzel.ini"
link "$DOTFILES_DIR/rofi/config.rasi"             "$HOME/.config/rofi/config.rasi"
# Colour theme (switch with SUPER+SHIFT+Y): write the current one, Kanagawa on a fresh machine.
"$DOTFILES_DIR/hypr/scripts/theme.sh" --apply

### fastfetch
echo "Linking fastfetch config..."
mkdir -p "$HOME/.config/fastfetch"
link "$DOTFILES_DIR/home/fastfetch.config.jsonc"  "$HOME/.config/fastfetch/config.jsonc"

### Neovim
echo "Linking Neovim config..."
mkdir -p "$HOME/.config/nvim/lua/config"
link "$DOTFILES_DIR/nvim/init.lua"                "$HOME/.config/nvim/init.lua"
link "$DOTFILES_DIR/nvim/lua/config/lazy.lua"     "$HOME/.config/nvim/lua/config/lazy.lua"
link "$DOTFILES_DIR/nvim/lua/plugins"             "$HOME/.config/nvim/lua/plugins"

### Yazi
echo "Linking Yazi config..."
mkdir -p "$HOME/.config/yazi"
link "$DOTFILES_DIR/yazi/yazi.toml"               "$HOME/.config/yazi/yazi.toml"
link "$DOTFILES_DIR/yazi/theme.toml"              "$HOME/.config/yazi/theme.toml"

### Zed
echo "Linking Zed settings and keymap (extensions in auto_install_extensions install on first start)..."
mkdir -p "$HOME/.config/zed"
link "$(dirname "$DOTFILES_DIR")/zed/settings.json" "$HOME/.config/zed/settings.json"
link "$(dirname "$DOTFILES_DIR")/zed/keymap.json" "$HOME/.config/zed/keymap.json"

### Rider keymap
# Rider must be closed: it rewrites options/linux/keymap.xml on exit.
echo "Linking Rider keymap..."
for rider_dir in "$HOME"/.config/JetBrains/Rider*/; do
    [ -d "$rider_dir" ] || { echo "  No Rider config dir yet — start Rider once, then re-run"; break; }
    link "$(dirname "$DOTFILES_DIR")/keymaps/rider_keymap.xml" "${rider_dir}keymaps/rider_keymap.xml"
    keymap_name=$(grep -oP '<keymap[^>]*name="\K[^"]+' "$(dirname "$DOTFILES_DIR")/keymaps/rider_keymap.xml")
    mkdir -p "${rider_dir}options/linux"
    cat > "${rider_dir}options/linux/keymap.xml" << EOF
<application>
  <component name="KeymapManager">
    <active_keymap name="$keymap_name" />
  </component>
</application>
EOF
    echo "  Active keymap set to '$keymap_name' in $rider_dir"
done

### Zsh
echo "Setting up zsh..."
if ! command -v zsh &>/dev/null; then
    sudo dnf install -y zsh
fi
if [ "$SHELL" != "$(which zsh)" ]; then
    sudo chsh -s "$(which zsh)" "$USER"
    echo "Default shell set to zsh — log out and back in for it to take effect"
else
    echo "zsh already the default shell"
fi

### Zsh profile
echo "Linking zsh profile..."
# Append a source line to .zshrc if not already present
ZSHRC="$HOME/.zshrc"
SOURCE_LINE="source \"$DOTFILES_DIR/zshrc.zsh\""

touch "$ZSHRC"
if ! grep -qF "$SOURCE_LINE" "$ZSHRC"; then
    echo "" >> "$ZSHRC"
    echo "# dotfiles-linux" >> "$ZSHRC"
    echo "$SOURCE_LINE" >> "$ZSHRC"
    echo "Added source line to $ZSHRC"
else
    echo "Source line already present in $ZSHRC"
fi

# configure headphones to work everytime.
mkdir -p ~/.config/wireplumber/main.lua.d/
touch ~/.config/wireplumber/main.lua.d/99-headphones-profile.lua
cat > ~/.config/wireplumber/main.lua.d/99-headphones-profile.lua << 'EOF'
rule = {
  matches = {
    {
      { "device.name", "=", "alsa_card.pci-0000_00_1f.3-platform-skl_hda_dsp_generic" },
    },
  },
  apply_properties = {
    ["device.profile"] = "HiFi (HDMI1, HDMI2, HDMI3, Headphones, Mic1, Mic2)",
  },
}

table.insert(alsa_monitor.rules, rule)
EOF

### Kanata
echo "Linking kanata config..."
mkdir -p "$HOME/.config/kanata"
link "$DOTFILES_DIR/kanata/kanata.kbd"     "$HOME/.config/kanata/kanata.kbd"
mkdir -p "$HOME/.config/systemd/user"
link "$DOTFILES_DIR/kanata/kanata.service" "$HOME/.config/systemd/user/kanata.service"
systemctl --user daemon-reload
systemctl --user enable --now kanata \
    || echo "  Note: kanata service could not start — log out and back in for group changes to take effect, then run: systemctl --user enable --now kanata"

echo ""
echo "Bootstrap complete."
