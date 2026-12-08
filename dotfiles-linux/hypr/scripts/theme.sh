#!/usr/bin/env bash
# Theme picker (SUPER+SHIFT+Y). One palette in themes/<id>.theme colours every app:
#   theme.sh            pick a theme in fuzzel (with colour swatches), apply it and reload everything
#   theme.sh <id>       apply that theme and reload everything
#   theme.sh --apply    write the current theme's files without reloading (Hyprland start, bootstrap.sh)
# Generated files live outside the repo: ~/.config/hypr/theme/, waybar/colors.css + theme.jsonc, mako/colors,
# fuzzel/colors.ini, rofi/colors.rasi and kitty/theme.conf. The configs in the repo include them.
set -euo pipefail
themes="$(cd "$(dirname "$(readlink -f "$0")")/../../themes" && pwd)"
state="$HOME/.config/hypr/theme"
mkdir -p "$state" ~/.config/waybar ~/.config/mako ~/.config/fuzzel ~/.config/rofi ~/.config/kitty

current() { cat "$state/current" 2>/dev/null || echo kanagawa; }

pick() {
    local swatches="${XDG_CACHE_HOME:-$HOME/.cache}/theme-swatches" list ids sel=0 n i
    mkdir -p "$swatches"
    mapfile -t ids < <(ls "$themes" | sed -n 's/\.theme$//p')
    list=$(mktemp)
    for n in "${!ids[@]}"; do
        [ "${ids[n]}" = "$(current)" ] && sel=$n
        (   source "$themes/${ids[n]}.theme"
            png="$swatches/${ids[n]}.png"
            [ "$png" -nt "$themes/${ids[n]}.theme" ] ||
                magick -size 24x48 xc:"#$accent" xc:"#$bg" xc:"#$fg" xc:"#$blue" xc:"#$violet" \
                    xc:"#$green" xc:"#$yellow" xc:"#$orange" xc:"#$red" +append "$png"
            printf '%s\0icon\x1f%s\n' "$name" "$png" )
    done > "$list"
    # Whole list first: fuzzel's --select-index fails while entries are still streaming in.
    i=$(fuzzel --dmenu --index --select-index "$sel" --prompt '󰏘  ' --line-height 40 --lines 8 --width 40 < "$list") || i=""
    rm -f "$list"
    [ -n "$i" ] && echo "${ids[i]}"
}

write_files() {
    local id=$1 f="$themes/$1.theme"
    [ -f "$f" ] || { echo "No theme '$id' in $themes" >&2; exit 1; }
    source "$f"
    echo "$id" > "$state/current"

    # Hyprland: borders and background (hyprland.lua dofile()s this)
    cat > "$state/colors.lua" <<EOF
return { bg = "$bg", bg_alt = "$bg_alt", fg = "$fg", blue = "$blue", accent = "$accent" }
EOF

    # Lock screen (sourced by hyprlock.conf)
    cat > "$state/hyprlock.conf" <<EOF
\$bg = rgb($bg)
\$bg_alt = rgb($bg_alt)
\$fg = rgb($fg)
\$blue = rgb($blue)
\$yellow = rgb($yellow)
\$red = rgb($red)
EOF

    # Waybar (@import in style.css)
    printf '@define-color %s #%s;\n' accent "$accent" bg "$bg" bg-alt "$bg_alt" fg "$fg" dim "$dim" blue "$blue" \
        violet "$violet" green "$green" yellow "$yellow" orange "$orange" red "$red" > ~/.config/waybar/colors.css
    # Waybar calendar markup can't use CSS colours ("include" in config.jsonc)
    cat > ~/.config/waybar/theme.jsonc <<EOF
{ "clock": { "calendar": { "format": { "today": "<span color='#$yellow'><b>{}</b></span>" } } } }
EOF

    # Mako (include= in mako/config)
    cat > ~/.config/mako/colors <<EOF
background-color=#${bg}f2
text-color=#$fg
border-color=#$accent
progress-color=over #$sel

[urgency=high]
border-color=#$red
EOF

    # Fuzzel (include= in fuzzel.ini)
    cat > ~/.config/fuzzel/colors.ini <<EOF
[colors]
background=${bg}f2
text=${fg}ff
prompt=${accent}ff
input=${fg}ff
match=${yellow}ff
selection=${sel}ff
selection-text=${fg}ff
selection-match=${yellow}ff
border=${accent}ff
EOF

    # Rofi (@import in rofi/config.rasi)
    printf '* { bg: #%sf2; fg: #%s; accent: #%s; sel: #%s; }\n' "$bg" "$fg" "$accent" "$sel" > ~/.config/rofi/colors.rasi

    # kitty: its own full 16-colour version of the theme, or (kitty="" in the theme) one built from the palette.
    # Keep the old file if the export fails.
    if [ -z "$kitty" ]; then
        local black=$bg_alt white=$fg
        [ "$mode" = light ] && { black=$fg; white=$bg_alt; }
        printf '%s #%s\n' background "$bg" foreground "$fg" cursor "$fg" selection_background "$sel" \
            selection_foreground "$fg" color0 "$black" color8 "$dim" color1 "$red" color9 "$red" \
            color2 "$green" color10 "$green" color3 "$yellow" color11 "$yellow" color4 "$blue" color12 "$blue" \
            color5 "$violet" color13 "$violet" color6 "${cyan:-$blue}" color14 "${cyan:-$blue}" \
            color7 "$white" color15 "$white" > ~/.config/kitty/theme.conf
    elif kitty +kitten themes --dump-theme "$kitty" > "$state/kitty.tmp" 2>/dev/null && [ -s "$state/kitty.tmp" ]; then
        mv "$state/kitty.tmp" ~/.config/kitty/theme.conf
    else
        rm -f "$state/kitty.tmp"; echo "kitty theme '$kitty' not found; kept the previous one" >&2
    fi

    # GTK apps (Chrome, Slack, Firefox, Zed follow this through the portal)
    local gtk=Breeze-Dark icons=Papirus-Dark kde=BreezeDark
    [ "$mode" = light ] && { gtk=Breeze; icons=Papirus-Light; kde=BreezeLight; }
    gsettings set org.gnome.desktop.interface color-scheme "prefer-$mode"
    gsettings set org.gnome.desktop.interface gtk-theme "$gtk"
    gsettings set org.gnome.desktop.interface icon-theme "$icons"

    # Qt/KDE apps (Dolphin, Kate) read kdeglobals through QT_QPA_PLATFORMTHEME=kde
    plasma-apply-colorscheme "$kde" >/dev/null 2>&1 || true
    kwriteconfig6 --file kdeglobals --group Icons --key Theme "$icons"
}

reload_all() {
    hyprctl reload >/dev/null
    pkill -USR2 -x waybar || true   # waybar reloads config and style
    makoctl reload 2>/dev/null || true
    pkill -USR1 -x kitty || true    # kitty reloads its config
    notify-send "Theme" "$1"
}

case "${1:-}" in
    --apply) write_files "$(current)" ;;
    "")      id=$(pick) || true; [ -n "${id:-}" ] || exit 0
             write_files "$id"; reload_all "$name" ;;
    *)       write_files "$1"; reload_all "$name" ;;
esac
