#!/usr/bin/env bash
set -euo pipefail
[[ $EUID == 0 && -d /sys/firmware/efi && -f /boot/grub/grub.cfg ]] || { echo 'Ejecutar como root desde Ubuntu instalado en UEFI.' >&2; exit 1; }
base=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
command -v os-prober >/dev/null || { echo 'Instala os-prober primero.' >&2; exit 1; }
backup=$(mktemp -d /var/backups/fortis-grub.XXXXXXXX)
cp -a /etc/default/grub /etc/default/grub.d /boot/grub/grub.cfg "$backup/"
echo "Respaldo: $backup"
mkdir -p /etc/default/grub.d
install -m 644 "$base/config/99-dualboot.cfg" /etc/default/grub.d/99-dualboot.cfg
update-grub
grub-script-check /boot/grub/grub.cfg
 grep -E '^(menuentry|submenu) ' /boot/grub/grub.cfg
if ! grep -Ei '^menuentry .*windows' /boot/grub/grub.cfg; then
  echo 'Windows no detectado. No reinicies para probar hasta revisar docs/05-recuperacion.md.' >&2; exit 1
fi
echo 'Verifica las entradas y reinicia manualmente.'
