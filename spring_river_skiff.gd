extends Node3D

const FOLLOW_GAP:=6.1
const DRY_ROLL:=.29
const CREW_SEAT:=Vector3(-.62,.18,0)
var art:=preload("res://workshop.gd").new()
var game
var keel:Node3D
var fisherman:Node3D
var pole:Node3D
var home:=Vector2.ZERO
var location:=Vector2.ZERO
var afloat:=false
var moored:=false
var rise:=0.
var age:=0.
var gap:=FOLLOW_GAP
var stroke:=0.
var settling:=3.
var bank:=0.
var splashes:Array[MeshInstance3D]=[]
const STRANDED_YAW:=PI-.12
var mud:=ShaderMaterial.new()
var wet_side:=1.
var wet_end:=0.
var reach_for_water:=0.
var water_beside_hull:=Vector3.ZERO

func setup(g,grounded_at:Vector2)->void:
	game=g
	home=grounded_at
	build_riverbed()
	keel=art.group(self)
	var planks:=art.group(keel)
	preload("res://tide_art.gd").new().shipwright(planks)
	planks.scale=Vector3(.39,.72,.40)
	# Narrow the planks into the stems, so the dry boat and its heel read from above.
	for i in 9:
		var x:float=(i-4)*.43
		var width:=1.91-.94*pow(absf(x)/1.72,2.5)
		art.box(keel,Vector3(x,.16,0),Vector3(.415,.13,width),"#b79568" if i%2 else "#a8875c")
	for side in [-1.,1.]:
		for i in 8:
			var t:=float(i)/8.
			var t_next:=float(i+1)/8.
			var from:=Vector3(lerpf(-2.1,2.1,t),.39+.17*pow(absf(2.*t-1.),2.),side*(.08+.92*sin(PI*t)))
			var to:=Vector3(lerpf(-2.1,2.1,t_next),.39+.17*pow(absf(2.*t_next-1.),2.),side*(.08+.92*sin(PI*t_next)))
			art.beam(keel,from-Vector3.UP*.12,to-Vector3.UP*.12,.146,"#437772")
			art.beam(keel,from,to,.085,"#c99d60")
	art.box(keel,Vector3(.72,.40,0),Vector3(.34,.10,1.65),"#916941")
	art.beam(keel,Vector3(1.82,.07,0),Vector3(2.17,.62,0),.11,"#a37b50")
	var basket:=art.cyl(keel,Vector3(-1.52,.42,-.36),.23,.34,.44,"#b78348",12)
	art.ring(basket,Vector3.UP*.22,.325,.036,"#d0ae77")
	for i in 3:
		var fish:=art.ball(basket,Vector3(-.14+.13*i,.23,.02*i),Vector3(.12,.09,.35),"#829d9b",true)
		fish.rotation.y=i*.44
	fisherman=art.courier(keel)
	preload("res://bell_household.gd").new().dress(fisherman,true)
	fisherman.position=CREW_SEAT
	fisherman.rotation.y=PI/2
	fisherman.scale=Vector3.ONE*1.02
	var arm:Node3D=fisherman.get_node("ArmR")
	pole=art.group(arm,Vector3(0,-.42,0))
	art.beam(pole,Vector3(-.18,0,0),Vector3(1.66,0,0),.048,"#9b693c")
	var blade:=art.ball(pole,Vector3(1.88,0,0),Vector3(.72,.105,.27),"#dec18d",true)
	blade.rotation.z=-.14
	for i in 9:
		var spray:=art.ball(self,Vector3.ZERO,Vector3.ONE,"#d0e7db" if i%3 else "#92c8c3",true)
		spray.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		splashes.append(spray)
	reset()

func reset()->void:
	fisherman.position=CREW_SEAT
	fisherman.show()
	pole.show()
	afloat=false;moored=false;rise=0.;age=0.;gap=FOLLOW_GAP
	stroke=0.;settling=3.;bank=0.
	reach_for_water=0.
	location=home
	mud.set_shader_parameter("soaked",0.)
	rotation.y=STRANDED_YAW
	pose()

func resume_at(point:Vector2)->void:
	if not afloat:mud.set_shader_parameter("soaked",1.)
	afloat=true;moored=false;rise=1.;age=0.;gap=FOLLOW_GAP
	location=point;stroke=0.;settling=3.;bank=0.
	pose()

func moor_at(point:Vector2,arrival:float=1.)->void:
	resume_at(point)
	moored=true
	var landing:=smoothstep(.60,1.,arrival)
	fisherman.position=CREW_SEAT+Vector3(.44*landing,.26*sin(PI*landing),1.52*landing)
	pole.visible=arrival<.62
	fisherman.visible=arrival<1.

