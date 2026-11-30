# Optional, only supported with the Ubuntu initramfs-tools + alternatives layout.
if ! confirm 'Install BlackPink Plymouth boot animation? Keep a recovery USB and test disk-unlock prompts if encrypted'; then
 warn 'Plymouth skipped.'
else
 [[ -e /boot/initrd.img-$(uname -r) ]] || die 'Running kernel initramfs missing; boot the installed system first.'
 command -v update-initramfs >/dev/null || die 'Plymouth module requires initramfs-tools.'
 command -v update-alternatives >/dev/null || die 'update-alternatives not available.'
 # Never replace a manually selected theme in plymouthd.conf behind the user’s back.
 if [[ -f /etc/plymouth/plymouthd.conf ]] && grep -Eq '^[[:space:]]*Theme[[:space:]]*=[[:space:]]*[^#[:space:]]' /etc/plymouth/plymouthd.conf; then
  die 'Explicit Theme= in /etc/plymouth/plymouthd.conf; resolve manually before using this module.'
 fi
 alt=default.plymouth
 old=$(update-alternatives --query "$alt" | sed -n 's/^Value: //p')
 mode=$(update-alternatives --query "$alt" | sed -n 's/^Status: //p')
 link=$(update-alternatives --query "$alt" | sed -n 's/^Link: //p')
 [[ -f $old && ( $mode == auto || $mode == manual ) ]] || die 'Could not identify existing Plymouth alternative.'
 [[ $link == /usr/share/plymouth/themes/default.plymouth ]] || die 'Unexpected Plymouth alternatives layout.'
 sudo apt install -y plymouth plymouth-theme-spinner python3-pil fonts-dejavu-core
 src=/usr/share/plymouth/themes/spinner
 dst=/usr/share/plymouth/themes/davooojkk-blackpink
 theme="$dst/davooojkk-blackpink.plymouth"
 [[ -f $src/spinner.plymouth ]] || die 'System spinner theme missing.'
 tmp=$(mktemp -d "$WORK_ROOT/plymouth.XXXXXXXX"); cp -rL "$src/." "$tmp/"
 /usr/bin/python3 "$ROOT/scripts/plymouth-assets.py" "$tmp"
 pb=$(sudo mktemp -d /var/backups/davooojkk-plymouth.XXXXXXXX)
 printf '%s\n%s\n' "$old" "$mode" | sudo tee "$pb/alternative.txt" >/dev/null
 if sudo test -e "$dst"; then sudo cp -a "$dst" "$pb/previous-theme"; fi
 if update-alternatives --list "$alt" | grep -Fxq "$theme"; then echo yes | sudo tee "$pb/was-registered" >/dev/null; fi
 printf 'Plymouth backup: %s\n' "$pb"
 sudo mkdir -p "$dst"
 sudo cp -r --no-preserve=ownership,mode "$tmp/." "$dst/"
 sudo chown -R root:root "$dst"
 rm -rf "$tmp"
 # Never modify GRUB, kernel arguments or disk partitions. Rebuild current initrd only.
 if ! sudo update-alternatives --install /usr/share/plymouth/themes/default.plymouth "$alt" "$theme" 10 ||
    ! sudo update-alternatives --set "$alt" "$theme" ||
    ! sudo update-initramfs -u -k "$(uname -r)"; then
  warn 'Plymouth activation failed. Attempting rollback; do not reboot before verifying.'
  bash "$ROOT/scripts/restore-plymouth.sh" "$pb" --yes || warn "Automatic rollback failed; recovery instructions in docs/recovery.md ($pb)."
  die 'Plymouth not installed successfully.'
 fi
 echo 'Plymouth selected for the running kernel. Do not reboot until the installer completes; boot animation and unlock prompts require real testing.'
 if ! grep -qw splash /proc/cmdline; then warn 'Current kernel does not use splash; this script does not modify GRUB to add it.'; fi
fi
