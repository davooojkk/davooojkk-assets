sudo apt install -y kitty fastfetch fontconfig gnome-system-monitor
work=$(mktemp -d)
mkdir -p "$HOME/.local/share/fonts/JetBrainsMono" "$HOME/.config/kitty" "$HOME/.config/fastfetch"
curl -fL --retry 2 https://github.com/ryanoasis/nerd-fonts/releases/download/v3.4.0/JetBrainsMono.zip -o "$work/font.zip"
unzip -oq "$work/font.zip" -d "$HOME/.local/share/fonts/JetBrainsMono"
fc-cache -f
cp "$ROOT/config/kitty.conf" "$HOME/.config/kitty/kitty.conf"
cp "$ROOT/config/fastfetch.jsonc" "$HOME/.config/fastfetch/config.jsonc"
python3 "$ROOT/scripts/keybindings.py"
rm -rf "$work"
