#!/usr/bin/env bash
# Notification history in fuzzel (newest first). The pick's text is copied to the clipboard.
json=$(makoctl history -j)
[ "$(jq length <<<"$json")" -gt 0 ] || { notify-send "Notifications" "History is empty"; exit 0; }
i=$(jq -r '.[] | [.app_name // "", .summary, .body] | map(gsub("\n"; " ")) | "\(.[0])  │  \(.[1])  \(.[2])"' <<<"$json" |
    fuzzel --dmenu --index --prompt '󰂚  ' --width 80) || exit 0
jq -r ".[$i] | if .body == \"\" then .summary else \"\(.summary)\n\(.body)\" end" <<<"$json" | wl-copy
