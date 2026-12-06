extends RefCounted

var a:=preload("res://workshop.gd").new()
static var bread_skin:=ShaderMaterial.new()
const LIFT_EYE:=Vector3(0,.94,0)

func loaf(p:Node3D,v:Vector3)->Node3D:
	var n:=a.group(p,v)
	if bread_skin.shader==null:
		bread_skin.shader=preload("res://zephyr_bread.gdshader")
		bread_skin.set_shader_parameter("crumb",preload("res://art/lodge_gravel.jpg"))
	var crust:=a.ball(n,Vector3(0,.134,0),Vector3(.76,.34,.44),"#bb8750")
	crust.material_override=bread_skin
	return n
func reed(st:SurfaceTool,points:PackedVector3Array,width:float,color:Color)->void:
	for i in points.size()-1:
		var along:=(points[i+1]-points[i]).normalized()
		var toward:=Vector3(points[i].x,.05,points[i].z).normalized()
		var across:=along.cross(toward).normalized()
		for uv:Vector2i in [Vector2i(0,0),Vector2i(1,1),Vector2i(1,0),Vector2i(0,0),Vector2i(0,1),Vector2i(1,1)]:
			st.set_normal(toward)
			st.set_color(color)
			st.add_vertex(points[i+uv.x]+across*(uv.y-.5)*width)

func weave(basket:Node3D)->void:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for r in 9:
		var h:=r/8.
		var points:=PackedVector3Array()
		for j in 81:
			var ph:=TAU*j/80.
			var rad:=lerpf(.245,.369,h)+.009*cos(ph*16.+r*PI)
			points.append(Vector3(cos(ph)*rad*1.14,-.17+h*.32,sin(ph)*rad*.82))
		reed(st,points,.035,Color(["#936e46","#c59b64","#a98353"][r%3]))
	for j in 32:
		var ph:=TAU*j/32.
		var points:=PackedVector3Array()
		for k in 17:
			var u:=k/16.
			var rad:=lerpf(.243,.373,u)+.009*cos(k*.5*PI+j*PI)
			points.append(Vector3(cos(ph)*rad*1.14,-.17+u*.34,sin(ph)*rad*.82))
		reed(st,points,.022,Color("#a38656"))
	var woven:=MeshInstance3D.new();woven.mesh=st.commit()
	var dye:=StandardMaterial3D.new();dye.vertex_color_use_as_albedo=true;dye.vertex_color_is_srgb=true;dye.cull_mode=BaseMaterial3D.CULL_DISABLED;dye.roughness=.92
	woven.material_override=dye;basket.add_child(woven)
	a.cyl(basket,Vector3.DOWN*.17,.24,.24,.035,"#93734f",24).scale=Vector3(1.14,1,.82)
	a.ring(basket,Vector3.UP*.164,.37,.025,"#b18e5e").scale=Vector3(1.14,1,.82)
	for side:float in [-1.,1.]:
		var last:=Vector3.ZERO
		for i in 13:
			var ph:=PI*i/12.
			var next:=Vector3(side*(.37+.027*sin(ph)),.135+.145*sin(ph),cos(ph)*.166)
			if i>0:a.beam(basket,last,next,.024,"#ac895b")
			last=next

	# The inward-folded hem leaves the open wicker and the crust visible.
	for side:float in [-1.,1.]:
		var badge:=a.group(basket,Vector3(0,.055,side*.272))
		if side<0:badge.rotation.y=PI
		var tab:=a.box(badge,Vector3.ZERO,Vector3(.235,.177,.018),"#537a6c")
		tab.material_override=preload("res://work_cloth.gd").linen("#54776d")
		for i in 3:
			var leaf:=a.ball(badge,Vector3(.052*(i-1),.002,.014),Vector3(.025,.113-.017*abs(i-1),.014),"#e5c48a")
			leaf.rotation.z=-(i-1)*.36

func ferry_load(root:Node3D)->void:
	var shell:=a.group(root,Vector3.UP*.23)
	shell.scale=Vector3(1.35,1.25,1.57)
	weave(shell)
	for i in 4:
		var bread:=loaf(root,Vector3((i%2-.5)*.37,.306+.025*(i%2),(floori(i/2.)-.5)*.322))
		bread.scale=Vector3(.62,.82,.70)
		bread.rotation.y=.95+(i%2)*.19
	# Four legs throw their load around the underside of the hamper.
	# Lashed eyes at the rim protect the soft cane when it is lifted.
	var cord:=ShaderMaterial.new()
	cord.shader=preload("res://port_crane_hemp.gdshader")
	for side:float in [-1.,1.]:
		for end:float in [-1.,1.]:
			var under:=Vector3(side*.28,.026,end*.205)
			var rim:=Vector3(side*.42,.43,end*.30)
			for span in [[Vector3(0,.017,end*.205),under],[under,rim],[rim,Vector3(side*.038,.834,end*.018)]]:
				a.beam(root,span[0],span[1],.021,"#ab875c").material_override=cord
	for i in 3:
		a.ring(root,Vector3.UP*(.805+i*.023),.054,.020,"#bc9b71").material_override=cord
	var eye:=a.ring(root,LIFT_EYE,.099,.025,"#be9e6b")
	eye.rotation.x=PI*.5
	eye.material_override=cord
	var marker:=Marker3D.new()
	marker.name="LiftEye"
	root.add_child(marker)
	marker.position=LIFT_EYE
