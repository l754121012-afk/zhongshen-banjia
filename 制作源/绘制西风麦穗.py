"""Original four rye tufts. Draw oversize for stable alpha coverage at camera distance."""
from PIL import Image,ImageDraw
from pathlib import Path
import random,math
img=Image.new("RGBA",(1024,512))
d=ImageDraw.Draw(img)
for i in range(4):
 r=random.Random(88+i)
 for k in range(9):
  x=256*i+27+k*25+r.uniform(-8,8);y=505;h=r.uniform(290,438)
  dx=r.uniform(-22,20);tx=x+dx;ty=y-h
  col=tuple(round(c*r.uniform(.86,1.04)) for c in (200,170,95))+(255,)
  d.line([(x,y),(x+dx*.3,y-h*.55),(tx,ty)],fill=col,width=4)
  for side in [-1,1]:
   ly=y-h*r.uniform(.23,.47);lx=x+dx*.18;length=r.uniform(27,55)
   d.polygon([(lx,ly+18),(lx+side*length*.63,ly-30),(lx+side*length,ly-35),(lx+side*length*.55,ly-16)],fill=(159,149,85,255))
  for n in range(6):
   for side in [-1,1]:
    by=ty-n*8+.9*side;bx=tx+n*dx*.028
    d.polygon([(bx,by+5),(bx+side*8,by-1),(bx+side*11,by-16),(bx+side*3,by-12)],fill=col)
    d.line([(bx+side*8,by-11),(bx+side*16,by-35)],fill=(225,203,146,235),width=2)
img.resize((512,256),Image.Resampling.LANCZOS).save(Path(__file__).parent.parent/"project/art/wind_rye.png")
