#!/usr/bin/env bash
# Installs Hyprland (0.57+, Lua config) and everything hypr/hyprland.lua calls.
# Run after deps.sh (kitty, firefox, Slack flatpak), then ./bootstrap.sh to link the configs.
# Afterwards log out and pick "Hyprland" on the login screen.
set -euo pipefail

if [ "$EUID" -eq 0 ]; then
    echo "Run this script as your normal user, not root."
    exit 1
fi

# satty, SwayOSD, kooha, nwg-displays and nwg-look come from the Terra repo, which deps.sh enables.
echo "Enabling the Hyprland COPR (Fedora's own hyprland is too old for the Lua config)..."
sudo dnf copr enable -y lionheartp/Hyprland

echo "Installing Hyprland and its desktop pieces..."
sudo dnf install -y \
    hyprland hyprpolkitagent hypridle hyprlock hyprland-guiutils xdg-desktop-portal-hyprland \
    waybar mako fuzzel rofi kitty dolphin \
    network-manager-applet blueman pavucontrol libnotify \
    grim slurp satty wl-clipboard cliphist ImageMagick \
    brightnessctl playerctl wireplumber jq \
    hyprpaper hyprsunset hyprpicker SwayOSD udiskie wtype kooha nwg-displays nwg-look \
`    qalculate tesseract tesseract-langpack-por unicode-emoji

sudo dnf install -y cmake meson cpio pkgconf-pkg-config gcc-c++ git hyprland-devel

# hyprpm needs a running Hyprland (it reads the version from it), so this part only works inside a Hyprland session.
if [ -n "${HYPRLAND_INSTANCE_SIGNATURE:-}" ]; then
    echo "Building the Hyprspace overview plugin (rebuilt by 'hyprpm update' after each Hyprland update)..."
    hyprpm update
    hyprpm list | grep -q Hyprspace || hyprpm add https://github.com/KZDKM/Hyprspace  # add fails if it's already there
    hyprpm enable Hyprspace
    echo ""
    echo "Hyprland installed. Run ./bootstrap.sh to link the configs if you haven't yet."
else
    echo ""
    echo "Hyprland installed. Run ./bootstrap.sh to link the configs, then log out and pick Hyprland."
    echo "Once inside Hyprland, run this script again to build the Hyprspace overview plugin (SUPER + A)."
fi
