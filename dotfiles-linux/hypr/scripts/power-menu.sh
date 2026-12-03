#!/usr/bin/env bash
choice=$(printf '  Lock\n󰤄  Suspend\n󰍃  Log out\n  Reboot\n  Shut down\n' | fuzzel --dmenu --prompt '⏻  ' --lines 5 --width 20)
case "$choice" in
  *Lock)      loginctl lock-session ;;
  *Suspend)   systemctl suspend ;;
  *"Log out") hyprctl dispatch 'hl.dsp.exit()' ;;
  *Reboot)    systemctl reboot ;;
  *"Shut down") systemctl poweroff ;;
esac
