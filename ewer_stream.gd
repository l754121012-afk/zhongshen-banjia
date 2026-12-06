extends MeshInstance3D

static var tube:ArrayMesh

func _ready()->void:
	if not tube:
		var stream:=SurfaceTool.new()
		stream.begin(Mesh.PRIMITIVE_TRIANGLES)
		for row in 26:
			for col in 10:
				for uv:Vector2i in [Vector2i(0,0),Vector2i(1,0),Vector2i(1,1),Vector2i(0,0),Vector2i(1,1),Vector2i(0,1)]:
					var t:=float(row+uv.y)/26.
					var u:=float(col+uv.x)/10.
					var normal:=Vector3(cos(u*TAU),0.,sin(u*TAU))
					stream.set_normal(normal);stream.set_uv(Vector2(u,t))
					stream.add_vertex(Vector3.DOWN*t+normal*.05)
		var water:=ShaderMaterial.new()
		water.shader=preload("res://spring_ascent.gdshader")
		water.set_shader_parameter("poured",true)
		stream.set_material(water)
		tube=stream.commit()
	mesh=tube
	top_level=true
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	set_instance_shader_parameter("reach",1.)

func connect_ends(from:Vector3,to:Vector3,crest:=Vector3.INF)->void:
	global_position=from
	var delta:=to-from
	set_instance_shader_parameter("pour_to",delta)
	var has_crest:=crest.is_finite()
	var knee:=crest-from if has_crest else Vector3.ZERO
	set_instance_shader_parameter("pour_crest",Vector4(knee.x,knee.y,knee.z,float(has_crest)))
	custom_aabb=AABB(Vector3.ZERO,Vector3.ZERO).expand(delta).expand(knee).grow(.28)
