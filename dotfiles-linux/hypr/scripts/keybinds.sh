#!/usr/bin/env bash
# Lists every bind that has a description, searchable in fuzzel.
# modmask bits: 1 SHIFT, 4 CTRL, 8 ALT, 64 SUPER
hyprctl binds -j | jq -r '
  .[] | select(.has_description) |
  ([ (if .modmask/64%2>=1 then "SUPER" else empty end),
     (if .modmask/4%2>=1  then "CTRL"  else empty end),
     (if .modmask/8%2>=1  then "ALT"   else empty end),
     (if .modmask%2>=1    then "SHIFT" else empty end),
     .key ] | join(" + ")) + "\t" + .description' |
  column -t -s $'\t' |
  fuzzel --dmenu --prompt '  ' --width 60 --lines 20 >/dev/null
