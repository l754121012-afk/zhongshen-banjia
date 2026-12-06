extends RefCounted
# Half-breadths and sheer heights, from the sternpost to the bow.
const STATIONS := [
	Vector3(-4.02,.055,1.12),Vector3(-3.65,.44,.78),Vector3(-2.88,1.15,.49),
	Vector3(-1.75,1.31,.46),Vector3(0.,1.36,.45),Vector3(1.86,1.28,.46),
	Vector3(2.90,1.12,.49),Vector3(3.63,.48,.78),Vector3(4.01,.045,1.12)]
const BELTS := [.08,.44,.73,.91,1.]
const WOOD := ["#373e44","#48545b","#336466","#aa8052"]

static func hull(parent:Node3D)->void:
	var skin:=SurfaceTool.new()
	skin.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Reverse faces on the port side. Each overlapping strake has its own top bevel.
	for side:float in [-1.,1.]:
		for bay in STATIONS.size()-1:
			var a:Vector3=STATIONS[bay]
			var b:Vector3=STATIONS[bay+1]
			for row in BELTS.size()-1:
				var lo:float=BELTS[row]
				var hi:float=BELTS[row+1]
				var near_lo:=frame_point(a,lo,side)
				var far_lo:=frame_point(b,lo,side)
				var near_hi:=frame_point(a,hi,side)
				var far_hi:=frame_point(b,hi,side)
				var ink:=Color(WOOD[row]).lightened(.013*((bay+2*row)%3))
				quad(skin,near_lo,far_lo,far_hi,near_hi,side,ink)
				var lip:=Vector3(0.,.017,-side*.036)
				quad(skin,near_hi,far_hi,far_hi+lip,near_hi+lip,side,ink.lightened(.075))
			# Inner bulwark visible from the steering camera.
			var edge_a:=frame_point(a,1.,side)
			var edge_b:=frame_point(b,1.,side)
			var inset:=Vector3(0.,-.014,-side*.095)
			quad(skin,edge_a,edge_b,edge_b+inset,edge_a+inset,side,Color("#bc9361"))
			quad(skin,edge_a+inset,edge_b+inset,Vector3(b.x,.29,b.y*side*.76),Vector3(a.x,.29,a.y*side*.76),side,Color("#684b3c"))
	# A painted eye rides the actual planks at both ends. The mark moves and wets with the hull.
	for end:float in [-1.,1.]:
		for flank:float in [-1.,1.]:
			eye(skin,end,flank)
	var finish:=ShaderMaterial.new()
	finish.shader=preload("res://ferry_strake_grain.gdshader")
	var mesh:=MeshInstance3D.new()
	mesh.name="渡船搭接舷板"
	mesh.mesh=skin.commit()
	mesh.material_override=finish
	parent.add_child(mesh)

static func frame_point(station:Vector3,level:float,side:float)->Vector3:
	var keel:float=-.66+.58*pow(absf(station.x)/4.02,3.)
	return Vector3(station.x,lerpf(keel,station.z,level),side*station.y*pow(level,.61))

static func quad(skin:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3,side:float,col:Color)->void:
	var normal:=(b-a).cross(c-a).normalized()*side
	for corner:Vector3 in [a,b,c,a,c,d]:
		skin.set_normal(normal)
		skin.set_color(col)
		skin.add_vertex(corner)

static func eye(skin:SurfaceTool,end:float,side:float)->void:
	var base:=Vector3(3.35*end,0,0)
	var station_a:Vector3=STATIONS[6] if end>0. else STATIONS[2]
	var station_b:Vector3=STATIONS[7] if end>0. else STATIONS[1]
	for layer in 3:
		var radius:Vector2=[Vector2(.32,.166),Vector2(.265,.121),Vector2(.086,.096)][layer]
		var ink:Color=[Color("#243f42"),Color("#bcc1a6"),Color("#2a514e")][layer]
		var center:=station_a.lerp(station_b,inverse_lerp(station_a.x,station_b.x,base.x))
		var middle:=frame_point(center,.73,side)
		middle.z+=side*(.014+layer*.006)
		for k in 20:
			var corner:=[middle]
			for vertex in [k,k+1]:
				var a:float=vertex*TAU/20.
				var x:=base.x+radius.x*cos(a)
				var station:=station_a.lerp(station_b,inverse_lerp(station_a.x,station_b.x,x))
				var relief:=radius.y*sin(a)*(.65+.35*absf(sin(a)))
				var spot:=frame_point(station,.73+relief,side)
				spot.z+=side*(.014+layer*.006)
				corner.append(spot)
			for spot:Vector3 in corner:
				skin.set_normal(Vector3(end*.55,.08,side*.83).normalized())
				skin.set_color(ink)
				skin.add_vertex(spot)