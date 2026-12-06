extends RefCounted

const Art=preload("res://workshop.gd")
var a:=Art.new()
var basket:Node3D
var arms:Array[Node3D]=[]
var wearer:Node3D
var handles:Array[Vector3]=[]
var face:=preload("res://zephyr_counter_faces.gd").new()
var loaf:Node3D

func make(people,actor:Node3D)->void:
	wearer=actor
	face.fit(actor,"neighbour")
	var neckwear:=a.group(actor,Vector3(0,1.337,0))
	for i in 2:
		var border:=a.ring(neckwear,Vector3(0,.03*i,0),.157,.050-.007*i,"#617970" if i==0 else "#869182")
		border.rotation.z=.09
		border.scale=Vector3(1.18,.76,.93)
	var shawl:=a.ball(neckwear,Vector3(.087,-.084,.133),Vector3(.108,.223,.048),"#6c8077")
	shawl.rotation.z=.27
	basket=a.group(actor,Vector3(0,.97,.44))
	preload("res://zephyr_bakery_goods.gd").new().weave(basket)
	for side:float in [-1.,1.]:
		handles.append(Vector3(side*.397,.28,0))
		var grip=preload("res://zephyr_counter_grip.gd").new()
		actor.add_child(grip)
		grip.fit(actor.get_node("ArmL" if side<0. else "ArmR"),side,"#71856e")
		actor.get_node("ArmL" if side<0. else "ArmR").hide()
		arms.append(grip)
	loaf=people.loaf(basket,Vector3(0,.012,0))
	loaf.scale=Vector3.ONE*.87
	loaf.hide()

func offer(age:float,walk:float)->void:
	var meet:=smoothstep(3.03,3.85,age)
	var received:=smoothstep(4.10,4.50,age)
	basket.position=Vector3(0,1.00+.060*meet-.13*received+.031*sin(walk*PI*5.)*sin(PI*walk),.40+.105*meet-.16*received)
	wearer.rotation.x=.078*meet-.12*received
	wearer.rotation.z=.035*received
	basket.rotation.x=-.11*meet+.17*received
	for i in arms.size():
		var hand=arms[i]
		hand.reach(wearer.to_local(basket.to_global(handles[i])),basket.basis.z)
