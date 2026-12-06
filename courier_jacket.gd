extends RefCounted

# Fitted shoulders carry the sleeve weight. The jacket pulls in at the belt;
# the two skirt panels break around the hips and hang lower at the back.
static var pattern:ArrayMesh
const CUT:Array[Vector3]=[
	Vector3(.60,.294,.193),Vector3(.63,.303,.202),
	Vector3(.745,.273,.203),Vector3(.81,.287,.208),
	Vector3(.95,.329,.234),Vector3(1.075,.354,.236),
	Vector3(1.15,.356,.206),Vector3(1.215,.277,.168),
	Vector3(1.263,.16,.137)]
const SIDES:=32

static func cut(wool:Material)->ArrayMesh:
	if pattern:return pattern
	var cloth:=SurfaceTool.new()
	cloth.begin(Mesh.PRIMITIVE_TRIANGLES)
	cloth.set_material(wool)
	for row in CUT.size():
		var ring:=CUT[row]
		for side in SIDES+1:
			var angle:=TAU*float(side)/SIDES
			var flank:=sin(angle)
			var front:=cos(angle)
			var fold:=(.013*cos(6.*angle+.42)+.006*sin(9.*angle))*maxf(0.,1.-absf(ring.x-.79)*3.1)
			var hem:=maxf(0.,1.-(ring.x-.60)*6.4)
			var y:=ring.x+hem*(.023*front+.017*absf(flank)-.022*maxf(0.,-front))
			var x:=(ring.y+fold)*flank
			var z:=(ring.z+fold)*front+.006
			cloth.set_uv(Vector2(float(side)/SIDES,(1.263-ring.x)/.663))
			cloth.add_vertex(Vector3(x,y,z))
	for row in CUT.size()-1:
		for side in SIDES:
			var a:=row*(SIDES+1)+side
			for index:int in [a,a+SIDES+2,a+1,a,a+SIDES+1,a+SIDES+2]:
				cloth.add_index(index)
	cloth.generate_normals()
	cloth.generate_tangents()
	pattern=cloth.commit()
	return pattern
