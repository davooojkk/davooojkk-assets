#!/usr/bin/env bash
set -Eeuo pipefail
[[ $EUID != 0 ]] || { echo 'Run as desktop user'; exit 1; }
[[ $# == 1 && -d $1 && -f $1/install.log ]] || { echo 'Usage: bash restore.sh /path/to/backup'; exit 2; }
b=$1
read -r -p 'Restore GNOME snapshots and config files? Subsequent edits in those paths will be lost. [y/N] ' a
[[ $a == y || $a == Y ]] || exit 0
# This restores settings only; packages, themes and GRUB are separate.
for p in /org/gnome/desktop/interface/ /org/gnome/desktop/input-sources/ /org/gnome/desktop/background/ /org/gnome/desktop/screensaver/ /org/gnome/desktop/peripherals/touchpad/ /org/gnome/desktop/wm/preferences/ /org/gnome/desktop/wm/keybindings/ /org/gnome/settings-daemon/plugins/media-keys/ /org/gnome/mutter/keybindings/ /org/gnome/shell/; do
 name=${p//\//_}; if [[ -f "$b/$name.dconf" ]]; then dconf reset -f "$p"; dconf load "$p" < "$b/$name.dconf"; fi
done
for p in .local/share/backgrounds/davooojkk-assets .local/share/gnome-shell/extensions/lockscreen-studio@pedro.projects .config/gtk-4.0 .config/kitty .config/fastfetch .config/btop .icons/default .local/share/gnome-shell/extensions/dhruva@narkagni .local/share/gnome-shell/extensions/blur-my-shell@aunetx .local/share/gnome-shell/extensions/clipboard-indicator@tudmotu.com .local/share/gnome-shell/extensions/tilingshell@ferrarodomenico.com; do
 if [[ -e "$b/files/$p" || -L "$b/files/$p" ]]; then
  rm -rf -- "$HOME/$p"; mkdir -p "$HOME/$(dirname "$p")"; cp -a "$b/files/$p" "$HOME/$p"
 elif grep -Fxq "$p" "$b/absent-files" 2>/dev/null; then rm -rf -- "$HOME/$p"; fi
done
state="$HOME/.local/state/davooojkk-assets"
if [[ -f "$b/pending-extensions" ]]; then mkdir -p "$state"; cp -a "$b/pending-extensions" "$state/pending-extensions"
elif [[ -f "$b/no-pending-extensions" ]]; then rm -f "$state/pending-extensions"; fi
echo 'Settings restored. Log out/in. Packages, GRUB, other extensions and themes are not removed.'
