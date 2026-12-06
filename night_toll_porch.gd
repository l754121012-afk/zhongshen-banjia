extends RefCounted
## A covered weighing porch for the boat tax, with a hanging beam scale.
const Finish=preload("res://harbour_materials.gd")

static func build(root:Node3D,art)->Node3D:
	var chalk:=Finish.sample(0,"#b5aa92",2.9,true,.86)
	var clay:=Finish.sample(0,"#874d3f",2.1,true,.70)
	var umber:=Finish.sample(1,"#675044",2.6,true,.72)
	var bronze:=Finish.sample(3,"#a68253",.85,true,.45)
	for x in [7.5,10.4]:
		for z in [-2.95,2.95]:
			art.box(root,Vector3(x,1.75,z),Vector3(1.27,.28,1.27),"#8d8676").material_override=chalk
			art.cyl(root,Vector3(x,1.99,z),.63,.56,.24,"#c5b597",12).material_override=chalk
			art.cyl(root,Vector3(x,3.75,z),.48,.37,3.39,"#a99e8c",16).material_override=chalk
			art.cyl(root,Vector3(x,5.49,z),.43,.54,.22,"#ad956e",12).material_override=bronze
			art.box(root,Vector3(x,5.66,z),Vector3(1.10,.22,1.13),"#c8b89b").material_override=chalk
		art.box(root,Vector3(x,5.94,0),Vector3(1.11,.44,7.55),"#978875").material_override=chalk
		art.box(root,Vector3(x,6.16,0),Vector3(1.27,.11,7.79),"#b09767").material_override=bronze
	# Roof planes have thickness; both eaves and the high ridge read from a boat.
	for side:float in [-1.,1.]:
		var y:=6.74
		var z:=side*1.94
		var pitch:=side*.292
		var slope=art.box(root,Vector3(8.92,y,z),Vector3(4.72,.205,4.09),"#885344")
		slope.rotation.x=pitch
		slope.material_override=clay
		for j in 13:
			var rib=art.box(root,Vector3(6.68+j*.37,y+.13,z),Vector3(.096,.095,4.11),"#ad7152")
			rib.rotation.x=pitch
		art.beam(root,Vector3(6.53,6.18,side*4.04),Vector3(6.53,7.37,0),.111,"#ba9870")
		art.beam(root,Vector3(6.54,6.15,side*3.54),Vector3(6.54,7.13,0),.088,"#6d594b")
	art.box(root,Vector3(8.92,7.40,0),Vector3(4.91,.14,.24),"#b07c58")
	# Hang the scales in front of the dark opening, in the same space as the old toll discs.
	var x:=7.28
	art.beam(root,Vector3(x,5.75,0),Vector3(x,4.98,0),.043,"#ad8c60")
	var pivot=art.ring(root,Vector3(x,4.88,0),.175,.051,"#caab76")
	pivot.rotation.z=PI/2.
	var balance:Node3D=art.group(root,Vector3(x,4.82,0))
	balance.name="渡税衡梁"
	art.beam(balance,Vector3(0,-.16,-1.47),Vector3(0,.09,1.47),.050,"#d0ab6f")
	for side:float in [-1.,1.]:
		var hanger:Node3D=art.group(balance,Vector3(0,-.035+side*.125,side*1.36))
		hanger.name="WestPan" if side<0. else "EastPan"
		var center:=Vector3.DOWN*.91
		for j in 3:
			var a:=j*TAU/3.
			art.beam(hanger,Vector3.ZERO,center+Vector3(cos(a)*.45,0,sin(a)*.45),.021,"#b89f6f")
		var pan=art.cyl(hanger,center+Vector3.DOWN*.10,.18,.49,.20,"#bc985d",16)
		pan.material_override=bronze
	art.box(root,Vector3(10.40,3.58,0),Vector3(.28,3.26,4.72),"#536366").material_override=umber
	art.box(root,Vector3(10.15,3.24,0),Vector3(.34,.22,4.41),"#99724e").material_override=umber

	return balance
