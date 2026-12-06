extends Node3D

# Compact storm cover tied below the rear window, clear of the loading bed.
const LENGTH := 1.86
const RADIUS := .205
const WRAP_SEGMENTS := 50
const WIDTH_SEGMENTS := 28
var cloth := ShaderMaterial.new()
var last_draught := -1.0

func mount(truck: Node3D, art) -> void:
	name = "StormCover"
	truck.add_child(self)
	position = Vector3(.95,1.32,0.)
	cloth.shader = preload("res://westwind_oilcloth.gdshader")
	cloth.set_shader_parameter("linen",preload("res://art/kiln_linen.png"))
	var roll := MeshInstance3D.new()
	roll.mesh = folded_canvas()
	roll.material_override = cloth
	add_child(roll)
	var flap:=MeshInstance3D.new()
	flap.mesh=canvas_lap()
	flap.material_override=cloth
	add_child(flap)
	for side:float in [-1.,1.]:
		fasten(art,side*.52)

func folded_canvas() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in WIDTH_SEGMENTS+1:
		var along := j / float(WIDTH_SEGMENTS)
		var z := (along-.5)*LENGTH
		var free := smoothstep(.025,.24,absf(absf(z)-.52))
		for i in WRAP_SEGMENTS+1:
			var v := i / float(WRAP_SEGMENTS)
			var rim := smoothstep(.76,1.,v)
			var theta := TAU*(v*1.18+.525)
			var radius := RADIUS*(.83+.17*v)*(1.-.10*(1.-free))+.014*cos(z*15.+.8*sin(theta))
			var point := Vector3(cos(theta)*radius, sin(theta)*radius*.92, z)
			# The final overlap hangs towards the bed and breaks the cylindrical silhouette.
			point.x -= rim*(.075+.038*free)
			point.y -= rim*(.057+.060*free+.019*cos(z*12.))
			surface.set_normal(Vector3(cos(theta),sin(theta)/.92,.06*sin(z*14.)).normalized())
			surface.set_color(Color(1.,rim*free,0.,1.))
			surface.set_uv(Vector2(along,v))
			surface.add_vertex(point)
	for j in WIDTH_SEGMENTS:
		for i in WRAP_SEGMENTS:
			var a := j*(WRAP_SEGMENTS+1)+i
			var b := a+WRAP_SEGMENTS+1
			for index:int in [a,b,a+1,a+1,b,b+1]:
				surface.add_index(index)
	# Dark, inset spiral folds close both exposed ends of the roll.
	for side:float in [-1.,1.]:
		var start := (WIDTH_SEGMENTS+1)*(WRAP_SEGMENTS+1)
		if side > 0.: start += (WRAP_SEGMENTS+1)*2
		for i in WRAP_SEGMENTS+1:
			var theta := i/float(WRAP_SEGMENTS)*TAU
			var n := Vector3(cos(theta),sin(theta)*.92,0.)
			for inside:float in [0.,1.]:
				surface.set_normal(Vector3.BACK*side)
				surface.set_color(Color(.56+.18*cos(theta),0.,0.,1.))
				surface.set_uv(Vector2(.5+side*.498,i/float(WRAP_SEGMENTS)))
				surface.add_vertex(n*(RADIUS*.91*inside)+Vector3.BACK*side*(LENGTH*.5-.007))
		for i in WRAP_SEGMENTS:
			var a := start+i*2
			for index:int in [a,a+1,a+3]:
				surface.add_index(index)
	return surface.commit()

# Outer layer falls across the rear face. Stitching and the two pressed-in
# keepers remain visible from the normal chase camera with a small load.
func canvas_lap()->ArrayMesh:
	var mesh:=SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in WIDTH_SEGMENTS+1:
		var u:=j/float(WIDTH_SEGMENTS)
		var z:=(u-.5)*LENGTH
		var free:=smoothstep(.018,.20,absf(absf(z)-.52))
		var fullness:=free*(.72+.28*cos(z*14.))
		for k in 5:
			var v:=k/4.
			var x:=lerpf(-.09,-.194-.080*fullness,v)+.021*sin(v*PI*2.+z*6.)*fullness
			var y:=lerpf(.167,-.139-.048*fullness,v)+.025*fullness*sin(z*11.+v)
			mesh.set_uv(Vector2(u,v))
			mesh.set_color(Color(.90+.08*k/4.,free*v,.94,1.))
			mesh.set_normal(Vector3(-1.,.57-.72*v,.15*cos(z*12.)).normalized())
			mesh.add_vertex(Vector3(x,y,z))
	for j in WIDTH_SEGMENTS:
		for k in 4:
			var a:=j*5+k
			for index:int in [a,a+5,a+1,a+1,a+5,a+6]:mesh.add_index(index)
	return mesh.commit()

func fasten(art, z:float) -> void:
	var binding := SurfaceTool.new()
	binding.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 27:
		var a := i/26.*TAU
		var radial := Vector3(cos(a),sin(a),0.)
		for edge:float in [-1.,1.]:
			binding.set_normal(radial)
			binding.add_vertex(Vector3(radial.x*.203,radial.y*.190,z+.042*edge))
	for i in 26:
		var a := i*2
		for vertex:int in [a,a+1,a+2,a+2,a+1,a+3]: binding.add_index(vertex)
	var belt := MeshInstance3D.new()
	belt.mesh=binding.commit()
	var leather:StandardMaterial3D=art.material("#624430")
	leather=leather.duplicate()
	leather.cull_mode=BaseMaterial3D.CULL_DISABLED
	leather.roughness=.68
	belt.material_override=leather
	add_child(belt)
	var buckle=art.box(self,Vector3(-.197,.060,z),Vector3(.035,.108,.125),"#a88a55")
	buckle.rotation.z=-.33
	var tongue=art.box(self,Vector3(-.213,.059,z),Vector3(.017,.060,.065),"#513b2b")
	tongue.rotation.z=buckle.rotation.z

func set_draught(speed:float) -> void:
	var amount := smoothstep(1.1,8.,absf(speed))
	if absf(amount-last_draught)>.035 or (amount==0. and last_draught!=0.):
		cloth.set_shader_parameter("draught",amount)
		last_draught=amount
