[[ -d /sys/firmware/efi && -f /boot/grub/grub.cfg ]] || die 'Existing UEFI GRUB required.'
confirm 'Have recovery USB and BitLocker key? Continue with the dual boot configuration?' || die 'Cancelled.'
sudo apt-get install -y --no-install-recommends os-prober efibootmgr
sudo efibootmgr -v; lsblk -f
# Reuse the preflight detection; rescan only when it did not run.
if [[ ${OTHER_OS:-} != 1 || ! -s "$BACKUP/os-prober.txt" ]]; then
 sudo os-prober | tee "$BACKUP/os-prober.txt"
fi
cat "$BACKUP/os-prober.txt"
grep -qi windows "$BACKUP/os-prober.txt" || die 'Windows not detected; no GRUB changes made.'
confirm 'Windows detected. Configure GRUB?' || die 'Cancelled.'
b=$(sudo mktemp -d /var/backups/davooojkk-grub-XXXXXXXX)
sudo cp -a /etc/default/grub /etc/default/grub.d /boot/grub/grub.cfg "$b/"
printf '%s\n' "$b" > "$BACKUP/grub-backup-path"
if ! sudo install -m 644 "$ROOT/config/99-z-davooojkk-dualboot.cfg" /etc/default/grub.d/99-z-davooojkk-dualboot.cfg || ! sudo update-grub || ! sudo grub-script-check /boot/grub/grub.cfg || ! sudo grep -Ei '^menuentry .*windows' /boot/grub/grub.cfg; then
 warn 'GRUB update failed; attempting rollback.'
 bash "$ROOT/scripts/restore-grub.sh" "$b" --yes || warn 'Rollback failed; do not reboot.'
 die "Dualboot failed. Backup: $b"
fi
echo "GRUB backup: $b. Verify both systems after reboot."
