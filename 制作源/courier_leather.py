"""Refit the courier's field satchel, shoulder strap, visor and cap feathers.
Called by acting_cast.py after the historic sculpture has been instantiated."""
def panel(name, rows, color):
    # Each row runs from one finished edge to the other in engine space.
    verts=[conv(vertex) for row in rows for vertex in row]
    width=len(rows[0])
    faces=[]
    for j in range(len(rows)-1):
        for i in range(width-1):
            k=j*width+i
            faces.append((k,k+width,k+width+1,k+1))
    mesh=bpy.data.meshes.new(name)
    mesh.from_pydata(verts,[],faces)
    mesh.update()
    obj=bpy.data.objects.new(name,mesh)
    bpy.context.collection.objects.link(obj)
    finish(smooth(obj),name,color)
    solid=obj.modifiers.new('rolled thickness','SOLIDIFY');solid.thickness=.009
    return obj

for obj in list(bpy.context.scene.objects):
    base=obj.name.split('.')[0]
    if base in ['belt','strap','satchel','satchel flap','feather','visor','cap braid'] or base=='buckle':
        bpy.data.objects.remove(obj,do_unlink=True)

# A slim belt follows the waist, its upper edge dipping toward the pouch.
belt=[]
for j in range(5):
    t=j/4
    row=[]
    for i in range(49):
        angle=i/48*2*pi
        roll=.007*sin(pi*t)
        x=(.298+roll)*sin(angle)
        z=(.218+roll)*cos(angle)+.007
        y=.734+.063*t-.014*sin(angle)
        row.append((x,y,z))
    belt.append(row)
panel('belt',belt,'81533A')
box('buckle',(0,.765,.238),(.119,.086,.026),'E4A647',.009)

# The flat, two-sided strap lies on the chest and returns over the shoulder.
strap_path=[(.247,.753,-.165),(.135,.87,-.219),(-.088,1.019,-.215),
           (-.241,1.184,-.164),(-.253,1.232,-.051),(-.235,1.233,.063),
           (-.203,1.188,.151),(-.124,1.10,.243),(.020,.971,.281),
           (.147,.885,.219),(.247,.791,.157),(.314,.758,.105)]
# Project both edges onto the same ellipses used by the fitted jacket.
cut=[(.60,.294,.193),(.63,.303,.202),(.745,.273,.203),(.81,.287,.208),
     (.95,.329,.234),(1.075,.354,.236),(1.15,.356,.206),(1.215,.277,.168),(1.263,.16,.137)]
def shell(x,y,z):
    if abs(z)<.09:
        return z
    for (y0,w0,d0),(y1,w1,d1) in zip(cut,cut[1:]):
        if y0<=y<=y1:
            t=(y-y0)/(y1-y0)
            w=w0+(w1-w0)*t
            d=d0+(d1-d0)*t
            arc=d*(max(0.,1-(x/(w+.016))**2))**.5+.024
            return max(z,arc+.006) if z>0 else min(z,-arc+.006)
    return z

strap=[]
for x,y,z in strap_path:
    strap.append([(x+dx,y+dy,shell(x+dx,y+dy,z)) for dx,dy in [(-.033,-.021),(0,0),(.033,.021)]])
panel('strap',strap,'A76C47')

# A gusseted leather pouch hangs lower at the rear and tucks into the right hip.
bag=box('satchel',(.304,.725,-.065),(.266,.285,.357),'A76C47',.065)
bag.rotation_euler.y=-.09
flap=[]
for j in range(13):
    t=j/12
    angle=t*pi*.68-.56
    row=[]
    for i in range(15):
        u=i/14*2-1
        z=-.071+.159*u
        x=.296+.150*cos(angle)+.014*(1-u*u)
        y=.797-.103*sin(angle)-.023*t*t*(1-u*u)-.025*u
        row.append((x,y,z))
    flap.append(row)
panel('satchel flap',flap,'C29564')
pipe('satchel flap',flap[-1],.007,'A76C47')
box('buckle',(.462,.722,-.050),(.023,.060,.054),'E4A647',.009)

brim=[]
for j in range(7):
    t=j/6
    row=[]
    for i in range(23):
        u=i/22*2-1
        x=u*(.320+.033*t)
        z=.153+.159*(1-u*u)+t*(.082+.101*(1-u*u))
        y=1.75-.035*u*u-.041*t+.010*t*t
        row.append((x,y,z))
    brim.append(row)
panel('visor',brim,'BC5849')
pipe('cap braid',[(-.32,1.759,.186),(-.18,1.767,.303),(0,1.770,.347),(.19,1.767,.303),(.32,1.759,.186)],.016,'E4A647')

for side in (-1,1):
    for j in range(3):
        rows=[]
        for k in range(15):
            t=k/14
            x=side*(.321+.034*j+t*(.135+.028*j))
            y=1.771+.015*j+t*(.048+.049*j)+.032*sin(pi*t)
            z=.119-.041*j-t*(.139+.034*j)
            w=.040*(1-.07*j)*sin(pi*t)**.64+.001
            rows.append([(x,y-.8*w,z-.35*w),(x+side*.014*sin(pi*t),y,z+.011*sin(pi*t)),(x,y+w,z+.29*w)])
        panel('feather',rows,'E7D8B9')
