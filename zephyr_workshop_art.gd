extends RefCounted

const Art = preload("res://workshop.gd")
const Materials = preload("res://harbour_materials.gd")
const Mason = preload("res://quarry_stone.gd")
const Craft = preload("res://coastal_craft.gd")
var art := Art.new()


func block(p:Node3D, at:Vector3, size:Vector3, color:String, type:int) -> MeshInstance3D:
	var shape := art.box(p, at, size, color)
	shape.material_override = Materials.sample(type, color, 1.7 if type==1 else 2.65, true, .62)
	return shape

func strut(p:Node3D, a:Vector3, b:Vector3, width:float, tint:String) -> void:
	var timber := block(p, (a+b)*.5, Vector3(width,a.distance_to(b),width), tint, 1)
	timber.quaternion = Quaternion(Vector3.UP, (b-a).normalized())

# Arched wedges are solid all the way to the end of the vault. Their open
# centre lets light reach the bread and the masonry reveal catches sidelight.
func arch(p:Node3D, center:Vector3, inner:float, outer:float, length:float, count:int, tint:String) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	for i in count:
		var a := PI*i/count+.009
		var b := PI*(i+1)/count-.009
		var vertices := PackedVector3Array()
		for x in [0.,length]:
			for radius in [inner,outer]:
				for angle:float in [a,b]:
					vertices.append(center+Vector3(x,sin(angle)*radius,cos(angle)*radius))
		for ids:Array in [[0,2,3,1],[5,7,6,4],[0,1,5,4],[2,6,7,3],[0,4,6,2],[1,3,7,5]]:
			for j in [ids[0],ids[1],ids[2],ids[0],ids[2],ids[3]]:st.add_vertex(vertices[j])
	st.generate_normals()
	var facade := MeshInstance3D.new()
	facade.mesh = st.commit()
	var fired:=ShaderMaterial.new()
	fired.shader=preload("res://oven_firebrick.gdshader")
	fired.set_shader_parameter("brick",Color(tint))
	fired.set_shader_parameter("mineral",preload("res://art/limestone_scan.jpg"))
	facade.material_override=fired
	p.add_child(facade)

func bakery(land, house:Node3D) -> void:
	var body := art.group(house)
	# The diagonal counter opens on two sides. A deep rear wall, shelf and a
	# shaded roof lining are physically separated from the shutter plane.
	block(body,Vector3(0,.075,0),Vector3(4.46,.18,6.0),"#a59177",0)
	block(body,Vector3(1.99,1.83,0),Vector3(.30,3.62,5.84),"#a89173",0)
	block(body,Vector3(0,1.82,2.81),Vector3(3.93,3.61,.24),"#c4ad87",0)
	block(body,Vector3(1.36,1.77,-2.8),Vector3(1.42,3.53,.29),"#ae9377",0)
	block(body,Vector3(0,.34,-2.80),Vector3(4.18,.65,.31),"#ba9f7c",0)
	for z in [-2.82,2.82]:
		block(body,Vector3(-2.10,1.63,z),Vector3(.32,3.2,.34),"#694b3a",1)
		block(body,Vector3(-2.10,.24,z),Vector3(.48,.47,.53),"#92765a",0)
		strut(body,Vector3(-2.10,2.47,z),Vector3(-2.10,3.26,z-signf(z)*.81),.17,"#927153")
		strut(body,Vector3(-2.10,2.61,z),Vector3(-1.45,3.27,z),.15,"#967552")
	block(body,Vector3(-2.12,3.37,0),Vector3(.35,.37,6.22),"#523e36",1)
	block(body,Vector3(-2.33,3.51,0),Vector3(.09,.10,6.22),"#ba9c65",2)
	for z in [-2.93,-1.92,-.93,0.,.92,1.89,2.93]:
		strut(body, Vector3(-2.54,3.52,z),Vector3(0,4.71,z),.18,"#704f3c")
		strut(body, Vector3(0,4.71,z),Vector3(2.45,3.58,z),.18,"#704f3c")
	for sign_x in [-1.,1.]:
		var board := block(body,Vector3(sign_x*1.29,4.04,0),Vector3(2.89,.19,6.50),"#553b30",1)
		board.rotation.z=-sign_x*.432
	var roof:=art.group(body)
	roof.rotation.y=PI*.5
	preload("res://island_pantiles.gd").cover(roof,6.06,4.56,3.67,"#a56d51")
	var flue:=block(body,Vector3(1.16,4.53,-.55),Vector3(.77,2.02,.78),"#b19478",0)
	flue.material_override=Mason.blocks("#ac876c","#8a7060")
	block(body,Vector3(1.16,5.40,-.55),Vector3(.93,.16,.94),"#845a42",0)
	art.cyl(body,Vector3(1.16,5.61,-.55),.29,.23,.39,"#9c644c",12)
	for z in [-1.95,-.34,1.35]:
		block(body,Vector3(1.76,1.00,z),Vector3(.67,.11,1.34),"#80593d",1)
		block(body,Vector3(1.61,1.88,z),Vector3(.87,.10,1.53),"#7b5940",1)
		for j in 3:
			var jar:=art.jar(body,Vector3(1.54,1.93,z+(j-1)*.43),.38,["#8d6951","#b0946c","#597370"][j])
	# A broad working counter and inward-lifting teal hatches. The shutters
	# own their hinges, so the closed shop remains readable on a low-wind visit.
	for j in 2:
		var side := -1. if j==0 else 1.
		var pivot:=art.group(house,Vector3(-2.14,2.95,side*1.74))
		for k in 5:
			block(pivot,Vector3(0,-.71,-side*(k+.5)*.343),Vector3(.085,1.43,.337),"#426d65" if k%3 else "#49786c",1)
		for y in [-.50,.50]:
			block(pivot,Vector3(-.068,y-.71,-side*.86),Vector3(.08,.11,1.74),"#80948a",1)
			block(pivot,Vector3(-.119,y-.71,-side*.17),Vector3(.065,.10,.39),"#494e48",2)
		land.shutters.append(pivot)
	var board:=block(body,Vector3(-2.14,1.36,0),Vector3(.88,.16,3.99),"#b68c64",1)
	var front:=block(body,Vector3(-1.99,.73,0),Vector3(.20,1.08,3.69),"#7f6250",1)
	for piece:MeshInstance3D in [board,front]:
		var finish:=ShaderMaterial.new()
		finish.shader=preload("res://bakery_counter.gdshader")
		finish.set_shader_parameter("counter_front",piece==front)
		finish.set_shader_parameter("grain",preload("res://art/lodge_gravel.jpg"))
		piece.material_override=finish
	# A simple sheaf sign is readable side-on from the crane and the road.
	var signboard:=art.cyl(body,Vector3(-2.52,3.35,.10),.49,.49,.12,"#344f4d",24)
	signboard.rotation.z=PI*.5
	art.ring(body,Vector3(-2.60,3.35,.10),.448,.029,"#c3a479").rotation.z=PI*.5
	for j in 3:
		var foot:=Vector3(-2.61,3.06,.09)
		var tip:=Vector3(-2.61,3.65-absf(j-1)*.11,.09+(j-1)*.22)
		art.beam(body,foot,tip,.021,"#dbc18a")
		for k in 3:
			var grain:=art.ball(body,foot.lerp(tip,.5+k*.18),Vector3(.043,.104,.054),"#d7b579",true)
			grain.rotation.x=(j-1)*.38
	land.craft.batch(body)

