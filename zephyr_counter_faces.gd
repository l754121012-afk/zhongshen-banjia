extends RefCounted

const Eyes=preload("res://inn_potter_eyes.gd")
const Art=preload("res://workshop.gd")
var head:Node3D
var eyes:=Eyes.new()
var lips:MeshInstance3D
var older:=false

func fit(actor:Node3D,role:String)->void:
	head=actor.find_child("Gaze",true,false)
	older=role=="neighbour"
	var skin:=head.get_node("head_E5AD80") as MeshInstance3D
	preload("res://inn_potter_portrait.gd").new().refine_face(skin)
	var clay:=ShaderMaterial.new()
	clay.shader=preload("res://inn_potter_skin.gdshader")
	clay.set_shader_parameter("face",true)
	clay.set_shader_parameter("pigment",Color("#bd8868" if older else ("#d19772" if role=="baker" else "#ce9879")))
	clay.set_shader_parameter("profile",.94 if older else (-.48 if role=="baker" else .35))
	clay.set_shader_parameter("weathering",.89 if older else .13)
	skin.material_override=clay
	for child in ["head_DB9770","head_D99473","Lids","BrowL","BrowR","Smile","Speech"]:head.get_node(child).hide()
	head.scale*=Vector3(1.06,.95,1.03) if older else Vector3(.96,1.05,.97)
	eyes.fit(head,older)
	actor.set_meta(&"fitted_gaze",eyes)
	var art:=Art.new()
	# Hair is kept close to the cook's cap and the neighbour's temples.
	for side:float in [-1.,1.]:
		for i in 3:
			var lock:=art.ball(head,Vector3(side*(.318+i*.013),.29+i*.054,.12-i*.065),Vector3(.103,.235-i*.017,.132),"#887a65" if older else ("#593925" if role=="baker" else "#69503a"))
			lock.rotation.x=-.41
	if role=="baker":
		var neckwear:=art.group(actor,Vector3(0,1.344,0))
		var wrap:=art.ring(neckwear,Vector3.ZERO,.158,.047,"#a26a51")
		wrap.scale=Vector3(1.14,.71,.89)
		wrap.rotation.z=-.08
		var tie:=art.ball(neckwear,Vector3(-.11,-.035,.125),Vector3(.117,.082,.079),"#925a45")
		tie.rotation.z=-.42
		for i in 2:
			var end:=art.ball(neckwear,Vector3(-.12-.054*i,-.083-.044*i,.135),Vector3(.056,.148,.034),"#ad785e")
			end.rotation.z=-.35+.62*i
		art.ball(head,Vector3(0,.26,-.31),Vector3(.42,.36,.33),"#57372a")
	# A curved, tapered lip line follows the raised cheek corners.
	var band:=SurfaceTool.new()
	band.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 18:
		for v:Vector2i in [Vector2i(0,0),Vector2i(1,0),Vector2i(1,1),Vector2i(0,0),Vector2i(1,1),Vector2i(0,1)]:
			var u:=(i+v.x)/18.
			var x:=(u-.5)*(.237 if older else .24)
			var y:=.155+.018*pow(2.*u-1.,2.)+(.012+.009*sin(PI*u))*v.y
			var z:=eyes.skin_depth(x,y)+.005
			band.set_normal(Vector3(x,-.08,1.).normalized())
			band.add_vertex(Vector3(x,y,z))
	lips=MeshInstance3D.new()
	lips.mesh=band.commit()
	var ink:=StandardMaterial3D.new()
	ink.albedo_color=Color("#88564c" if older else "#a35248")
	ink.cull_mode=BaseMaterial3D.CULL_DISABLED
	lips.material_override=ink
	head.add_child(lips)

func watch(person:Node3D,point:Vector3,t:float,smile:float)->void:
	var aim:=person.global_basis.inverse()*(point-head.global_position).normalized()
	var camera:=person.get_viewport().get_camera_3d()
	var glance:=aim
	if is_instance_valid(camera):
		var audience:=person.global_basis.inverse()*(camera.global_position-head.global_position).normalized()
		glance=aim.lerp(audience,.31*smile).normalized()
	var yaw:=clampf(atan2(glance.x,glance.z),-.85,.85)
	var pitch:=clampf(-atan2(aim.y,Vector2(aim.x,aim.z).length()),-.29,.32)
	head.rotation=Vector3(pitch,yaw,(.044 if older else -.041)*smile)
	var blink:=absf(fmod(t+(.94 if older else .31),3.87)-.14)
	eyes.animate(smoothstep(.015,.12,blink),.12+.29*smile,Vector2(atan2(aim.x,aim.z)-yaw,pitch))
	lips.rotation.z=.035*smile
