from pathlib import Path
import json, math
import numpy as np
from PIL import Image
d=Path(__file__).parent/'project/ringbay'
# X/Z and road elevation above water at shared junctions.
nodes={'forge':(-128,-82,37),'orchard':(-119,16,17),'mill':(-30,-15,21),'pass':(20,-94,43),'port':(129,17,8),'quay':(-73,70,3),'lamp':(-12,103,4),'market':(64,68,14)}
edges=[
 ('forge','orchard',[(-146,-62),(-144,-47),(-119,-43),(-99,-34),(-98,-23),(-120,-12)]),
 ('forge','pass',[(-109,-101),(-81,-111),(-53,-100),(-32,-80),(-9,-79)]),
 ('forge','mill',[(-110,-69),(-83,-60),(-76,-36),(-53,-28)]),
 ('orchard','mill',[(-95,25),(-77,22),(-59,6),(-46,-11)]),
 ('mill','pass',[(-22,-37),(-3,-50),(17,-56),(31,-68),(32,-81)]),
 ('pass','port',[(47,-107),(70,-103),(87,-80),(110,-69),(135,-65),(147,-47),(131,-30),(117,-15)]),
 ('mill','port',[(0,-13),(24,-11),(45,-17),(65,-22),(83,-16),(90,2),(110,8)]),
 ('orchard','quay',[(-128,35),(-124,52),(-106,56),(-91,59)]),
 ('lamp','market',[(2,115),(19,117),(32,100),(44,83)]),
 ('market','port',[(78,54),(101,57),(121,52),(135,41)]),
 ('mill','market',[(0,0),(24,4),(42,19),(46,42)]),
]
# The inner bay keeps its short crossings. Expansion is concentrated in
# distinct inhabited districts outside the old junctions.
nodes.update({'quarry':(-206,-135,59),'mesa':(83,-162,57),'terraces':(-209,51,26),'saltern':(161,117,5),'headland':(203,-71,28)})
edges.extend([
 ('forge','quarry',[(-150,-88),(-163,-104),(-183,-107),(-192,-121)]),
 ('quarry','mesa',[(-187,-156),(-154,-167),(-122,-157),(-92,-168),(-64,-181),(-27,-174),(1,-152),(38,-151),(57,-164)]),
 ('mesa','pass',[(62,-147),(49,-130),(32,-124),(11,-109)]),
 ('quarry','terraces',[(-220,-116),(-211,-92),(-225,-68),(-230,-41),(-215,-17),(-199,9),(-214,28)]),
 ('terraces','orchard',[(-185,62),(-170,52),(-154,35),(-136,30)]),
 ('terraces','quay',[(-194,75),(-162,84),(-141,74),(-115,77),(-94,87)]),
 ('mesa','headland',[(106,-152),(127,-141),(157,-146),(179,-126),(186,-96)]),
 ('headland','port',[(191,-57),(181,-48),(159,-43),(150,-30),(143,-12)]),
 ('port','saltern',[(139,41),(132,62),(140,80),(160,90),(171,104)]),
 ('saltern','market',[(142,129),(117,118),(100,98),(79,91)]),
])
shore=[(-253,-86),(-242,-126),(-216,-151),(-204,-176),(-167,-182),(-139,-173),(-106,-186),(-75,-196),(-37,-200),(-8,-181),(30,-184),(61,-199),(98,-192),(123,-169),(160,-174),(189,-157),(195,-135),(224,-119),(235,-84),(231,-62),(247,-49),(226,-29),(192,-42),(178,-27),(166,-9),(167,9),(155,25),(160,48),(151,62),(165,72),(193,71),(212,83),(238,98),(240,122),(219,137),(226,164),(203,184),(173,179),(146,195),(118,176),(96,168),(82,144),(66,137),(48,149),(31,139),(-5,145),(-31,131),(-35,112),(-27,94),(-16,74),(4,63),(19,41),(15,26),(2,24),(-23,37),(-40,56),(-60,64),(-66,84),(-87,98),(-113,116),(-143,108),(-168,125),(-203,118),(-225,99),(-247,81),(-239,58),(-251,32),(-245,4),(-258,-31),(-244,-54)]
def warp(x):
 a=np.abs(x)
 return np.sign(x)*(1.08*np.minimum(a,80)+1.62*np.clip(a-80,0,60)+2.45*np.maximum(a-140,0))
