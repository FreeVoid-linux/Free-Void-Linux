#!/usr/bin/env bash
# FreeVoid: update system packages (xbps) and Flatpaks in a terminal.
exec kitty --title "FreeVoid Update" sh -c '
  echo "==> Updating system packages"; sudo xbps-install -Su
  echo; echo "==> Updating Flatpaks"; flatpak update -y
  echo; read -rp "Done. Press Enter to close." _'
