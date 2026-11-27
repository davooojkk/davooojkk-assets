#!/usr/bin/env bash
set -euo pipefail
[[ $EUID == 0 && -d /sys/firmware/efi && -f /boot/grub/grub.cfg ]] || { echo 'Ejecutar como root desde Ubuntu instalado en UEFI.' >&2; exit 1; }
base=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
src=${1:-/boot/grub/themes/whitesur}
dst=/boot/grub/themes/whitesur-fortis
[[ -f "$src/theme.txt" && -f "$base/assets/grub-wall-pink.png" && "$src" != "$dst" ]] || { echo 'Falta WhiteSur original o wallpaper.' >&2; exit 1; }
backup=$(mktemp -d /var/backups/fortis-theme.XXXXXXXX)
cp -a /etc/default/grub /etc/default/grub.d /boot/grub/grub.cfg "$backup/"
if [[ -e "$dst" ]]; then mv "$dst" "$backup/whitesur-fortis"; fi
mkdir -p /boot/grub/themes
cp -a "$src" "$dst"
install -m 644 "$base/assets/grub-wall-pink.png" "$dst/background-fortis.png"
python3 - "$dst/theme.txt" <<'PY'
import pathlib,re,sys
p=pathlib.Path(sys.argv[1]); s=p.read_text()
s=re.sub(r'(?m)^\s*desktop-image\s*:.*\n?', '',s)
s=re.sub(r'(?m)^\s*desktop-color\s*:.*\n?', '',s)
s='desktop-image: "background-fortis.png"\ndesktop-color: "#000000"\n'+s
# Keep selector artwork and its text contrast; only unselected menu text changes.
s=re.sub(r'(?m)^(\s*item_color\s*=).*$' ,r'\1 "#F4E4EF"',s)
p.write_text(s)
PY
mkdir -p /etc/default/grub.d
cat > /etc/default/grub.d/99-fortis-theme.cfg <<'CFG'
GRUB_THEME="/boot/grub/themes/whitesur-fortis/theme.txt"
GRUB_TERMINAL="gfxterm"
GRUB_TERMINAL_OUTPUT="gfxterm"
GRUB_GFXMODE="auto"
CFG
update-grub
grub-script-check /boot/grub/grub.cfg
grep -n 'set theme=' /boot/grub/grub.cfg
echo "Respaldo: $backup. Revisa el tema y reinicia manualmente."
