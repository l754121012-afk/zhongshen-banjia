"""Build a phase-continuous mono loop for slow passing freight engines."""
import math
import random
import struct
import wave
from pathlib import Path

rate = 22050
duration = 4
length = rate * duration
rng = random.Random(3708)
grit = [rng.uniform(-1, 1) for _ in range(1024)]
samples = bytearray()
tau = math.tau
for i in range(length):
    u = i / length
    phase = tau * (114 * u + 0.032 * math.sin(tau * 7 * u))
    piston = sum(math.sin(phase * h + 0.11 * h) / h**1.29 for h in range(1, 10))
    firing = (0.62 + 0.38 * math.cos(phase / 2)) * piston
    tread = (0.5 + 0.5 * math.sin(tau * 41 * u)) ** 5
    grain = grit[i * 1024 // length] * 0.35 + math.sin(tau * 1597 * u) * 0.09
    chassis = math.sin(tau * 243 * u + 0.35 * math.sin(tau * 9 * u))
    value = math.tanh(0.52 * firing + 0.12 * chassis + 0.12 * tread * grain)
    samples.extend(struct.pack("<h", round(23000 * value)))
dest = Path(__file__).resolve().parents[1] / "project/audio/passing_freight.wav"
with wave.open(str(dest), "wb") as stream:
    stream.setparams((1, 2, rate, 0, "NONE", "not compressed"))
    stream.writeframes(samples)
