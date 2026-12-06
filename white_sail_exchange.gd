extends RefCounted

var art:=preload("res://workshop.gd").new()
var craft:=preload("res://coastal_craft.gd").new()
const MATERIAL=preload("res://harbour_materials.gd")

# A three-bay, open-sided salt exchange. The arches have depth on both faces:
# the cart passes across their mouths, then sees daylight through the side bay.
func customs_porch(shop:Node3D)->void:
	var hall:=art.group(shop,Vector3(0.,0.,3.70))
	var limestone:=preload("res://quarry_stone.gd").blocks("#c9ad82","#90816c")
	for x:float in [-4.08,-1.36,1.36,4.08]:
		var base:=art.box(hall,Vector3(x,.20,.95),Vector3(.65,.40,.71),"#ad9878")
		base.material_override=limestone
		var jamb:=art.box(hall,Vector3(x,1.07,.95),Vector3(.39,1.45,.47),"#d5c09a")
		jamb.material_override=limestone
		art.box(hall,Vector3(x,1.78,.95),Vector3(.56,.14,.61),"#e1caa0")
	for x:float in [-2.72,0.,2.72]:
		arch(hall,x,1.80,.95,1.16,.23,.50,limestone)
	var hood:=art.box(hall,Vector3(0,3.48,-.08),Vector3(8.94,.25,2.86),"#5a695d")
	hood.rotation.x=.065
	art.box(hall,Vector3(0,3.37,1.28),Vector3(8.96,.21,.15),"#536e68")
	for x:float in [-3.8,-1.0,1.7,3.7]:
		art.beam(hall,Vector3(x,3.04,1.07),Vector3(x,3.48,-1.57),.092,"#675341")
	art.box(hall,Vector3(0,.028,.08),Vector3(8.76,.16,2.61),"#b3a38c")
	craft.barrel(hall,Vector3(3.1,.13,-.55),.80)

func arch(p:Node3D,x:float,spring_y:float,z:float,r:float,band:float,depth:float,material:Material)->void:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 11:
		var a:=PI*i/11.+.004
		var b:=PI*(i+1)/11.-.004
		var outer:=r+band+(.075 if i==5 else 0.)
		var v:=PackedVector3Array()
		for layer:float in [-.5,.5]:
			for polar:Vector2 in [Vector2(a,r),Vector2(b,r),Vector2(b,outer),Vector2(a,outer)]:
				v.append(Vector3(x+cos(polar.x)*polar.y,spring_y+sin(polar.x)*polar.y,z+layer*depth))
		for ids:Array in [[3,2,1,0],[4,5,6,7],[5,4,0,1],[7,6,2,3],[4,7,3,0],[6,5,1,2]]:
			var n:Vector3=(v[ids[2]]-v[ids[0]]).cross(v[ids[1]]-v[ids[0]]).normalized()
			for k:int in [0,1,2,0,2,3]:
				st.set_normal(n)
				st.add_vertex(v[ids[k]])
	var mi:=MeshInstance3D.new()
	mi.mesh=st.commit();mi.material_override=material;p.add_child(mi)

# Reuses the waterfront's existing building, with a working shade gallery
# facing the arriving cart and a return along the public side.
func ropewalk(shop:Node3D)->void:
	var gallery:=art.group(shop,Vector3(-5.52,0.,.05))
	gallery.rotation.y=-PI*.5
	var wood:=MATERIAL.sample(1,"#685847",1.9,true,.51)
	var deck:=art.box(gallery,Vector3(0,.23,1.05),Vector3(5.74,.40,2.30),"#80715c")
	deck.material_override=wood
	for x:float in [-2.67,.05,2.67]:
		art.box(gallery,Vector3(x,1.48,2.),Vector3(.16,2.75,.16),"#495e59")
		art.beam(gallery,Vector3(x,2.30,1.98),Vector3(x,2.97,.98),.084,"#716350")
		art.box(gallery,Vector3(x,.56,2.),Vector3(.25,.67,.25),"#9c8b70")
	var shelter:=art.box(gallery,Vector3(0,3.05,1.03),Vector3(6.18,.18,2.69),"#576d67")
	shelter.rotation.x=.145
	art.box(gallery,Vector3(0,2.81,2.35),Vector3(6.23,.18,.15),"#326466")
	for x:float in [-2.21,-1.35]:
		craft.barrel(gallery,Vector3(x,.43,.78),.83)
	var bench:=art.box(gallery,Vector3(1.51,.98,1.27),Vector3(2.04,.14,.68),"#87755d")
	bench.material_override=wood
	for x:float in [.68,2.35]:
		art.box(gallery,Vector3(x,.70,1.27),Vector3(.15,.60,.58),"#5f5846")
	var dormer:=art.group(shop,Vector3(-1.30,2.86,1.66))
	art.box(dormer,Vector3(0,.88,0),Vector3(3.18,1.70,1.70),"#ceb88e")
	preload("res://island_pantiles.gd").cover(dormer,3.25,1.85,1.73,"#965e43")
	for x:float in [-.81,.67]:
		art.window(dormer,Vector3(x,.98,.87),.88,.92)
	var rig:=art.group(shop,Vector3(-3.61,3.91,2.91))
	art.beam(rig,Vector3(0,0,-.18),Vector3(0,0,1.22),.115,"#655442")
	art.beam(rig,Vector3(0,-1.05,0),Vector3(0,0,1.03),.087,"#776446")
	art.beam(rig,Vector3(0,0,1.08),Vector3(0,-1.53,1.08),.026,"#483d31")
	var drum:=art.cyl(rig,Vector3(0,-.22,1.08),.19,.19,.16,"#795f42",12)
	drum.rotation.z=PI*.5

