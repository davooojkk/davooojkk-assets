#!/usr/bin/env bash
set -Eeuo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
source "$ROOT/scripts/common.sh"
usage(){ cat <<'TXT'
DAVOOOJKK ASSETS · BlackPink preview.9
Usage: bash install.sh [--minimal|--full|--dev] [--dry-run] [--gtk4|--native-gtk4] [--module ...]
Default/minimal: shortcuts, keyboard, desktop, terminal, btop.
Full: adds browser, store, blur, clipboard, tiling, lockscreen.
Dev: minimal plus developer tools (Node, VS Code, OpenCode, CLI extras).
Modules: shortcuts keyboard wallpaper desktop terminal browser store gestures blur clipboard tiling btop dev lockscreen debloat dualboot grub-theme plymouth finish low-effects cleanup doctor
--menu: interactive profile menu (default when run without arguments in a terminal).
--dev: developer profile (minimal + dev); never installed unless requested.
--gtk4: opt into Orchis libadwaita override (default in desktop profile).
--native-gtk4: leave existing GTK4 configuration unchanged.
--low-effects: disable GNOME animations (optional, reversible).
--cleanup: simulate autoremove and optionally clean APT downloads; no automatic package removal.
--auto-menu: when another OS is detected, enable the permanent GRUB menu without asking.
TXT
}
mods=(); dry=0; profile=; GTK4=1; gtk_choice=; AUTO_MENU=0; want_menu=
order=(shortcuts keyboard wallpaper desktop terminal browser store gestures blur clipboard tiling btop dev lockscreen debloat dualboot grub-theme plymouth finish low-effects cleanup doctor)
for arg in "$@"; do
 case "$arg" in
 --help|-h) usage; exit 0;; --dry-run) dry=1;; --menu) want_menu=1;;
 --minimal|--full|--dev) [[ -z $profile || $profile == "${arg#--}" ]] || die 'Choose one profile'; profile=${arg#--};;
 --gtk4|--native-gtk4) [[ -z $gtk_choice || $gtk_choice == "$arg" ]] || die 'Choose one GTK4 option'; gtk_choice=$arg; if [[ $arg == --gtk4 ]]; then GTK4=1; else GTK4=0; fi;;
 --auto-menu) AUTO_MENU=1;;
 *) valid=0; for m in "${order[@]}"; do [[ $arg != "--$m" ]] || valid=1; done; ((valid)) || { usage; exit 2; }; mods+=("${arg#--}");;
 esac
