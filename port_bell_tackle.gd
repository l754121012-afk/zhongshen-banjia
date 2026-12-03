extends Node3D

# The fixed block takes the crown line. Its other end stays in the porter's hands.
var art := preload("res://workshop.gd").new()
var crown_line: MeshInstance3D
var haul_line: MeshInstance3D
var haul_tail: MeshInstance3D
var bell_pull: MeshInstance3D
var pull_end: MeshInstance3D
var grip_knot: MeshInstance3D
var return_line: MeshInstance3D
var bottom_block: Node3D
var wheel: Node3D
var landed: Vector3
var landing_angle: Vector3
var elapsed := 0.0
const DURATION := 3.75
const BLOCK := Vector3(-.12,4.37,0)

func _ready() -> void:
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
	haul_line = line(.028)
	haul_tail = line(.028)
	bell_pull = line(.026)
	pull_end = line(.026)
	grip_knot=art.ball(self,Vector3.ZERO,Vector3(.09,.105,.09),"#98754a")
	hide()

func line(radius:float) -> MeshInstance3D:
	return art.cyl(self,Vector3.ZERO,radius,radius,1.,"#c3a06a",8)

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
	worker.global_position=to_global(Vector3(-1.12,0,-.76))
	worker.rotation=Vector3(0,.92,0)
	worker.get_node("ArmL").rotation=Vector3(-.25,0,.12)
	worker.get_node("ArmR").rotation=Vector3(-.35,0,-.10)
	worker.show()

func hands(worker:Node3D, pull:float) -> Vector3:
	worker.show()
	worker.global_position = to_global(Vector3(-1.12,0,-.76))
	worker.rotation = Vector3(.04-.11*pull,.92,.025*pull)
	worker.get_node("LegL").rotation.x = -.12*pull
	worker.get_node("LegR").rotation.x = .14*pull
	worker.get_node("ArmR").rotation.x = -2.35+pull*1.65
	worker.get_node("ArmL").rotation.x = -2.28+pull*1.42
	worker.get_node("ArmL").rotation.z = .54
	worker.get_node("ArmR").rotation.z = -.46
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
	var cleat := Vector3(-.13,1.,-1.47)
	hand=hand.lerp(cleat,lash)
	var crown := to_local(bell.to_global(Vector3.UP*1.44))
	var hook := BLOCK.lerp(crown+Vector3.UP*.10,smoothstep(0.,.48,elapsed))
	bottom_block.position=hook
	stretch(return_line,BLOCK+Vector3.BACK*.17,hook+Vector3.BACK*.07)
	stretch(crown_line,BLOCK,hook+Vector3.FORWARD*.07)
	var grip_change:=sin(PI*smoothstep(1.27,1.56,elapsed))+sin(PI*smoothstep(2.27,2.47,elapsed))
	draw_haul(hand,(1.-smoothstep(.12,.58,elapsed))+.80*grip_change+.44*lash)
	wheel.rotation.x = -rise*9.
	var take:=smoothstep(3.06,3.65,elapsed)
	draw_pull(bell,worker,0.,take)
	return elapsed>=DURATION

func mounted(bell:Node3D,worker:Node3D,beat:float) -> void:
	show()
	var crown:=to_local(bell.to_global(Vector3.UP*1.44))
	bottom_block.position=crown+Vector3.UP*.10
	stretch(return_line,BLOCK+Vector3.BACK*.17,bottom_block.position+Vector3.BACK*.07)
	draw_haul(Vector3(-.13,1.,-1.47),.44)
	hands(worker,beat)
	stretch(crown_line,BLOCK,bottom_block.position+Vector3.FORWARD*.07)
	draw_pull(bell,worker,beat,1.)

func draw_pull(bell:Node3D,worker:Node3D,beat:float,take:float)->void:
	bell_pull.visible=take>.001
	pull_end.visible=bell_pull.visible
	grip_knot.visible=bell_pull.visible
	if not bell_pull.visible:return
	var tongue:Node3D=bell.get("tongue")
	var start_point:=to_local(tongue.to_global(Vector3.DOWN*.88))
	var hand:=to_local(worker.get_node("ArmR").to_global(Vector3(0,-.49,0)))
	var end_point:=start_point.lerp(hand,take)
	var bend:=start_point.lerp(end_point,.58)+Vector3.DOWN*.19*(1.-beat)*take
	stretch(bell_pull,start_point,bend)
	stretch(pull_end,bend,end_point)
	grip_knot.position=end_point
