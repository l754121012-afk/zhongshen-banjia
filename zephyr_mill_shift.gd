extends RefCounted

const Art=preload("res://workshop.gd")
const Grip=preload("res://port_haul_grip.gd")
const Mat=preload("res://harbour_materials.gd")
var a:=Art.new()
var mill:Node3D
var bakery:Node3D
var ratchet:Node3D
var dog:Node3D
var windsock:Node3D
var sock_skin:=ShaderMaterial.new()
var belt_skin:=ShaderMaterial.new()
var mill_grip:Grip
var baker_grips:Array[Grip]=[]
var lifted_loaf:=false
var mill_listen:=0.
var baker_listen:=0.
var baker_pause:=0.
var before_rest:=Transform3D.IDENTITY
var peel_loaded:=false

func attend(shop,speaker:Node3D,dt:float)->void:
	mill_listen=move_toward(mill_listen,1. if speaker!=null and speaker==mill_grip.shoulder.get_parent() else 0.,dt*2.95)
	baker_listen=move_toward(baker_listen,1. if speaker!=null and speaker==shop.baker else 0.,dt*2.15)
	if baker_listen>0. and speaker==shop.baker:baker_pause+=dt


func make_workplace(land,shop)->void:
	mill=land.tower_root
	bakery=land.bake_root
	var station:=a.group(land,land.surface(land.PAD))
	var iron:=Mat.sample(2,"#315c59",1.32,false,.62)
	var curb:=a.group(station)
	# A lowered timber cradle sits underneath the wind bag. Its two edge
	# rails leave the hose side open and the neighbouring parking circle clear.
	for side in [-1.,1.]:
		var skid:=a.box(curb,Vector3(side*.79,.13,0),Vector3(.25,.22,1.80),"#6f5744")
		skid.material_override=Mat.sample(1,"#715b46",1.7,false,.6)
		for z in [-.57,.57]:
			var band:=a.box(curb,Vector3(side*.79,.14,z),Vector3(.27,.24,.12),"#55716b")
			band.material_override=iron
	var foot:=Vector3(.82,.03,-.94)
	a.cyl(curb,foot+Vector3.UP*.11,.28,.23,.22,"#7b7760",12)
	a.beam(curb,foot,foot+Vector3.UP*2.60,.067,"#5b756b")
	for h in [.30,1.81,2.46]:a.cyl(curb,foot+Vector3.UP*h,.084,.087,.083,"#bb9c62",12)
	a.beam(curb,foot+Vector3.UP*2.22,foot+Vector3(.24,2.56,0),.045,"#bc9861")
	a.beam(curb,foot+Vector3.UP*2.56,foot+Vector3(.29,2.56,0),.051,"#b69a71")
	windsock=a.group(station,foot+Vector3(.30,2.54,0))
	# The throat is held open by a brass hoop. The taper and the hems are
	# visible from the cab even when the hollow linen tube is hanging slack.
	var sock:=SurfaceTool.new()
	sock.begin(Mesh.PRIMITIVE_TRIANGLES)
	for r in 12:
		for j in 14:
			for ij:Vector2i in [Vector2i(r,j),Vector2i(r,j+1),Vector2i(r+1,j),Vector2i(r+1,j),Vector2i(r,j+1),Vector2i(r+1,j+1)]:
				var u:=ij.x/12.
				var angle:=TAU*ij.y/14.
				var radius:=lerpf(.248,.091,u)
				var radial:=Vector3(0,cos(angle),sin(angle))
				sock.set_uv(Vector2(u,ij.y/14.))
				sock.set_normal(radial)
				sock.add_vertex(Vector3(1.49*u,0,0)+radial*radius)
	var cloth:=MeshInstance3D.new()
	cloth.mesh=sock.commit()
	sock_skin.shader=preload("res://zephyr_intake_sock.gdshader")
	sock_skin.set_shader_parameter("linen",preload("res://art/kiln_linen.png"))
	cloth.material_override=sock_skin
	windsock.add_child(cloth)
	a.ring(windsock,Vector3.ZERO,.25,.026,"#b79b67").rotation.z=PI*.5
	land.craft.batch(curb)

	ratchet=a.group(land.winding,Vector3(-.31,0,0))
	var band:=a.ring(ratchet,Vector3.ZERO,.558,.057,"#79664b")
	band.rotation.z=PI*.5
	band.material_override=Mat.sample(2,"#72634b",1.0,false,.68)
	for j in 4:
		var web:=a.box(ratchet,Vector3.ZERO,Vector3(.09,.98,.055),"#685944")
		web.rotation.x=(j+.31)*PI/4.
	a.cyl(ratchet,Vector3(-.042,0,0),.152,.146,.15,"#9e8461",8).rotation.z=PI*.5
	for i in 15:
		var angle:=i*TAU/15.
		var tooth:=a.box(ratchet,Vector3(0,.609*cos(angle),.609*sin(angle)),Vector3(.12,.122,.135),"#8d7857")
		tooth.rotation.x=angle+.33
	land.craft.batch(ratchet)
	dog=a.group(mill,land.winding.position+Vector3(-.32,.89,-.20))
	a.cyl(dog,Vector3.ZERO,.105,.105,.18,"#a58b61",14).rotation.z=PI*.5
	a.beam(dog,Vector3.ZERO,Vector3(0,-.22,.084),.075,"#7b6750")
	a.box(dog,Vector3(0,-.255,.122),Vector3(.159,.105,.153),"#494b45")
	land.craft.batch(dog)

	# The two visible stone axles share a leather belt with a stitched lap.
	var centers:Array[Node3D]=shop.mill_stones
	belt_skin.shader=preload("res://zephyr_drive_belt.gdshader")
	for i in 2:
		var wheel:Node3D=centers[i]
		for x in [-.28,-.43]:
			var rim:=a.ring(wheel,Vector3(x,0,0),.475,.042,"#a58a62")
			rim.rotation.z=PI*.5
		a.cyl(wheel,Vector3(-.35,0,0),.475,.475,.18,"#785b43",24).rotation.z=PI*.5
		for j in 3:
			var spoke:=a.box(wheel,Vector3(-.456,0,0),Vector3(.068,.84,.082),"#c09c60")
			spoke.rotation.x=j*PI/3.
	var strip:=SurfaceTool.new()
	strip.begin(Mesh.PRIMITIVE_TRIANGLES)
	var curve:=PackedVector3Array()
	for half in 2:
		var which:=1-half
		for j in 19:
			var ang:=PI*(j/18.+half)
			curve.append(centers[which].position+Vector3(-.353,.488*sin(ang),.488*cos(ang)))
	curve.append(curve[0])
	var distance:=0.
	for j in curve.size()-1:
		var end:=distance+curve[j].distance_to(curve[j+1])
		var normal:=Vector3.RIGHT.cross(curve[j+1]-curve[j]).normalized()
		for uv:Vector2i in [Vector2i(0,0),Vector2i(1,1),Vector2i(1,0),Vector2i(0,0),Vector2i(0,1),Vector2i(1,1)]:
			strip.set_uv(Vector2(uv.y,end if uv.x==1 else distance))
			strip.set_normal(normal)
			strip.add_vertex(curve[j+uv.x]+Vector3.RIGHT*(uv.y-.5)*.153)
		distance=end
	var belt:=MeshInstance3D.new()
	belt.mesh=strip.commit()
	belt.material_override=belt_skin
	mill.add_child(belt)
	mill_grip=Grip.new()
	mill.add_child(mill_grip)
	mill_grip.fit(land.miller.get_node("ArmR"),1.,"#6f7688")
	mill_grip.hide()
	for side in [-1.,1.]:
		var arm:=preload("res://zephyr_counter_grip.gd").new()
		bakery.add_child(arm)
		arm.fit(shop.baker.get_node("ArmL" if side<0 else "ArmR"),side,"#8c5b44")
		arm.hide()
		baker_grips.append(arm)

