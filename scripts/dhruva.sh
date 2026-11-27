#!/usr/bin/env bash
set -euo pipefail
[[ $EUID != 0 ]] || { echo 'Ejecutar como usuario normal, sin sudo.' >&2; exit 1; }
command -v gnome-extensions >/dev/null || { echo 'Se requiere GNOME.' >&2; exit 1; }
sudo apt install -y git gettext libglib2.0-bin zip unzip dconf-cli
backup=$(mktemp -d "$HOME/fortis-dock-backup-XXXXXXXX")
dconf dump /org/gnome/shell/extensions/dash-to-dock/ > "$backup/dock.ini"
gsettings get org.gnome.shell favorite-apps > "$backup/favorites.txt"
printf 'Respaldo: %s\n' "$backup"
mkdir -p "$HOME/Projects"
repo="$HOME/Projects/dhruva"
if [[ ! -e $repo ]]; then
    git clone https://github.com/NarkAgni/dhruva.git "$repo"
fi
cd "$repo"
[[ $(git remote get-url origin) == https://github.com/NarkAgni/dhruva.git ]] || { echo 'Origen inesperado; revisar manualmente.' >&2; exit 1; }
git rev-parse HEAD
printf 'Revisa %s/manage.sh antes de continuar.\n' "$repo"
read -r -p 'Ejecutar instalador externo? [s/N] ' answer
[[ $answer == s || $answer == S ]] || exit 0
bash manage.sh install
printf 'Instalación terminada. Guarda tu trabajo y vuelve a iniciar sesión. Consulta docs/07-dhruva-dock.md.\n'
