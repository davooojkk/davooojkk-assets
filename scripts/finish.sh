source "$ROOT/scripts/extension-settings.sh"
if [[ -f "$STATE/pending-extensions" ]]; then
 remaining=$(mktemp "$WORK_ROOT/pending.XXXXXXXX")
 while IFS= read -r uuid; do
  [[ $uuid =~ ^[A-Za-z0-9_@+.-]+$ && $uuid != . && $uuid != .. ]] || { warn 'Invalid pending UUID'; continue; }
  printf '%s\n' "$uuid" >> "$remaining"
  case "$uuid" in
   blur-my-shell@aunetx|clipboard-indicator@tudmotu.com|tilingshell@ferrarodomenico.com|lockscreen-studio@pedro.projects|dhruva@narkagni)
    dir=$(ext_schema_dir "$uuid") || { warn "Schema unavailable: $uuid"; continue; }
    case "$uuid" in
     blur-my-shell@aunetx) configure_blur "$dir";;
     clipboard-indicator@tudmotu.com) configure_clipboard "$dir" || { warn 'Privacy/shortcut settings rejected'; continue; };;
     tilingshell@ferrarodomenico.com) configure_tiling "$dir";;
     lockscreen-studio@pedro.projects) apply_settings "$dir" org.gnome.shell.extensions.lockscreen-studio "$ROOT/config/lockscreen-settings.txt";;
     dhruva@narkagni) apply_settings "$dir" org.gnome.shell.extensions.dhruva "$ROOT/config/dhruva-settings.txt";;
    esac;;
  esac
  gnome-extensions enable "$uuid" || { warn "Cannot enable $uuid; log out/in first"; continue; }
  info=$(LC_ALL=C gnome-extensions info "$uuid" 2>/dev/null) || continue
  printf '%s\n' "$info"
  # ENABLED alone does not establish that an extension is actually active.
  grep -Eq '^[[:space:]]*State: ACTIVE[[:space:]]*$' <<< "$info" || { warn "$uuid not confirmed ACTIVE; retained in queue"; continue; }
  case "$uuid" in
   tilingshell@ferrarodomenico.com)
    local enabled; enabled=$(gnome-extensions list --enabled) || enabled=
    for old in tiling-assistant@ubuntu.com tiling-assistant@leleat-on-github; do
     if grep -Fxq "$old" <<<"$enabled"; then gnome-extensions disable "$old" || warn "Could not disable $old"; fi
    done;;
   lockscreen-studio@pedro.projects)
    if blurdir=$(ext_schema_dir blur-my-shell@aunetx); then ext_set "$blurdir" org.gnome.shell.extensions.blur-my-shell.lockscreen blur false || true; fi;;
   dhruva@narkagni)
    if confirm 'Is Dhruva visible and working? Disable Ubuntu Dock'; then gnome-extensions disable ubuntu-dock@ubuntu.com || warn 'Ubuntu Dock retained'; fi;;
  esac
  # UUID is not interpolated into a regex.
  awk -v uuid="$uuid" '$0!=uuid' "$remaining" > "$remaining.new"; mv "$remaining.new" "$remaining"
 done < "$STATE/pending-extensions"
 install -m 600 "$remaining" "$STATE/pending-extensions.new"; mv -fT "$STATE/pending-extensions.new" "$STATE/pending-extensions"
else warn 'No recorded pending extensions.'; fi
