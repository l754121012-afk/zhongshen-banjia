extends RefCounted

static var meshes:Dictionary={}
static var pigment:ShaderMaterial

func draw(v:Node3D,_art,seed_value:int)->void:
	var variant:=posmod(hash(seed_value),5)
	if not meshes.has(variant):meshes[variant]=make_vine(variant)
	var vine:=MeshInstance3D.new()
	vine.mesh=meshes[variant];v.add_child(vine)

func twig(s:SurfaceTool,a:Vector3,b:Vector3,base:float,tip:float,ink:Color)->void:
	var axis:=a.direction_to(b)
	var right:=axis.cross(Vector3.FORWARD).normalized()
	var forward:=axis.cross(right)
	for j in 5:
		var k:=TAU*j/5.
		var l:=TAU*(j+1)/5.
		var r:=right*cos(k)+forward*sin(k)
		var q:=right*cos(l)+forward*sin(l)
		s.set_color(ink)
		for p:Vector3 in [a+r*base,b+r*tip,b+q*tip,a+r*base,b+q*tip,a+q*base]:s.add_vertex(p)

func leaf(s:SurfaceTool,stem:Vector3,span:float,side:float,tilt:float,color:Color)->void:
	# A puckered central vein splits a five-lobed grape leaf into folded panels.
	var rim:=[Vector2(-.18,-.07),Vector2(-.68,.04),Vector2(-.59,.30),Vector2(-.86,.40),
		Vector2(-.47,.52),Vector2(-.54,.77),Vector2(-.22,.65),Vector2(.0,1.04),
		Vector2(.24,.65),Vector2(.50,.80),Vector2(.45,.50),Vector2(.84,.38),
		Vector2(.56,.29),Vector2(.69,.03),Vector2(.19,-.07)]
	var center:=stem+Vector3(tilt*.34,-.18*span,side*.52*span)
	var points:=PackedVector3Array()
	for p:Vector2 in rim:
		points.append(stem+Vector3(p.x*span+tilt*p.y,-p.y*span*.68,side*p.y*span*.57))
	for j in points.size():
		s.set_color(color.lightened(.035 if j<7 else .0))
		s.set_uv(Vector2(.45,0));s.add_vertex(center)
		s.set_uv(Vector2(clampf(rim[j].y,0.,1.),0));s.add_vertex(points[j])
		s.set_uv(Vector2(clampf(rim[(j+1)%points.size()].y,0.,1.),0));s.add_vertex(points[(j+1)%points.size()])
	s.set_uv(Vector2.ZERO)

func berry(s:SurfaceTool,at:Vector3,r:float,ink:Color)->void:
	var rim:=[Vector3.RIGHT,Vector3.BACK,Vector3.LEFT,Vector3.FORWARD]
	for j in 4:
		var a:Vector3=at+rim[j]*r
		var b:Vector3=at+rim[(j+1)%4]*r
		s.set_color(ink)
		for p:Vector3 in [at+Vector3.UP*r,a,b,at+Vector3.DOWN*r,b,a]:s.add_vertex(p)

func make_vine(variant:int)->ArrayMesh:
	var rng:=RandomNumberGenerator.new();rng.seed=6439+variant
	var s:=SurfaceTool.new();s.begin(Mesh.PRIMITIVE_TRIANGLES);s.set_smooth_group(-1);s.set_uv(Vector2.ZERO)
	var wood:=Color("#715843")
	twig(s,Vector3.ZERO,Vector3(.12,1.48,0),.067,.053,Color("#98795a"))
	for y in [.91,1.29]:twig(s,Vector3(-2,y,0),Vector3(2,y,0),.016,.016,Color("#7a7360"))
	var fork:=Vector3(-.17,.89,.07)
	twig(s,Vector3(-.24,0,.14),fork,.105,.069,wood)
	for side:float in [-1.,1.]:
		var knot:=Vector3(.76*side,1.04,.07*side)
		twig(s,fork,knot,.071,.047,wood)
		twig(s,knot,Vector3(1.82*side,1.28,.01),.05,.017,wood)
	for j in 6:
		var x:float=-1.64+j*.64+rng.randf_range(-.09,.09)
		var foot:=Vector3(x,1.12+.09*absf(x),.02)
		var bud:=foot+Vector3(.16,.24+rng.randf_range(-.1,.13),.06)
		twig(s,foot,bud,.032,.017,wood)
		for k in 4:
			var side:=1. if k%2==0 else -1.
			var stem:=bud+Vector3((k-1.5)*.13,.04*sin(j+k),side*.035)
			var greens:=[Color("#527444"),Color("#698449"),Color("#7d914d")]
			leaf(s,stem,rng.randf_range(.31,.46),side,rng.randf_range(-.13,.13),greens[(j+k+variant)%3])
		if j%2==variant%2:
			var bunch:=bud+Vector3(.01,-.32,.16)
			twig(s,bud,bunch,.023,.014,Color("#92784d"))
			for k in 7:
				var ring:=.103 if k<4 else .063
				var at:=bunch+Vector3(cos(k*1.63)*ring,-.015-.10*floorf(k/3.),sin(k*1.63)*ring)
				berry(s,at,.101,Color("#795778") if k%2 else Color("#614c68"))
	if not pigment:
		pigment=ShaderMaterial.new()
		pigment.shader=preload("res://lodge_vine_wind.gdshader")
	s.set_material(pigment);s.generate_normals()
	return s.commit()
