extends RefCounted

const MARBLE="#879392"
var stone:=SurfaceTool.new()
var rock_count:=0

func build(parent:Node3D,art)->void:
	stone.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Broken limestone spurs, each with a long and a short slope. The ruins
	# occupy broad shelves left on the original offshore islands.
	for i in 27:
		var angle:=i*TAU/27.
		var at:=Vector3(cos(angle),0,sin(angle))*(66.+i%5*2.9)
		var h:=8.3+i%7*3.3+sin(i*1.72)*3.
		var ruin:=i%3==1
		var peak:=h*.42-2.8 if ruin else maxf(1.6,h*.46-2.2)
		range_mesh(at,angle+PI*.5+.33*sin(i*2.1),Vector2(10.+5.*(i%4)/3.,6.6+2.*(i%3)),peak,i,ruin,false)
		if ruin:
			var c:Node3D=art.group(parent,at+Vector3.UP*(peak-.22))
			for j in 4:art.cyl(c,Vector3(j*1.5,1.6,0),.31,.23,3.2,MARBLE,8)
			art.box(c,Vector3(2.25,3.35,0),Vector3(6,.42,1.0),MARBLE)
	# Distinct massifs leave open sea between capes. None are attached to the camera.
	for spec:Vector4 in [Vector4(-108,-61,.87,17),Vector4(-28,-128,-.15,14),Vector4(79,-105,-.7,18),Vector4(124,15,1.36,16),Vector4(72,101,.44,12),Vector4(-61,115,-.18,15),Vector4(-124,35,1.9,11)]:
		range_mesh(Vector3(spec.x,0,spec.y),spec.z,Vector2(39.,15.),spec.w,39+rock_count,false,true)
	var massif:=MeshInstance3D.new()
	massif.name="MoonlitHeadlands"
	massif.mesh=stone.commit()
	var rock:=StandardMaterial3D.new()
	rock.vertex_color_use_as_albedo=true;rock.vertex_color_is_srgb=true
	rock.roughness=.98
	massif.material_override=rock
	massif.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(massif)

func range_mesh(at:Vector3,angle:float,span:Vector2,h:float,seed_value:int,shelf:bool,far_bank:bool)->void:
	var path:=PackedVector3Array()
	var columns:=17
	var rows:=9
	for j in rows:
		var v:=j/float(rows-1)*2.-1.
		for i in columns:
			var u:=i/float(columns-1)*2.-1.
			var s:=float(seed_value)
			var keel:=.23*sin(3.*u+.63*s)+.10*cos(7.*u+s)
			var edge:=maxf(0.,1.-pow(absf(u),2.1))
			var across:=maxf(0.,1.-absf(v-keel)/(1.-signf(v-keel)*keel))
			var crest:=.66+.18*sin(4.7*u+s)+.11*sin(11.*u+.29*s)+.055*cos(18.*u+s)
			var height:float=h*pow(edge,.75)*pow(across,.76)*crest
			var vx:=u*span.x+.095*span.x*v*sin(u*4.2+s)
			var vz:=v*span.y*(.75+.25*edge)+.12*span.y*sin(u*5.+s)
			var point:=Vector3(vx,0,vz).rotated(Vector3.UP,angle)
			if shelf:
				var shelf_dist:=Vector2((point.x-2.1)/5.1,point.z/2.65).length()
				height=lerpf(h,height,smoothstep(.72,1.62,shelf_dist))
			point.y=lerpf(-2.8,height,smoothstep(0.,.25,minf(1.-absf(u),1.-absf(v))))
			path.append(at+point)
	var tint:=Color("#708198") if far_bank else Color("#586778").lerp(Color("#6a687c"),(seed_value%4)/5.)
	for j in rows-1:
		for i in columns-1:
			var a:=j*columns+i
			face(path[a],path[a+1],path[a+columns],tint)
			face(path[a+1],path[a+columns+1],path[a+columns],tint)
	# Join the submerged perimeter to a common underside, closing each solid.
	var foot:=Vector3(at.x,-4.2,at.z)
	for i in columns-1:
		face(foot,path[i+1],path[i],tint)
		var index:=(rows-1)*columns+i
		face(foot,path[index],path[index+1],tint)
	for j in rows-1:
		var index:=j*columns
		face(foot,path[index],path[index+columns],tint)
		index+=columns-1
		face(foot,path[index+columns],path[index],tint)
	rock_count+=1

func face(a:Vector3,b:Vector3,c:Vector3,tint:Color)->void:
	var normal:=(c-a).cross(b-a).normalized()
	for p:Vector3 in [a,b,c]:
		stone.set_normal(normal);stone.set_color(tint);stone.add_vertex(p)
