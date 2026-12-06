extends RefCounted

# Rosemary, sea thyme and flowering broom share one opaque mesh per clump.
# Short canopy layers keep the lower stems and individual pale tips visible.
static var stocks:Array[ArrayMesh]=[]

static func triangle(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,tone:Color)->void:
	var n:=(b-a).cross(c-a).normalized()
	if n.y<0.:n=-n
	st.set_normal(n.lerp(Vector3.UP,.47).normalized())
	st.set_color(tone)
	for v:Vector3 in [a,b,c]:st.add_vertex(v)

static func stock(variant:int)->ArrayMesh:
	if stocks.is_empty():
		var mat:=StandardMaterial3D.new()
		mat.cull_mode=BaseMaterial3D.CULL_DISABLED
		mat.vertex_color_use_as_albedo=true
		mat.vertex_color_is_srgb=true
		mat.roughness=.95
		for pick in 3:
			var st:=SurfaceTool.new()
			st.begin(Mesh.PRIMITIVE_TRIANGLES)
			var rng:=RandomNumberGenerator.new()
			rng.seed=759+pick*91
			for j in 32:
				var angle:=j*2.40
				var distance:=sqrt(rng.randf())
				var out:=Vector3(cos(angle),0.,sin(angle))
				var across:=out.cross(Vector3.UP)
				var heel:=out*distance*.45
				var h:=rng.randf_range(.39,.78)*(1.-.46*distance)
				var tip:=heel+out*(.19+.45*distance)+Vector3.UP*h
				var middle:=heel.lerp(tip,.54)+Vector3.UP*.048
				var width:=across*rng.randf_range(.043,.087)
				var tone:=Color("#43583c").lerp(Color("#85925d"),rng.randf())
				triangle(st,heel,middle+width,tip,tone.darkened(.1))
				triangle(st,heel,tip,middle-width,tone.lightened(.06))
				var flower:=Color("#c6aa55") if pick==0 else (Color("#cea5bf") if pick==1 else Color("#cec59e"))
				if j%3!=0:
					for k in 2:
						var base:=middle.lerp(tip,.52+.15*k)+across*(.027 if k%2 else -.027)
						var w:=rng.randf_range(.037,.065)
						var edge:=base+out*w*.68
						triangle(st,base-across*w,base+across*w,edge+Vector3.UP*w*1.2,flower.darkened(.10))
						triangle(st,base-across*w,edge+Vector3.UP*w*1.2,base-out*w,flower)
			st.set_material(mat)
			stocks.append(st.commit())
	return stocks[posmod(variant,3)]

static func plant(land:Node3D)->void:
	var random:=RandomNumberGenerator.new()
	random.seed=947112
	for district in 33:
		var groups:Array=[[],[],[]]
		for stand in 8:
			var x:=20.+district*48.+random.randf_range(0.,47.)
			if x>=1511.:continue
			var side:=-1. if random.randf()>.52 else 1.
			var slow:bool=side>0. and x>land.FORK and x<land.JOIN
			var offset:=random.randf_range(5.3,18.3)
			var type:=posmod(district+floori(stand*.51),3)
			for plant_id in random.randi_range(7,17):
				var xx:=x+random.randf_range(-4.6,4.6)
				var dd:=clampf(offset+random.randf_range(-2.6,2.6),5.2,28.)
				var point:Vector2=land.road(xx,slow,dd*side)
				if land.traffic_turnout(point,.5):continue
				var foot:Vector3=land.surface(point)
				var size:=random.randf_range(.67,1.45)
				var tr:=Transform3D(Basis(Vector3.UP,random.randf()*TAU).scaled(Vector3(size,size*1.2,size)),foot-Vector3.UP*.035)
				if not land.orchard_work_path(point,.8):groups[type].append(tr)
		for type in 3:
			var poses:Array[Transform3D]=[]
			poses.assign(groups[type])
			if poses.is_empty():continue
			var shrub:=MultiMesh.new()
			shrub.mesh=stock(type)
			shrub.transform_format=MultiMesh.TRANSFORM_3D
			shrub.instance_count=poses.size()
			for i in poses.size():shrub.set_instance_transform(i,poses[i])
			var verge:=MultiMeshInstance3D.new()
			verge.multimesh=shrub
			verge.visibility_range_end=105.
			verge.visibility_range_end_margin=14.
			land.add_child(verge)
