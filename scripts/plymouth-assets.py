"""Build a derivative of the locally installed spinner; keep its native prompts."""
from pathlib import Path
import sys, re
from PIL import Image, ImageDraw, ImageFont, ImageOps

p=Path(sys.argv[1]); dest='/usr/share/plymouth/themes/davooojkk-blackpink'
source=p/'spinner.plymouth'
text=source.read_text()
if not re.search(r'^ModuleName=two-step\s*$',text,re.M):
    raise SystemExit('Unexpected spinner plugin; refusing to change boot theme')
for key,value in {'Name':'davooojkk assets · BlackPink','Description':'BlackPink animated spinner','ImageDir':dest,'BackgroundStartColor':'0x09090B','BackgroundEndColor':'0x09090B','UseFirmwareBackground':'false'}.items():
    text=re.sub(rf'(?m)^{key}=.*$',lambda _:f'{key}={value}',text)
if f'ImageDir={dest}' not in text:
    raise SystemExit('Spinner ImageDir not recognized')
(p/'davooojkk-blackpink.plymouth').write_text(text)
source.unlink()
# Keep password field, lock, keyboard and error artwork unchanged.
frames=[f for f in p.glob('*.png') if re.match(r'^(animation|throbber|progress)-[0-9]+\.png$',f.name)]
if not frames:
    raise SystemExit('No recognized animation frames in system spinner')
for f in frames:
    original=Image.open(f).convert('RGBA')
    pink=ImageOps.colorize(ImageOps.grayscale(original), '#301020','#FF80BF').convert('RGBA')
    pink.putalpha(original.getchannel('A')); pink.save(f)
logo=Image.new('RGBA',(520,110),(0,0,0,0)); d=ImageDraw.Draw(logo)
font=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf',42)
small=ImageFont.truetype('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',23)
d.text((260,32),'DAVOOOJKK',font=font,fill='#FF007F',anchor='mm')
d.text((260,80),'A S S E T S',font=small,fill='#F4E4EF',anchor='mm')
logo.save(p/'watermark.png')
print(f'Prepared {len(frames)} pink animation frames; original password prompts preserved.')
