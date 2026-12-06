extends Node3D

const Water:=preload("res://spring_runwater.gd")
var cup:Node3D
var cascade:Node3D
var ripple:MeshInstance3D
var flag:Node3D
var active_amount:=0.

func build(a,gauge:Node3D,metal:Material)->void:
	gauge.add_child(self)
	# A side weir begins at the upper edge of the green operating band.
	position=Vector3(-.68,1.90,-.44)
	var lip:MeshInstance3D=a.box(self,Vector3(-.13,-.02,-.02),Vector3(.67,.082,.36),"#937449")
	lip.material_override=metal
	for edge:float in [-1.,1.]:
		a.box(self,Vector3(-.12,.046,edge*.15-.02),Vector3(.63,.12,.045),"#a28c62").material_override=metal
	cup=a.group(self,Vector3(-.48,-.08,-.03))
	var axle:MeshInstance3D=a.cyl(cup,Vector3.ZERO,.063,.063,.46,"#684e37",12)
	axle.rotation.x=PI/2
	var bowl:MeshInstance3D=a.box(cup,Vector3(-.11,-.035,0),Vector3(.29,.086,.38),"#856643")
	bowl.material_override=metal
	flag=a.group(cup)
	a.beam(flag,Vector3(.01,.03,.19),Vector3(.19,.48,.19),.035,"#755943")
	a.box(flag,Vector3(.20,.53,.19),Vector3(.27,.20,.055),"#a24630").rotation.z=-.28
	cascade=a.group(self,Vector3(-.62,-.125,-.035))
	Water.sheet(cascade,.29,1.54,.12,false)
	var drain:Node3D=a.group(self,Vector3(-.61,-1.72,-.14))
	var bed:MeshInstance3D=a.box(drain,Vector3.ZERO,Vector3(.70,.19,.65),"#8e7867")
	bed.material_override=preload("res://quarry_stone.gd").blocks("#a59580","#736f5f")
	for k in 4:a.box(drain,Vector3(-.21+k*.14,.11,0),Vector3(.065,.039,.43),"#524e46")
	ripple=a.cyl(drain,Vector3.UP*.132,.26,.26,.023,"#67a7a0",24)
	cascade.hide();ripple.hide()

func show_flow(t:float,excess:float)->void:
	active_amount=clampf(excess/.14,0.,1.)
	cascade.visible=excess>0.
	ripple.visible=cascade.visible
	cup.rotation.z=active_amount*(.91+.075*sin(t*11.))
	cascade.scale.x=.40+.75*active_amount
	ripple.scale.x=.65+.24*sin(t*10.)
	ripple.scale.z=ripple.scale.x
