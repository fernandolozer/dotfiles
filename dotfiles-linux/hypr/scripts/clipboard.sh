#!/usr/bin/env bash
# Clipboard history in fuzzel, with thumbnails for copied images. The pick is copied back to the clipboard.
# Images are decoded once into a cache and shown through fuzzel's rofi-style "\0icon\x1f<path>" entries.
thumbs="${XDG_CACHE_HOME:-$HOME/.cache}/cliphist-thumbs"
mkdir -p "$thumbs"

list=$(cliphist list)

pick=$(while IFS=$'\t' read -r id text; do
    # shortcut: fuzzel only draws PNG/SVG icons, so jpg/bmp/webp entries show as text only.
    if [[ $text == "[[ binary data "*" png "* ]]; then
        [ -s "$thumbs/$id.png" ] || cliphist decode "$id" > "$thumbs/$id.png"
        printf '%s\t%s\0icon\x1f%s\n' "$id" "$text" "$thumbs/$id.png"
    else
        printf '%s\t%s\n' "$id" "$text"
    fi
done <<<"$list" | fuzzel --dmenu --prompt 'clip  ' --line-height 72 --lines 8 --width 70) || exit 0

cliphist decode <<<"$pick" | wl-copy
# Paste it into the window that had focus (Ctrl+V; kitty is mapped to paste on Ctrl+V too).
sleep 0.15  # give focus back to that window after fuzzel closes
wtype -M ctrl v -m ctrl

# Drop thumbnails of entries cliphist has since forgotten.
cut -f1 <<<"$list" | sed 's/$/.png/' | sort > "$thumbs/.keep"
ls "$thumbs" | grep '\.png$' | sort | comm -23 - "$thumbs/.keep" | sed "s|^|$thumbs/|" | xargs -r rm -f
