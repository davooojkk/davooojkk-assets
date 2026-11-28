die(){ echo "ERROR: $*" >&2; exit 1; }
warn(){ echo "WARNING: $*" >&2; }
confirm(){ local a; read -r -p "$* [y/N] " a; [[ $a == y || $a == Y || $a == s || $a == S ]]; }
set_key(){ local schema=$1 key=$2 value=$3; if gsettings list-keys "$schema" 2>/dev/null | grep -Fxq "$key"; then gsettings set "$schema" "$key" "$value" || warn "Cannot set $schema $key"; else warn "Unavailable: $schema $key"; fi; }
clone_project(){ local url=$1 dir=$2; git clone --depth=1 "$url" "$dir"; printf '%s %s\n' "$url" "$(git -C "$dir" rev-parse HEAD)" >> "$BACKUP/upstream-versions.txt"; }
wallpaper(){
 local dir="$HOME/.local/share/backgrounds/davooojkk-assets" src tmp
 mkdir -p "$dir"; WALL="$dir/blackpink.png"
 if [[ -f "$ROOT/assets/wallpaper.jpg" ]]; then src="$ROOT/assets/wallpaper.jpg"
 elif [[ -f "$ROOT/assets/blackpink.png" ]]; then src="$ROOT/assets/blackpink.png"
 else die 'Missing assets/wallpaper.jpg (or blackpink.png). Add a licensed wallpaper before installation.'; fi
 tmp=$(mktemp "$dir/.wallpaper-XXXXXXXX")
 if ! /usr/bin/python3 "$ROOT/scripts/convert-wallpaper.py" "$src" "$tmp"; then rm -f "$tmp"; die 'Invalid wallpaper'; fi
 mv -f "$tmp" "$WALL"
}
install_extension(){
 local pk=$1 expected=${2:-} temp uuid path
 temp=$(mktemp -d); 
 curl -fsSLG 'https://extensions.gnome.org/extension-info/' --data-urlencode "pk=$pk" --data-urlencode "shell_version=$GNOME_MAJOR" -o "$temp/info.json" || { warn 'Extension lookup failed'; return 1; }
 path=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["download_url"])' "$temp/info.json") || return 1
 [[ $path == /download-extension/* ]] || { warn "Unexpected extension URL"; return 1; }
 curl -fsSL "https://extensions.gnome.org$path" -o "$temp/ext.zip" || return 1
 uuid=$(python3 - "$temp/ext.zip" "$GNOME_MAJOR" <<'PY'
import json,sys,zipfile,re
with zipfile.ZipFile(sys.argv[1]) as z:
 m=json.loads(z.read('metadata.json'))
 assert sys.argv[2] in [str(v).split('.')[0] for v in m['shell-version']], 'Incompatible GNOME'
 assert re.fullmatch(r'[\w.@+-]+',m['uuid']), 'Invalid UUID'
 print(m['uuid'])
PY
 ) || return 1
 [[ -z $expected || $expected == "$uuid" ]] || { warn "Unexpected extension UUID: $uuid"; return 1; }
 gnome-extensions install --force "$temp/ext.zip" || return 1
 touch "$STATE/pending-extensions"; grep -Fxq "$uuid" "$STATE/pending-extensions" || echo "$uuid" >> "$STATE/pending-extensions"
 printf '%s %s\n' "$uuid" "$path" >> "$BACKUP/upstream-versions.txt"
 rm -rf "$temp"
}
