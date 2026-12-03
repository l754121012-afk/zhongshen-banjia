extends Node3D
# Slotted harbour beacon. A shutter opens when the bell returns the call.
var art:=preload("res://workshop.gd").new()
var shutters:Array[Node3D]=[]
var aperture:StandardMaterial3D
var topmark:StandardMaterial3D
var spill:MeshInstance3D
var spill_material:ShaderMaterial

func build(buoy:Node3D,bearing:Vector2,shader:Shader)->void:
	rotation.y=atan2(bearing.x,bearing.y)
	art.cyl(buoy,Vector3.DOWN*.28,.34,.59,.54,"#855a47",12)
	art.cyl(buoy,Vector3.DOWN*.055,.59,.50,.13,"#c29668",12)
	art.ring(buoy,Vector3.DOWN*.19,.535,.040,"#444f4c")
	var rail:=art.group(buoy,Vector3.UP*.30)
	for j in 6:
		var phi:=j*TAU/6.
		art.cyl(rail,Vector3(sin(phi)*.34,-.035,cos(phi)*.34),.032,.034,.080,"#b99562",8)
	art.cyl(self,Vector3.UP*.49,.18,.13,.34,"#346262",12)
	art.cyl(self,Vector3.UP*.51,.173,.156,.115,"#c1b08d",12)
	art.cyl(self,Vector3.UP*1.05,.27,.28,.08,"#68523d",16)
	art.cyl(self,Vector3.UP*1.46,.36,.30,.078,"#b99762",16)
	art.cyl(self,Vector3.UP*1.54,.36,.14,.14,"#355655",16)
	for side in [-1.,1.]:
		var hinge:=art.group(self,Vector3(side*.24,1.24,.025))
		shutters.append(hinge)
		art.beam(hinge,Vector3(0,-.18,0),Vector3(0,.20,0),.028,"#c8a465")
		art.box(hinge,Vector3(-side*.107,0,.074),Vector3(.20,.30,.046),"#436563")
		art.box(hinge,Vector3(-side*.107,-.083,.099),Vector3(.15,.033,.016),"#cfb07e")
	var slot:=art.box(self,Vector3(0,1.245,.14),Vector3(.47,.32,.07),"#ffd288")
	aperture=StandardMaterial3D.new()
	aperture.emission_enabled=true
	aperture.emission=Color("#ffb865")
	slot.material_override=aperture
	# Raised fork with paired panes reads differently from the round lamp on a ferry.
	topmark=StandardMaterial3D.new()
	topmark.emission_enabled=true;topmark.emission=Color("#ffd186")
	for side in [-1.,1.]:
		var stalk:=art.group(self,Vector3(side*.17,1.5,0))
		stalk.rotation.z=-side*.25
		art.cyl(stalk,Vector3.UP*.38,.089,.084,.76,"#514632",8)
		var marker:=art.cyl(stalk,Vector3.UP*.48,.102,.102,.53,"#edcd92",8)
		marker.material_override=topmark
		art.cyl(stalk,Vector3.UP*.78,.127,.075,.075,"#a38655",8)
	spill=MeshInstance3D.new()
	var plane:=PlaneMesh.new()
	var reach:=minf(7.70,bearing.length()-.30)
	plane.size=Vector2(2.45,reach)
	spill.mesh=plane;add_child(spill)
	spill.position=Vector3(0,-.46,.30+reach*.5)
	spill.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	spill_material=ShaderMaterial.new();spill_material.shader=shader
	spill.material_override=spill_material
	spill.hide()

static func waterlight_shader()->Shader:
	var shader:=Shader.new()
	shader.code="""
shader_type spatial;
render_mode unshaded, cull_disabled, shadows_disabled, depth_draw_never;
uniform float level;
uniform float front;
void fragment(){
	float along=UV.y;
	float crosswise=abs(UV.x-.5)*2.;
	float width=mix(.31,.80,along)+.09*sin(along*12.+TIME*.67);
	float envelope=(1.-smoothstep(width*.47,width,crosswise))*smoothstep(.0,.08,along)*(1.-smoothstep(.70,1.,along));
	float ridges=sin(along*54.+sin(along*9.+TIME*.72)*1.72+UV.x*4.-TIME*1.68);
	float slivers=smoothstep(-.12,.65,ridges);
	float crest=1.-smoothstep(.07,.36,abs(along-front));
	ALBEDO=mix(vec3(1.15,.49,.10),vec3(1.84,1.12,.42),crest);
	ALPHA=envelope*slivers*level*(.67+.32*crest);
}
"""
	return shader

func show_signal(light:float,signal_age:float,crest:float,returning:bool)->void:
	var open:=smoothstep(0.,.65,light)
	var recoil:=sin(14.*signal_age)*exp(-4.5*signal_age) if signal_age>=0. else 0.
	for j in shutters.size():
		shutters[j].rotation.y=(-1. if j==0 else 1.)*(open*1.34+recoil*.13)
	aperture.albedo_color=Color("#5b584c").lerp(Color("#ffdda0"),light)
	aperture.emission_energy_multiplier=light*2.8
	var signal_level:=light if returning else minf(light,.16)
	topmark.albedo_color=Color("#746b51").lerp(Color("#fff1bc"),signal_level)
	topmark.emission_energy_multiplier=signal_level*3.3
	spill.visible=returning and light>.04
	if spill.visible:
		spill_material.set_shader_parameter("level",light)
		spill_material.set_shader_parameter("front",crest)