func mill_shift(land,shop,t:float,_level:float)->void:
	var pressure:float=smoothstep(.33,1.02,land.feed_age) if land.target_result>0. else 0.
	windsock.rotation.y=1.55+.13*sin(t*1.72)
	sock_skin.set_shader_parameter("pressure",pressure)
	var phase:float=land.feed_age
	var up:=smoothstep(.94,2.58,phase) if pressure>0. else 0.
	var latch:=smoothstep(2.58,2.75,phase) if pressure>0. else 0.
	var overshoot:=sin(up*PI)*sin(up*PI*6.)*.045
	land.winding.rotation.x=-up*5.16+overshoot+.047*latch
	dog.rotation.x=-.30*absf(sin(up*5.16*7.5))*(1.-latch)+.24*latch
	belt_skin.set_shader_parameter("travel",shop.mill_stones[0].rotation.x*.478)
	var brace:=smoothstep(1.42,2.39,phase) if pressure>0. else 0.
	var worker:Node3D=land.miller
	var start:Vector3=worker.position
	var final:=Vector3(-5.62,.065,-.18)
	worker.position=start.lerp(final,brace)
	var stride:=sin(3.*PI*brace)*sin(PI*brace)
	worker.position.y+=.032*absf(stride)
	worker.rotation.y=lerp_angle(PI,2.25,brace)
	worker.rotation.x=-.092*sin(PI*brace)
	worker.get_node("LegR").rotation.x=.34*stride
	worker.get_node("LegL").rotation.x=-.34*stride
	var native:Node3D=worker.get_node("ArmR")
	var takeover:=brace>.015 and worker.visible and mill_listen<.998
	mill_grip.visible=takeover
	native.visible=not takeover
	if takeover:
		var wrist:=mill.to_local(native.to_global(Vector3(0,-.425,.043)))
		var patch:=mill.to_local(shop.grain.to_global(Vector3(-.255,.154,.251)))
		var relaxed:=mill.to_local(worker.to_global(Vector3(.34,.67,.163)))
		mill_grip.reach(wrist.lerp(patch,brace).lerp(relaxed,mill_listen),Vector3.UP)
	worker.get_node("ArmL").rotation.x=lerpf(worker.get_node("ArmL").rotation.x-.82*brace,-.28,mill_listen)
	if mill_listen>.0:
		native.basis=native.basis.slerp(Basis.from_euler(Vector3(-.24,0.,.08)),mill_listen)
	if worker.visible and pressure>0.:
		var contact:Vector3=shop.grain.to_global(Vector3(-.255,.154,.251))
		shop.miller_features.watch(worker,shop.grip.global_position.lerp(contact,brace),phase,.27*brace)