# Sample inside the wooden hull, so the truck can pass beside the gunwale.
func water_under_keel(trail)->bool:
	for local:Vector3 in [Vector3.ZERO,Vector3(0,0,.73),Vector3(0,0,-.73),Vector3(1.35,0,0),Vector3(-1.35,0,0)]:
		var at:=keel.to_global(local)
		if trail.wet_at(Vector2(at.x,at.z)):return true
	return false

func tick(dt:float,trail)->void:
	age+=dt
	var previous:=location
	var old_yaw:=rotation.y
	settling+=dt
	if not afloat and trail.ready_water():
		var head:Vector2=trail.head_position()
		var distance:=location.distance_to(head)
		var interest:=1.-smoothstep(2.5,8.,distance)
		reach_for_water=lerpf(reach_for_water,interest,1.-exp(-4.*dt))
		var toward:=to_local(game.land.surface(head))
		var desired:=Vector3(clampf(toward.x,-1.1,1.1),0.,clampf(toward.z,-2.,2.))
		water_beside_hull=water_beside_hull.lerp(desired,1.-exp(-4.*dt))
	if not afloat and water_under_keel(trail):
		afloat=true;settling=0.
		mud.set_shader_parameter("soaked",1.)
		var nearest:=INF
		for i in trail.stations.size():
			var distance:=location.distance_squared_to(trail.stations[i])
			if distance<nearest:
				nearest=distance
				gap=trail.front-trail.distances[i]
				var point:Vector2=trail.stations[i]
				var local:=to_local(Vector3(point.x,global_position.y,point.y))
				wet_side=1. if local.z>=0. else -1.
				wet_end=clampf(local.x,-1.25,1.25)
	if afloat and not moored:
		rise=minf(1.,rise+dt/.82)
		if rise>.5 and trail.ready_water():
			gap=move_toward(gap,FOLLOW_GAP,dt*2.1)
			var current:Vector2=trail.follow_point(gap)
			var bow:Vector2=trail.follow_point(maxf(0.,gap-.62))
			var stern:Vector2=trail.follow_point(gap+.62)
			var flow:=bow-stern
			if flow.length_squared()>.02:
				rotation.y=lerp_angle(rotation.y,-flow.angle(),1.-exp(-4.*dt))
			location=location.move_toward(current,minf(18.*dt,location.distance_to(current)*(1.-exp(-5.8*dt))))
	var speed:=previous.distance_to(location)/maxf(dt,.001)
	stroke=lerpf(stroke,smoothstep(.10,2.7,speed),1.-exp(-dt*5.))
	var yaw_speed:=angle_difference(old_yaw,rotation.y)/maxf(dt,.001)
	bank=lerpf(bank,clampf(-yaw_speed*.12,-.14,.14)*stroke,1.-exp(-dt*4.))
	if afloat:trail.hull_flow(location,rotation.y,stroke,rise)
	pose()

func pose()->void:
	var u:=smoothstep(0.,1.,rise)
	position=game.land.surface(location)+Vector3.UP*(.14+.13*u)
	var swell:=sin(age*2.7)*.026*u
	var rocking:=sin(settling*8.)*exp(-settling*2.65)*u
	keel.rotation.x=lerpf(DRY_ROLL,.025*sin(age*2.2)+bank,u)+rocking*.37
	keel.rotation.z=rocking*.095
	keel.position.y=swell+.19*sin(PI*rise)+.07*rocking
	# The first rail to catch the flow throws a single fan. It clears before the
	# sustained bow creases appear and never repeats while the boat is moored.
	for i in splashes.size():
		var t:float=(settling-.08-.036*(i%4))/.60
		var drop:=splashes[i]
		drop.visible=afloat and not moored and t>0. and t<1.
		if drop.visible:
			var spread:=float(i-4)*.23
			var arc:=sin(t*PI)
			drop.position=Vector3(wet_end+spread*(.35+.92*t),.07+arc*(.31+.15*(i%4)),wet_side*(.65+t*(.38+.10*(i%3))))
			drop.scale=Vector3(.10,.19,.10)*(.4+.8*arc)
			drop.rotation.z=-spread*.6
	var effort:=.5+.5*sin(age*2.)
	var arm:Node3D=fisherman.get_node("ArmR")
	arm.rotation.z=lerpf(.54+.22*effort,1.04,u)
	arm.rotation.x=lerpf(-.31-.17*effort,-.34,u)
	fisherman.get_node("ArmL").rotation.x=lerpf(-.55,-1.16,u)
	fisherman.rotation.z=lerpf(-.085*effort,.055*sin(age*2.2)-bank*.6,u)-rocking*.50
	# The dry blade braces in the dirt. As buoyancy arrives he sweeps it
	# onto the near gunwale, where it can clear the bend with the hull.
	var brace:=keel.to_global(Vector3(.04+.24*effort,0,-1.75))
	brace=brace.lerp(to_global(water_beside_hull),reach_for_water)
	brace.y=game.land.ground(Vector2(brace.x,brace.z))+.055
	var gunwale:=keel.to_global(Vector3(1.32,.53,-.69))
	var tip:=brace.lerp(gunwale,smoothstep(.19,.93,rise))
	var span:=tip-pole.global_position
	if span.length_squared()>.001:
		pole.global_basis=Basis(Quaternion(Vector3.RIGHT,span.normalized())).scaled_local(Vector3(span.length()/2.18,1.,1.))

