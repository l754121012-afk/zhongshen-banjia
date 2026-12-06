extends Node3D

# Each truck shares three short-lived dirt volumes and a single draw for gravel.
# They remain in road coordinates so a stationary truck leaves no moving trail.
const LIFE:=.48
const GRIT_TIME:=.30
const LIMIT:=34.
var clouds:Array[MeshInstance3D]=[]
var ages:=[LIFE,LIFE,LIFE]
var origins:=[Vector3.ZERO,Vector3.ZERO,Vector3.ZERO]
var tossed:=[Vector3.ZERO,Vector3.ZERO,Vector3.ZERO]
var strengths:=[0.,0.,0.]
var grit:=MultiMesh.new()
var last:=0
var distance:=0.
var right:=true

func build(art)->void:
	var shade:=ShaderMaterial.new()
	shade.shader=preload("res://wheel_dust.gdshader")
	for i in 3:
		var cloud:MeshInstance3D=art.ball(self,Vector3.ZERO,Vector3.ONE*.15,"#b3a077",true)
		cloud.material_override=shade
		cloud.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		cloud.hide();clouds.append(cloud)
	var chip:=SphereMesh.new()
	chip.radial_segments=5;chip.rings=1
	chip.material=art.material("#927958")
	grit.transform_format=MultiMesh.TRANSFORM_3D
	grit.mesh=chip;grit.instance_count=6;grit.visible_instance_count=0
	var grains:=MultiMeshInstance3D.new()
	grains.multimesh=grit
	grains.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(grains)
	hide()

func roll(job,truck:Node3D,at:Vector2,pace:float,dt:float)->void:
	var range_squared:float=at.distance_squared_to(job.pos)
	if range_squared>LIMIT*LIMIT:
		if visible:
			for i in 3:ages[i]=LIFE;clouds[i].hide()
			grit.visible_instance_count=0;distance=0.;hide()
		return
	if not visible:show()
	var lateral:float=job.land.road_dist(at)
	# Wet wheel paths emerge at a slant on the existing ford; quay paving holds no loose soil.
	var ford_x:float=381.+(at.y-job.land.center(at.x))*.51+sin((at.y-job.land.center(at.x))*.33)*1.4
	var dry:=smoothstep(3.2,6.6,absf(at.x-ford_x))*(1.-smoothstep(1493.,1525.,at.x))
	var loose:=smoothstep(1.95,4.35,lateral)
	var power:=smoothstep(1.35,6.25,pace)*dry*(.48+.52*loose)
	var view_fade:=1.-smoothstep(22.,LIMIT,sqrt(range_squared))
	emit_trail(truck,pace,dt,power,view_fade,job.land.surface)

func emit_trail(truck:Node3D,pace:float,dt:float,power:float,view_fade:float,ground:Callable)->void:
	show()
	if power>.02:
		distance+=pace*dt
		if distance>lerpf(1.36,.77,power):
			distance=0.
			var side:=1. if right else -1.
			right=not right
			var wheel:=truck.to_global(Vector3(-2.16,0.,side*1.36))
			var contact:Vector3=ground.call(Vector2(wheel.x,wheel.z))
			origins[last]=contact+Vector3.UP*.055
			var basis3:=truck.global_basis.orthonormalized()
			tossed[last]=-basis3.x*.77+basis3.z*side*.36
			ages[last]=0.;strengths[last]=power
			last=(last+1)%3
	else:distance=0.
	var stones:=0
	for i in 3:
		if ages[i]>=LIFE:continue
		ages[i]=minf(ages[i]+dt,LIFE)
		var age:float=ages[i];var u:=age/LIFE
		if u>=1.:
			clouds[i].hide()
			continue
		var force:float=strengths[i]
		var drift:Vector3=tossed[i]
		clouds[i].position=origins[i]+drift*age+Vector3.UP*(.09+.27*force)*age
		clouds[i].scale=Vector3(.48,.24,.37)*(.47+.69*u)*(.70+.48*force)
		clouds[i].set_instance_shader_parameter("density",.30*force*view_fade*smoothstep(0.,.13,u)*(1.-u)*(1.-u))
		clouds[i].show()
		if age<GRIT_TIME and force>.32:
			var bounce:=maxf(0.,(1.8*age-5.8*age*age)*force)
			for j in 2:
				var spread:=.87+.27*j
				var flying:Vector3=origins[i]+drift*(age*spread*1.6)+Vector3.UP*(bounce*spread)
				var radius:=.064*force*view_fade*(1.-smoothstep(.19,GRIT_TIME,age))
				grit.set_instance_transform(stones,Transform3D(Basis.IDENTITY.scaled(Vector3(1.,.75,.88)*radius),flying))
				stones+=1
	grit.visible_instance_count=stones
