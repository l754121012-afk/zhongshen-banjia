extends "res://port_haul_grip.gd"

# The counter workers use bare hands and short, soft linen sleeves. Preserve
# the shared shoulder solver but give the elbow and upper arm rounded profiles.
func fit(joint:Node3D,handedness:float,sleeve_color:="#287e76")->void:
	super.fit(joint,handedness,sleeve_color)
	sleeve.mesh=cut([Vector2(-.55,.058),Vector2(-.48,.121),Vector2(-.29,.137),Vector2(.03,.143),Vector2(.24,.141),Vector2(.40,.112),Vector2(.49,.075),Vector2(.53,.026)])
	rolled.mesh=cut([Vector2(-.52,.101),Vector2(-.42,.130),Vector2(-.20,.138),Vector2(.04,.135),Vector2(.20,.14),Vector2(.42,.136),Vector2(.51,.110)])
	forearm.mesh=cut([Vector2(-.52,.063),Vector2(-.46,.077),Vector2(-.17,.086),Vector2(.12,.109),Vector2(.35,.116),Vector2(.48,.104),Vector2(.54,.050)])
	wrist.mesh=cut([Vector2(-.52,.062),Vector2(-.32,.071),Vector2(.26,.077),Vector2(.50,.079)])
	sleeve.material_override=preload("res://work_cloth.gd").linen(sleeve_color)
	rolled.material_override=preload("res://work_cloth.gd").linen("#dbcfad")
	var bare:=StandardMaterial3D.new()
	bare.albedo_color=Color("#cf9876" if sleeve_color=="#71856e" else "#dfaa86")
	bare.roughness=.85
	forearm.material_override=bare
	wrist.material_override=bare
	for digit:MeshInstance3D in fist.find_children("*","MeshInstance3D",true,false):
		digit.material_override=bare

func cut(rings:Array)->ArrayMesh:
	var surface:=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for r in rings.size()-1:
		for j in 20:
			for uv:Vector2i in [Vector2i(0,0),Vector2i(1,1),Vector2i(0,1),Vector2i(0,0),Vector2i(1,0),Vector2i(1,1)]:
				var idx:=r+uv.y
				var p:Vector2=rings[idx]
				var angle:=TAU*(j+uv.x)/20.
				var d:Vector2=Vector2(rings[mini(idx+1,rings.size()-1)])-Vector2(rings[maxi(idx-1,0)])
				surface.set_uv(Vector2(float(j+uv.x)/20.,p.x+.5))
				surface.set_normal(Vector3(cos(angle),-d.y/maxf(.05,d.x),sin(angle)).normalized())
				surface.add_vertex(Vector3(p.y*cos(angle),p.x,p.y*sin(angle)*.92))
	return surface.commit()
