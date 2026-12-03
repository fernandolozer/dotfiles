#!/usr/bin/env bash
# Alt+Tab: list every window (most recently used first, current one left out) in fuzzel,
# then focus the pick, which also switches to its workspace. Enter right away = previous window.
clients=$(hyprctl clients -j | jq -c '[.[] | select(.mapped and .focusHistoryID > 0)] | sort_by(.focusHistoryID)')
[ "$(jq length <<<"$clients")" -gt 0 ] || exit 0

apps=(/usr/share/applications /var/lib/flatpak/exports/share/applications
      "$HOME/.local/share/applications" "$HOME/.local/share/flatpak/exports/share/applications")

# Icon for a window class: Icon= from <class>.desktop, else from the .desktop whose StartupWMClass matches.
icon_for() {
    local f=""
    for d in "${apps[@]}"; do [ -f "$d/$1.desktop" ] && { f="$d/$1.desktop"; break; }; done
    [ -n "$f" ] || f=$(for d in "${apps[@]}"; do [ -d "$d" ] && grep -lisx "StartupWMClass=$1" "$d"/*.desktop; done 2>/dev/null | head -1)
    local icon=$([ -n "$f" ] && sed -n 's/^Icon=//p' "$f" | head -1)
    echo "${icon:-$1},application-x-executable"  # fuzzel tries each name in turn
}

declare -A icons
mapfile -t classes < <(jq -r '.[].class' <<<"$clients")
mapfile -t rows < <(jq -r '.[] | "\(.workspace.name)\t\(.class)\t\(.title)"' <<<"$clients" | column -t -s $'\t')

i=$(for n in "${!rows[@]}"; do
        c=${classes[n]}
        [ -n "${icons[$c]}" ] || icons[$c]=$(icon_for "$c")
        printf '%s\0icon\x1f%s\n' "${rows[n]}" "${icons[$c]}"
    done | fuzzel --dmenu --index --prompt '  ' --width 80 --line-height 32) || exit 0

addr=$(jq -r ".[$i].address" <<<"$clients")
hyprctl dispatch "hl.dsp.focus({ window = \"address:$addr\" })" >/dev/null
