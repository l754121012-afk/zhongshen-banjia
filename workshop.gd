extends RefCounted

# All gameplay props use the same toy-scale palette and matte surface finish.
const TEAL := "#176862"
const DARK := "#163e48"
const MINT := "#68b9a8"
const RED := "#d95e43"
const SAND := "#f5d49b"
const CREAM := "#fff0ca"
const GOLD := "#efa747"
const WOOD := "#885842"
const COBALT := "#455d93"
var mats := {}
var meshes := {}
var rng := RandomNumberGenerator.new()

func material(col: String) -> StandardMaterial3D:
	if not mats.has(col):
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(col)
		m.roughness = 0.84
		mats[col] = m
	return mats[col]

func group(parent: Node3D, pos := Vector3.ZERO) -> Node3D:
	var n := Node3D.new()
	costume_parent(parent,pos).add_child(n)
	n.position = pos
	return n

func shape(parent: Node3D, mesh: Mesh, pos: Vector3, col: String) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = material(col)
	costume_parent(parent,pos).add_child(n)
	n.position = pos
	return n

func box(p: Node3D, pos: Vector3, size: Vector3, col: String) -> MeshInstance3D:
	if not meshes.has("box"):
		meshes.box = BoxMesh.new()
	var n := shape(p, meshes.box, pos, col)
	n.scale = size
	return n

func ball(p: Node3D, pos: Vector3, size: Vector3, col: String, faceted := false) -> MeshInstance3D:
	var key := "facet" if faceted else "ball"
	if not meshes.has(key):
		var mesh := SphereMesh.new()
		mesh.radial_segments = 9 if faceted else 20
		mesh.rings = 4 if faceted else 10
		meshes[key] = mesh
	var n := shape(p, meshes[key], pos, col)
	n.scale = size
	return n

func cyl(p: Node3D, pos: Vector3, bottom: float, top: float, height: float, col: String, sides := 16) -> MeshInstance3D:
	var key := str([bottom,top,height,sides])
	if not meshes.has(key):
		var mesh := CylinderMesh.new()
		mesh.bottom_radius = bottom
		mesh.top_radius = top
		mesh.height = height
		mesh.radial_segments = sides
		meshes[key] = mesh
	return shape(p, meshes[key], pos, col)

func beam(p: Node3D, a: Vector3, b: Vector3, radius: float, col: String) -> MeshInstance3D:
	var n := cyl(p, (a+b)*0.5, radius, radius, a.distance_to(b), col, 10)
	n.quaternion = Quaternion(Vector3.UP, (b-a).normalized())
	return n

func ring(p: Node3D, pos: Vector3, radius: float, tube: float, col: String) -> MeshInstance3D:
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius-tube
	mesh.outer_radius = radius+tube
	mesh.rings = 32
	mesh.ring_segments = 6
	return shape(p, mesh, pos, col)

func tile_roof(p: Node3D, center: Vector3, width: float, depth: float, finish: Material = null) -> void:
	for direction in [-1,1]:
		var roof := box(p, center+Vector3(0,0,direction*depth*0.25),Vector3(width,0.15,depth*0.54),RED)
		roof.rotation.x = direction*0.31
		if finish: roof.material_override = finish
		var count := ceili(width/0.55)
		for i in count:
			var x := -width*0.5+(i+0.5)*width/count
			beam(p,center+Vector3(x,depth*0.08,0),center+Vector3(x,-depth*0.08,direction*depth*0.51),0.065,"#ec8058")

static var window_glass:ShaderMaterial

func window(p: Node3D, pos: Vector3, width: float, height: float) -> void:
	box(p,pos,Vector3(width+0.2,height+0.22,0.13),CREAM)
	if not window_glass:
		window_glass=ShaderMaterial.new();window_glass.shader=preload("res://salt_glass.gdshader")
		window_glass.set_shader_parameter("grain",preload("res://art/limestone_scan.jpg"))
	box(p,pos+Vector3(0,0,0.09),Vector3(width,height,0.1),DARK).material_override=window_glass
	box(p,pos+Vector3(0,0,0.16),Vector3(0.07,height,0.05),SAND)
	box(p,pos+Vector3(0,0.09,0.16),Vector3(width,0.065,0.05),SAND)
	box(p,pos+Vector3(0,-height*0.54,0.11),Vector3(width+0.32,0.14,0.32),SAND)

