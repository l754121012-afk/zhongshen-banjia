extends RefCounted

const Stone := preload("res://quarry_stone.gd")
const Canopy := preload("res://mediterranean_canopy.gd")
const Olive := preload("res://lodge_olive.gd")

# The inshore cliff is a perforated slab of tilted limestone. Its entrance,
# back face and curved soffit are all geometry, including below the tide line.
static func sea_gate(port:Node3D)->void:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(-1)
	var prior:=PackedVector3Array()
	for i in 41:
		var theta:=TAU * i / 40.
		var c:=cos(theta)
		var s:=sin(theta)
		var notch:=sin(3.*theta+.54)*.69+cos(7.*theta+.12)*.32
		var inner:=Vector2(c*(5.1+.78*s)+1.22*s,1.05+s*(5.9+notch*.77))
		var edge:=Vector2(c*(15.+3.1*cos(theta*2.+1.))+1.6*s,1.4+s*(11.7+notch*1.6)+3.1*c)
		edge.y+=smoothstep(.09,.83,s)*(2.1*signf(c)*smoothstep(.2,.88,absf(c))-.93*cos(theta*9.+.65))
		var ring:=PackedVector3Array()
		for depth:Vector3 in [Vector3(0.,-.2,.44),Vector3(.20,-.7,.65),Vector3(.86,.3,.59),Vector3(1.,1.,.24),Vector3(.93,.22,-.52),Vector3(.44,-.18,-.65),Vector3(.04,.38,-.49),Vector3(-.06,0.,-.05)]:
			var q:=inner.lerp(edge,depth.x)
			ring.append(Vector3(q.x+depth.y*.64,q.y+depth.y*.58,(7.3+notch+1.3*c)*depth.z+q.x*.17))
		if i>0:
			for j in ring.size():
				var k:=(j+1)%ring.size()
				var shade:=clampf(.81+.15*sin(theta*4.+.36*j)+.045*cos(theta*13.),.66,1.)
				st.set_color(Color(shade,shade,shade))
				for v:Vector3 in [prior[j],ring[k],ring[j],prior[j],prior[k],ring[k]]:st.add_vertex(v)
		prior=ring
	st.generate_normals()
	var cliff:=MeshInstance3D.new()
	cliff.name="WaveCutArch"
	cliff.mesh=st.commit()
	cliff.material_override=Stone.bedrock("#c1ac88",1.44)
	port.add_child(cliff)
	cliff.position=Vector3(-37.,-1.8,54.)
	cliff.rotation.y=.54
	preload("res://quarry_stone.gd").set_waterline(cliff,port.global_position.y-.9)
	# The broken foot and a split stack share the same geological strike.
	for params:Vector4 in [Vector4(-67.,63.,11.,8.),Vector4(-73.,68.,6.,12.),Vector4(-29.,74.,12.,6.),Vector4(-19.,78.,9.,3.)]:
		var stack:=MeshInstance3D.new()
		stack.mesh=Stone.fieldstone()
		stack.material_override=cliff.material_override
		port.add_child(stack)
		stack.position=Vector3(params.x+10.,-1.4,params.y-15.)
		preload("res://quarry_stone.gd").set_waterline(stack,port.global_position.y-.9)
		stack.rotation.y=.7*sin(params.x)
		stack.scale=Vector3(params.z,params.w*2.,params.z*.82)

	# Tilted promontories flank the natural arch. The water aperture stays open
	# even in side view; every ledge, notch and sheltered tree is three-dimensional.
	for cape:Vector4 in [Vector4(-60.,66.,17.,15.),Vector4(-72.,80.,18.,22.),Vector4(-15.,66.,11.,12.),Vector4(-7.,80.,12.,9.)]:
		cape_beds(port,cape)

