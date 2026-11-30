#!/usr/bin/env bash
# End-to-end sandboxed install of the minimal profile.
# Isolated HOME, private D-Bus/dconf and stubbed sudo/apt/GNOME: nothing outside the sandbox is touched.
# Requires network (themes, cursor and one GNOME extension are real downloads). Not part of CI.
set -Eeuo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
T=$(mktemp -d "${TMPDIR:-/tmp}/davooojkk-sandbox.XXXXXXXX")
trap 'rm -rf -- "$T"' EXIT
export SANDBOX_LOG="$T/calls.log"
: > "$SANDBOX_LOG"
mkdir -p "$T/bin" "$T/home" "$T/runtime"
chmod 700 "$T/runtime"

cat > "$T/bin/sudo" <<'EOF'
#!/bin/bash
[[ ${1:-} == -n ]] && shift
exec "$@"
EOF
cat > "$T/bin/apt-get" <<'EOF'
#!/bin/bash
echo "APT $*" >> "$SANDBOX_LOG"
exit 0
EOF
cat > "$T/bin/apt" <<'EOF'
#!/bin/bash
echo "APT $*" >> "$SANDBOX_LOG"
exit 0
EOF
cat > "$T/bin/dpkg-query" <<'EOF'
#!/bin/bash
echo "install ok installed"
EOF
cat > "$T/bin/apt-mark" <<'EOF'
#!/bin/bash
echo manual
EOF
cat > "$T/bin/gnome-shell" <<'EOF'
#!/bin/bash
[[ ${1:-} == --version ]] && echo 'GNOME Shell 50.1'
EOF
cat > "$T/bin/gnome-extensions" <<'EOF'
#!/usr/bin/env python3
import json, os, sys, zipfile
from pathlib import Path
args = sys.argv[1:]
base = Path(os.environ['HOME']) / '.local/share/gnome-shell/extensions'
if args and args[0] == 'install':
    with zipfile.ZipFile(args[-1]) as z:
        uuid = json.loads(z.read('metadata.json'))['uuid']
        target = base / uuid
        target.mkdir(parents=True, exist_ok=True)
        z.extractall(target)
elif args and args[0] == 'info':
    print('  State: ACTIVE\n  Enabled: Yes')
elif args and args[0] == 'list':
    if base.exists():
        print('\n'.join(sorted(p.name for p in base.iterdir())))
elif args and args[0] in ('enable', 'disable'):
    pass
