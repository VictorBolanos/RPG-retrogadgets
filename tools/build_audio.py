"""Prepara el audio del gadget para importarlo en Retro Gadgets.

rgsync no sube audio: los sonidos se importan a mano en el juego. Este script convierte
las fuentes de mp3/ a OGG (44.1 kHz, como pide el juego) con los nombres que espera
el codigo (Scripts/Core/Sound.lua y el "sound" de cada CNMain.lua) y los deja en la
carpeta Import del juego, lista para el boton "Import" de la Multitool.

  python -I tools/build_audio.py            convierte lo que falte
  python -I tools/build_audio.py --force    lo convierte todo otra vez
  python -I tools/build_audio.py --out DIR  otra carpeta de salida

Necesita ffmpeg en el PATH.
  - Efectos: mono, sin el silencio del final y con un fundido corto.
  - Musica: estereo, volumen igualado (loudnorm) para que ninguna pista destaque.
"""
import argparse
import os
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MP3 = ROOT / "mp3"
DEFAULT_OUT = Path(os.path.expanduser("~")) / "Documents" / "My Games" / "Retro" / "Import" / "VOLTEX Audio"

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
}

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
}

# Silencio del final fuera (se da la vuelta, se quita el del principio y se vuelve a girar)
SFX_FILTER = ("areverse,silenceremove=start_periods=1:start_threshold=-55dB,areverse,"
              "afade=t=out:st=0:d=0.02:curve=tri,aformat=sample_rates=44100")
MUSIC_FILTER = "loudnorm=I=-20:TP=-2:LRA=11,aformat=sample_rates=44100"


def convert(src, dst, music):
    if music:
        args = ["-af", MUSIC_FILTER, "-ac", "2", "-c:a", "libvorbis", "-q:a", "3"]
    else:
        args = ["-af", SFX_FILTER, "-ac", "1", "-c:a", "libvorbis", "-q:a", "4"]
    tmp = dst.with_suffix(".tmp.ogg")
    cmd = ["ffmpeg", "-v", "error", "-y", "-i", str(src), "-map_metadata", "-1", "-vn", *args, str(tmp)]
    subprocess.run(cmd, check=True)
    os.replace(tmp, dst)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--out", type=Path, default=DEFAULT_OUT)
    ap.add_argument("--force", action="store_true")
    a = ap.parse_args()
    if not shutil.which("ffmpeg"):
        sys.exit("falta ffmpeg en el PATH")
    a.out.mkdir(parents=True, exist_ok=True)

    jobs = [(name, MP3 / "sfx" / src, False) for name, src in SFX.items()]
    jobs += [(name, MP3 / "loops" / "mp3" / src, True) for name, src in MUSIC.items()]
    missing = [str(src) for _, src, _ in jobs if not src.exists()]
    if missing:
        sys.exit("faltan fuentes:\n  " + "\n  ".join(missing))

    done = 0
    for name, src, music in jobs:
        dst = a.out / name
        if dst.exists() and not a.force and dst.stat().st_mtime >= src.stat().st_mtime:
            continue
        convert(src, dst, music)
        done += 1
        print(f"ok {name}")
    total = sum(f.stat().st_size for f in a.out.glob("*.ogg"))
    print(f"{done} convertidos, {len(jobs)} en total ({total / 1e6:.1f} MB) en {a.out}")


if __name__ == "__main__":
    main()
