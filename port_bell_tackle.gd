extends Node3D

# The fixed block takes the crown line. Its other end stays in the porter's hands.
var art := preload("res://workshop.gd").new()
var crown_line: MeshInstance3D
var haul_line: MeshInstance3D
var haul_tail: MeshInstance3D
const Grip=preload("res://port_haul_grip.gd")
var right_grip:Grip
var left_grip:Grip
var hand_span: MeshInstance3D
var free_tail: MeshInstance3D
var cord:=ShaderMaterial.new()
var bell_pull: MeshInstance3D
var pull_end: MeshInstance3D
var grip_knot: MeshInstance3D
var return_line: MeshInstance3D
var bottom_block: Node3D
var wheel: Node3D
var landed: Vector3
var landing_angle: Vector3
var elapsed := 0.0
const STANCE:=Vector3(-1.59,0,-1.03)
const CLEAT:=Vector3(-.94,.90,-.77)
var turns:Array[MeshInstance3D]=[]
var knots:=PackedVector3Array()
const DURATION := 3.75
const BLOCK := Vector3(-.12,4.37,0)

func _ready() -> void:
	cord.shader=preload("res://port_crane_hemp.gdshader")
	wheel = art.group(self,BLOCK)
	art.cyl(wheel,Vector3.ZERO,.18,.18,.12,"#9b7341").rotation.z = PI*.5
	for i in 3:
		var spoke := art.box(wheel,Vector3(-.073,0,0),Vector3(.025,.31,.035),"#dfb663")
		spoke.rotation.x = i*PI/3.
	bottom_block = art.group(self)
	art.cyl(bottom_block,Vector3.ZERO,.104,.104,.115,"#94734b").rotation.z = PI*.5
	for side in [-1.,1.]:
		art.beam(bottom_block,Vector3(side*.075,.035,0),Vector3(side*.075,-.105,0),.03,"#57493a")
	return_line = line(.029)
	crown_line = line(.032)
	haul_line = line(.043)
	hand_span=line(.043)
	free_tail=line(.039)
	haul_tail = line(.043)
	bell_pull = line(.026)
	pull_end = line(.026)
	# The rope is belayed before the operator picks up the separate clapper pull.
	var post:=art.cyl(self,Vector3(CLEAT.x,.40,CLEAT.z),.095,.085,.80,"#74583c",12)
	var foot_mount:=art.cyl(self,post.position-Vector3.UP*.34,.16,.15,.11,"#475958",12)
	art.box(self,Vector3(CLEAT.x,.765,CLEAT.z),Vector3(.24,.07,.22),"#797e68")
	art.beam(self,CLEAT+Vector3(-.19,.032,0),CLEAT+Vector3(.19,.032,0),.046,"#c4a16c")
	for side:float in [-1.,1.]:
		art.beam(self,CLEAT+Vector3(side*.15,.02,0),CLEAT+Vector3(side*.09,-.075,0),.046,"#856a45")
		art.ball(self,CLEAT+Vector3(side*.19,.032,0),Vector3(.097,.101,.10),"#9c855e")
	art.cyl(self,foot_mount.position+Vector3.UP*.12,.105,.108,.07,"#636b5a",12)
	for i in 19:
		var u:=float(i)/18.
		var angle:=u*TAU*1.5
		knots.append(CLEAT+Vector3(sin(angle)*.178,-.031+.056*u,cos(angle)*.069))
		if i>0:
			var turn:=line(.029)
			stretch(turn,knots[i-1],knots[i])
			turn.hide()
			turns.append(turn)
	grip_knot=art.ball(self,Vector3.ZERO,Vector3(.09,.105,.09),"#98754a")
	hide()

func line(radius:float) -> MeshInstance3D:
	var strand:=art.cyl(self,Vector3.ZERO,radius,radius,1.,"#c3a06a",10)
	strand.material_override=cord
	return strand

func stretch(strand:Node3D, a:Vector3, b:Vector3) -> void:
	var span := b-a
	strand.position = (a+b)*.5
	strand.scale.y = maxf(.005,span.length())
	if span.length_squared()>.0001:
		strand.quaternion = Quaternion(Vector3.UP,span.normalized())

