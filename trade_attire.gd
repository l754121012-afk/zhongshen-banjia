extends RefCounted

# Profiles are drawn from the bottom of the hat to the crown:
# height, side radius, front radius. Both the crown and brim are real volume.
const MILLER:Array[Vector3]=[Vector3(.018,.286,.269),Vector3(.004,.469,.417),Vector3(.035,.553,.452),Vector3(.056,.550,.451),Vector3(.074,.386,.355),Vector3(.087,.335,.301),Vector3(.155,.326,.285),Vector3(.268,.270,.246),Vector3(.301,.226,.203),Vector3(.315,.005,.005)]
const BAKER:Array[Vector3]=[Vector3(.002,.345,.300),Vector3(.033,.365,.321),Vector3(.126,.350,.306),Vector3(.152,.341,.303),Vector3(.201,.394,.331),Vector3(.284,.408,.337),Vector3(.346,.342,.280),Vector3(.375,.215,.190),Vector3(.355,.005,.005)]
const VOTIVE:Array[Vector3]=[Vector3(-.034,.344,.291),Vector3(-.013,.373,.324),Vector3(.078,.378,.327),Vector3(.160,.348,.300),Vector3(.229,.254,.230),Vector3(.260,.134,.122),Vector3(.268,.005,.005)]
const SEGMENTS:=48
static var hats:Dictionary={}
static var aprons:Dictionary={}
static var pigments:Dictionary={}

static func dye(base:String,trim:String,line:float)->ShaderMaterial:
	if not pigments.has(base):
		var material:=ShaderMaterial.new()
		material.shader=preload("res://bell_sailcloth.gdshader")
		material.set_shader_parameter("flax",preload("res://art/kiln_linen.png"))
		material.set_shader_parameter("dye",Color(base))
		material.set_shader_parameter("hem",Color(trim))
		material.set_shader_parameter("hem_height",line)
		material.set_shader_parameter("hem_width",.018)
		pigments[base]=material
	return pigments[base]

static func dress(actor:Node3D,hat:Node3D,role:String)->void:
	if not hats.has(role):hats[role]=hat_pattern(role)
	var crown:=MeshInstance3D.new()
	crown.mesh=hats[role]
	hat.add_child(crown)
	if role=="miller":
		hat.rotation.z=-.065
		crown.material_override=dye("#b58d56","#65564c",.646)
	elif role=="baker":
		hat.rotation.z=.095
		crown.material_override=dye("#dccfb0","#aaa18a",.232)
	else:
		crown.material_override=dye("#6d897c","#c0ad76",.298)
	if not aprons.has(role):aprons[role]=apron_pattern(role)
	var garment:=MeshInstance3D.new()
	garment.mesh=aprons[role]
	actor.add_child(garment)
	if role=="miller":garment.material_override=dye("#a88965","#735c4a",.932)
	elif role=="baker":garment.material_override=dye("#d4c3a4","#966d53",.896)
	else:garment.material_override=dye("#768c80","#c9b47b",.913)

static func hat_pattern(role:String)->ArrayMesh:
	var profile:=MILLER if role=="miller" else BAKER if role=="baker" else VOTIVE
	var cloth:=SurfaceTool.new()
	cloth.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in profile.size():
		var ring:Vector3=profile[row]
		for col in SEGMENTS+1:
			var u:=float(col)/SEGMENTS
			var v:=float(row)/(profile.size()-1)
			var angle:=TAU*u
			var brim:=0.
			var shift:=Vector2.ZERO
			var wrinkle:=1.
			if role=="miller":
				# Turn the side brim up, and press a crease along the straw crown.
				brim=smoothstep(.36,.55,ring.y)*(.059*sin(angle+.6)+.024*cos(2.*angle))
				brim-=.043*smoothstep(.235,.31,ring.x)*pow(maxf(0.,cos(2.*angle)),3.)
				shift.x=-.025*v
			elif role=="baker":
				wrinkle+=.066*sin(13.*angle+v*.38)*smoothstep(.14,.24,ring.x)
				shift=Vector2(.064,-.031)*smoothstep(.13,.34,ring.x)
			else:
				shift.x=.097*v*v
				brim=.035*sin(angle)*pow(1.-v,2.)
			cloth.set_uv(Vector2(u,v))
			cloth.add_vertex(Vector3(ring.y*sin(angle)*wrinkle+shift.x,ring.x+brim,ring.z*cos(angle)*wrinkle+shift.y))
	for row in profile.size()-1:
		for col in SEGMENTS:
			var a:=row*(SEGMENTS+1)+col
			for index:int in [a,a+SEGMENTS+2,a+1,a,a+SEGMENTS+1,a+SEGMENTS+2]:cloth.add_index(index)
	cloth.generate_normals()
	cloth.generate_tangents()
	return cloth.commit()

static func apron_pattern(role:String)->ArrayMesh:
	var cloth:=SurfaceTool.new()
	cloth.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in 14:
		for col in 26:
			var u:=col/25.
			var v:=row/13.
			var side:=u*2.-1.
			var width:=lerpf(.185,.342,smoothstep(.17,.61,v))
			var x:=side*width
			var y:=1.17-.76*v
			var z:=.297+.014*sin(12.*u+.77*v)*v-.132*side*side
			if role=="miller":
				x+=.041*(1.-v)
				y+=.083*(u-.33)*v+.026*sin(4.*u)*v
			elif role=="baker":
				y+=.061*side*side*v
				z+=.012*cos(6.*u)*v
			else:
				# The votive keeper wears a diagonal stole ending near the left hip.
				x=.215-.43*v+side*.105
				z=.295-.110*pow(x/.36,2.)
				y=1.236-.65*v+.039*side*(1.-v)
			cloth.set_uv(Vector2(u,v))
			cloth.set_normal(Vector3(x*1.85,-.04,1.).normalized())
			cloth.add_vertex(Vector3(x,y,z))
	for row in 13:
		for col in 25:
			var a:=row*26+col
			for index:int in [a,a+1,a+27,a,a+27,a+26]:cloth.add_index(index)
	cloth.generate_tangents()
	return cloth.commit()
