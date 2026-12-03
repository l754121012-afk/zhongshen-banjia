extends Node3D

# A split pilot pennant or the family's striped burgee is hoisted on the answering vessel.
var pennant:=MeshInstance3D.new()
var flag_mat:=ShaderMaterial.new()
var wash:=MeshInstance3D.new()
var wash_mat:=ShaderMaterial.new()
var speaking_horn:=Node3D.new()
var sailor:Node3D

func _ready()->void:
	add_child(speaking_horn)
	var art:=preload("res://workshop.gd").new()
	for section in [Vector4(.13,.047,.075,.25),Vector4(.39,.075,.125,.27),Vector4(.63,.125,.255,.23)]:
		var brass:=art.cyl(speaking_horn,Vector3.BACK*section.x,section.y,section.z,section.w,"#b7894d",20)
		brass.rotation.x=PI*.5
	var throat:=art.cyl(speaking_horn,Vector3.BACK*.751,.237,.237,.008,"#4a372d",20)
	throat.rotation.x=PI*.5
	var lip:=art.ring(speaking_horn,Vector3.BACK*.756,.244,.025,"#e1bb78")
	lip.rotation.x=PI*.5
	var plane:=PlaneMesh.new()
	plane.size=Vector2.ONE
	wash.mesh=plane
	wash.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(wash)
	var sea:=Shader.new()
	sea.code="""
shader_type spatial;
render_mode unshaded,cull_disabled,depth_draw_never;
uniform float t;
uniform float strength;
void fragment(){
	vec2 p=(UV-.5)*2.;
	float radius=length(p);
	float wobble=.013*sin(p.x*20.+t*1.4)+.009*sin(p.y*23.-t);
	float arc=1.-smoothstep(.018,.047,abs(radius-.81+wobble));
	float second=1.-smoothstep(.012,.035,abs(radius-.67+wobble));
	float broken=smoothstep(-.76,.45,sin(atan(p.y,p.x)*8.+radius*8.)+.45*sin(p.y*19.));
	ALBEDO=vec3(.67,.84,.76);
	ALPHA=(arc+.4*second)*broken*strength;
}
"""
	wash_mat.shader=sea;wash.material_override=wash_mat
	var cloth:=PlaneMesh.new()
	cloth.orientation=PlaneMesh.FACE_Z
	cloth.size=Vector2(1.55,.64)
	cloth.subdivide_width=12;cloth.subdivide_depth=4
	pennant.mesh=cloth
	pennant.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(pennant)
	var weave:=Shader.new()
	weave.code="""
shader_type spatial;
render_mode cull_disabled;
uniform float t;
uniform bool family;
void vertex(){
	float free_edge=UV.x;
	VERTEX.z+=free_edge*(.17*sin(t*6.-free_edge*7.)+.08*sin(t*9.-free_edge*11.));
	VERTEX.y+=free_edge*.08*sin(t*5.-free_edge*4.);
}
void fragment(){
	if(UV.x>1.-.44*(1.-abs(2.*UV.y-1.)))discard;
	vec3 base=family?vec3(.65,.16,.082):vec3(.025,.27,.31);
	float stripe=family?step(.39,UV.y)*step(UV.y,.59):step(.29,UV.x)*step(UV.x,.49);
	ALBEDO=mix(base,vec3(.95,.77,.45),stripe);ROUGHNESS=.9;
}
"""
	flag_mat.shader=weave;pennant.material_override=flag_mat
	hide()

func pose(t:float,vessel:Node3D,family:bool)->void:
	visible=t>=1.15 and t<11.3
	if not visible:return
	if not is_instance_valid(sailor) or sailor.get_parent()!=vessel:
		for actor in vessel.get_children():
			if actor is Node3D and actor.has_node("ArmR"):
				sailor=actor
				break
	var breath:=smoothstep(2.35,2.78,t)*(1.-smoothstep(4.28,4.88,t))
	if family and is_instance_valid(sailor):
		var pier:=vessel.get_parent_node_3d().to_global(Vector3(-2.,0,15.1))
		var to_pier:=vessel.to_local(pier)-sailor.position
		sailor.rotation.y=lerp_angle(0.,atan2(to_pier.x,to_pier.z),smoothstep(2.18,2.72,t))
	speaking_horn.visible=is_instance_valid(sailor) and breath>.001
	if speaking_horn.visible:
		var mouth:=Vector3(.03,1.39,.28)
		var grip:=Vector3(.28,.84,.28)
		speaking_horn.global_transform=sailor.global_transform*Transform3D(Basis.from_euler(Vector3(.93*(1.-breath)-.14*breath,.19,0)),grip.lerp(mouth,breath))
		sailor.get_node("ArmR").rotation.x=-.25-1.42*breath
	var raise:=smoothstep(2.48,3.1,t)
	var lower:=smoothstep(8.4,10.6,t)
	var lift:=raise*(1.-lower)
	pennant.visible=lift>.005
	if pennant.visible:
		pennant.global_basis=vessel.global_basis
		var mast:=Vector3(.46,3.05,.055) if family else Vector3(2.4,3.86,.075)
		pennant.global_position=vessel.to_global(mast+Vector3(.78,.75*lift,0))
		pennant.scale.y=maxf(.065,lift)
		flag_mat.set_shader_parameter("t",t)
		flag_mat.set_shader_parameter("family",family)
	var age:=t-2.8
	wash.visible=age>=0. and age<2.5
	if wash.visible:
		var center:=vessel.global_position
		center.y=vessel.get_parent_node_3d().to_global(Vector3.DOWN*.855).y
		wash.global_position=center
		wash.scale=Vector3.ONE*(3.8+age*3.65)
		wash_mat.set_shader_parameter("t",age)
		wash_mat.set_shader_parameter("strength",.83*(1.-smoothstep(.75,2.5,age)))