func start(bell:Node3D) -> void:
	landed = to_local(bell.global_position)
	landing_angle = bell.rotation
	elapsed = 0.
	show()

func draw_haul(hand:Vector3,slack:float)->void:
	var lead:=BLOCK+Vector3.LEFT*.15
	var bend:=lead.lerp(hand,.67)+Vector3(.05,-.28,-.14)*slack
	stretch(haul_line,lead,bend)
	stretch(haul_tail,bend,hand)

func wait_at_block(worker:Node3D) -> void:
	worker.global_position=to_global(STANCE)
	worker.rotation=Vector3(0,.92,0)
	worker.get_node("ArmL").rotation=Vector3(-.25,0,.12)
	worker.get_node("ArmR").rotation=Vector3(-.35,0,-.10)
	worker.show()

# The rigger watches from outside the landing circle, then reaches for the
# tackle once the bell has settled. A miss leaves the rigger watching the hook.
func watch_load(worker:Node3D,load_point:Vector3,anticipation:float,settling:float,dt:float)->void:
	var point:=to_local(load_point)-STANCE
	var turn:=atan2(point.x,point.z)
	var turn_weight:=1.-exp(-dt*6.)
	worker.rotation.y=lerp_angle(worker.rotation.y,turn,turn_weight)
	worker.rotation.x=lerpf(worker.rotation.x,-.08*anticipation+.14*settling,turn_weight)
	var right:=worker.get_node("ArmR") as Node3D
	var left:=worker.get_node("ArmL") as Node3D
	right.rotation.x=lerpf(right.rotation.x,-.34-.70*anticipation-1.4*settling,turn_weight)
	left.rotation.x=lerpf(left.rotation.x,-.27-.38*anticipation-1.65*settling,turn_weight)
	right.rotation.z=lerpf(-.13,-.33,anticipation)*(1.-settling)
	left.rotation.z=.12*(1.-settling)

func hands(worker:Node3D, pull:float) -> Vector3:
	worker.show()
	worker.global_position = to_global(STANCE)
	worker.position+=Vector3(-.16*pull,-.06*pull,-.08*pull)
	worker.rotation = Vector3(.10-.32*pull,1.10,.06*pull)
	worker.get_node("LegL").rotation.x = -.12*pull
	worker.get_node("LegR").rotation.x = .14*pull
	worker.get_node("ArmR").rotation.x = -2.35+pull*1.65
	worker.get_node("ArmL").rotation.x = -1.75+pull*1.43
	worker.get_node("ArmL").rotation.z = -.53
	worker.get_node("ArmR").rotation.z = .49
	return to_local(worker.get_node("ArmR").to_global(Vector3(0,-.49,0)))

