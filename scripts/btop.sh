sudo apt install -y btop
mkdir -p "$HOME/.config/btop/themes"
# Do not discard other preferences or themes.
install -m 644 "$ROOT/config/btop/blackpink.theme" "$HOME/.config/btop/themes/davooojkk-blackpink.theme"
python3 - "$HOME/.config/btop/btop.conf" <<'PY'
from pathlib import Path
import re,sys
p=Path(sys.argv[1]); s=p.read_text() if p.exists() else ''
for k,v in {'color_theme':'"davooojkk-blackpink"','theme_background':'True','rounded_corners':'True'}.items():
    line=f'{k} = {v}'
    if re.search(rf'(?m)^\s*{k}\s*=.*$',s): s=re.sub(rf'(?m)^\s*{k}\s*=.*$',line,s)
    else: s=s.rstrip()+'\n'+line+'\n'
p.write_text(s)
PY
