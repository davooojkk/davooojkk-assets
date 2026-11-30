if package_installed fastfetch || LC_ALL=C apt-cache policy fastfetch | awk '/Candidate:/ && $2 != "(none)" {found=1} END {exit !found}'; then
 sudo apt-get install -y --no-install-recommends fastfetch
else warn 'Fastfetch unavailable in APT; Kitty remains available.'; fi
work=$(mktemp -d "$WORK_ROOT/terminal.XXXXXXXX")
base=https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.1
download "$base/SHA-256.txt" "$work/checksums"
download "$base/JetBrainsMono.zip" "$work/JetBrainsMono.zip"
python3 - "$work" <<'PY'
from pathlib import Path
import hashlib,re,sys,zipfile
p=Path(sys.argv[1]); lines=(p/'checksums').read_text().splitlines()
matches=[m.group(1).lower() for l in lines if (m:=re.fullmatch(r'([0-9a-fA-F]{64})\s+\*?(?:\./)?JetBrainsMono\.zip\s*',l))]
if len(matches)!=1 or hashlib.sha256((p/'JetBrainsMono.zip').read_bytes()).hexdigest()!=matches[0]: raise SystemExit('Font checksum mismatch or missing')
with zipfile.ZipFile(p/'JetBrainsMono.zip') as z:
 for face in ('Regular','Bold','Italic','BoldItalic'):
  name=f'JetBrainsMonoNerdFont-{face}.ttf'; info=z.getinfo(name)
  if not 0<info.file_size<20_000_000: raise SystemExit('Invalid font size')
  (p/name).write_bytes(z.read(info))
PY
managed_dir .local/share/fonts/davooojkk-assets; managed_dir .config/kitty; managed_dir .config/fastfetch
for f in "$work"/*.ttf; do
 dest="$HOME/.local/share/fonts/davooojkk-assets/$(basename "$f")"
 [[ ! -L $dest ]] || die "Refusing font symlink: $dest"
 install -m 644 "$f" "$dest"
done
fc-cache -f "$HOME/.local/share/fonts/davooojkk-assets"
for p in .config/kitty/kitty.conf .config/fastfetch/config.jsonc; do [[ ! -L "$HOME/$p" ]] || die "Refusing symlink: $p"; done
install -m 644 "$ROOT/config/kitty.conf" "$HOME/.config/kitty/kitty.conf"
install -m 644 "$ROOT/config/fastfetch.jsonc" "$HOME/.config/fastfetch/config.jsonc"
sha256sum "$work/JetBrainsMono.zip" >> "$BACKUP/upstream-versions.txt"
