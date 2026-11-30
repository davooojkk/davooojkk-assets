#!/usr/bin/env bash
# Read-only. Run under the same session and workload before/after installation.
set -u
printf 'Timestamp: '; date -Is
printf 'Session: %s\n' "${XDG_SESSION_TYPE:-unknown}"
free -h; df -h / "$HOME"
for p in "$HOME/.themes" "$HOME/.local/share/icons" "$HOME/.local/share/fonts" "$HOME/.local/state/davooojkk-assets" /var/cache/apt/archives; do if [[ -d $p ]]; then du -sh "$p" 2>/dev/null || true; fi; done
if command -v gnome-extensions >/dev/null; then gnome-extensions list --enabled || true; fi
if command -v systemd-analyze >/dev/null; then systemd-analyze time || true; fi
