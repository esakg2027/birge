"""БИРГЕ иконкаларын түзөт: PWA (web/) жана Android (--android <res папкасы>)."""
import math, os, sys
from PIL import Image, ImageDraw

RED = (232, 65, 47); GOLD = (247, 183, 49); WHITE = (255, 255, 255)


def logo(size, maskable=False):
    S = size * 4
    im = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    if maskable:
        d.rectangle([0, 0, S, S], fill=RED)
    else:
        d.rounded_rectangle([0, 0, S - 1, S - 1], radius=int(S * .22), fill=RED)
    c = S / 2
    R = S * (.26 if maskable else .32)
    d.ellipse([c - R, c - R, c + R, c + R], outline=WHITE, width=int(S * .045))
    r2 = R * .62
    d.ellipse([c - r2, c - r2, c + r2, c + r2], outline=GOLD, width=int(S * .03))
    for k in range(3):  # түндүктүн кайчылаш жыгачтары
        a = math.pi * k / 3 + math.pi / 6
        dx, dy = math.cos(a) * R, math.sin(a) * R
        d.line([c - dx, c - dy, c + dx, c + dy], fill=WHITE, width=int(S * .03))
    d.ellipse([c - S * .03, c - S * .03, c + S * .03, c + S * .03], fill=GOLD)
    return im.resize((size, size), Image.LANCZOS)


os.makedirs('web/icons', exist_ok=True)
logo(192).save('web/icons/Icon-192.png')
logo(512).save('web/icons/Icon-512.png')
logo(192, True).save('web/icons/Icon-maskable-192.png')
logo(512, True).save('web/icons/Icon-maskable-512.png')
logo(180).save('web/icons/apple-touch-icon.png')
logo(48).save('web/favicon.png')

if '--android' in sys.argv:
    res = sys.argv[sys.argv.index('--android') + 1]
    for name, px in [('mdpi', 48), ('hdpi', 72), ('xhdpi', 96), ('xxhdpi', 144), ('xxxhdpi', 192)]:
        d = os.path.join(res, 'mipmap-' + name)
        os.makedirs(d, exist_ok=True)
        logo(px).save(os.path.join(d, 'ic_launcher.png'))
print('icons ready')
