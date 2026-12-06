extends RefCounted

# Meshes are built upright in metres. Wood and foliage each draw once per tree.
static var bark:ShaderMaterial

static func bark_material()->ShaderMaterial:
	if not bark:
		bark=ShaderMaterial.new()
		bark.shader=preload("res://olive_bark.gdshader")
		bark.set_shader_parameter("bark_scan",preload("res://art/lodge_verge/bark_channels.jpg"))
	return bark


static func make(seed_value:int,hero:bool)->Node3D:
	var tree:=Node3D.new()
	var rng:=RandomNumberGenerator.new()
	rng.seed=seed_value
	var wood:=SurfaceTool.new()
	var leaves:=SurfaceTool.new()
	for surface in [wood,leaves]:surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var waist:=Vector3(.11,.56,-.04)
	var fork:=Vector3(-.10,1.12,.12)
	limb(wood,[Vector3.DOWN*.08,Vector3(.045,.20,-.025),waist,fork],[.30,.215,.16,.14],.4)
	var phase:=rng.randf()*TAU
	for root in 4:
		var a:=phase+root*TAU/4.
		var run:=Vector3(cos(a),0.,sin(a))
		limb(wood,[run*.61-Vector3.UP*.12,run*.36+Vector3.UP*.025,run*.18+Vector3.UP*.11,waist*.73],[.012,.071,.11,.10],a)
	for i in 4:
		var az:=phase+i*TAU/4.+rng.randf_range(-.27,.27)
		var out:=Vector3(cos(az),0,sin(az))
		var across:=out.cross(Vector3.UP)
		var heel:=fork.lerp(waist,.17*i)
		var elbow:=heel+out*.42+Vector3.UP*rng.randf_range(.24,.49)
		var knuckle:=elbow+out*rng.randf_range(.27,.50)+across*.19+Vector3.UP*rng.randf_range(.42,.72)
		limb(wood,[heel,elbow,knuckle],[.12,.088,.054],az)
		for side:float in [-1.,1.]:
			var tip:=knuckle+out*rng.randf_range(.13,.34)+across*side*rng.randf_range(.22,.45)+Vector3.UP*rng.randf_range(.12,.39)
			limb(wood,[knuckle,tip],[.054,.016],az)
			spray(leaves,tip,out,across,rng,hero)
			var twig:=tip+out*.22+across*side*.14+Vector3.UP*.19
			limb(wood,[tip,twig],[.035,.010],az)
			spray(leaves,twig,out,across,rng,hero)
	wood.set_material(bark_material())
	leaves.set_material(preload("res://mediterranean_canopy.gd").leaf_material())
	for surface in [wood,leaves]:
		var part:=MeshInstance3D.new();part.mesh=surface.commit();tree.add_child(part)
	return tree

static func limb(mesh:SurfaceTool,path:Array,radii:Array,phase:float)->void:
	# Smooth the major forks while keeping the shoots and contact points fixed.
	var spine:Array=[]
	var widths:Array=[]
	for row in path.size()-1:
		spine.append(path[row])
		widths.append(radii[row])
		if float(radii[row])>.08 and Vector3(path[row]).distance_to(path[row+1])>.23:
			var mid:Vector3=path[row].cubic_interpolate(path[row+1],path[maxi(0,row-1)],path[mini(path.size()-1,row+2)],.5)
			spine.append(mid)
			widths.append(lerpf(radii[row],radii[row+1],.48))
	spine.append(path.back())
	widths.append(radii.back())
	path=spine
	radii=widths
	var rings:Array[PackedVector3Array]=[]
	var across:=Vector3.RIGHT
	for row in path.size():
		var axis:Vector3=(path[mini(row+1,path.size()-1)]-path[maxi(0,row-1)]).normalized()
		if row==0: across=Vector3.BACK if absf(axis.z)<.85 else Vector3.RIGHT
		across=across.slide(axis).normalized()
		var back:=axis.cross(across)
		var ring:=PackedVector3Array()
		for j in 10:
			var az:=phase+TAU*j/10.+.085*row
			var groove:=.13*cos(3.*az+.15*row)+.078*sin(5.*az-.18*row)
			var radius:float=radii[row]*(1.+groove)
			ring.append(path[row]+(across*cos(az)+back*sin(az))*radius)
		rings.append(ring)
	var length_along:=0.
	for row in path.size()-1:
		var next_length:=length_along+Vector3(path[row+1]-path[row]).length()
		for j in 10:
			var k:=(j+1)%10
			for corner:int in [0,2,3,0,3,1]:
				var upper:=corner>=2
				var right:=corner%2==1
				var layer:=row+int(upper)
				var index:=k if right else j
				var normal:Vector3=(rings[layer][index]-path[layer]).normalized()
				mesh.set_normal(normal)
				var az:float=(j+int(right))/10.
				var v:float=next_length if upper else length_along
				mesh.set_uv(Vector2(az+phase*.112+v*.065,v*.67+phase*.27))
				mesh.set_color(Color(.70+.14*cos(az*TAU*3.+phase),.65,.56))
				mesh.add_vertex(rings[layer][index])
		length_along=next_length

