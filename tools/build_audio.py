"""Prepara el audio del gadget: convierte las fuentes de mp3/ a sonido lo-fi de 8 bits.

Estilo Game Boy: todo en MONO, a baja frecuencia (11025 Hz; algunos efectos a 16000 Hz
para que no suenen sucios) y cuantizado a 8 bits (256 niveles). El volumen se normaliza
antes de cuantizar, para que el cuantizado no se coma las partes suaves, y un limitador
evita el clipping. Los archivos salen con los nombres que espera el codigo
(Scripts/Core/Sound.lua y el "sound" de cada CNMain.lua) en la carpeta Import del juego.

Despues, rgsync los mete en el gadget (sin la Multitool):
  tools\\rgsync.cmd audio "<VOLTEX Audio>\\C1Mus*.ogg" --folder Audio/Music
  tools\\rgsync.cmd audio "<VOLTEX Audio>\\Sfx*.ogg" --folder Audio/Sfx

  python -I tools/build_audio.py              convierte lo que falte
  python -I tools/build_audio.py --force      lo convierte todo otra vez
  python -I tools/build_audio.py --out DIR    otra carpeta de salida
  python -I tools/build_audio.py --only C1MusTown.ogg --rate 16000 --out DIR
                                              una pista suelta, a otra frecuencia (pruebas)

Necesita ffmpeg en el PATH.
  - Efectos: sin el silencio del final, con un fundido corto y normalizados a pico.
  - Musica: pasa-bajos de 4,5 kHz, volumen igualado (loudnorm) entre pistas y recortada
    a un bucle de MUSIC_LOOP segundos: los LOOP_XFADE segundos siguientes al corte se
    mezclan en fundido con el principio, para que al repetirse (PlayLoop) no se note el salto.
    Dentro del gadget el audio va sin comprimir (4 bytes por muestra): 60 s a 11025 Hz
    son unos 2,6 MB por pista.
"""
import argparse
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MP3 = ROOT / "mp3"
DEFAULT_OUT = Path(os.path.expanduser("~")) / "Documents" / "My Games" / "Retro" / "Import" / "VOLTEX Audio"

MUSIC_RATE = 11025      # Hz de la musica
SFX_RATE = 11025        # Hz de los efectos
SFX_RATE_HI = 16000     # Hz de los efectos con mucho agudo (golpes, cortes, monedas)
MUSIC_LOWPASS = 4500    # Hz del pasa-bajos de la musica
MUSIC_LOOP = 60         # segundos de cada pista (0 = entera, sin bucle)
LOOP_XFADE = 2          # segundos del fundido cruzado del bucle

# Efectos comunes de la consola (Sound.lua). Nombre en el gadget -> fuente en mp3/sfx.
# Salen de tools/make_simple_sfx.py (simples y suaves, para no tapar la musica); el
# jingle de arranque, de make_boot_jingle.py.
SFX = {
    "SfxMove.ogg": "simple/move.wav",
    "SfxConfirm.ogg": "simple/confirm.wav",
    "SfxBack.ogg": "simple/back.wav",
    "SfxError.ogg": "simple/error.wav",
    "SfxHit.ogg": "simple/hit.wav",
    "SfxHurt.ogg": "simple/hurt.wav",
    "SfxCrit.ogg": "simple/crit.wav",
    "SfxMiss.ogg": "simple/miss.wav",
    "SfxFlee.ogg": "simple/flee.wav",
    "SfxGuard.ogg": "simple/guard.wav",
    "SfxEnemyDie.ogg": "simple/enemyDie.wav",
    "SfxDefeat.ogg": "simple/defeat.wav",
    "SfxSlash.ogg": "simple/slash.wav",
    "SfxStab.ogg": "simple/stab.wav",
    "SfxSmash.ogg": "simple/smash.wav",
    "SfxFire.ogg": "simple/fire.wav",
    "SfxIce.ogg": "simple/ice.wav",
    "SfxBolt.ogg": "simple/bolt.wav",
    "SfxFog.ogg": "simple/fog.wav",
    "SfxAura.ogg": "simple/aura.wav",
    "SfxHeal.ogg": "simple/heal.wav",
    "SfxDebuff.ogg": "simple/debuff.wav",
    "SfxEat.ogg": "simple/eat.wav",
    "SfxPotion.ogg": "simple/potion.wav",
    "SfxEquip.ogg": "simple/equip.wav",
    "SfxItem.ogg": "simple/item.wav",
    "SfxLevelUp.ogg": "simple/levelUp.wav",
    "SfxCoin.ogg": "simple/coin.wav",
    "SfxUpgrade.ogg": "simple/upgrade.wav",
    "SfxDiscover.ogg": "simple/discover.wav",
    "SfxDoor.ogg": "simple/door.wav",
    "SfxRest.ogg": "simple/rest.wav",
    "SfxMap.ogg": "simple/map.wav",
    "SfxCartIn.ogg": "simple/cartIn.wav",
    "SfxCartOut.ogg": "simple/cartOut.wav",
    "SfxCraft.ogg": "simple/craft.wav",
    "SfxVictory.ogg": "simple/victory.wav",
    "SfxChapter.ogg": "simple/chapter.wav",
    "SfxStart.ogg": "simple/start.wav",
    "SfxBoot.ogg": "BootJingle.wav",
}

