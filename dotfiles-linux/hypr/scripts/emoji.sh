#!/usr/bin/env bash
# Emoji picker in fuzzel: types the pick into the focused window and copies it.
# The list comes from unicode-emoji's emoji-test.txt, parsed once into a cache.
src=/usr/share/unicode/emoji/emoji-test.txt
cache="${XDG_CACHE_HOME:-$HOME/.cache}/emoji-list"
[ "$cache" -nt "$src" ] || sed -n 's/^[^#]*; fully-qualified *# \([^ ]*\) E[0-9.]* \(.*\)$/\1 \2/p' "$src" > "$cache"

pick=$(fuzzel --dmenu --prompt '󰞅  ' --width 50 < "$cache") || exit 0
emoji=${pick%% *}
wl-copy -n "$emoji"
sleep 0.15  # give focus back to that window after fuzzel closes
wtype "$emoji"
