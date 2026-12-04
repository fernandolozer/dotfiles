#!/usr/bin/env bash
# Calculator in fuzzel (qalc). Type an expression and press Enter to see the result in the prompt;
# start with an operator (+ - * / ^) to continue from the last result. Enter on an empty line copies
# the last result and closes; Escape closes.
last=""
while expr=$(fuzzel --dmenu --prompt-only "= ${last:-0}  " --placeholder 'expression (2^10, 5 km to mi, 20% of 300)' --width 50 < /dev/null); do
    if [ -z "$expr" ]; then
        [ -n "$last" ] && wl-copy -n "$last" && notify-send "Calculator" "$last copied"
        exit 0
    fi
    [[ -n $last && $expr == [-+*/^]* ]] && expr="$last $expr"
    last=$(qalc -t -- "$expr" 2>&1)
done
