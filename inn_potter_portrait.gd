extends RefCounted

var gaze:=preload("res://inn_potter_eyes.gd").new()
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
			&"head_B95747":part.hide()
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
	gaze.fit(pose.head)
	pose.lids.hide();pose.brow_l.hide();pose.brow_r.hide()
	lips=Node3D.new()
	pose.head.add_child(lips)
	mouth_band(lips,false)
	teeth=mouth_band(lips,true)
	lips.hide()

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
	gaze.animate(pose.lids.scale.y,joy,Vector2(pose.head.rotation.y,pose.head.rotation.x))
	var smiling:=joy>.45
	lips.visible=smiling
	pose.articulation.piece.visible=not smiling

func apron_point(u:float,v:float)->Vector3:
	var width:=lerpf(.82,.69,smoothstep(.08,.46,v))
	width=lerpf(width,.41,smoothstep(.58,.95,v))
	var x:=(u-.5)*width
	var y:=.38+.805*v+.018*sin(u*PI*2.+.3)*(1.-v)
	var wrap:=sqrt(maxf(.012,1.-pow(x/.401,2.)-pow((y-.87)/.384,2.)))
	var front:=maxf(.19+.046*(1.-v),.14+.25*wrap)
	var fold:=.021*sin(u*PI*5.3+v*.75)*(.47+.53*(1.-v))
	return Vector3(x,y,front+.022+fold)

func fit_apron(actor:Node3D)->void:
	var bib:=SurfaceTool.new()
	bib.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in 24:
		for col in 24:
			for corner:Vector2i in [Vector2i(0,0),Vector2i(1,1),Vector2i(1,0),Vector2i(0,0),Vector2i(0,1),Vector2i(1,1)]:
				var u:float=(col+corner.x)/24.
				var v:float=(row+corner.y)/24.
				var tangent:=apron_point(u+.002,v)-apron_point(u-.002,v)
				var upward:=apron_point(u,v+.002)-apron_point(u,v-.002)
				bib.set_normal(tangent.cross(upward).normalized())
				bib.set_uv(Vector2(u,v))
				bib.add_vertex(apron_point(u,v))
	var mesh:=add_mesh(actor,bib,Color("#476b71"))
	var textile:=ShaderMaterial.new()
	textile.shader=preload("res://inn_work_apron.gdshader")
	textile.set_shader_parameter("linen",preload("res://art/kiln_linen.png"))
	mesh.material_override=textile

func fold_headcloth(binding:Node3D)->void:
	binding.get_child(0).hide()
	preload("res://inn_kerchief.gd").new().sew(binding)

# The founder and the potter share the baked surface but own their skin materials.
func refine_face(part:MeshInstance3D)->void:
	part.mesh=preload("res://art/workers/rounded_face.res")
