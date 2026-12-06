extends RefCounted

# A sun-facing outer shell, a broken shoulder and a recessed underside.
# Construction is shared by olives, citrus and the vertical cypress sprays.
static func bank(mesh:SurfaceTool,center:Vector3,width:Vector2,height:float,phase:float,shade:Color,sun:Color,sides:int)->void:
	var rim:=PackedVector3Array()
	var shoulder:=PackedVector3Array()
	for i in sides:
		var angle:=TAU*i/sides
		var uneven:=.93+.13*sin(angle*3.+phase)+.06*sin(angle*5.-phase)
		var radial:=Vector3(cos(angle)*width.x,0.,sin(angle)*width.y).rotated(Vector3.UP,phase)
		rim.append(center+radial*uneven+Vector3.UP*height*(.08*sin(angle*3.+phase)-.11))
		shoulder.append(center+radial*(uneven*.70)+Vector3.UP*height*(.42+.17*cos(angle*2.-phase)))
	var crown:=center+Vector3(.10*width.x,height*.69,.11*width.y)
	var belly:=center-Vector3.UP*height*.78
	var extent := Vector3(width.x, height, width.y)
	for i in sides:
		var j:=(i+1)%sides
		var tint:=sun.lerp(shade,.16+.19*(1.+sin(i*2.3+phase)))
		leaf_face(mesh,center,extent,crown,shoulder[i],shoulder[j],tint.lightened(.055))
		leaf_face(mesh,center,extent,shoulder[i],rim[i],rim[j],tint)
		leaf_face(mesh,center,extent,shoulder[i],rim[j],shoulder[j],tint)
		leaf_face(mesh,center,extent,rim[i],belly,rim[j],shade)
		if i%2==0 and sides>=7:
			var radial:=Vector3(rim[i].x-center.x,0.,rim[i].z-center.z).normalized()
			var crosswise:=radial.cross(Vector3.UP)
			var foot:=rim[i].lerp(shoulder[i],.46)
			var reach:=maxf(width.x,width.y)*(.52+.12*sin(i*4.31+phase))
			var tip:=foot+radial*reach-Vector3.UP*height*(.24+.15*cos(phase+i))
			var leaf_width:=minf(width.x,width.y)*.16
			for k in 3:
				var bend:=.21+k*.24
				var bud:=foot.lerp(tip,bend)
				var side:=-1. if k%2==0 else 1.
				var end:=bud+(radial*.53+crosswise*(side*.70))*reach*.52
				end.y-=height*(.06+.12*bend)
				var middle:=bud.lerp(end,.53)+Vector3.UP*height*.06
				var transverse:=(end-bud).normalized().cross(Vector3.UP)*leaf_width
				var upper:=tint.lightened(.075+.045*cos(phase+k))
				var lower:=tint.lerp(shade,.42)
				face(mesh,bud,middle+transverse,end,upper)
				face(mesh,bud,end,middle-transverse,lower)

			if sides>=8:
				sprig(mesh,foot,tip+radial*reach*.55+Vector3.DOWN*height*.12,crosswise*width.y*.49,tint,phase+i)

# Fixed to the branch in three dimensions. Two bent segments let the shoot
# fall below the crown and cast a leaf-shaped shadow rather than facing the camera.
static func sprig(mesh:SurfaceTool,start:Vector3,end:Vector3,across:Vector3,tint:Color,phase:float)->void:
	var middle:=start.lerp(end,.46)+Vector3.UP*across.length()*.24
	var right:=across+Vector3.UP*across.length()*.66*sin(phase)
	var points:=[start-right*.60,start+right*.60,middle-right,middle+right,end-right*.45,end+right*.45]
	var uvs:=[Vector2(0,1),Vector2(1,1),Vector2(0,.55),Vector2(1,.55),Vector2(0,0),Vector2(1,0)]
	var ink:=Color(tint.r,tint.g,tint.b,.15)
	var normal:=right.cross(end-start).normalized()
	if normal.y<0.: normal=-normal
	for id:int in [0,1,2,2,1,3,2,3,4,4,3,5]:
		mesh.set_normal(normal)
		mesh.set_color(ink)
		mesh.set_uv(uvs[id])
		mesh.add_vertex(points[id])

static func leaf_face(mesh:SurfaceTool,center:Vector3,extent:Vector3,a:Vector3,b:Vector3,c:Vector3,tint:Color)->void:
	var plane := (c-a).cross(b-a).normalized()
	for vertex:Vector3 in [a,b,c]:
		var radial := ((vertex-center)/extent).normalized()
		mesh.set_normal(radial.lerp(plane,.28).normalized())
		mesh.set_uv(Vector2.ZERO)
		mesh.set_color(tint)
		mesh.add_vertex(vertex)

static func face(mesh:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,tint:Color)->void:
	mesh.set_normal((c-a).cross(b-a).normalized())
	mesh.set_uv(Vector2.ZERO)
	mesh.set_color(tint)
	for v:Vector3 in [a,b,c]:mesh.add_vertex(v)

static var citrus:Array[ArrayMesh]=[]

static func fruit_lobe(slot:int,lobe:int)->Vector3:
	var angle:=lobe*2.4+slot*.71
	return Vector3(cos(angle)*.31,.10*sin(angle*2.1)+.05*lobe,sin(angle)*.34)

static func fruit_anchor(seed_index:int)->Vector3:
	return fruit_lobe(posmod(seed_index,4),0)+Vector3.DOWN*.31

