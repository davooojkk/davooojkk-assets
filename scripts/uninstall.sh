#!/usr/bin/env bash
# Selective rollback of a single installation; never silently remove packages.
set -Eeuo pipefail
ROOT=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)
[[ $# == 1 ]] || { echo 'Usage: bash scripts/uninstall.sh /path/to/backup'; exit 2; }
echo 'This reverts managed files/settings from ONE execution; use backups in reverse chronological order for multiple installations.'
bash "$ROOT/restore.sh" "$1"
cat <<'TXT'
No automatic package or boot removal. Use python3 scripts/package-review.py BACKUP, or compare packages-before.tsv/packages-after.tsv and apt-manual-before.txt/apt-manual-after.txt. Review any APT proposal with apt-get -s remove PACKAGE. GRUB/Plymouth require their separate recovery commands.
TXT
