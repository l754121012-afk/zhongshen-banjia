extends Node3D

const RunningWater:=preload("res://spring_runwater.gd")
var waters:Array[MeshInstance3D]=[]
var glints:Array[MeshInstance3D]=[]
var garden_jet:MeshInstance3D
var garden_gate:MeshInstance3D
var beds:Array[MeshInstance3D]=[]

func build(a,land,cistern:Node3D)->void:
	# The closed conduit lies below the vineyard. Its open inspection bays
	# follow a descending hydraulic grade from the wheel to the orchard.
	for site:Vector3 in [Vector3(99.8,3.90,7.0),Vector3(76,3.55,-2.0),Vector3(54,2.70,-4.5)]:
		var bay:Node3D=a.group(self,site)
		var base:float=land.ground(Vector2(site.x,site.z))-site.y
		land.obstacles(Vector2(site.x,site.z),Vector2(2.2,.57))
		a.box(bay,Vector3(0,base*.5-.18,0),Vector3(3.9,maxf(.36,-base+.23),1.12),"#b9a480")
		a.box(bay,Vector3(0,-.035,0),Vector3(4.3,.18,1.05),"#988267")
		for side in [-1.,1.]:
			a.box(bay,Vector3(0,.13,side*.49),Vector3(4.4,.32,.15),"#d2b592")
		for end in [-1.,1.]:
			a.box(bay,Vector3(end*2.,.29,0),Vector3(.57,.18,1.25),"#c3ab89")
		waters.append(a.box(bay,Vector3(0,.115,0),Vector3(3.95,.055,.82),"#66aca8"))
		glints.append(a.ball(bay,Vector3.ZERO,Vector3(.47,.024,.09),"#cbe0c9",true))
	var sluice:Node3D=a.group(cistern,Vector3(1.96,.76,.24))
	a.box(sluice,Vector3(.78,-.34,0),Vector3(1.72,.76,.87),"#ad9779")
	for side in [-1.,1.]:
		a.box(sluice,Vector3(.72,.10,side*.42),Vector3(1.86,.31,.16),"#d5b78e")
	waters.append(a.box(sluice,Vector3(.70,.08,0),Vector3(1.56,.04,.64),"#67b5ae"))
	glints.append(a.ball(sluice,Vector3.ZERO,Vector3(.28,.022,.085),"#daead3",true))
	garden_gate=a.box(sluice,Vector3(-.10,.22,0),Vector3(.13,.62,.83),"#826951")
	garden_jet=a.beam(sluice,Vector3(-.14,.08,0),Vector3(-.60,-.22,0),.13,"#85cfc1")
	# From the basin overflow, two shallow furrows feed the four flower beds.
	for side:float in [-1.,1.]:
		var drain:Node3D=a.group(cistern,Vector3(0,.21,1.73))
		a.box(drain,Vector3(side*1.88,-.04,0),Vector3(3.77,.10,.36),"#96785c")
		for z:float in [-.20,.20]:
			a.box(drain,Vector3(side*1.88,.045,z),Vector3(3.80,.12,.11),"#b69a72")
		var film:MeshInstance3D=a.box(drain,Vector3(0,.044,0),Vector3(.005,.031,.30),"#74b8a8")
		film.material_override=RunningWater.material(0,side)
		beds.append(film)
	var downhill:=RunningWater.material(0,-1.)
	for section in waters:section.material_override=downhill
	present(0.,0,0.,0.)

func present(t:float,step:int,arrival:float,ceremony:float)->void:
	for i in waters.size():
		var reach:=1. if step>=4 else (smoothstep(1.8+i*.32,2.12+i*.32,arrival) if step>=3 else 0.)
		var length:=1.56 if i==3 else 3.95
		var upstream:=.70+length*.5 if i==3 else length*.5
		waters[i].visible=reach>.002
		glints[i].visible=reach>.002
		waters[i].scale.x=maxf(.001,length*reach)
		waters[i].position.x=upstream-.5*length*reach
		if reach>.002:
			var phase:=fposmod(t*.59+i*.29,1.)
			glints[i].position=waters[i].position+Vector3((.5-phase)*length*reach*.84,.041,.10*sin(phase*TAU))	
	var opened:=smoothstep(0.,.45,4.2-ceremony) if step>=4 else 0.
	garden_gate.position.y=.22+opened*.48
	garden_jet.visible=opened>.05
	var garden_age:=4.2-ceremony if step>=4 else 0.
	var reach:=smoothstep(.72,2.42,garden_age)
	for i in beds.size():
		var side:=1. if i==1 else -1.
		beds[i].visible=reach>.001
		beds[i].scale.x=maxf(.002,3.77*reach)
		beds[i].position.x=side*1.885*reach