#!/usr/bin/env bash
# World clocks + 3-month calendar; refreshes every 30s, any key closes.
ZONES="Europe/Amsterdam Europe/London America/New_York America/Los_Angeles Asia/Tokyo UTC"
while :; do
  clear
  for z in $ZONES; do
    printf '  %-22s %s\n' "${z#*/}" "$(TZ=$z date '+%a %d %b  %H:%M')"
  done
  echo
  cal -3
  read -rsn1 -t 30 _; [ $? -gt 128 ] || exit  # timeout: refresh; key or EOF: close
done
