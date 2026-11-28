source "$ROOT/scripts/extension-settings.sh"
uuid=clipboard-indicator@tudmotu.com
if ! gnome-extensions info "$uuid" >/dev/null 2>&1; then
 install_extension 779 "$uuid" || die 'Clipboard Indicator unavailable for this GNOME version.'
fi
touch "$STATE/pending-extensions"
grep -Fxq "$uuid" "$STATE/pending-extensions" || echo "$uuid" >> "$STATE/pending-extensions"
if dir=$(ext_schema_dir "$uuid") && configure_clipboard "$dir" && gnome-extensions enable "$uuid"; then
 echo 'Clipboard shortcut configured; test Super+V.'
else
 warn 'Clipboard setup incomplete; log out/in and run --finish.'
fi
