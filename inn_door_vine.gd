extends RefCounted

# Two climbing bougainvilleas rooted in the existing courtyard jars. Train the
# heavier stems up the outside of the service window and along the awning rail.
var twigs:=SurfaceTool.new()
var leaves:=SurfaceTool.new()
var rng:=RandomNumberGenerator.new()
var side:=1.
const BARK:=Color("#766447")
const LEAF_DARK:=Color("#365c42")
const LEAF_LIGHT:=Color("#759051")
const BRACT_DARK:=Color("#aa4154")
const BRACT_LIGHT:=Color("#e67b86")

func branch(a:Vector3,b:Vector3,r:float,tip:float)->void:
	var axis:=a.direction_to(b)
	if axis.is_zero_approx():return
	var u:=axis.cross(Vector3.FORWARD).normalized()
	var v:=axis.cross(u)
	for i in 6:
		var n:=u*cos(i*TAU/6.)+v*sin(i*TAU/6.)
		var m:=u*cos((i+1)*TAU/6.)+v*sin((i+1)*TAU/6.)
		for k in [0,1,2,0,2,3]:
			var norm:=n if k<2 else m
			twigs.set_normal(norm)
			twigs.set_color(BARK.lerp(Color("#a38860"),.21*norm.y+.25))
			twigs.add_vertex((a if k==0 or k==3 else b)+norm*(r if k==0 or k==3 else tip))

func petal(at:Vector3,along:Vector3,width:float,color:Color)->void:
	var forward:=along.normalized()
	var across:=forward.cross(Vector3.UP+Vector3(.13,0,.17)).normalized()*width
	var cup:=forward.cross(across.normalized())*width*.21
	# Fold along a raised midrib. The blade is widest near its shoulder and
	# rolls back at the sides; soft edge changes survive the close service shot.
	for part in 5:
		var a:=part/5.
		var b:=(part+1)/5.
		for half:float in [-1.,1.]:
			var ca:=at+along*a+cup*sin(a*PI)
			var cb:=at+along*b+cup*sin(b*PI)
			var rim_a:=at+along*a+across*half*pow(maxf(0.,sin(a*PI)),.83)*(.82+.32*a)
			var rim_b:=at+along*b+across*half*pow(maxf(0.,sin(b*PI)),.83)*(.82+.32*b)
			var n:=(cb-ca).cross(across*half).normalized()
			var pigment:=color.lightened(.055) if half>0. else color.darkened(.035)
			for k:int in [0,1,2,0,2,3]:
				leaves.set_color(pigment.lightened(.035) if k==0 or k==1 else pigment)
				leaves.set_normal(n)
				leaves.set_uv(Vector2(0.,1. if k==2 else 0.))
				leaves.add_vertex(ca if k==0 else (cb if k==1 else (rim_b if k==2 else rim_a)))

func spray(at:Vector3,angle:float,bloom:bool,scale_factor:float)->void:
	var axis:=Vector3(cos(angle),rng.randf_range(-.28,.82),sin(angle)).normalized()
	var step:=axis*.37*scale_factor
	branch(at,at+step,.011,.004)
	for j in 5:
		var joint:=at+step*(.15+j*.17)
		var a:=angle+j*2.4
		var reach:=Vector3(cos(a),rng.randf_range(-.65,.27),sin(a))
		var shade:=LEAF_DARK.lerp(LEAF_LIGHT,rng.randf_range(.08,.89))
		petal(joint,reach*.164*scale_factor,.064*scale_factor,shade)
		if bloom and j>=2:
			var flower:=joint+reach*.074
			var dye:=BRACT_DARK.lerp(BRACT_LIGHT,rng.randf())
			for k in 3:
				var fan:=a+k*TAU/3.
				petal(flower,Vector3(cos(fan)*.073,.105+rng.randf_range(-.025,.03),sin(fan)*.07)*scale_factor,.044*scale_factor,dye)
			petal(flower,Vector3(.01,.054,.012)*scale_factor,.013,Color("#e6cc8c"))

func plant(holder:Node3D,at:Vector3,hand:float)->void:
	side=hand
	rng.seed=9812 if side<0 else 3020
	twigs.begin(Mesh.PRIMITIVE_TRIANGLES);leaves.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 4:
		var p:=Vector3(rng.randf_range(-.08,.08),.52,rng.randf_range(-.07,.07))
		var radius:=.035 if i<2 else .022
		var top:=rng.randf_range(1.77,2.68)
		var lean:=rng.randf_range(-.65,.30)*side
		for j in 14:
			var t:=(j+1)/14.
			var q:=Vector3(lean*t+.17*sin(t*6.+i),.52+top*t,.15*cos(i*2.+t*4.))
			if i==0:q.x-=side*1.12*smoothstep(.7,1.,t)
			branch(p,q,lerpf(radius,.009,j/14.),lerpf(radius,.009,t))
			if j>1:
				var az:=rng.randf()*TAU
				var twig:=q+Vector3(cos(az)*rng.randf_range(.13,.36),rng.randf_range(.08,.28),sin(az)*.24)
				branch(q,twig,.014,.005)
				spray(q.lerp(twig,.53),az+.8,j>7 and i%2==0,.80)
				spray(twig,az-.3,(j+i)%4!=0 and j>3,1.)
			p=q
	var vine:=Node3D.new()
	vine.name="CourtyardBougainvillea"
	holder.add_child(vine);vine.position=at
	var bark:=StandardMaterial3D.new()
	bark.vertex_color_use_as_albedo=true;bark.vertex_color_is_srgb=true
	bark.roughness=.91;bark.cull_mode=BaseMaterial3D.CULL_DISABLED
	var wood:=MeshInstance3D.new()
	wood.mesh=twigs.commit();wood.material_override=bark;vine.add_child(wood)
	var blade:=MeshInstance3D.new()
	blade.mesh=leaves.commit()
	var fabric:=ShaderMaterial.new()
	fabric.shader=preload("res://inn_bougainvillea.gdshader")
	blade.material_override=fabric;vine.add_child(blade)
