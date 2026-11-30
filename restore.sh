#!/usr/bin/env bash
set -Eeuo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
source "$ROOT/scripts/common.sh"
[[ $EUID != 0 ]] || die 'Run as desktop user.'
[[ $# == 1 || ( $# == 2 && $2 == --yes ) ]] || die 'Usage: bash restore.sh /path/to/backup [--yes]'
STATE="$HOME/.local/state/davooojkk-assets"; mkdir -p "$STATE"
exec 9>"$STATE/install.lock"; flock -n 9 || die 'Another installation/restore is running.'
b=$(realpath -e -- "$1"); [[ $b == "$STATE"/backup-* && -f "$b/snapshot-ready" && -O $b ]] || die 'Use a preview.9 backup from this account (older backups need preview.7 restore.sh).'
allowed(){ case "$1" in
 .local/share/backgrounds/davooojkk-assets|.config/gtk-4.0|.config/kitty|.config/fastfetch|.config/btop|.config/mimeapps.list|.local/share/applications/mimeapps.list|.local/share/fonts/davooojkk-assets|.icons/default|.bashrc|.local/bin/fd|.local/bin/bat|.local/bin/uv) return 0;;
 .themes/*|.icons/*|.local/share/icons/*|.local/share/gnome-shell/extensions/*) [[ ${1##*/} =~ ^[A-Za-z0-9_@+.-]+$ && ${1%/*} =~ ^(\.themes|\.icons|\.local/share/icons|\.local/share/gnome-shell/extensions)$ ]];;
 *) return 1;; esac; }
paths=(); if [[ -f "$b/managed-paths" ]]; then mapfile -t paths < "$b/managed-paths"; fi
for p in "${paths[@]}"; do
 allowed "$p" && validate_path "$p" || die "Unsafe backup path: $p"
 if [[ ! -e "$b/files/$p" && ! -L "$b/files/$p" ]]; then grep -Fxq -- "$p" "$b/absent-files" || die "Incomplete backup: $p"; fi
done
[[ ${2:-} == --yes ]] || confirm 'Restore managed files and GNOME settings? Later changes in those paths will be replaced' || exit 0
umask 077; BACKUP=$(mktemp -d "$STATE/backup-XXXXXXXX"); touch "$BACKUP/install.log"
# Save current state before restoring. No destructive work before snapshot completes.
for p in "${paths[@]}"; do backup_path "$p"; done
names=(/org/gnome/desktop/interface/ /org/gnome/desktop/input-sources/ /org/gnome/desktop/background/ /org/gnome/desktop/screensaver/ /org/gnome/desktop/peripherals/touchpad/ /org/gnome/desktop/wm/preferences/ /org/gnome/desktop/wm/keybindings/ /org/gnome/settings-daemon/plugins/media-keys/ /org/gnome/mutter/keybindings/ /org/gnome/shell/)
if command -v dconf >/dev/null; then
 for p in "${names[@]}"; do name=${p//\//_}; dconf dump "$p" > "$BACKUP/$name.dconf"; done
else warn 'dconf not available; GNOME settings are not snapshotted.'; fi
if [[ -f "$STATE/pending-extensions" ]]; then cp -a "$STATE/pending-extensions" "$BACKUP/pending-extensions"; else touch "$BACKUP/no-pending-extensions"; fi
touch "$BACKUP/snapshot-ready"
trap 'echo "Restore interrupted; safety backup: $BACKUP" >&2' ERR
for p in "${paths[@]}"; do
 rm -rf -- "$HOME/${p:?}"
 if [[ -e "$b/files/$p" || -L "$b/files/$p" ]]; then mkdir -p "$HOME/$(dirname "$p")"; cp -a -- "$b/files/$p" "$HOME/$p"; fi
done
if command -v dconf >/dev/null; then
 for p in "${names[@]}"; do name=${p//\//_}; if [[ -f "$b/$name.dconf" ]]; then dconf reset -f "$p"; dconf load "$p" < "$b/$name.dconf"; fi; done
else warn 'dconf not available; GNOME settings were not restored.'; fi
if [[ -f "$b/pending-extensions" ]]; then cp -a "$b/pending-extensions" "$STATE/pending-extensions"; elif [[ -f "$b/no-pending-extensions" ]]; then rm -f "$STATE/pending-extensions"; fi
if command -v fc-cache >/dev/null; then fc-cache -f || warn 'Font cache refresh failed'; fi
echo "Restore complete. Safety backup: $BACKUP. Log out/in. APT/Flatpak and boot changes are separate."