# Efectos a SFX_RATE_HI (los simples suenan bien a SFX_RATE).
SFX_HI = {"SfxBoot.ogg"}

# Musica del cartucho 1 (C1Main.sound). Nombre en el gadget -> fuente en mp3/loops/mp3
MUSIC = {
    "C1MusTitle.ogg": "1. Dawn of Blades.mp3",
    "C1MusSewers.ogg": "11. Whispers in the Fog.mp3",
    "C1MusTown.ogg": "22. Banners in the Wind.mp3",
    "C1MusTavern.ogg": "9. The Old Tavern.mp3",
    "C1MusCrypt.ogg": "7. Chant of the Fallen.mp3",
    "C1MusShop.ogg": "28. Tales of the Hearth.mp3",
    "C1MusBattle.ogg": "24. Blood and Honor.mp3",
    "C1MusBoss.ogg": "5. Riders of the Storm.mp3",
    "C1MusGameOver.ogg": "20. Lament of Kings.mp3",
    # Whisperwood (capitulo 2)
    "C1MusForest.ogg": "13. The Forgotten Grove.mp3",
    "C1MusHermit.ogg": "30. The Hidden Glade.mp3",
    "C1MusMire.ogg": "18. The Dark Moor.mp3",
    "C1MusCamp.ogg": "19. Call of the Raven.mp3",
    "C1MusHeart.ogg": "26. Echoes of Eternity.mp3",
    # Ironhollow (capitulo 3)
    "C1MusMines.ogg": "12. March of Iron.mp3",
    "C1MusGas.ogg": "29. Arcane Whispers.mp3",
    "C1MusSmelter.ogg": "16. Silent Citadel.mp3",
    "C1MusHarrow.ogg": "27. The Broken Crown.mp3",
}

# Cuantizado a 8 bits: aformat a u8 (256 niveles, sin dither) y de vuelta a float para el
# codificador. El OGG se codifica con calidad alta para conservar el grano de los 8 bits.
CRUSH = "aformat=sample_fmts=u8,aformat=sample_fmts=flt"
LIMIT = "alimiter=limit=0.94:level=disabled"
OGG = ["-c:a", "libvorbis", "-q:a", "7"]


def peak_db(src, pre):
    """Pico (dBFS) de la fuente tras el filtro pre (para normalizar los efectos)."""
    out = subprocess.run(["ffmpeg", "-v", "info", "-i", str(src), "-af", pre + ",volumedetect", "-f", "null", "-"],
                         capture_output=True, text=True).stderr
    m = re.search(r"max_volume: (-?[\d.]+) dB", out)
    return float(m.group(1)) if m else 0.0


def duration(src):
    out = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", str(src)],
                         capture_output=True, text=True).stdout.strip()
    return float(out or 0)


def music_filter(src, rate):
    """Grafo de filtros de la musica (entrada [0:a], salida [out])."""
    base = ",".join([
        "aformat=channel_layouts=mono",
        f"lowpass=f={MUSIC_LOWPASS},lowpass=f={MUSIC_LOWPASS}",
        "loudnorm=I=-16:TP=-1.5:LRA=7",          # sube lo suave, para que el cuantizado no lo coma
        f"aresample={rate}",
    ])
    L, X = MUSIC_LOOP, LOOP_XFADE
    if not L or duration(src) < L + X:
        return f"[0:a]{base},{LIMIT},{CRUSH}[out]"
    # Bucle: delante va el principio [0, X) entrando en fundido, mezclado con lo que sigue
    # al corte [L, L+X) saliendo; detras, el cuerpo [X, L). Al acabar el cuerpo (en L)
    # sigue justo ese trozo, y el fundido acaba en X, donde empieza el cuerpo.
    return ";".join([
        f"[0:a]{base},atrim=0:{L + X},asetpts=PTS-STARTPTS,asplit=3[a][b][c]",
        f"[a]atrim={X}:{L},asetpts=PTS-STARTPTS[body]",
        f"[b]atrim=0:{X},asetpts=PTS-STARTPTS,afade=t=in:d={X}:curve=qsin[head]",
        f"[c]atrim={L}:{L + X},asetpts=PTS-STARTPTS,afade=t=out:d={X}:curve=qsin[tail]",
        "[head][tail]amix=inputs=2:normalize=0:duration=shortest[xf]",
        f"[xf][body]concat=n=2:v=0:a=1,{LIMIT},{CRUSH}[out]",
    ])


