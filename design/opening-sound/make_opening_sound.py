"""Makes the sound of the opening from the takes of VSCO 2 CE (README.md)."""

import re
import subprocess
import sys
from concurrent.futures import ThreadPoolExecutor
from fractions import Fraction
from pathlib import Path
from urllib.parse import quote
from urllib.request import urlretrieve

import numpy as np
from scipy.io import wavfile
from scipy.signal import butter, fftconvolve, resample_poly, sosfilt

SOURCE = "https://raw.githubusercontent.com/sgossner/VSCO-2-CE/master/"
TAKES = {
    "bass_drum": "VSCO 1 Percussion/drums/bass/bdrum_ff_1.wav",
    "bass_drum_muted": "VSCO 1 Percussion/drums/bass/bdrum_muted_ff_1.wav",
    "bass_drum_hard": "Percussion/BDrumNewhit_v7_rr1_Sum.wav",
    "timpani": "Percussion/Timpani/Timpani1_Hit_v3_rr1_Sum.wav",
    "timpani_roll": "Percussion/Timpani/Rolls/Timpani1_Roll_v3_rr1_Sum.wav",
    "cymbal": "Percussion/susCymb1-hit_pp_rr1.wav",
    "cymbal_rise": "Percussion/susCymb1-cresc-Short_v1.wav",
    "cymbal_roll": "VSCO 1 Percussion/varMetal/Cymbals/susp/susp_hit_softmall_roll2_cresc.wav",
    "piano_low": "Keys/Upright Piano/Player_dyn3_rr1_002.wav",
    "piano_mid": "Keys/Upright Piano/Player_dyn3_rr1_008.wav",
    "piano_soft": "Keys/Upright Piano/Player_dyn2_rr1_014.wav",
    "harp_d4": "Strings/Harp/KSHarp_D4_mf.wav",
    "harp_d6": "Strings/Harp/KSHarp_D6_mf.wav",
    "bass": "Strings/Solo Contrabass/SusVib/BKCtbss_SusVib_D1_v3_rr1.wav",
    "cellos_d": "Strings/Cello Section/susvib/susvib_D2_v3_1.wav",
    "cellos_a": "Strings/Cello Section/susvib/susvib_A2_v3_1.wav",
    "violas": "Strings/Viola Section/susvib/ViolaEns_susvib_A3_v1_1.wav",
    "violins_d": "Strings/Violin Section/susVib/VlnEns_susVib_D3_v1.wav",
    "violins_fs": "Strings/Violin Section/susVib/VlnEns_susVib_F#3_v1.wav",
    "violins_high": "Strings/Violin Section/susVib/VlnEns_susVib_D5_v1.wav",
    "tuba": "Brass/Tuba/sus/Tuba3_sus_D2_v2_rr1_Mid.wav",
    "trombone": "Brass/Tenor Trombone/sus/tenortbn_sus_D2_v2_1.wav",
}

RATE = 48_000
LENGTH = int(RATE * 5.2)
T = np.arange(LENGTH) / RATE

# Where both sounds are heard in their file, and how long the breath lasts.
ATTACK = 0.020
BREATH = 0.70
LOUDNESS = -18


def gain(db):
    return 10 ** (db / 20)


def smooth(x):
    x = np.clip(x, 0, 1)
    return x * x * (3 - 2 * x)


def pass_filter(x, kind, frequency, order=2):
    return sosfilt(butter(order, frequency, kind, fs=RATE, output="sos"), x, axis=0)


def envelope(*points):
    x, y = map(np.array, zip(*points))
    i = np.clip(np.searchsorted(x, T, "right") - 1, 0, len(x) - 2)
    curve = y[i] + (y[i + 1] - y[i]) * smooth((T - x[i]) / (x[i + 1] - x[i]))
    return np.where(T >= x[-1], y[-1], curve)


