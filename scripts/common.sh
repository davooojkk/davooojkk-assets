die(){ echo "ERROR: $*" >&2; exit 1; }
warn(){ echo "WARNING: $*" >&2; }
confirm(){ local a; read -r -p "$* [y/N] " a || return 1; [[ $a == y || $a == Y || $a == s || $a == S ]]; }
package_installed(){ dpkg-query -W -f='${Status}' "$1" 2>/dev/null | grep -qx 'install ok installed'; }
set_key(){ local schema=$1 key=$2 value=$3; if gsettings list-keys "$schema" 2>/dev/null | grep -Fxq "$key"; then gsettings set "$schema" "$key" "$value" || warn "Cannot set $schema $key"; else warn "Unavailable: $schema $key"; fi; }
# Only relative managed paths; refuse symlink ancestors (leaf symlinks may be backed up).
validate_path(){
 local p=$1 prefix="$HOME" part i; local -a parts
 [[ $p != /* && $p != *$'\n'* && $p != *$'\t'* ]] || return 1
 IFS=/ read -r -a parts <<< "$p"
 ((${#parts[@]})) || return 1
 for part in "${parts[@]}"; do [[ -n $part && $part != . && $part != .. ]] || return 1; done
 for ((i=0;i<${#parts[@]}-1;i++)); do prefix+="/${parts[i]}"; [[ ! -L $prefix ]] || return 1; done
}
backup_path(){
 local p=$1
 validate_path "$p" || { warn "Unsafe managed path: $p"; return 1; }
 if grep -Fxq -- "$p" "$BACKUP/managed-paths" 2>/dev/null; then return 0; fi
 mkdir -p "$BACKUP/files/$(dirname "$p")"
 if [[ -e "$HOME/$p" || -L "$HOME/$p" ]]; then cp -a -- "$HOME/$p" "$BACKUP/files/$p" || return 1
 else printf '%s\n' "$p" >> "$BACKUP/absent-files" || return 1; fi
 printf '%s\n' "$p" >> "$BACKUP/managed-paths"
}
# Never mutate through a symlink at the leaf for directory-based modules.
managed_dir(){ backup_path "$1" && [[ ! -L "$HOME/$1" ]] && mkdir -p "$HOME/$1" || die "Unsafe directory: $1"; }
clone_project(){
 local url=$1 dir=$2 ref attempt
 case "$url" in
 https://github.com/vinceliuice/Orchis-theme.git) ref=a4c48a425e63808345e824495964bd9c2f462e04;;
 https://github.com/vinceliuice/WhiteSur-icon-theme.git) ref=73d8040da51a9ed74e47c7366e7e9ff437601a5c;;
 https://github.com/vinceliuice/grub2-themes.git) ref=4c5a77125b93f833edc9bf7b14a899faa8ac79c6;;
 *) die "Unpinned upstream: $url";; esac
 for attempt in 1 2 3; do
  rm -rf -- "$dir"; git init -q "$dir" || die "Cannot initialise staging clone for $url"
  if git -C "$dir" fetch --depth=1 "$url" "$ref" && git -C "$dir" checkout -q --detach FETCH_HEAD; then break; fi
  [[ $attempt == 3 ]] && die "Cannot fetch $url after $attempt attempts."
  warn "Network retry $attempt/3 for $url"; sleep 2
 done
 [[ $(git -C "$dir" rev-parse HEAD) == "$ref" ]] || die 'Upstream revision mismatch.'
 printf '%s %s\n' "$url" "$ref" >> "$BACKUP/upstream-versions.txt"
}
download(){ curl --proto '=https' --proto-redir '=https' --connect-timeout 15 --max-time 240 --retry 2 -fsSL "$1" -o "$2"; }
# Detect another operating system with os-prober (needs root). Prints the entries found.
# Exit: 0 = other OS visible, 1 = only this Ubuntu, 2 = detection could not run.
probe_other_os(){
 local out rc=0
 if ! command -v os-prober >/dev/null; then
  sudo apt-get install -y --no-install-recommends os-prober || return 2
 fi
 rc=0; out=$(timeout 120 sudo os-prober 2>"$BACKUP/os-prober.err") || rc=$?
 printf '%s\n' "$out" > "$BACKUP/os-prober.txt"
 if (( rc == 124 )); then warn 'os-prober timed out; detection skipped.'; return 2; fi
 if (( rc != 0 )); then warn 'os-prober failed; detection skipped (see backup log).'; return 2; fi
 [[ -n $out ]] && { printf '%s\n' "$out"; return 0; }
 return 1
}
wallpaper(){
 local dir="$HOME/.local/share/backgrounds/davooojkk-assets" src tmp
 managed_dir .local/share/backgrounds/davooojkk-assets; WALL="$dir/blackpink.png"
 if [[ -f "$ROOT/assets/wallpaper.jpg" ]]; then src="$ROOT/assets/wallpaper.jpg"
 elif [[ -f "$ROOT/assets/blackpink.png" ]]; then src="$ROOT/assets/blackpink.png"
 else die 'Missing local wallpaper.'; fi
 tmp=$(mktemp "$WORK_ROOT/wallpaper.XXXXXXXX")
 /usr/bin/python3 "$ROOT/scripts/convert-wallpaper.py" "$src" "$tmp"
 chmod 644 "$tmp"; mv -fT -- "$tmp" "$WALL"
}
queue_extension(){ touch "$STATE/pending-extensions"; grep -Fxq "$1" "$STATE/pending-extensions" || echo "$1" >> "$STATE/pending-extensions"; }
install_extension(){
 local pk=$1 expected=${2:-} temp uuid path
 temp=$(mktemp -d "$WORK_ROOT/extension.XXXXXXXX")
 curl --proto '=https' --proto-redir '=https' --connect-timeout 15 --max-time 120 --retry 2 -fsSLG 'https://extensions.gnome.org/extension-info/' --data-urlencode "pk=$pk" --data-urlencode "shell_version=$GNOME_MAJOR" -o "$temp/info.json" || return 1
 path=$(python3 -c 'import json,sys; print(json.load(open(sys.argv[1]))["download_url"])' "$temp/info.json") || return 1
 [[ $path == /download-extension/* && $path != *$'\n'* ]] || return 1
 download "https://extensions.gnome.org$path" "$temp/ext.zip" || return 1
 uuid=$(python3 "$ROOT/scripts/validate-extension.py" "$temp/ext.zip" "$GNOME_MAJOR" "$expected") || return 1
 backup_path ".local/share/gnome-shell/extensions/$uuid" || return 1
 [[ ! -L "$HOME/.local/share/gnome-shell/extensions/$uuid" ]] || return 1
 gnome-extensions install --force "$temp/ext.zip" || return 1
 queue_extension "$uuid" || return 1
 printf '%s %s %s\n' "$uuid" "$path" "$(sha256sum "$temp/ext.zip" | cut -d' ' -f1)" >> "$BACKUP/upstream-versions.txt"
}
