#!/usr/bin/env bash
# Notification history in fuzzel (newest first). The pick's text is copied to the clipboard.
# The first entry clears the history: makoctl has no command for that, so mako is restarted.
json=$(makoctl history -j)
[ "$(jq length <<<"$json")" -gt 0 ] || { notify-send "Notifications" "History is empty"; exit 0; }
i=$({ echo "󰎟  Clear history"; jq -r '.[] | [.app_name // "", .summary, .body] | map(gsub("\n"; " ")) | "\(.[0])  │  \(.[1])  \(.[2])"' <<<"$json"; } |
    fuzzel --dmenu --index --prompt '󰂚  ' --width 80) || exit 0
if [ "$i" -eq 0 ]; then
    pkill -x mako
    setsid -f mako
    exit 0
fi
jq -r ".[$((i - 1))] | if .body == \"\" then .summary else \"\(.summary)\n\(.body)\" end" <<<"$json" | wl-copy