class Orchestra:
    def __init__(self, folder):
        self.folder = Path(folder)
        self.folder.mkdir(parents=True, exist_ok=True)

        def fetch(take):
            path = self.path(take)
            if not path.exists():
                urlretrieve(SOURCE + quote(TAKES[take]), path)

        with ThreadPoolExecutor(8) as pool:
            list(pool.map(fetch, TAKES))

    def path(self, take):
        return self.folder / TAKES[take].rsplit("/", 1)[1]

    def load(self, take, source=1, target=1):
        """The take, tuned from `source` to `target`, in hertz."""
        rate, x = wavfile.read(self.path(take))
        x = (x.astype(float) / np.iinfo(x.dtype).max)[: int(rate * 6.5)]
        ratio = Fraction(RATE / rate * source / target).limit_denominator(400)
        return resample_poly(x, ratio.numerator, ratio.denominator, axis=0)

    def struck(self, take, at, db, source=1, target=1, low=None, high=None, width=1.0, pan=0.0, fade=None):
        """A take struck so that its attack, not its first sample, falls on `at`."""
        x = self.load(take, source, target)
        mono = np.abs(x.mean(1))
        attack = int(np.argmax(mono > 0.35 * mono[: int(0.4 * RATE)].max()))
        start = max(0, attack - int(0.008 * RATE))
        x = x[start:] / mono.max()
        rise = max(8, attack - start)
        x[:rise] *= np.linspace(0, 1, rise)[:, None] ** 2
        return seat(x, at - (attack - start) / RATE, db, low, high, width, pan, fade)

    def held(self, take, at, db, shape, source=1, target=1, skip=0.0, low=None, high=None, width=1.0, pan=0.0):
        """A take held, from `skip` seconds into it, under `shape`."""
        x = self.load(take, source, target)[int(skip * RATE) :]
        x = x / np.sqrt((x[: 2 * RATE] ** 2).mean()) / 4
        return seat(x, at, db, low, high, width, pan, None) * shape[:, None]


def seat(x, at, db, low, high, width, pan, fade):
    if high:
        x = pass_filter(x, "highpass", high)
    if low:
        x = pass_filter(x, "lowpass", low)
    mid = x.mean(1)
    side = (x[:, 0] - x[:, 1]) / 2 * width
    x = np.stack([(mid + side) * (1 - max(0, pan) * 0.6), (mid - side) * (1 + min(0, pan) * 0.6)], 1)
    if fade:
        n = np.arange(len(x)) / RATE
        x = x * np.exp(-np.maximum(0, n - fade[0]) / fade[1])[:, None]
    out = np.zeros((LENGTH, 2))
    i = int(at * RATE)
    k = min(LENGTH - i, len(x))
    out[i : i + k] = x[:k]
    return out * gain(db)


def hall():
    """A concert hall: the high notes die first."""
    random = np.random.default_rng(12)
    n = int(3.6 * RATE)
    t = np.arange(n) / RATE
    out = np.zeros((n, 2))
    bands = (
        (90, 250, 2.1, 0.55),
        (250, 600, 2.3, 0.9),
        (600, 1400, 2.2, 1),
        (1400, 3000, 1.8, 0.85),
        (3000, 6000, 1.25, 0.55),
        (6000, 11000, 0.7, 0.28),
    )
    for low, high, decay, level in bands:
        band = pass_filter(random.standard_normal((n, 2)), "bandpass", [low, high], 3)
        out += band / band.std() * level * np.exp(-6.91 * t / decay)[:, None]
    out *= (0.25 + 0.75 * smooth(t / 0.06))[:, None]
    for _ in range(26):
        d = random.uniform(0.009, 0.085)
        side = random.integers(2)
        out[int(d * RATE), side] += random.choice([-1, 1]) * 14 * np.exp(-d / 0.04)
    out = np.vstack([np.zeros((int(0.022 * RATE), 2)), pass_filter(out, "lowpass", 7500, 1)])
    return out / np.sqrt((out**2).sum(0).mean())


def breath(play):
    start = ATTACK
    rise = envelope((0, 0), (start + 0.10, 0.05), (start + BREATH - 0.045, 1), (start + BREATH, 0)) ** 1.35
    touch = envelope((0, 0), (start, 0.55), (start + 0.05, 1), (start + 0.42, 0.0))
    backwards = play.load("piano_soft", 138.5, 146.83)[: int(BREATH * RATE)][::-1]
    reverse = np.zeros((LENGTH, 2))
    i = int(start * RATE)
    reverse[i : i + len(backwards)] = backwards / abs(backwards).max()
    return [
        play.held("cymbal_roll", 0, -9, touch, skip=3.3, high=900, width=1.3),
        play.struck("harp_d4", start, -13, 291.6, 293.66, width=1.2),
        play.struck("piano_soft", start, -13, 138.6, 146.83, low=3000, fade=(0.25, 0.3)),
        play.held("cymbal_rise", 0, 0, rise, skip=0.44, high=350, width=1.2),
        play.held("timpani_roll", 0, -6, rise, 90.5, 73.4, 0.6, low=1800),
        reverse * rise[:, None] * gain(-7),
        play.held("violins_d", 0, -9, rise, 293.6, 293.66, 1.2, width=1.2, pan=-0.3),
        play.held("cellos_a", 0, -9, rise, 219.8, 220, 0.6, pan=0.3),
    ]


