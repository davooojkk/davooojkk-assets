[[ -d /sys/firmware/efi && -f /boot/grub/grub.cfg ]] || die 'Existing UEFI GRUB required.'
confirm 'Modify GRUB theme? Have recovery media and backups ready' || die 'Cancelled.'
wallpaper
b=$(sudo mktemp -d /var/backups/davooojkk-theme-XXXXXXXX)
sudo cp -a /etc/default/grub /etc/default/grub.d /boot/grub/grub.cfg "$b/"
printf '%s\n' "$b" > "$BACKUP/theme-backup-path"
work=$(mktemp -d); clone_project https://github.com/vinceliuice/grub2-themes.git "$work/grub"
# Upstream installer writes GRUB configuration. The backup precedes execution.
(cd "$work/grub" && sudo bash install.sh -t whitesur -i white -s 1080p -b)
src=/boot/grub/themes/whitesur
sudo test -f "$src/theme.txt" || die "WhiteSur theme not found. Backup: $b"
dst=/boot/grub/themes/davooojkk-blackpink
if sudo test -e "$dst"; then sudo mv "$dst" "$b/previous-theme"; fi
sudo cp -a "$src" "$dst"
sudo install -m 644 "$WALL" "$dst/background.png"
sudo python3 - "$dst/theme.txt" <<'PY'
import pathlib,re,sys
p=pathlib.Path(sys.argv[1]); s=p.read_text()
s=re.sub(r'(?m)^\s*desktop-(image|color)\s*:.*\n?', '',s)
s='desktop-image: "background.png"\ndesktop-color: "#000000"\n'+s
s=re.sub(r'(?m)^(\s*item_color\s*=).*$',r'\1 "#F4E4EF"',s); p.write_text(s)
PY
sudo tee /etc/default/grub.d/99-z-davooojkk-theme.cfg >/dev/null <<'CFG'
GRUB_THEME="/boot/grub/themes/davooojkk-blackpink/theme.txt"
GRUB_TERMINAL="gfxterm"
GRUB_TERMINAL_OUTPUT="gfxterm"
GRUB_GFXMODE="auto"
CFG
sudo update-grub; sudo grub-script-check /boot/grub/grub.cfg
sudo grep -n 'set theme=' /boot/grub/grub.cfg
echo "GRUB theme backup: $b. No automatic reboot."
rm -rf "$work"
