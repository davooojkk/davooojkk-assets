#!/usr/bin/env bash
# Fault injection: proves the installer fails closed BEFORE mutating anything.
# Each scenario feeds a broken environment and asserts the exact behaviour.
# Usage: bash tests/fault-injection.sh [--network]
#   --network also runs the network-failure scenario (slower: 3 fetch retries + rollback).
set -Eeuo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
RUN_NETWORK=0; for a in "$@"; do [[ $a == --network ]] && RUN_NETWORK=1; done
T=$(mktemp -d "${TMPDIR:-/tmp}/davooojkk-fault.XXXXXXXX")
trap 'rm -rf -- "$T"' EXIT
mkdir -p "$T/bin" "$T/home" "$T/rt"; chmod 700 "$T/rt"
ok=0; fail=0
check(){ if eval "$2"; then printf 'PASS %s\n' "$1"; ok=$((ok+1)); else printf 'FAIL %s\n' "$1"; fail=$((fail+1)); fi; }

stubs(){ # $1 = output of `gnome-shell --version`
 printf '#!/bin/bash\n[[ ${1:-} == -n ]] && shift\nexec "$@"\n' > "$T/bin/sudo"
 printf '#!/bin/bash\necho "APT $*" >> "%s"\nexit 0\n' "$T/apt.log" > "$T/bin/apt-get"
 printf '#!/bin/bash\necho "APT $*" >> "%s"\nexit 0\n' "$T/apt.log" > "$T/bin/apt"
 printf '#!/bin/bash\necho manual\n' > "$T/bin/apt-mark"
 printf '#!/bin/bash\necho "install ok installed"\n' > "$T/bin/dpkg-query"
 printf '#!/bin/bash\nexit 0\n' > "$T/bin/dconf"
 printf '#!/bin/bash\nexit 0\n' > "$T/bin/fc-cache"
 printf '#!/bin/bash\necho "%s"\n' "$1" > "$T/bin/gnome-shell"
 printf '#!/bin/bash\necho ok\n' > "$T/bin/gnome-extensions"
 chmod +x "$T/bin"/*
}
envof(){ HOME="$T/home" XDG_RUNTIME_DIR="$T/rt" XDG_CONFIG_HOME="$T/home/.config" \
 XDG_DATA_HOME="$T/home/.local/share" PATH="$T/bin:$PATH" XDG_CURRENT_DESKTOP='ubuntu:GNOME' \
 DBUS_SESSION_BUS_ADDRESS='unix:path=/tmp/nonexistent' "$@"; }
nobackup(){ ! find "$T/home/.local/state/davooojkk-assets" -name 'backup-*' -maxdepth 1 2>/dev/null | grep -q .; }
nosnapshot(){ ! find "$T/home/.local/state/davooojkk-assets" -name snapshot-ready 2>/dev/null | grep -q .; }
nocompleted(){ ! find "$T/home/.local/state/davooojkk-assets" -name completed 2>/dev/null | grep -q .; }

# 1. GNOME version outside the supported range: must die before creating a backup.
stubs 'GNOME Shell 58.1'
rc=0; out=$(envof bash "$ROOT/install.sh" --btop 2>&1) || rc=$?
check 'unsupported GNOME dies' "(( rc != 0 )) && grep -q 'not in target range' <<<\"$out\""
check 'unsupported GNOME leaves no backup' nobackup

# 2. Not a GNOME session: must die with a clear message.
rc=0; out=$(env -u XDG_CURRENT_DESKTOP HOME="$T/home" XDG_RUNTIME_DIR="$T/rt" \
 XDG_DATA_HOME="$T/home/.local/share" PATH="$T/bin:$PATH" \
 DBUS_SESSION_BUS_ADDRESS='unix:path=/tmp/nonexistent' bash "$ROOT/install.sh" --btop 2>&1) || rc=$?
check 'non-GNOME session dies' "(( rc != 0 )) && grep -q 'GNOME desktop session' <<<\"$out\""

# 3. Concurrent run: the lock must block the second installer.
stubs 'GNOME Shell 50.1'
mkdir -p "$T/home/.local/state/davooojkk-assets"
exec 9>"$T/home/.local/state/davooojkk-assets/install.lock"; flock 9
rc=0; out=$(envof bash "$ROOT/install.sh" --btop 2>&1) || rc=$?
exec 9>&-
check 'second install blocked by lock' "(( rc != 0 )) && grep -q 'Another installation/restore' <<<\"$out\""

# 4. Low disk: preflight must stop before downloading anything.
stubs 'GNOME Shell 50.1'
printf '#!/bin/bash\necho "Filesystem 1024-blocks Used Available Capacity Mounted\ndev 1 1 10 1%% /"\n' > "$T/bin/df"
chmod +x "$T/bin/df"
rc=0; out=$(envof bash "$ROOT/install.sh" --btop 2>&1) || rc=$?
check 'low disk dies in preflight' "(( rc != 0 )) && grep -q 'Not enough free space' <<<\"$out\""
check 'low disk leaves no snapshot' nosnapshot

# 5. Missing module file: plan validation must refuse, even for --dry-run.
R2="$T/repo"; mkdir -p "$R2/scripts"
cp "$ROOT/install.sh" "$ROOT/restore.sh" "$R2/"; cp "$ROOT/scripts/common.sh" "$R2/scripts/"
rc=0; out=$(envof bash "$R2/install.sh" --dry-run --btop 2>&1) || rc=$?
check 'missing module refused' "(( rc != 0 )) && grep -q 'Missing module file' <<<\"$out\""

# 6. Network failure: three retries, then failure with automatic rollback of the snapshot.
# It needs a real D-Bus/dconf (shortcuts.py reads back what it wrote) and a dead proxy.
if ((RUN_NETWORK)); then
 stubs 'GNOME Shell 50.1'
 printf '#!/bin/bash\necho "Filesystem 1024-blocks Used Available Capacity Mounted\ndev 1 1 999999999 1%% /"\n' > "$T/bin/df"
 chmod +x "$T/bin/df"
 rc=0
 # shellcheck disable=SC2034
 out=$(env -u DBUS_SESSION_BUS_ADDRESS HOME="$T/home" XDG_RUNTIME_DIR="$T/rt" \
  XDG_CONFIG_HOME="$T/home/.config" XDG_DATA_HOME="$T/home/.local/share" PATH="$T/bin:$PATH" \
  XDG_CURRENT_DESKTOP='ubuntu:GNOME' https_proxy=http://127.0.0.1:9 http_proxy=http://127.0.0.1:9 \
  dbus-run-session -- bash "$ROOT/install.sh" --desktop 2>&1) || rc=$?
 printf '%s\n' "$out" > "$T/net.out"   # the output is long: assert on the file, never inline
 check 'network failure dies after retries' "grep -q 'Cannot fetch' \"$T/net.out\" && (( rc != 0 ))"
 check 'network failure rolled back' "grep -q 'Automatic rollback complete' \"$T/net.out\""
 check 'rollback did not hit the lock' '! grep -q "Another installation/restore" "$T/net.out"'
 check 'network failure never reached theme install' '! grep -q "Installing .Orchis" "$T/net.out"'
 check 'network failure left nothing marked complete' 'nocompleted'
 check 'network failure left no theme directory' '! ls -d "$T/home/.themes" 2>/dev/null | grep -q .'
fi

echo "== fault-injection: $ok passed, $fail failed =="
(( fail == 0 ))
