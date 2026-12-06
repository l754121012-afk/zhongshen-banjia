"""Bake an original, seamless olive foliage mask. RGB = blade light, clump shadow, leaf rib."""
from pathlib import Path
import math, random, sys
from PIL import Image, ImageChops, ImageDraw, ImageFilter
rng = random.Random(32009)
size = 512
base = Image.new("RGB", (size,size), (91,100,90))
painter = ImageDraw.Draw(base)
def tilepoly(points, fill):
    for sx in (-size,0,size):
        for sy in (-size,0,size):
            painter.polygon([(x+sx,y+sy) for x,y in points], fill=fill)
for cluster in range(85):
    x,y = rng.uniform(0,size),rng.uniform(0,size)
    az = rng.uniform(0,2*math.pi)
    c,s = math.cos(az),math.sin(az)
    length = rng.uniform(28,83)
    shade = rng.randint(59,178)
    for j in range(rng.randint(6,11)):
        side = 1 if j%2 else -1
        pos = j/11
        px,py=x+c*length*pos,y+s*length*pos
        blade = az + side*rng.uniform(.36,1.0)
        bx,by=math.cos(blade),math.sin(blade)
        l=rng.uniform(9,24)*(1.2-.44*pos)
        w=rng.uniform(2.1,4.8)
        mid=(px+bx*l*.49,py+by*l*.49)
        tip=(px+bx*l,py+by*l)
        light=rng.randint(102,222)
        tilepoly([(px,py),(mid[0]-by*w,mid[1]+bx*w),tip],(light,shade,128))
        tilepoly([(px,py),tip,(mid[0]+by*w,mid[1]-bx*w)],(int(light*.73),shade,97))
base.filter(ImageFilter.GaussianBlur(.42)).save(Path(sys.argv[1]),optimize=True)
