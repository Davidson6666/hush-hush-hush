# usage: render.py [ids...]  -> edit/seg/segNN.mp4 ; render.py final -> edit/goodnight_moon.mp4
import os, sys, subprocess
sys.path.insert(0, os.path.dirname(__file__))
from timeline import shots, END
P = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SEG = os.path.join(P, 'edit', 'seg'); os.makedirs(SEG, exist_ok=True)
FPS = 30
G1 = "eq=saturation=1.18:contrast=1.04:gamma=1.12"
G2C = "eq=saturation=0.95:contrast=1.05:gamma=1.1,colorbalance=bs=0.06:bm=0.05"
G3 = "colorbalance=rs=-0.06:gs=-0.05:bs=0.16:rm=0.03:gm=-0.04:bm=0.12:rh=0.04:bh=0.08,eq=saturation=0.9:contrast=1.05:brightness=0.02:gamma=1.15"
G4 = "colorchannelmixer=rr=1.05:rg=0.25:rb=0.1:gr=0.05:gg=0.55:gb=0.05:br=0.05:bg=0.08:bb=0.5,eq=contrast=1.12:saturation=1.25"
G4S = "eq=saturation=0.95:gamma=1.1,colorbalance=bs=0.05"
def grade(s):
    i, a = s['id'], s['act']
    if a == 1: return G1
    if a == 2: return G2C if i >= 21 else G1
    if a == 3: return G3
    if a == 4: return G4S if i >= 59 else G4
    return "eq=saturation=1.1" if i in (64, 65) else G1
def render(s):
    i = s['id']
    f0 = round(s['start']*FPS); f1 = round(s['end']*FPS); n = f1 - f0
    src = os.path.join(P, 'planos', 'plano%02d.mp4' % i)
    cap = os.path.join(P, 'edit', 'caps', 'cap%02d.png' % i)
    vig = "vignette=angle=PI/4.2" if i in (53, 54, 55) else "vignette=angle=PI/5.5"
    fc = ("[0:v]setpts=PTS-STARTPTS,tpad=stop_mode=clone:stop_duration=3,%s,%s,noise=alls=5:allf=t,format=yuv420p[v];"
          "[v][1:v]overlay=0:0:format=auto,format=yuv420p[o]") % (grade(s), vig)
    dst = os.path.join(SEG, 'seg%02d.mp4' % i)
    subprocess.run(['ffmpeg','-v','error','-y','-ss','0.35','-i',src,'-loop','1','-i',cap,'-filter_complex',fc,'-map','[o]',
                    '-frames:v',str(n),'-r',str(FPS),'-c:v','libx264','-preset','veryfast','-crf','18','-pix_fmt','yuv420p',dst], check=True)
    return n
args = sys.argv[1:]
if args and args[0] == 'final':
    lst = os.path.join(SEG, 'list.txt')
    with open(lst, 'w') as fh:
        for s in shots(): fh.write("file 'seg%02d.mp4'\n" % s['id'])
    out = os.path.join(P, 'edit', 'goodnight_moon.mp4')
    subprocess.run(['ffmpeg','-v','error','-y','-f','concat','-safe','0','-i',lst,'-i',os.path.join(P,'edit','mix.wav'),
                    '-map','0:v','-map','1:a','-c:v','copy','-c:a','aac','-b:a','192k','-shortest','-movflags','+faststart',out], check=True)
    print('final', out)
else:
    ids = [int(a) for a in args] if args else [s['id'] for s in shots()]
    for s in shots():
        if s['id'] in ids: print(s['id'], render(s), flush=True)
