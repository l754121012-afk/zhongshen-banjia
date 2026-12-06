extends Node3D

# Lead-glazed jaws over a fixed bronze axle. The two open ends match the
# flared body of the travelling shell, and close only after it seats.
var jaws:Array[Node3D]=[]
var latch:Node3D
var last_seat:=-1.
var clay:ShaderMaterial
var enamel:ShaderMaterial
var brass:ShaderMaterial

func finish(tint:String,metal:float)->ShaderMaterial:
	var result:=ShaderMaterial.new()
	result.shader=preload("res://spring_fittings.gdshader")
	result.set_shader_parameter("tint",Color(tint))
	result.set_shader_parameter("metal",metal)
	return result

func build(a,parent:Node3D)->void:
	parent.add_child(self)
	position=Vector3(0,.38,-.29)
	clay=finish("#7d4733",.12)
	enamel=finish("#387978",.29)
	brass=finish("#d6b77b",.57)
	for i in 2:
		var side:=float(i*2-1)
		var cheek:Node3D=a.group(self,Vector3(side*.45,-.38,0))
		var st:=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
		var contour:=[Vector2(-.14,0),Vector2(.16,0),Vector2(.48,.37),Vector2(.57,.78),Vector2(.49,1.13),Vector2(.36,1.42),Vector2(.22,1.22),Vector2(.28,.94),Vector2(.25,.65),Vector2(.13,.41)]
		var triangles:=Geometry2D.triangulate_polygon(PackedVector2Array(contour))
		for plane:float in [-.12,.12]:
			for idx:int in triangles:
				var xy:Vector2=contour[idx]
				st.set_normal(Vector3.BACK*signf(plane))
				st.add_vertex(Vector3(side*xy.x,xy.y,plane))
		for k in contour.size():
			var start:Vector2=contour[k];var end:Vector2=contour[(k+1)%contour.size()]
			var edge:=end-start
			var normal:=Vector3(edge.y*side,-edge.x,0).normalized()
			for c:Vector2 in [Vector2.ZERO,Vector2.RIGHT,Vector2.DOWN,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:
				var xy:=start.lerp(end,c.x)
				st.set_normal(normal)
				st.add_vertex(Vector3(side*xy.x,xy.y,lerpf(-.12,.12,c.y)))
		st.set_material(enamel)
		var blade:=MeshInstance3D.new();blade.mesh=st.commit();cheek.add_child(blade)
		# Follow the cast channel with an actual brass runner visible from the cab.
		var previous:=Vector3(0,.12,-.136)
		for xy:Vector2 in [Vector2(.26,.43),Vector2(.39,.76),Vector2(.40,1.04),Vector2(.33,1.30)]:
			var point:=Vector3(side*xy.x,xy.y,-.136)
			a.beam(cheek,previous,point,.038,"#c3995d").material_override=brass
			previous=point
		var bearing:MeshInstance3D=a.cyl(cheek,Vector3(0,.07,-.13),.16,.16,.15,"#b4875c",18)
		bearing.rotation.x=PI*.5;bearing.material_override=brass
		jaws.append(cheek)
	latch=a.group(self,Vector3(0,-.49,-.07))
	var sill:MeshInstance3D=a.box(latch,Vector3.ZERO,Vector3(1.23,.26,.31),"#935d42")
	sill.material_override=clay
	var clasp:MeshInstance3D=a.box(latch,Vector3(0,.02,-.19),Vector3(.29,.33,.11),"#b99660")
	clasp.material_override=brass

func seat(step:int,transfer:float)->void:
	var seated:=smoothstep(.0,.29,.29-transfer) if step>=2 else 0.
	if is_equal_approx(seated,last_seat):return
	last_seat=seated
	for i in 2:
		var side:=float(i*2-1)
		jaws[i].rotation.z=side*lerpf(-.30,.18,seated)
	latch.position.y=lerpf(-.54,-.35,seated)
