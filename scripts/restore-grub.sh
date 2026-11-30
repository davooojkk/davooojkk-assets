#!/usr/bin/env bash
set -Eeuo pipefail
source "$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)/common.sh"
[[ $# == 1 || ( $# == 2 && $2 == --yes ) ]] || die 'Usage: bash scripts/restore-grub.sh /var/backups/davooojkk-{grub,theme}-XXXXXXXX [--yes]'
b=$1; [[ $b =~ ^/var/backups/davooojkk-(grub|theme)-[A-Za-z0-9]+$ ]] || die 'Invalid backup path.'
sudo test -d "$b/grub.d" && sudo test -f "$b/grub.cfg" || die 'Incomplete backup.'
[[ ${2:-} == --yes ]] || confirm 'Restore this GRUB module (later edits to its layer will be lost)?' || exit 0
if [[ $b == /var/backups/davooojkk-theme-* ]]; then
 cfg=99-z-davooojkk-theme.cfg; dst=/boot/grub/themes/davooojkk-blackpink
 sudo rm -rf -- "$dst"
 if sudo test -e "$b/previous-theme"; then sudo cp -a "$b/previous-theme" "$dst"; fi
 # The menu layer is only touched if it was already there when this theme run started.
 if sudo test -f "$b/grub.d/99-z-davooojkk-dualboot.cfg"; then sudo cp -a "$b/grub.d/99-z-davooojkk-dualboot.cfg" /etc/default/grub.d/99-z-davooojkk-dualboot.cfg; fi
else cfg=99-z-davooojkk-dualboot.cfg; fi
if sudo test -f "$b/grub.d/$cfg"; then sudo cp -a "$b/grub.d/$cfg" "/etc/default/grub.d/$cfg"; else sudo rm -f -- "/etc/default/grub.d/$cfg"; fi
sudo update-grub; sudo grub-script-check /boot/grub/grub.cfg
echo 'GRUB layer restored; inspect output before reboot.'