func jar(p: Node3D, pos: Vector3, s: float, col: String) -> Node3D:
	var n := group(p,pos)
	n.scale = Vector3.ONE*s
	ball(n,Vector3(0,0.51,0),Vector3(0.86,1.02,0.86),col)
	cyl(n,Vector3(0,0.98,0),0.21,0.25,0.25,col)
	ring(n,Vector3(0,1.12,0),0.25,0.045,SAND)
	for d in [-1,1]:
		var handle := ring(n,Vector3(d*0.32,0.77,0),0.14,0.045,col)
		handle.rotation.x = PI/2
	return n

func cypress(p: Node3D, pos: Vector3, s: float) -> void:
	var tree:=MeshInstance3D.new()
	var seed_index:=roundi(pos.x*13.+pos.z*17.+s*11.)
	tree.mesh=preload("res://mediterranean_canopy.gd").cypress_mesh(seed_index)
	tree.position=pos+Vector3.UP*s*1.50
	tree.scale=Vector3(1.04,3.,1.04)*s
	tree.rotation.y=seed_index*.71
	p.add_child(tree)

func column(p: Node3D, pos: Vector3, h: float) -> void:
	box(p,pos+Vector3.UP*0.13,Vector3(0.85,0.26,0.85),SAND)
	cyl(p,pos+Vector3.UP*h*0.5,0.32,0.27,h,CREAM,12)
	cyl(p,pos+Vector3.UP*(h-0.19),0.35,0.4,0.18,SAND)
	box(p,pos+Vector3.UP*h,Vector3(0.78,0.2,0.78),CREAM)

func crate(p: Node3D, pos: Vector3, s: float) -> Node3D:
	var n := group(p,pos)
	n.scale = Vector3.ONE*s
	var planks:=preload("res://dock_joinery.gd").wood("#bd9b73")
	box(n,Vector3(0,0.43,0),Vector3(0.88,0.86,0.86),"#c68f56").material_override=planks
	for x in [-0.35,0.35]:
		box(n,Vector3(x,0.44,0.44),Vector3(0.11,0.88,0.05),WOOD)
	var brace := box(n,Vector3(0,0.46,0.465),Vector3(0.11,1.03,0.055),SAND)
	brace.rotation.z = -0.72
	for z:float in [-.34,.34]:
		box(n,Vector3(0,.865,z),Vector3(.90,.048,.102),"#89725a")
		for side:float in [-1.,1.]:box(n,Vector3(side*.445,.43,z),Vector3(.035,.87,.102),"#806a51")
	return n

func moon(p: Node3D, pos: Vector3, s: float) -> void:
	# Golden crescent ornament with a real gap, visible in silhouette.
	var previous := Vector3.ZERO
	for i in 13:
		var a := lerpf(-1.18,3.84,i/12.0)
		var point := pos+Vector3(cos(a)*s,sin(a)*s,0)
		if i>0:
			beam(p,previous,point,s*(0.05+0.19*sin(PI*(i-0.5)/12.0)),GOLD)
		previous = point

func hero(parent: Node3D, id: String) -> Node3D:
	var scene: PackedScene=load("res://art/"+id+".glb")
	var n: Node3D=scene.instantiate()
	parent.add_child(n)
	return n

func bed(p: Node3D) -> Node3D:
	return hero(p,"moon_couch")

static var sack_canvas:ShaderMaterial

func sack(p: Node3D) -> Node3D:
	var bag:=hero(p,"wind_sack")
	if not sack_canvas:
		sack_canvas=ShaderMaterial.new()
		sack_canvas.shader=preload("res://wind_sack_canvas.gdshader")
		sack_canvas.set_shader_parameter("canvas",preload("res://art/kiln_linen.png"))
	bag.get_node("body_E4A84B").material_override=sack_canvas
	return bag