static func spray(mesh:SurfaceTool,origin:Vector3,out:Vector3,across:Vector3,rng:RandomNumberGenerator,hero:bool)->void:
	var extent:=rng.randf_range(.40,.63)
	# Three tapered, overlapping banks form the dark interior; free leaf tips break the rim.
	for bank in 3:
		var core:=origin+out*rng.randf_range(-.22,.20)+across*rng.randf_range(-.18,.18)
		var radius:=extent*rng.randf_range(.48,.70)
		preload("res://mediterranean_canopy.gd").bank(mesh,core,Vector2(radius*1.34,radius*.90),radius*.84,rng.randf()*TAU,Color("#43563e"),Color("#7f9267"),8)
	for j in (32 if hero else 12):
		var az:=rng.randf()*TAU
		var spread:=sqrt(rng.randf())
		var axis:=(out*cos(az)+across*sin(az)).normalized()
		var bud:=origin+axis*spread*extent+Vector3.UP*(.12*(1.-spread)+rng.randf_range(-.12,.14))
		var tone:=Color("#4b604c").lerp(Color("#8f9c7a"),rng.randf_range(.22,.72))
		for i in 6:
			var dir:=(axis+axis.cross(Vector3.UP)*(.88 if i%2 else -.88)).normalized()
			var root:=bud+axis*.034*i
			var tip:=root+dir*rng.randf_range(.098,.15)+Vector3.UP*rng.randf_range(-.045,.075)
			var mid:=root.lerp(tip,.55)+Vector3.UP*.012
			var half:=dir.cross(Vector3.UP)*rng.randf_range(.017,.032)
			mesh.set_normal((Vector3.UP+axis*.50).normalized())
			mesh.set_color(tone)
			for p:Vector3 in [root,mid+half,tip]:mesh.add_vertex(p)
			mesh.set_color(tone.lightened(.13))
			for p:Vector3 in [root,tip,mid-half]:mesh.add_vertex(p)

# A lower-cost form for dense hillside rows. Each district submits a single
# instanced mesh per variant, with solid branch silhouettes and open crowns.
static var rows:Array[ArrayMesh]=[]
static func row_mesh(slot:int)->ArrayMesh:
	if rows.is_empty():
		for i in 3:
			var st:=SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var phase:=i*2.17
			var fork:=Vector3(.055,.90,-.033)
			limb(st,[Vector3.DOWN*.05,Vector3(-.08,.49,.04),fork],[.145,.115,.097],phase)
			var tips:Array[Vector3]=[]
			for j in 4:
				var a:=TAU*j/4.+phase
				var run:=Vector3(cos(a),0.,sin(a))
				var elbow:=fork+run*(.33+.08*sin(a))+Vector3.UP*.33
				var end:=elbow+run*.24+Vector3.UP*(.22+.18*cos(j+phase))
				limb(st,[fork,elbow,end],[.080,.057,.026],a)
				tips.append(end)
			st.set_material(bark_material())
			var result:=st.commit()
			st=SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			for j in tips.size():
				var direction:=Vector3(cos(phase+j*1.57),0.,sin(phase+j*1.57))
				for k in 3:
					var across:=direction.cross(Vector3.UP)
					var tuft:=tips[j]+direction*(.24-.19*k)+across*(k-1.)*.24+Vector3.UP*.17*k
					preload("res://mediterranean_canopy.gd").bank(st,tuft,Vector2(.62-.06*k,.38),.28,phase+j+k*.74,Color("#42543c"),Color("#839263"),7)
			st.set_material(preload("res://mediterranean_canopy.gd").leaf_material())
			st.commit(result)
			result.resource_name="Olive grove %d"%i
			rows.append(result)
	return rows[posmod(slot,rows.size())]

# Evergreen holm oaks along the spine road and on the offshore headland.
# One mesh carries both the dark scaffolding and the broad crown masses.
static var oaks:Array[ArrayMesh]=[]
static func holm_oak(slot:int)->ArrayMesh:
	if oaks.is_empty():
		for variant in 3:
			var st:=SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var foliage:=SurfaceTool.new()
			foliage.begin(Mesh.PRIMITIVE_TRIANGLES)
			var phase:=variant*1.93
			var fork:=Vector3(.035,.83,.06)
			limb(st,[Vector3.DOWN*.06,Vector3(-.06,.46,.03),fork],[.19,.132,.108],phase)
			for arm in 5:
				var angle:=arm*2.40+phase
				var dir:=Vector3(cos(angle),0.,sin(angle))
				var tall:=float(arm%3)*.14
				var elbow:=fork+dir*(.31+.06*cos(angle))+Vector3.UP*(.21+tall)
				var tip:=elbow+dir*(.32-.07*tall)+Vector3.UP*(.23+tall)
				limb(st,[fork,elbow,tip],[.095,.063,.033],angle)
				for tuft in 3:
					var crosswise:=dir.cross(Vector3.UP)*(tuft-1)*.25
					var middle:=tip+crosswise-dir*(.14*tuft)+Vector3.UP*(.12*tuft)
					var top:=Color("#628152").lerp(Color("#8b975e"),.48+.34*cos(angle+tuft))
					preload("res://mediterranean_canopy.gd").bank(foliage,middle,Vector2(.64,.48),.45,angle+tuft*.48,Color("#364b32"),top,7)
			st.set_material(bark_material())
			var tree:=st.commit()
			foliage.set_material(preload("res://mediterranean_canopy.gd").leaf_material())
			foliage.commit(tree)
			oaks.append(tree)
	return oaks[posmod(slot,oaks.size())]
