#!/usr/bin/env bash
# SUPER+SHIFT+W: pick a wallpaper (with thumbnails) from ~/Pictures/Wallpapers and Fedora's backgrounds.
# Sets it live through hyprpaper and points ~/.config/hypr/current-wallpaper at it; hyprpaper.conf loads that at login.
current="$HOME/.config/hypr/current-wallpaper"
cache="${XDG_CACHE_HOME:-$HOME/.cache}/wallpaper-thumbs"
mkdir -p "$cache" "$HOME/Pictures/Wallpapers"

mapfile -t files < <(find "$HOME/Pictures/Wallpapers" /usr/share/backgrounds -type f \
    \( -iname '*.jpg' -o -iname '*.jpeg' -o -iname '*.png' -o -iname '*.webp' -o -iname '*.jxl' \) 2>/dev/null | sort)
[ ${#files[@]} -gt 0 ] || exit 0

# Start the list on the wallpaper in use.
sel=0
now=$(readlink -f "$current")
for n in "${!files[@]}"; do [ "${files[n]}" = "$now" ] && sel=$n; done

# Build the whole list first: fuzzel's --select-index fails if entries are still streaming in.
list=$(mktemp); trap 'rm -f "$list"' EXIT
for f in "${files[@]}"; do
    t="$cache/$(printf %s "$f" | md5sum | cut -c1-16).png"
    [ "$t" -nt "$f" ] || magick "$f" -thumbnail 320x180^ -gravity center -extent 320x180 "$t" 2>/dev/null
    printf '%s\0icon\x1f%s\n' "$(basename "$f")" "$t"
done > "$list"

i=$(fuzzel --dmenu --index --select-index "$sel" --prompt '󰸉  ' --line-height 90 --lines 6 --width 50 < "$list") || exit 0

wall=${files[i]}
ln -sfn "$wall" "$current"
hyprctl hyprpaper wallpaper ",$wall" >/dev/null
