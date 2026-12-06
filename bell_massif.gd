extends RefCounted

const FINISH:=preload("res://bell_massif.gdshader")
const GRAIN:=preload("res://art/lodge_gravel.jpg")
const GROVE_SITES:Array[Vector4]=[Vector4(273,-68,84,21),Vector4(387,88,88,27),Vector4(503,-88,83,19),Vector4(615,-78,112,31),Vector4(729,124,92,26),Vector4(888,-68,91,25),Vector4(1134,-84,101,31),Vector4(1340,75,97,27)]
const NX:=81
const NZ:=51
static var relief:Dictionary={}
static var elevation_grids:Dictionary={}
static var grove_mesh:ArrayMesh

# Normalised survey of a coastal thrust ridge. Its long strike has a saddle
# between a much higher tilted head and the broken eastern shoulder.
static func summit(u:float,v:float,x:float,z:float,wide:float,deep:float,high:float,slant:float)->float:
	var dx:=(u-x)/wide
	var dz:=(v-z)/deep+dx*slant
	var plane:=maxf(absf(dx)*.83+.24*absf(dz),absf(dz)*.90+.12*absf(dx))
	var face:=maxf(plane,absf(dx*.73+dz*.69))
	return high*maxf(0.,1.-face)

static func height(u:float,v:float,kind:int)->float:
	var bend:=v-.21*sin(u*4.9)-.06*sin(u*11.)
	var base:=maxf(0.,1.-sqrt(u*u+bend*bend*1.06))
	var head:=summit(u,v,-.17,-.02,.48,.7,1.02,-.32)
	var twin:=summit(u,v,.16,-.18,.36,.50,.76,.34)
	var spur:=summit(u,v,-.55,.23,.31,.42,.50,-.81)
	var cape:=summit(u,v,.52,.12,.42,.53,.47,-.43)
	var crest:=maxf(maxf(head,twin),maxf(spur,cape))
	# The main head is a tilted tabletop split at one end by a flooded joint.
	# The inland saddle is lower and broad; the port island has two sea horns.
	if kind==0:
		twin=summit(u,v,-.03,-.44,.48,.36,.88,.34)
		head=summit(u,v,-.17,.10,.49,.56,1.02,-.34)
		crest=maxf(maxf(head,twin),maxf(spur,cape))
		var cap:=.70+.14*u+.10*v+.034*sin(u*14.+v*4.)
		crest=minf(crest*1.34,cap)
		crest=maxf(crest,.61*summit(u,v,-.29,.28,.41,.43,1.,-.4))
		crest-=.24*(1.-smoothstep(.025,.13,absf(v+.13+(u+.18)*.09)))*smoothstep(.27,.59,maxf(head,twin))
	elif kind==1:
		crest=.86*maxf(summit(u,v,-.33,.16,.47,.53,.8,-.54),summit(u,v,.35,-.20,.60,.61,.60,.23))
		crest=minf(crest,.50+.11*sin(9.*u)+.09*v)
	else:
		crest=maxf(summit(u,v,-.46,.09,.29,.61,.76,.61),summit(u,v,.12,-.04,.42,.58,.91,-.27))
		crest=maxf(crest,summit(u,v,.51,.03,.38,.67,.37,.16))
		crest=minf(crest*1.18,.73+.05*sin(u*13.+v*5.))
	var h:=.31*base+.74*crest
	var edge:=smoothstep(.01,.21,h)
	# Tilted beds, three gullies and a bare cap break both the profile and
	# the transverse faces; no viewpoint selects an alternate mesh.
	var joint:=h*3.7+u*1.65-v*.89
	h+=edge*(.021*sin(joint*TAU)+.010*sin(25.*u+8.*v)+.009*sin(13.*v-31.*u))
	for offset:float in [-.44,-.01,.41]:
		var drain:=absf(u-offset-v*.31-.04*sin(v*12.+offset*7.))
		h-=.045*(1.-smoothstep(.015,.10,drain))*smoothstep(-.2,.36,v)*edge
	return maxf(0.,h)

# Barycentric interpolation through the same diagonal used by the rendered grid.
# Trees on steep slopes can otherwise hang off an analytic height sample.
static func on_surface(u:float,v:float,grid:PackedFloat32Array)->float:
	var x:=clampf((u+1.)*.5*(NX-1),0.,NX-1.0001)
	var z:=clampf((v+1.)*.5*(NZ-1),0.,NZ-1.0001)
	var i:=floori(x)
	var j:=floori(z)
	var f:=x-i
	var g:=z-j
	var a:=j*NX+i
	if f+g<1.:return grid[a]+f*(grid[a+1]-grid[a])+g*(grid[a+NX]-grid[a])
	var d:=a+NX+1
	return grid[d]+(1.-f)*(grid[d-1]-grid[d])+(1.-g)*(grid[d-NX]-grid[d])

static func mesh(kind:int)->ArrayMesh:
	if relief.has(kind):return relief[kind]
	var grid:=PackedFloat32Array()
	grid.resize(NX*NZ)
	for j in NZ:
		for i in NX:grid[j*NX+i]=height(2.*i/(NX-1.)-1.,2.*j/(NZ-1.)-1.,kind)
	elevation_grids[kind]=grid
	var s:=SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in NZ:
		var v:=2.*j/(NZ-1.)-1.
		for i in NX:
			var u:=2.*i/(NX-1.)-1.
			var h:=grid[j*NX+i]
			var au:=maxf(on_surface(u-.055,v-.035,grid),on_surface(u+.025,v-.07,grid))
			var shade:=clampf((au-h)*2.4,-.15,.35)
			s.set_color(Color(.68-shade,.5+.5*sin(u*18.+v*21.),h))
			s.add_vertex(Vector3(u*.5,h,v*.5))
	for j in NZ-1:
		for i in NX-1:
			var a:=j*NX+i
			for index:int in [a,a+1,a+NX,a+1,a+NX+1,a+NX]:s.add_index(index)
	s.generate_normals()
	relief[kind]=s.commit()
	return relief[kind]

