from PIL import Image,ImageOps
from pathlib import Path
import sys
src=Path(sys.argv[1])
def band(name):
    return ImageOps.autocontrast(Image.open(src/(name+".jpg")).convert("L"),cutoff=1)
height=band("Displacement");occlusion=band("AO");tone=band("Diffuse")
Image.merge("RGB",(height,occlusion,tone)).save(sys.argv[2],quality=89,subsampling=0,optimize=True)
