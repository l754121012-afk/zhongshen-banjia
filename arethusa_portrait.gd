extends RefCounted

static var sculpture:ArrayMesh
static var mantle:ArrayMesh
const CELADON:=Color("#a7cdb9")
const SEA:=Color("#456f6a")
const BRONZE:=Color("#ccad71")

static func profile(y:float)->Vector2:
	var t:=clampf((y-.285)/.253,-1.,1.)
	var arc:=sqrt(maxf(.001,1.-t*t))
	return Vector2(.189*arc*(.79+.21*smoothstep(-.83,-.05,t)),.175*arc)

static func nose(x:float,y:float)->float:
	return .047*exp(-pow(x/.026,2.)-pow((y-.292)/.078,2.))+.037*exp(-pow(x/.031,2.)-pow((y-.252)/.025,2.))

static func front(x:float,y:float)->float:
	var r:=profile(y)
	return r.y*sqrt(maxf(.001,1.-pow(x/maxf(.001,r.x),2.)))+nose(x,y)

static func drapery()->ArrayMesh:
	if mantle:return mantle
	var loom:=SurfaceTool.new()
	loom.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cut:Array[Vector3]=[Vector3(.185,-.135,.149),Vector3(.223,-.074,.165),
		Vector3(.245,.003,.172),Vector3(.278,.074,.157),Vector3(.243,.110,.14),
		Vector3(.106,.147,.09),Vector3(.083,.206,.071)]
	var quad:=[Vector2i(0,0),Vector2i(0,1),Vector2i(1,1),Vector2i(0,0),Vector2i(1,1),Vector2i(1,0)]
	for row in cut.size()-1:
		for col in 56:
			for k:Vector2i in quad:
				var a:=TAU*float(col+k.x)/56.
				var r:=cut[row+k.y]
				var border:=.120*sin(a)+.025
				var fabric:=1.-smoothstep(border-.01,border+.006,r.y)
				var gather:=.5+.5*cos(8.*a+4.5*r.y)
				var radius:=.013*fabric*gather
				var edge:=1.-smoothstep(.005,.016,absf(r.y-border))
				var color:=CELADON.lerp(SEA.lerp(Color("#87a88d"),gather*.41),fabric)
				loom.set_color(color.lerp(BRONZE,edge*.86))
				loom.add_vertex(Vector3((r.x+radius)*sin(a),r.y+.017*cos(a+.4),(r.z+radius)*cos(a)))
	loom.generate_normals()
	mantle=loom.commit()
	mantle.surface_set_material(0,assemble().surface_get_material(0))
	return mantle

static func assemble()->ArrayMesh:
	if sculpture:return sculpture
	var s:=SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var quad:=[Vector2i(0,0),Vector2i(1,1),Vector2i(1,0),Vector2i(0,0),Vector2i(0,1),Vector2i(1,1)]
	for row in 32:
		for col in 48:
			for k:Vector2i in quad:
				var v:=float(row+k.y)/32.
				var y:=.032+.505*v
				var a:=TAU*float(col+k.x)/48.
				var r:=profile(y)
				var x:=sin(a)*r.x
				var facing:=smoothstep(.2,.75,cos(a))
				var cheek:=exp(-pow((absf(x)-.112)/.043,2.)-pow((y-.253)/.048,2.))
				var z:=cos(a)*r.y+(nose(x,y)+.009*cheek)*facing
				var stone:=CELADON.lerp(Color("#75a79c"),.20*(1.-v)+.18*(1.-facing))
				s.set_color(stone);s.add_vertex(Vector3(x,y,z))
	# Sculpt each almond and its upper lid directly over the curvature of the face.
	for side:float in [-1.,1.]:
		for row in 3:
			for col in 16:
				for k:Vector2i in quad:
					var t:=float(col+k.x)/16.
					var x:=side*(.035+.085*t)
					var v:=float(row+k.y)/3.
					var y:=.314+.011*t+(v-.50)*.022*sin(PI*t)
					var inlay:=Color("#374e4e") if row==2 or t>.32 and t<.64 else Color("#d6e0c6")
					s.set_color(inlay);s.add_vertex(Vector3(x,y,front(x,y)+.007))
		for col in 19:
			for k:Vector2i in quad:
				var t:=float(col+k.x)/19.
				var x:=side*(.027+.112*t)
				var y:=.353+.011*sin(PI*t)-.011*t+float(k.y)*.009*sin(PI*t)
				s.set_color(SEA);s.add_vertex(Vector3(x,y,front(x,y)+.006))
	# Swept locks wrap around the cranium into a low bun.
	for row in 12:
		for col in 48:
			for k:Vector2i in quad:
				var a:=TAU*float(col+k.x)/48.
				var v:=float(row+k.y)/12.
				var root_y:=.178+.232*maxf(0.,cos(a))+.019*sin(a)
				var y:=lerpf(root_y,.552,v)
				var r:=profile(minf(y,.535))
				var rib:=.010*cos(9.*a+4.*v)
				var radius:=Vector2(r.x+.018+rib,r.y+.018+rib)
				s.set_color(SEA.lerp(Color("#789b81"),.2+.20*cos(9.*a+4.*v)))
				s.add_vertex(Vector3(sin(a)*radius.x,y,cos(a)*radius.y-.008))
	# A comb shaped like a scallop grows out of the back of the chignon.
	for i in 42:
		for k:Vector2i in quad:
			var angle:=lerpf(-1.12,1.12,float(i+k.x)/42.)
			var v:=float(k.y)
			var r:=lerpf(.106,.240+.018*cos(angle*18.),v)
			s.set_color(BRONZE.lerp(Color("#ece0b2"),v*(.34+.25*cos(angle*18.))))
			s.add_vertex(Vector3(sin(angle)*r,.388+cos(angle)*r,-.093-.032*v))
	for i in 16:
		for k:Vector2i in quad:
			var t:=float(i+k.x)/16.
			var x:=(t-.5)*.072
			var y:=.203+.008*t-.006*sin(PI*t)+float(k.y)*.007*sin(PI*t)
			s.set_color(Color("#6a8780"));s.add_vertex(Vector3(x,y,front(x,y)+.006))
	s.generate_normals()
	sculpture=s.commit()
	var enamel:=StandardMaterial3D.new()
	enamel.vertex_color_use_as_albedo=true;enamel.vertex_color_is_srgb=true
	enamel.cull_mode=BaseMaterial3D.CULL_DISABLED;enamel.metallic=.16;enamel.roughness=.43
	sculpture.surface_set_material(0,enamel)
	return sculpture
