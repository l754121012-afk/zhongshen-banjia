extends RefCounted

const Art=preload("res://workshop.gd")
var art:=Art.new()
var silver:=ShaderMaterial.new()

func dress(actor:Node3D,pose)->void:
	var head:Node3D=pose.head
	for shade in ["B95747","BC5849","E4A647","E7D8B9","674636","D99473"]:
		head.get_node("head_"+shade).hide()
	var skin:=head.get_node("head_E5AD80") as MeshInstance3D
	preload("res://inn_potter_portrait.gd").new().refine_face(skin)
	var complexion:=ShaderMaterial.new()
	complexion.shader=preload("res://inn_potter_skin.gdshader")
	complexion.set_shader_parameter("pigment",Color("#cc9975"))
	complexion.set_shader_parameter("face",true)
	complexion.set_shader_parameter("profile",1.)
	skin.material_override=complexion
	pose.surface_eyes=preload("res://inn_potter_eyes.gd").new()
	pose.surface_eyes.fit(head)
	pose.lids.hide()
	pose.brow_l.hide()
	pose.brow_r.hide()
	silver.shader=preload("res://bell_founder_workwear.gdshader")
	silver.set_shader_parameter("fibre",preload("res://art/kiln_linen.png"))
	silver.set_shader_parameter("hair",true)
	sculpt(head,true)
	sculpt(head,false)
	moustache(head)
	var scarf:=Node3D.new()
	head.add_child(scarf)
	scarf.position=Vector3(-.008,.493,-.005)
	scarf.scale=Vector3(1.025,.78,1.06)
	scarf.rotation.z=.06
	preload("res://inn_kerchief.gd").new().sew(scarf)
	var binding:=scarf.get_child(0) as MeshInstance3D
	var blue:=binding.material_override as ShaderMaterial
	blue.set_shader_parameter("dye_dark",Vector3(.028,.062,.081))
	blue.set_shader_parameter("dye_light",Vector3(.11,.19,.20))
	var nose:=head.get_node("head_DB9770") as Node3D
	nose.hide()
	var uniform:=preload("res://work_cloth.gd").linen("#516d78")
	for panel:MeshInstance3D in actor.find_children("body_267A73","MeshInstance3D",true,false):
		panel.material_override=uniform
	for pigment in ["A76C47","C29564","E7D8B9"]:
		var remnant:=actor.find_child("body_"+pigment,true,false) as MeshInstance3D
		if remnant:remnant.hide()
	var apron:=SurfaceTool.new()
	apron.begin(Mesh.PRIMITIVE_TRIANGLES)
	for row in 7:
		for col in 11:
			var v:=row/6.
			var u:=col/10.
			var half_width:=lerpf(.158,.345,smoothstep(.12,.65,v))
			var x:=(u*2.-1.)*half_width
			var z:=.244+.023*cos(x*5.)-.124*pow(absf(u*2.-1.),2.)+.013*sin(v*PI)+.012*sin(u*17.+.8*v)*v
			apron.set_uv(Vector2(u,v))
			apron.set_normal(Vector3(x*1.7,-.06,1.).normalized())
			apron.add_vertex(Vector3(x,1.20-.74*v+(.045*sin(u*5.3)+.037*pow(absf(2.*u-1.),3.))*v*v,z))
	for row in 6:
		for col in 10:
			var a:=row*11+col
			for id:int in [a,a+1,a+11,a+11,a+1,a+12]:apron.add_index(id)
	var hide:=ShaderMaterial.new()
	hide.shader=silver.shader
	hide.set_shader_parameter("fibre",preload("res://art/kiln_linen.png"))
	attach(actor,apron,hide)
	for side:float in [-1.,1.]:
		var strap:=SurfaceTool.new()
		strap.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		var path:Array[Vector3]=[
			Vector3(.130,1.161,.260),Vector3(.158,1.190,.191),
			Vector3(.172,1.217,.136),Vector3(.183,1.236,.070),
			Vector3(.184,1.241,.001),Vector3(.186,1.228,-.092),
			Vector3(.195,1.197,-.155),Vector3(.222,1.121,-.193),
			Vector3(.240,.984,-.185),Vector3(.257,.776,-.133)]
		for row in path.size():
			var c:=path[row]
			for edge:float in [-1.,1.]:
				strap.set_uv(Vector2((edge+1.)*.5,float(row)/(path.size()-1)))
				strap.set_normal(Vector3(side*.35,maxf(0.,1.-absf(c.z)*5.),c.z*4.).normalized())
				strap.add_vertex(Vector3(side*(c.x+edge*.020),c.y,c.z))
		attach(actor,strap,hide)
		art.ball(actor,Vector3(side*.13,1.16,.260),Vector3(.029,.031,.015),"#ba985c",true)