func courier(p: Node3D, speaking_role:=false) -> Node3D:
	var n:=group(p)
	var body:=hero(n,"courier_acting")
	var head:=body.get_node("Gaze") as Node3D
	# Costume patterns are cut in the original actor coordinates. Keep that
	# coordinate frame under the neck so hats fit the smaller head at any angle.
	var headwear:=Node3D.new()
	headwear.name="HeadwearPattern"
	head.add_child(headwear)
	headwear.position=-head.position
	n.set_meta(&"headwear_pattern",headwear)
	head.scale=Vector3(.442,.445,.458)
	var neck:=body.get_node("body_E5AD80") as Node3D
	neck.scale*=Vector3(.59,1.,.64)
	head.position.y+=.122
	head.get_node("Speech").hide()
	var jacket:=body.get_node("body_267A73") as MeshInstance3D
	if not courier_linen:
		courier_linen=ShaderMaterial.new()
		courier_linen.shader=preload("res://courier_livery.gdshader")
		courier_linen.set_shader_parameter("linen",preload("res://art/kiln_linen.png"))
	jacket.transform=Transform3D.IDENTITY
	jacket.mesh=preload("res://courier_jacket.gd").cut(courier_linen)
	if speaking_role:
		for tint in ["E5AD80","DB9770","D99473"]:
			var part:=body.get_node("Gaze/head_"+tint) as MeshInstance3D
			part.material_override=complexion(tint,part.transform)
	for side in [-1,1]:
		var leg:=group(n,Vector3(side*0.146,0.676,0))
		leg.name="LegL" if side<0 else "LegR"
		var boot:=hero(leg,"courier_boot")
		boot.scale=Vector3(.81,1.38,.85)
		var arm:=group(n,Vector3(side*0.38,1.18,0))
		arm.name="ArmL" if side<0 else "ArmR"
		hero(arm,"courier_arm_l" if side<0 else "courier_arm_r")
	return n

# Headwear coordinates in all original costume patterns share the neck seam.
func costume_parent(parent:Node3D,pos:Vector3)->Node3D:
	if pos.y>=1.305 and parent.has_meta(&"headwear_pattern"):
		return parent.get_meta(&"headwear_pattern") as Node3D
	return parent

static var courier_linen:ShaderMaterial
static var skin_tones:Dictionary={}
static func complexion(tint:String,local_pose:Transform3D)->ShaderMaterial:
	if not skin_tones.has(tint):
		var skin:=ShaderMaterial.new()
		skin.shader=preload("res://courier_complexion.gdshader")
		skin.set_shader_parameter("tint",Color(tint))
		skin.set_shader_parameter("to_head",local_pose)
		skin_tones[tint]=skin
	return skin_tones[tint]

func trolley(p: Node3D) -> Node3D:
	var n:=group(p)
	box(n,Vector3(0,0.29,0),Vector3(1.36,0.19,2.73),TEAL)
	for k in 7:
		box(n,Vector3(0,0.4,-1.15+k*0.38),Vector3(1.34,0.08,0.366),"#b98455")
	for z in [-1.1,1.1]:
		for x in [-0.49,0.49]:
			var wheel:=cyl(n,Vector3(x,0.16,z),0.17,0.17,0.09,DARK)
			wheel.rotation.z=PI/2
	for j in 2:
		var amphora:=hero(n,"wine_urn")
		amphora.name="Amphora"+str(j)
		amphora.position=Vector3(0,0.43,-0.63+j*1.2)
		amphora.scale=Vector3.ONE*(0.83 if j==0 else 0.76)
	for side in [-1,1]:
		beam(n,Vector3(side*0.58,0.36,-1.28),Vector3(side*0.58,0.94,-1.39),0.059,GOLD)
	beam(n,Vector3(-0.58,0.94,-1.39),Vector3(0.58,0.94,-1.39),0.064,WOOD)
	return n

