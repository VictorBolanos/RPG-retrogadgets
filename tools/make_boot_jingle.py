"""Sintetiza el jingle de arranque de la consola (mp3/sfx/BootJingle.wav).

Va sincronizado con la animacion de arranque de GameController (HandleIntro):
  0.15-0.90  barrido ascendente (VOLTEX entra)
  0.90       golpe grave (aterriza)
  1.30-1.60  chisporroteo de relampago
  1.60-2.70  arpegio en cuadrada y acorde final (RPG SYSTEM)
Solo stdlib. Luego: python -I tools/build_audio.py y rgsync audio (ver CLAUDE.md).
"""
import math
import random
import struct
import wave
from pathlib import Path

RATE = 22050
DUR = 3.0
OUT = Path(__file__).resolve().parent.parent / "mp3" / "sfx" / "BootJingle.wav"
random.seed(7)
buf = [0.0] * int(RATE * DUR)


def add(t0, samples):
    i0 = int(t0 * RATE)
    for i, v in enumerate(samples):
        if i0 + i < len(buf):
            buf[i0 + i] += v


def square(f, d, vol, duty=0.5, decay=3.0, vib=0.0):
    out = []
    ph = 0.0
    for i in range(int(d * RATE)):
        t = i / RATE
        ff = f * (1 + vib * math.sin(2 * math.pi * 6 * t))
        ph = (ph + ff / RATE) % 1.0
        env = math.exp(-decay * t / d) * min(1.0, t * 200)
        out.append(vol * env * (1.0 if ph < duty else -1.0))
    return out


def sweep(f0, f1, d, vol, shape="saw"):
    out = []
    ph = 0.0
    n = int(d * RATE)
    for i in range(n):
        u = i / n
        f = f0 * (f1 / f0) ** u
        ph = (ph + f / RATE) % 1.0
        s = (2 * ph - 1) if shape == "saw" else (1.0 if ph < 0.5 else -1.0)
        out.append(vol * s * math.sin(math.pi * u) ** 0.7)
    return out


def noise(d, vol, decay=6.0, rough=1):
    out = []
    hold = 0.0
    for i in range(int(d * RATE)):
        if i % rough == 0:
            hold = random.uniform(-1, 1)
        out.append(vol * hold * math.exp(-decay * i / (d * RATE)))
    return out


def thud(f, d, vol):
    return [vol * math.sin(2 * math.pi * f * (1 - 0.6 * (i / (d * RATE))) * (i / RATE)) * math.exp(-7 * i / (d * RATE))
            for i in range(int(d * RATE))]


# Entrada: barrido ascendente
add(0.15, sweep(180, 1400, 0.75, 0.28))
# Aterrizaje
add(0.90, thud(70, 0.35, 0.9))
add(0.90, noise(0.12, 0.35, 8, 2))
# Relampago: chisporroteo + zap descendente
add(1.30, noise(0.30, 0.55, 5, 3))
add(1.30, sweep(3200, 220, 0.22, 0.35, "sq"))
add(1.47, noise(0.12, 0.4, 6, 2))
# Arpegio (Do mayor, subiendo) y acorde final
for k, f in enumerate([523.25, 659.25, 783.99, 1046.5]):
    add(1.62 + k * 0.07, square(f, 0.12, 0.22, 0.25, 4.0))
for f, duty in [(261.63, 0.5), (523.25, 0.25), (659.25, 0.25), (783.99, 0.25), (1046.5, 0.125)]:
    add(1.92, square(f, 1.05, 0.14, duty, 3.2, 0.004))

peak = max(abs(v) for v in buf) or 1.0
OUT.parent.mkdir(parents=True, exist_ok=True)
with wave.open(str(OUT), "wb") as w:
    w.setnchannels(1)
    w.setsampwidth(2)
    w.setframerate(RATE)
    w.writeframes(b"".join(struct.pack("<h", int(max(-1, min(1, v / peak * 0.95)) * 32767)) for v in buf))
print("ok", OUT)
