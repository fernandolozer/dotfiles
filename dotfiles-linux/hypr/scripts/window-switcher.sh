#!/usr/bin/env bash
# Alt+Tab: list every window (most recently used first, current one left out) in fuzzel,
# then focus the pick, which also switches to its workspace. Enter right away = previous window.
clients=$(hyprctl clients -j | jq -c '[.[] | select(.mapped and .focusHistoryID > 0)] | sort_by(.focusHistoryID)')
[ "$(jq length <<<"$clients")" -gt 0 ] || exit 0

i=$(jq -r '.[] | "\(.workspace.name)\t\(.class)\t\(.title)"' <<<"$clients" |
    column -t -s $'\t' |
    fuzzel --dmenu --index --prompt '  ' --width 80) || exit 0

addr=$(jq -r ".[$i].address" <<<"$clients")
hyprctl dispatch "hl.dsp.focus({ window = \"address:$addr\" })" >/dev/null
