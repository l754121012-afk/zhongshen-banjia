extends RefCounted
## Working quarters on the outer banks, shaped and lit in world space.
## All masonry, foliage and windows share two meshes for the whole bay.

var opaque := SurfaceTool.new()
var lit := SurfaceTool.new()
var rng := RandomNumberGenerator.new()
var footing := Vector3.ZERO
var along := Vector3.RIGHT
var inland := Vector3.BACK
var edition := 0
var parcel:=Vector2.ZERO
var parcel_angle:=0.
var lighthouse_anchors:=PackedVector3Array()

func build(parent: Node3D) -> void:
	opaque.begin(Mesh.PRIMITIVE_TRIANGLES)
	lit.begin(Mesh.PRIMITIVE_TRIANGLES)
	var coasts := [Vector3(-51,0,12),Vector3(50,0,22),Vector3(19,0,-49),Vector3(-17,0,50)]
	for i in coasts.size():
		edition = i
		rng.seed = 711 + i * 17
		footing = coasts[i]
		inland = Vector3(footing.x,0,footing.z).normalized()
		along = Vector3(-inland.z,0,inland.x)
		neighborhood()
	var stone := ShaderMaterial.new()
	stone.shader = preload("res://night_bank_finish.gdshader")
	mount(parent,opaque,stone,"InhabitedCoasts")
	var glass := ShaderMaterial.new()
	glass.shader = preload("res://night_house_windows.gdshader")
	mount(parent,lit,glass,"BankWindowLights")
	# A small real lamp warms the tower's eaves and the stone below each chamber.
	for anchor in lighthouse_anchors:
		var light:=OmniLight3D.new()
		light.position=anchor
		light.light_color=Color("#ffb363")
		light.light_energy=4.1
		light.omni_range=8.4
		light.omni_attenuation=1.26
		parent.add_child(light)

func mount(parent: Node3D, surface: SurfaceTool, material: Material, label: String) -> void:
	var instance := MeshInstance3D.new()
	instance.name = label
	instance.mesh = surface.commit()
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(instance)

func point(x:float, y:float, z:float) -> Vector3:
	var local:=Vector2(x,z)
	if parcel_angle!=0.:local=parcel+(local-parcel).rotated(parcel_angle)
	return footing + along*local.x + Vector3.UP*y + inland*local.y

func tri(surface:SurfaceTool, a:Vector3, b:Vector3, c:Vector3, side:Vector3, color:Color) -> void:
	var n := (c-a).cross(b-a).normalized()
	if n.dot(side) < 0.:
		var swap := b
		b = c
		c = swap
		n = -n
	for p:Vector3 in [a,b,c]:
		surface.set_color(color)
		surface.set_normal(n)
		surface.add_vertex(p)

func quad(surface:SurfaceTool, a:Vector3, b:Vector3, c:Vector3, d:Vector3, side:Vector3, color:Color) -> void:
	tri(surface,a,b,c,side,color)
	tri(surface,a,c,d,side,color)

func tier(x:float,z:float)->float:
	var rise := 1.4 + z*.51 + 1.9*cos((x+edition*3.)*.082) + .7*sin(x*.25+edition*.5)
	return rise - maxf(0.,absf(x)-15.)*.56

func shore_point(x:float,z:float)->Vector3:
	var y := tier(x,z)
	var coast := -4.8+1.14*sin(.19*x+edition)+.8*cos(x*.44)
	var width := 1.-smoothstep(18.,26.,absf(x))
	y = lerpf(-1.45,y,smoothstep(coast-2.,coast+1.6,z)*width)
	return point(x,y,z)

