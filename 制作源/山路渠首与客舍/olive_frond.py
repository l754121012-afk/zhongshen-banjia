"""A curved olive twig with alternate pairs of narrow leaves, made for the canopy rim."""
from pathlib import Path
from PIL import Image,ImageDraw
import random, math,sys
rng=random.Random(90142)
# Data atlas: coverage in R, leaf illumination in G, vein / wood response in B.
w,h=384,512
im=Image.new("RGB",(w,h),(0,140,0)); d=ImageDraw.Draw(im)
def pos(t):
    return (w*(.47+.14*math.sin(t*2.7)-.06*t), h*(.99-.97*t))
for i in range(64):
    d.line([pos(i/64),pos((i+1)/64)], fill=(255,83,225), width=max(2,int(9*(1-i/72))))
for i in range(17):
    t=.10+i*.049
    x,y=pos(t); side=(-1,1)[i%2]
    span=(.56+.42*math.sin(t*math.pi))*(1.-.28*t)
    tx=x+side*w*rng.uniform(.30,.49)*span; ty=y-h*rng.uniform(.12,.23)*span
    dx,dy=tx-x,ty-y; L=math.hypot(dx,dy); nx,ny=-dy/L,dx/L
    illum=rng.randint(75,218); wid=rng.uniform(14,23)*(1.-t*.32)
    coords=[]
    for j in range(9):
        q=j/8; sag=4*math.sin(math.pi*q)*side
        coords.append((x+q*dx+nx*sag,y+q*dy+ny*sag))
    left=[];right=[]
    for j,(cx,cy) in enumerate(coords):
        f=math.sin(math.pi*j/8)**.78*wid
        left.append((cx+nx*f,cy+ny*f));right.append((cx-nx*f*.77,cy-ny*f*.77))
    d.polygon(left+coords[::-1], fill=(255,illum,15))
    d.polygon(right+coords[::-1],fill=(255,min(255,illum+32),7))
    d.line(coords,fill=(255,min(255,illum+55),34),width=2)
im=im.resize((192,256),Image.Resampling.LANCZOS)
im.save(sys.argv[1],optimize=True)