# The peel, its leading hand and its trailing hand all reference the same shaft.
# The first loaf goes to the neighbour's basket, subsequent ones to the counter.
func bakers_work(land,shop,open:float)->void:
	var active:bool=open>.20 and not land.bakery_vacant
	var baker:Node3D=shop.baker
	for i in 2:
		baker_grips[i].visible=active
		baker.get_node("ArmL" if i==0 else "ArmR").visible=not active
	if not active:
		lifted_loaf=false
		baker_pause=0.
		return
	var elapsed:float=maxf(0.,land.feed_age-1.61-baker_pause)
	var turn:=int(elapsed/6.)
	var beat:=fmod(elapsed,6.)
	var draw:=smoothstep(.76,1.53,beat)
	var carry:=smoothstep(1.50,2.49,beat)
	var returning:=smoothstep(3.05,4.72,beat)
	var work:=carry*(1.-returning)
	var insertion:=smoothstep(0.,.66,beat)*(1.-draw)
	var lead:=Vector3(-3.04+.78*insertion,1.155,-2.03)
	var transfer:=bakery.to_local(land.festival.first_loaf.global_position)
	if turn>0:transfer=Vector3(-2.47,1.47,.25)
	# Turning the board in an arc keeps the hot loaf clear of the stone jamb.
	var inter:=Vector3(-3.56,1.26,-2.03)
	var path:=lead.lerp(inter,draw*(1.-returning))
	path=path.bezier_interpolate(Vector3(-4.13,1.32,-1.88),Vector3(-4.48,1.43,transfer.z-.35),transfer,work)
	var direction:=Vector3.RIGHT.slerp(Vector3(-.31,0,.951).normalized(),work)
	var draw_clear:=smoothstep(2.49,2.87,beat)*(1.-returning)
	path-=direction*.31*draw_clear
	path.y+=.045*draw_clear
	var tip_at:=Vector3(0,.03,.77)
	var up:=Vector3.UP
	var pose:=Basis(up.cross(direction),up,direction).rotated(up.cross(direction),.081*sin(PI*work)-.048*insertion)
	var center:=path-pose*tip_at
	shop.peel.global_transform=bakery.global_transform*Transform3D(pose,center)
	var stride:=sin(work*PI*4.)*sin(PI*work)
	# The operator's shoulders stay behind the butt of the paddle. Feet turn
	# last, so the bread stays above the oven ledge throughout the withdrawal.
	baker.position=path-direction*(1.16-.15*insertion)-Vector3.UP*(path.y-.052)
	baker.position+=Vector3(-.06,.024*absf(stride),.10*insertion)
	baker.rotation.y=atan2(direction.x,direction.z)
	baker.rotation.x=.083*insertion-.056*sin(PI*draw)
	baker.rotation.z=.037*stride
	baker.get_node("LegL").rotation.x=.41*stride
	baker.get_node("LegR").rotation.x=-.41*stride
	# Dough is parented to the actor for archive visibility. Restore the peel's
	# world transform after the actor moves.
	shop.peel.global_transform=bakery.global_transform*Transform3D(pose,center)
	before_rest=Transform3D(pose,center)
	peel_loaded=beat>=.62 and beat<2.49
	draw_peel(shop)
	shop.peel_loaf.visible=beat>=.62 and beat<2.49
	lifted_loaf=turn>0 or beat>=2.49
	land.festival.first_loaf.visible=lifted_loaf
	var customer=land.festival.bread_receiver
	var greeting:=smoothstep(1.87,2.47,beat)*(1.-smoothstep(3.19,4.04,beat))
	var baker_eyes:Vector3=shop.baker_features.head.global_position
	var neighbour_eyes:Vector3=customer.face.head.global_position
	var board:Vector3=shop.peel_loaf.global_position
	shop.baker_features.watch(baker,board.lerp(neighbour_eyes,greeting),land.feed_age,greeting)
	customer.face.watch(customer.wearer,board.lerp(baker_eyes,greeting),land.feed_age,.30+.62*greeting)
	# Lunch service starts with the delivered loaf, then the shelf gradually fills.
	for i in shop.bread_tray.get_child_count():
		shop.bread_tray.get_child(i).visible=i<mini(6,maxi(0,turn-1)+(1 if turn>0 and beat>=2.49 else 0))

