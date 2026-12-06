extends Node3D

# The two luff tapes share their mesh. Their material phases differ at the leeward ends.
var fabrics:Array[ShaderMaterial]=[]
var last_wind:=-1.
var last_breeze:=-1.

func mount(cab:Node3D,art)->void:
	cab.add_child(self)
	var surface:=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 15:
		var u:=i/14.
		for j in 3:
			var v:=j*.5
			var tip:=u-.13*pow(u,6.)*(1.-absf(v*2.-1.))
			surface.set_uv(Vector2(tip,v))
			surface.set_normal(Vector3.UP)
			surface.add_vertex(Vector3(-.29*tip,(v-.5)*.045,(v-.5)*.205))
	for i in 14:
		for j in 2:
			var a:=i*3+j
			for k in [a,a+1,a+3,a+3,a+1,a+4]:surface.add_index(k)
	var mesh:=surface.commit()
	for side:float in [-1.,1.]:
		var knot:=Vector3(1.26,2.36,side*1.16)
		art.box(self,knot,Vector3(.09,.07,.22),"#b79962")
		var tape:=MeshInstance3D.new()
		tape.position=knot
		tape.mesh=mesh
		tape.extra_cull_margin=1.8
		tape.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var fabric:=ShaderMaterial.new()
		fabric.shader=preload("res://cab_wind_tape.gdshader")
		fabric.set_shader_parameter("side",side)
		tape.material_override=fabric
		add_child(tape)
		fabrics.append(fabric)

func set_wind(speed:float,draft:float)->void:
	var breeze:=smoothstep(0.,9.5,absf(speed))
	if absf(breeze-last_breeze)<.02 and absf(draft-last_wind)<.02:return
	for fabric in fabrics:
		fabric.set_shader_parameter("breeze",breeze)
		fabric.set_shader_parameter("draft",draft)
	last_breeze=breeze;last_wind=draft