def mean_db(src, pre):
    """Volumen medio (dBFS) de la fuente tras el filtro pre."""
    out = subprocess.run(["ffmpeg", "-v", "info", "-i", str(src), "-af", pre + ",volumedetect", "-f", "null", "-"],
                         capture_output=True, text=True).stderr
    m = re.search(r"mean_volume: (-?[\d.]+) dB", out)
    return float(m.group(1)) if m else -99.0


def sfx_trim_gain(src):
    """Filtro de recorte de un efecto y la ganancia que lleva su pico a -1 dBFS."""
    # Quita el silencio del final y suaviza los ultimos 20 ms (contra el clic). Las dos cosas
    # se hacen con el audio al reves: un afade=t=out con st=0 silenciaria todo tras 20 ms.
    trim = ("aformat=channel_layouts=mono,"
            "areverse,silenceremove=start_periods=1:start_threshold=-55dB,"
            "afade=t=in:d=0.02:curve=tri,areverse")
    gain = -1.0 - peak_db(src, trim)            # pico a -1 dBFS
    return trim, gain


def sfx_filter(src, rate):
    trim, gain = sfx_trim_gain(src)
    return ",".join([trim, f"volume={gain:.2f}dB", f"aresample={rate}", LIMIT, CRUSH])


def convert(src, dst, music, rate):
    if music:
        af = ["-filter_complex", music_filter(src, rate), "-map", "[out]"]
    else:
        af = ["-af", sfx_filter(src, rate)]
    tmp = dst.with_suffix(".tmp.ogg")
    cmd = ["ffmpeg", "-v", "error", "-y", "-i", str(src), "-map_metadata", "-1",
           *af, "-ac", "1", "-ar", str(rate), *OGG, str(tmp)]
    subprocess.run(cmd, check=True)
    # Comprobacion: el resultado no puede quedar mudo ni durar mucho menos que la fuente
    peak = peak_db(tmp, "anull")
    if peak < -20:
        tmp.unlink(missing_ok=True)
        sys.exit(f"{dst.name}: sale casi mudo ({peak:.1f} dB); revisa los filtros")
    if not music:
        # Volumen medio: el del resultado ha de parecerse al de la fuente (con su ganancia).
        # Si un filtro silencia una parte, la media cae muchos dB.
        trim, gain = sfx_trim_gain(src)
        expected = mean_db(src, trim) + gain
        got = mean_db(tmp, "anull")
        if got < expected - 6:
            tmp.unlink(missing_ok=True)
            sys.exit(f"{dst.name}: volumen medio {got:.1f} dB, se esperaba ~{expected:.1f}; revisa los filtros")
    os.replace(tmp, dst)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--out", type=Path, default=DEFAULT_OUT)
    ap.add_argument("--force", action="store_true")
    ap.add_argument("--only", nargs="+", metavar="NOMBRE", help="solo estos (p. ej. C1MusTown.ogg)")
    ap.add_argument("--rate", type=int, help="frecuencia para todo lo que se convierta (pruebas)")
    a = ap.parse_args()
    if not shutil.which("ffmpeg"):
        sys.exit("falta ffmpeg en el PATH")
    a.out.mkdir(parents=True, exist_ok=True)

    jobs = [(n, MP3 / "sfx" / s, False, SFX_RATE_HI if n in SFX_HI else SFX_RATE) for n, s in SFX.items()]
    jobs += [(n, MP3 / "loops" / "mp3" / s, True, MUSIC_RATE) for n, s in MUSIC.items()]
    if a.only:
        unknown = set(a.only) - {j[0] for j in jobs}
        if unknown:
            sys.exit("no existen: " + ", ".join(sorted(unknown)))
        jobs = [j for j in jobs if j[0] in a.only]
    missing = [str(src) for _, src, _, _ in jobs if not src.exists()]
    if missing:
        sys.exit("faltan fuentes:\n  " + "\n  ".join(missing))

    done = 0
    for name, src, music, rate in jobs:
        rate = a.rate or rate
        dst = a.out / name
        if dst.exists() and not a.force and dst.stat().st_mtime >= max(src.stat().st_mtime, Path(__file__).stat().st_mtime):
            continue
        convert(src, dst, music, rate)
        done += 1
        print(f"ok {name}  ({rate} Hz)")
    total = sum(f.stat().st_size for f in a.out.glob("*.ogg"))
    print(f"{done} convertidos, {len(jobs)} en total ({total / 1e6:.1f} MB de OGG) en {a.out}")


if __name__ == "__main__":
    main()