def hit(play):
    at = ATTACK
    low = envelope((0, 0), (at - 0.004, 0), (at + 0.03, 1), (1.1, 0.6), (2.9, 0))
    strings = envelope((0, 0), (at, 0), (at + 0.35, 1), (1.2, 0.75), (3.0, 0))
    return [
        play.struck("bass_drum", at, 5, 34.9, 40, low=1400, width=0.5, fade=(0.45, 0.7)),
        play.struck("bass_drum", at, 15, 34.9, 42, low=62, width=0, fade=(0.4, 0.5)),
        play.struck("bass_drum_muted", at, -1, low=5000, width=0.8),
        play.struck("bass_drum_hard", at, -3, 86.3, 73.4, low=6000, width=0.7, fade=(0.3, 0.5)),
        play.struck("timpani", at, -6, 89.7, 73.4, low=3500, width=0.8, fade=(0.3, 0.55)),
        play.struck("piano_low", at, -6, 34.6, 36.7, low=4500, fade=(1.0, 0.8)),
        play.struck("piano_mid", at, -5, 69.1, 73.4, low=5500, fade=(1.0, 0.8)),
        play.held("tuba", at, -16, low, 146.4, 146.83, 0.05, low=1600),
        play.held("trombone", at, -20, low, 146.8, 146.83, 0.06, low=1800, pan=0.25),
        play.held("bass", at, -9, low, 73.4, 73.4, 0.05, low=1500, width=0.5),
        play.held("cellos_d", at, -13, low, 146.6, 146.83, 0.01, low=3500, pan=0.3),
        play.held("violas", at, -18, strings, 440.1, 440, 0.4, width=1.2, pan=0.3),
        play.held("violins_fs", at, -19, strings, 369.8, 369.99, 0.5, width=1.2, pan=-0.35),
        play.held("violins_high", at, -20, strings, 1175.8, 1174.66, 0.5, width=1.2, pan=-0.35),
        play.struck("harp_d6", at, -12, 1169.9, 1174.66, width=1.2),
        play.struck("cymbal", at, -6, high=1200, width=1.3, fade=(0.5, 0.9)),
    ]


def finish(layers, room, wet, high, end, fade):
    dry = sum(layers)
    sent = pass_filter(dry, "highpass", high)
    x = dry + gain(wet) * np.stack([fftconvolve(sent[:, c], room[:, c])[:LENGTH] for c in (0, 1)], 1)
    x = pass_filter(x, "highpass", 24)
    # The low notes in the middle: on one speaker, nothing is lost.
    mid = x.mean(1)
    side = pass_filter((x[:, 0] - x[:, 1]) / 2, "highpass", 140)
    x = np.stack([mid + side, mid - side], 1)
    x += 1.1 * pass_filter(x, "highpass", 2600, 1)
    x = x[: int(end * RATE)]
    f = int(fade * RATE)
    x[-f:] *= ((1 + np.cos(np.linspace(0, np.pi, f))) / 2)[:, None]
    return x


def save(path, x):
    dither = np.random.default_rng(1).triangular(-1, 0, 1, x.shape) / 32768
    wavfile.write(path, RATE, (np.clip(x + dither, -1, 1) * 32767).astype(np.int16))


def loudest(path):
    """The loudest moment of a file, in LUFS (ffmpeg)."""
    command = ["ffmpeg", "-hide_banner", "-nostats", "-i", str(path), "-af", "ebur128=peak=true", "-f", "null", "-"]
    told = subprocess.run(command, capture_output=True, text=True, check=True).stderr
    return max(float(value) for value in re.findall(r"M:\s*(-?[\d.]+)", told))


def on_attack(x):
    """`x` moved for its attack, half its peak, to fall on ATTACK."""
    level = np.abs(x).max(1)
    window = int(0.004 * RATE)
    peaks = np.array([level[i : i + window].max() for i in range(0, int(0.3 * RATE), 12)])
    attack = np.argmax(peaks > 0.5 * level.max()) * 12 / RATE + 0.004
    shift = int(round((attack - ATTACK) * RATE))
    return x[shift:] if shift > 0 else np.vstack([np.zeros((-shift, 2)), x])


def main(takes, output):
    play = Orchestra(takes)
    room = hall()
    struck = finish(hit(play), room, -10, 160, 3.3, 1.0)
    drawn = finish(breath(play), room, -15, 200, 1.9, 0.9)
    level = 1 / abs(struck).max()
    struck, drawn = (np.tanh(0.8 * x * level) / np.tanh(0.8) for x in (struck, drawn))
    path = Path(output) / "opening_hit.wav"
    save(path, struck * 0.4)
    level = gain(LOUDNESS - loudest(path)) * 0.4
    save(Path(output) / "opening_breath.wav", drawn * level)
    save(path, on_attack(struck * level))


if __name__ == "__main__":
    main(*sys.argv[1:])
