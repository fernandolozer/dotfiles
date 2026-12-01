#!/usr/bin/env bash
# KDE Plasma look & feel. Safe to re-run: only sets keys, never replaces whole config files.
# Run after deps.sh (fonts, Papirus) and bootstrap.sh (Konsole profile/colorscheme).
set -euo pipefail

if [ "$EUID" -eq 0 ]; then
    echo "Run this script as your normal user, not root."
    exit 1
fi

UI_FONT="Adwaita Sans"
MONO_FONT="Adwaita Mono"
qfont() { echo "$1,$2,-1,5,${3:-400},0,0,0,0,0,0,0,0,0,0,1"; }  # Qt font string: family,size,...,weight

echo "Colours: Breeze Dark + accent from wallpaper..."
plasma-apply-lookandfeel -a org.kde.breezedark.desktop  # no --resetLayout, so panels are kept
plasma-apply-colorscheme BreezeDark || true            # exits non-zero if already applied
kwriteconfig6 --group General --key accentColorFromWallpaper true

echo "Icons: Papirus..."
/usr/libexec/plasma-changeicons Papirus  # after look-and-feel, which resets icons to Breeze

echo "Fonts: $UI_FONT / $MONO_FONT, slight hinting, RGB subpixel..."
for key in font menuFont toolBarFont; do
    kwriteconfig6 --group General --key "$key" "$(qfont "$UI_FONT" 10)"
done
kwriteconfig6 --group General --key smallestReadableFont "$(qfont "$UI_FONT" 8)"
kwriteconfig6 --group General --key fixed "$(qfont "$MONO_FONT" 10)"
kwriteconfig6 --group WM --key activeFont "$(qfont "$UI_FONT" 10 600)"
kwriteconfig6 --group General --key XftAntialias true
kwriteconfig6 --group General --key XftHintStyle hintslight
kwriteconfig6 --group General --key XftSubPixel rgb

echo "GTK apps (Chrome, Slack): same fonts + dark preference..."
gsettings set org.gnome.desktop.interface font-name "$UI_FONT 10"
gsettings set org.gnome.desktop.interface monospace-font-name "$MONO_FONT 10"
gsettings set org.gnome.desktop.interface color-scheme prefer-dark

echo "KWin: blur..."
kwriteconfig6 --file kwinrc --group Plugins --key blurEnabled true

echo "Konsole: default profile..."
kwriteconfig6 --file konsolerc --group "Desktop Entry" --key DefaultProfile GNOME.profile

# Live-reload what can be reloaded; the rest applies after logging out and back in.
qdbus-qt6 org.kde.KWin /KWin reconfigure 2>/dev/null || true
dbus-send --session --type=signal /KGlobalSettings org.kde.KGlobalSettings.notifyChange int32:0 int32:0 || true

if [ "${1:-}" = "--panels" ]; then
    echo "Panels: translucent everywhere, clock on every top bar, dock on every screen..."
    # Only adds what is missing, so re-running doesn't duplicate panels or clocks.
    qdbus-qt6 org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript '
    var docked = {};
    panels().forEach(function (p) {
        p.opacity = "translucent";
        if (p.location == "top" && p.widgets("org.kde.plasma.digitalclock").length == 0)
            p.addWidget("org.kde.plasma.digitalclock");
        if (p.location == "bottom" && p.widgets("org.kde.plasma.icontasks").length > 0)
            docked[p.screen] = true;
    });
    for (var s = 0; s < screenCount; s++) {
        if (docked[s]) continue;
        var d = new Panel("org.kde.panel");
        d.screen = s;
        d.location = "bottom";
        d.height = 80;
        d.floating = true;
        d.lengthMode = "fit";
        d.hiding = "dodgewindows";
        d.opacity = "translucent";
        var t = d.addWidget("org.kde.plasma.icontasks");
        t.currentConfigGroup = ["General"];
        t.writeConfig("launchers", "applications:org.kde.konsole.desktop,preferred://browser");
    }'
else
    echo "Skipping panels (run with --panels to add docks/clocks and make panels translucent)."
fi

echo ""
echo "KDE setup complete. Restart open apps, or log out and back in, to pick up fonts everywhere."
