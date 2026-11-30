echo '=== APT maintenance (no automatic package removal) ==='
LC_ALL=C apt-get -s autoremove || warn 'Simulation failed; no packages removed.'
# Only offer a known build dependency that was absent before project installation.
if [[ -f "$STATE/project-installed-sassc" ]] && package_installed sassc; then
 if plan=$(LC_ALL=C apt-get -s remove --no-auto-remove sassc) &&
    [[ $(awk '/^Remv / {print $2}' <<< "$plan") =~ ^sassc(:[a-z0-9-]+)?$ ]] && ! grep -qE '^(Inst|Purg) ' <<< "$plan"; then
  printf '%s\n' "$plan"
  if confirm 'Remove only sassc? Review the real APT confirmation too'; then
   sudo apt-get remove --no-auto-remove sassc
   if ! package_installed sassc; then rm -f "$STATE/project-installed-sassc"; fi
  fi
 else warn 'sassc removal simulation not isolated; retained.'; fi
fi
if confirm 'Clean downloaded APT archives? (does not remove installed packages)'; then sudo apt-get clean; fi
echo 'No kernels, Snap, Flatpak, user caches or services removed. Project temporary files are cleaned at exit.'