func neighborhood()->void:
	var rocks := [Color("#384654"),Color("#526066"),Color("#435456"),Color("#646568")]
	# Offset courses expose irregular cliff faces and a darker waterline.
	for zrow in 8:
		var z := -9.+zrow*3.
		for j in 18:
			var x := j*3.-27.
			var a := shore_point(x,z)
			var b := shore_point(x+3.,z)
			var c := shore_point(x+3.,z+3.)
			var d := shore_point(x,z+3.)
			var base:Color = rocks[rng.randi_range(0,3)]
			if z>0.: base = base.lerp(Color("#344c42"),.50)
			tri(opaque,a,b,c,Vector3.UP,base)
			tri(opaque,a,c,d,Vector3.UP,base.darkened(.045))
	# Staggered sea-facing houses; chimneys and trees separate the stepped roofs.
	var blocks := [Vector2(-14,1),Vector2(-5,0),Vector2(5,1),Vector2(14,3),
		Vector2(-11,8),Vector2(0,8),Vector2(9,10)]
	waterfront_arcade()
	for j in blocks.size():
		var b:Vector2 = blocks[j]
		b.x += rng.randf_range(-1.,1.)
		if edition==1:b.x+=sin(j*1.61)*1.9
		if edition==2 and j in [0,4]:continue
		if edition==3 and j==5:continue
		var width := rng.randf_range(3.6,5.5)*(1.26 if edition==1 else 1.)
		var depth := rng.randf_range(2.9,4.)
		var y := tier(b.x,b.y)
		var height := rng.randf_range(2.8,4.2)*(.74 if edition==1 else 1.)
		parcel=b
		parcel_angle=[-.14,.18,-.28,.36,-.33,.27,-.08][(j+edition)%7]
		house(b.x,y,b.y,width,height,depth,j)
		parcel_angle=0.
	for j in 23:
		var x := rng.randf_range(-21.,21.)
		var z := rng.randf_range(2.,14.)
		var free := true
		for b:Vector2 in blocks:
			if absf(x-b.x)<3.6 and absf(z-b.y)<2.9:free=false
		if free: cypress(x,tier(x,z),z,rng.randf_range(3.8,7.3))
	for k in 5:
		var flank := -1. if k%2==0 else 1.
		var x := flank*rng.randf_range(13.,20.)
		var z := rng.randf_range(6.,12.)
		olive(x,tier(x,z),z)
	var lighthouse_x := -5. if edition%2==0 else 5.
	var lighthouse_z := 13.
	if edition in [0,2]:
		watch_lantern(lighthouse_x,tier(lighthouse_x,lighthouse_z),lighthouse_z,edition==0)
	elif edition==1:
		# Tall ceramic flues mark the working kiln quarter; the fire is below the lip.
		for j in 2:
			var x:=lighthouse_x+j*4.2
			var y:=tier(x,lighthouse_z)
			block(x,y-1.5,lighthouse_z,1.45,6.5-j*1.2,1.55,Color("#855b49"))
			block(x,y+4.75-j*1.2,lighthouse_z,1.70,.32,1.78,Color("#684e45"))
	else:
		for j in 5:
			var x:=-9.+j*3.8
			cypress(x,tier(x,lighthouse_z),lighthouse_z,5.+j%3)

func block(x:float,y:float,z:float,w:float,h:float,d:float,tint:Color)->void:
	var a:=point(x-w*.5,y,z-d*.5)
	var b:=point(x+w*.5,y,z-d*.5)
	var c:=point(x+w*.5,y,z+d*.5)
	var e:=point(x-w*.5,y,z+d*.5)
	var up:=Vector3.UP*h
	quad(opaque,a,b,b+up,a+up,-inland,tint)
	quad(opaque,b,c,c+up,b+up,along,tint.darkened(.075))
	quad(opaque,c,e,e+up,c+up,inland,tint)
	quad(opaque,e,a,a+up,e+up,-along,tint)
	quad(opaque,a+up,b+up,c+up,e+up,Vector3.UP,tint)