def undo(x):
 a=np.abs(x)
 return np.sign(x)*(np.minimum(a,86.4)/1.08+np.clip(a-86.4,0,97.2)/1.62+np.maximum(a-183.6,0)/2.45)
shore=warp(np.array(shore)).tolist()
def smooth(t):
 t=np.clip(t,0.,1.);return t*t*(3.-2.*t)
def spline(points):
 p=np.array([points[0]]+points+[points[-1]],float); result=[]
 for a,b,c,e in zip(p,p[1:],p[2:],p[3:]):
  samples=max(5,math.ceil(np.linalg.norm(c-b)/1.6))
  for t in np.arange(samples)/samples:
   result.append(.5*((2*b)+(-a+c)*t+(2*a-5*b+4*c-e)*t*t+(-a+3*b-3*c+e)*t**3))
 return np.array(result+[p[-2]])
# The high road crosses a saddle, a stepped quarry rim and a wind-cut plateau.
nodes['pass']=(20,-94,54)
nodes['mesa']=(83,-162,76)
nodes['quarry']=(-206,-135,51)
crests={('forge','pass'):5,('forge','orchard'):3,('quarry','mesa'):11,
        ('mesa','headland'):8,('pass','port'):6,('terraces','orchard'):-3}
routes=[]
main_road={('forge','orchard'),('orchard','mill'),('mill','pass'),('pass','port')}
open_ground={('forge','pass'),('forge','mill'),('mill','port'),('mill','market'),
             ('quarry','mesa'),('terraces','quay'),('saltern','market')}
for a,b,controls in edges:
 arr=spline(warp(np.array([nodes[a][:2]]+controls+[nodes[b][:2]])).tolist())
 lengths=np.r_[0,np.cumsum(np.sqrt(np.sum(np.diff(arr,axis=0)**2,axis=1)))];t=lengths/lengths[-1]
 y=nodes[a][2]+(nodes[b][2]-nodes[a][2])*smooth(t)
 y+=crests.get((a,b),0)*np.sin(np.pi*t)**2
 if (a,b)==('orchard','mill'):y-=13*np.sin(np.pi*t)**2
 if (a,b)==('mesa','headland'):y+=9*np.sin(np.pi*t)**2
 grade='open' if (a,b) in open_ground else ('main' if (a,b) in main_road else 'local')
 routes.append(dict(a=a,b=b,grade=grade,length=round(lengths[-1],2),path=np.round(np.c_[arr[:,0],y,arr[:,1]],3).tolist()))
