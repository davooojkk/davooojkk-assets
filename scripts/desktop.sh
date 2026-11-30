# Theme installation is staged and only explicitly managed paths are replaced.
sassc_new=0; if ! package_installed sassc; then sassc_new=1; fi
sudo apt-get install -y --no-install-recommends sassc gnome-themes-extra gtk2-engines-murrine fontconfig
if ((sassc_new)); then touch "$STATE/project-installed-sassc"; fi
work=$(mktemp -d "$WORK_ROOT/desktop.XXXXXXXX")
mkdir -p "$work/themes" "$work/icon-stage" "$work/home"
clone_project https://github.com/vinceliuice/Orchis-theme.git "$work/orchis"
clone_project https://github.com/vinceliuice/WhiteSur-icon-theme.git "$work/icons"
# HOME isolation avoids upstream writes to the real user configuration; no sudo.
(cd "$work/orchis" && HOME="$work/home" XDG_CONFIG_HOME="$work/home/.config" XDG_DATA_HOME="$work/home/.local/share" bash install.sh -d "$work/themes" -t pink -c dark -s standard)
(cd "$work/icons" && HOME="$work/home" XDG_CONFIG_HOME="$work/home/.config" XDG_DATA_HOME="$work/home/.local/share" bash install.sh -d "$work/icon-stage" -t pink)
gtk=; for d in "$work/themes"/Orchis*; do
 [[ -f "$d/gtk-3.0/gtk.css" && -f "$d/gtk-4.0/gtk.css" ]] || continue
 case ${d##*/} in Orchis-Pink-Dark|Orchis-pink-dark) gtk=${d##*/};; esac
done
[[ -n $gtk ]] || die 'Orchis Pink Dark not found.'
icons=WhiteSur-pink-dark; [[ -f "$work/icon-stage/$icons/index.theme" ]] || die 'WhiteSur pink dark not found.'
# Only known release bytes are accepted; validate tar paths before extracting.
download https://github.com/SakibShahariar/material-bibata-cursor/releases/download/v1.5.0/bibata-material-dark-v1.5.0.tar.gz "$work/cursor.tar.gz"
printf '%s  %s\n' 8a0cfddd60787c65a078ce494b5708c1d68f3e576118fde0701949edb40cba04 "$work/cursor.tar.gz" | sha256sum -c -
mkdir "$work/cursor"
python3 "$ROOT/scripts/extract-cursor.py" "$work/cursor.tar.gz" "$work/cursor"
cursor=$(python3 - "$work/cursor" <<'PY'
import pathlib,re,sys
for p in sorted(pathlib.Path(sys.argv[1]).rglob('cursors')):
 if p.is_dir() and 'pinkrose' in re.sub(r'[^a-z]','',p.parent.name.lower()) and (p/'left_ptr').exists():
  print(p.parent); break
else: raise SystemExit('Pink Rose XCursor missing')
PY
)
name=${cursor##*/}; [[ $name =~ ^[A-Za-z0-9_@+.-]+$ && $name != . && $name != .. ]] || die 'Invalid cursor name.'
# Keep all staged icon variants because their index.theme may inherit one another.
for d in "$work/icon-stage"/*; do
 [[ -d $d && ! -L $d && ${d##*/} == WhiteSur* ]] || continue
 backup_path ".local/share/icons/${d##*/}"
done
for p in ".themes/$gtk" ".local/share/icons/$name" ".icons/$name"; do backup_path "$p"; done
mkdir -p "$HOME/.themes" "$HOME/.local/share/icons" "$HOME/.icons"
replace_tree(){ local src=$1 dst=$2; rm -rf -- "$dst"; cp -a -- "$src" "$dst"; }
replace_tree "$work/themes/$gtk" "$HOME/.themes/$gtk"
for d in "$work/icon-stage"/*; do [[ -d $d && ! -L $d && ${d##*/} == WhiteSur* ]] || continue; replace_tree "$d" "$HOME/.local/share/icons/${d##*/}"; done
replace_tree "$cursor" "$HOME/.local/share/icons/$name"
rm -rf -- "$HOME/.icons/$name"; ln -s "$HOME/.local/share/icons/$name" "$HOME/.icons/$name"
managed_dir .icons/default
[[ ! -L "$HOME/.icons/default/index.theme" ]] || die 'Refusing cursor index symlink.'
printf '[Icon Theme]\nInherits=%s\n' "$name" > "$HOME/.icons/default/index.theme"
if ((GTK4)); then
 managed_dir .config/gtk-4.0
 for p in gtk.css gtk-dark.css assets; do
  if [[ -e "$HOME/.themes/$gtk/gtk-4.0/$p" ]]; then
   rm -rf -- "$HOME/.config/gtk-4.0/$p"; ln -s "$HOME/.themes/$gtk/gtk-4.0/$p" "$HOME/.config/gtk-4.0/$p"
  fi
 done
fi
interface=org.gnome.desktop.interface
set_key "$interface" gtk-theme "$gtk"
set_key "$interface" icon-theme "$icons"
set_key "$interface" color-scheme prefer-dark
set_key "$interface" accent-color pink
set_key org.gnome.desktop.wm.preferences button-layout 'close,minimize,maximize:'
set_key "$interface" cursor-theme "$name"
set_key "$interface" cursor-size 24
[[ $(gsettings get "$interface" cursor-theme) == "'$name'" ]] || die 'Cursor selection failed.'
source "$ROOT/scripts/wallpaper.sh"
install_extension 9495 dhruva@narkagni || warn 'Dhruva unavailable; Ubuntu Dock retained.'
