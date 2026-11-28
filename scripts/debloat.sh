dpkg-query -W -f='${Status}' brave-origin 2>/dev/null | grep -qx 'install ok installed' || die 'Install Brave Origin before removing Firefox.'
if confirm 'Remove Firefox? First import bookmarks/passwords in Brave Origin'; then
 if command -v snap >/dev/null && snap list firefox >/dev/null 2>&1; then sudo snap remove firefox; fi
 if dpkg-query -W -f='${Status}' firefox 2>/dev/null | grep -q 'install ok installed'; then sudo apt purge firefox; fi
fi
for pkg in aisleriot gnome-mahjongg gnome-mines gnome-sudoku; do
 if dpkg-query -W -f='${Status}' "$pkg" 2>/dev/null | grep -q 'install ok installed'; then
   if confirm "Remove $pkg?"; then sudo apt purge "$pkg"; fi
 fi
done
# No forced autoremove, snap removal, or removal of desktop meta-packages.
