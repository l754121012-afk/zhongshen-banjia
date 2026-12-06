"""Right work glove around the bell mallet. Z is the handle axis."""
from pathlib import Path
from math import sin,cos,pi,tau
helpers=Path(__file__).with_name("sculpt.py").read_text(encoding="utf8")
exec(helpers[:helpers.index("clear()\nbox('chassis'")].replace("m.node_tree.nodes.get('Principled BSDF')","next(n for n in m.node_tree.nodes if n.type=='BSDF_PRINCIPLED')"))
clear()
orb('palm',(0,.064,.008),(.104,.065,.174),'9F6B46')
orb('thumb pad',(-.038,.052,.047),(.059,.064,.089),'9F6B46')

def curled(name,start,end,z0,z1,width,colour):
    verts=[]
    steps=17
    sides=10
    for j in range(steps):
        t=j/(steps-1)
        angle=start+(end-start)*t
        z=z0+(z1-z0)*t
        radius=.052+.005*(1-t)+.002*cos(pi*t)+(.004 if width>.021 else 0.)
        # Taper the tips, retaining the knuckle at the overhand side.
        section=width*(.85+.18*sin(t*pi))*(.27+.73*min(1.,(1.-t)*7.))
        for k in range(sides):
            a=tau*k/sides
            r=radius+section*cos(a)
            verts.append(conv((sin(angle)*r,cos(angle)*r,z+section*sin(a))))
    quads=[tuple(range(sides))]
    for j in range(steps-1):
        for k in range(sides):
            a=j*sides+k;b=j*sides+(k+1)%sides
            quads.append((a,b,b+sides,a+sides))
    quads.append(tuple(reversed(range((steps-1)*sides,steps*sides))))
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],quads)
    mesh.update()
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    finish(smooth(obj),name,colour)
    # Orient every custom finger consistently, including the opposing thumb.
    import bmesh
    bm=bmesh.new();bm.from_mesh(mesh)
    bmesh.ops.recalc_face_normals(bm,faces=bm.faces[:])
    bm.to_mesh(mesh);bm.free()

for i,z in enumerate([.068,.029,-.009,-.045]):
    curled('gripping finger',.27,3.83-.14*abs(i-1),z,z-.010,.0185-.001*abs(i-1),'9F6B46')
curled('opposing thumb',-.22,-2.92,.048,.088,.0225,'B68352')
export('courier_mallet_grasp')