# Generate both the terrain mesh and the continuous road material from one survey.
x0,z0=-492,-352; width,depth=976,704
def survey(step):
 x,z=np.meshgrid(np.arange(x0,x0+width+.01,step),np.arange(z0,z0+depth+.01,step))
 inside=np.zeros(x.shape,bool); coast2=np.full(x.shape,np.inf)
 for (ax,az),(bx,bz) in zip(shore,shore[1:]+shore[:1]):
  dx,dz=bx-ax,bz-az;t=np.clip(((x-ax)*dx+(z-az)*dz)/(dx*dx+dz*dz),0,1)
  coast2=np.minimum(coast2,(x-ax-t*dx)**2+(z-az-t*dz)**2)
  if dz:inside^=((az>z)!=(bz>z))&(x<ax+(z-az)*dx/dz)
 coast=np.sqrt(coast2)*np.where(inside,1,-1)
 coast+=1.8*np.sin(.21*x+.09*z)+.95*np.sin(.37*z-.10*x)
 dist=np.full(x.shape,1e3); road_h=np.zeros(x.shape);kind=np.zeros(x.shape)
 signed_dist=np.full(x.shape,1e3)
 for r in routes:
  for a,b in zip(r['path'],r['path'][1:]):
   ax,ay,az=a;bx,by,bz=b
   ix0=max(0,math.floor((min(ax,bx)-25-x0)/step));ix1=min(x.shape[1],math.ceil((max(ax,bx)+25-x0)/step)+1)
   iz0=max(0,math.floor((min(az,bz)-25-z0)/step));iz1=min(x.shape[0],math.ceil((max(az,bz)+25-z0)/step)+1)
   region=np.s_[iz0:iz1,ix0:ix1];u=x[region]-ax;v=z[region]-az; dx=bx-ax;dz=bz-az
   t=np.clip((u*dx+v*dz)/(dx*dx+dz*dz),0,1);gap=np.hypot(u-t*dx,v-t*dz)
   if r['grade']!='open':
    scaled_gap=gap/(1.18 if r['grade']=='main' else .77)
    closer=scaled_gap<signed_dist[region]
    pigment=1. if "port" in (r["a"],r["b"]) else (.5 if r['grade']=='main' else .08)
    kind[region]=np.where(closer,pigment,kind[region]);signed_dist[region]=np.minimum(signed_dist[region],scaled_gap)
   upd=gap<dist[region];road_h[region]=np.where(upd,ay+t*(by-ay),road_h[region]);dist[region]=np.minimum(dist[region],gap)
 # Biomes are authored in local district coordinates.
 x=undo(x);z=undo(z)
 base=12+7*np.sin(.027*x-.012*z)+3*np.sin(.054*z+.021*x)
 for cx,cz,rx,rz,h in [(-135,-98,56,50,42),(14,-104,74,50,48),(52,-68,44,36,15),(-163,9,42,49,15),(-25,-24,31,25,18),(79,76,35,44,18),(121,-33,38,46,13)]:
  base+=h*np.exp(-((x-cx)/rx)**2-((z-cz)/rz)**2)
 # The stone quarry and ridge rise, while the eastern salt flats stay low.
 quarry=np.exp(-((x+207)/48)**2-((z+142)/53)**2)
 base+=quarry*(48+5*np.floor(3+2*np.sin(.077*x+.043*z)))
 base+=49*np.exp(-((x-81)/48)**2-((z+169)/37)**2)
 terraces=np.exp(-((x+209)/44)**2-((z-53)/51)**2)
 base+=terraces*(11+3*np.floor((z+13)/11))
 salt=smooth((x-81)/45)*smooth((z-76)/36)
 base=base*(1-.94*salt)+(4+1.2*np.sin(x*.08))*salt
 base+=15*np.exp(-((x-209)/28)**2-((z+75)/42)**2)
 base+=2*np.sin(.13*x+.08*z)+1.7*np.sin(.18*z)
 # Form a broad regional shoulder under the surveyed road. Secondary lanes
 # sit on continuous slopes instead of growing isolated road-shaped berms.
 px=warp(x);pz=warp(z)
 step_grid=max(2,round(8/step));gx=px[::step_grid,::step_grid];gz=pz[::step_grid,::step_grid]
 weights=np.zeros_like(gx);levels=np.zeros_like(gx)
 for road in routes:
  for cx,cy,cz in road['path'][::16]:
   influence=np.exp(-((gx-cx)**2+(gz-cz)**2)/(2*48**2))
   weights+=influence;levels+=influence*cy
 scale=lambda field:np.asarray(Image.fromarray(field.astype('float32')).resize((px.shape[1],px.shape[0]),Image.Resampling.BILINEAR))
 bench=scale(levels/np.maximum(weights,1e-8));strength=scale(np.clip(weights/1.2,0.,1.))
 base=base*(1-.75*strength)+(.75*bench+3.*np.sin(.043*x+.015*z))*strength
 base+=7*quarry*np.sin(z*.09)+5*terraces*np.sin(x*.054)
 # Broad escarpments with a broken crest on the inland side of the high road.
 def ridge(cx,cz,rx,rz,tilt,height):
  u=(x-cx)/rx; v=(z-cz-(x-cx)*tilt-3.5*np.sin((x-cx)*.115)-2*np.sin((x-cx)*.21))/rz
  return height*smooth(1-np.abs(u)**2)*smooth(1-np.abs(v))*(.9+.1*np.cos((x-cx)*.14))
 base+=ridge(-67,-139,111,36,-.10,93)+ridge(56,-179,66,24,.16,82)
 base+=ridge(-3,-115,22,24,-.55,36)+ridge(44,-103,21,28,.44,34)
 base+=ridge(184,-90,53,18,.40,31)
 # Horseshoe quarry, open towards the depot, with three working benches.
 radius=np.hypot((x+207)/39,(z+132)/34)
 lip=sum(smooth((radius-cut)/.10) for cut in (.42,.65,.88))
 base+=smooth((1.45-radius)/.38)*smooth((-z-85)/25)*(lip*10-16)
 # Contour farming: flat treads separated by short banks across the valley.
 farm=smooth((x+246)/21)*smooth((-x-92)/30)*smooth((z+28)/24)*smooth((96-z)/25)
 contour=(82-z+.20*(x+172)+4*np.sin(x*.05))/16
 base=base*(1-farm)+(9+4*(np.floor(contour)+smooth((contour%1-.70)/.30)))*farm
 # A pale tidal plain underneath the higher spine of the eastern cape.
 base=base*(1-salt)+(3+.6*np.sin(x*.06))*salt
 # Mill-bound wagons dip into a sheltered, open-ended agricultural bowl.
 bowl=np.hypot((px+86)/68,(pz-17)/38)
 rim=7+34*smooth((bowl-.52)/.55)*(1+.22*np.sin(px*.048+pz*.024))
 weight=1-smooth((bowl-1.05)/.40)
 base=base*(1-weight)+rim*weight
 # Give the southern freight loop a wide, gentle apron below the new cliffs.
 apron=np.clip(np.exp(-((px+272)/105)**4-((pz-109)/45)**4)+np.exp(-((px-93)/65)**4-((pz-103)/43)**4),0,1)
 base=base*(1-apron)+(8+.045*(112-pz)+2*np.sin(px*.024))*apron
 # The northern climb follows a winding incision between two rock shelves.
 for route in routes:
  if (route['a'],route['b'])!=('mill','pass'):continue
  path=route['path']; gap=np.full(px.shape,1000.);bed=np.zeros_like(px);side=np.zeros_like(px)
  for i in range(0,len(path)-1,3):
   cx,cy,cz=path[i];nx,_,nz=path[i+1]
   rr=np.hypot(px-cx,pz-cz)
   side=np.where(rr<gap,np.sign((nx-cx)*(pz-cz)-(nz-cz)*(px-cx)),side)
   bed=np.where(rr<gap,cy,bed);gap=np.minimum(rr,gap)
  mouth=smooth((-pz-26)/20)*smooth((113+pz)/18)
  wall=smooth((gap-5)/10)*(1-smooth((gap-20)/17))*mouth
  window=(side>0)*np.exp(-((pz+56)/9)**2)
  height=42+12*np.sin(pz*.12+px*.05)+6*np.sin(px*.26)-34*window
  # Unfold the east-facing bend. A close buttress on the inside frames
  # the distant split prow; the opposite shelf falls away before the apex.
  opening=smooth((px+14)/21)*(1-smooth((px-32)/20))
  wall*=1-opening*np.where(side>0,.96,.58)
  base=base*(1-wall)+(bed+height)*wall
 # Wind-carved caprock mesas, separated by the exposed eastern ridge road.
 for cx,cz,rx,rz,alt in [(189,-228,48,19,27),(230,-166,42,17,25),(288,-219,31,21,34),(330,-177,23,13,22)]:
  radius=np.hypot((px-cx+.15*(pz-cz))/rx,(pz-cz)/rz)
  cut=radius+.065*np.sin(px*.22)+.055*np.sin(pz*.34+px*.06)
  base+=alt*1.46*(.35*smooth((1.35-radius)/.48)+.47*smooth((1.-cut)/.20)+.18*smooth((.75-cut)/.10))
 # Broken headlands made from intersecting bedding planes. Their toes,
 # shear faces and sloping summits share a strike across each formation.
 def spur(cx,cz,rx,rz,az,relief,lean):
  dx=px-cx;dz=pz-cz
  u=(dx*np.cos(az)+dz*np.sin(az))/rx
  v=(-dx*np.sin(az)+dz*np.cos(az))/rz
  block=np.maximum.reduce([u,-u*.91,v,-v*.86,.70*u+.64*v,-.74*u-.64*v])
  erosion=.045*np.sin(dx*.34+dz*.20)+.026*np.sin(dz*.65-dx*.16)
  edge=block+erosion
  talus=.21*smooth((1.38-edge)/.53)
  face=.60*smooth((.94-edge)/.27)
  crown=.19*smooth((.76-edge)/.16)
  return relief*(talus+face+crown)*np.clip(1-lean*u-.11*v,.5,1.35)
 # Paired limestone fins, with a clean sky notch and a low echo at their foot.
 fan=np.exp(-((px-50)/45)**4-((pz+61)/28)**4)
 base=base*(1-fan)+(26+.08*(px-50))*fan
 for spec in [(54,-52,13,5,-.65,23,.34),(65,-69,19,6,-.68,30,.24),
              (44,-45,9,4,-.65,9,.32),(8,-74,15,5,-.70,13,.23)]:
  base+=spur(*spec)
 # Flatten the shoulder facing the sea, then give the inland skyline a
 # stepped promontory, detached stack and skirt of split-off lower shelves.
 opening=np.exp(-((px-258)/39)**4-((pz+175)/21)**4)
 base=base*(1-.66*opening)+bench*.66*opening
 for spec in [(307,-196,28,15,.23,36,.23),(340,-180,9,8,.28,45,.12),
              (280,-207,18,7,.29,17,.35),(325,-169,11,5,.27,12,.31)]:
  base+=spur(*spec)
 # Three cultivated levels run around a rounded spur below the windmill.
 basin=np.hypot((px+52)/27,(pz-20)/21)
 terrace_top=7+2*smooth((1.36-basin)/.16)+2*smooth((1.06-basin)/.13)+2*smooth((.73-basin)/.12)
 blend=1-smooth((basin-1.42)/.42)
 base=base*(1-blend)+terrace_top*blend
 # Outer limestone shelves step down to tidal rocks.
 h=-3+4.6*smooth((coast+4)/9)+.37*base*smooth((coast-3)/7)+.63*base*smooth((coast-12)/12)
 # A single shoulder screens the warehouses from the last bend. Across
 # the saddle the lower bank lets the rigging appear before the quay.
 h+=spur(179,-20,12,7,-.61,6.2,.32)*smooth(coast/8)
 bay_window=np.exp(-((px-192)/19)**4-((pz+3)/14)**4)*smooth(coast/10)
 h=h*(1-.36*bay_window)+8*.36*bay_window
 # The wave-cut end of the cape continues into two detached stacks. Their 
 # lower shelves reach the sea independently of the mainland beach ramp.
 for spec in [(315,-199,23,16,.34,81,.27),(343,-179,10,7,.31,75,.10),
              (356,-167,8,5,.31,33,.26),(294,-207,15,8,.3,23,.25)]:
  h=np.maximum(h,-3+spur(*spec))
 # Inland tip seen through the sea-facing saddle from the freight lane.
 # A tall tilted slab and a lower, detached rib mark the upcoming descent.
 for spec in [(332,-143,22,10,-.38,81,.26),(354,-135,8,6,-.35,66,.16),
              (312,-150,14,8,-.31,54,.32),(331,-141,29,16,-.38,46,.2)]:
  h=np.maximum(h,spur(*spec))
 w=1-smooth((dist-4.5)/15);h=h*(1-w)+road_h*w
 # Ground each civic building on the same bench as its loading apron.
 for cx,cz,alt,rx,rz in [(-136,-90,37,16,10),(-44,-40,25,11,11),(149,20,8,17,10),(-15,110,4,7,8)]:
  ww=(1-smooth((np.hypot((x-cx)/rx,(z-cz)/rz)-.72)/.60))*smooth((dist-4)/5)
  h=h*(1-ww)+alt*ww
 # Salt pans form a surveyed bed with six independent evaporating cells.
 px=warp(x);pz=warp(z)
 for i in range(3):
  for j in range(2):
   cx=warp(181)+i*21.;cz=warp(129)+j*25.
   edge=np.maximum(np.abs(px-cx)-9.,np.abs(pz-cz)-10.5)
   w=(1.-smooth((edge+1)/5))*smooth((dist-5)/7)
   h=h*(1-w)+(2.1+.15*j)*w
 # Shallow undulations on former lanes allow a loaded truck to cross either way.
 h+=.30*np.sin(px*.19+pz*.08)*np.sin(pz*.16)*smooth((signed_dist-6)/12)*(1-smooth((dist-4)/6))
 return h,signed_dist,coast,kind
