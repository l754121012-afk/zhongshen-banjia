"""Generate the two short mono samples for the harbour trolley from a fixed seed."""
import math
from pathlib import Path
import random
import struct
import wave

RATE = 32000
DEST = Path(__file__).resolve().parent.parent / 'project' / 'audio'


def render(name, span, seed, sound):
    rng = random.Random(seed)
    previous = 0.0
    data = bytearray()
    for i in range(round(RATE * span)):
        t = i / RATE
        noise = rng.uniform(-1.0, 1.0)
        previous = .81 * previous + .19 * noise
        v = sound(t, previous, noise)
        edge = min(1.0, i / 24, (span - t) * 180)
        data.extend(struct.pack('<h', round(max(-1.0, min(1.0, v * edge)) * 27000)))
    with wave.open(str(DEST / (name + '.wav')), 'wb') as out:
        out.setparams((1, 2, RATE, 0, 'NONE', 'not compressed'))
        out.writeframes(data)


def wheel(t, dust, grain):
    # A metal dog seats against the toothed drum. Belt and timber cut off the ring.
    tone = sum(a * math.sin(math.tau * hz * t) * math.exp(-decay * t)
               for hz, a, decay in [(384,.27,49),(751,.17,64),(1623,.13,100),(2891,.065,146)])
    return tone + .64 * grain * math.exp(-190*t) + .19 * dust * math.exp(-46*t)


def strain(t, dust, grain):
    bark = math.sin(math.tau*(113*t + 19*t*t) + .31*math.sin(71*t))
    pull = math.sin(math.pi * min(1,t/.388)) ** 1.6
    rasp = .25 * dust + .10 * grain + .072 * math.sin(math.tau*(319*t+22*t*t))
    return pull*(.24*bark+rasp) + (wheel(t-.037,dust,grain)*.45 if t>=.037 else 0)


if __name__ == '__main__':
    render('quay_ratchet', .145, 523, wheel)
    render('quay_hemp_draw', .40, 655, strain)
