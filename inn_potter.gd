extends Node3D

# The doorstep is on the lodge side of the road, west of the breakfast table.
const DOOR:=Vector2(.8,10.5)
const VERGE:=Vector2(.8,7.8)
var worker:Node3D
var bowl:Node3D
var lamp:Node3D
var table:Node3D
var morsel:Node3D
var loaf:MeshInstance3D
var serve_age:=-1.
var working_left:=preload("res://inn_serving_hand.gd").new()
var working_right:=preload("res://inn_serving_hand.gd").new()
var broth:ShaderMaterial
var setting_from:=Vector3.ZERO
var food_sound:AudioStreamPlayer3D
var crumb_finish:ShaderMaterial
var serve_origin:=Vector3.ZERO
var depart_angle:=0.
var plated:=false
var returning_from_table:=false
var table_exit:=Vector2.ZERO
var service_view:=-1.
var view_weight:=0.
var driver_left:=false
var service_side:=0.
var art:=preload("res://workshop.gd").new()
var expression:=preload("res://speaker_pose.gd").new()
var portrait:=preload("res://inn_potter_portrait.gd").new()
var land
var greeting:=-1.
var armed:=true
var clock:=0.

func build(map)->void:
	land=map
	position=land.surface(DOOR)
	worker=art.courier(self,true)
	preload("res://kiln_commuter.gd").new().dress(worker)
	expression.bind(worker,1.7)
	portrait.fit(worker,expression)
	worker.scale=Vector3.ONE*1.12
	worker.rotation.y=PI
	bowl=make_bowl(self)
	bowl.position=Vector3(-.07,-.53,.235)
	working_left.fit(worker,-1.)
	working_right.fit(worker,1.)
	worker.get_node("ArmL").hide()
	worker.get_node("ArmR").hide()
	# The dry wick and the arched ceramic openings carry into daylight.
	table=art.group(self,Vector3(.62,0,-.47))
	var board:=art.box(table,Vector3.UP*.78,Vector3(2.12,.12,.84),"#936c4e")
	var table_finish:=ShaderMaterial.new()
	table_finish.shader=preload("res://inn_serving_table.gdshader")
	table_finish.set_shader_parameter("oak_scan",preload("res://art/westwind_timber.jpg"))
	board.material_override=table_finish
	for x in [-.86,.86]:
		for z in [-.27,.27]:
			art.box(table,Vector3(x,.38,z),Vector3(.09,.76,.09),"#785641")
	var runner:=art.box(table,Vector3(0,.853,0),Vector3(.44,.018,.79),"#526f75")
	var linen:=table_finish.duplicate() as ShaderMaterial
	linen.set_shader_parameter("cloth",true)
	runner.material_override=linen
	var hem:=art.box(table,Vector3(0,.77,-.405),Vector3(.44,.17,.015),"#526f75")
	hem.material_override=linen
	lamp=preload("res://votive_lamp.gd").build(table,Vector3(.07,.865,0),art)
	lamp.scale=Vector3.ONE*.36
	lamp.position=Vector3(.90,.865,.23)
	morsel=preload("res://inn_bread_piece.gd").new().make(self)
	crumb_finish=(morsel.get_child(0) as MeshInstance3D).material_override as ShaderMaterial
	morsel.hide()
	food_sound=AudioStreamPlayer3D.new()
	food_sound.unit_size=3.
	food_sound.max_distance=14.
	add_child(food_sound)
	pose(0.,DOOR+Vector2(0,-32))
	arrange_delivered_basket.call_deferred()

func arrange_delivered_basket()->void:
	var basket:Node3D=land.get_parent().inn_table
	if is_instance_valid(basket):arrange(basket)

func arrange(basket:Node3D)->void:
	basket.global_position=table.to_global(Vector3(-.65,.85,.20))
	basket.scale=Vector3.ONE*.74
	basket.rotation.y=2.75
	loaf=basket.get_node("SharingLoaf") as MeshInstance3D
	if plated:break_loaf()

func serve(basket:Node3D)->void:
	if plated or serve_age>=0.:return
	arrange(basket)
	serve_origin=worker.global_position
	depart_angle=worker.rotation.y
	serve_age=0.
	service_view=0.;driver_left=false
	service_side=clear_table_view(land.get_parent().truck)
	greeting=-1.;armed=false

func break_loaf()->void:
	if not is_instance_valid(loaf):return
	var bread=preload("res://inn_breakfast_loaf.gd")
	loaf.mesh=bread.bread_mesh(bread.Portion.OPEN_LOAF)

