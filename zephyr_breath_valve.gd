extends RefCounted

const Art=preload("res://workshop.gd")
const Gust=preload("res://zephyr_work_gust.gdshader")
const Metal=preload("res://zephyr_bronze.gdshader")
var a:=Art.new()
var crown:=ShaderMaterial.new()
var brows:Array[Node3D]=[]
var wings:Array[Node3D]=[]
var cheeks:Array[Node3D]=[]
var paths:Array[MeshInstance3D]=[]
var fields:Array[ShaderMaterial]=[]
var eyes:Array[MeshInstance3D]=[]

func bronze(part:MeshInstance3D)->void:part.material_override=crown

func build(mill:Node3D,intake:Node3D)->void:
	crown.shader=Metal
	crown.set_shader_parameter("aggregate",preload("res://art/lodge_gravel.jpg"))
	var head:=a.group(intake,Vector3(0,1.69,.02))
	# A cast west-wind face forms the cap of the pressure vessel. The hollow
	# lips are its working outlet and its feather valves open under load.
	head.rotation.y=-1.96
	var static_cast:=a.group(head)
	bronze(a.ball(static_cast,Vector3(0,.03,0),Vector3(.91,1.06,.66),"#997744"))
	bronze(a.ball(static_cast,Vector3(0,-.24,.23),Vector3(.52,.37,.36),"#a7894f"))
	bronze(a.ball(static_cast,Vector3(0,.05,.35),Vector3(.174,.32,.24),"#c2a071"))
	var nozzle:=a.cyl(static_cast,Vector3(0,-.20,.40),.111,.124,.13,"#453e32",20)
	nozzle.rotation.x=PI*.5
	var lip:=a.ring(static_cast,Vector3(0,-.20,.467),.119,.035,"#b89b61")
	lip.rotation.x=PI*.5;bronze(lip)
	for side in [-1.,1.]:
		var cheek:=a.ball(head,Vector3(side*.237,-.092,.285),Vector3(.32,.28,.22),"#b79a66")
		bronze(cheek);cheeks.append(cheek)
		var eye:=a.ball(head,Vector3(side*.209,.112,.32),Vector3(.183,.095,.033),"#b4c3a2")
		eye.material_override=preload("res://tide_art.gd").new().glow("#c4d5a3")
		eye.rotation.z=side*.09;eyes.append(eye)
		var lid:=a.group(head,Vector3(side*.201,.14,.339));brows.append(lid)
		var brow:=a.ball(lid,Vector3.ZERO,Vector3(.29,.13,.072),"#786344");bronze(brow);brow.rotation.z=side*.14
		var wing:=a.group(head,Vector3(side*.41,.11,-.05))
		wings.append(wing)
		for k in 4:
			var plume:=a.ball(wing,Vector3(side*(.109+k*.041),.14+k*.086,-.01-k*.032),Vector3(.164,.48+k*.071,.079),"#9f895d")
			plume.rotation.z=-side*(.53+k*.102);bronze(plume)
	# Hair flows backwards instead of making a row of identical beads.
	for i in 7:
		var angle:=lerpf(-1.18,1.18,i/6.)
		var curl:=a.ring(static_cast,Vector3(.36*sin(angle),.26+.19*cos(angle),.239-.13*absf(sin(angle))),.117,.040,"#997f54")
		curl.rotation=Vector3(PI*.53,angle*.35,angle*.45);bronze(curl)
	var craft:=preload("res://coastal_craft.gd").new()
	craft.batch(static_cast)
	var mouth:=mill.to_local(head.to_global(Vector3(0,-.20,.51)))
	for line in 3:
		var off:=Vector3(0,line*.079,line*.105)
		trail(mill,mouth+off*.24,Vector3(-6.54,1.33,1.03)+off,Vector3(-5.77,2.31,-.07)-off,Vector3(-5.15,2.34,-.59)+off,line)
	# At the upper pressure the same impulse travels along the workshop eaves.
	for line in 3:
		var off:=Vector3(line*.12,line*.15,0)
		trail(mill,Vector3(-4.85,2.83,-.74)+off*.3,Vector3(-4.65,3.49,-3.40)+off,
			Vector3(-5.38,3.72,-7.63)-off,Vector3(-4.86,2.79,-10.01)+off,line)

func trail(p:Node3D,from:Vector3,c1:Vector3,c2:Vector3,to:Vector3,line:int)->void:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 42:
		for id:Vector2i in [Vector2i(i,0),Vector2i(i,1),Vector2i(i+1,1),Vector2i(i,0),Vector2i(i+1,1),Vector2i(i+1,0)]:
			var u:=id.x/42.
			var center:=from.bezier_interpolate(c1,c2,to,u)
			var arch:=sin(PI*u)
			var curl:=line*TAU/3.+u*TAU*1.21
			center+=Vector3(cos(curl)*.14,sin(curl)*.19,cos(curl)*.09)*arch
			var width:=.028+.042*arch
			st.set_uv(Vector2(u,id.y))
			st.add_vertex(center+Vector3(-.31,.94,0)*width*(id.y*2.-1.))
	var item:=MeshInstance3D.new();item.mesh=st.commit()
	var field:=ShaderMaterial.new();field.shader=Gust
	field.set_shader_parameter("tint",Color(["#c6dec0","#e4c88f","#98c8bf"][line]))
	item.material_override=field;item.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	p.add_child(item);item.hide();fields.append(field);paths.append(item)

func tick(age:float,target:float,bakery_vacant:bool)->void:
	var load:=smoothstep(.37,.95,age) if target>0. else 0.
	var strike:=sin(PI*clampf((age-.33)/1.40,0.,1.))
	for i in 2:
		var side:=i*2.-1.
		wings[i].rotation.z=side*(.27-.51*load-.12*strike)
		brows[i].rotation.z=side*(.042+.20*load)
		brows[i].position.y=.12+.064*load
		cheeks[i].scale=Vector3(.30+.09*strike,.25+.049*strike,.22+.111*strike)
		eyes[i].visible=load>.20
	for i in paths.size():
		var oven:=i>=3
		var progress:=(age-(1.45 if oven else .36)-(i%3)*.053)/(.99 if oven else .81)
		var active:=progress>-.05 and progress<1.36 and (target>1.5 and not bakery_vacant if oven else target>0.)
		paths[i].visible=active
		if active:fields[i].set_shader_parameter("front",progress)
