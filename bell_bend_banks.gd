extends RefCounted

const Stone:=preload("res://quarry_stone.gd")

func build(land:Node3D)->void:
	# Orchard walls retain the existing drops. The spring bend exposes the
	# same limestone in situ on the uphill cutting and the opposite bank.
	for run:Vector3 in [Vector3(90.,108.,7.7),Vector3(132.,150.,7.9),
			Vector3(91.,102.,14.1),Vector3(132.,149.,14.4),Vector3(101.,145.,23.3)]:
		var trace:=PackedVector2Array()
		for i in ceili((run.y-run.x)/2.5)+1:
			var x:=minf(run.x+2.5*i,run.y)
			trace.append(land.road(x,false,run.z+.43*sin(x*.24)))
		preload("res://bell_farm_wall.gd").build(land,trace,-1.,.15,roundi(run.x*91.))
	preload("res://coast_headlands.gd").spring_groves(land)
	var beds:=SurfaceTool.new()
	beds.begin(Mesh.PRIMITIVE_TRIANGLES)
	beds.set_smooth_group(-1)
	for patch:Vector4 in [Vector4(407.,10.6,22.,2.7),Vector4(428.,11.2,22.,3.45),Vector4(448.,11.1,19.,2.88),
			Vector4(420.,-16.5,15.,1.18),Vector4(439.,-16.,17.,1.54)]:
		outcrop(land,beds,patch)
	finish(land,beds,"BellBendRockCuts",Stone.bedrock("#b4ab96",.91))

func finish(land:Node3D,st:SurfaceTool,title:String,material:ShaderMaterial)->void:
	st.set_material(material)
	st.generate_normals()
	var mesh:=MeshInstance3D.new()
	mesh.name=title
	mesh.mesh=st.commit()
	land.add_child(mesh)

func outcrop(land:Node3D,mesh:SurfaceTool,p:Vector4)->void:
	var previous:=PackedVector3Array()
	var toward:= -1.0 if p.y>0. else 1.
	for i in 13:
		var t:=i/12.
		var x:=p.x+t*p.z
		var envelope:=smoothstep(0.,.13,t)*(1.-smoothstep(.84,1.,t))
		var depth:=p.w*(.78+.23*sin(t*9.1+p.x)+.10*cos(t*18.))*envelope
		var z:float=land.center(x)+p.y+.64*sin(t*7.+p.x)
		var rim:Vector3=land.surface(Vector2(x,z))
		var base:=rim.y
		rim.y+=depth*.73-.12
		var toe:Vector3=land.surface(Vector2(x,z+toward*(1.8+depth*.66)))
		var back:Vector3=land.surface(Vector2(x,z-toward*(1.5+depth*.53)))
		var rise:=.23*sin(x*.73)
		var row:=PackedVector3Array([back-Vector3.UP*.28,rim,
			Vector3(x+.06,base+depth*.43,z+toward*(.22+depth*.15)),Vector3(x+.06,base+depth*.34,z+toward*(.04+depth*.11)),
			Vector3(x,base+depth*.17+rise*.3,z+toward*(.43+depth*.22)),Vector3(x,base+depth*.07,z+toward*(.39+depth*.19)),
			toe-Vector3.UP*.35])
		if i:
			for k in row.size()-1:
				var l:float=[.92,.98,.54,.84,.62,.76][k]
				quad(mesh,previous[k],row[k],row[k+1],previous[k+1],l)
		previous=row

func tri(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,light:float)->void:
	st.set_color(Color(light,light,light))
	for v:Vector3 in [a,b,c]:st.add_vertex(v)

func quad(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3,light:float)->void:
	tri(st,a,b,c,light)
	tri(st,a,c,d,light)