EOF
chmod +x "$T/bin"/*
# VS Code is reported as installed by the dpkg stub, so provide the binary the module verifies.
printf '#!/bin/bash\necho "1.100.0"\necho "deadbeef"\necho x64\n' > "$T/bin/code"
chmod +x "$T/bin/code"

export HOME="$T/home"
export XDG_RUNTIME_DIR="$T/runtime"
export XDG_CONFIG_HOME="$HOME/.config" XDG_DATA_HOME="$HOME/.local/share" XDG_CACHE_HOME="$HOME/.cache"
export PATH="$T/bin:$PATH"
export XDG_CURRENT_DESKTOP=ubuntu:GNOME

echo "Sandbox: $T"
ARGS=("$@"); ((${#ARGS[@]})) || ARGS=(--minimal)
RUNS=${SANDBOX_RUNS:-1}
dev=0; for a in "${ARGS[@]}"; do [[ $a == --dev ]] && dev=1; done
status=0
for ((i=1;i<=RUNS;i++)); do
 echo "== install.sh ${ARGS[*]} (run $i/$RUNS) =="
 if (cd "$ROOT" && dbus-run-session -- bash install.sh "${ARGS[@]}"); then status=0; else status=$?; break; fi
done
echo "install exit status: $status"

ok=0; fail=0
check(){ if eval "$2"; then printf 'PASS %s\n' "$1"; ok=$((ok+1)); else printf 'FAIL %s\n' "$1"; fail=$((fail+1)); fi; }
check 'install exit status' '(( status == 0 ))'
check 'orchis gtk3/gtk4 css' '[[ -f "$HOME/.themes/Orchis-Pink-Dark/gtk-3.0/gtk.css" && -f "$HOME/.themes/Orchis-Pink-Dark/gtk-4.0/gtk.css" ]]'
check 'whitesur pink dark index' '[[ -f "$HOME/.local/share/icons/WhiteSur-pink-dark/index.theme" ]]'
check 'pink rose cursor installed' '[[ -d "$HOME/.local/share/icons/Bibata-Material-Pink-Rose/cursors" ]]'
check '.icons/default inherits cursor' 'grep -q "^Inherits=Bibata-Material-Pink-Rose" "$HOME/.icons/default/index.theme"'
check 'gtk4 override symlink' '[[ -L "$HOME/.config/gtk-4.0/gtk.css" ]]'
check 'kitty config' '[[ -f "$HOME/.config/kitty/kitty.conf" ]]'
check 'fastfetch config' '[[ -f "$HOME/.config/fastfetch/config.jsonc" ]]'
check 'four nerd fonts' '[[ $(find "$HOME/.local/share/fonts/davooojkk-assets" -name "*.ttf" | wc -l) == 4 ]]'
check 'btop theme' '[[ -f "$HOME/.config/btop/themes/davooojkk-blackpink.theme" ]]'
check 'btop conf uses theme' 'grep -q "davooojkk-blackpink" "$HOME/.config/btop/btop.conf"'
check 'wallpaper png' '[[ -f "$HOME/.local/share/backgrounds/davooojkk-assets/blackpink.png" ]]'
check 'gtk-theme applied' '[[ $(gsettings get org.gnome.desktop.interface gtk-theme) == "'"'"'Orchis-Pink-Dark'"'"'" ]]'
check 'icon-theme applied' '[[ $(gsettings get org.gnome.desktop.interface icon-theme) == "'"'"'WhiteSur-pink-dark'"'"'" ]]'
check 'cursor-theme applied' '[[ $(gsettings get org.gnome.desktop.interface cursor-theme) == "'"'"'Bibata-Material-Pink-Rose'"'"'" ]]'
check 'keyboard latam+br' 'gsettings get org.gnome.desktop.input-sources sources | grep -q latam && gsettings get org.gnome.desktop.input-sources sources | grep -q br'
check 'backup completed' '[[ -f "$(cat "$HOME/.local/state/davooojkk-assets/latest-backup")/completed" ]]'
check 'backup records kitty' 'grep -qx ".config/kitty" "$(cat "$HOME/.local/state/davooojkk-assets/latest-backup")/managed-paths"'
if ((dev)); then
 check 'opencode binary installed' '[[ -x "$HOME/.opencode/bin/opencode" ]]'
 check 'opencode runs' '"$HOME/.opencode/bin/opencode" --version | grep -q "^1\."'
 check 'bashrc block once' '[[ $(grep -c "^# >>> davooojkk-assets dev >>>$" "$HOME/.bashrc") == 1 ]]'
 check 'fd symlink' '[[ -L "$HOME/.local/bin/fd" || ! -e /usr/bin/fdfind ]]'
 check 'bat symlink or batcat absent' '[[ -L "$HOME/.local/bin/bat" || ! -e /usr/bin/batcat ]]'
fi

echo "== $ok passed, $fail failed =="
if [[ ${SANDBOX_RESTORE:-0} == 1 ]]; then
 echo '== restore.sh --yes =='
 B=$(cat "$HOME/.local/state/davooojkk-assets/latest-backup")
 if (cd "$ROOT" && dbus-run-session -- bash restore.sh "$B" --yes); then rstatus=0; else rstatus=$?; fi
 echo "restore exit status: $rstatus"
 check 'restore exit status' '(( rstatus == 0 ))'
 check 'restore removed kitty config' '[[ ! -e "$HOME/.config/kitty" ]]'
 check 'restore removed theme' '[[ ! -e "$HOME/.themes/Orchis-Pink-Dark" ]]'
 check 'restore removed icons' '[[ ! -e "$HOME/.local/share/icons/WhiteSur-pink-dark" ]]'
 check 'restore removed wallpaper' '[[ ! -e "$HOME/.local/share/backgrounds/davooojkk-assets" ]]'
 check 'restore removed btop config' '[[ ! -e "$HOME/.config/btop" ]]'
 if ((dev)); then
  check 'restore removed bashrc block' '! grep -q "davooojkk-assets dev" "$HOME/.bashrc"'
  check 'keep: opencode bin remains unmanaged' '[[ -x "$HOME/.opencode/bin/opencode" ]]'
 fi
 echo "== $ok passed, $fail failed (after restore) =="
fi
(( fail == 0 )) || { echo 'Sandbox install failed; inspect the log above.'; exit 1; }
