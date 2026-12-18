# Builds edit/mix.wav: narration + music box + drones + sfx, following tools/timeline.py
import numpy as np, subprocess, math, sys, os
from scipy.signal import butter, sosfilt
sys.path.insert(0, os.path.dirname(__file__))
from timeline import shots, ACT_OFF, END
SR = 48000
P = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
rng = np.random.default_rng(7)
def tt(d): return np.arange(int(d*SR))/SR
def noise(d): return rng.standard_normal(int(d*SR))
def bp(x, lo, hi, o=2): return sosfilt(butter(o, [lo, hi], btype='band', fs=SR, output='sos'), x)
def lp(x, f, o=2): return sosfilt(butter(o, f, btype='low', fs=SR, output='sos'), x)
def hp(x, f, o=2): return sosfilt(butter(o, f, btype='high', fs=SR, output='sos'), x)
def env(d, a=0.005, r=None, k=None):
    t = tt(d); e = np.minimum(1, t/max(a,1e-4))
    if k is not None: e *= np.exp(-t*k)
    if r is not None: e *= np.clip((d - t)/r, 0, 1)
    return e
def norm(x, p=1.0): m = np.max(np.abs(x)) + 1e-9; return x/m*p
def load(path):
    raw = subprocess.run(['ffmpeg','-v','error','-i',path,'-f','f32le','-ac','1','-ar',str(SR),'-'], capture_output=True).stdout
    return np.frombuffer(raw, np.float32).astype(np.float64)
N = int((END + 0.5)*SR)
VO = np.zeros(N); MU = np.zeros(N); FX = np.zeros(N)
def put(buf, t0, x, g=1.0):
    i = int(t0*SR)
    if i < 0: x = x[-i:]; i = 0
    j = min(N, i + len(x)); buf[i:j] += x[:j-i]*g
# ---------- narration ----------
for a in range(1, 6):
    v = load(os.path.join(P, 'voice', 'ato%d.mp3' % a))
    if a == 4:
        cut = int(37.3*SR)
        g = v[int(36.1*SR):int(37.2*SR)]
        put(VO, ACT_OFF[4], v[:cut])
        put(VO, ACT_OFF[4] + 37.3 + 1.0, v[cut:])
        # echo on GOODNIGHT
        for k, d in enumerate([0.28, 0.56, 0.84, 1.12]):
            put(VO, ACT_OFF[4] + 36.1 + d, lp(g, 3500), 0.45*(0.6**k))
    else:
        put(VO, ACT_OFF[a], v)
# ---------- instruments ----------
def mbox_note(f, d=1.6, g=1.0):
    t = tt(d)
    x = (np.sin(2*np.pi*f*t)*np.exp(-t*3.2) + 0.45*np.sin(2*np.pi*2.0*f*t)*np.exp(-t*5) +
         0.25*np.sin(2*np.pi*3.01*f*t)*np.exp(-t*8) + 0.12*np.sin(2*np.pi*4.2*f*t)*np.exp(-t*12))
    x *= np.minimum(1, t/0.002)
    return x*g
