#!/usr/bin/env bash
# Menu plan tests: profile choice, plan building and the confirm/cancel path.
# No TTY is needed: --menu forces the menu and the textual fallback reads stdin.
# Usage: bash tests/menu-plan.sh
set -Eeuo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
T=$(mktemp -d "${TMPDIR:-/tmp}/davooojkk-menu.XXXXXXXX")
trap 'rm -rf -- "$T"' EXIT
mkdir -p "$T/bin" "$T/home" "$T/nofzf"
# A PATH without fzf (but with everything else dry-run needs): symlink farm.
for f in /usr/bin/* /bin/*; do
 d=${f##*/}; [[ $d == fzf || -e "$T/nofzf/$d" ]] || ln -s "$f" "$T/nofzf/$d"
done 2>/dev/null
ok=0; fail=0
check(){ if eval "$2"; then printf 'PASS %s\n' "$1"; ok=$((ok+1)); else printf 'FAIL %s\n' "$1"; fail=$((fail+1)); fi; }
BASHPATH=$(command -v bash)

stub_fzf(){ printf '#!/bin/bash\n%s\n' "$1" > "$T/bin/fzf"; chmod +x "$T/bin/fzf"; }
run_install(){ local input=$1; shift; printf '%s' "$input" | HOME="$T/home" PATH="$T/bin:$PATH" "$BASHPATH" "$ROOT/install.sh" "$@" 2>&1; }
count(){ grep -c 'Would run: ' <<<"$1"; }

# A. fzf selection: full plan contains the extension-dependent modules, not dev ones.
stub_fzf 'echo full'
out=$(run_install '' --menu --dry-run); n=$(count "$out")
check 'fzf elige full' "(( $n == 11 )) && grep -q 'Would run: lockscreen' <<<\"$out\" && ! grep -q 'Would run: dev' <<<\"$out\""

# B. Cancel in fzf (ESC): exit 0 and no plan printed.
stub_fzf 'exit 130'
rc=0; out=$(run_install '' --menu --dry-run) || rc=$?
check 'cancel en fzf sale 0 sin plan' "(( rc == 0 )) && ! grep -q 'Would run' <<<\"$out\""

# C. Textual fallback without fzf: option 2 is full.
out=$(printf '2\n' | HOME="$T/home" PATH="$T/nofzf" "$BASHPATH" "$ROOT/install.sh" --menu --dry-run 2>&1); n=$(count "$out")
check 'fallback textual elige full' "(( $n == 11 )) && grep -q 'Would run: lockscreen' <<<\"$out\""

# D. Empty answer falls back to minimal.
out=$(printf '\n' | HOME="$T/home" PATH="$T/nofzf" "$BASHPATH" "$ROOT/install.sh" --menu --dry-run 2>&1); n=$(count "$out")
check 'respuesta vacia es minimal' "(( $n == 5 )) && grep -q 'Would run: btop' <<<\"$out\" && ! grep -q 'Would run: lockscreen' <<<\"$out\""

# E. --menu rejects an explicit profile or modules.
rc=0; out=$(run_install '' --menu --minimal --dry-run) || rc=$?
check '--menu con perfil muere' "(( rc != 0 )) && grep -q 'does not take' <<<\"$out\""

# F. No arguments and no TTY: current behaviour is kept (minimal, no menu).
stub_fzf 'echo full'
out=$(run_install '' --dry-run); n=$(count "$out")
check 'sin args y sin TTY sigue siendo minimal' "(( $n == 5 )) && ! grep -q 'Would run: lockscreen' <<<\"$out\""

# G. Confirm refused: exit 0 and no backup created. Full env stubs up to the
# confirm step; the fzf stub picks minimal first and cancels at the summary.
stub_fzf 'n=$(cat "$FZF_STUB_COUNT" 2>/dev/null || echo 0); n=$((n+1)); echo "$n" > "$FZF_STUB_COUNT"; if [[ $n == 1 ]]; then echo minimal; else exit 1; fi'
printf '#!/bin/bash\n[[ ${1:-} == --version ]] && echo "GNOME Shell 50.1"\n' > "$T/bin/gnome-shell"; chmod +x "$T/bin/gnome-shell"
mkdir -p "$T/home/.local/state/davooojkk-assets"
rc=0; out=$(printf 'n\n' | HOME="$T/home" XDG_CURRENT_DESKTOP='ubuntu:GNOME' \
 DBUS_SESSION_BUS_ADDRESS='unix:path=/tmp/nonexistent' FZF_STUB_COUNT="$T/fzf.count" \
 PATH="$T/bin:$PATH" "$BASHPATH" "$ROOT/install.sh" --menu 2>&1) || rc=$?
check 'confirm rechazado sale 0 sin backup' "(( rc == 0 )) && grep -q 'Instalación cancelada' <<<\"$out\" && ! find \"$T/home/.local/state/davooojkk-assets\" -maxdepth 1 -name 'backup-*' | grep -q ."

printf '\n== menu-plan: %d passed, %d failed ==\n' "$ok" "$fail"
((fail == 0))