func windlass(land, mill:Node3D) -> void:
	var frame := art.group(mill)
	# Heavy triangular lift frame over the actual travelling sack.
	for z in [-2.35,1.07]:
		block(frame,Vector3(-5.00,1.71,z),Vector3(.20,3.38,.23),"#76543c",1)
		block(frame,Vector3(-5.00,.30,z),Vector3(.27,.29,.29),"#4d5149",2)
		strut(frame,Vector3(-5.00,2.48,z),Vector3(-5.00,3.47,z-signf(z)*.62),.16,"#8c684b")
	block(frame,Vector3(-5.00,3.54,-.70),Vector3(.28,.27,3.64),"#876047",1)
	# A dark timber bay behind the moving lift provides a shadowed backplate.
	block(frame,Vector3(-3.07,1.62,-1.32),Vector3(.24,2.72,2.14),"#604938",1)
	for s in [-1.,1.]:
		strut(frame,Vector3(-3.24,.34,-1.32+s*.97),Vector3(-3.24,2.92,-1.32-s*.97),.11,"#84664a")
	var wheel:Node3D=land.winding
	wheel.position=Vector3(-4.48,1.58,-.39)
	for x in [-.18,.19]:
		var tyre:=art.ring(wheel,Vector3(x,0,0),.87,.09,"#72553c")
		tyre.rotation.z=PI*.5
		tyre.material_override=Materials.sample(1,"#825c41",.8,false,.52)
		art.ring(wheel,Vector3(x-.022,0,0),.91,.038,"#575441").rotation.z=PI*.5
		for k in 8:
			var ang:=k*TAU/8.
			art.beam(wheel,Vector3(x,.23*cos(ang),.23*sin(ang)),Vector3(x,.84*cos(ang),.84*sin(ang)),.075,"#9c7451")
	for k in 14:
		var ang:=k*TAU/14.
		art.beam(wheel,Vector3(-.20,.86*cos(ang),.86*sin(ang)),Vector3(.22,.86*cos(ang),.86*sin(ang)),.049,"#b29268")
	art.cyl(wheel,Vector3(-.28,0,0),.16,.16,.17,"#a88d5c",8).rotation.z=PI*.5
	land.craft.batch(frame)
	land.craft.batch(wheel)

func tower_woodwork(land,mill:Node3D)->void:
	var shell:=art.group(mill)
	# The cap turns over an iron track. Repeated corbels carry a narrow ring
	# walk so the sailmaker can reach the upper bearing from the rear.
	for j in 20:
		var ang:=j*TAU/20.
		var ang2:=(j+1)*TAU/20.
		var v:=Vector3(cos(ang),0,sin(ang))
		var w:=Vector3(cos(ang2),0,sin(ang2))
		var foot:=v*2.65+Vector3.UP*7.48
		var foot2:=w*2.65+Vector3.UP*7.48
		strut(shell,foot,foot2,.13,"#755941")
		if j%2==0:
			strut(shell,v*2.56+Vector3.UP*7.05,v*2.76+Vector3.UP*7.51,.13,"#867056")
		var cap:=v*2.80+Vector3.UP*7.59
		var cap2:=w*2.80+Vector3.UP*7.59
		strut(shell,cap,cap2,.14,"#574f48")
		# The front yaw bearing is clear of the spinning sails.
		if absf(ang-PI)<.81:continue
		if j%2==0:
			strut(shell,cap,v*2.80+Vector3.UP*8.02,.071,"#615746")
		strut(shell,v*2.80+Vector3.UP*8.02,w*2.80+Vector3.UP*8.02,.041,"#766e54")
	# A shadowed entrance jamb behind the pulley line grounds the machinery.
	for side in [-1.,1.]:
		var stone:=block(shell,Vector3(-3.29,.95,side*.68),Vector3(.33,1.84,.27),"#b6a286",0)
		stone.material_override=Mason.blocks("#b8a58a","#8d806e")
	arch(shell,Vector3(-3.51,1.78,0),.55,.82,.24,11,"#bba788")
	land.craft.batch(shell)
