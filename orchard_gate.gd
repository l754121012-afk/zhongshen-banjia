extends RefCounted

const Timber=preload("res://dock_joinery.gd")
const GATE_POINT:=Vector2(253.,9.85)
var art:=preload("res://workshop.gd").new()
var yard:Node3D
var hinge:Node3D
var opening:=0.
var planter:Node3D

func timber(p:Node3D,at:Vector3,span:Vector3,color:String)->MeshInstance3D:
	var board:=art.box(p,at,span,color)
	board.material_override=Timber.wood(color)
	return board

func foot(job,x:float,z:float)->Vector3:
	var p:=yard.to_global(Vector3(x,0,z))
	var surface:Vector3=job.land.surface(Vector2(p.x,p.z))
	return yard.to_local(surface)

func build(job,parent:Node3D)->void:
	var site:Vector2=job.land.road(GATE_POINT.x,false,GATE_POINT.y)
	yard=art.group(parent,job.land.surface(site));yard.name="OrchardSortingGate"
	var tangent:Vector2=job.land.road(GATE_POINT.x+.5,false,GATE_POINT.y)-site
	yard.rotation.y=-tangent.angle()
	var left:=foot(job,-1.09,0.)
	var right:=foot(job,1.09,0.)
	var latch_y:=maxf(left.y,right.y)+.93
	for post in [left,right]:
		var height:float=latch_y-post.y+.33
		timber(yard,post+Vector3.UP*(height*.5-.04),Vector3(.22,height+.12,.22),"#8d6c4b")
		var sock:=art.box(yard,post+Vector3.UP*.18,Vector3(.32,.55,.31),"#a99b7e")
		sock.material_override=preload("res://quarry_stone.gd").blocks("#bba98b","#8d816e")
		job.land.block(Vector2(yard.to_global(post).x,yard.to_global(post).z),.19)
	hinge=art.group(yard,Vector3(-.94,latch_y-.90,0.))
	for i in 7:
		var h:=.78+.16*sin((i+.24)*.91)
		timber(hinge,Vector3(.08+.28*i,.13+h*.5,0),Vector3(.19,h,.092),"#55817a" if i%3 else "#749087")
	for h in [.26,.72]:
		timber(hinge,Vector3(.91,h,-.072),Vector3(1.95,.11,.102),"#886e4c")
		art.cyl(hinge,Vector3(-.055,h,-.045),.071,.071,.20,"#636353",10)
	art.beam(hinge,Vector3(.11,.22,-.12),Vector3(1.69,.75,-.12),.052,"#8b7656")
	timber(hinge,Vector3(1.63,.83,-.136),Vector3(.41,.071,.075),"#705e43")
	# A little sorting bench and shade share the right gatepost, clear of the driveway.
	var px:=2.43
	var bench_y:=foot(job,px,.12).y+.83
	var roof_y:=maxf(bench_y+1.65,latch_y+1.38)
	for x:float in [1.32,3.51]:
		for z:float in [-.50,.64]:
			var floor_pos:=foot(job,x,z)
			var top:=roof_y+.15*z
			timber(yard,Vector3(x,(floor_pos.y+top)*.5,z),Vector3(.13,top-floor_pos.y+.12,.13),"#926e4b")
	timber(yard,Vector3(px,bench_y,.13),Vector3(2.42,.15,1.25),"#a07b51")
	var canopy:=art.group(yard,Vector3(px,roof_y,.62))
	canopy.rotation.y=PI
	preload("res://coastal_craft.gd").new().cloth(canopy,Vector3.ZERO,2.63,"#aa6550")
	planter=art.group(yard,Vector3(px,bench_y+.08,.03))
	# The stand occupies the uphill corner; keep its opening and the entire lay-by free.
	for x:float in [1.68,2.45,3.15]:
		var base:=yard.to_global(foot(job,x,.12))
		job.land.block(Vector2(base.x,base.z),.55)
	var crate:=art.crate(planter,Vector3(-.59,0,.11),.70)
	crate.rotation.y=.08
	var tray:=art.group(planter,Vector3(.46,.04,0))
	timber(tray,Vector3.ZERO,Vector3(1.12,.08,.88),"#99734d")
	for z:float in [-.44,.44]:timber(tray,Vector3(0,.12,z),Vector3(1.12,.16,.06),"#c29466")
	for i in 8:
		var pos:=Vector3(float(i%4)*.255-.39,.165+.03*sin(i),float(i/4)*.34-.18)
		art.ball(tray,pos,Vector3(.28,.27,.28),"#e89946" if i%3 else "#e6a43e",true)
		art.ball(tray,pos+Vector3(.052,.119,0),Vector3(.106,.032,.068),"#69865c",true)

func tend(actor:Node3D,driver:Node3D,walking:bool,dt:float)->void:
	# Both approaches to the latch, including the full swing of the leaf.
	var threshold:=yard.global_position
	var first:=Vector2(actor.global_position.x-threshold.x,actor.global_position.z-threshold.z)
	var near:=first.length()<(2.75 if opening>.05 else 1.82)
	if walking:
		var point:=Vector2(driver.global_position.x-threshold.x,driver.global_position.z-threshold.z)
		near=near or point.length()<2.75
	opening=move_toward(opening,1. if near else 0.,dt*(1.48 if near else .74))
	hinge.rotation.y=smoothstep(0.,1.,opening)*1.48
