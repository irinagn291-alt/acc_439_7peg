"""Generate the original mono sound cues for the optical workbench."""
from pathlib import Path
import math
import random
import struct
import wave

RATE = 44100
ROOT = Path(__file__).resolve().parents[1] / "Resources" / "BenchAudio"
ROOT.mkdir(exist_ok=True)
rng = random.Random(439)


def glass(time, frequency, decay):
    if time < 0:
        return 0
    attack = min(1.0, time / 0.006)
    modes = ((1, 0.74), (2.01, 0.17), (2.81, 0.09))
    return attack * math.exp(-time / decay) * sum(
        weight * math.sin(math.tau * frequency * ratio * time)
        for ratio, weight in modes
    )


def write(name, duration, signal):
    count = round(duration * RATE)
    samples = []
    for sample in range(count):
        fade = min(1.0, (count - sample - 1) / (RATE * 0.016))
        samples.append(round(32767 * max(-0.9, min(0.9, signal(sample / RATE))) * fade))
    with wave.open(str(ROOT / (name + ".wav")), "wb") as file:
        file.setparams((1, 2, RATE, 0, "NONE", "not compressed"))
        file.writeframes(struct.pack(f"<{count}h", *samples))


write("launch", .12, lambda t: .29 * glass(t, 347, .025)
      + .055 * rng.uniform(-1, 1) * min(1, t / .004) * math.exp(-t / .012))
write("contact", .16, lambda t: .34 * glass(t, 822, .038))
write("portal", .21, lambda t: .21 * (glass(t, 477, .062) + glass(t - .038, 714, .044)))
write("miss", .23, lambda t: .27 * glass(t, 276, .045) + .17 * glass(t - .052, 206, .048))
write("goal", .48, lambda t: .31 * glass(t, 524, .093) + .27 * glass(t - .085, 784, .112))
