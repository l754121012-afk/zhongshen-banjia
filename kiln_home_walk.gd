extends Node3D

var art:=preload("res://workshop.gd").new()
var plank:Node3D
var deck:Vector3
var edge:Vector3
var landing:Vector3
var ferry:Node3D
var deck_on_boat:Vector3
var rail_on_boat:Vector3
var passage_x:=.52
var age:=0.
var heel:=AudioStreamPlayer3D.new()
const END:=3.58

func _ready()->void:
	plank=art.group(self)
	for side in [-1,1]:
		art.box(plank,Vector3(side*.135,0.,0.),Vector3(.26,.065,1.),"#95764f")
	for j in 8:
		art.box(plank,Vector3(0.,.04,(j-3.5)/8.),Vector3(.51,.023,.018),"#b99a6d")
	plank.hide()
	add_child(heel)
	heel.stream=preload("res://audio/quay_heel.wav")
	heel.unit_size=5.;heel.max_distance=16.;heel.volume_db=-13.

func depart(person:Node3D,boat:Node3D)->void:
	age=0.
	ferry=boat
	deck_on_boat=boat.to_local(person.global_position)
	person.reparent(self,true)
	deck=to_local(person.global_position)
	landing=Vector3(clampf(deck.x+.6,-3.8,3.62),.18,-1.43)
	passage_x=.52 if landing.x<1.32 else 2.12
	var towards:=boat.to_local(to_global(landing))
	rail_on_boat=Vector3(clampf(towards.x,-2.8,2.8),.49,clampf(towards.z,-1.02,1.02))
	var rail_at:=to_local(boat.to_global(rail_on_boat))
	if Vector2(rail_at.x-landing.x,rail_at.z-landing.z).length()<.64:
		rail_on_boat=rail_on_boat.move_toward(deck_on_boat,.68)
	lay_plank()

func lay_plank()->void:
	deck=to_local(ferry.to_global(deck_on_boat))
	edge=to_local(ferry.to_global(rail_on_boat))
	var span:=landing-edge
	if span.length()>.1:
		plank.position=(edge+landing)*.5-Vector3.UP*.06
		plank.basis=Basis.looking_at(-span.normalized(),Vector3.UP).scaled_local(Vector3(1,1,span.length()))
	plank.visible=span.length()>.1

func walk(dt:float,person:Node3D,regular:Node3D)->bool:
	var before:=age
	age+=dt
	if age<=1.32:lay_plank()
	var a:=deck
	var b:=edge
	var u:=smoothstep(0.,.37,age)
	var end:=to_local(regular.global_position)
	if age>=.37:
		a=edge;b=landing;u=smoothstep(.37,1.32,age)
	if age>=1.32:
		plank.hide()
		a=landing;b=Vector3(passage_x,.18,-.58);u=clampf((age-1.32)/.36,0.,1.)
	if age>=1.68:
		a=Vector3(passage_x,.18,-.58);b=Vector3(passage_x,.18,.65);u=clampf((age-1.68)/.40,0.,1.)
	if age>=2.08:
		a=Vector3(passage_x,.18,.65);b=Vector3(1.43,.18,1.30);u=clampf((age-2.08)/.37,0.,1.)
	if age>=2.45:
		a=Vector3(1.43,.18,1.30);b=end;u=smoothstep(2.45,3.08,age)
	var stride:=sin(age*16.)*(1.-smoothstep(2.80,2.98,age))
	var p:=a.lerp(b,u)
	if age>=2.45:
		p.x=lerpf(a.x,b.x,.18*u+.82*smoothstep(.46,.92,u))
		p.y=lerpf(a.y,b.y,(floorf(u*5.)+smoothstep(.18,.78,fmod(u*5.,1.)))/5.)
	person.position=p+Vector3.UP*.046*absf(stride)
	var direction:=b-a
	var wave:=smoothstep(2.86,3.08,age)*(1.-smoothstep(3.36,END,age))
	if age>=2.92:direction=deck-end
	person.rotation.y=rotate_toward(person.rotation.y,atan2(direction.x,direction.z),dt*8.)
	person.get_node("LegL").rotation.x=.52*stride
	person.get_node("LegR").rotation.x=-.52*stride
	person.get_node("ArmL").rotation.x=-.24-.27*stride
	person.get_node("ArmR").rotation=Vector3(-.22+.22*stride-1.37*wave,0.,wave*(.72+.21*sin(age*22.)))
	if before<1.32 and age>=1.32 or before<2.69 and age>=2.69:
		heel.global_position=person.global_position
		heel.pitch_scale=.91 if age<2. else 1.13
		heel.play()
	var settle:=smoothstep(3.35,END,age)
	person.rotation.y=lerp_angle(person.rotation.y,regular.rotation.y,settle)
	person.get_node("ArmR").rotation.x=lerpf(person.get_node("ArmR").rotation.x,-1.12,settle)
	return age>=END