static func cape_beds(port:Node3D,site:Vector4,foot_y:float=-2.9,tree_scale:float=1.)->void:
	var mesh:=SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	mesh.set_smooth_group(-1)
	var prior:=PackedVector3Array()
	var phase:=site.x*.197
	var origin:=Vector3(site.x,foot_y,site.y)
	const FRACTURES:=17
	for ledge:Vector2 in [Vector2(.0,1.09),Vector2(.17,1.02),Vector2(.28,.94),Vector2(.32,1.),Vector2(.53,.91),Vector2(.57,.96),Vector2(.87,.84),Vector2(.91,.86),Vector2(1.,.72)]:
		var ring:=PackedVector3Array()
		for i in FRACTURES:
			var az:=TAU*i/FRACTURES
			var face:=Vector2(cos(az),sin(az))
			var joint:=.10*sin(az*3.+phase)+.07*cos(az*5.-phase)
			var erosion:=.068*sin(az*4.+phase+ledge.x*3.)+.035*cos(az*7.-phase)
			var radial:=site.z*(ledge.y+joint+erosion)
			var x:=radial*face.x-ledge.x*1.74
			var z:=radial*face.y*.67
			var y:=site.w*ledge.x+.12*x+.08*z+ledge.x*1.1*sin(az*3.+phase)
			ring.append(origin+Vector3(x,y,z))
		if not prior.is_empty():
			for i in FRACTURES:
				var k:=(i+1)%FRACTURES
				var stain:=.82+.14*sin(i*2.73+phase)*sin(ledge.x*2.)
				mesh.set_color(Color(stain,stain,stain))
				for v:Vector3 in [prior[i],ring[k],ring[i],prior[i],prior[k],ring[k]]:mesh.add_vertex(v)
		prior=ring
	var center:=origin+Vector3(-1.74,site.w+.18,0.)
	var poses:Array[Transform3D]=[]
	for i in FRACTURES:
		var k:=(i+1)%FRACTURES
		for v:Vector3 in [center,prior[i],prior[k]]:mesh.add_vertex(v)
		if sin(i*2.51+phase)<-.33 or (tree_scale<1. and i%2==0):continue
		var foot:=center.lerp(prior[i].lerp(prior[k],.38),.37+.38*absf(cos(i+phase)))
		var size:=(1.61+1.22*(.5+.5*sin(i*3.7+phase)))*tree_scale
		poses.append(Transform3D(Basis(Vector3.UP,i*1.7).scaled(Vector3(size,size*.92,size)),foot))
	mesh.generate_normals()
	var body:=MeshInstance3D.new()
	body.name="LimestoneCape"
	body.mesh=mesh.commit()
	body.material_override=Stone.bedrock("#d7c5a2",1.08)
	port.add_child(body)
	preload("res://quarry_stone.gd").set_waterline(body,port.global_position.y-.9)
	Canopy.stand(port,Olive.row_mesh(posmod(roundi(site.x),3)),poses)

# A wind-pruned strip above the road casts long, broken shadows from living
# crowns. Keep the open view of the water channel on the inside of the bend.
static func spring_groves(land:Node3D)->void:
	var groves:=[Vector3(393.,11.6,4.),Vector3(420.,16.,5.),Vector3(447.,12.,4.),Vector3(456.,-18.,5.),Vector3(482.,-23.,6.),Vector3(507.,16.,5.)]
	var random:=RandomNumberGenerator.new()
	random.seed=543912
	var cluster:=Node3D.new()
	land.add_child(cluster)
	for slot in 3:
		var poses:Array[Transform3D]=[]
		for patch:Vector3 in groves:
			for j in int(patch.z):
				var x:=patch.x+random.randf_range(-11.,11.)
				var z:=patch.y+signf(patch.y)*random.randf_range(-1.1,13.)
				var at:Vector3=land.surface(land.road(x,false,z))
				var h:=random.randf_range(3.4,5.8)
				poses.append(Transform3D(Basis(Vector3.UP,random.randf()*TAU).scaled(Vector3(h*.78,h*.72,h*.68)),at))
		Canopy.stand(cluster,Olive.row_mesh(slot),poses)
	for stand:MultiMeshInstance3D in cluster.get_children():
		stand.visibility_range_end=230.
		stand.visibility_range_end_margin=24.