func lift(dt:float,bell:Node3D,worker:Node3D) -> bool:
	elapsed += dt
	var first := smoothstep(.58,1.27,elapsed)
	var second := smoothstep(1.56,2.27,elapsed)
	var last := smoothstep(2.47,3.06,elapsed)
	var rise := first*.36+second*.38+last*.26
	var settle := smoothstep(2.85,DURATION,elapsed)
	var point := landed.lerp(Vector3.UP*2.83,rise)
	point.y += .075*(rise-settle)
	bell.global_position = to_global(point)
	bell.rotation = landing_angle*(1.-rise)
	bell.rotation.z += .028*sin(rise*TAU*1.5)*sin(PI*rise)
	var effort := first-smoothstep(1.27,1.56,elapsed)+second-smoothstep(2.27,2.47,elapsed)+last
	effort*=1.-smoothstep(3.06,3.68,elapsed)
	var hand := hands(worker,effort)
	var lash := smoothstep(3.06,3.61,elapsed)
	var cleat:=knots[0]
	var wrap:=smoothstep(3.17,3.66,elapsed)
	var index:=minf(wrap*turns.size(),turns.size()-.001)
	var tail:=knots[floori(index)].lerp(knots[floori(index)+1],fmod(index,1.))
	for i in turns.size():turns[i].visible=i<index
	var crown := to_local(bell.to_global(Vector3.UP*1.44))
	var hook := BLOCK.lerp(crown+Vector3.UP*.10,smoothstep(0.,.48,elapsed))
	bottom_block.position=hook
	stretch(return_line,BLOCK+Vector3.BACK*.17,hook+Vector3.BACK*.07)
	stretch(crown_line,BLOCK,hook+Vector3.FORWARD*.07)
	var grip_change:=sin(PI*smoothstep(1.27,1.56,elapsed))+sin(PI*smoothstep(2.27,2.47,elapsed))
	fit_worker(worker)
	right_grip.show()
	left_grip.show()
	worker.get_node("ArmR").hide()
	worker.get_node("ArmL").hide()
	var lead:=BLOCK+Vector3.LEFT*.15
	var axis:=(lead-(STANCE+Vector3(.43,1.12,.40))).normalized()
	var clasp:=STANCE+Vector3(.43,1.21,.40)-axis*.42*effort
	var upper:=right_grip.reach(clasp.lerp(cleat,lash).lerp(hand,smoothstep(3.56,DURATION,elapsed)),axis)
	var lower:=left_grip.reach((clasp-axis*(.25+.11*grip_change)).lerp(tail,lash),axis)
	lower=lower.lerp(tail,lash)
	upper=upper.lerp(cleat,lash)
	draw_haul(upper,(1.-smoothstep(.12,.58,elapsed))+.55*grip_change+.40*lash)
	hand_span.visible=lash<.99
	free_tail.visible=hand_span.visible
	stretch(hand_span,upper,lower)
	stretch(free_tail,lower,lower+Vector3(-.13-.16*grip_change,-.68+.13*effort,-.09))
	wheel.rotation.x = -rise*9.
	var take:=smoothstep(3.06,3.65,elapsed)
	draw_pull(bell,worker,0.,take)
	return elapsed>=DURATION

func fit_worker(worker:Node3D)->void:
	if not right_grip:
		right_grip=Grip.new()
		left_grip=Grip.new()
		add_child(right_grip)
		add_child(left_grip)
		right_grip.fit(worker.get_node("ArmR"),1.)
		left_grip.fit(worker.get_node("ArmL"),-1.)

func mounted(bell:Node3D,worker:Node3D,beat:float) -> void:
	show()
	var crown:=to_local(bell.to_global(Vector3.UP*1.44))
	bottom_block.position=crown+Vector3.UP*.10
	stretch(return_line,BLOCK+Vector3.BACK*.17,bottom_block.position+Vector3.BACK*.07)
	fit_worker(worker)
	right_grip.show()
	left_grip.hide()
	worker.get_node("ArmR").hide()
	worker.get_node("ArmL").show()
	hand_span.hide()
	free_tail.hide()
	draw_haul(knots[0],.15)
	for turn in turns:turn.show()
	hands(worker,beat)
	stretch(crown_line,BLOCK,bottom_block.position+Vector3.FORWARD*.07)
	draw_pull(bell,worker,beat,1.,true)

func draw_pull(bell:Node3D,worker:Node3D,beat:float,take:float,holding:=false)->void:
	bell_pull.visible=take>.001
	pull_end.visible=bell_pull.visible
	grip_knot.visible=bell_pull.visible
	if not bell_pull.visible:return
	var tongue:Node3D=bell.get("tongue")
	var start_point:=to_local(tongue.to_global(Vector3.DOWN*.88))
	var hand:=to_local(worker.get_node("ArmR").to_global(Vector3(0,-.49,0)))
	var droop:=Vector3.DOWN*.19*(1.-beat)*take
	if holding:
		var incoming:=(start_point-hand)*.42+droop
		hand=right_grip.reach(hand,incoming)
	var end_point:=start_point.lerp(hand,take)
	var bend:=start_point.lerp(end_point,.58)+droop
	stretch(bell_pull,start_point,bend)
	stretch(pull_end,bend,end_point)
	grip_knot.position=end_point
