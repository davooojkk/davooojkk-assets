#!/usr/bin/env bash
set -Eeuo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
# shellcheck source=scripts/common.sh
source "$ROOT/scripts/common.sh"
usage(){ cat <<'TXT'
DAVOOOJKK ASSETS · BlackPink
Usage: bash install.sh [--dry-run] [--desktop] [--terminal] [--browser] [--store]
       [--blur] [--clipboard] [--tiling] [--btop] [--plymouth]
       [--wallpaper] [--lockscreen] [--shortcuts] [--keyboard] [--gestures] [--debloat] [--dualboot] [--grub-theme] [--finish] [--doctor]
No modules selected: shortcuts, keyboard, desktop, terminal, browser, store, blur, clipboard, tiling, btop, lockscreen.
--wallpaper: apply the bundled image to GNOME.
--lockscreen: install Lockscreen Studio, activate with --finish.
--shortcuts: apply and verify Windows-style GNOME shortcuts independently.
--keyboard: Spanish (Latin America), Portuguese (Brazil), Super+Space; preserves existing layouts.
--plymouth: optional boot animation, explicit confirmation and separate backup.
--debloat: confirm removal of Firefox and selected optional apps (Brave Origin required).
--dualboot: existing UEFI Windows/Ubuntu only; --grub-theme may also run alone.
--finish: after logging out/in, enable newly installed extensions.
TXT
}
mods=(); dry=0
for arg in "$@"; do case "$arg" in
 --help|-h) usage; exit 0;; --dry-run) dry=1;;
 --wallpaper|--lockscreen|--desktop|--terminal|--browser|--store|--shortcuts|--keyboard|--gestures|--blur|--clipboard|--tiling|--btop|--plymouth|--debloat|--dualboot|--grub-theme|--finish|--doctor) mods+=("${arg#--}");;
 *) usage; exit 2;; esac; done
if ((${#mods[@]}==0)); then mods=(shortcuts keyboard desktop terminal browser store blur clipboard tiling btop lockscreen); fi
# Desktop and terminal selections still include shortcuts, before any theme downloads.
for m in "${mods[@]}"; do if [[ $m == desktop || $m == terminal ]]; then mods+=(shortcuts); break; fi; done
# fixed order, unique modules
order=(shortcuts keyboard wallpaper desktop terminal browser store gestures blur clipboard tiling btop lockscreen debloat dualboot grub-theme plymouth finish doctor)
selected(){ local x; for x in "${mods[@]}"; do [[ $x == "$1" ]] && return 0; done; return 1; }
printf 'DAVOOOJKK ASSETS · %s\n' "${mods[*]}"
if ((dry)); then for m in "${order[@]}"; do if selected "$m"; then echo "Would run: $m"; fi; done; exit 0; fi
[[ $EUID != 0 ]] || die 'Run as your desktop user, not root.'
source /etc/os-release
[[ ${ID:-} == ubuntu ]] || die 'This preview targets Ubuntu only.'
if selected doctor && ((${#mods[@]}==1)); then bash "$ROOT/scripts/doctor.sh"; exit; fi
[[ ${XDG_CURRENT_DESKTOP:-} == *GNOME* ]] || die 'Run in a GNOME desktop session.'
command -v gnome-shell >/dev/null || die 'GNOME Shell not found.'
GNOME_MAJOR=$(gnome-shell --version | grep -oE '[0-9]+' | head -1)
[[ $GNOME_MAJOR =~ ^(46|47|48|49|50|51)$ ]] || die "GNOME $GNOME_MAJOR not in target range."
export GNOME_MAJOR
STATE="$HOME/.local/state/davooojkk-assets"; mkdir -p "$STATE"
BACKUP=$(mktemp -d "$STATE/backup-XXXXXXXX"); export BACKUP STATE ROOT
exec > >(tee -a "$BACKUP/install.log") 2>&1
trap 'echo "Installation stopped at line $LINENO. Backup/log: $BACKUP" >&2' ERR
sudo apt update
sudo apt install -y git curl ca-certificates python3 python3-gi dconf-cli unzip libglib2.0-bin python3-pil
for p in /org/gnome/desktop/interface/ /org/gnome/desktop/input-sources/ /org/gnome/desktop/background/ /org/gnome/desktop/screensaver/ /org/gnome/desktop/peripherals/touchpad/ /org/gnome/desktop/wm/preferences/ /org/gnome/desktop/wm/keybindings/ /org/gnome/settings-daemon/plugins/media-keys/ /org/gnome/mutter/keybindings/ /org/gnome/shell/; do
 name=${p//\//_}; dconf dump "$p" > "$BACKUP/$name.dconf"
done
for p in .local/share/backgrounds/davooojkk-assets .local/share/gnome-shell/extensions/lockscreen-studio@pedro.projects .config/gtk-4.0 .config/kitty .config/fastfetch .config/btop .icons/default .local/share/gnome-shell/extensions/dhruva@narkagni .local/share/gnome-shell/extensions/blur-my-shell@aunetx .local/share/gnome-shell/extensions/clipboard-indicator@tudmotu.com .local/share/gnome-shell/extensions/tilingshell@ferrarodomenico.com; do
 mkdir -p "$BACKUP/files/$(dirname "$p")"
 if [[ -e "$HOME/$p" || -L "$HOME/$p" ]]; then cp -a "$HOME/$p" "$BACKUP/files/$p"; else printf '%s\n' "$p" >> "$BACKUP/absent-files"; fi
done
if [[ -f "$STATE/pending-extensions" ]]; then cp -a "$STATE/pending-extensions" "$BACKUP/pending-extensions"; else touch "$BACKUP/no-pending-extensions"; fi
printf '%s\n' "$BACKUP" > "$STATE/latest-backup"
for m in "${order[@]}"; do if selected "$m"; then echo "=== $m ==="; source "$ROOT/scripts/$m.sh"; fi; done
printf '\nBackup/log: %s\n' "$BACKUP"
echo 'Save work, log out/in, then run: bash install.sh --finish (if extensions installed).'
