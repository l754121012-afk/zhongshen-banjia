extends RefCounted

# Paving is laid level with the actors, with a battered edge at the junction to the lane.
static func apron(yard:Node3D)->ShaderMaterial:
	var perimeter:=PackedVector2Array([
		Vector2(-13.35,-11.30),Vector2(-11.78,-12.53),Vector2(-2.06,-12.53),
		Vector2(-.82,-10.85),Vector2(-.82,-6.64),Vector2(.54,-6.32),
		Vector2(.54,-3.72),Vector2(-.82,-3.38),Vector2(-.82,-1.15),
		Vector2(-2.67,-1.15),Vector2(-2.69,-.74),Vector2(-6.24,-.74),
		Vector2(-6.66,-1.58),Vector2(-9.33,-1.58),Vector2(-9.80,-2.0),
		Vector2(-12.64,-2.0),Vector2(-13.35,-3.46)])
	var face:=SurfaceTool.new()
	face.begin(Mesh.PRIMITIVE_TRIANGLES)
	var indices:=Geometry2D.triangulate_polygon(perimeter)
	for id in indices:
		var p:=perimeter[id]
		face.set_normal(Vector3.UP)
		face.add_vertex(Vector3(p.x,.018,p.y))
	for i in perimeter.size():
		var p:=perimeter[i]
		var q:=perimeter[(i+1)%perimeter.size()]
		var a:=Vector3(p.x,.018,p.y)
		var b:=Vector3(q.x,.018,q.y)
		var normal:=(b-a).cross(Vector3.UP).normalized()
		for v:Vector3 in [a,b,b-Vector3.UP*.37,a,b-Vector3.UP*.37,a-Vector3.UP*.37]:
			face.set_normal(normal)
			face.add_vertex(v)
	var paving:=MeshInstance3D.new()
	paving.mesh=face.commit()
	var material:=ShaderMaterial.new()
	material.shader=preload("res://foundry_apron.gdshader")
	material.set_shader_parameter("grit",preload("res://art/lodge_gravel.jpg"))
	material.set_shader_parameter("limestone",preload("res://art/limestone_scan.jpg"))
	paving.material_override=material
	yard.add_child(paving)
	return material

static func shelter(body:Node3D, art, timber:Material)->void:
	var roof:Node3D=art.group(body,Vector3(-.52,0,-1.17))
	preload("res://island_pantiles.gd").cover(roof,7.30,3.45,3.12,"#955d43")
	for z in [-2.95,.57]:
		var eave:MeshInstance3D=art.box(body,Vector3(-.52,3.07,z),Vector3(7.86,.23,.22),"#644d3a")
		eave.material_override=timber
		for x in [-4.,2.98]:
			art.cyl(body,Vector3(x,.26,z),.38,.31,.56,"#a89677",8)
			var upright:MeshInstance3D=art.box(body,Vector3(x,1.71,z),Vector3(.24,2.85,.24),"#735741")
			upright.material_override=timber
			var dx:=.73 if x<0. else -.73
			art.beam(body,Vector3(x,2.43,z),Vector3(x+dx,3.06,z),.084,"#946e48").material_override=timber
	for i in 8:
		var x:float=-3.84+i*.93
		for side:float in [-1.,1.]:
			art.beam(body,Vector3(x,3.10,-1.17+side*1.77),Vector3(x,3.91,-1.17),.072,"#805d40")
	# A planked back wall keeps the forge readable in shade; the top opens under the rafters.
	for i in 21:
		var x:float=-3.93+i*.341
		art.box(body,Vector3(x,1.22,-2.95),Vector3(.332,2.43,.12),"#6b5844").material_override=timber
	art.beam(body,Vector3(-3.99,2.36,-2.83),Vector3(3.,2.36,-2.83),.087,"#826343").material_override=timber
	# Two halves of the mould dry in the left bay. The ribbed opening repeats the bell's lip.
	for half in 2:
		var rack:Node3D=art.group(body,Vector3(-3.31+half*.93,.62,-.31))
		rack.rotation.y=-.58+.37*half
		var radius:float=.37
		art.cyl(rack,Vector3.UP*.16,radius*.98,radius,.32,"#79624e",20)
		art.cyl(rack,Vector3.UP*.37,radius*1.21,radius,.11,"#b18d67",22)
		art.cyl(rack,Vector3.UP*.63,radius,radius*.67,.43,"#98744f",22)
		art.cyl(rack,Vector3.UP*.88,radius*.67,radius*.42,.10,"#b08a62",22)
		for y in [.37,.45,.79]:
			art.ring(rack,Vector3.UP*y,radius*(1.15 if y<.5 else .70),.028,"#b49b72")