h,_,_,_=survey(2.)
# Bake open-sky exposure from eight terrain horizons, in world metres.
def sky_exposure(ground):
 padded=np.pad(ground,40,mode='edge')
 total=np.zeros_like(ground)
 for dx,dz in [(1,0),(-1,0),(0,1),(0,-1),(1,1),(-1,1),(1,-1),(-1,-1)]:
  slope=np.zeros_like(ground)
  for n in (2,5,11,22,40):
   x=40+n*dx;z=40+n*dz
   sample=padded[z:z+ground.shape[0],x:x+ground.shape[1]]
   slope=np.maximum(slope,(sample-ground)/(2*n*math.hypot(dx,dz)))
  total+=1/np.sqrt(1+slope*slope)
 return total/8
Image.fromarray(np.uint8(sky_exposure(h)*255)).save(d/'exposure.png')
# Low-frequency periodic noise gives the cloud bank broad, continuous edges.
rng=np.random.default_rng(204)
cloud=np.zeros((256,256))
for n,amplitude in [(4,.51),(8,.27),(16,.14),(32,.08)]:
 small=rng.random((n,n))
 tiled=Image.fromarray(np.tile(small,(3,3)).astype('float32')).resize((768,768),Image.Resampling.BICUBIC)
 cloud+=amplitude*np.asarray(tiled)[256:512,256:512]
Image.fromarray(np.uint8(255*np.clip(cloud,0,1))).save(d/'clouds.png')
np.asarray(h,dtype='<f4').tofile(d/'elevation.bin')
_,dist,coast,kind=survey(1.)
img=np.stack([np.clip(dist/18,0,1),np.clip((coast+7)/50,0,1),np.clip((coast+2)/9,0,1),kind],axis=-1)
Image.fromarray(np.uint8(img*255+.5)).save(d/'survey.png')
(d/'roads.json').write_text(json.dumps(dict(nodes={k:[float(warp(v[0])),float(warp(v[1])),v[2]] for k,v in nodes.items()},routes=routes,shore=shore),separators=(',',':')),encoding='utf8')

