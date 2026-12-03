extends Node3D

const Art=preload("res://workshop.gd")
var a:=Art.new()
var job
var token:Node3D
var pennant:Node3D
var plaque:MeshInstance3D
var coins:Node3D
var age:=-1.
var landing:=false
var first:=true
var ended:=false
var pose:=preload("res://speaker_pose.gd").new()
var coin_source := Vector3.ZERO
var coin_slots: Array[Vector3] = []
var coin_clink := AudioStreamPlayer3D.new()
var landed_coins := 0
var coins_settled := false
const DROP_TIME := .34
const DROP_GAP := .095

func build(n)->void:
	job=n
	token=a.group(job.worker.get_node("ArmL"),Vector3(0,-.49,.06))
	var ring:=a.ring(token,Vector3(0,-.07,0),.095,.019,"#a48149");ring.rotation.x=PI*.5
	var disk:=a.cyl(token,Vector3(0,-.20,0),.115,.115,.042,"#cf995b",18);disk.rotation.x=PI*.5
	a.box(token,Vector3(0,-.19,-.024),Vector3(.12,.017,.012),"#815a3c")
	token.visible=job.worker_aboard
	pennant=a.group(job.quay,Vector3(3.84,2.41,-.48))
	a.beam(pennant,Vector3(-.60,0,-.04),Vector3(.6,0,-.04),.043,"#bca17c")
	plaque=a.box(pennant,Vector3(0,-.37,0),Vector3(.88,.72,.075),"#ab644e")
	for x in [-.28,.28]:a.beam(pennant,Vector3(x,.08,-.07),Vector3(x,-.13,-.07),.018,"#cab180")
	for i in 3:a.box(pennant,Vector3((i-1)*.19,-.40,-.05),Vector3(.075,.21+.11*i,.023),"#e5c893")
	a.box(pennant,Vector3(0,-.65,-.05),Vector3(.63,.031,.022),"#d4b584")
	pennant.visible=job.worker_signed
	coins=a.group(job.boat,Vector3(-.63,.84,.28))
	for i in 3:
		var obol:=a.cyl(coins,Vector3(i*.095-.10,.027*i,0),.13,.13,.036,"#d9ae69",18);obol.rotation.z=.15*i
	for obol in coins.get_children():
		coin_slots.append(obol.position)
	coin_clink.stream=preload("res://audio/kiln_obol.wav")
	coin_clink.unit_size=6.
	coin_clink.volume_db=-9.
	coin_clink.max_distance=32.
	coins.add_child(coin_clink)
	coins.visible=job.worker_signed
	pose.bind(job.worker,1.05)

func begin(home:bool,first_time:bool)->void:
	age=0.;landing=home;first=first_time;ended=false
	token.show()
	if home:
		landed_coins=0
		coins_settled=false
		coin_source=token.global_position
		coins.show()
		for i in coin_slots.size():
			coins.get_child(i).hide()

func active()->bool:return age>=0. and not ended and first

func drop_fare()->void:
	if coins_settled:return
	for i in coin_slots.size():
		var u:=clampf((age-.12-i*DROP_GAP)/DROP_TIME,0.,1.)
		var coin:=coins.get_child(i) as Node3D
		if u<=0.:continue
		coin.show()
		var target:=coins.to_global(coin_slots[i])
		coin.global_position=coin_source.lerp(target,u)+Vector3.UP*(.21*sin(PI*u))
		coin.rotation=Vector3(.62*sin(u*TAU),0.,.15*i)
		if u>=1. and landed_coins==i:
			landed_coins+=1
			coin_clink.pitch_scale=.89+i*.13
			coin_clink.play()
	if age>.23:token.hide()
	coins_settled=landed_coins==coin_slots.size()

func tick(dt:float)->void:
	if age<0.:return
	age+=dt
	if not landing and job.worker.visible:
		job.worker.get_node("ArmL").rotation.x=-.47-.78*smoothstep(.0,.85,age)+.53*smoothstep(1.4,2.4,age)
		pose.perform(dt,age,Vector2(-.18,.06),.63,age<2.4)
	if landing:
		drop_fare()
		if age>=3.12:
			pennant.show();pennant.scale.y=.77+.23*smoothstep(3.12,3.64,age)
	if not first or absf(job.speed)>1.15 or job.chart.large or job.harbour_charter.visible:ended=true
	if active() and age<4.6:
		var focus:Vector3
		var off:Vector3
		if landing:
			var passenger:Node3D=job.worker if job.worker.visible else job.quay.local_worker
			focus=passenger.global_position+Vector3.UP*.82
			# Match the cut to the first planted heel. Keep the bell and canopy out of the sightline.
			if age<1.32:
				off=Vector3(.50,3.3,-3.35) if job.home_walk.deck.x>1.3 else Vector3(3.4,2.65,1.2)
			else:
				off=Vector3(1.50,3.8,1.65).lerp(Vector3(-1.1,3.4,-3.0),smoothstep(2.48,3.08,age))
		else:
			focus=job.worker.global_position+Vector3.UP*.87
			off=Vector3(2.65,1.42,-3.85)
		var view:=Transform3D(Basis.looking_at(-off,Vector3.UP),focus+off)
		var blend:=smoothstep(0.,.42,age)*(1.-smoothstep(3.68,4.53,age))
		job.cam.global_transform=job.cam.global_transform.interpolate_with(view,blend)
	if age>=4.6:
		age=-1.;ended=true
		if landing:pennant.scale.y=1.;pennant.show()

func subtitle()->String:
	if landing:return "给，船钱。" if age<1.42 else "明早路过客舍，我给你留个碗。"
	return "我还以为错过末班了。看，船钱我留着呢。" if age<2.3 else "送我去那三盏灯下面吧。"