NOTE = lambda n: 440*2**((n-69)/12)
# original lullaby-ish phrase (MIDI, beats)
MEL = [(76,1),(79,1),(84,2),(83,1),(81,1),(79,2),(76,1),(77,1),(79,2),(74,2),(76,1),(79,1),(84,2),(86,1),(84,1),(83,2),(79,1),(81,1),(79,2),(72,2)]
BASS = [48,55,53,55,48,55,47,48]
def music_box(dur, beat=0.34, shift=0, wobble=0.0, seed=0):
    x = np.zeros(int(dur*SR)+SR*2)
    t = 0.0; i = 0; b = 0
    while t < dur:
        n, bl = MEL[i % len(MEL)]
        f = NOTE(n + shift)
        if wobble: f *= 2**((math.sin(t*3.3+seed)*wobble)/12)
        y = mbox_note(f)
        j = int(t*SR); x[j:j+len(y)] += y[:len(x)-j]
        if i % 2 == 0:
            bn = BASS[(i//2) % len(BASS)]
            yb = mbox_note(NOTE(bn + shift), 1.8, 0.5)
            x[j:j+len(yb)] += yb[:len(x)-j]
        t += bl*beat; i += 1
    x = x[:int(dur*SR)]
    fade = np.minimum(1, tt(dur)/0.3)
    return norm(x, 0.5)*fade
def drone(dur, f=55, bright=600, g=1.0):
    t = tt(dur)
    x = (np.sin(2*np.pi*f*t) + 0.6*np.sin(2*np.pi*f*1.006*t) + 0.4*np.sin(2*np.pi*f*1.5*t) + 0.3*np.sin(2*np.pi*f*0.5*t))
    x += 0.4*lp(noise(dur), bright)
    x *= 0.8 + 0.2*np.sin(2*np.pi*0.13*t)
    return norm(x, 0.5)*g
def bell(f=220, d=4.0):
    t = tt(d)
    parts = [(1,1,0.9),(2.0,0.6,1.4),(2.76,0.5,1.8),(4.07,0.3,2.6),(5.4,0.2,3.5),(0.5,0.5,0.6)]
    x = sum(a*np.sin(2*np.pi*f*r*t)*np.exp(-t*k) for r,a,k in parts)
    return norm(x*np.minimum(1, t/0.003), 0.9)
def chime(f=1320): return norm(mbox_note(f, 1.4) + mbox_note(f*1.5, 1.4, 0.6), 0.6)
def tick(): return norm(hp(noise(0.03), 2500)*env(0.03, 0.001, k=180), 0.6)
def ticktock(d, rate=1.0, g=1.0):
    x = np.zeros(int(d*SR)); k = 0; t = 0
    while t < d:
        y = tick() * (1.0 if k % 2 == 0 else 0.7)
        if k % 2: y = lp(y, 2000)*2
        j = int(t*SR); x[j:j+len(y)] += y[:len(x)-j]; t += 0.5/rate; k += 1
    return x*g
def knock(): t = tt(0.18); return norm(lp(noise(0.18), 900)*np.exp(-t*40) + np.sin(2*np.pi*95*t)*np.exp(-t*30), 0.9)
def knocks(times, g=1.0):
    d = max(times) + 0.3; x = np.zeros(int(d*SR))
    for s in times: y = knock(); j = int(s*SR); x[j:j+len(y)] += y[:len(x)-j]
    return x*g
def whoosh(d=0.6, rev=False):
    t = tt(d); e = np.sin(np.pi*t/d)**2
    x = bp(noise(d), 300, 3000)*e
    return norm(x[::-1] if rev else x, 0.6)
def boom(d=2.5, f=40):
    t = tt(d); x = np.sin(2*np.pi*f*t*(1 - 0.3*t/d))*np.exp(-t*1.6) + 0.6*lp(noise(d), 200)*np.exp(-t*2.5)
    return norm(x*np.minimum(1, t/0.01), 1.0)
def impact(): return boom(1.2, 55)
def pop(): t = tt(0.08); return norm(bp(noise(0.08), 600, 4000)*np.exp(-t*70), 0.8)
def plim(): return norm(mbox_note(1760, 0.9) + mbox_note(2637, 0.9, 0.5), 0.6)
def boop(): t = tt(0.25); return norm(np.sin(2*np.pi*(660 - 200*t)*t)*np.exp(-t*12), 0.5)
def brake(): t = tt(0.7); return norm(bp(noise(0.7), 2500, 5000)*np.exp(-t*3)*(0.6+0.4*np.sin(2*np.pi*31*t)), 0.35)
def howl(d=1.3):
    t = tt(d); f = 520 + 260*np.sin(np.pi*t/d) + 12*np.sin(2*np.pi*6*t)
    ph = 2*np.pi*np.cumsum(f)/SR
    x = (np.sin(ph) + 0.3*np.sin(2*ph))*np.sin(np.pi*t/d)**0.6
    return norm(x, 0.45)
def wind(d, g=1.0):
    t = tt(d); x = bp(noise(d), 200, 900)*(0.6 + 0.4*np.sin(2*np.pi*0.25*t + 1))
    return norm(x, 0.4)*g*np.minimum(1, t/0.5)*np.clip((d - t)/0.5, 0, 1)
def creak(d=1.4, f0=180, f1=120):
    t = tt(d); f = np.linspace(f0, f1, len(t)); ph = 2*np.pi*np.cumsum(f)/SR
    x = np.sign(np.sin(ph))*0.5 + np.sin(ph*3.1)*0.3
    x = bp(x, 300, 2500)*(0.4 + 0.6*np.abs(np.sin(2*np.pi*7*t)))*np.sin(np.pi*t/d)
    return norm(x, 0.4)
def paper(d=0.35): t = tt(d); return norm(bp(noise(d), 1500, 7000)*np.sin(np.pi*t/d), 0.35)
def buzz(d):
    t = tt(d); x = np.sign(np.sin(2*np.pi*60*t))*0.3 + 0.2*np.sin(2*np.pi*120*t)
    gate = (np.sin(2*np.pi*7.3*t) + np.sin(2*np.pi*3.1*t) > -0.4).astype(float)
    return norm(lp(x*gate, 2500), 0.35)
def alarm(d):
    t = tt(d); x = np.sign(np.sin(2*np.pi*2100*t))*((t*8) % 1 < 0.5)
    return norm(lp(x, 4000), 0.35)
def heartbeat(n=3):
    x = np.zeros(int((n*0.8+0.5)*SR))
    for k in range(n):
        for off, g in ((0, 1.0), (0.22, 0.7)):
            y = boom(0.35, 48)*g; j = int((k*0.8 + off)*SR); x[j:j+len(y)] += y[:len(x)-j]
    return norm(x, 0.9)
def hum(d, f=110): t = tt(d); return norm((np.sin(2*np.pi*f*t) + 0.5*np.sin(2*np.pi*f*2.01*t) + 0.3*lp(noise(d), 400))*np.minimum(1, t/0.4), 0.5)
def padd(a, b):
    n = max(len(a), len(b)); x = np.zeros(n); x[:len(a)] += a; x[:len(b)] += b; return x
def slam(): return norm(padd(impact()[:int(0.6*SR)], knock()*0.5), 0.9)
def whispers(d):
    t = tt(d); x = bp(noise(d), 1800, 6000)
    am = np.clip(np.sin(2*np.pi*4.5*t) + 0.6*np.sin(2*np.pi*7.1*t + 1), 0, None)
    return norm(x*am, 0.25)
def steps(d, rate=4.0):
    x = np.zeros(int(d*SR)); t = 0
    while t < d: y = lp(knock(), 500)*0.5; j = int(t*SR); x[j:j+len(y)] += y[:len(x)-j]; t += 1/rate
    return x
def truck_door(): return norm(padd(slam(), np.concatenate([np.zeros(int(0.05*SR)), bp(noise(0.3), 800, 3000)*env(0.3, 0.001, k=15)*0.3])), 0.9)
def scratch(): t = tt(0.35); f = 900*np.exp(-t*6); ph = 2*np.pi*np.cumsum(f)/SR; return norm(bp(noise(0.35), 500, 4000)*np.abs(np.sin(ph)), 0.5)
def engine(d): t = tt(d); x = np.sign(np.sin(2*np.pi*(38 - 10*t/d)*t))*0.4 + 0.3*lp(noise(d), 300); return norm(lp(x, 600)*np.clip((d - t)/0.8, 0, 1), 0.5)
# ---------- music bed ----------
put(MU, 0.9, music_box(21.7), 0.55)                    # act 1 until 'nobody asks why'
put(MU, 26.7, mbox_note(NOTE(36), 3.5, 1.0), 0.6)     # one low note
mb2 = music_box(21.0, beat=0.40, shift=-5)            # act 2, darker
mb2 *= np.linspace(1.0, 0.55, len(mb2))
put(MU, 30.5, mb2, 0.45)                              # cut at 'stopped waving'
put(MU, 59.15, drone(50.7, 55, 500, 0.55)*np.minimum(1, tt(50.7)/3))
d4 = drone(35.9, 49, 1200, 1.0) * np.linspace(0.6, 1.0, int(35.9*SR))
put(MU, 109.88, d4, 0.8)
put(MU, 109.88 + 27.4, music_box(1.7, beat=0.3, shift=-3, wobble=1.2), 0.5)
put(MU, 148.4, drone(9.0, 41, 300, 0.4)*np.clip((9.0 - tt(9.0))/3, 0, 1), 0.6)
put(MU, 157.7, music_box(13.2), 0.5)
put(MU, 161.8, mbox_note(NOTE(36), 3.0, 1.0), 0.5)
# ---------- sfx by shot-local time (global = start + t + 0.15) ----------
ST = {s['id']: s['start'] for s in shots()}
def fx(sid, t, x, g=1.0): put(FX, ST[sid] + t + 0.15, x, g)
put(FX, 0.0, wind(30, 0.6), 0.35)
fx(2, 0.2, chime(), 0.6)
fx(3, 0.0, ticktock(1.4, 1.0), 0.5); fx(3, 1.4, bell(196), 0.85)
fx(4, -0.3, brake(), 0.6); fx(4, 0.35, boop(), 0.6)
fx(5, 0.3, plim(), 0.6)
fx(6, 0.3, howl(), 0.7)
for k in range(5): fx(7, 0.05 + k*0.84, tick(), 0.9)
fx(8, 0.25, whoosh(0.5), 0.6); fx(8, 0.4, hp(noise(3.2), 1500)*0.08*np.minimum(1, tt(3.2)/0.2))
fx(9, -0.1, bp(noise(1.3), 200, 1200)*0.08)
fx(10, 0.55, scratch(), 0.8); fx(10, 0.62, whoosh(0.3), 0.5)
fx(11, 0.0, ticktock(2.0, 1.0), 0.7)
fx(13, 0.1, truck_door(), 0.6)
fx(14, 1.45, pop(), 0.9)
fx(15, 0.2, steps(2.0), 0.5)
fx(16, 0.0, whispers(3.5), 0.8)
fx(20, 0.35, whoosh(0.4), 0.7)
fx(21, 1.3, boom(1.5, 45), 0.5)
fx(22, 0.4, creak(2.0), 0.6)
fx(23, -0.1, alarm(1.4), 0.6)
fx(24, 0.0, buzz(1.8), 0.6)
fx(26, 0.0, hum(2.4, 55), 0.4)
put(FX, ST[27], wind(10.5, 1.0), 0.35)
fx(29, 0.4, mbox_note(NOTE(96), 2.0), 0.3)
fx(30, 0.5, creak(1.0, 220, 150), 0.6)
fx(31, 0.9, bell(196), 0.75)
for k in range(4): fx(32, k*0.98, creak(0.6, 160, 140), 0.5)
for k in range(14): fx(33, 0.05 + (k+1)*0.17, paper(0.3), 0.7)
fx(34, 0.0, paper(1.5), 0.5)
fx(35, 0.0, impact(), 0.9)
fx(36, 0.0, ticktock(2.8, 1.0, 1.6), 0.9)
fx(37, 0.2, knocks([0, 0.32, 0.64]), 1.0)
fx(38, 0.0, knocks([k*0.26 for k in range(11)]), 0.8)
fx(39, 0.0, knocks([k*0.26 for k in range(8)]), 0.9)
fx(40, 0.0, knocks([k*0.22 for k in range(13)]), 1.0)
fx(41, -0.1, knocks([0, 0.22]), 1.0); fx(41, 0.25, whoosh(0.35), 0.8)
fx(42, 0.3, boom(3.0, 34), 1.0)
fx(43, 0.4, heartbeat(3), 0.9)
fx(44, 0.0, hum(2.6, 82), 0.7)
fx(45, 0.0, whoosh(2.4, rev=True), 0.7)
fx(46, -0.2, creak(1.0, 90, 60), 0.8)
fx(47, -0.1, knocks([0, 0.15, 0.3]), 0.7)
put(FX, ST[49], wind(3.2, 1.0), 0.6)
fx(50, 0.4, boom(3.0, 30), 1.0); fx(50, 0.6, lp(noise(2.4), 400)*0.25)
fx(51, 0.0, knocks([0.1, 0.5, 0.8, 1.3]), 0.5)
fx(52, 0.0, hum(2.4, 41), 0.8)
fx(53, 0.0, whoosh(1.5), 0.5)
fx(56, 0.45, slam(), 0.8)
fx(59, 0.45, impact(), 0.8); fx(59, 0.5, pop(), 0.8)
fx(60, 0.6, boom(2.5, 38), 1.0)
fx(61, 0.8, bell(196), 0.75)
fx(64, -0.3, engine(2.8), 0.6); fx(64, 2.4, brake(), 0.4)
fx(65, 1.15, pop(), 0.9)

def growl(d, f=38):
    t = tt(d); ph = 2*np.pi*np.cumsum(f*(1 + 0.08*np.sin(2*np.pi*0.7*t)))/SR
    saw = 2*((ph/(2*np.pi)) % 1) - 1
    x = lp(saw, 260)*(0.6 + 0.4*np.abs(np.sin(2*np.pi*3.3*t))) + 0.5*lp(noise(d), 120)
    return norm(x*np.minimum(1, t/0.4)*np.clip((d - t)/0.6, 0, 1), 0.8)
def squelch(d=0.7):
    t = tt(d); f = 300*np.exp(-t*4) + 80; ph = 2*np.pi*np.cumsum(f)/SR
    x = bp(noise(d), 150, 1200)*(0.5 + 0.5*np.sin(ph))*np.exp(-t*3)
    return norm(x, 0.7)
fx(42, 0.3, squelch(1.2), 0.9); fx(42, 0.2, growl(3.0), 0.9)
fx(43, 0.7, squelch(0.6), 1.0); fx(43, 0.0, growl(3.0, 34), 0.8)
fx(52, 0.0, growl(2.6, 30), 0.9)
fx(56, 0.6, growl(3.4, 32), 0.8)
fx(58, 0.5, squelch(0.8), 0.7); fx(58, 1.35, squelch(1.4), 0.8)
# ---------- mix: duck music/fx under voice ----------
venv = np.abs(VO); k = int(0.25*SR)
venv = np.convolve(venv, np.ones(k)/k, mode='same')
duck = 1 - 0.45*np.clip(venv/ (np.max(venv)*0.15 + 1e-9), 0, 1)
mix = VO*1.0 + MU*0.55*duck + FX*0.6*(0.6 + 0.4*duck)
mix = np.tanh(mix*1.1)/1.1
st = np.stack([mix, mix], 1).astype(np.float32)
os.makedirs(os.path.join(P, 'edit'), exist_ok=True)
raw = os.path.join(P, 'edit', 'mix_raw.wav')
import wave
with wave.open(raw, 'wb') as w:
    w.setnchannels(2); w.setsampwidth(2); w.setframerate(SR)
    w.writeframes((np.clip(st, -1, 1)*32767).astype(np.int16).tobytes())
print("ok", len(mix)/SR)