func set_place()->void:
	plated=true;serve_age=-1.
	crumb_finish.set_shader_parameter("dipped",1.)
	break_loaf()
	if bowl.get_parent()!=table:bowl.reparent(table,false)
	bowl.position=Vector3(.24,.87,-.12);bowl.rotation=Vector3.ZERO
	if morsel.get_parent()!=bowl:morsel.reparent(bowl,false)
	morsel.position=Vector3(.020,.188,-.006);morsel.rotation=Vector3(-.28,-.30,.16);morsel.show()

func plate_breakfast(dt:float)->void:
	serve_age+=dt
	var t:=serve_age
	var pickup:=table.global_position+Vector3(-.14,0.,.52)
	var show_piece:=pickup+Vector3(.30,0.,.02)
	var doorstep:=table.global_position+Vector3(.43,0.,.49)
	var path:=serve_origin.lerp(pickup,smoothstep(0.,1.55,t)).lerp(show_piece,smoothstep(1.89,2.54,t)).lerp(doorstep,smoothstep(3.32,5.45,t))
	worker.global_position=land.surface(Vector2(path.x,path.z))
	worker.rotation.y=lerp_angle(depart_angle,-2.81,smoothstep(0.,1.35,t))
	worker.rotation.y=lerp_angle(worker.rotation.y,-3.10,smoothstep(1.86,2.44,t))
	worker.rotation.y=lerp_angle(worker.rotation.y,2.47,smoothstep(3.32,3.90,t)*(1.-smoothstep(4.96,5.52,t)))
	worker.rotation.y=lerp_angle(worker.rotation.y,2.96,smoothstep(5.0,5.55,t))
	var steps:=sin(smoothstep(0.,1.7,t)*TAU*2.)+sin(smoothstep(3.30,5.45,t)*TAU*2.)
	worker.get_node("LegL").rotation.x=.33*steps
	worker.get_node("LegR").rotation.x=-.33*steps
	var reach:=smoothstep(1.28,1.89,t)*(1.-smoothstep(2.6,3.15,t))
	var inspect_piece:=smoothstep(1.84,2.12,t)*(1.-smoothstep(2.65,3.04,t))
	var joy:=smoothstep(1.96,2.35,t)*(1.-smoothstep(3.55,4.25,t))
	var nod:=smoothstep(2.29,2.56,t)*(1.-smoothstep(2.57,2.97,t))
	var gaze:=Vector2(.28*reach-.51*joy,.22*reach-.24*inspect_piece+.27*nod-.08*joy)
	expression.perform(dt,clock,gaze,.37+.59*joy,false)
	portrait.animate(expression,joy)
	# The rim sits below the left thumb, leaving the portion visible from the cab.
	var nest:=Vector3(-.21,1.01,.47)
	var offer:=smoothstep(2.92,3.48,t)*(1.-smoothstep(4.90,5.52,t))
	nest+=Vector3(-.065,.105,.065)*offer
	if t<=5.05:setting_from=worker.to_global(nest)
	var settling:=smoothstep(5.05,5.94,t)
	var tray:=table.to_global(Vector3(.24,.87,-.12))
	bowl.global_position=worker.to_global(nest) if t<=5.05 else setting_from.lerp(tray,settling)
	bowl.global_basis=Basis.IDENTITY
	bowl.scale=Vector3.ONE*1.05
	var lift_bread:=smoothstep(1.89,2.32,t)
	var dip:=smoothstep(2.44,3.03,t)
	var heel:=morsel.get_child(0) as MeshInstance3D
	var attached:=loaf.global_transform*heel.transform.affine_inverse()
	var bread_start:=attached.origin
	var display:=worker.to_global(Vector3(.30,1.36,.53))
	var onto:=bowl.to_global(Vector3(.020,.188,-.006))
	crumb_finish.set_shader_parameter("dipped",smoothstep(.80,1.,dip))
	var crumb:=bread_start.lerp(display,lift_bread).lerp(onto,dip)
	crumb.y+=.068*sin(PI*dip)
	if t>=1.89:
		if not morsel.visible:break_loaf()
		morsel.show()
		morsel.global_position=crumb
		var shown:=Basis.from_euler(Vector3(-.12,depart_angle+.7,-.22))
		var meal_basis:=bowl.global_basis*Basis.from_euler(Vector3(-.28,-.30,.16))
		var rotation_basis:=attached.basis.orthonormalized().slerp(shown,lift_bread).slerp(meal_basis.orthonormalized(),dip)
		var piece_scale:=attached.basis.get_scale().lerp(Vector3.ONE,lift_bread).lerp(meal_basis.get_scale(),dip)
		morsel.global_basis=rotation_basis.scaled_local(piece_scale)
	# Touch before the loaf tears, carry the same contact through the dip, then
	# change from a pinch to a brace on the opposite side of the bowl.
	var approach:=smoothstep(.72,1.78,t)
	var release:=smoothstep(3.02,3.51,t)
	var left_support:=worker.to_local(bowl.global_position)+Vector3(-.14,.04,-.025)
	var right_support:=worker.to_local(bowl.global_position)+Vector3(.20,.07,-.05)
	var pinch:=worker.to_local(crumb)+Vector3(.085,.020,-.034)
	var hand:=Vector3(.40,.82,.24).lerp(pinch,approach).lerp(right_support,release)
	var clear:=smoothstep(5.88,6.14,t)
	working_right.reach(hand.lerp(Vector3(.40,.72,.13),clear),(.32+.68*smoothstep(1.62,1.88,t))*(1.-release)+.55*release,-.49+.66*release,-.12)
	working_left.reach(left_support.lerp(Vector3(-.40,.72,.13),clear),.63-.50*clear,.44,-.12)
	broth.set_shader_parameter("contact",smoothstep(2.85,3.04,t)*(1.-smoothstep(3.18,4.15,t)))
	broth.set_shader_parameter("seconds",maxf(0.,t-2.85))
	if t>=1.89 and t-dt<1.89:play_contact(preload("res://audio/inn_bread_tear.wav"),crumb,-11.)
	if t>=3.03 and t-dt<3.03:play_contact(preload("res://audio/inn_broth_dip.wav"),onto,-13.)
	if t>=5.94 and t-dt<5.94:play_contact(preload("res://audio/inn_bowl_set.wav"),tray,-11.)
	if t>=6.14:
		set_place()
		returning_from_table=true
		table_exit=Vector2(worker.global_position.x,worker.global_position.z)
		greeting=4.78

