#!/usr/bin/env bash
# Clipboard history in rofi: text entries show their first 3 lines, copied PNGs show a thumbnail.
# The pick is copied back to the clipboard and pasted into the focused window.
# Previews are decoded once into a cache (cliphist entries never change), so only new entries cost anything.
cache="${XDG_CACHE_HOME:-$HOME/.cache}/cliphist-thumbs"
mkdir -p "$cache"

list=$(cliphist list)
mapfile -t ids < <(cut -f1 <<<"$list")

# Entries are separated by \x1e so they can hold newlines; "\0icon\x1f<path>" adds a thumbnail.
i=$(while IFS=$'\t' read -r id text; do
    # shortcut: only PNG gets a thumbnail; jpg/bmp/webp show cliphist's "[[ binary data ]]" line.
    if [[ $text == "[[ binary data "*" png "* ]]; then
        [ -s "$cache/$id.png" ] || cliphist decode "$id" > "$cache/$id.png"
        printf '%s\0icon\x1f%s\x1e' "$text" "$cache/$id.png"
    else
        # First 3 non-blank lines, tabs as spaces, each cut to 160 chars.
        [ -e "$cache/$id.txt" ] || cliphist decode "$id" | tr '\t\r\036' '   ' | grep -m3 '[^[:space:]]' | cut -c1-160 > "$cache/$id.txt"
        printf '%s\x1e' "$(cat "$cache/$id.txt")"
    fi
done <<<"$list" | rofi -dmenu -i -sep $'\x1e' -format i -p 'clip') || exit 0
[ -n "$i" ] || exit 0

cliphist decode "${ids[i]}" | wl-copy
# Paste it into the window that had focus (Ctrl+V; kitty is mapped to paste on Ctrl+V too).
sleep 0.15  # give focus back to that window after rofi closes
wtype -M ctrl v -m ctrl

# Drop cached previews of entries cliphist has since forgotten.
printf '%s\n' "${ids[@]}" | sed 's/$/.png/; p; s/png$/txt/' | sort > "$cache/.keep"
ls "$cache" | grep -E '\.(png|txt)$' | sort | comm -23 - "$cache/.keep" | sed "s|^|$cache/|" | xargs -r rm -f
