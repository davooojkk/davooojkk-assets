[[ -d /sys/firmware/efi && -f /boot/grub/grub.cfg ]] || die 'Existing UEFI GRUB required.'
confirm 'Modify GRUB theme? Have recovery media and backups ready' || die 'Cancelled.'
wallpaper
work=$(mktemp -d "$WORK_ROOT/grub.XXXXXXXX"); clone_project https://github.com/vinceliuice/grub2-themes.git "$work/grub"
mkdir "$work/theme"
# Stage the pinned upstream resources directly, without executing its privileged installer.
cp "$work/grub/common/"*.pf2 "$work/theme/"
cp "$work/grub/config/theme-1080p.txt" "$work/theme/theme.txt"
cp -a "$work/grub/assets/assets-whitesur/icons-1080p" "$work/theme/icons"
cp "$work/grub/assets/assets-select/select-1080p/"*.png "$work/theme/"
cp "$work/grub/assets/info-1080p.png" "$work/theme/info.png"
cp "$WALL" "$work/theme/background.png"
python3 - "$work/theme/theme.txt" <<'PY'
import pathlib,re,sys
p=pathlib.Path(sys.argv[1]); s=p.read_text()
s=re.sub(r'(?m)^\s*desktop-(image|color)\s*:.*\n?', '',s)
s='desktop-image: "background.png"\ndesktop-color: "#000000"\n'+s
s=re.sub(r'(?m)^(\s*item_color\s*=).*$',r'\1 "#F4E4EF"',s); p.write_text(s)
PY
# Refuse links/special files before copying to system directories.
[[ -z $(find "$work/theme" ! -type d ! -type f -print -quit) ]] || die 'Unexpected GRUB asset type.'
# Automatic second-OS detection: the permanent GRUB menu is enabled only when another system exists.
menu_apply=0
menu=/etc/default/grub.d/99-z-davooojkk-dualboot.cfg
if sudo test -f "$menu" && sudo cmp -s "$ROOT/config/99-z-davooojkk-dualboot.cfg" "$menu"; then
 echo 'GRUB menu already enabled; other systems are listed on boot.'
else
 rc=0; entries=$(probe_other_os) || rc=$?
 case $rc in
  0)
   echo 'Other operating systems detected:'
   printf '%s\n' "$entries"
   if confirm 'Enable the permanent GRUB menu to choose between systems?'; then menu_apply=1
   else warn 'Other system detected; the GRUB menu is left untouched.'; fi;;
  1) echo 'Only this Ubuntu detected; the GRUB menu is left untouched.';;
  *) warn 'Could not detect other systems; the GRUB menu is left untouched. Use --dualboot for a deeper scan.';;
 esac
fi
if ((menu_apply)); then
 mb=$(sudo mktemp -d /var/backups/davooojkk-grub-XXXXXXXX)
 sudo cp -a /etc/default/grub /etc/default/grub.d /boot/grub/grub.cfg "$mb/"
 printf '%s\n' "$mb" > "$BACKUP/grub-backup-path"
 if ! sudo install -m 644 "$ROOT/config/99-z-davooojkk-dualboot.cfg" /etc/default/grub.d/99-z-davooojkk-dualboot.cfg \
    || ! sudo update-grub || ! sudo grub-script-check /boot/grub/grub.cfg; then
  warn 'GRUB menu failed; attempting rollback.'
  bash "$ROOT/scripts/restore-grub.sh" "$mb" --yes || warn 'Rollback failed; do not reboot.'
  die 'GRUB menu configuration failed.'
 fi
 echo "GRUB menu enabled for the detected systems. Backup: $mb."
fi
src="$work/theme"; dst=/boot/grub/themes/davooojkk-blackpink; cfg=/etc/default/grub.d/99-z-davooojkk-theme.cfg
b=$(sudo mktemp -d /var/backups/davooojkk-theme-XXXXXXXX)
sudo cp -a /etc/default/grub /etc/default/grub.d /boot/grub/grub.cfg "$b/"
if sudo test -e "$dst"; then sudo cp -a "$dst" "$b/previous-theme"; fi
printf '%s\n' "$b" > "$BACKUP/theme-backup-path"
cat > "$work/theme.cfg" <<'CFG'
GRUB_THEME="/boot/grub/themes/davooojkk-blackpink/theme.txt"
GRUB_TERMINAL="gfxterm"
GRUB_TERMINAL_OUTPUT="gfxterm"
GRUB_GFXMODE="auto"
CFG
if ! sudo mkdir -p /boot/grub/themes || ! sudo rm -rf -- "$dst" || ! sudo cp -r -- "$src" "$dst" || ! sudo chown -R root:root "$dst" || ! sudo chmod -R u=rwX,go=rX "$dst" || ! sudo install -m 644 "$work/theme.cfg" "$cfg" || ! sudo update-grub || ! sudo grub-script-check /boot/grub/grub.cfg || ! sudo grep -Fq 'davooojkk-blackpink/theme.txt' /boot/grub/grub.cfg; then
 warn "GRUB theme failed; attempting rollback from $b"
 bash "$ROOT/scripts/restore-grub.sh" "$b" --yes || warn 'Rollback failed; do not reboot before recovery.'
 die 'GRUB theme failed.'
fi
echo "GRUB theme backup: $b. No automatic reboot."
