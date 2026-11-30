#!/usr/bin/env bash
# Real-world validation on a VM or spare machine: runs the installer, checks the result and
# writes a markdown report with metrics. Never runs dualboot, grub-theme or plymouth.
# Usage: bash tests/vm-smoke.sh [--minimal|--full|--dev] [--yes]
#        bash tests/vm-smoke.sh --after [--yes]     # after logging out/in: finish + checks
set -Eeuo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
MODE=install; PROFILE=minimal; ASSUME=0
usage(){ sed -n '2,5p' "$0" | sed 's/^# \{0,1\}//'; }
for arg in "$@"; do
 case "$arg" in
 --after) MODE=after;;
 --minimal|--full|--dev) PROFILE=${arg#--};;
 --yes) ASSUME=1;;
 --help|-h) usage; exit 0;;
 *) echo "Unknown option: $arg" >&2; exit 2;;
 esac
done
[[ $EUID != 0 ]] || { echo 'Run as your desktop user, not root.' >&2; exit 1; }
command -v gnome-shell >/dev/null || { echo 'GNOME Shell not found.' >&2; exit 1; }
OUT="$HOME/davooojkk-vm-report/$(date +%Y%m%d-%H%M%S)"; mkdir -p "$OUT"
REPORT="$OUT/report.md"; : > "$REPORT"
ok=0; fail=0
say(){ printf '%s\n' "$*" | tee -a "$REPORT"; }
check(){ if eval "$2"; then say "PASS $1"; ok=$((ok+1)); else say "FAIL $1"; fail=$((fail+1)); fi; }
confirm(){
 if ((ASSUME)); then return 0; fi
 local a; read -r -p "$* [y/N] " a || return 1; [[ $a == y || $a == Y || $a == s || $a == S ]]
}
say "# davooojkk assets · vm-smoke $(date -Is)"
say ''
say "- Host: $(. /etc/os-release && echo "$PRETTY_NAME")"
say "- GNOME: $(gnome-shell --version)"
say "- Session: ${XDG_SESSION_TYPE:-unknown}"
say "- Mode: $MODE (profile: $PROFILE)"
say ''

if [[ $MODE == install ]]; then
 confirm "Run 'bash install.sh --$PROFILE' on this machine? It changes themes, packages and settings" || exit 0
 bash "$ROOT/scripts/metrics.sh" > "$OUT/before.txt" 2>&1 || true
 say '## Install'
 if bash "$ROOT/install.sh" "--$PROFILE" > "$OUT/install.log" 2>&1; then
  say 'PASS install.sh exit status'
  ok=$((ok+1))
 else
  say "FAIL install.sh exit status (see $OUT/install.log)"; fail=$((fail+1))
 fi
 say ''
 say '## Files and settings'
 check 'wallpaper png' '[[ -f "$HOME/.local/share/backgrounds/davooojkk-assets/blackpink.png" ]]'
 check 'gtk theme applied' '[[ $(gsettings get org.gnome.desktop.interface gtk-theme) == "'"'"'Orchis-Pink-Dark'"'"'" ]]'
 check 'icon theme applied' '[[ $(gsettings get org.gnome.desktop.interface icon-theme) == "'"'"'WhiteSur-pink-dark'"'"'" ]]'
 check 'cursor theme applied' '[[ $(gsettings get org.gnome.desktop.interface cursor-theme) == "'"'"'Bibata-Material-Pink-Rose'"'"'" ]]'
 check 'kitty config' '[[ -f "$HOME/.config/kitty/kitty.conf" ]]'
 check 'fastfetch config' '[[ -f "$HOME/.config/fastfetch/config.jsonc" ]]'
 check 'nerd fonts' '[[ $(find "$HOME/.local/share/fonts/davooojkk-assets" -name "*.ttf" 2>/dev/null | wc -l) -ge 4 ]]'
 check 'btop theme' '[[ -f "$HOME/.config/btop/themes/davooojkk-blackpink.theme" ]]'
 check 'backup completed' '[[ -f "$(cat "$HOME/.local/state/davooojkk-assets/latest-backup")/completed" ]]'
 if [[ $PROFILE == dev ]]; then
  check 'node + npm' 'command -v node >/dev/null && command -v npm >/dev/null'
  check 'vs code' 'command -v code >/dev/null'
  check 'opencode' '[[ -x "$HOME/.opencode/bin/opencode" ]]'
  check 'bashrc block once' '[[ $(grep -c "^# >>> davooojkk-assets dev >>>$" "$HOME/.bashrc") == 1 ]]'
 fi
 if [[ $PROFILE == full ]]; then
  check 'brave origin' 'command -v brave-origin >/dev/null'
  check 'blur extension' '[[ -d "$HOME/.local/share/gnome-shell/extensions/blur-my-shell@aunetx" ]]'
  check 'clipboard extension' '[[ -d "$HOME/.local/share/gnome-shell/extensions/clipboard-indicator@tudmotu.com" ]]'
  check 'tiling extension' '[[ -d "$HOME/.local/share/gnome-shell/extensions/tilingshell@ferrarodomenico.com" ]]'
  check 'lockscreen extension' '[[ -d "$HOME/.local/share/gnome-shell/extensions/lockscreen-studio@pedro.projects" ]]'
  check 'pending queue recorded' '[[ -s "$HOME/.local/state/davooojkk-assets/pending-extensions" ]]'
 fi
else
 confirm 'Run --finish and check the enabled extensions?' || exit 0
 say '## Finish'
 if bash "$ROOT/install.sh" --finish > "$OUT/finish.log" 2>&1; then
  say 'PASS finish exit status'; ok=$((ok+1))
 else
  say "FAIL finish exit status (see $OUT/finish.log)"; fail=$((fail+1))
 fi
 say ''
 say '## Extensions'
 for uuid in blur-my-shell@aunetx clipboard-indicator@tudmotu.com tilingshell@ferrarodomenico.com lockscreen-studio@pedro.projects dhruva@narkagni; do
  if ! gnome-extensions list 2>/dev/null | grep -Fxq "$uuid"; then continue; fi
  check "$uuid active" "gnome-extensions info '$uuid' 2>/dev/null | grep -Eq 'State: ACTIVE|Estado: ACTIVE'"
 done
 check 'no pending extensions' '[[ ! -s "$HOME/.local/state/davooojkk-assets/pending-extensions" ]]'
 check 'tiling smart radius off' 'S="$HOME/.local/share/gnome-shell/extensions/tilingshell@ferrarodomenico.com/schemas"; [[ ! -d "$S" ]] || [[ $(gsettings --schemadir "$S" get org.gnome.shell.extensions.tilingshell enable-smart-window-border-radius) == false ]]'
fi

say ''
say '## Metrics'
bash "$ROOT/scripts/metrics.sh" > "$OUT/after.txt" 2>&1 || true
say "- before: $OUT/before.txt"
say "- after: $OUT/after.txt"
say ''
say "## Result: $ok passed, $fail failed"
say ''
say "Report: $REPORT"
if [[ $MODE == install ]]; then
 say 'Next: log out/in, then run `bash tests/vm-smoke.sh --after`.'
fi
(( fail == 0 ))
