extends Node3D

var swimmers:Array[Node3D]=[]
var tails:Array[Node3D]=[]

func build(art)->void:
	for i in 3:
		var fish:Node3D=art.group(self)
		swimmers.append(fish)
		art.ball(fish,Vector3.ZERO,Vector3(.59,.16,.18),"#b3c9a3",true)
		art.ball(fish,Vector3(.12,.047,0),Vector3(.32,.085,.155),"#91b2a1",true)
		var tail:Node3D=art.group(fish,Vector3(-.25,0,0))
		tails.append(tail)
		for side in [-1,1]:
			var fin:MeshInstance3D=art.ball(tail,Vector3(-.071,.048*side,0),Vector3(.23,.07,.055),"#ccad6b",true)
			fin.rotation.z=-side*.42
		fish.hide()

func swim(river,land,t:float)->void:
	for i in swimmers.size():
		var fish:=swimmers[i]
		var gap:=2.1+i*.94+.63*sin(t*1.45+i)
		var length:float=river.front-river.back
		fish.visible=river.ready_water() and length>gap+.35
		if not fish.visible:continue
		var center:Vector2=river.follow_point(gap)
		var tangent:Vector2=(river.follow_point(gap-.26)-river.follow_point(gap+.26)).normalized()
		var at:=center+tangent.orthogonal()*(.35*sin(i*2.4+t*2.05))
		var phase:=fposmod(t*.54+i*.33,1.)
		var jump:=sin(PI*phase/.32) if phase<.32 else 0.
		fish.position=land.surface(at)+Vector3.UP*(.09+.42*jump)
		fish.rotation.y=-tangent.angle()
		fish.rotation.z=.48*cos(PI*phase/.32) if jump>.12 else 0.
		fish.scale=Vector3.ONE*smoothstep(gap+.35,gap+1.3,length)
		tails[i].rotation.y=.52*sin(t*15.+i)