func attach(parent:Node3D,builder:SurfaceTool,material:Material)->void:
	var part:=MeshInstance3D.new()
	part.mesh=builder.commit()
	part.material_override=material
	parent.add_child(part)

func moustache(head:Node3D)->void:
	var whiskers:=SurfaceTool.new()
	whiskers.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side:float in [-1.,1.]:
		for row in 5:
			for col in 20:
				for step:Vector2i in [Vector2i(0,0),Vector2i(1,0),Vector2i(1,1),Vector2i(0,0),Vector2i(1,1),Vector2i(0,1)]:
					var t:=float(col+step.x)/20.
					var v:=float(row+step.y)/5.
					var x:=side*(.005+.155*t)
					var y:=.156+.014*sin(t*PI)-.030*t+(v-.5)*(.032+.019*sin(t*PI))*(1.-t)
					var z:=.02+.335*sqrt(maxf(.001,1.-pow(x/.38,2.)-pow((y-.25)/.34,2.)))+.013+.009*sin(v*PI)
					whiskers.set_uv(Vector2(t,v));whiskers.set_color(Color(.77,.67,.60))
					whiskers.set_normal(Vector3(x*2.4,.12,1.).normalized())
					whiskers.add_vertex(Vector3(x,y,z))
	attach(head,whiskers,silver)

func sculpt(head:Node3D,cap:bool)->void:
	var mesh:=SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	const ROWS:=13
	const SLICES:=68
	for row in ROWS+1:
		for col in SLICES+1:
			var u:=col/float(SLICES)
			var v:=row/float(ROWS)
			var az:=u*TAU-PI if cap else (u-.5)*1.36
			var face:=maxf(0.,cos(az))
			var ridge:=.0015*cos(az*23.+v*7.)+.0009*cos(az*39.-v*4.)
			var x:float
			var y:float
			var z:float
			if cap:
				var hairline:=lerpf(.16,.455,pow(face,1.36))+.015*sin(az*5.)*face
				y=lerpf(hairline,.618,sin(v*PI*.5))
				var spread:=sqrt(maxf(.0001,1.-pow((y-.259)/.361,2.)))
				x=(.394*spread+ridge*(1.-v))*sin(az)
				z=.014+(.346*spread+ridge*(1.-v))*cos(az)
			else:
				# The beard follows the cheek and opens below the speaking mouth.
				var top:=.066+.126*pow(1.-face,1.6)-.068*pow(face,8.)+.010*sin(az*13.)+.005*cos(az*29.)
				var span:=1.-smoothstep(.33,.68,absf(az))
				var lower:=lerpf(top-.001,-.116+.083*(1.-face),span)
				y=lerpf(lower,top,v)
				var scale_x:=sqrt(maxf(.027,1.-pow((y-.242)/.370,2.)))
				x=(.388*scale_x+.008+ridge)*sin(az)
				z=.023+(.349*scale_x+.013+ridge)*cos(az)
			mesh.set_uv(Vector2(u,v))
			mesh.set_color(Color(.36+.43*pow(absf(sin(az)),2.),.6,.49))
			mesh.set_normal(Vector3(x*2.4,(y-.25)*2.85,(z-.02)*2.7).normalized())
			mesh.add_vertex(Vector3(x,y,z))
	for row in ROWS:
		for col in SLICES:
			var a:=row*(SLICES+1)+col
			for id:int in [a,a+SLICES+1,a+1,a+1,a+SLICES+1,a+SLICES+2]:mesh.add_index(id)
	attach(head,mesh,silver)
