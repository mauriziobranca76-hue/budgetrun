"""Genera le icone di BudgetRun: 4 stili x 6 colori in assets/icon/themes/<stile>-<colore>.png.
Uso: python3 packaging/make_icons.py"""
import glob, os
from PIL import Image, ImageDraw, ImageFont, ImageFilter

S = 1024
PAL = {'teal': ((11, 95, 89), (23, 165, 137)), 'blue': ((30, 58, 138), (59, 130, 246)),
       'violet': ((76, 29, 149), (139, 92, 246)), 'orange': ((154, 52, 18), (249, 115, 22)),
       'rose': ((157, 23, 77), (244, 114, 182)), 'graphite': ((31, 41, 55), (100, 116, 139))}
FONT = ImageFont.truetype(glob.glob('/usr/share/fonts/**/DejaVuSans-Bold.ttf', recursive=True)[0], int(S * 0.45))
W = (255, 255, 255, 255)


def base(c1, c2):
    bg = Image.new('RGB', (S, S)); px = bg.load()
    for y in range(S):
        for x in range(S):
            t = (x * 0.35 + y * 0.65) / S
            px[x, y] = tuple(int(c1[i] + (c2[i] - c1[i]) * t) for i in range(3))
    mask = Image.new('L', (S, S), 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, S - 1, S - 1), radius=int(S * 0.225), fill=255)
    icon = Image.new('RGBA', (S, S), (0, 0, 0, 0)); icon.paste(bg, (0, 0), mask)
    glow = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    ImageDraw.Draw(glow).ellipse((S * .1, S * .02, S * .9, S * .62), fill=(255, 255, 255, 40))
    return Image.alpha_composite(icon, glow.filter(ImageFilter.GaussianBlur(60)))


def shadowed(icon, draw_fn):
    """Disegna la figura due volte: prima come ombra sfocata, poi in bianco."""
    sh = Image.new('RGBA', (S, S), (0, 0, 0, 0))
    draw_fn(ImageDraw.Draw(sh), (0, 0, 0, 120), None, dy=S * 0.03)
    icon = Image.alpha_composite(icon, sh.filter(ImageFilter.GaussianBlur(24)))
    return icon


def coin(d, fill, dk, dy=0):
    cx, cy, r = S / 2, S / 2 + dy, S * .33
    d.ellipse((cx - r, cy - r, cx + r, cy + r), fill=fill)
    if dk:
        d.ellipse((cx - r * .87, cy - r * .87, cx + r * .87, cy + r * .87), outline=dk, width=int(S * .016))
        d.text((cx, cy + S * .012), '€', font=FONT, fill=dk, anchor='mm')


def wallet(d, fill, dk, dy=0):
    d.rounded_rectangle((S * .18, S * .32 + dy, S * .82, S * .74 + dy), radius=int(S * .07), fill=fill)
    d.rounded_rectangle((S * .26, S * .25 + dy, S * .70, S * .36 + dy), radius=int(S * .04), fill=fill)
    if dk:
        d.rounded_rectangle((S * .56, S * .46, S * .84, S * .60), radius=int(S * .05), fill=dk)
        d.ellipse((S * .62, S * .50, S * .68, S * .56), fill=W)
        d.line((S * .24, S * .40, S * .76, S * .40), fill=dk, width=int(S * .012))


def chart(d, fill, dk, dy=0):
    bw = S * .15
    for i, h in enumerate([.20, .32, .46]):
        x = S * .22 + i * S * .21
        d.rounded_rectangle((x, S * .74 - S * h + dy, x + bw, S * .74 + dy), radius=int(S * .03), fill=fill)
    if dk:
        pts = [(S * .22, S * .44), (S * .43, S * .36), (S * .60, S * .40), (S * .80, S * .24)]
        d.line(pts, fill=W, width=int(S * .028), joint='curve')
        d.polygon([(S * .84, S * .20), (S * .72, S * .22), (S * .82, S * .32)], fill=W)


def piggy(d, fill, dk, dy=0):
    d.ellipse((S * .18, S * .32 + dy, S * .80, S * .74 + dy), fill=fill)                  # corpo
    d.ellipse((S * .72, S * .44 + dy, S * .88, S * .60 + dy), fill=fill)                  # muso
    d.polygon([(S * .52, S * .34 + dy), (S * .60, S * .22 + dy), (S * .68, S * .38 + dy)], fill=fill)  # orecchio
    d.rounded_rectangle((S * .28, S * .66 + dy, S * .38, S * .82 + dy), radius=int(S * .03), fill=fill)
    d.rounded_rectangle((S * .56, S * .66 + dy, S * .66, S * .82 + dy), radius=int(S * .03), fill=fill)
    d.ellipse((S * .12, S * .42 + dy, S * .22, S * .52 + dy), fill=fill)                   # coda
    if dk:
        d.rounded_rectangle((S * .34, S * .36, S * .56, S * .395), radius=int(S * .015), fill=dk)  # fessura
        d.ellipse((S * .66, S * .46, S * .70, S * .50), fill=dk)                                    # occhio
        d.ellipse((S * .80, S * .49, S * .83, S * .52), fill=dk)
        d.ellipse((S * .80, S * .54, S * .83, S * .57), fill=dk)


STYLES = {'coin': coin, 'wallet': wallet, 'chart': chart, 'piggy': piggy}


def make(style, c1, c2):
    fn = STYLES[style]
    icon = shadowed(base(c1, c2), fn)
    fn(ImageDraw.Draw(icon), W, tuple(int(v * .95) for v in c1) + (255,))
    return icon


if __name__ == '__main__':
    out = os.path.join(os.path.dirname(__file__), '..', 'assets', 'icon', 'themes')
    os.makedirs(out, exist_ok=True)
    for old in glob.glob(os.path.join(out, '*.png')):
        os.remove(old)
    for style in STYLES:
        for name, (a, b) in PAL.items():
            make(style, a, b).resize((256, 256), Image.LANCZOS).save(os.path.join(out, f'{style}-{name}.png'))
    print('icone create:', len(STYLES) * len(PAL))