# A low alluvial bar follows the slope. Its UVs are metres in the dry hull's
# axes, so the keel furrow stays where the boat was grounded after it leaves.
func build_riverbed()->void:
	var bed:=art.group(self)
	bed.top_level=true
	bed.global_transform=Transform3D.IDENTITY
	var patch:=MeshInstance3D.new()
	bed.add_child(patch)
	patch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var shader:=Shader.new()
	shader.code="""
shader_type spatial;
render_mode cull_disabled;
uniform float soaked=0.;
void fragment(){
	vec2 p=UV;
	float drift=p.y+.11*p.x-.40*sin(p.x*.56);
	float limit=1.47+.42*sin(p.x*.83+1.)+.20*sin(p.x*1.6);
	float end=1.-smoothstep(3.65,5.95,abs(p.x+.46));
	float bar=(1.-smoothstep(limit*.60,limit+.48,abs(drift)))*end;
	float silt_phase=drift*13.+.9*sin(p.x*1.4)+.34*sin(p.x*3.7);
	float silt=smoothstep(.43,.94,sin(silt_phase))*smoothstep(-.25,.70,sin(p.x*1.8+drift*1.3));
	vec3 clay=mix(vec3(.46,.34,.21),vec3(.62,.49,.31),.59+.24*sin(drift*4.+p.x*.68));
	clay=mix(clay,vec3(.71,.59,.43),silt*.42);
	float pressure=(1.-smoothstep(.16,.69,abs(p.y-.14+.06*p.x)))*(1.-smoothstep(1.55,2.42,abs(p.x)));
	float keel=pressure*(1.-smoothstep(.02,.16,abs(p.y-.12+.05*p.x)));
	float wet=pressure*soaked;
	ALBEDO=mix(clay*(1.-.17*pressure-.18*keel),vec3(.17,.19,.13),wet*.83);
	ALPHA=clamp(bar*.90+pressure*.09,0.,1.);
	ROUGHNESS=mix(.97,.39,wet);
}
"""
	mud.shader=shader
	mud.render_priority=-1
	patch.material_override=mud
	var surface:=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var axis:=Vector2(cos(STRANDED_YAW),-sin(STRANDED_YAW))
	var flank:=Vector2(-axis.y,axis.x)
	for x in range(-12,12):
		for z in range(-6,6):
			for corner:Vector2 in [Vector2.ZERO,Vector2.RIGHT,Vector2.DOWN,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]:
				var uv:=(Vector2(x,z)+corner)*.50
				var p:=home+uv.x*axis+uv.y*flank
				surface.set_uv(uv)
				surface.set_normal(Vector3.UP)
				surface.add_vertex(game.land.surface(p)+Vector3.UP*.048)
	surface.index()
	patch.mesh=surface.commit()
	var stones:=[Vector2(-3.2,-.51),Vector2(-3.54,-.58),Vector2(-3.44,-.83),Vector2(2.38,-.64),Vector2(2.75,-.55),Vector2(2.84,-.94),Vector2(.47,1.41),Vector2(.88,1.39)]
	for i in stones.size():
		var offset:Vector2=stones[i]
		var p:=home+axis*offset.x+flank*offset.y
		var pebble:=art.ball(bed,game.land.surface(p)+Vector3.UP*.075,Vector3(.22+.10*(i%3),.13+.05*(i%2),.18+.09*(i%2)),"#b6aa88" if i%3 else "#8d8c7a",true)
		pebble.rotation.y=i*1.52
