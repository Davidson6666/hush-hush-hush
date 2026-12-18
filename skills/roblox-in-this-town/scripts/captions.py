import os, sys
from PIL import Image, ImageDraw, ImageFont, ImageFilter
sys.path.insert(0, os.path.dirname(__file__))
from timeline import shots
P = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
out = os.path.join(P, 'edit', 'caps'); os.makedirs(out, exist_ok=True)
FONT = '/usr/share/fonts/truetype/google-fonts/Poppins-Bold.ttf'
COLS = [(90,255,100), (60,230,255), (255,90,205), (255,70,70), (255,228,40)]
COLS4 = [(255,228,40), (60,230,255), (90,255,100), (255,140,230)]
W, H = 1080, 1920
for i, s in enumerate(shots()):
    words = s['cap'].upper().split()
    kw = s['kw'].upper().split()
    col = (COLS4[i % len(COLS4)] if s['act'] == 4 else COLS[i % len(COLS)])
    size = 104
    while True:
        f = ImageFont.truetype(FONT, size)
        # greedy wrap
        lines, cur = [], []
        for w in words:
            test = ' '.join(cur + [w])
            if f.getlength(test) > 900 and cur: lines.append(cur); cur = [w]
            else: cur.append(w)
        lines.append(cur)
        if len(lines) <= 2 or size <= 70: break
        size -= 8
    img = Image.new('RGBA', (W, H), (0,0,0,0))
    sh = Image.new('RGBA', (W, H), (0,0,0,0))
    d = ImageDraw.Draw(img); ds = ImageDraw.Draw(sh)
    lh = int(size*1.15)
    y0 = int(H*0.69) - lh*len(lines)//2
    for li, line in enumerate(lines):
        total = f.getlength(' '.join(line))
        x = (W - total)/2; y = y0 + li*lh
        for w in line:
            is_kw = w in kw
            c = col if is_kw else (255,255,255)
            ds.text((x+6, y+8), w, font=f, fill=(0,0,0,170), stroke_width=12, stroke_fill=(0,0,0,170))
            d.text((x, y), w, font=f, fill=c+(255,), stroke_width=11, stroke_fill=(0,0,0,255))
            x += f.getlength(w + ' ')
    sh = sh.filter(ImageFilter.GaussianBlur(6))
    final = Image.alpha_composite(sh, img)
    final.save(os.path.join(out, 'cap%02d.png' % s['id']))
print('ok')
