"""Sintetiza los efectos de la consola, simples y suaves (mp3/sfx/simple/*.wav).

Onda triangular (pocos armonicos: no tapa la musica), notas cortas y ruido filtrado para
los golpes. Nada de barridos largos ni chisporroteos. El jingle de arranque (BootJingle.wav)
no sale de aqui: lo hace make_boot_jingle.py.
Solo stdlib. Luego: python -I tools/build_audio.py y rgsync audio (ver CLAUDE.md).
"""
import math
import random
import struct
import wave
from pathlib import Path

RATE = 22050
OUT = Path(__file__).resolve().parent.parent / "mp3" / "sfx" / "simple"
random.seed(3)

# Notas (Hz)
C4, D4, E4, F4, G4, A4, B4 = 261.63, 293.66, 329.63, 349.23, 392.0, 440.0, 493.88
C5, D5, E5, G5, A5, C6 = 523.25, 587.33, 659.25, 783.99, 880.0, 1046.5


def tri(f, d, vol=1.0, f_end=None, decay=4.0):
    """Nota triangular de d s (con deslizamiento opcional hasta f_end)."""
    out, ph = [], 0.0
    n = int(d * RATE)
    for i in range(n):
        u = i / n
        ff = f if f_end is None else f * (f_end / f) ** u
        ph = (ph + ff / RATE) % 1.0
        s = 4 * abs(ph - 0.5) - 1
        env = min(1.0, i / (0.004 * RATE)) * math.exp(-decay * u)
        out.append(vol * s * env)
    return out


def noise(d, vol=1.0, cutoff=0.15, decay=6.0):
    """Ruido con pasa-bajos de un polo (cutoff 0-1: mas bajo = mas sordo)."""
    out, y = [], 0.0
    n = int(d * RATE)
    for i in range(n):
        y += cutoff * (random.uniform(-1, 1) - y)
        env = min(1.0, i / (0.002 * RATE)) * math.exp(-decay * i / n)
        out.append(vol * y * 3 * env)
    return out


def seq(*notes, gap=0.0):
    """Notas una detras de otra: (f, d) o (f, d, vol)."""
    out = []
    for nt in notes:
        f, d = nt[0], nt[1]
        vol = nt[2] if len(nt) > 2 else 1.0
        out += tri(f, d, vol, decay=2.5)
        out += [0.0] * int(gap * RATE)
    return out


def mix(*parts):
    n = max(len(p) for p in parts)
    return [sum(p[i] for p in parts if i < len(p)) for i in range(n)]


SOUNDS = {
    # Interfaz
    "move": tri(880, 0.03),
    "confirm": seq((E5, 0.04), (A5, 0.06)),
    "back": seq((A5, 0.04), (E5, 0.06)),
    "error": seq((C4, 0.07), (C4, 0.09), gap=0.03),
    "map": tri(G5, 0.06),
    # Combate
    "hit": mix(noise(0.07, 0.8, 0.12), tri(150, 0.08, 0.8, 90)),
    "hurt": mix(noise(0.06, 0.5, 0.08), tri(260, 0.12, 1.0, 130)),
    "crit": mix(noise(0.10, 0.9, 0.18), tri(200, 0.14, 1.0, 80)) ,
    "miss": noise(0.08, 0.5, 0.05, 3.0),
    "flee": seq((G4, 0.05), (E4, 0.05), (C4, 0.08)),
    "guard": tri(A5, 0.07, 0.9, decay=6.0),
    "enemyDie": tri(400, 0.25, 1.0, 120, decay=3.0),
    "defeat": seq((G4, 0.18), (E4, 0.18), (C4, 0.35)),
    # Skills (por su efecto visual)
    "slash": noise(0.07, 0.8, 0.25, 5.0),
    "stab": noise(0.05, 0.8, 0.3, 7.0),
    "smash": mix(noise(0.10, 0.8, 0.08), tri(110, 0.14, 1.0, 60)),
    "fire": noise(0.18, 0.7, 0.10, 3.0),
    "ice": seq((C6, 0.04), (G5, 0.04), (E5, 0.06)),
    "bolt": mix(noise(0.08, 0.6, 0.35), tri(C6, 0.06, 0.4)),
    "fog": tri(G4, 0.18, 0.8, E4, decay=2.0),
    "aura": seq((C5, 0.05), (E5, 0.05), (G5, 0.08)),
    "heal": seq((E5, 0.05), (G5, 0.05), (C6, 0.10)),
    "debuff": seq((E4, 0.06), (C4, 0.10)),
    # Objetos y progreso
    "eat": mix(noise(0.04, 0.6, 0.1), [0.0] * int(0.08 * RATE) + noise(0.04, 0.6, 0.1)),
    "potion": seq((C5, 0.04), (E5, 0.04), (G5, 0.06)),
    "equip": mix(noise(0.03, 0.5, 0.2), tri(E4, 0.07)),
    "item": seq((G5, 0.05), (C6, 0.08)),
    "coin": seq((B4 * 2, 0.04), (E5 * 2, 0.10)),
    "upgrade": seq((C5, 0.06), (G5, 0.10)),
    "craft": mix(noise(0.03, 0.6, 0.15), [0.0] * int(0.06 * RATE) + tri(G5, 0.08)),
    "levelUp": seq((C5, 0.07), (E5, 0.07), (G5, 0.07), (C6, 0.16)),
    "discover": seq((E5, 0.06), (G5, 0.06), (C6, 0.12)),
    "door": noise(0.12, 0.6, 0.04, 4.0),
    "rest": seq((G4, 0.18), (E4, 0.18), (C4, 0.30)),
    "cartOut": tri(A4, 0.10, 1.0, A4 / 2),
    "cartIn": tri(A4 / 2, 0.10, 1.0, A4),
    "start": seq((C5, 0.06), (G5, 0.12)),
    "victory": seq((C5, 0.08), (E5, 0.08), (G5, 0.08), (C6, 0.28)),
    "chapter": seq((G4, 0.12), (C5, 0.12), (E5, 0.30)),
}


def write(name, buf):
    buf = buf + [0.0] * int(0.02 * RATE)
    peak = max(abs(v) for v in buf) or 1.0
    with wave.open(str(OUT / f"{name}.wav"), "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(b"".join(struct.pack("<h", int(v / peak * 0.9 * 32767)) for v in buf))


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    for name, buf in SOUNDS.items():
        write(name, buf)
    print(f"ok {len(SOUNDS)} efectos en {OUT}")
