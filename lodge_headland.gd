extends RefCounted

func build(land:Node3D)->void:
	var coast:=SurfaceTool.new()
	coast.begin(Mesh.PRIMITIVE_TRIANGLES)
	add_settled_cape(coast)
	western_island(land)
	coast.generate_normals()
	var island:=MeshInstance3D.new()
	island.mesh=coast.commit()
	var rock:=StandardMaterial3D.new()
	rock.vertex_color_use_as_albedo=true
	rock.vertex_color_is_srgb=true
	rock.cull_mode=BaseMaterial3D.CULL_DISABLED
	rock.roughness=.96
	island.material_override=rock
	island.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	land.add_child(island)

# Low intertidal skerries follow the coast. Their level upper surfaces expose
# the same bedding as the main bluff; water separates the three broken ends.
func add_settled_cape(coast:SurfaceTool)->void:
	for reef:Vector4 in [Vector4(-17.,-1.3,4.5,.48),Vector4(-12.8,.3,2.9,.7),
		Vector4(-6.4,.8,4.0,.68),Vector4(-3.6,1.3,2.8,.95),Vector4(1.7,2.4,3.8,.65),
		Vector4(8.5,2.3,4.1,.46),Vector4(13.4,3.3,2.7,.4),Vector4(17.9,3.9,2.2,.31)]:
		cape_boulder(coast,Vector3(reef.x,-.05,reef.y),Vector3(reef.z,reef.w,reef.z*.66),int(reef.x*18.),Color("#acaa91"))

func cape_point(p:Vector3)->Vector3:
	return Vector3(-46.,-2.89,44.)+p.rotated(Vector3.UP,-.9)*1.25

func cape_face(mesh:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3,hue:Color)->void:
	mesh.set_color(hue)
	for p:Vector3 in [a,b,c,a,c,d]:mesh.add_vertex(cape_point(p))
func cape_boulder(mesh:SurfaceTool,p:Vector3,extent:Vector3,seed_index:int,hue:=Color("#b5ab90"))->void:
	var rim:=PackedVector3Array()
	var summit:=p+Vector3(.13,1.06,.12)*extent
	for i in 7:
		var a:float=i*TAU/7.+seed_index*.48
		var r:=.87+.18*cos(i*seed_index*.34)
		rim.append(p+Vector3(cos(a)*r,.12+.24*sin(a*2.),sin(a)*r)*extent)
	for i in 7:
		var lower:=rim[i]-Vector3.UP*extent.y*.76
		var next:=rim[(i+1)%7]
		var cap:=summit.lerp(rim[i],.39);var cap_next:=summit.lerp(next,.39)
		cape_face(mesh,rim[i],next,cap_next,cap,hue.darkened(.045*(i%3)))
		cape_face(mesh,cap,cap_next,summit-Vector3.UP*extent.y*.22,summit-Vector3.UP*extent.y*.22,hue)
		cape_face(mesh,lower,next-Vector3.UP*extent.y*.76,next,rim[i],hue.darkened(.14))

