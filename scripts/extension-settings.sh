# Sourced by finish.sh. The shipped schema decides which keys are supported.
ext_schema_dir(){
 local dir="$HOME/.local/share/gnome-shell/extensions/$1/schemas"
 [[ -d "$dir" ]] || return 1
 if [[ ! -f "$dir/gschemas.compiled" ]]; then glib-compile-schemas --strict "$dir" || return 1; fi
 printf '%s\n' "$dir"
}
ext_set(){
 local dir=$1 schema=$2 key=$3 value=$4
 local -a args=(); [[ -z $dir ]] || args=(--schemadir "$dir")
 local keys
 keys=$(gsettings "${args[@]}" list-keys "$schema" 2>/dev/null) || keys=
 # grep -q on a pipe exits early; under pipefail the writer's SIGPIPE (141) would
 # mask a successful match, so the keys are fully captured before comparing.
 if [[ -n $keys ]] && grep -Fxq "$key" <<<"$keys"; then
  gsettings "${args[@]}" set "$schema" "$key" "$value" || { warn "Rejected: $schema $key"; return 1; }
 else warn "Unavailable: $schema $key"; return 1; fi
}
apply_settings(){
 local dir=$1 spec=$2 file=$3 k v
 while IFS='|' read -r k v; do
  [[ -n $k && $k != \#* ]] || continue
  ext_set "$dir" "$spec" "$k" "$v" || true
 done < "$file"
}
configure_blur(){
 local dir=$1 suffix k v spec
 while IFS='|' read -r suffix k v; do
  [[ -n $suffix && $suffix != \#* ]] || continue
  spec=org.gnome.shell.extensions.blur-my-shell
  [[ $suffix == base ]] || spec+=.$suffix
  if [[ $suffix == lockscreen && $k == blur ]]; then
   local enabled; enabled=$(gnome-extensions list --enabled) || enabled=
   if grep -Fxq lockscreen-studio@pedro.projects <<<"$enabled"; then v=false; fi
  fi
  ext_set "$dir" "$spec" "$k" "$v" || true
 done < "$ROOT/config/blur-settings.txt"
}
configure_clipboard(){
 local dir=$1 spec=org.gnome.shell.extensions.clipboard-indicator
 # Refuse activation if the selected build cannot respect the privacy profile.
 ext_set "$dir" "$spec" cache-only-favorites true || return 1
 ext_set "$dir" "$spec" cache-images false || return 1
 apply_settings "$dir" "$spec" "$ROOT/config/clipboard-settings.txt"
 ext_set "$dir" "$spec" enable-keybindings true || return 1
 ext_set "$dir" "$spec" toggle-menu "['<Super>v']" || return 1
 # Preserve the other notification shortcut(s), only release Super+V.
 /usr/bin/python3 - <<'PY'
from gi.repository import Gio
s=Gio.Settings.new('org.gnome.shell.keybindings')
if 'toggle-message-tray' not in s.list_keys():
    raise SystemExit('Notification shortcut schema unavailable')
else:
    old=s.get_strv('toggle-message-tray')
    new=[v for v in old if v.lower() not in ('<super>v','<mod4>v')]
    if not new: new=['<Super>m']
    if not s.set_strv('toggle-message-tray',new): raise SystemExit('Could not release Super+V')
Gio.Settings.sync()
if any(v.lower() in ('<super>v','<mod4>v') for v in s.get_strv('toggle-message-tray')):
    raise SystemExit('Super+V still assigned to notifications')
PY
 [[ $? == 0 ]] || return 1
 [[ $(gsettings --schemadir "$dir" get "$spec" toggle-menu) == "['<Super>v']" ]] || return 1
}
configure_tiling(){
 local dir=$1 spec=org.gnome.shell.extensions.tilingshell
 apply_settings "$dir" "$spec" "$ROOT/config/tiling-settings.txt"
}
