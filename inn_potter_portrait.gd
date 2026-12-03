extends RefCounted

static var rounded_skin:ArrayMesh
var creases:Node3D
var lips:Node3D
var teeth:MeshInstance3D

func fit(actor:Node3D,pose)->void:
	var face_skin:=ShaderMaterial.new()
	face_skin.shader=preload("res://inn_potter_skin.gdshader")
	face_skin.set_shader_parameter("pigment",Color("#e3aa83"))
	face_skin.set_shader_parameter("face",true)
	var weave:Dictionary={}
	for part:MeshInstance3D in actor.find_children("*","MeshInstance3D",true,false):
		match part.name:
			&"head_E5AD80":
				refine_face(part)
				part.material_override=face_skin
			&"head_DB9770":part.hide()
			&"head_D99473":part.hide()
		var base:=part.material_override as ShaderMaterial
		if base and base.shader==preload("res://kiln_linen.gdshader"):
			if not weave.has(base):
				var fabric:=ShaderMaterial.new()
				fabric.shader=preload("res://inn_potter_linen.gdshader")
				for key in ["dye","linen","woven_band","loose"]:
					fabric.set_shader_parameter(key,base.get_shader_parameter(key))
				weave[base]=fabric
			part.material_override=weave[base]

	fit_apron(actor)
	fold_headcloth(actor.find_child("KilnKerchief",true,false))
	creases=Node3D.new()
	pose.head.add_child(creases)
	for side:float in [-1.,1.]:
		var brow:=SurfaceTool.new()
		brow.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 16:
			for j in 8:
				for corner:Vector2i in [Vector2i(0,0),Vector2i(0,1),Vector2i(1,1),Vector2i(0,0),Vector2i(1,1),Vector2i(1,0)]:
					var t:float=(i+corner.x)/16.
					var a:float=(j+corner.y)*TAU/8.
					var thickness:=.002+.0075*pow(sin(PI*t),.57)
					var normal:=Vector3(0.,cos(a),sin(a))
					brow.set_normal(normal)
					brow.add_vertex(Vector3(side*(.064+.15*t),.292+.027*sin(PI*t)+.001*t,.356-.070*t+.010*sin(PI*t))+normal*thickness)
		add_mesh(creases,brow,Color("#583d33"))
	lips=Node3D.new()
	pose.head.add_child(lips)
	mouth_band(lips,false)
	teeth=mouth_band(lips,true)
	creases.hide();lips.hide()

func add_mesh(parent:Node3D,builder:SurfaceTool,col:Color)->MeshInstance3D:
	var mesh:=MeshInstance3D.new()
	mesh.mesh=builder.commit()
	var mat:=StandardMaterial3D.new()
	mat.albedo_color=col;mat.roughness=.75;mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mesh.material_override=mat
	parent.add_child(mesh)
	return mesh

func mouth_band(parent:Node3D,enamel:bool)->MeshInstance3D:
	var strip:=SurfaceTool.new()
	strip.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in 25:
		var x:float=(i/24.*2.-1.)*(.090 if enamel else .113)
		var u:=x/.113
		var arc:=maxf(0.,1.-u*u)
		for upper in [false,true]:
			var y:=.146-.013*arc if upper else .146-.057*arc
			if enamel:y=.145-.015*arc if upper else .143-.033*arc
			# The grin follows the cheek curvature and pitches into the chin at its lower edge.
			var z:=.020+.335*sqrt(maxf(.01,1.-pow(x/.38,2.)-pow((y-.25)/.34,2.)))+.008
			if enamel:z+=.005
			strip.set_normal(Vector3(x/.38,(y-.25)/.34,1.).normalized());strip.add_vertex(Vector3(x,y,z))
	return add_mesh(parent,strip,Color("#f0d7b6") if enamel else Color("#744739"))

func animate(pose,joy:float)->void:
	pose.lids.scale.y*=lerpf(.68,.10,joy)
	var smiling:=joy>.45
	creases.visible=smiling;lips.visible=smiling
	pose.lids.visible=not smiling
	pose.smile.visible=not smiling
	pose.brow_l.rotation.z=lerpf(.08,-.10,joy)
	pose.brow_r.rotation.z=lerpf(-.08,.12,joy)
	pose.brow_l.scale.y=.82
	pose.brow_r.scale.y=.82
	pose.brow_l.position.y=.397-.008*joy
	pose.brow_r.position.y=.397-.008*joy

