#!/usr/bin/env bash
set -Eeuo pipefail
[[ $# -ge 1 && $1 =~ ^/var/backups/davooojkk-plymouth\.[A-Za-z0-9]+$ ]] || { echo 'Usage: bash scripts/restore-plymouth.sh /var/backups/davooojkk-plymouth.XXXXXXXX'; exit 2; }
b=$1
if [[ ${2:-} != --yes ]]; then read -r -p 'Restore previous Plymouth theme and rebuild current initramfs? [y/N] ' a; [[ $a == y || $a == Y || $a == s || $a == S ]] || exit 0; fi
mapfile -t previous < <(sudo cat "$b/alternative.txt")
old=${previous[0]}; mode=${previous[1]}
[[ -f $old && ( $mode == auto || $mode == manual ) ]] || { echo 'Invalid backup'; exit 1; }
dst=/usr/share/plymouth/themes/davooojkk-blackpink
theme="$dst/davooojkk-blackpink.plymouth"
if sudo test -d "$b/previous-theme"; then sudo rm -rf -- "$dst"; sudo cp -a "$b/previous-theme" "$dst"; fi
if ! sudo test -f "$b/was-registered" && update-alternatives --list default.plymouth | grep -Fxq "$theme"; then sudo update-alternatives --remove default.plymouth "$theme"; fi
sudo update-alternatives --set default.plymouth "$old"
if [[ $mode == auto ]]; then sudo update-alternatives --auto default.plymouth; fi
sudo update-initramfs -u -k "$(uname -r)"
echo 'Previous selection restored. Check output before reboot.'
