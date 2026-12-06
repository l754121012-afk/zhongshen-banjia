"""Pack isolated lengths of CC0 timber so scanned seams line up with the real mesh."""
from pathlib import Path
import sys
import numpy as np
from PIL import Image, ImageFilter

source, target = map(Path, sys.argv[1:])
def read(kind):
    return np.asarray(Image.open(source / f"wooden_planks_{kind}_1k.jpg").convert("L"), dtype=float)
color = read("diff")
roughness = read("rough")
height = read("disp")
result = Image.new("RGB", (1024,1024))
# Centres in the source scan, kept away from the dark gaps between boards.
centres = [39,105,175,242,311,380,449,511,580,643,713,773,845,914,979,242]
for index, center in enumerate(centres):
    a,b=center-19,center+19
    grain=color[a:b]
    relief=height[a:b]
    spread=max(13.,np.std(grain))
    rgb=np.stack([np.clip((grain-np.mean(grain))*(37./spread)+137,0,255),roughness[a:b],np.clip((relief-np.mean(relief))*2.5+128,0,255)],axis=-1)
    strip=Image.fromarray(rgb.astype("uint8")).resize((1024,64), Image.Resampling.LANCZOS)
    result.paste(strip,(0,64*index))
result.save(target, quality=95, subsampling=0)
