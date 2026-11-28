from PIL import Image, ImageOps
import sys
with Image.open(sys.argv[1]) as im:
    if im.format not in ('JPEG', 'PNG'):
        raise SystemExit('Expected JPEG or PNG')
    im = ImageOps.exif_transpose(im).convert('RGB')
    im.thumbnail((3840, 2160), Image.Resampling.LANCZOS)
    im.save(sys.argv[2], format='PNG', optimize=True)