done
# The menu only turns a bare invocation into an explicit profile choice; it never
# combines with a requested profile or modules, and skips itself without a terminal.
[[ -n $want_menu && ( -n $profile || ${#mods[@]} -gt 0 ) ]] && die '--menu does not take a profile or modules.'
if [[ -z $profile && ${#mods[@]} == 0 && ( -n $want_menu || ( -t 0 && -t 1 ) ) ]]; then
 source "$ROOT/scripts/menu.sh"
 if ! profile=$(menu_pick_profile ${want_menu:+force}); then echo 'Instalación cancelada.' >&2; exit 0; fi
fi
if [[ $profile == full ]]; then mods+=(shortcuts keyboard desktop terminal browser store blur clipboard tiling btop lockscreen)
elif [[ $profile == dev ]]; then mods+=(shortcuts keyboard desktop terminal btop dev)
elif [[ $profile == minimal || ${#mods[@]} == 0 ]]; then mods+=(shortcuts keyboard desktop terminal btop); fi
selected(){ local x; for x in "${mods[@]}"; do [[ $x != "$1" ]] || return 0; done; return 1; }
if selected desktop || selected terminal; then mods+=(shortcuts); fi
plan=(); for m in "${order[@]}"; do if selected "$m"; then plan+=("$m"); fi; done
for m in "${plan[@]}"; do [[ -f "$ROOT/scripts/$m.sh" ]] || die "Missing module file: scripts/$m.sh"; done
if ((dry)); then for m in "${plan[@]}"; do echo "Would run: $m"; done; if selected desktop; then echo "GTK4 override: $GTK4"; fi; exit 0; fi
[[ $EUID != 0 ]] || die 'Run as your desktop user, not root.'
source /etc/os-release
[[ ${ID:-} == ubuntu ]] || die 'Ubuntu only.'
if [[ ${plan[*]} == doctor ]]; then bash "$ROOT/scripts/doctor.sh"; exit; fi
umask 077
STATE="$HOME/.local/state/davooojkk-assets"; mkdir -p "$STATE"
exec 9>"$STATE/install.lock"; flock -n 9 || die 'Another installation/restore is running.'
if [[ ${plan[*]} == cleanup ]]; then source "$ROOT/scripts/cleanup.sh"; exit; fi
[[ ${XDG_CURRENT_DESKTOP:-} == *GNOME* && -n ${DBUS_SESSION_BUS_ADDRESS:-} ]] || die 'Run in your GNOME desktop session.'
command -v gnome-shell >/dev/null || die 'GNOME Shell not found.'
GNOME_MAJOR=$(gnome-shell --version | grep -oE '[0-9]+' | head -1)
[[ $GNOME_MAJOR =~ ^(46|47|48|49|50|51)$ ]] || die "GNOME $GNOME_MAJOR not in target range."
export GNOME_MAJOR GTK4 STATE ROOT
# Go/no-go: the user sees the exact plan once, before anything is created.
# Non-interactive runs (CI, scripts) skip it and keep their historical behaviour.
if [[ $dry == 0 && ( -t 0 || -n $want_menu ) ]]; then
 source "$ROOT/scripts/menu.sh"
 if ! menu_confirm_plan "${plan[@]}" ${want_menu:+force}; then echo 'Instalación cancelada.' >&2; exit 0; fi
fi
WORK_ROOT=$(mktemp -d "${TMPDIR:-/tmp}/davooojkk-assets.XXXXXXXX"); export WORK_ROOT
trap 'rm -rf -- "$WORK_ROOT"' EXIT
BACKUP=$(mktemp -d "$STATE/backup-XXXXXXXX"); export BACKUP
exec > >( exec 9>&-; exec tee -a "$BACKUP/install.log" ) 2>&1
MAIN_PID=$$
FAILED_LINE=0
trap 'FAILED_LINE=$LINENO' ERR
finish(){
 local code=$?
 trap - ERR INT TERM EXIT
 # An explicit exit (die) does not raise ERR, so the rollback lives on EXIT.
 # Subshells inherit the EXIT trap: never roll back from a $(...) failure.
 if [[ $BASHPID == "$MAIN_PID" && $code != 0 && -n ${BACKUP:-} && -f "$BACKUP/snapshot-ready" && ! -f "$BACKUP/completed" ]]; then
  local msg='Installation stopped'
  if [[ ${FAILED_LINE:-0} != 0 ]]; then msg+=" at line $FAILED_LINE"; fi
  echo "$msg. Rolling back managed files and GNOME settings..." >&2
  exec 9>&- || true
  if bash "$ROOT/restore.sh" "$BACKUP" --yes; then
   echo 'Automatic rollback complete; packages installed by this run are kept.' >&2
  else
   echo 'AUTOMATIC ROLLBACK FAILED. Restore manually:' >&2
   echo "  bash restore.sh $BACKUP" >&2
  fi
  echo "Backup/log: $BACKUP" >&2
 fi
 rm -rf -- "$WORK_ROOT"
 exit "$code"
}
trap finish EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
printf '%s\n' "${plan[@]}" > "$BACKUP/modules"
dpkg-query -W -f='${binary:Package}\t${Version}\t${Status}\n' > "$BACKUP/packages-before.tsv"
apt-mark showmanual > "$BACKUP/apt-manual-before.txt"
required=(dconf-cli)
if selected shortcuts || selected keyboard || selected clipboard || selected finish; then required+=(python3 python3-gi); fi
if selected shortcuts; then required+=(kitty gnome-system-monitor); fi
if selected desktop || selected grub-theme; then required+=(git); fi
if selected grub-theme; then required+=(os-prober); fi
if selected dualboot; then required+=(os-prober efibootmgr); fi
if selected desktop; then required+=(libgtk-3-bin); fi
if selected dev; then required+=(curl ca-certificates git); fi
if selected desktop || selected wallpaper || selected lockscreen || selected grub-theme || selected plymouth; then required+=(python3 python3-pil); fi
if selected desktop || selected terminal || selected browser || selected gestures || selected blur || selected clipboard || selected tiling || selected lockscreen; then required+=(curl ca-certificates python3); fi
if selected desktop || selected terminal || selected btop; then required+=(fontconfig); fi
if selected btop; then required+=(python3); fi
if selected finish || selected clipboard || selected tiling || selected blur; then required+=(libglib2.0-bin); fi
# Preflight before any mutation: a full disk or a surprise sudo prompt mid-install is avoidable.
free_kb=$(df -Pk "$HOME" | awk 'NR==2 {print $4}'); free_kb=${free_kb:-0}
need_mb=1536; if selected dev; then need_mb=3584; fi
if (( free_kb < need_mb * 1024 )); then die "Not enough free space in $HOME: ${need_mb} MB required, $((free_kb/1024)) MB available."; fi
if ! sudo -n true 2>/dev/null; then warn 'sudo will ask for your password during this run; it does not run the installer as root.'; fi
missing=(); for pkg in "${required[@]}"; do if ! package_installed "$pkg"; then missing+=("$pkg"); fi; done
if ((${#missing[@]})) || selected desktop || selected terminal || selected browser || selected store || selected btop || selected dev || selected dualboot || selected plymouth; then sudo apt-get update || warn 'apt-get update failed; continuing with cached package indexes.'; fi
if ((${#missing[@]})); then sudo apt-get install -y --no-install-recommends "${missing[@]}"; fi
# Single OS detection per run: dualboot and grub-theme reuse this result instead of rescanning.
OTHER_OS=''
if selected dualboot || selected grub-theme; then
 rc=0; probe_out=$(probe_other_os) || rc=$?
 case $rc in
  0) OTHER_OS=1; echo 'Other operating systems detected:'; printf '%s\n' "$probe_out";;
  1) OTHER_OS=0; echo 'Only this Ubuntu detected (os-prober).';;
  *) OTHER_OS=''; warn 'OS detection unavailable; the GRUB modules will scan again.';;
 esac
fi
export OTHER_OS AUTO_MENU
for p in /org/gnome/desktop/interface/ /org/gnome/desktop/input-sources/ /org/gnome/desktop/background/ /org/gnome/desktop/screensaver/ /org/gnome/desktop/peripherals/touchpad/ /org/gnome/desktop/wm/preferences/ /org/gnome/desktop/wm/keybindings/ /org/gnome/settings-daemon/plugins/media-keys/ /org/gnome/mutter/keybindings/ /org/gnome/shell/; do
 name=${p//\//_}; dconf dump "$p" > "$BACKUP/$name.dconf"
done
if selected desktop || selected wallpaper || selected lockscreen || selected grub-theme; then backup_path .local/share/backgrounds/davooojkk-assets; fi
if selected desktop; then backup_path .icons/default; if ((GTK4)); then backup_path .config/gtk-4.0; fi; fi
if selected terminal; then for p in .config/kitty .config/fastfetch .local/share/fonts/davooojkk-assets; do backup_path "$p"; done; fi
if selected btop; then backup_path .config/btop; fi
if selected dev; then for p in .bashrc .local/bin/fd .local/bin/bat .local/bin/uv; do backup_path "$p"; done; fi
if selected browser; then for p in .config/mimeapps.list .local/share/applications/mimeapps.list; do backup_path "$p"; done; fi
if [[ -f "$STATE/pending-extensions" ]]; then cp -a "$STATE/pending-extensions" "$BACKUP/pending-extensions"; else touch "$BACKUP/no-pending-extensions"; fi
printf '%s\n' "$BACKUP" > "$STATE/latest-backup"
touch "$BACKUP/snapshot-ready"
# shellcheck disable=SC1090  # modules are sourced by name from the validated plan
for m in "${plan[@]}"; do echo "=== $m ==="; source "$ROOT/scripts/$m.sh"; done
dpkg-query -W -f='${binary:Package}\t${Version}\t${Status}\n' > "$BACKUP/packages-after.tsv"
apt-mark showmanual > "$BACKUP/apt-manual-after.txt"
touch "$BACKUP/completed"
printf '\nBackup/log: %s\n' "$BACKUP"
if [[ -s "$STATE/pending-extensions" ]]; then echo 'Save work, log out/in, then run: bash install.sh --finish'; fi
