if package_installed brave-origin; then
 if confirm 'Brave Origin installed. Have you tested it and migrated your browser data? Remove Firefox?'; then
  if command -v snap >/dev/null && snap list firefox >/dev/null 2>&1; then sudo snap remove firefox; fi
  if package_installed firefox; then sudo apt-get -s remove firefox; sudo apt-get remove --no-auto-remove firefox; fi
 fi
else warn 'Brave Origin not installed; Firefox retained.'; fi
for pkg in aisleriot gnome-mahjongg gnome-mines gnome-sudoku; do
 if package_installed "$pkg" && confirm "Review APT removal of $pkg?"; then sudo apt-get -s remove "$pkg"; sudo apt-get remove --no-auto-remove "$pkg"; fi
done