func house(x:float,y:float,z:float,w:float,h:float,d:float,index:int)->void:
	var colors := [Color("#9c9282"),Color("#827c77"),Color("#ad9b83"),Color("#717e7e")]
	var plaster:Color = colors[(index+edition)%colors.size()]
	block(x,y-1.75,z,w,h+1.75,d,plaster)
	# Footings, stoop and a lower storey key each house to its irregular ledge.
	var sea_z:=z-d*.5
	var plinth:=Color("#796f63")
	block(x,y-2.12,z,w+.29,2.40,d+.36,plinth)
	var door_x:=x+w*.22 if index%2==0 else x-w*.20
	block(door_x,y+.22,sea_z-.08,.84,h*.45,.12,Color("#4b4d47"))
	block(door_x,y+.22,sea_z-.16,.61,h*.42,.085,Color("#66503d"))
	block(door_x,y+h*.42+.19,sea_z-.18,1.0,.14,.21,Color("#a08e72"))
	block(door_x,y+.15,sea_z-.36,1.16,.17,.62,Color("#9d8d77"))
	for step in 4:
		block(door_x,y+.12-(step+1)*.24,sea_z-.7-step*.33,1.03,.25,.38,Color("#968b76"))
	if index%3!=2:
		var canopy:=Color("#788e86") if index%2==0 else Color("#a16b50")
		var start_x:=door_x-.78
		var finish_x:=door_x+.78
		var wall_y:=y+h*.47+.35
		quad(opaque,point(start_x,wall_y,sea_z-.11),point(finish_x,wall_y,sea_z-.11),point(finish_x,wall_y-.24,sea_z-1.),point(start_x,wall_y-.24,sea_z-1.),Vector3.UP,canopy)
		for post:float in [-.69,.69]:
			block(door_x+post,y+.15,sea_z-.92,.09,wall_y-y-.40,.10,Color("#6f5e4b"))
	var crest:=y+h+1.08
	var eave:=y+h-.08
	var near:=point(x-w*.57,eave,z-d*.60)
	var near_end:=point(x+w*.57,eave,z-d*.60)
	var far:=point(x-w*.57,eave,z+d*.60)
	var far_end:=point(x+w*.57,eave,z+d*.60)
	var ridge:=point(x-w*.57,crest,z)
	var ridge_end:=point(x+w*.57,crest,z)
	block(x,y+h-.21,sea_z-.045,w+.12,.16,.22,Color("#786353"))
	var terra:=Color("#884f42").lerp(Color("#604f56"),rng.randf()*.7)
	quad(opaque,near,near_end,ridge_end,ridge,Vector3.UP,terra)
	quad(opaque,ridge,ridge_end,far_end,far,Vector3.UP,terra.darkened(.13))
	tri(opaque,near,ridge,far,-along,plaster)
	tri(opaque,near_end,ridge_end,far_end,along,plaster)
	# Low courses of curved tile create a lit eave and dark overlaps at an oblique angle.
	for stripe in 6:
		var u:=float(stripe+1)/7.
		var level:=lerpf(eave,crest,u)
		var zz:=lerpf(z-d*.60,z,u)
		quad(opaque,point(x-w*.57,level+.025,zz-.035),point(x+w*.57,level+.025,zz-.035),point(x+w*.57,level+.045,zz+.060),point(x-w*.57,level+.045,zz+.060),Vector3.UP,terra.lightened(.085))
	if index%3==1:
		# A covered drying balcony, inset beneath the roof edge.
		block(x,y+h*.34,z-d*.57,w*.73,.19,d*.29,Color("#796554"))
		for k in 4:
			block(x+(k-1.5)*w*.21,y+h*.34,z-d*.70,.10,h*.33,.10,Color("#6a604f"))
		block(x,y+h*.65,z-d*.70,w*.76,.12,.13,Color("#91765c"))
	block(x+w*.30,crest-.45,z+.3,.46,.97,.57,Color("#77685b"))
	# Front sills and deep jambs remain visible even in unlit rooms.
	for k in 3:
		var cx:=x+(k-1)*w*.285
		var yy:=y+h*.54
		var zz:=z-d*.5-.035
		var ww:=w*.12
		var hh:=h*.32
		var outer:=Color("#414948")
		block(cx,yy-.055,zz,ww+.16,hh+.13,.07,outer)
		var glowing:=((index*3+k+edition)%5==0 or (index+k+edition*2)%7==0)
		var color:=Color("#e9a654") if glowing else Color("#303b42")
		var pane:=lit if glowing else opaque
		quad(pane,point(cx-ww*.46,yy,zz-.055),point(cx+ww*.46,yy,zz-.055),point(cx+ww*.46,yy+hh,zz-.055),point(cx-ww*.46,yy+hh,zz-.055),-inland,color)
		if glowing:block(cx,yy,zz-.07,.065,hh,.05,outer)
		if (index+k)%3==0:
			var leaf:=Color("#4d6663") if index%2==0 else Color("#765f53")
			block(cx-ww*.74,yy,zz-.055,ww*.36,hh+.06,.07,leaf)
			block(cx+ww*.74,yy,zz-.055,ww*.36,hh+.06,.07,leaf)
			block(cx,yy-.10,zz-.07,ww*1.30,.095,.16,Color("#aaa18c"))
	# Side rooms and their shutters also face the harbour as the helm turns.
	for side:float in [-1.,1.]:
		for k in 2:
			var yy:=y+h*(.57 if k==0 else .32)
			var xx:=x+side*(w*.50+.037)
			var zz:=z+(k-.5)*d*.42
			var warm:=index%3==0 and k==0 and side==1.
			var pane:=lit if warm else opaque
			quad(pane,point(xx,yy,zz-.28),point(xx,yy,zz+.28),point(xx,yy+.72,zz+.28),point(xx,yy+.72,zz-.28),along*side,Color("#e4a460") if warm else Color("#384a4c"))
			block(xx+side*.015,yy-.085,zz,.15,.11,.74,Color("#948775"))

