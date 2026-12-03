extends RefCounted

const DURATION:=4.2
var crowns:Array[Node3D]=[]
var sizes:Array[Vector3]=[]
var delays:Array[float]=[]
var pool:MeshInstance3D
var jug:Node3D
var carried_at:Vector3
var ripe_focus:Vector3

func setup(parts:Array[Node3D],surface:MeshInstance3D,pitcher:Node3D)->void:
	pool=surface
	jug=pitcher
	carried_at=jug.position
	for i in parts.size():
		var part:=parts[i]
		crowns.append(part)
		sizes.append(part.scale)
		var distance:=absf(part.global_position.x-pool.global_position.x)
		delays.append(.58+distance*.17+.038*(i%6)+(0.42 if i%2==1 else 0.))
	ripe_focus=crowns[0].global_position

func pose(mature:bool,remaining:float)->void:
	var age:=DURATION-remaining if mature else 0.
	var fill:=smoothstep(0.,.9,age)
	pool.visible=fill>.001
	pool.scale.x=lerpf(.22,1.,fill)
	pool.scale.z=pool.scale.x
	pool.position.y=.469+.095*fill
	for i in crowns.size():
		var growth:=smoothstep(delays[i],delays[i]+.67,age)
		crowns[i].visible=growth>.002
		crowns[i].scale=sizes[i]*maxf(.001,growth)
	var dip:=smoothstep(.18,1.10,age)*(1.-smoothstep(1.28,2.0,age))
	var worker:=jug.get_parent() as Node3D
	worker.rotation.z=-.27*dip
	worker.position.x=-2.55+.38*dip
	jug.position=carried_at+Vector3(.20,-.39,.06)*dip
	jug.rotation.z=-.48*dip
