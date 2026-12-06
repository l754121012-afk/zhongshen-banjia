from pathlib import Path
import wave, numpy as np
out=Path("F:/Westbay-Guidance/project/audio")
sr=24000
rng=np.random.default_rng(5229)
def band(n, lo, hi):
    f=np.fft.rfftfreq(n,1/sr)
    a=np.fft.rfft(rng.normal(size=n))
    a*=np.minimum(1,(f/max(1,lo))**2)/(1+(f/hi)**4)
    x=np.fft.irfft(a,n)
    return x/max(.001,x.std())
def make(name,d,kind):
    n=round(sr*d);t=np.arange(n)/sr
    if kind=="ewer":
        x=.28*band(n,1000,4700); x*=.85+.15*np.sin(2*np.pi*9*t/d)
        for start in rng.uniform(0,d,90):
            z=(t-start)%d; f=rng.uniform(620,1300)
            x+=rng.uniform(.3,.75)*np.exp(-z*105)*np.sin(2*np.pi*f*(z+8*z*z))
    elif kind=="overflow":
        x=.45*band(n,180,1300)+.23*band(n,1900,6500)*(.8+.25*np.sin(2*np.pi*t*13/d)); x*=.94+.06*np.sin(2*np.pi*t*3/d)
    elif kind=="haul":
        x=band(n,310,2200)*.07
        x*=np.minimum(t*12,1)*np.clip((1.64-t)*12,0,1)
        for i,start in enumerate([.04,.27,.49,.71,.89,1.07,1.25,1.43,1.64,1.75]):
            z=t-start; u=np.maximum(z,0); f=210 if i<8 else 480
            env=(z>=0)*(1-np.exp(-u*780))*np.exp(-u*(25 if i<8 else 49))
            x+=env*(np.sin(2*np.pi*(f*u-33*u*u))+.46*np.sin(2*np.pi*f*2.62*u)+.24*band(n,780,5200))*(.35 if i<8 else 1.)
    elif kind=="stone":
        x=(.44*band(n,65,290)+.17*band(n,830,2800))*(.72+.24*np.sin(2*np.pi*t*3/d)+.1*np.sin(2*np.pi*t*6/d))
        x+=.16*np.sin(2*np.pi*round(96*d)*t/d)
    else:
        x=(band(n,350,2400)+.22*np.sin(2*np.pi*(190*t-36*t*t)))*np.minimum(t*11,1)*np.clip((d-t)*2.5,0,1)*np.exp(-t*.95)
    x*=min(.85/max(abs(x)),.21/max(.001,np.sqrt(np.mean(x*x))))
    with wave.open(str(out/(name+".wav")),'wb') as w:
        w.setparams((1,2,sr,0,'NONE',''));w.writeframes((x*32767).astype('<i2').tobytes())
    print(name,len(x),round(float(np.sqrt(np.mean(x*x))),3))
make("spring_ewer_pour",3.6,"ewer")
make("spring_gate_spill",3.4,"overflow")
make("mill_hoist_catch",2.1,"haul")
make("mill_stone_grind",3.8,"stone")
make("mill_valve_breath",1.1,"wind")