func cypress(x:float,y:float,z:float,h:float)->void:
	var center:=point(x,y-.33,z)
	var spread:=rng.randf_range(.66,1.16)
	for j in 7:
		var a:=j*TAU/7.
		var b:=(j+1)*TAU/7.
		var out:=along*cos(a)+inland*sin(a)
		var next:=along*cos(b)+inland*sin(b)
		var waist:=center+Vector3.UP*(h*.35)
		var tip:=center+Vector3.UP*h+along*.14
		var tint:=Color("#283f39").lerp(Color("#405443"),rng.randf()*.7)
		tri(opaque,center+out*spread*.43,waist+out*spread,waist+next*spread,out,tint.darkened(.15))
		tri(opaque,center+out*spread*.43,waist+next*spread,center+next*spread*.43,out,tint.darkened(.15))
		tri(opaque,waist+out*spread,tip,waist+next*spread,out,tint)

func watch_lantern(x:float,y:float,z:float,tall:bool)->void:
	var h:=5.2 if tall else 3.1
	block(x,y-2.,z,2.7,h+2.,2.8,Color("#929087"))
	block(x,y+h-.3,z,3.35,.44,3.45,Color("#686a6b"))
	for side in [-1.,1.]:
		for end in [-1.,1.]:
			block(x+side*1.2,y+h,z+end*1.2,.24,1.85,.24,Color("#695b4f"))
	var top:=point(x,y+h+3.4,z)
	for j in 4:
		var a:=PI*.25+j*PI*.5
		var b:=a+PI*.5
		var p:=point(x+2.24*cos(a),y+h+1.78,z+2.24*sin(a))
		var q:=point(x+2.24*cos(b),y+h+1.78,z+2.24*sin(b))
		tri(opaque,p,q,top,Vector3.UP,Color("#536065"))
	var lamp_y:=y+h+.15
	lighthouse_anchors.append(point(x,lamp_y+.59,z-2.15))
	quad(lit,point(x-.75,lamp_y,z-.83),point(x+.75,lamp_y,z-.83),point(x+.75,lamp_y+1.17,z-.83),point(x-.75,lamp_y+1.17,z-.83),-inland,Color("#ffd894"))
	quad(lit,point(x+.75,lamp_y,z-.83),point(x+.75,lamp_y,z+.83),point(x+.75,lamp_y+1.17,z+.83),point(x+.75,lamp_y+1.17,z-.83),along,Color("#e9b66a"))

