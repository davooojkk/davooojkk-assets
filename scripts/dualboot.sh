[[ -d /sys/firmware/efi && -f /boot/grub/grub.cfg ]] || die 'Existing UEFI GRUB required.'
sudo apt install -y os-prober efibootmgr
sudo efibootmgr -v; lsblk -f
sudo os-prober | tee "$BACKUP/os-prober.txt"
grep -qi windows "$BACKUP/os-prober.txt" || die 'Windows not detected; no changes made.'
confirm 'UEFI Windows detected. Do you have backups, recovery USB and BitLocker key if enabled? Configure GRUB?' || die 'Cancelled.'
b=$(sudo mktemp -d /var/backups/davooojkk-grub-XXXXXXXX)
sudo cp -a /etc/default/grub /etc/default/grub.d /boot/grub/grub.cfg "$b/"
printf '%s\n' "$b" > "$BACKUP/grub-backup-path"
sudo install -m 644 "$ROOT/config/99-z-davooojkk-dualboot.cfg" /etc/default/grub.d/99-z-davooojkk-dualboot.cfg
sudo update-grub
sudo grub-script-check /boot/grub/grub.cfg
sudo grep -Ei '^menuentry .*windows' /boot/grub/grub.cfg || die "Windows absent after update. Do not reboot. Backup: $b"
echo "GRUB backup: $b. Verify both operating systems after reboot."
