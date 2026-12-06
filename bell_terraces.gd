extends RefCounted



func build(land)->void:
	# Stone terraces rise along the outside of the descent. Each block follows
	# the bank so the wall keeps a footing even where the road rolls over.
	for tier in 2:
		var row:Array[Vector3]=[]
		for i in 11:
			var foot:Vector3=land.surface(land.road(104.+i*2.35,false,10.+tier*4.+.65*sin(i*.37)))
			row.append(foot)
		for i in range(row.size()-1):
			for portion in [.25,.75]:
				var center:=row[i].lerp(row[i+1],portion)
				land.solids.append(Vector3(center.x,.72,center.z))
		var trace:=PackedVector2Array()
		for stone:Vector3 in row:trace.append(Vector2(stone.x,stone.z))
		preload("res://bell_farm_wall.gd").build(land,trace,-1.,.19,1109+tier)
		for x in [109.,118.,126.]:
			var tree:Node3D=land.a.group(land,land.surface(land.road(x+tier*1.9,false,12.+tier*4.)))
			tree.rotation.y=x*.48
			var olive:=preload("res://lodge_olive.gd").make(roundi(x*8.9+tier),true)
			olive.scale=Vector3.ONE*(1.26+.07*sin(x))
			tree.add_child(olive)
			land.solids.append(Vector3(tree.position.x,.28,tree.position.z))
	# A ruined spring house marks the return bend. Its open arch and broken
	# cornice leave sky between the two stone piers.
	var portico:Node3D=land.a.group(land,land.surface(land.road(440.,false,-12.)))
	portico.rotation.y=-1.03
	var arch:Node3D=land.architecture.arch(portico,Vector3.ZERO,1.48,2.02,1.30)
	land.a.box(arch,Vector3.UP*3.9,Vector3(4.14,.30,1.48),"#d5c5a5")
	for side in [-1.,1.]:
		var pier:=Vector3(side*1.69,-.20,0)
		land.a.box(arch,pier,Vector3(.83,.86,1.57),"#af9e83")
		var foot:=arch.to_global(pier)
		land.solids.append(Vector3(foot.x,.66,foot.z))
	for i in 4:
		land.a.box(arch,Vector3(-1.51+.74*i,4.10,0),Vector3(.71,.14,1.56),"#bc916b")

	# A mineral spring below the tiled canopy gives the pale arch a dark heart.
	var art=land.a
	var niche:MeshInstance3D=art.box(arch,Vector3(0,1.44,-.58),Vector3(3.03,3.14,.28),"#285b5b")
	var tiles:=ShaderMaterial.new()
	tiles.shader=preload("res://springhouse_glaze.gdshader")
	niche.material_override=tiles
	for i in 7:
		var theta:=PI*(float(i)+.5)/7.
		var tile:=Vector3(cos(theta)*1.22,1.86+sin(theta)*1.22,-.39)
		var glaze:MeshInstance3D=art.box(arch,tile,Vector3(.54,.16,.11),"#68a99d")
		glaze.rotation.z=theta+PI*.5
	preload("res://island_pantiles.gd").cover(arch,4.52,2.44,4.03,"#a56142")
	for side in [-1.,1.]:
		art.box(arch,Vector3(side*1.68,1.22,.70),Vector3(.22,1.89,.08),"#ab5a3f")
	var mouth:=Vector3(0,1.90,.33)
	# A carved shell fans behind the aged bronze lion spout. Its mane stays
	# legible as a stepped profile above the dark glazed niche.
	for j in 13:
		var angle:=PI*j/12.
		var hub:=mouth+Vector3(0,-.14,-.33)
		var tip:=hub+Vector3(cos(angle)*.96,sin(angle)*.88,-.17)
		art.beam(arch,hub,tip,.065,"#b49c70" if j%3 else "#907955")
	var plaque:MeshInstance3D=art.ball(arch,mouth,Vector3(.76,.80,.44),"#95815e")
	for side:float in [-1.,1.]:
		art.ball(arch,mouth+Vector3(side*.26,.18,.073),Vector3(.22,.34,.195),"#a18e66")
		art.ball(arch,mouth+Vector3(side*.20,.051,.17),Vector3(.18,.09,.186),"#726749")
	art.ball(arch,mouth+Vector3(0,-.094,.19),Vector3(.47,.31,.31),"#ad9567")
	art.ball(arch,mouth+Vector3(0.,-.072,.32),Vector3(.22,.14,.13),"#6c6a50")
	art.cyl(arch,Vector3(0,.38,.82),1.23,1.49,.67,"#ab795b",12)
	var pool:MeshInstance3D=art.cyl(arch,Vector3(0,.74,.82),1.33,1.33,.06,"#518c85",36)
	var flowing:=ShaderMaterial.new()
	flowing.shader=preload("res://springhouse_water.gdshader")
	pool.material_override=flowing
	art.ring(arch,Vector3(0,.77,.82),1.39,.10,"#dfb286")
	var lip:MeshInstance3D=art.beam(arch,mouth+Vector3(0,-.08,.29),Vector3(0,1.62,.77),.068,"#8bc1b2")
	lip.material_override=flowing
	var jet:MeshInstance3D=art.beam(arch,Vector3(0,1.62,.77),Vector3(0,.78,.94),.053,"#b7e0cc")
	jet.material_override=flowing
	var basin:=arch.to_global(Vector3(0,0,.82))
	land.solids.append(Vector3(basin.x,1.46,basin.z))
	# Offset silhouettes bracket the roof without covering the road-facing niche.
	for i in 2:
		var tree:Node3D=art.group(land,land.surface(land.road(442.+i*3.1,false,-16.-i*.9)))
		var height:=6.7-i*1.7
		var cypress:=MeshInstance3D.new()
		cypress.mesh=preload("res://mediterranean_canopy.gd").cypress_mesh(i)
		tree.add_child(cypress)
		cypress.position.y=height*.5
		cypress.scale=Vector3(1.85,height,1.59)
		land.solids.append(Vector3(tree.position.x,.30,tree.position.z))