static func place(parent:Node3D,at:Vector3,dimensions:Vector3,yaw:float,night:=false,kind:=0)->MeshInstance3D:
	var body:=MeshInstance3D.new()
	body.name=["BellSummit","InlandSaddle","HarbourHeadland"][kind]
	body.mesh=mesh(kind)
	var mat:=ShaderMaterial.new()
	mat.shader=FINISH
	mat.set_shader_parameter("aggregate",GRAIN)
	mat.set_shader_parameter("cliff_scan",preload("res://art/limestone_scan.jpg"))
	mat.set_shader_parameter("limestone_beds",preload("res://art/limestone_beds.jpg"))
	mat.set_shader_parameter("night",night)
	body.material_override=mat
	body.rotation.y=yaw
	body.scale=dimensions
	body.position=at
	body.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(body)
	if not night:plant_foothills(parent,body,kind)
	return body

static func valley(parent:Node3D)->void:
	place(parent,Vector3(665,-14,-172),Vector3(435,165,275),-.33)
	place(parent,Vector3(1077,-15,-355 if parent.get("ferry_basin")==true else -193),Vector3(617,162,283),.43,false,1)
	place(parent,Vector3(1910,-10,-53),Vector3(310,104,184),-.35,false,2)
	slope_groves(parent)
static func grove_canopy()->ArrayMesh:
	if grove_mesh:return grove_mesh
	var tree:=SurfaceTool.new()
	tree.begin(Mesh.PRIMITIVE_TRIANGLES)
	const Canopy:=preload("res://mediterranean_canopy.gd")
	for k in 5:
		var a:=TAU*k/5.
		var b:=TAU*(k+1)/5.
		var bottom_a:=Vector3(cos(a)*.099,-.17,sin(a)*.099)
		var bottom_b:=Vector3(cos(b)*.099,-.17,sin(b)*.099)
		var top:=Vector3(.07,.72,-.05)
		Canopy.face(tree,bottom_a,bottom_b,top,Color("#645444"))
	for k in 3:
		var a:=k*2.40
		var pos:=Vector3(cos(a)*.26,.68+.11*sin(a),sin(a)*.24)
		Canopy.bank(tree,pos,Vector2(.61,.44),.39,k*.78,Color("#263a32"),Color("#637447"),5)
	var material:=StandardMaterial3D.new()
	material.cull_mode=BaseMaterial3D.CULL_DISABLED
	material.vertex_color_use_as_albedo=true
	material.vertex_color_is_srgb=true
	material.roughness=.95
	tree.set_material(material)
	grove_mesh=tree.commit()
	return grove_mesh

static func plant_foothills(parent:Node3D,body:MeshInstance3D,kind:int)->void:
	var rng:=RandomNumberGenerator.new()
	rng.seed=23341+kind
	var grid:PackedFloat32Array=elevation_grids[kind]
	var poses:Array[Transform3D]=[]
	for i in 540:
		var u:=rng.randf_range(-.91,.89)
		var v:=rng.randf_range(-.88,.91)
		var h:=on_surface(u,v,grid)
		if h<.09 or h>.45:continue
		var d:=Vector2((on_surface(u+.018,v,grid)-h)*body.scale.y/(.009*body.scale.x),(on_surface(u,v+.018,grid)-h)*body.scale.y/(.009*body.scale.z))
		if d.length()>.9 or sin(7.1*u+2.6*v)+.7*sin(v*11.1-u*3.)<.13:continue
		var foot:=body.to_global(Vector3(u*.5,h,v*.5))
		var size:=rng.randf_range(3.5,6.2)
		poses.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3(size,size*.76,size)),parent.to_local(foot)-Vector3.UP*.24))
	preload("res://mediterranean_canopy.gd").stand(parent,grove_canopy(),poses)
static func slope_groves(land)->void:
	var rng:=RandomNumberGenerator.new()
	rng.seed=25113
	# Olive belts follow the two vaulted approaches. The saddle and the
	# white faces of the cuts are unplanted, so their silhouettes stay readable.
	land.terrain_material.set_shader_parameter("grove_sites",PackedVector4Array(GROVE_SITES))
	for patch:Vector4 in GROVE_SITES:
		var poses:Array[Transform3D]=[]
		for i in 166:
			var t:=rng.randf_range(-1.,1.)
			var delta:=rng.randf_range(-1.,1.)
			if t*t+delta*delta>1.:continue
			var x:=patch.x+t*patch.z
			var z:float=land.center(x)+patch.y+delta*patch.w+sin(t*5.)*9.
			var p:=Vector2(x,z)
			if land.ferry_basin and land.inlet.depth(land,p)>-7.:continue
			if land.road_dist(p)<26. or sin(t*8.-delta*4.)+.54*cos(delta*7.)<-.6:continue
			var foot:Vector3=land.surface(p)-Vector3.UP*.20
			var size:=rng.randf_range(4.3,6.9)
			poses.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3(size,size*.76,size)),foot))
		preload("res://mediterranean_canopy.gd").stand(land,grove_canopy(),poses)