static func fruit_cluster(seed_index:int)->MeshInstance3D:
	var slot:=posmod(seed_index,4)
	if citrus.is_empty():
		for i in 4:
			var foliage:=SurfaceTool.new()
			foliage.begin(Mesh.PRIMITIVE_TRIANGLES)
			for lobe in 6:
				var angle:=lobe*2.4+i*.71
				var center:=fruit_lobe(i,lobe)
				var light:=Color("#718c43").lerp(Color("#639254"),(i+lobe)%4/3.)
				bank(foliage,center,Vector2(.53,.40),.31,angle,Color("#384f36"),light,9)
			citrus.append(foliage.commit())
	var part:=MeshInstance3D.new()
	part.mesh=citrus[slot]
	part.material_override=leaf_material()
	return part

static var leaves:ShaderMaterial
static func leaf_material()->ShaderMaterial:
	if not leaves:
		leaves=ShaderMaterial.new()
		leaves.shader=preload("res://art/lodge_verge/lodge_sprays.gdshader")
		leaves.set_shader_parameter("frond",preload("res://art/lodge_verge/olive_frond.png"))
		leaves.set_shader_parameter("leaf_mask",preload("res://art/lodge_verge/canopy_leaves.png"))
	return leaves

static var cypress_finish:ShaderMaterial
static func cypress_material()->ShaderMaterial:
	if cypress_finish==null:
		cypress_finish=ShaderMaterial.new()
		cypress_finish.shader=preload("res://cypress_needles.gdshader")
		cypress_finish.set_shader_parameter("foliage",preload("res://art/lodge_verge/canopy_leaves.png"))
	return cypress_finish

static func cypress_point(u:float,angle:float,seed_value:int)->Vector3:
	var radius:=.41*pow(maxf(0.,1.-u),.67)*smoothstep(-.32,.22,u)
	var wobble:=1.+.12*sin(angle*3.+u*8.+seed_value)
	return Vector3(.084*u*u+cos(angle)*radius*wobble,-.34+u*.91,sin(angle)*radius*wobble-.044*u)

static var cypresses:Array[ArrayMesh]=[]

# A cypress occupies a unit bounding box about the origin. Existing roadside
# stands use their authored transforms; small props use their original height.
static func cypress_mesh(seed_index:int)->ArrayMesh:
	if cypresses.is_empty():
		for seed_value in 3:
			var mesh:=SurfaceTool.new()
			mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
			var base:=Vector3(-.025,-.50,0.)
			var high:=Vector3(.02,-.17,.01)
			for k in 7:
				var a:=k*TAU/7.
				var b:=(k+1)*TAU/7.
				var u:=Vector3(cos(a),0.,sin(a))*.075
				var v:=Vector3(cos(b),0.,sin(b))*.075
				face(mesh,base+u,high+u*.65,high+v*.65,Color("#74654c"))
				face(mesh,base+u,high+v*.65,base+v,Color("#74654c"))
			# Dark connected core; the surrounding ascending sprays break its silhouette.
			for tier in 9:
				var u:=tier/9.
				var v:=(tier+1)/9.
				for side in 12:
					var left:=side*TAU/12.
					var right:=(side+1)*TAU/12.
					var low_a:=cypress_point(u,left,seed_value)
					var low_b:=cypress_point(u,right,seed_value)
					var top_a:=cypress_point(v,left,seed_value)
					var top_b:=cypress_point(v,right,seed_value)
					var pigment:=Color("#65734b").lerp(Color("#7d8553"),.5+.5*cos(left+u*5.))
					face(mesh,low_a,top_b,top_a,pigment)
					face(mesh,low_a,low_b,top_b,pigment)
					if (side+tier)%2==1:continue
					var radial:=Vector3(cos(left),0.,sin(left))
					var across:=Vector3(-radial.z,0.,radial.x)
					var length:float=(.24-.13*u)*(.88+.17*cos(side*3.+tier))
					var start:=low_a-radial*.035
					var end:=start+radial*length+Vector3.UP*(.13-.038*u)
					sprig(mesh,start,end,across*length*.58,pigment.lightened(.09),left)
					sprig(mesh,start,end+across*.04,(across*.5+radial*.45)*length*.52,pigment,left+.82)
			mesh.set_material(cypress_material())
			var tree:=mesh.commit()
			tree.resource_name="Cypress %d"%seed_value
			cypresses.append(tree)
	return cypresses[posmod(seed_index,cypresses.size())]

static func stand(parent:Node3D,mesh:Mesh,poses:Array[Transform3D])->void:
	if poses.is_empty():return
	var batch:=MultiMesh.new()
	batch.transform_format=MultiMesh.TRANSFORM_3D
	batch.mesh=mesh
	batch.instance_count=poses.size()
	for i in poses.size():batch.set_instance_transform(i,poses[i])
	var trees:=MultiMeshInstance3D.new()
	trees.multimesh=batch
	parent.add_child(trees)

static var wind_boughs:Array[ArrayMesh]=[]

static func wind_bough(seed_index:int)->MeshInstance3D:
	var slot:=posmod(seed_index,3)
	if wind_boughs.is_empty():
		for i in 3:
			var mesh:=SurfaceTool.new()
			mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
			for j in 5:
				var angle:=j*2.399+i*.67
				var spread:=.31 if j>0 else 0.
				var origin:=Vector3(cos(angle)*spread,sin(j*.79+i)*.13,sin(angle)*spread)
				bank(mesh,origin,Vector2(.58,.34),.28,angle,Color("#41523c"),Color("#809064"),8)
			mesh.set_material(leaf_material())
			wind_boughs.append(mesh.commit())
	var bough:=MeshInstance3D.new()
	bough.mesh=wind_boughs[slot]
	return bough
