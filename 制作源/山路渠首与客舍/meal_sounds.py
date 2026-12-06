import math,random,wave,struct
from pathlib import Path
import sys
audio=Path(sys.argv[1])
sr=32000
def write(name,seconds,render):
    rng=random.Random(23)
    out=bytearray()
    for i in range(round(sr*seconds)):
        t=i/sr
        amp=render(t,rng)*min(1,i/16,(sr*seconds-i)/120)
        out.extend(struct.pack("<h",round(31000*max(-1,min(1,amp)))))
    with wave.open(str(audio/(name+".wav")),"wb") as f:
        f.setparams((1,2,sr,0,"NONE","not compressed"))
        f.writeframes(out)
def ring(t,f,fall):return math.sin(2*math.pi*t*f)*math.exp(-fall*t)
def tear(t,rng):
    ticks=[(.005,.58),(.021,.29),(.035,.49),(.057,.62),(.074,.35),(.109,.47),(.116,.19),(.144,.27),(.162,.32)]
    return sum(k*math.exp(-(t-d)*129)*(rng.uniform(-.63,.63)+.27*math.sin((t-d)*11038)) for d,k in ticks if t>=d)
def dip(t,rng):
    a=t-.052
    return .49*math.sin(2*math.pi*(148*t+1000*t*t))*math.exp(-26*t)+(.18*math.sin(2*math.pi*(350*a+2400*a*a))*math.exp(-38*a) if a>0 else 0)
def place(t,rng):
    return .37*ring(t,127,33)+.28*ring(t,734,17)+.17*ring(t,1211,22)+.085*ring(t,2038,31)+.32*rng.uniform(-1,1)*math.exp(-190*t)
write("inn_bread_tear",.32,tear);write("inn_broth_dip",.24,dip);write("inn_bowl_set",.47,place)