func truck(p: Node3D) -> Node3D:
	var n:=hero(p,"westwind")
	preload("res://westwind_cover.gd").new().mount(n,self)
	for shade in ["C99967","B98151","D0A272"]:
		var board:=n.get_node("body_"+shade) as MeshInstance3D
		var timber:=ShaderMaterial.new()
		timber.shader=preload("res://westwind_deck.gdshader")
		timber.set_shader_parameter("wood",Color("#"+shade))
		timber.set_shader_parameter("timber",preload("res://art/westwind_timber.jpg"))
		timber.set_shader_parameter("part_to_truck",board.transform)
		board.material_override=timber
	for shade in ["267875","469995","BC5849","CD7460"]:
		var panel_part:=n.get_node("body_"+shade) as MeshInstance3D
		var enamel:=ShaderMaterial.new()
		enamel.shader=preload("res://westwind_enamel.gdshader")
		enamel.set_shader_parameter("pigment",Color("#"+shade))
		enamel.set_shader_parameter("roof_panel",shade in ["BC5849","CD7460"])
		enamel.set_shader_parameter("part_to_truck",panel_part.transform)
		panel_part.material_override=enamel
	var pane:=StandardMaterial3D.new()
	pane.albedo_color=Color(.37,.60,.63,.26)
	pane.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	pane.roughness=.17
	pane.metallic_specular=.72
	for shade in ["84ADB1","68939A","8DB6B7"]:
		var window:=n.get_node("body_"+shade) as MeshInstance3D
		window.material_override=pane
	var mark:=MeshInstance3D.new()
	var panel:=QuadMesh.new()
	panel.size=Vector2(.89,.35)
	mark.mesh=panel
	var paint:=ShaderMaterial.new()
	paint.shader=preload("res://westwind_livery.gdshader")
	mark.material_override=paint
	mark.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(mark)
	mark.position=Vector3(1.215,1.777,0)
	mark.rotation.y=-PI*.5
	# Cast brass around a dark enamel seal. Keep the broad silhouette legible in sun.
	var badge:=cyl(n,Vector3(-3.103,.879,0),.161,.161,.046,"#81704e",24)
	badge.rotation.z=PI*.5
	var medallion:=cyl(n,Vector3(-3.132,.879,0),.125,.125,.024,"#285b58",24)
	medallion.rotation.z=PI*.5
	var stamped:=paint.duplicate() as ShaderMaterial
	stamped.set_shader_parameter("ink",Color("#c2ad78"))
	var stamp:=MeshInstance3D.new()
	var plate:=QuadMesh.new()
	plate.size=Vector2(.82,.27)
	stamp.mesh=plate
	stamp.material_override=stamped
	stamp.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(stamp)
	stamp.position=Vector3(-3.15,.88,0.)
	stamp.rotation.y=-PI*.5
	var chauffeur:=courier(n)
	chauffeur.name="Driver"
	chauffeur.position=Vector3(1.86,1.27,0.51)
	chauffeur.rotation.y=1.02
	chauffeur.scale=Vector3.ONE*0.57
	chauffeur.get_node("ArmL").rotation.x=-0.97
	chauffeur.get_node("ArmR").rotation.x=-0.97
	var wheel:=ring(n,Vector3(2.18,1.80,0.51),0.15,0.025,DARK)
	wheel.rotation.z=1.04
	for x in [-1.89,2.20]:
		for side in [-1,1]:
			var spokes:=group(n,Vector3(x,0.54,side*1.36))
			spokes.add_to_group("wheels")
			for angle in [0.0,PI/3,2*PI/3]:
				var spoke:=box(spokes,Vector3.ZERO,Vector3(0.36,0.038,0.013),GOLD)
				spoke.rotation.z=angle
	return n

func prop(p: Node3D, asset: String, pos: Vector3, height: float, yaw:=0.0) -> Node3D:
	var outer:=group(p,pos)
	var scene: PackedScene=load("res://art/"+asset+".glb")
	var body: Node3D=scene.instantiate()
	outer.add_child(body)
	var bounds:=AABB()
	var first:=true
	for n in body.find_children("*","MeshInstance3D",true,false):
		for surface in n.mesh.get_surface_count():
			var source: Material=n.mesh.surface_get_material(surface)
			if source is StandardMaterial3D:
				var key: String="kit_"+source.resource_name
				if not mats.has(key):
					var tuned: StandardMaterial3D=source.duplicate()
					tuned.metallic=0
					tuned.roughness=0.82
					var palette={"grass":"#638b51","leaf":"#517b56","leaves":"#548662","wood":"#9b704e","stone":"#918c87","rock":"#8d8b83","dirt":"#a77c57","flowerPurple":"#ad7cb3","flowerRed":"#ce6758"}
					if palette.has(source.resource_name): tuned.albedo_color=Color(palette[source.resource_name])
					mats[key]=tuned
				n.set_surface_override_material(surface,mats[key])
		var relative: Transform3D=outer.global_transform.affine_inverse()*n.global_transform
		var ab: AABB=relative*n.get_aabb()
		bounds=ab if first else bounds.merge(ab)
		first=false
	if not first:
		var s:=height/maxf(0.01,bounds.size.y)
		var center:=bounds.get_center()
		body.scale=Vector3.ONE*s
		body.position=-Vector3(center.x,bounds.position.y,center.z)*s
	outer.rotation.y=yaw
	return outer


