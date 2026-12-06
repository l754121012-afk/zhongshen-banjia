extends RefCounted

# Cross sections, in metres, of the inland escarpment and the lower offshore isle.
# The two close-spaced pairs of stations form the face and cap of a limestone bed.
const INLAND: Array[Vector2] = [
	Vector2(98,-18),Vector2(132,7),Vector2(157,26),Vector2(165,44),
	Vector2(189,48),Vector2(207,56),Vector2(213,78),Vector2(239,82),
	Vector2(272,100),Vector2(305,76),Vector2(353,39),Vector2(446,-32)
]
const OFFSHORE: Array[Vector2] = [
	Vector2(151,-29),Vector2(199,-15),Vector2(235,0),Vector2(240,13),
	Vector2(263,18),Vector2(287,20),Vector2(296,37),Vector2(317,40),
	Vector2(347,55),Vector2(391,40),Vector2(463,16),Vector2(563,-31)
]

static func build(land,side:float)->void:
	if side<0.:preload("res://bell_massif.gd").valley(land)
	var knots:=INLAND if side<0. else OFFSHORE
	var sections:=PackedVector2Array()
	for k in range(knots.size()-1):
		var divisions:=ceili((knots[k+1].x-knots[k].x)/9.)
		for j in divisions:sections.append(knots[k].lerp(knots[k+1],float(j)/divisions))
	sections.append(knots[-1])
	var noise:=FastNoiseLite.new()
	noise.seed=9101 if side<0. else 409
	noise.frequency=.011
	var mesh:=SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var width:=sections.size()
	var row:=0
	var prior:=PackedVector3Array()
	var groves:Array[Transform3D]=[]
	var rng:=RandomNumberGenerator.new()
	rng.seed=837209 if side>0. else 93053
	for x in range(-360,1981,12):
		var station:=clampf(x,0.,land.END)
		var center:float=land.branch(station) if side>0. and land.ferry_basin else land.center(station)
		var base:float=land.altitude(station)*(.70 if side<0. else .19)
		var summit:=.72+.48*sin(x*.008+side)+.31*noise.get_noise_1d(x*.52)
		var current:=PackedVector3Array()
		for j in width:
			var depth:=sections[j].x
			var rill:=noise.get_noise_2d(x,depth*.43)
			var finger:=smoothstep(.12,.88,sin(x*.043+depth*.065+1.8*noise.get_noise_1d(x)))
			var spur:=maxf(0.,sin(x*.030+depth*.010+2.7*noise.get_noise_1d(x*.41)))
			var shoulder:=smoothstep(110.,193.,depth)*(1.-smoothstep(310.,450.,depth))
			var offset:=13.*sin(x*.012+side)+rill*20.-shoulder*(spur*14.+finger*8.)
			var h:=base+minf(0.,sections[j].y)+maxf(0.,sections[j].y)*summit
			h+=(rill*22.+spur*11.-finger*9.)*shoulder
			# A cap breaks into buttresses above the softer, recessed slope.
			var cap:=smoothstep(215.,255.,depth)*(1.-smoothstep(344.,384.,depth))
			var cleft:=1.-smoothstep(.06,.24,absf(sin(x*.037+rill*1.36+depth*.004)))
			h+=cap*(5.6*smoothstep(.30,.72,spur)-8.7*cleft)
			if side>0. and land.ferry_basin:
				# The harbour opens to sea between the offshore headlands.
				h-=144.*smoothstep(115.,370.,x)*(1.-smoothstep(1510.,1830.,x))
			var tuff:=.5+.5*noise.get_noise_2d(x*.61,depth*.63)
			mesh.set_color(Color(.52+.26*tuff,tuff,clampf(h/120.,.11,.71)))
			var point:=Vector3(x,h,center+side*(depth+offset))
			current.append(point)
			mesh.add_vertex(point)
			if row>0 and j>0:
				var a:=(row-1)*width+j-1
				var b:=a+width
				if side>0.:
					for i in [a,b,a+1,b,b+1,a+1]:mesh.add_index(i)
				else:
					for i in [a,a+1,b,b,a+1,b+1]:mesh.add_index(i)
			if row>0 and j>0 and depth>170. and depth<365. and h>6.:
				# Pick points on the drawn triangle. Broken thickets follow sheltered
				# ledges, leaving the white vertical faces and gullies exposed.
				var tread:Vector3=prior[j]-prior[j-1]
				var rise_grade:=absf(tread.y)/maxf(1.,absf(tread.z))
				var pocket:=sin(x*.022+depth*.029)+.88*rill+.49*sin(x*.061-depth*.042)
				if rise_grade<.58 and pocket>.16 and rng.randf()<.36:
					var weights:=Vector2(rng.randf(),rng.randf())
					if weights.x+weights.y>1.:weights=Vector2.ONE-weights
					var foot:=prior[j-1]+(current[j-1]-prior[j-1])*weights.x+tread*weights.y
					var size:=rng.randf_range(3.2,6.9)
					var form:=Vector3(size*1.15,size*rng.randf_range(.73,1.13),size)
					groves.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(form),foot-Vector3.UP*.16))
		prior=current
		row+=1
		if row%18==0 or x+12>=1981:
			if not groves.is_empty():
				var stand:=Node3D.new()
				land.add_child(stand)
				preload("res://mediterranean_canopy.gd").stand(stand,preload("res://bell_massif.gd").grove_canopy(),groves)
				var trees:=stand.get_child(0) as MultiMeshInstance3D
				trees.visibility_range_end=680.
				trees.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
				groves.clear()
	mesh.generate_normals()
	var material:=ShaderMaterial.new()
	material.shader=preload("res://bell_massif.gdshader")
	material.set_shader_parameter("aggregate",preload("res://art/lodge_gravel.jpg"))
	material.set_shader_parameter("cliff_scan",preload("res://art/limestone_scan.jpg"))
	material.set_shader_parameter("limestone_beds",preload("res://art/limestone_beds.jpg"))
	var ridge:=MeshInstance3D.new()
	ridge.name="InlandEscarpment" if side<0. else "OffshoreEscarpment"
	ridge.mesh=mesh.commit()
	ridge.material_override=material
	ridge.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	land.add_child(ridge)
