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

# Efectos comunes de la consola (Sound.lua). Nombre en el gadget -> fuente en mp3/sfx
SFX = {
    "SfxMove.ogg": "gb/Menu Select 2.mp3",
    "SfxConfirm.ogg": "gb/Menu Select.mp3",
    "SfxBack.ogg": "gb/Menu Back.mp3",
    "SfxError.ogg": "gb/Error 1.mp3",
    "SfxHit.ogg": "gb/Hitsound 1.mp3",
    "SfxHurt.ogg": "gb/Hitsound 3.mp3",
    "SfxCrit.ogg": "gb/Power Hit.mp3",
    "SfxMiss.ogg": "gb/Swing 1.mp3",
    "SfxFlee.ogg": "gb/Swing Hollow.mp3",
    "SfxGuard.ogg": "gb/Blocked.mp3",
    "SfxEnemyDie.ogg": "gb/Death Sound 2.mp3",
    "SfxDefeat.ogg": "gb/Death Sound 4.mp3",
    "SfxSlash.ogg": "gb/Clean Cut.mp3",
    "SfxStab.ogg": "gb/Cut.mp3",
    "SfxSmash.ogg": "gb/Low Thud.mp3",
    "SfxFire.ogg": "gb/Charge1.mp3",
    "SfxIce.ogg": "gb/Underwater Shoot.mp3",
    "SfxBolt.ogg": "gb/Electrocuted 1.mp3",
    "SfxFog.ogg": "gb/Squel 2.mp3",
    "SfxAura.ogg": "gb/Chant1.mp3",
    "SfxHeal.ogg": "gb/Buff Up.mp3",
    "SfxDebuff.ogg": "gb/Squel 1.mp3",
    "SfxEat.ogg": "gb/Eat.mp3",
    "SfxPotion.ogg": "gb/Charge 2.mp3",
    "SfxEquip.ogg": "gb/Item Drop.mp3",
    "SfxItem.ogg": "gb/Item Get.mp3",
    "SfxLevelUp.ogg": "gb/Level Up.mp3",
    "SfxCoin.ogg": "retro/Pickup Coin.wav",
    "SfxUpgrade.ogg": "retro/upgrade.wav",
    "SfxDiscover.ogg": "retro/discovery new item.wav",
    "SfxDoor.ogg": "retro/door open.wav",
    "SfxRest.ogg": "retro/boost.wav",
    "SfxMap.ogg": "retro/scan.wav",
    "SfxCartIn.ogg": "retro/computer(turn on).wav",
    "SfxCartOut.ogg": "retro/computer(turn off).wav",
    "SfxCraft.ogg": "retro/air or hydro cilinder 1.wav",
    "SfxVictory.ogg": "Fx 2.mp3",
    "SfxChapter.ogg": "Fx 3.mp3",
    "SfxStart.ogg": "Fx 1.mp3",
    "SfxBoot.ogg": "BootJingle.wav",
}

# Efectos a SFX_RATE_HI: los que tienen mas energia por encima de 5 kHz (medido con
# highpass + volumedetect: menos de 11 dB de diferencia con el total) y la moneda.
SFX_HI = {"SfxBoot.ogg", "SfxGuard.ogg", "SfxBolt.ogg", "SfxRest.ogg", "SfxDebuff.ogg", "SfxDiscover.ogg",
          "SfxSlash.ogg", "SfxStab.ogg", "SfxLevelUp.ogg", "SfxItem.ogg", "SfxCoin.ogg"}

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


def sfx_filter(src, rate):
    trim = ("aformat=channel_layouts=mono,"
            "areverse,silenceremove=start_periods=1:start_threshold=-55dB,areverse,"
            "afade=t=out:st=0:d=0.02:curve=tri")
    gain = -1.0 - peak_db(src, trim)            # pico a -1 dBFS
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
