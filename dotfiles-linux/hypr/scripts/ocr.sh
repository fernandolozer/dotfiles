#!/usr/bin/env bash
# Select a region, read its text with tesseract (English + Portuguese) and copy it.
g=$(slurp) || exit 0
text=$(grim -g "$g" - | tesseract -l eng+por - - 2>/dev/null)
[ -n "${text//[[:space:]]/}" ] || { notify-send "Text from screen" "No text found"; exit 0; }
wl-copy <<<"$text"
notify-send "Text from screen" "$(head -c 200 <<<"$text")"
