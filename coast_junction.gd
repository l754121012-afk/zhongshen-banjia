extends RefCounted
## Stations measure lateral distance from the surveyed highway centreline.
const MILL:=[Vector2(415,0),Vector2(425,-5),Vector2(431,-8),Vector2(436,-10.5)]
const CANAL:=[Vector2(1544,0),Vector2(1536,1.7),Vector2(1529,3.5),Vector2(1522,5.),Vector2(1515,6.5)]
static func survey(land,stations:Array)->PackedVector2Array:
	var points:=PackedVector2Array()
	for station:Vector2 in stations:points.append(land.road(station.x,false,station.y))
	return points

static func crossed(points:PackedVector2Array,before:Vector2,after:Vector2)->bool:
	var end:=points[-1]
	var axis:=points[-2].direction_to(end)
	return (before-end).dot(axis)<0. and (after-end).dot(axis)>=0. and absf((after-end).cross(axis))<2.6

static func pave(land,points:PackedVector2Array)->void:
	var surface:=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var prev_l:=Vector3.ZERO
	var prev_r:=Vector3.ZERO
	for i in range(1,points.size()):
		var a:=points[i-1]
		var b:=points[i]
		var side:=a.direction_to(b).orthogonal()*2.4
		var steps:=ceili(a.distance_to(b))
		for j in range(steps+1):
			var center:=a.lerp(b,float(j)/steps)
			var left:Vector3=land.surface(center-side)+Vector3.UP*.055
			var right:Vector3=land.surface(center+side)+Vector3.UP*.055
			if j>0:
				var vertices:=[prev_l,prev_r,left,left,prev_r,right]
				for v:Vector3 in vertices:
					surface.set_normal(Vector3.UP);surface.add_vertex(v)
			prev_l=left;prev_r=right
	var road:=MeshInstance3D.new();road.mesh=surface.commit()
	var gravel:=preload("res://harbour_materials.gd").sample(0,"#ab9269",1.7,true,.34)
	road.material_override=gravel;land.add_child(road)