func play_contact(clip:AudioStream,point:Vector3,gain:float)->void:
	food_sound.global_position=point
	food_sound.stream=clip
	food_sound.volume_db=gain
	food_sound.play()

func make_bowl(hand:Node3D)->Node3D:
	var dish:=art.group(hand)
	var mesh:=SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var profile:=[Vector2(.08,.00),Vector2(.14,.015),Vector2(.16,.066),Vector2(.25,.15),Vector2(.29,.22),Vector2(.29,.25),Vector2(.266,.25),Vector2(.242,.19),Vector2(.18,.12),Vector2(.09,.085),Vector2(.0,.085)]
	for j in profile.size()-1:
		for i in 32:
			for v:Vector2i in [Vector2i(0,0),Vector2i(1,0),Vector2i(1,1),Vector2i(0,0),Vector2i(1,1),Vector2i(0,1)]:
				var t:float=TAU*(i+v.y)/32.
				var ring:Vector2=profile[j+v.x]
				var slope:Vector2=profile[j+1]-profile[j]
				mesh.set_normal(Vector3(sin(t)*slope.y,-slope.x,cos(t)*slope.y).normalized())
				mesh.set_color(Color("#c48660") if j<3 else (Color("#82aaa1") if j<5 else Color("#e1c397")))
				mesh.add_vertex(Vector3(ring.x*sin(t),ring.y,ring.x*cos(t)))
	var clay:=MeshInstance3D.new()
	clay.mesh=mesh.commit()
	var glaze:=ShaderMaterial.new()
	glaze.shader=preload("res://inn_celadon.gdshader")
	clay.material_override=glaze;dish.add_child(clay)
	var soup:=art.cyl(dish,Vector3(0,.168,0),.218,.221,.012,"#b95522",40)
	broth=ShaderMaterial.new()
	broth.shader=preload("res://inn_broth.gdshader")
	soup.material_override=broth
	for i in 3:
		var herb:=art.ball(dish,Vector3(-.107+i*.019,.178,.039+i*.013),Vector3(.066,.008,.034),"#647549")
		herb.rotation.y=.65+i*.92
	var steam:=MeshInstance3D.new()
	var veil:=QuadMesh.new()
	veil.size=Vector2(.48,.40)
	steam.mesh=veil
	var vapor:=ShaderMaterial.new()
	vapor.shader=preload("res://inn_breakfast_steam.gdshader")
	steam.material_override=vapor
	steam.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	dish.add_child(steam)
	steam.position=Vector3(0,.391,0)
	return dish

