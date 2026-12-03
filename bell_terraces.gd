extends RefCounted

const Stone=preload("res://harbour_materials.gd")

func build(land)->void:
	# Stone terraces rise along the outside of the descent. Each block follows
	# the bank so the wall keeps a footing even where the road rolls over.
	for tier in 2:
		var row:Array[Vector3]=[]
		for i in 11:
			var foot:Vector3=land.surface(land.road(104.+i*2.35,false,10.+tier*4.+.65*sin(i*.37)))
			row.append(foot)
		for i in range(row.size()-1):
			var span:=row[i+1]-row[i]
			var at:Vector3=(row[i]+row[i+1])*.5
			for portion in [.25,.75]:
				var center:=row[i].lerp(row[i+1],portion)
				land.solids.append(Vector3(center.x,.72,center.z))
			var frame:Node3D=land.a.group(land,at)
			frame.rotation.y=-atan2(span.z,span.x)
			frame.rotation.z=atan2(span.y,Vector2(span.x,span.z).length())
			var block:MeshInstance3D=land.a.box(frame,Vector3.UP*.39,Vector3(span.length()-.04,1.06,.78),"#ac9a7c")
			block.material_override=Stone.sample(0,"#b6a381",3.4,true,.75)
			land.a.box(frame,Vector3.UP*.96,Vector3(span.length()+.02,.17,.91),"#d9c5a1")
		for x in [109.,118.,126.]:
			var tree:Node3D=land.a.group(land,land.surface(land.road(x+tier*1.9,false,12.+tier*4.)))
			tree.rotation.y=x*.48
			olive(land.a,tree)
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
	art.box(arch,Vector3(0,1.44,-.58),Vector3(3.03,3.14,.28),"#285b5b")
	for i in 7:
		var theta:=PI*(float(i)+.5)/7.
		var tile:=Vector3(cos(theta)*1.22,1.86+sin(theta)*1.22,-.39)
		var glaze:MeshInstance3D=art.box(arch,tile,Vector3(.54,.16,.11),"#68a99d")
		glaze.rotation.z=theta+PI*.5
	art.tile_roof(arch,Vector3(0,4.31,0),4.92,2.96)
	for side in [-1.,1.]:
		art.box(arch,Vector3(side*1.68,1.22,.70),Vector3(.22,1.89,.08),"#ab5a3f")
	var mouth:=Vector3(0,1.90,.33)
	art.ball(arch,mouth,Vector3(.88,.79,.59),"#bba16a",true)
	art.cyl(arch,Vector3(0,.38,.82),1.23,1.49,.67,"#ab795b",12)
	art.cyl(arch,Vector3(0,.74,.82),1.33,1.33,.06,"#518c85",24)
	art.ring(arch,Vector3(0,.77,.82),1.39,.10,"#dfb286")
	art.beam(arch,mouth+Vector3(0,-.08,.20),Vector3(0,1.62,.77),.10,"#8bc1b2")
	art.beam(arch,Vector3(0,1.62,.77),Vector3(0,.78,.94),.082,"#b7e0cc")
	var basin:=arch.to_global(Vector3(0,0,.82))
	land.solids.append(Vector3(basin.x,1.46,basin.z))
	# Offset silhouettes bracket the roof without covering the road-facing niche.
	for i in 2:
		var tree:Node3D=art.group(land,land.surface(land.road(442.+i*3.1,false,-16.-i*.9)))
		var height:=6.7-i*1.7
		art.cyl(tree,Vector3.UP*.85,.27,.19,2.1,"#785f46",9)
		art.ball(tree,Vector3.UP*(height*.47),Vector3(1.85,height*.69,1.59),"#354f48",true)
		art.cyl(tree,Vector3(.06,height*.76,-.08),.73,.035,height*.48,"#526852",9)
		land.solids.append(Vector3(tree.position.x,.30,tree.position.z))

func olive(art,tree:Node3D)->void:
	var crotch:=Vector3(.27,1.52,-.08)
	art.beam(tree,Vector3(0,-.2,0),crotch,.25,"#837054")
	for i in 4:
		var angle:=i*2.4
		var crown:=crotch+Vector3(cos(angle)*1.23,.65+i*.27,sin(angle)*1.02)
		art.beam(tree,crotch,crown,.13,"#8d795c")
		art.ball(tree,crown,Vector3(2.15,.95,1.84),"#52694e",true)
		art.ball(tree,crown+Vector3(-.21,.35,.12),Vector3(1.68,.80,1.42),"#91a17c",true)
