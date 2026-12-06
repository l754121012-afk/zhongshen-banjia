extends Node3D

var skiff:Node3D
var sailor:Node3D
var wave:=MeshInstance3D.new()
var water:=StandardMaterial3D.new()
var start_yaw:=0.
var lantern:Node3D
var wick:=StandardMaterial3D.new()

func setup(boat:Node3D)->void:
	skiff=boat
	for child in skiff.get_children():
		if child.has_node("ArmR") and child.has_node("LegL"):
			sailor=child
			start_yaw=sailor.rotation.y
	if sailor:
		var art:=preload("res://workshop.gd").new()
		lantern=art.group(sailor.get_node("ArmR"),Vector3(0,-.40,.11))
		var handle:=art.ring(lantern,Vector3.DOWN*.033,.112,.019,"#a67d46")
		handle.rotation.x=PI*.5
		wick.albedo_color=Color("#ffd08a");wick.emission_enabled=true;wick.emission=Color("#ffc777")
		var lens:=art.ball(lantern,Vector3.DOWN*.291,Vector3(.26,.33,.24),"#ffd99a")
		lens.material_override=wick
		for bar in [-1.,1.]:
			art.beam(lantern,Vector3(bar*.138,-.43,0),Vector3(bar*.118,-.14,0),.013,"#86633b")
		art.cyl(lantern,Vector3.DOWN*.44,.166,.158,.052,"#705941")
		art.cyl(lantern,Vector3.DOWN*.151,.174,.122,.065,"#8a6c44")
		lantern.hide()
	water.vertex_color_use_as_albedo=true;water.vertex_color_is_srgb=true
	water.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	water.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	water.cull_mode=BaseMaterial3D.CULL_DISABLED
	var surf:=SurfaceTool.new();surf.begin(Mesh.PRIMITIVE_TRIANGLES)
	# A broad curved crest breaks into short foamy streaks as it crosses the reef.
	for band in 3:
		for i in 40:
			if (i+band*3)%13==9 or (i+band)%17==12:continue
			var p:=crest(i,band)
			var q:=crest(i+1,band)
			var lip:=Vector3((.066 if band==0 else .036)*(.52+.48*sin(PI*(i+.5)/40.)),.005,0)
			surf.set_color(Color("#bdd9ce") if band==0 else Color("#91bbb5"))
			for v:Vector3 in [p,q,q+lip,p,q+lip,p+lip]:surf.add_vertex(v)
	surf.set_material(water);wave.mesh=surf.commit();wave.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(wave);hide()

func crest(i:int,band:int)->Vector3:
	var z:float=(i-20)*.22
	return Vector3(-z*z*.072+.035*sin(i*.9)+band*.34,0.,z)

func pose(age:float)->void:
	if age<.62 or age>7.3:
		if visible:finish()
		return
	show()
	var travel:=clampf((age-.64)/2.18,0.,1.)
	wave.visible=age<2.84
	wave.position=Vector3(lerpf(19.4,9.6,travel),-.84,32.6)
	water.albedo_color.a=smoothstep(.64,.96,age)*(1.-smoothstep(2.30,2.84,age))*.73
	var impulse:=maxf(age-1.62,0.)
	skiff.rotation.z=.091*sin(impulse*6.3)*exp(-impulse*1.72)
	if sailor:
		var wave_back:=smoothstep(1.7,2.45,age)*(1.-smoothstep(5.65,6.69,age))
		lantern.show()
		wick.emission_energy_multiplier=1.45+3.15*wave_back
		sailor.rotation.y=start_yaw-2.05*wave_back
		sailor.get_node("ArmR").rotation.z=wave_back*(2.33+.20*sin(7.1*age))
		sailor.get_node("ArmR").rotation.x=-.45*wave_back
		lantern.global_rotation=Vector3(.08*sin(age*6.4)*wave_back,skiff.rotation.y,.12*sin(age*7.1)*wave_back)

func finish()->void:
	hide()
	skiff.rotation.z=0.
	if sailor:
		sailor.rotation.y=start_yaw
		sailor.get_node("ArmR").rotation=Vector3.ZERO
		lantern.hide()