func draw_peel(shop)->void:
	var actor:Node3D=shop.baker
	var listening:=smoothstep(0.,1.,baker_listen)
	var posed:=before_rest
	if listening>0.:
		# Resolve after the actor has turned towards the visitor. An empty peel
		# stands on its blade. A loaded peel remains level at the near hip.
		var direction:=Vector3(-.22,0,-.98).normalized() if peel_loaded else Vector3(0,-.98,-.20).normalized()
		var across:=Vector3.UP.cross(direction).normalized()
		var rest:=Transform3D(Basis(across,direction.cross(across),direction),Vector3(-.39,.91 if peel_loaded else 1.07,.14))
		var to_rack:=bakery.global_transform.affine_inverse()*actor.global_transform*rest
		posed=before_rest.interpolate_with(to_rack,listening)
	shop.peel.global_transform=bakery.global_transform*posed
	baker_grips[0].reach(posed*Vector3(0,0,.12),posed.basis.z)
	var back:=posed*Vector3(0,0,-.25)
	var relaxed:=bakery.to_local(actor.to_global(Vector3(.34,.72,.18)))
	baker_grips[1].reach(back.lerp(relaxed,listening),posed.basis.z)
	baker_grips[1].visible=listening<.995
	var arm:Node3D=actor.get_node("ArmR")
	arm.visible=not baker_grips[1].visible
	if listening>.0:arm.rotation=Vector3(-.32,0.,.11)