# The beacon is the same story lamp that answers the bell; the lantern has a
# balcony, copper hood and real openings visible from the cart and from the sea.
func lantern(tower:Node3D,flame:Node3D)->void:
	flame.position.y=6.98;flame.scale*=.67
	var body:=craft.mineral("#b7a486","#89795f")
	for tier:Vector3 in [Vector3(.23,1.99,.38),Vector3(1.07,1.76,.22),Vector3(5.79,1.44,.22),Vector3(6.12,1.60,.27)]:
		art.cyl(tower,Vector3.UP*tier.x,tier.y,tier.y-.05,tier.z,"#c4b18d",12).material_override=body
	for i in 8:
		var t:=TAU*i/8.
		var p:=Vector3(cos(t),0,sin(t))
		var q:=Vector3(cos(t+TAU/8.),0,sin(t+TAU/8.))
		art.beam(tower,p*.89+Vector3.UP*6.23,p*.89+Vector3.UP*7.64,.065,"#374f4f")
		art.beam(tower,p*1.48+Vector3.UP*6.25,p*1.48+Vector3.UP*6.78,.038,"#5b6659")
		art.beam(tower,p*1.48+Vector3.UP*6.78,q*1.48+Vector3.UP*6.78,.042,"#526257")
	art.cyl(tower,Vector3.UP*7.65,1.28,1.19,.17,"#45615d",8)
	art.cyl(tower,Vector3.UP*8.04,1.22,.21,.69,"#58726a",8)
	art.cyl(tower,Vector3.UP*8.55,.105,.029,.44,"#68573c",12)
	for y:float in [2.13,4.22]:
		var window:=art.group(tower,Vector3(-1.52+(y-2.13)*.084,y,.14))
		window.rotation.y=-PI*.47
		art.window(window,Vector3.ZERO,.56,.93)

func open_warehouse(shop:Node3D)->void:
	var timber:=MATERIAL.sample(1,"#806043",2.0,true,.77)
	art.box(shop,Vector3(0,2.85,2.82),Vector3(9.07,.34,.46),"#78624c").material_override=timber
	for x:float in [-4.06,-.79,.14,3.12]:
		art.box(shop,Vector3(x,1.36,2.80),Vector3(.17,2.68,.41),"#5b6d63")
	art.box(shop,Vector3(0,3.03,0),Vector3(10.3,.16,5.28),"#6e553e")
	for x:float in [-3.3,-.15,2.6]:
		art.box(shop,Vector3(x,2.75,.22),Vector3(.16,.33,4.98),"#5b4b38").material_override=timber
	art.box(shop,Vector3(0,.18,.22),Vector3(10.32,.13,4.90),"#887861")
	for x:float in [-2.71,-1.41]:
		art.crate(shop,Vector3(x,.79,.18),1.08)
	art.crate(shop,Vector3(-2.24,1.77,.11),.91)
	for x:float in [1.07,2.29]:
		craft.barrel(shop,Vector3(x,.26,.64),1.02)
	var rack:=art.group(shop,Vector3(-.05,0,-1.14))
	for x:float in [-3.85,3.70]:
		art.box(rack,Vector3(x,1.21,0),Vector3(.16,2.3,.24),"#605445")
	art.box(rack,Vector3(0,1.53,0),Vector3(7.85,.13,.71),"#6e5941")
	for j in 7:
		var coil:=art.ring(rack,Vector3(-2.95+j*.17,1.94,.01),.33,.071,"#ae9269")
		coil.rotation.z=PI*.5
	var ballast:=art.group(shop,Vector3(2.41,.26,1.64))
	for j in 3:
		art.box(ballast,Vector3(-j*.38,.16+j*.011,0),Vector3(.32,.28,.91),"#ad9677")
	var bounce:=OmniLight3D.new()
	bounce.position=Vector3(-1.2,1.85,.68);bounce.light_color=Color("#ffdfa5")
	bounce.light_energy=.48;bounce.omni_range=4.75;bounce.light_specular=.08
	bounce.distance_fade_enabled=true;bounce.distance_fade_begin=26.;bounce.distance_fade_length=12.
	shop.add_child(bounce)
