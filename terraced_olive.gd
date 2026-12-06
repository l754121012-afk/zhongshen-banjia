extends RefCounted

# Pollarding leaves bent old scaffolds under a younger, narrower silver crown.
# Shared with the orchard's regular stock: 3 meshes, 2 opaque surfaces each.
const Olive := preload("res://lodge_olive.gd")
const Canopy := preload("res://mediterranean_canopy.gd")
static var meshes:Array[ArrayMesh]=[]

static func stock(slot:int)->ArrayMesh:
	if meshes.is_empty():
		for i in 3:meshes.append(make_stock(i))
	return meshes[posmod(slot,meshes.size())]

static func make_stock(slot:int)->ArrayMesh:
	var wood:=SurfaceTool.new()
	var leaves:=SurfaceTool.new()
	for part:SurfaceTool in [wood,leaves]:part.begin(Mesh.PRIMITIVE_TRIANGLES)
	var phase:=.63+slot*1.76
	var lean:=Vector3(cos(phase),0.,sin(phase))
	var fork:=lean*.20+Vector3.UP*.70
	Olive.limb(wood,[Vector3.DOWN*.075,-lean*.05+Vector3.UP*.28,fork],[.205,.13,.14],phase)
	for root in 3:
		var under:=Vector3(cos(phase+root*2.14),0.,sin(phase+root*2.14))
		Olive.limb(wood,[under*.31-Vector3.UP*.034,under*.13+Vector3.UP*.08,Vector3.UP*.26],[.050,.070,.105],phase+root)
	for arm in 4:
		var angle:=phase+arm*2.39+.21*sin(arm*3.7+slot)
		var out:=Vector3(cos(angle),0.,sin(angle))
		var across:=out.cross(Vector3.UP)
		var knuckle:=fork+out*(.32+.08*cos(angle))+Vector3.UP*(.26+arm*.054)
		var bent:=knuckle+out*(.15+.08*sin(angle))+across*.11+Vector3.UP*.23
		Olive.limb(wood,[fork-Vector3.UP*.09,knuckle,bent],[.11,.10,.066],angle)
		for shoot in 2:
			var side:=-1. if shoot==0 else 1.
			var tip:=bent+out*(.10+.08*cos(angle+shoot))+across*side*(.26+.09*sin(angle))+Vector3.UP*(.17+.08*shoot)
			Olive.limb(wood,[bent,tip],[.062,.013],angle+side*.4)
			for k in 3:
				# Lower skirts hang beyond the shoulder; a brighter smaller spray
				# sits above and behind them. Leave air between the scaffold heads.
				var w:=.30+.055*cos(angle*3.1+k)+.05*shoot-.037*k
				var center:=tip+out*(.20-.13*k)+across*side*(.05+.075*k)+Vector3.UP*(.13*k-.095)
				var tint:=Color("#80956b").lerp(Color("#a4a67d"),.30+.24*cos(angle+side+k))
				Canopy.bank(leaves,center,Vector2(w*1.43,w*.75),w*.65,angle+side*(.75+.44*k),Color("#425849"),tint,7)
			# Projecting leaves break the silhouette without transparent cards.
			for sprig in 5:
				var yaw:=angle+.65*side+sprig*.46
				var dir:=Vector3(cos(yaw),0.,sin(yaw))
				var edge:=tip+dir*(.31+.055*cos(sprig+slot))+Vector3.UP*.12
				var color:=Color("#829573").lerp(Color("#9ba17e"),sprig*.15)
				for pair in 2:
					var leaf:=(dir+dir.cross(Vector3.UP)*(.73 if pair==0 else -.73)).normalized()
					var tail:=edge+dir*.060*pair
					var point:=tail+leaf*.16-Vector3.UP*.038
					var crosswise:=leaf.cross(Vector3.UP)*.035
					Canopy.face(leaves,tail,tail.lerp(point,.58)-crosswise,point,color)
					Canopy.face(leaves,tail,point,tail.lerp(point,.58)+crosswise,color)
	if not Olive.bark:Olive.row_mesh(0)
	wood.set_material(Olive.bark)
	leaves.set_material(Canopy.leaf_material())
	var tree:=wood.commit()
	leaves.commit(tree)
	tree.resource_name="Pollarded olive %d"%slot
	return tree
