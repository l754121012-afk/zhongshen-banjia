from pathlib import Path
import argparse
import numpy as np
from PIL import Image
args = argparse.ArgumentParser(description='Pack the verified 1k Poly Haven JPG maps into terrain material channels.')
args.add_argument('source', type=Path)
args.add_argument('project', type=Path)
options = args.parse_args()
d, p = options.source, options.project
def norm(x,q=(2,98)):
 a,b=np.percentile(x,q)
 return np.clip((x-a)/(b-a),0,1)
for asset,output in [("aerial_grass_rock","hillside_scrub"),("rocky_terrain","limestone_beds")]:
 rgb=np.asarray(Image.open(d/(asset+"-Diffuse.jpg")).convert("RGB"),dtype=float)/255
 ao=np.asarray(Image.open(d/(asset+"-AO.jpg")).convert("L"),dtype=float)/255
 ht=np.asarray(Image.open(d/(asset+"-Displacement.jpg")).convert("L"),dtype=float)/255
 # Growth is identified by measured leaf colour; red mineral slabs have little
 # green excess. Height and crevice occupancy are independent material inputs.
 veg=norm(rgb[:,:,1]-.58*rgb[:,:,0]-.42*rgb[:,:,2],(7,93))
 height=norm(ht,(1,99))
 lum=norm(rgb@np.array([.30,.59,.11]))
 values=np.stack((veg,lum*.74+ao*.26,height),axis=-1)
 Image.fromarray(np.round(values*255).astype("uint8")).save(p/"art"/(output+".jpg"),quality=92,subsampling=0)
