extends MeshInstance3D

# The sacred source lifts water to the existing flume above the tide wheel.
# Both ends are sampled from their actual placed sockets.
var base_mouth:=Vector3.ZERO
var outlet:=Vector3.ZERO
var drops:Array[MeshInstance3D]=[]

func path_point(t:float)->Vector3:
	return base_mouth.bezier_interpolate(base_mouth+Vector3(-.62,.39,-.40),outlet+Vector3(-.27,.55,-.15),outlet,t)

func pulse(clock:float,reach:float,shift:Vector3)->void:
	set_instance_shader_parameter("reach",reach)
	set_instance_shader_parameter("mouth_shift",shift)
	for i in drops.size():
		var t:=fposmod(clock*(.58+.03*(i%2))+i*.223,1.)
		var spread:=sin(t*PI)
		var offset:=Vector3(.07+.042*sin(i*7.),.04+.072*sin(i*3.),-.11+.061*cos(i*4.))
		drops[i].position=path_point(t)+offset*spread+shift*(1.-smoothstep(0.,.4,t))
		drops[i].visible=t<reach and t>.06
		drops[i].scale=Vector3(.045,.081,.039)*(.47+.7*spread)
func build(start:Vector3, lip:Vector3) -> void:
	base_mouth=start;outlet=lip
	var p1:=start+Vector3(-.62,.39,-.40)
	var p2:=lip+Vector3(-.27,.55,-.15)
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 24:
		for i in 10:
			for corner:Vector2 in [Vector2.ZERO,Vector2.RIGHT,Vector2.DOWN,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:
				var u:float=(i+corner.x)/10.
				var t:float=(j+corner.y)/24.
				var center:=start.bezier_interpolate(p1,p2,lip,t)
				var tangent:=start.bezier_derivative(p1,p2,lip,t).normalized()
				var axis:=tangent.cross(Vector3.BACK).normalized()
				var normal:=axis*cos(TAU*u)+tangent.cross(axis)*sin(TAU*u)
				var width:=.076+.017*sin(PI*t)+.022*smoothstep(.74,1.,t)
				st.set_normal(normal)
				st.set_uv(Vector2(u,t))
				st.add_vertex(center+normal*width)
	var liquid:=ShaderMaterial.new()
	liquid.shader=preload("res://spring_ascent.gdshader")
	st.set_material(liquid)
	mesh=st.commit()
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var craft:=preload("res://workshop.gd").new()
	for i in 6:
		drops.append(craft.ball(self,Vector3.ZERO,Vector3(.055,.085,.050),"#c9e4d3",true))
	hide()