func olive(x:float,y:float,z:float)->void:
	var trunk:=Color("#5e5143")
	block(x,y-.62,z,.42,2.86,.48,trunk)
	for j in 5:
		var angle:=j*TAU/5.+rng.randf_range(-.28,.28)
		var extent:=rng.randf_range(.89,1.65)
		var mid:=point(x+cos(angle)*extent,y+2.60+rng.randf_range(.0,1.22),z+sin(angle)*extent)
		var radius:=rng.randf_range(1.28,1.89)
		var tint:=Color("#344b3c").lerp(Color("#5a6b50"),rng.randf()*.63)
		for k in 7:
			var a:=k*TAU/7.
			var b:=(k+1)*TAU/7.
			var v:=along*cos(a)+inland*sin(a)
			var w:=along*cos(b)+inland*sin(b)
			tri(opaque,mid+v*radius,mid+w*radius,mid+Vector3.UP*(radius*.75),Vector3.UP,tint)
			tri(opaque,mid+v*radius,mid+w*radius,mid-Vector3.UP*(radius*.68),Vector3.DOWN,tint.darkened(.14))
## Abraded limestone warehouses at the water's edge. The gaps below are
## geometric arches: the water and neighbouring headlands show through.
func waterfront_arcade()->void:
	var z := -4.7
	var count:=4 if edition in [0,3] else 3
	var mid:=-4. if edition%2==0 else 3.
	var spring:=.72
	var radius:=1.06
	var pale:=Color("#a29682") if edition!=1 else Color("#8d6d5a")
	for bay in count:
		var x:=mid+(bay-(count-1)*.5)*2.77
		for side:float in [-1.,1.]:
			block(x+side*1.18,-1.48,z,.30,spring+1.49,1.48,pale.darkened(.14))
		for k in 9:
			var a:=float(k)*PI/9.
			var b:=float(k+1)*PI/9.
			var inner_a:=Vector2(x+cos(a)*radius,spring+sin(a)*radius)
			var inner_b:=Vector2(x+cos(b)*radius,spring+sin(b)*radius)
			var top_a:=Vector2(x+cos(a)*(radius+.32),spring+sin(a)*(radius+.32))
			var top_b:=Vector2(x+cos(b)*(radius+.32),spring+sin(b)*(radius+.32))
			var ia:=point(inner_a.x,inner_a.y,z-.75)
			var ib:=point(inner_b.x,inner_b.y,z-.75)
			var oa:=point(top_a.x,top_a.y,z-.75)
			var ob:=point(top_b.x,top_b.y,z-.75)
			quad(opaque,ia,ib,ob,oa,-inland,pale.lightened(.023*(k%3)))
			quad(opaque,ia,ib,ib+inland*1.4,ia+inland*1.4,-Vector3.UP,pale.darkened(.32))
			if k!=4:
				var ya:=maxf(2.16,top_a.y)
				var yb:=maxf(2.16,top_b.y)
				quad(opaque,oa,ob,point(top_b.x,yb,z-.75),point(top_a.x,ya,z-.75),-inland,pale.darkened(.14))
		block(x,2.09,z,2.81,.23,1.78,pale)
		if bay==0 or bay==count-1:
			block(x-.65,2.26,z-.68,.31,1.09,.32,Color("#5e5c58"))
			var post_x:=x-.65
			quad(lit,point(post_x-.12,3.0,z-.855),point(post_x+.12,3.0,z-.855),point(post_x+.12,3.38,z-.855),point(post_x-.12,3.38,z-.855),-inland,Color("#f0ba78"))
	for k in 11:
		var x:=mid-1.+k*.46
		var zz:=z+1.+k*.60
		var y:=2.12+k*.18
		block(x,y-.37,zz,2.57,.42,.87,Color("#998c79"))