func apron_point(x:float,y:float)->Vector3:
	var wrap:=sqrt(maxf(.028,1.-pow(x/.395,2.)-pow((y-.87)/.378,2.)))
	return Vector3(x,y,.14+.25*wrap+.007*sin(x*35.+y*3.))

func fit_apron(actor:Node3D)->void:
	var bib:=SurfaceTool.new()
	bib.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in 14:
		for col in 16:
			for corner:Vector2i in [Vector2i(0,0),Vector2i(1,0),Vector2i(1,1),Vector2i(0,0),Vector2i(1,1),Vector2i(0,1)]:
				var u:float=1.-(col+corner.x)/16.
				var v:float=(row+corner.y)/14.
				var x:float=(u-.5)*lerpf(.67,.43,smoothstep(.54,1.,v))
				var y:=.60+.565*v-.009*cos(PI*x/.34)
				bib.set_normal(Vector3(x*2.9,(y-.9)*2.8,1.).normalized())
				bib.set_uv(Vector2(u,v))
				bib.add_vertex(apron_point(x,y))
	var mesh:=add_mesh(actor,bib,Color("#61767a"))
	var textile:=ShaderMaterial.new()
	textile.shader=preload("res://inn_potter_linen.gdshader")
	textile.set_shader_parameter("linen",preload("res://art/kiln_linen.png"))
	textile.set_shader_parameter("dye",Color("#7b9390"))
	textile.set_shader_parameter("apron",true)
	mesh.material_override=textile

func fold_headcloth(binding:Node3D)->void:
	var band:=binding.get_child(0) as MeshInstance3D
	var binding_material:=band.material_override.duplicate() as ShaderMaterial
	binding_material.set_shader_parameter("headwrap",true)
	band.material_override=binding_material
	band.scale.x*=1.08
	band.scale.z*=1.08
	for layer in 2:
		var strip:=SurfaceTool.new()
		strip.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for i in 65:
			var a:=TAU*i/64.
			var rise:=.035*sin(a+.64*layer)+.012*sin(a*2.)
			for seam in [0.,1.]:
				var r:float= .461+.006*seam+.004*layer
				var y:float=-.073+.068*layer+.018*seam+rise
				strip.set_normal(Vector3(sin(a),.23,cos(a)).normalized())
				strip.add_vertex(Vector3(r*sin(a),y,r*.906*cos(a)))
		add_mesh(binding,strip,Color("#b76146") if layer==0 else Color("#a84e37"))
# The imported head contains a sphere and separate ear shells. Subdivide only
# the spherical surface; the continuous skin shader sculpts the nose and cheeks.
func refine_face(part:MeshInstance3D)->void:
	if rounded_skin:
		part.mesh=rounded_skin
		return
	var smooth:=SurfaceTool.new()
	smooth.begin(Mesh.PRIMITIVE_TRIANGLES)
	for surface in part.mesh.get_surface_count():
		var arrays:=part.mesh.surface_get_arrays(surface)
		var vertices:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
		var normals:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
		var indices:PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
		for i in range(0,indices.size(),3):
			var a:=vertices[indices[i]]
			var b:=vertices[indices[i+1]]
			var c:=vertices[indices[i+2]]
			if maxf(maxf(absf(a.length()-.5),absf(b.length()-.5)),absf(c.length()-.5))<.003:
				round_face_triangle(smooth,a,b,c,2)
			else:
				for j in 3:
					smooth.set_normal(normals[indices[i+j]])
					smooth.add_vertex(vertices[indices[i+j]])
	smooth.index()
	rounded_skin=smooth.commit()
	part.mesh=rounded_skin

func round_face_triangle(builder:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,depth:int)->void:
	if depth==0:
		for p:Vector3 in [a,b,c]:
			builder.set_normal(p.normalized())
			builder.add_vertex(p)
		return
	var ab:=(a+b).normalized()*.5
	var bc:=(b+c).normalized()*.5
	var ca:=(c+a).normalized()*.5
	round_face_triangle(builder,a,ab,ca,depth-1)
	round_face_triangle(builder,ab,b,bc,depth-1)
	round_face_triangle(builder,ca,bc,c,depth-1)
	round_face_triangle(builder,ab,bc,ca,depth-1)