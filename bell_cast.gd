extends Node3D

var art:=preload("res://workshop.gd").new()
var tongue:Node3D
var body:Node3D
var eyelids:Array[Node3D]=[]
var eyes:Array[Node3D]=[]
var wake:=0.0
var bronze:ShaderMaterial
var carrier:Node3D
var lashings:Array[Node3D]=[]

func _ready()->void:
	body=art.group(self)
	# Turned lip and cast flutes. The crown and the working points stay at their seats.
	var profile:Array[Vector2]=[
		Vector2(.66,.04),Vector2(.752,.058),Vector2(.784,.090),
		Vector2(.781,.133),Vector2(.753,.151),Vector2(.716,.176),
		Vector2(.666,.237),Vector2(.571,.386),Vector2(.542,.452),
		Vector2(.484,.685),Vector2(.467,.802),Vector2(.455,.879),
		Vector2(.439,.947),Vector2(.443,.973),Vector2(.427,1.016),
		Vector2(.364,1.077),Vector2(.275,1.125),Vector2(.181,1.164),
		Vector2(.112,1.183),Vector2(.02,1.183),Vector2(.02,1.10),
		Vector2(.32,1.05),Vector2(.39,.93),Vector2(.49,.44),Vector2(.66,.04)]
	var surf:=SurfaceTool.new();surf.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in profile.size()-1:
		for j in 72:
			for pair:Vector2i in [Vector2i(0,0),Vector2i(0,1),Vector2i(1,1),Vector2i(0,0),Vector2i(1,1),Vector2i(1,0)]:
				var v:=profile[i+pair.x]
				var az:=TAU*(j+pair.y)/72.
				var shoulder:=smoothstep(.69,.97,v.y)*(1.-smoothstep(.99,1.17,v.y))
				var radius:=v.x+.033*shoulder*pow(.5+.5*cos(az*12.),2.)
				surf.add_vertex(Vector3(radius*cos(az),v.y,radius*sin(az)))
	surf.generate_normals()
	var hull:=MeshInstance3D.new();body.add_child(hull);hull.mesh=surf.commit()
	bronze=cast_surface()
	hull.material_override=bronze
	for v:Vector2 in [Vector2(.755,.13),Vector2(.586,.38),Vector2(.453,.85),Vector2(.425,1.)]:
		art.ring(body,Vector3.UP*v.y,v.x,.023,"#d7ad66")
	var crown:=art.ring(body,Vector3.UP*1.30,.17,.052,"#9f804f");crown.rotation.x=PI*.5
	for side:float in [-1.,1.]:
		var cheek:=art.ring(body,Vector3(side*.14,1.17,0),.112,.031,"#95734c")
		cheek.rotation=Vector3(PI*.5,.32*side,0.)
		cheek.scale=Vector3(.89,1.,1.25)
	face_panel(0.);face_panel(-PI*.5)
	tongue=art.group(body,Vector3.UP*.94)
	art.beam(tongue,Vector3.ZERO,Vector3.DOWN*.83,.043,"#6f5439");art.ball(tongue,Vector3.DOWN*.88,Vector3(.23,.28,.23),"#d29b56")


func face_panel(az:float)->void:
	var seat:=art.group(body);seat.rotation.y=az
	var mask:=art.group(seat,Vector3(0,.63,.524));mask.rotation.x=.26
	var plate:=MeshInstance3D.new()
	plate.mesh=preload("res://cast_listening_face.gd").make()
	mask.add_child(plate)
	for side in [-1.,1.]:
		var lid:=art.group(mask,Vector3(side*.065,.043,.091));eyelids.append(lid)
		art.beam(lid,Vector3(-.038,0,0),Vector3(.037,.005*side,0),.012,"#795e44")
		var eye:=art.ball(mask,Vector3(side*.065,.042,.088),Vector3(.052,.035,.018),"#68ae9a");eyes.append(eye)

func answer(amount:float,dt:float)->void:
	update_lashings()
	var target:=clampf(amount,0.,1.)
	if wake!=target:
		wake=lerpf(wake,target,1.-exp(-dt*11.))
		if absf(target-wake)<.001:wake=target
		bronze.set_shader_parameter("answer_strength",wake)
	for j in eyes.size():
		eyes[j].visible=wake>.055;eyes[j].scale.y=.035*maxf(.07,wake)
		eyelids[j].position.y=.043+.024*wake

# The wave crests are cast into the lower waist. Their exposed edges polish
# warm, while salt-green patina stays in the low bronze between them.
func cast_surface()->ShaderMaterial:
	var material:=ShaderMaterial.new()
	material.shader=preload("res://bell_tide_bronze.gdshader")
	return material

func update_lashings()->void:
	if not is_instance_valid(carrier) or get_parent()!=carrier:
		for strap in lashings:strap.hide()
		return
	if lashings.is_empty():
		for side in [-1.,1.]:
			var strap:=art.group(self)
			lashings.append(strap)
			for section in 2:
				var span:=art.group(strap)
				art.box(span,Vector3.ZERO,Vector3(.105,1.,.024),"#914b37")
				for edge in [-1.,1.]:
					art.box(span,Vector3(.039*edge,0,0),Vector3(.013,1.,.028),"#ddbd83")
			var hook:=art.ring(strap,Vector3.ZERO,.091,.026,"#c29c5f")
			hook.rotation.z=PI*.5
	for i in lashings.size():
		var side:=float(2*i-1)
		var strap:=lashings[i]
		strap.show()
		var top:=Vector3(0,1.44,.51*side)
		var foot:=to_local(carrier.to_global(Vector3(-1.84,1.32,1.01*side)))
		var slack:=clampf(1.63-top.distance_to(foot),0.,.43)
		var fold:=top.lerp(foot,.56)+Vector3(0,-slack*.70,side*slack*.22)
		place_web(strap.get_child(0),top,fold)
		place_web(strap.get_child(1),fold,foot)
		strap.get_child(2).position=foot

func place_web(span:Node3D,start:Vector3,finish:Vector3)->void:
	var direction:=finish-start
	var normal:=Vector3.BACK.cross(direction).normalized()
	var lateral:=direction.normalized().cross(normal)
	span.transform=Transform3D(Basis(lateral,direction,normal),start.lerp(finish,.5))
