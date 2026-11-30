#!/usr/bin/env bash
# Read-only, no network calls.
echo '=== DAVOOOJKK ASSETS · diagnostic ==='
cat /etc/os-release
gnome-shell --version; printf 'Session: %s\n' "${XDG_SESSION_TYPE:-unknown}"
for key in gtk-theme icon-theme cursor-theme cursor-size color-scheme accent-color; do gsettings get org.gnome.desktop.interface "$key" 2>/dev/null || true; done
echo '=== Shortcuts ==='
/usr/bin/python3 "$(dirname -- "${BASH_SOURCE[0]}")/keybindings.py" --check || echo 'Shortcut settings need review.'
echo '=== Keyboard ==='
for key in sources per-window; do gsettings get org.gnome.desktop.input-sources "$key" 2>/dev/null || true; done
for key in switch-input-source switch-input-source-backward; do gsettings get org.gnome.desktop.wm.keybindings "$key" 2>/dev/null || true; done
for tool in kitty fastfetch brave-origin flatpak btop; do command -v "$tool" || true; done
dpkg-query -W -f='Brave Origin package: ${Status} ${Version}\n' brave-origin 2>/dev/null || true
xdg-settings get default-web-browser 2>/dev/null || true
if command -v flatpak >/dev/null; then flatpak info --user io.github.debasish_patra_1987.linuxthemestore 2>/dev/null || true; fi
gnome-extensions list --enabled 2>/dev/null || true
fc-match 'JetBrainsMono Nerd Font' 2>/dev/null || true
[[ -d /sys/firmware/efi ]] && echo UEFI || echo Legacy
echo '=== Added extension settings ==='
for uuid in lockscreen-studio@pedro.projects blur-my-shell@aunetx clipboard-indicator@tudmotu.com tilingshell@ferrarodomenico.com; do
 gnome-extensions info "$uuid" 2>/dev/null || true
done
if command -v update-alternatives >/dev/null; then update-alternatives --query default.plymouth 2>/dev/null | grep -E '^(Value|Status):' || true; fi
if [[ -f "$HOME/.config/btop/btop.conf" ]]; then grep '^color_theme' "$HOME/.config/btop/btop.conf" || true; fi
echo '=== Developer tools ==='
for tool in node npm code opencode uv direnv just hyperfine http lazygit nvim tmux fd bat; do printf '%-10s %s\n' "$tool" "$(command -v "$tool" 2>/dev/null || echo missing)"; done
for cmd in 'node -v' 'npm -v' 'code --version' 'opencode --version' 'uv --version'; do ${cmd%% *} ${cmd#* } 2>/dev/null | head -n 1 || true; done

source "$(dirname -- "${BASH_SOURCE[0]}")/metrics.sh"
