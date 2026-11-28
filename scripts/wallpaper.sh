wallpaper
uri=$(python3 -c 'import pathlib,sys; print(pathlib.Path(sys.argv[1]).as_uri())' "$WALL")
set_key org.gnome.desktop.background picture-uri "$uri"
set_key org.gnome.desktop.background picture-uri-dark "$uri"
set_key org.gnome.desktop.background picture-options zoom
# Some GNOME versions expose this key but Shell may still use the desktop background.
if gsettings list-keys org.gnome.desktop.screensaver | grep -Fxq picture-uri; then set_key org.gnome.desktop.screensaver picture-uri "$uri"; fi
