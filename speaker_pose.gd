extends RefCounted
# Eye, brow, jaw and neck pivots are authored on the same sculpture as the courier.
var head:Node3D
var lids:Node3D
var pupils:Node3D
var smile:Node3D
var mouth:Node3D
var brow_l:Node3D
var brow_r:Node3D
var surface_eyes:RefCounted
var offset:=0.0
var articulation:=preload("res://speaker_articulation.gd").new()

func bind(person:Node3D,blink_offset:float)->void:
	head=person.find_child("Gaze",true,false)
	lids=head.get_node("Lids");pupils=lids.get_node("Pupils")
	smile=head.get_node("Smile");mouth=head.get_node("Speech")
	brow_l=head.get_node("BrowL");brow_r=head.get_node("BrowR")
	offset=blink_offset;mouth.hide();smile.hide()
	articulation.fit(head)
	if person.has_meta(&"fitted_gaze"):surface_eyes=person.get_meta(&"fitted_gaze")
	# Hats, scarves and hair follow the neck. Costume props are authored in actor space.
	for prop in person.get_children():
		if prop is Node3D and prop.position.y>=1.305:prop.reparent(head,true)

func perform(dt:float,t:float,look:Vector2,mood:float,speaking:bool)->void:
	var ease:=1.-exp(-dt*10.)
	head.rotation.y=lerp_angle(head.rotation.y,look.x,ease)
	articulation.animate(dt,t,mood,speaking,offset)
	var beat:=articulation.aperture
	head.rotation.x=lerp_angle(head.rotation.x,look.y+beat*.046-articulation.breath*.043,ease)
	head.rotation.z=lerpf(head.rotation.z,mood*.055,ease)
	var blink:=absf(fmod(t+offset,3.87)-.14)
	lids.scale.y=lerpf(.08,.96,smoothstep(.018,.12,blink))*(1.-maxf(0.,mood)*.15)
	if surface_eyes:surface_eyes.animate(lids.scale.y,maxf(0.,mood)*.68,look)
	pupils.position.x=look.x*.014
	brow_l.rotation.z=lerpf(brow_l.rotation.z,mood*.27+sin(t*4.1)*beat*.07,ease)
	brow_r.rotation.z=lerpf(brow_r.rotation.z,-mood*.27,ease)
