extends Node3D

var rotor:Node3D

func make(place:String,road:String)->void:
	var art=preload("res://workshop.gd").new()
	var wood:=preload("res://harbour_materials.gd").sample(1,"#876848",1.4,true,.44)
	var timber:=art.box(self,Vector3.UP*1.30,Vector3(.19,2.60,.19),"#806147")
	timber.material_override=wood
	art.cyl(self,Vector3.UP*.18,.17,.145,.38,"#706e5e",8)
	var badge:=art.group(self,Vector3.UP*2.00)
	badge.rotation.y=PI*.36
	art.box(badge,Vector3.ZERO,Vector3(2.85,.87,.15),"#365950")
	art.box(badge,Vector3.UP*.414,Vector3(2.91,.051,.17),"#bea673")
	art.box(badge,Vector3.DOWN*.414,Vector3(2.91,.051,.17),"#ad9063")
	for side:float in [-1.,1.]:
		var face:=art.group(badge,Vector3(0,0,side*.086))
		face.rotation.y=PI if side<0. else 0.
		lettering(face,place,.15,37,"#fff0cd")
		lettering(face,road,-.19,22,"#d6c7a1")
		for end:float in [-1.,1.]:
			art.ball(face,Vector3(end*1.30,0,.01),Vector3(.056,.056,.027),"#a88e64")
	if place=="西风磨坊":
		var head:=art.group(self,Vector3.UP*3.04)
		head.rotation.y=badge.rotation.y
		art.beam(self,Vector3(0,2.41,0),Vector3(0,3.08,0),.065,"#70573e")
		rotor=sail_wheel(art,head)
		set_process(true)
	else:set_process(false)

static func wind_tester(parent:Node3D,art,point:Vector3)->Node3D:
	var tester:Node3D=art.group(parent,point)
	art.box(tester,Vector3.UP*.84,Vector3(.14,1.68,.16),"#906f4d")
	var head:Node3D=art.group(tester,Vector3.UP*1.69)
	head.rotation.y=-.74;head.scale=Vector3.ONE*.73
	head.name="Head"
	sail_wheel(art,head).name="Rotor"
	var plate:Node3D=art.group(tester,Vector3.UP*1.06)
	plate.rotation.y=head.rotation.y
	art.box(plate,Vector3.ZERO,Vector3(1.1,.36,.09),"#426257")
	var mark:=Label3D.new()
	plate.add_child(mark);mark.position.z=.055;mark.double_sided=true
	mark.text="西风磨坊 · 试风";mark.font=preload("res://harbour_fonts.gd").body()
	mark.pixel_size=.006;mark.font_size=24;mark.outline_size=0;mark.modulate=Color("#f5dda5")
	return tester

# A laced, pitched sail shares the same silhouette on the orchard and mill axles.
static var blade:Mesh
static func sail_blade()->Mesh:
	if blade:return blade
	var surface:=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var corners:=[Vector3(.016,.165,.014),Vector3(.118,.212,-.028),Vector3(.208,.644,-.075),Vector3(.015,.681,.011)]
	var uv:=[Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,1)]
	for index:int in [0,2,1,0,3,2]:
		surface.set_uv(uv[index]);surface.add_vertex(corners[index])
	surface.generate_normals();blade=surface.commit()
	var fabric:=ShaderMaterial.new()
	fabric.shader=preload("res://test_vane_linen.gdshader")
	blade.surface_set_material(0,fabric)
	return blade

static func sail_wheel(art,head:Node3D)->Node3D:
	var rotor:Node3D=art.group(head,Vector3(0,0,.14))
	for i in 4:
		var arm:Node3D=art.group(rotor)
		arm.rotation.z=i*PI*.5
		art.beam(arm,Vector3.ZERO,Vector3(0,.69,0),.032,"#896443")
		var sail:=MeshInstance3D.new()
		sail.mesh=sail_blade();arm.add_child(sail)
	var collar:MeshInstance3D=art.cyl(rotor,Vector3(0,0,.045),.112,.105,.09,"#597668",12)
	collar.rotation.x=PI*.5
	var nut:MeshInstance3D=art.cyl(rotor,Vector3(0,0,.106),.066,.061,.056,"#bd965c",6)
	nut.rotation.x=PI*.5
	return rotor

func lettering(parent:Node3D,words:String,y:float,px:int,color:String)->void:
	var label:=Label3D.new()
	parent.add_child(label)
	label.position=Vector3(0,y,0)
	label.text=words;label.font=preload("res://harbour_fonts.gd").body()
	label.font_size=px;label.pixel_size=.008;label.outline_size=0
	label.modulate=Color(color)

func _process(dt:float)->void:
	if rotor:rotor.rotation.z=fmod(rotor.rotation.z+.94*dt,TAU)
