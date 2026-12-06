extends RefCounted

const Cloth=preload("res://work_cloth.gd")
static var crown_pattern:ArrayMesh
static var peak_pattern:ArrayMesh
static var collar_pattern:ArrayMesh
static var blue:ShaderMaterial

static func dress(actor:Node3D,hat:Node3D)->void:
	for pigment in ["head_E4A647","body_A76C47","body_C29564","body_E4A647","body_E7D8B9"]:
		var remnant:=actor.find_child(pigment,true,false) as MeshInstance3D
		if remnant:remnant.hide()
	var head:=actor.find_child("Gaze",true,false) as Node3D
	var skin:=head.get_node("head_E5AD80") as MeshInstance3D
	preload("res://inn_potter_portrait.gd").new().refine_face(skin)
	var face:=ShaderMaterial.new()
	face.shader=preload("res://inn_potter_skin.gdshader")
	face.set_shader_parameter("pigment",Color("#ce9e7b"))
	face.set_shader_parameter("face",true)
	skin.material_override=face
	var nose:=head.get_node("head_DB9770") as Node3D
	nose.scale*=Vector3(.49,.59,.47)
	nose.position.z-=.016
	head.get_node("Smile").position.z+=.034
	head.get_node("Speech").position.z+=.034
	for key in ["head_D99473","Lids","BrowL","BrowR"]:
		head.get_node(key).hide()
	var eyes:=preload("res://inn_potter_eyes.gd").new()
	eyes.fit(head)
	eyes.animate(.96,0.,Vector2.ZERO)
	actor.set_meta(&"fitted_gaze",eyes)
	var jacket:=Cloth.linen("#365364")
	for piece:MeshInstance3D in actor.find_children("body_267A73","MeshInstance3D",true,false):
		piece.material_override=jacket
	if not crown_pattern:
		crown_pattern=cap()
		peak_pattern=visor()
		collar_pattern=storm_collar()
		blue=ShaderMaterial.new()
		blue.shader=preload("res://bell_sailcloth.gdshader")
		blue.set_shader_parameter("flax",preload("res://art/kiln_linen.png"))
		blue.set_shader_parameter("dye",Color("#344952"))
		blue.set_shader_parameter("hem",Color("#c9a771"))
		blue.set_shader_parameter("hem_height",.244)
		blue.set_shader_parameter("hem_width",.035)
	hat.rotation.z=.07
	attach(hat,crown_pattern,blue,"PilotCrown")
	attach(hat,peak_pattern,Cloth.linen("#493d37"),"PilotBrim")
	attach(actor,collar_pattern,Cloth.linen("#748783"),"PilotCollar")

static func attach(parent:Node3D,mesh:ArrayMesh,mat:Material,part_name:String)->void:
	var piece:=MeshInstance3D.new()
	piece.name=part_name
	piece.mesh=mesh
	piece.material_override=mat
	parent.add_child(piece)

static func cap()->ArrayMesh:
	var cloth:=SurfaceTool.new()
	cloth.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings:Array[Vector3]=[Vector3(.002,.362,.303),Vector3(.045,.370,.313),Vector3(.091,.365,.307),Vector3(.11,.383,.322),Vector3(.145,.430,.373),Vector3(.186,.424,.370),Vector3(.218,.362,.328),Vector3(.238,.190,.182),Vector3(.236,.001,.001)]
	for row in rings.size():
		var ring:=rings[row]
		for col in 41:
			var u:=col/40.
			var theta:=TAU*u
			var crown:=smoothstep(.08,.19,ring.x)
			var y:=ring.x+crown*(.030*cos(theta)-.030*sin(theta))
			cloth.set_uv(Vector2(u,float(row)/(rings.size()-1)))
			cloth.add_vertex(Vector3(ring.y*sin(theta)-.034*crown,y,ring.z*cos(theta)+.038*crown))
	grid(cloth,rings.size(),41,true)
	return cloth.commit()

static func visor()->ArrayMesh:
	var brim:=SurfaceTool.new()
	brim.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in 5:
		for col in 27:
			var x:=col/26.*2.-1.
			var depth:=row/4.
			var curve:=sqrt(maxf(0.,1.-x*x))
			var z:=.073+.237*curve+depth*(.027+.142*curve)
			var y:=.042-.025*x*x-.040*depth
			brim.set_uv(Vector2(float(col)/26.,depth))
			brim.add_vertex(Vector3(x*(.34+.013*depth),y,z))
	grid(brim,5,27,false)
	return brim.commit()

static func storm_collar()->ArrayMesh:
	var collar:=SurfaceTool.new()
	collar.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in 5:
		var v:=row/4.
		for col in 43:
			var u:=col/42.
			var theta:=lerpf(.12,TAU-.25,u)
			var front:=maxf(0.,cos(theta))
			
			var y:=1.288-v*(.142+.121*pow(front,4.)+.042*maxf(0.,-cos(theta)))
			var radius:=.130
			var depth:=.117
			var pattern:=preload("res://courier_jacket.gd").CUT
			for step in pattern.size()-1:
				var lo:Vector3=pattern[step]
				var hi:Vector3=pattern[step+1]
				if y>=lo.x and y<=hi.x:
					var t:=(y-lo.x)/(hi.x-lo.x)
					radius=lerpf(lo.y,hi.y,t)
					depth=lerpf(lo.z,hi.z,t)
					break
			radius+=.018
			depth+=.029
			collar.set_uv(Vector2(u,v))
			collar.add_vertex(Vector3(radius*sin(theta),y,depth*cos(theta)))
	grid(collar,5,43,false)
	return collar.commit()

static func grid(surface:SurfaceTool,rows:int,columns:int,rising:bool)->void:
	for row in rows-1:
		for col in columns-1:
			var a:=row*columns+col
			var triangle:Array=[a,a+columns+1,a+1,a,a+columns,a+columns+1] if rising else [a,a+1,a+columns+1,a,a+columns+1,a+columns]
			for index in triangle:surface.add_index(index)
	surface.generate_normals()
	surface.generate_tangents()
