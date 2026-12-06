extends RefCounted

const Stone:=preload("res://quarry_stone.gd")
const Wood:=preload("res://harbour_materials.gd")
var art:=preload("res://workshop.gd").new()

func net_quay(port:Node3D,street:Node3D,valley:Node3D,rim:Array[Vector2])->void:
	var paved:=SurfaceTool.new()
	paved.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in rim.size()-1:
		var from:=rim[i]
		var to:=rim[i+1]
		var a:=Vector3(from.x,-.06,from.y-.88)
		var b:=Vector3(to.x,-.06,to.y-.88)
		var c:=Vector3(to.x,-.10,9.6)
		var d:=Vector3(from.x,-.10,9.6)
		for v:Vector3 in [a,b,c,a,c,d]:
			paved.set_uv(Vector2(v.x,v.z))
			paved.set_normal(Vector3.UP)
			paved.add_vertex(v)
	var apron:=MeshInstance3D.new()
	apron.mesh=paved.commit()
	apron.material_override=Stone.blocks("#ab9676","#706454")
	apron.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	street.add_child(apron)
	# Two adjacent sheds face into the harbor rather than across the roadway.
	# Their wheels draw long-travel nets through and hang them up under the eaves.
	var rack:=art.group(street,Vector3(-32.,.1,14.1))
	rack.rotation.y=.13
	var blue:=Wood.sample(1,"#39706a",2.2,true,.57)
	var wood:=Wood.sample(1,"#907354",2.4,true,.49)
	var pillars:=Stone.blocks("#c4af89","#807563")
	for x:float in [-5.65,-.52,4.62]:
		for z:float in [-1.45,2.53]:
			var shoe:=art.box(rack,Vector3(x,.35,z),Vector3(.75,.86,.75),"#b0a185")
			shoe.material_override=pillars
			var upright:=art.box(rack,Vector3(x,1.99,z),Vector3(.29,3.47,.30),"#386965")
			upright.material_override=blue
			for side in [-1.,1.]:
				if (side<0. and x< -5.) or (side>0. and x>4.):continue
				art.beam(rack,Vector3(x,2.38,z),Vector3(x+side*.91,3.65,z),.108,"#7b674b")
			if z>0.:
				art.beam(rack,Vector3(x,3.56,z),Vector3(x,5.24,2.84),.103,"#aa845e")
			else:
				art.beam(rack,Vector3(x,2.91,-1.93),Vector3(x,3.62,z),.075,"#706249")
			var w:=rack.to_global(Vector3(x,0,z))
			valley.block(Vector2(w.x,w.z),.48)
	for z:float in [-1.45,2.53]:
		var tie:=art.box(rack,Vector3(-.45,3.63,z),Vector3(11.15,.27,.31),"#796045")
		tie.material_override=wood
	for x:float in [-5.65,-3.,-.52,2.13,4.62]:
		art.beam(rack,Vector3(x,3.62,-1.45),Vector3(x,4.24,2.72),.11,"#90744e")
	var textile:=art.group(port,Vector3(-32.,.1,14.1))
	textile.rotation.y=.13
	for i in 2:
		var cloth:=MeshInstance3D.new()
		var surface:=SurfaceTool.new()
		surface.begin(Mesh.PRIMITIVE_TRIANGLES)
		for column in 12:
			for row in 9:
				for corner:Vector2 in [Vector2(0,0),Vector2(0,1),Vector2(1,1),Vector2(0,0),Vector2(1,1),Vector2(1,0)]:
					var u:float=(column+corner.x)/12.
					var v:float=(row+corner.y)/9.
					var drape:=sin(u*PI)
					var height:=lerpf(5.18-.32*drape,2.93-.71*drape,v)
					height-=.24*sin(v*PI)*(.2+.8*drape)
					surface.set_uv(Vector2(u,v))
					surface.add_vertex(Vector3((u-.5)*5.05,height,2.84-4.72*v))
		surface.generate_normals()
		cloth.mesh=surface.commit()
		var cover:=ShaderMaterial.new()
		cover.shader=preload("res://net_quay_linen.gdshader")
		cover.set_shader_parameter("phase",i*1.73)
		cloth.material_override=cover
		textile.add_child(cloth)
		cloth.position.x=-3.1+5.16*i
		cloth.visibility_range_end=220.
	var work:=preload("res://quay_nethauler.gd").new()
	work.name="NetMenders"
	port.add_child(work)
	work.global_transform=rack.global_transform
	var drum:=art.group(work,Vector3(-3.18,.93,.95))
	for x in [-1.35,1.35]:
		art.beam(rack,Vector3(-3.18+x,0,.47),Vector3(-3.18+x,1.04,.95),.105,"#776047")
		art.beam(rack,Vector3(-3.18+x,0,1.46),Vector3(-3.18+x,1.04,.95),.105,"#776047")
		var drum_ring:=art.ring(drum,Vector3(x,0,0),.67,.080,"#806248")
		drum_ring.rotation.z=PI*.5
		for j in 6:
			var angle:=TAU*j/6.
			art.beam(drum,Vector3(x,0,0),Vector3(x,cos(angle)*.67,sin(angle)*.67),.067,"#9b825b")
		var boss:=art.cyl(drum,Vector3(x,0,0),.151,.151,.22,"#6b5a49",10)
		boss.rotation.z=PI*.5
	for j in 11:
		var coil:=art.cyl(drum,Vector3(-1.17+j*.233,0,0),.45+.055*sin(j*.73),.45,.235,"#7f8a71",14)
		coil.rotation.z=PI*.5
	# An open diamond net hangs over the outside rail. One mesh carries the
	# sag so that light passes between the cords, including from the water side.
	var mesh:=SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in 8:
		for col in 21:
			var p:=net_knot(col,row)
			if col<20:cord(mesh,p,net_knot(col+1,row+1))
			if col>0:cord(mesh,p,net_knot(col-1,row+1))
	mesh.generate_normals()
	var net:=MeshInstance3D.new()
	net.mesh=mesh.commit()
	net.material_override=art.material("#607469")
	work.add_child(net)
	for i in 11:
		var at:=net_knot(i*2,0)
		art.ball(rack,at,Vector3(.21,.14,.14),"#be9365",true)
	# A tender tied under the working gate puts an object of familiar scale at the waterline.
	var tender:=art.group(port,Vector3(-43.,-.67,28.55))
	tender.rotation.y=-.26
	tender.scale=Vector3(.76,.83,.77)
	preload("res://ferry_hull.gd").hull(tender)
	for x in [-1.86,.4,2.17]:art.box(tender,Vector3(x,.40,0),Vector3(.34,.13,1.86),"#a18a64")
	art.beam(street,Vector3(-44.,.52,25.7),Vector3(-45.75,-.32,27.77),.028,"#88755a")

	work.rig(drum,tender,net)

func net_knot(col:int,row:int)->Vector3:
	var u:=col/20.
	var v:=row/8.
	var sag:=sin(u*PI)
	return Vector3(-.53+u*5.1,2.74-.34*sag-v*(1.59-.21*sag),2.66+.24*sag+.13*sin(u*6.+v*3.)*v)

func cord(st:SurfaceTool,a:Vector3,b:Vector3)->void:
	var across:=(b-a).cross(Vector3.BACK).normalized()*.018
	for v:Vector3 in [a-across,b+across,b-across,a-across,a+across,b+across]:st.add_vertex(v)
