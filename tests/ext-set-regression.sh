#!/usr/bin/env bash
# Regression: ext_set must not misreport a successful key match as 'Unavailable'.
# With `set -o pipefail`, `gsettings list-keys | grep -Fxq key` could fail with 141
# (SIGPIPE): grep -q exits on the first match while the writer is still filling a
# large key list. ext_set now captures the full key list before comparing.
# The generated schema exceeds the 64 KiB pipe buffer, so the old pattern fails
# deterministically and the fix can be asserted.
# Usage: bash tests/ext-set-regression.sh
set -Eeuo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
for bin in gsettings glib-compile-schemas dbus-run-session; do
 command -v "$bin" >/dev/null || { echo "SKIP: $bin unavailable"; exit 0; }
done
T=$(mktemp -d "${TMPDIR:-/tmp}/davooojkk-extset.XXXXXXXX")
trap 'rm -rf -- "$T"' EXIT
schema=org.davooojkk.test.regression
# Isolated XDG dirs: the dconf database and schemas never touch the real profile.
mkdir -p "$T/data/glib-2.0/schemas" "$T/config" "$T/data"
{
 printf '<?xml version="1.0" encoding="UTF-8"?>\n<schemalist>\n <schema id="%s" path="/org/davooojkk/test/regression/">\n' "$schema"
 printf '  <key name="aa-early-key" type="s"><default>""</default><summary>k</summary><description>k</description></key>\n'
 # ~1500 keys of ~100 bytes each: the key list is far larger than a pipe buffer.
 for i in $(seq 1 1500); do
  printf '  <key name="pad-key-%04d" type="s"><default>""</default><summary>p</summary><description>padding so the key list outlives an early grep match</description></key>\n' "$i"
 done
 printf ' </schema>\n</schemalist>\n'
} > "$T/data/glib-2.0/schemas/$schema.gschema.xml"
glib-compile-schemas --strict "$T/data/glib-2.0/schemas"

out=$(HOME="$T/home" XDG_CONFIG_HOME="$T/config" XDG_DATA_HOME="$T/data" XDG_DATA_DIRS="$T/data" \
 dbus-run-session -- bash -c '
  set -Eeuo pipefail
  source "'"$ROOT"'/scripts/common.sh"
  source "'"$ROOT"'/scripts/extension-settings.sh"
  if ext_set "" '"$schema"' aa-early-key hello 2>&1; then echo SET-OK; else echo SET-FAIL; fi
  gsettings get '"$schema"' aa-early-key
 ' 2>&1)
grep -q '^SET-OK$' <<<"$out" || { echo "FAIL: ext_set rejected a valid key: $out"; exit 1; }
grep -Fq "'hello'" <<<"$out" || { echo "FAIL: value not stored: $out"; exit 1; }
echo 'PASS ext_set sets an early key in a schema larger than the pipe buffer'
