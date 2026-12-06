extends RefCounted

var a:=preload("res://workshop.gd").new()
func dress(actor:Node3D,sailor:=false)->void:
	for n:MeshInstance3D in actor.find_children("*","MeshInstance3D",true,false):
		var key:=String(n.name).trim_prefix("body_").trim_prefix("head_")
		if key in ["B95747","BC5849","E7D8B9"]:n.hide()
		if key=="267A73":n.material_override=preload("res://work_cloth.gd").linen("#355b67" if sailor else "#455e79")
		if key=="21454C":n.material_override=a.material("#48545b")
	var hair:=a.ball(actor,Vector3(0,1.69,-.055),Vector3(.79,.48,.65),"#56443c");hair.rotation.x=.16
	for side in [-1.,1.]:
		var lock:=a.ball(actor,Vector3(side*.32,1.57,.055),Vector3(.16,.30,.19),"#554139");lock.rotation.z=side*.13
	if sailor:
		var cap:=a.group(actor,Vector3(0,1.727,0))
		preload("res://pilot_workwear.gd").dress(actor,cap)
		return
	else:
		for colour in ["E4A647","674636"]:
			var remnant:=actor.find_child("head_"+colour,true,false) as Node3D
			if remnant:remnant.hide()
		var scarf:=a.group(actor,Vector3(-.008,1.785,-.035))
		scarf.scale=Vector3(.97,1.03,1.065);scarf.rotation.z=-.12
		sailcloth_triangle(scarf)
		kerchief_ties(scarf)
		var braid:=a.group(actor,Vector3(.25,1.49,-.245))
		for i in 7:
			var arc:=PI*.74*i
			var strand:=a.ball(braid,Vector3(.047*sin(arc),-.066*i,-.038*cos(arc)),Vector3(.145-i*.006,.17,.137),"#5a4234" if i%2 else "#78513c")
			strand.rotation.z=.52*sin(arc+.55)
		a.ring(braid,Vector3(0,-.421,0),.053,.017,"#c59a63")
		seafarer_shawl(actor)
		shore_skirt(actor)
		actor.scale*=.94
		return

static var sailcloth_swatches:Dictionary={}
func sailcloth(dye:String,hem:String,line:float,width:float)->Material:
	if not sailcloth_swatches.has(dye):
		var fabric:=ShaderMaterial.new()
		fabric.shader=preload("res://bell_sailcloth.gdshader")
		fabric.set_shader_parameter("flax",preload("res://art/kiln_linen.png"))
		fabric.set_shader_parameter("dye",Color(dye))
		fabric.set_shader_parameter("hem",Color(hem))
		fabric.set_shader_parameter("hem_height",line)
		fabric.set_shader_parameter("hem_width",width)
		sailcloth_swatches[dye]=fabric
	return sailcloth_swatches[dye]

static var kerchief_mesh:ArrayMesh
func sailcloth_triangle(scarf:Node3D)->void:
	if not kerchief_mesh:
		var cloth:=SurfaceTool.new()
		cloth.begin(Mesh.PRIMITIVE_TRIANGLES)
		for row in 11:
			for col in 44:
				for step:Vector2i in [Vector2i(0,0),Vector2i(1,1),Vector2i(1,0),Vector2i(0,0),Vector2i(0,1),Vector2i(1,1)]:
					var angle:=TAU*float(col+step.x)/44.
					var v:=float(row+step.y)/11.
					var front:=cos(angle)
					var tail:=pow(maxf(0.,-front),3.5)
					var edge:=-.082-.038*maxf(0.,-front)-.31*tail+.047*sin(angle)
					var radius:=cos(v*PI*.5)
					var pleat:=(.018*cos(6.*angle+.7*v)+.009*cos(11.*angle-1.4*v))*sin(v*PI)
					var x:=(.418*radius+pleat)*sin(angle)-.038*v*v
					var z:=(.343*radius+pleat)*front-.082*tail*(1.-v)-.060*v
					var y:=lerpf(edge,.190,sin(v*PI*.5))
					cloth.set_uv(Vector2(float(col+step.x)/44.,v))
					cloth.set_normal(Vector3(sin(angle)*radius,sin(v*PI*.5),front*radius).normalized())
					cloth.add_vertex(Vector3(x,y,z))
		cloth.generate_tangents()
		kerchief_mesh=cloth.commit()
	var hood:=MeshInstance3D.new()
	hood.mesh=kerchief_mesh
	hood.material_override=sailcloth("#ae5c3b","#d4a474",.072,.014)
	scarf.add_child(hood)

func kerchief_ties(scarf:Node3D)->void:
	var material:=sailcloth("#ac5e40","#c99467",.110,.013)
	var knot:=a.ball(scarf,Vector3(-.326,-.103,-.177),Vector3(.149,.134,.125),"#aa583e")
	knot.rotation.z=.50;knot.material_override=material
	var ribbons:=SurfaceTool.new()
	ribbons.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side:float in [-1.,1.]:
		for step in 10:
			for uv:Vector2 in [Vector2(0,0),Vector2(1,1),Vector2(1,0),Vector2(0,0),Vector2(0,1),Vector2(1,1)]:
				var t:=float(step+uv.y)/10.
				var center:=Vector3(-.326-.08*sin(t*PI*.65)+side*.086*t,-.105-t*(.38+side*.086),-.18-.245*t-.059*sin(t*PI))
				var width:=(.054+.024*sin(t*PI))*(1.-smoothstep(.76,1.,t)*.88)
				var edge:=Vector3(.32,.02-.20*t,-.94)*(uv.x*2.-1.)*width
				ribbons.set_uv(Vector2(uv.x,1.-t));ribbons.set_normal(Vector3(-.70,.15,-.67));ribbons.add_vertex(center+edge)
	var piece:=MeshInstance3D.new()
	ribbons.generate_tangents()
	piece.name="KerchiefRibbons"
	piece.mesh=ribbons.commit();piece.material_override=material
	scarf.add_child(piece)