func western_island(land:Node3D)->void:
	var island:=Node3D.new()
	island.name="WesternRidge3D"
	land.add_child(island)
	island.position=Vector3(-62.,-2.5,58.)
	island.rotation.y=2.32
	var terrain:=preload("res://lodge_island_terrain.gd").new()
	terrain.build(island)
	# Smaller outlying islands reuse the closed mesh at other orientations and
	# elevations. Their front and reverse slopes stay visible when orbiting.
	var bedrock:=island.get_node("LimestoneIsland") as MeshInstance3D
	for spur:Vector4 in [Vector4(-96.,11.,1.11,.61),Vector4(-31.,87.,-.66,.49)]:
		var mass:=MeshInstance3D.new()
		mass.name="OuterLimestoneSpur"
		mass.mesh=bedrock.mesh
		land.add_child(mass,true)
		mass.position=Vector3(spur.x,-2.9,spur.y)
		mass.rotation.y=spur.z
		mass.scale=Vector3(spur.w,.50*spur.w,spur.w*1.21)
	var village:=Node3D.new()
	village.name="Terraces"
	island.add_child(village)
	var art:=preload("res://workshop.gd").new()
	var homes:=[Vector2(-21.,2.),Vector2(-16.,3.8),Vector2(-6.6,-4.),Vector2(14.,3.6),Vector2(19.8,2.3)]
	for i in homes.size():
		var lot:Vector2=homes[i]
		var base:=Vector3(lot.x,terrain.rendered_height_at(lot.x,lot.y)-.22,lot.y)
		var house:=art.group(village,base)
		house.rotation.y=[.26,-.44,.61,-.30,.41][i]
		var width:=3.4 if i%2==0 else 2.8
		var h:=2.65 if i%2==0 else 2.10
		# A rough foundation wraps the house on all four sides of the terrace.
		art.box(house,Vector3.UP*.12,Vector3(width+.19,.88,2.48),"#a89b7c")
		art.box(house,Vector3(.48,h*.60,-1.19),Vector3(.43,.58,.08),"#52645d")
		art.box(house,Vector3.UP*h*.5,Vector3(width,h,2.35),"#e2cfab" if i%2==0 else "#cfc1a0")
		for side:float in [-1.,1.]:
			var roof:=art.box(house,Vector3(0,h+.20,side*.65),Vector3(width+.34,.16,1.46),"#a96042")
			roof.rotation.x=side*.37
			var gable:=art.box(house,Vector3(side*(width/2.-.04),h,0),Vector3(.08,.75,.75),"#d9c6a3")
			gable.rotation.x=.7854
			art.box(house,Vector3(side*width*.26,h*.60,1.19),Vector3(.43,.65,.08),"#4a645f")
		art.box(house,Vector3(.10,.62,1.18),Vector3(.55,1.25,.08),"#6c6550")
		art.box(house,Vector3(-width*.32,h+.62,-.4),Vector3(.28,.88,.33),"#bcab8d")
	var tower:=art.group(village,Vector3(-2.4,terrain.rendered_height_at(-2.4,-2.4)-.2,-2.4))
	art.box(tower,Vector3.UP*1.65,Vector3(2.15,3.3,2.12),"#d7c695")
	for x:float in [-.84,.84]:
		for z:float in [-.84,.84]:
			art.box(tower,Vector3(x,3.95,z),Vector3(.43,1.48,.43),"#e4d3af")
	art.cyl(tower,Vector3.UP*4.06,.48,.22,.58,"#79634b")
	art.box(tower,Vector3.UP*4.74,Vector3(2.36,.18,2.36),"#b39070")
	var cap:=art.cyl(tower,Vector3.UP*5.11,1.78,.18,.70,"#a8664c",4)
	cap.rotation.y=PI*.25
	# The summit opening stays clear. Taller evergreens gather in the lee of
	# the two shoulders, while low wind-pruned crowns occupy exposed shelves.
	var groves:=[Vector4(-31.,.8,6.,.94),Vector4(-24.,-7.,7.,.88),
		Vector4(-10.,-12.2,5.,.69),Vector4(9.,-8.,5.,1.05),
		Vector4(25.5,5.6,9.,1.16),Vector4(34.1,.1,5.,.82),
		Vector4(-31.,-10.,5.,.85),Vector4(16.,-10.4,7.,.89),
		Vector4(-18.5,4.1,3.,.53),Vector4(4.8,4.6,3.,.63),
		Vector4(-17.5,-9.9,8.,.61),Vector4(2.8,-6.1,7.,.72),
		Vector4(-26.1,4.7,6.,.73),Vector4(20.4,6.6,5.,.78)]
	for i in groves.size():
		plant_grove(village,art,terrain,groves[i],i,homes)
	preload("res://coastal_craft.gd").new().batch(village)

func plant_grove(village:Node3D,art,terrain,grove:Vector4,kind:int,homes:Array)->void:
	var rng:=RandomNumberGenerator.new()
	rng.seed=71621+kind*137
	for j in int(grove.z):
		var angle:=j*2.4+rng.randf_range(-.27,.27)
		var spread:=sqrt(float(j))*.97
		var pos:=Vector2(grove.x+cos(angle)*spread*1.35,grove.y+sin(angle)*spread)
		var y:float=terrain.rendered_height_at(pos.x,pos.y)
		var on_lot:=pos.distance_to(Vector2(-2.4,-2.4))<2.6
		for lot:Vector2 in homes:
			if pos.distance_to(lot)<2.65:on_lot=true
		if on_lot or y<1.6:continue
		var stable:=true
		for step:Vector2 in [Vector2(.67,0),Vector2(-.67,0),Vector2(0,.67),Vector2(0,-.67)]:
			var neighbor:float=terrain.rendered_height_at(pos.x+step.x,pos.y+step.y)
			if absf(neighbor-y)>.82:stable=false
		if not stable:continue
		var h:float=grove.w*rng.randf_range(2.1,3.65)
		var root:=Vector3(pos.x,y-.15,pos.y)
		if (kind==4 or kind==1 or kind==7) and j%4!=2:
			# A cypress has a pointed, asymmetric crown with one shorter tip.
			art.beam(village,root,root+Vector3.UP*h*.73,.12,"#675e45")
			var crown:MeshInstance3D=art.cyl(village,root+Vector3(.08,h*.58,0),.49,.20,1.70,"#495e44",7)
			crown.scale=Vector3(.86,h*.44,.84)
			crown.rotation.z=-.08
			var tip:MeshInstance3D=art.cyl(village,root+Vector3(.16,h*.89,0),.31,.02,1.2,"#637250",6)
			tip.scale.y=h*.34
			tip.rotation.z=-.15
		else:
			var elbow:=root+Vector3(.14,h*.39,.03)
			art.beam(village,root,elbow,.14,"#6e6047")
			for leaf in 3:
				var bearing:=leaf*2.26+angle
				var offset:=Vector3(cos(bearing),0,sin(bearing))*h*(.26 if leaf else .12)
				var tip:=elbow+offset+Vector3(.13,h*(.29+.045*leaf),.04)
				art.beam(village,elbow,tip,.081,"#6e6047")
				var shade:String=["#566745","#647a50","#79845b"][(leaf+j)%3]
				var crown:MeshInstance3D=art.ball(village,tip,Vector3(h*(.76-.08*leaf),h*(.33+.052*leaf),h*.63),shade,true)
				crown.rotation=Vector3(.13*cos(bearing),bearing,.16*sin(bearing))