extends Node3D

# The lamp travels on a messenger line between the kiln's loading post and
# the skiff's short davit. Endpoints follow the actual berth and heading.
var art:=preload("res://workshop.gd").new()
var boat:Node3D
var shelf:Node3D
var shore_eye:Node3D
var deck_eye:Node3D
var cable:MeshInstance3D
var sling:MeshInstance3D
var block:Node3D
var line_out:=0.
var rider:=0.

const LOAD:=Vector3(-.82,.76,-.49)

func build(skiff:Node3D,source:Node3D)->void:
	boat=skiff
	shelf=source
	var post:=art.group(self,to_local(source.global_position))
	art.beam(post,Vector3(.40,-.65,-.44),Vector3(.40,2.27,-.44),.068,"#83614a")
	art.beam(post,Vector3(.40,1.88,-.44),Vector3(0,2.26,0),.054,"#97714f")
	art.beam(post,Vector3(.40,2.26,-.44),Vector3(0,2.26,0),.065,"#ba8e60")
	shore_eye=art.group(post,Vector3.UP*2.24)
	var davit:=art.group(boat,LOAD)
	art.beam(davit,Vector3(0,-.32,.47),Vector3(0,2.08,.47),.047,"#8e7158")
	art.beam(davit,Vector3(0,2.06,.47),Vector3(0,2.06,.02),.052,"#b38d61")
	art.beam(davit,Vector3(0,1.70,.47),Vector3(0,2.06,.10),.033,"#816246")
	deck_eye=art.group(davit,Vector3.UP*2.02)
	# Ceramic base rests on crossed cushioned slats above the deck.
	for x in [-.27,.27]:
		art.box(davit,Vector3(x,-.19,0),Vector3(.14,.28,.83),"#795d49")
	for z in [-.28,.28]:
		art.box(davit,Vector3(0,-.06,z),Vector3(.87,.12,.15),"#a58365")
	art.cyl(davit,Vector3(0,-.015,0),.32,.34,.06,"#648d82",18)
	cable=art.cyl(self,Vector3.ZERO,.025,.025,1.,"#c29b72",8)
	sling=art.cyl(self,Vector3.ZERO,.027,.027,1.,"#e3bd84",8)
	block=art.group(self)
	art.cyl(block,Vector3.ZERO,.114,.114,.106,"#ab824e",12).rotation.z=PI*.5
	art.ring(block,Vector3.DOWN*.12,.069,.018,"#77624a").rotation.x=PI*.5
	clear()

func strand(node:Node3D,a:Vector3,b:Vector3)->void:
	var span:=b-a
	node.global_position=(a+b)*.5
	if span.length_squared()>.000001:
		node.global_basis=Basis(Quaternion(Vector3.UP,span.normalized())).scaled_local(Vector3(1.,span.length(),1.))

func draw_line()->void:
	cable.visible=line_out>.015
	block.visible=cable.visible
	if not cable.visible:return
	var a:=shore_eye.global_position
	var b:=deck_eye.global_position
	strand(cable,a,a.lerp(b,line_out))
	block.global_position=a.lerp(b,rider*line_out)

func idle(dt:float,offering:bool)->void:
	line_out=move_toward(line_out,1. if offering else 0.,dt*2.6)
	if not offering:rider=move_toward(rider,0.,dt*2.8)
	draw_line()

func convey(node:Node3D,source:Vector3,target:Vector3,u:float)->void:
	line_out=1.
	rider=smoothstep(.12,.83,u)
	draw_line()
	var raised:=smoothstep(0.,.16,u)*(1.-smoothstep(.78,1.,u))
	var point:=source.lerp(target,rider)+Vector3.UP*.38*raised
	node.global_position=point
	# The side handles retain their shelf orientation at pickup, then turn into
	# the deck cradle as the moving block slows at the other end.
	var facing:=shelf.global_basis.orthonormalized().slerp(boat.global_basis.orthonormalized(),smoothstep(.16,.95,u))
	node.global_basis=facing
	sling.visible=u<.985
	strand(sling,block.global_position,node.to_global(Vector3.UP*1.4))


func clear()->void:
	line_out=0.;rider=0.
	cable.hide();sling.hide();block.hide()
