from pathlib import Path
from PIL import Image,ImageOps
import sys
src,target=map(Path,sys.argv[1:])
def layer(name):
    channel=Image.open(src/f"bark_brown_02_{name}_1k.jpg").convert("L")
    return ImageOps.autocontrast(channel,cutoff=1)
Image.merge("RGB",tuple(layer(name) for name in ("diff","disp","rough"))).save(target,quality=93,subsampling=0)
