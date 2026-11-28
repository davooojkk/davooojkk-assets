source "$ROOT/scripts/extension-settings.sh"
if [[ -f "$STATE/pending-extensions" ]]; then
 while IFS= read -r uuid; do
  case "$uuid" in
   blur-my-shell@aunetx|clipboard-indicator@tudmotu.com|tilingshell@ferrarodomenico.com)
    dir=$(ext_schema_dir "$uuid") || { warn "Schema unavailable: $uuid"; continue; }
    case "$uuid" in
      blur-my-shell@aunetx) configure_blur "$dir";;
      clipboard-indicator@tudmotu.com) configure_clipboard "$dir" || { warn 'Clipboard not activated: privacy/shortcut profile failed.'; continue; };;
      tilingshell@ferrarodomenico.com) configure_tiling "$dir";;
    esac
    gnome-extensions enable "$uuid" || { warn "Cannot enable $uuid; log out/in first."; continue; }
    info=$(LC_ALL=C gnome-extensions info "$uuid" 2>/dev/null || true); printf '%s\n' "$info"
    if [[ $uuid == tilingshell@ferrarodomenico.com ]]; then
     if grep -Eq 'State: (ACTIVE|ENABLED)' <<< "$info"; then
      # Ubuntu ships its own Tiling Assistant; do not run two tilers together.
      if gnome-extensions list --enabled | grep -Fxq 'tiling-assistant@ubuntu.com'; then
       gnome-extensions disable tiling-assistant@ubuntu.com || warn 'Could not disable Ubuntu tiling; check manually.'
      fi
      if gnome-extensions list --enabled | grep -Fxq 'tiling-assistant@leleat-on-github'; then
       gnome-extensions disable tiling-assistant@leleat-on-github || warn 'Could not disable old tiling; check manually.'
      fi
     else warn 'Tiling Shell not confirmed active; previous tiler retained.'; fi
    fi
    ;;
   lockscreen-studio@pedro.projects)
    dir=$(ext_schema_dir "$uuid") || { warn 'Lockscreen Studio schemas unavailable.'; continue; }
    apply_settings "$dir" org.gnome.shell.extensions.lockscreen-studio "$ROOT/config/lockscreen-settings.txt"
    gnome-extensions enable "$uuid" || { warn 'Cannot enable Lockscreen Studio; log out/in first.'; continue; }
    if gnome-extensions list --enabled | grep -Fxq "$uuid"; then
     blurdir=$(ext_schema_dir blur-my-shell@aunetx) && ext_set "$blurdir" org.gnome.shell.extensions.blur-my-shell.lockscreen blur false || true
    fi
    gnome-extensions info "$uuid" || true
    ;;
   dhruva@narkagni)
    dir=$(ext_schema_dir "$uuid") || { warn 'Dhruva schemas unavailable.'; continue; }
    apply_settings "$dir" org.gnome.shell.extensions.dhruva "$ROOT/config/dhruva-settings.txt"
    gnome-extensions enable "$uuid" || { warn "Cannot enable $uuid; log out/in first."; continue; }
    gnome-extensions info "$uuid" || true
    if confirm 'Is Dhruva visible and working? Disable Ubuntu Dock'; then gnome-extensions disable ubuntu-dock@ubuntu.com || warn 'Ubuntu Dock not found'; fi
    ;;
   *) gnome-extensions enable "$uuid" || { warn "Cannot enable $uuid; log out/in first."; continue; }
      echo "Gesture extension: $uuid; configure using gnome-extensions prefs $uuid";;
  esac
 done < "$STATE/pending-extensions"
else warn 'No recorded pending extensions.'; fi
