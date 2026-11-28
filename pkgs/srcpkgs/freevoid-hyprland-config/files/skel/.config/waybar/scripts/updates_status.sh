#!/usr/bin/env bash
# FreeVoid: report pending xbps + flatpak updates to Waybar every 10 minutes.
while :; do
  x=$(xbps-install -Mun 2>/dev/null | wc -l)
  f=$(flatpak remote-ls --updates 2>/dev/null | wc -l)
  n=$((x + f))
  if [ "$n" -gt 0 ]; then
    printf '{"text":"%s","alt":"has-updates","tooltip":"%s system, %s flatpak updates\\nClick: update now"}\n' "$n" "$x" "$f"
  else
    printf '{"text":"","alt":"updated","tooltip":"System is up to date"}\n'
  fi
  sleep 600
done