func rig_daughter(pose)->void:
	var head:Node3D=pose.head
	var skin:=head.get_node("head_E5AD80") as MeshInstance3D
	preload("res://inn_potter_portrait.gd").new().refine_face(skin)
	var complexion:=ShaderMaterial.new()
	complexion.shader=preload("res://inn_potter_skin.gdshader")
	complexion.set_shader_parameter("pigment",Color("#dfa684"));complexion.set_shader_parameter("face",true)
	complexion.set_shader_parameter("profile",-1.)
	skin.material_override=complexion
	head.get_node("head_D99473").hide()
	var nose:=head.get_node("head_DB9770") as Node3D
	nose.hide()
	head.scale*=Vector3(1.105,1.235,1.105)
	pose.surface_eyes=preload("res://inn_potter_eyes.gd").new()
	pose.surface_eyes.fit(head)
	pose.lids.hide();pose.brow_l.hide();pose.brow_r.hide()

static var shawl_mesh:ArrayMesh
func seafarer_shawl(actor:Node3D)->void:
	if not shawl_mesh:
		var cloth:=SurfaceTool.new()
		cloth.begin(Mesh.PRIMITIVE_TRIANGLES)
		for row in 6:
			for step in 32:
				for corner:Vector2i in [Vector2i(0,0),Vector2i(1,0),Vector2i(1,1),Vector2i(0,0),Vector2i(1,1),Vector2i(0,1)]:
					var u:float=(step+corner.x)/32.
					var v:float=(row+corner.y)/6.
					var angle:=u*TAU
					var front:=maxf(0.,cos(angle))
					var side:=absf(sin(angle))
					var fold:=.024*sin(5.*angle+.38*v)*v
					var width:=lerpf(.164,.435,pow(v,.75))+fold
					var depth:=lerpf(.141,.298,pow(v,.68))+front*.047+fold
					var y:=1.355-v*(.21+.236*pow(front,5.)+.158*pow(1.-front,4.)*(1.-side)+.095*maxf(0.,-sin(angle)))
					cloth.set_normal(Vector3(sin(angle),.48-.20*v,cos(angle)).normalized())
					cloth.set_uv(Vector2(u,1.-v))
					cloth.add_vertex(Vector3(width*sin(angle),y-.026*sin(angle*2.2)*v,depth*cos(angle)))
		cloth.generate_tangents()
		shawl_mesh=cloth.commit()
	var shawl:=MeshInstance3D.new()
	shawl.name="ShoreShawl"
	shawl.mesh=shawl_mesh;shawl.material_override=sailcloth("#517b79","#d1bc87",.119,.021)
	actor.add_child(shawl)
	var brooch:=a.cyl(actor,Vector3(.115,1.205,.267),.061,.061,.031,"#c9a365",24)
	brooch.rotation.x=PI*.45

static var skirt_mesh:ArrayMesh
func shore_skirt(actor:Node3D)->void:
	for pigment in ["81533A","A76C47","C29564","E4A647","E7D8B9"]:
		var carrier:=actor.find_child("body_"+pigment,true,false) as MeshInstance3D
		if carrier:carrier.hide()
	if not skirt_mesh:
		var cloth:=SurfaceTool.new()
		cloth.begin(Mesh.PRIMITIVE_TRIANGLES)
		for row in 9:
			for col in 40:
				for step:Vector2i in [Vector2i(0,0),Vector2i(1,0),Vector2i(1,1),Vector2i(0,0),Vector2i(1,1),Vector2i(0,1)]:
					var u:=float(col+step.x)/40.
					var v:=float(row+step.y)/9.
					var angle:=TAU*u
					var drape:=sin(angle*8.+.48*v)*(.007+.016*v)
					var hem:=.029*cos(3.*angle-.6)+.055*maxf(0.,sin(angle))
					var x:=(lerpf(.304,.389,v)+drape)*sin(angle)
					var z:=(lerpf(.222,.300,v)+drape)*cos(angle)
					cloth.set_normal(Vector3(sin(angle),.13,cos(angle)).normalized())
					cloth.set_uv(Vector2(u,1.-v))
					cloth.add_vertex(Vector3(x,.791-.484*v+hem*v*v,z))
		cloth.generate_tangents()
		skirt_mesh=cloth.commit()
	var skirt:=MeshInstance3D.new()
	skirt.mesh=skirt_mesh
	skirt.material_override=sailcloth("#375568","#ae9b70",.085,.009)
	actor.add_child(skirt)

func make_letter(parent:Node3D)->Node3D:
	var note:=a.group(parent)
	a.box(note,Vector3.ZERO,Vector3(.48,.32,.026),"#ead8ad")
	for dx in [-1.,1.]:a.beam(note,Vector3(dx*.225,.139,.021),Vector3(0,-.015,.021),.009,"#b99a72")
	a.cyl(note,Vector3(0,-.016,.033),.053,.053,.026,"#ad5443").rotation.x=PI/2
	return note