func pose(dt:float,driver:Vector2)->void:
	clock+=dt
	if service_view>=0.:
		service_view+=dt
		if service_view>7.45:service_view=-1.
	if serve_age>=0.:
		plate_breakfast(dt)
		return
	expression.perform(dt,clock,Vector2.ZERO,.42,false)
	portrait.animate(expression,0.)
	var distance:=driver.distance_to(DOOR)
	if distance>22.:armed=true
	if armed and distance<15.:
		greeting=0.;armed=false
	if greeting>=0.:
		greeting+=dt
		if greeting>=6.6:greeting=-1.;returning_from_table=false
	var walk:=smoothstep(.05,1.85,greeting)*(1.-smoothstep(4.7,6.55,greeting))
	var spot:=DOOR.lerp(VERGE,walk)
	if returning_from_table:spot=table_exit.lerp(DOOR,smoothstep(4.78,6.55,greeting))
	worker.global_position=land.surface(spot)
	var look:=atan2(driver.x-spot.x,driver.y-spot.y)
	var face:=lerp_angle(2.42,look,smoothstep(.05,.75,greeting)*(1.-smoothstep(4.45,6.5,greeting)))
	worker.rotation.y=lerp_angle(worker.rotation.y,face,1.-exp(-dt*7.))
	var wave:=smoothstep(.65,1.45,greeting)*(1.-smoothstep(3.6,4.45,greeting))
	var stride:=sin(walk*PI*3.)*sin(walk*PI)
	worker.get_node("LegL").rotation.x=.35*stride
	worker.get_node("LegR").rotation.x=-.35*stride
	var resting_right:=Vector3(.40,.72,.13)
	var wrist:=resting_right.lerp(Vector3(.52+.11*sin(greeting*8.),1.54+.04*cos(greeting*8.),.15),wave)
	working_right.reach(wrist,.12+.22*(1.-wave),.83*wave,-.27-1.40*wave)
	var breath:=.012*sin(clock*1.8)
	if not plated:
		var nest:=Vector3(-.21,1.01+breath,.47)
		bowl.global_position=worker.to_global(nest)
		bowl.global_basis=Basis.IDENTITY
		bowl.scale=Vector3.ONE*1.05
		working_left.reach(nest+Vector3(-.14,.04,-.025),.63,.44,-.12)
	else:
		working_left.reach(Vector3(-.40,.72+breath,.13),.13,.44,-.12)

# Pick one side for the whole gesture. A van parked diagonally can otherwise
# put its bed between the camera and the bowl halfway through the handoff.
func clear_table_view(van:Node3D)->float:
	var body:=AABB(Vector3(-3.26,-.05,-1.38),Vector3(6.75,2.80,2.76))
	var fewest:=100
	var chosen:=0.
	for side:float in [0.,.24,-.24,.44,-.44]:
		var blocked:=0
		for subject in [serve_origin,table.global_position+Vector3(-.14,0,.52),table.global_position+Vector3(.43,0,.49)]:
			var focus:Vector3=subject+Vector3.UP*1.27
			var from:=focus+Vector3(.40,1.04,-1.66).rotated(Vector3.UP,side)
			var across:=(from-focus).cross(Vector3.UP).normalized()
			for edge:float in [-.24,0.,.24]:
				var start:=from+across*edge
				if body.intersects_segment(van.to_local(start),van.to_local(focus))!=null:
					blocked+=1
		if blocked<fewest:
			fewest=blocked
			chosen=side
		if blocked==0:break
	return chosen

func frame_service(cam:Camera3D,dt:float,speed:float)->void:
	if service_view<0. and view_weight<=0.:return
	if absf(speed)>1.6 or Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP) or Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):driver_left=true
	var weight:=0.
	if service_view>=0. and not driver_left:
		weight=smoothstep(0.,.58,service_view)*(1.-smoothstep(6.46,7.38,service_view))
	view_weight=move_toward(view_weight,weight,dt*3.)
	if view_weight<=0.:return
	var focus:=worker.global_position+Vector3.UP*1.37
	if morsel.visible:
		focus=focus.lerp(morsel.global_position+Vector3.UP*.15,.40)
	var shown:=smoothstep(5.25,6.20,service_view)
	focus=focus.lerp(table.to_global(Vector3(.24,1.04,-.08)),shown*.81)
	# Look down along the basket first, then rise with the potter's gaze when
	# both hands present the glazed bowl. All points remain in the playable yard.
	var detail:=smoothstep(.66,1.52,service_view)*(1.-smoothstep(2.83,3.52,service_view))
	var hands:=bowl.global_position.lerp(working_right.palm.global_position,.53)
	focus=focus.lerp(hands+Vector3.UP*.13,detail*.84)
	var pickup_angle:=Vector3(.63,.85,-2.61).lerp(Vector3(.40,1.04,-1.66),detail)
	var offset:=pickup_angle.lerp(Vector3(.43,.83,-1.99),smoothstep(2.8,5.40,service_view))
	offset=offset.rotated(Vector3.UP,service_side)
	var angle:=Transform3D(Basis.looking_at(-offset,Vector3.UP),focus+offset)
	cam.global_transform=cam.global_transform.interpolate_with(angle,view_weight)
