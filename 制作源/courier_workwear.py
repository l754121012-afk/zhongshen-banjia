"""Shared travelling workwear. Godot Y-up, with the existing grip and boot pivots."""
from pathlib import Path
from math import tau,cos,sin
helpers=Path(__file__).with_name("sculpt.py").read_text(encoding="utf8")
exec(helpers[:helpers.index("clear()\nbox('chassis'")].replace("m.node_tree.nodes.get('Principled BSDF')","next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED')"))

def loft(name,rows,color,panels=20):
    vertices=[]
    for y,rx,rz,cx,cz in rows:
        for i in range(panels):
            angle=tau*i/panels
            sx=cx+rx*sin(angle)
            sz=cz+rz*cos(angle)
            if name in ('tailored sleeve','rolled cuff','forearm'):
                # Shoulder cloth pitches inward to the narrow yoke. The grip
                # remains at the authored point for every hand-mounted prop.
                lift=max(0.,min(1.,(y+.40)/.43))
                sx=sx*(1.-.10*lift)-side*.052*lift
                sz*=1.-.08*lift
            vertices.append(conv((sx,y,sz)))
    faces=[tuple(reversed(range(panels)))]
    for row in range(len(rows)-1):
        for i in range(panels):
            a=row*panels+i
            b=row*panels+(i+1)%panels
            faces.append((a,b,b+panels,a+panels))
    faces.append(tuple(range((len(rows)-1)*panels,len(vertices))))
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(vertices,[],faces)
    mesh.update()
    uv=mesh.uv_layers.new(name='Cloth grain')
    for poly in mesh.polygons:
        seam=any(mesh.loops[k].vertex_index%panels==0 for k in poly.loop_indices)
        for k in poly.loop_indices:
            index=mesh.loops[k].vertex_index
            sector=index%panels
            if seam and sector==panels-1:sector=-1
            uv.data[k].uv=(sector/panels,(index//panels)/(len(rows)-1))
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    return finish(smooth(obj),name,color)

for side,letter in ((-1,'l'),(1,'r')):
    clear()
    loft('tailored sleeve',[(-.226,.108,.108,.021*side,-.011),(-.183,.115,.121,.023*side,-.018),(-.088,.124,.138,.008*side,-.013),(-.021,.131,.140,-.015*side,-.004),(.036,.105,.114,-.038*side,-.01),(.071,.057,.065,-.056*side,-.008)],'267A73')
    loft('rolled cuff',[(-.245,.102,.104,.022*side,-.013),(-.233,.116,.119,.022*side,-.013),(-.205,.117,.119,.022*side,-.013),(-.193,.109,.114,.022*side,-.013)],'E7D8B9')
    loft('forearm',[(-.410,.063,.066,-.002*side,.018),(-.366,.065,.071,.005*side,.006),(-.298,.091,.092,.018*side,-.01),(-.242,.088,.091,.020*side,-.014),(-.221,.08,.081,.021*side,-.014)],'E5AD80')
    loft('glove cuff',[(-.410,.078,.075,0,.023),(-.373,.082,.078,0,.014),(-.364,.078,.075,0,.012)],'80563B')
    loft('palm',[(-.506,.066,.053,0,.059),(-.482,.083,.067,0,.052),(-.418,.081,.067,0,.041),(-.395,.065,.061,0,.030)],'9F6B46')
    for i in range(4):
        x=(i-1.5)*.037*side
        length=.079-.014*abs(i-1)
        finger=orb('knuckle',(x,-.493-length*.31,.085-abs(i-1.4)*.005),(.045,length,.063),'9F6B46')
        finger.rotation_euler.x=-.31
    thumb=orb('thumb',(-.070*side,-.464,.108),(.060,.113,.062),'B68352')
    thumb.rotation_euler.y=side*.45
    export('courier_arm_'+letter)

clear()
loft('breeches',[(-.327,.086,.087,0,.004),(-.269,.093,.097,0,.008),(-.190,.105,.115,0,.014),(-.118,.117,.120,0,.004),(-.035,.135,.132,0,-.008),(.065,.124,.126,0,-.012)],'314653')
loft('boot shaft',[(-.446,.110,.139,0,.024),(-.382,.101,.106,0,-.012),(-.325,.094,.095,0,-.015),(-.278,.101,.106,0,-.010)],'704D39')
loft('boot collar',[(-.300,.103,.108,0,-.009),(-.282,.106,.111,0,-.010),(-.268,.103,.108,0,-.010)],'946F4A')
loft('toe',[(-.47,.127,.198,0,.064),(-.452,.130,.199,0,.066),(-.417,.130,.190,0,.064),(-.388,.115,.150,0,.047),(-.356,.088,.098,0,.008)],'805839')
loft('welt',[(-.489,.130,.199,0,.063),(-.476,.133,.204,0,.066),(-.46,.132,.202,0,.066)],'353938')
for z,y,width in ((.130,-.368,.079),(.102,-.349,.075),(.076,-.329,.070)):
    pipe('lacing',[(-width,y-.012,z),(0,y,z+.012),(width,y+.009,z-.010)],.008,'BF9461')
export('courier_boot')
