sudo apt install -y sassc gnome-themes-extra gtk2-engines-murrine gnome-tweaks gnome-shell-extension-manager fontconfig kitty gnome-system-monitor
work=$(mktemp -d)
clone_project https://github.com/vinceliuice/Orchis-theme.git "$work/orchis"
# Optional override is intentionally enabled in desktop profile; GTK4 was backed up.
(cd "$work/orchis" && bash install.sh -t pink -c dark -l)
clone_project https://github.com/vinceliuice/WhiteSur-icon-theme.git "$work/icons"
(cd "$work/icons" && bash install.sh -t pink)
interface=org.gnome.desktop.interface
find_theme(){ local n=$1; shift; local d; for d in "$@"; do if [[ -f "$d/$n/index.theme" ]]; then printf '%s\n' "$n"; return 0; fi; done; return 1; }
# Orchis upstream uses capitalized color and appearance suffixes; GTK names are case-sensitive.
find_gtk_theme(){
 local d theme
 for d in "$HOME/.themes" "${XDG_DATA_HOME:-$HOME/.local/share}/themes" "$HOME/.local/share/themes" /usr/share/themes; do
  for theme in "$d"/Orchis*; do
   [[ -d "$theme" && -f "$theme/gtk-3.0/gtk.css" && -f "$theme/gtk-4.0/gtk.css" ]] || continue
   if [[ ${theme##*/} == Orchis-Pink-Dark || ${theme##*/} == Orchis-pink-dark ]]; then
    printf '%s\n' "${theme##*/}"; return 0
   fi
  done
 done
 return 1
}
gtk=$(find_gtk_theme) || die 'Orchis Pink Dark GTK3/GTK4 not found; inspect installed themes.' 
icons=$(find_theme WhiteSur-pink-dark "$HOME/.local/share/icons" "$HOME/.icons" /usr/share/icons) || die 'WhiteSur-pink-dark not found.'
set_key "$interface" gtk-theme "$gtk"
set_key "$interface" icon-theme "$icons"
set_key "$interface" color-scheme prefer-dark
set_key "$interface" accent-color pink
set_key org.gnome.desktop.wm.preferences button-layout 'close,minimize,maximize:'
# Resolve a real Xcursor directory instead of assuming an archive layout.
curl -fL --retry 2 https://github.com/SakibShahariar/material-bibata-cursor/releases/download/v1.5.0/bibata-material-dark-v1.5.0.tar.gz -o "$work/cursor.tar.gz"
mkdir "$work/cursor"; tar --no-same-owner --no-same-permissions -xzf "$work/cursor.tar.gz" -C "$work/cursor"
cursor=$(python3 - "$work/cursor" <<'PY'
import pathlib,re,sys
for p in sorted(pathlib.Path(sys.argv[1]).rglob('cursors')):
 if p.is_dir() and 'pinkrose' in re.sub(r'[^a-z]','',p.parent.name.lower()) and (p/'left_ptr').exists():
  print(p.parent); break
else: raise SystemExit('No Pink Rose XCursor with left_ptr found')
PY
) || die 'Cursor archive layout not recognized. See log.'
# Use the real upstream name, install to both XDG lookup and Xcursor traditional path.
name=$(basename "$cursor"); mkdir -p "$HOME/.local/share/icons" "$HOME/.icons/default"
if [[ -e "$HOME/.local/share/icons/$name" ]]; then
  cp -a "$HOME/.local/share/icons/$name" "$BACKUP/previous-cursor"
  rm -rf -- "$HOME/.local/share/icons/$name"
fi
cp -a "$cursor" "$HOME/.local/share/icons/"
if [[ ! -e "$HOME/.icons/$name" || -L "$HOME/.icons/$name" ]]; then
  ln -sfn "$HOME/.local/share/icons/$name" "$HOME/.icons/$name"
fi
printf '[Icon Theme]\nInherits=%s\n' "$name" > "$HOME/.icons/default/index.theme"
set_key "$interface" cursor-theme "$name"
set_key "$interface" cursor-size 24
[[ $(gsettings get "$interface" cursor-theme) == "'$name'" ]] || die 'Cursor selection was not applied.'
wallpaper
uri=$(python3 -c 'import pathlib,sys; print(pathlib.Path(sys.argv[1]).as_uri())' "$WALL")
set_key org.gnome.desktop.background picture-uri "$uri"
set_key org.gnome.desktop.background picture-uri-dark "$uri"
set_key org.gnome.desktop.background picture-options zoom
# Some GNOME versions expose this key but Shell may still use the desktop background.
if gsettings list-keys org.gnome.desktop.screensaver | grep -Fxq picture-uri; then set_key org.gnome.desktop.screensaver picture-uri "$uri"; fi
install_extension 9495 || warn 'Dhruva unavailable for this version. Ubuntu Dock retained.'
python3 "$ROOT/scripts/keybindings.py"
rm -rf "$work"
