from pathlib import Path
import wave
import numpy as np
dst=Path(__file__).parent/'project/ringbay'
rng=np.random.default_rng(217)
rate=22050
t=np.arange(rate*12)/rate
def noise(c,b):
 f=np.fft.rfftfreq(len(t),1/rate)
 spectrum=np.fft.rfft(rng.normal(size=len(t)))*np.exp(-.5*((f-c)/b)**2)
 a=np.fft.irfft(spectrum)
 return a/max(abs(a))
def write(name,samples):
 with wave.open(str(dst/(name+'.wav')),'wb') as w:
  w.setparams((1,2,rate,0,'NONE','not compressed'))
  w.writeframes(np.int16(np.clip(samples,-1,1)*32767).tobytes())
wind=noise(340,180)
rustle=noise(2100,800)
grove=.25*rustle*(.6+.35*np.sin(t*np.pi/3))
for start,pitch in [(1.1,2440),(1.48,3020),(5.16,2250),(9.4,2580),(9.8,3050)]:
 x=t-start;u=np.clip(x/.17,0,1);grove+=.135*np.sin(np.pi*u)**2*np.sin(2*np.pi*(pitch*x+510*x*x))
write('grove',grove);write('surf',(.34*noise(780,630)+.28*noise(180,85))*(.22+.78*(.5+.5*np.cos(np.pi*t/3+.42*np.sin(np.pi*t/6)))**2))
write('ridge',.48*wind*(.62+.32*np.sin(t*np.pi/6))+.12*rustle)
