extends RefCounted

const Canopy := preload("res://mediterranean_canopy.gd")
const Olive := preload("res://lodge_olive.gd")
const Wall := preload("res://bell_farm_wall.gd")
const Cut := preload("res://bell_pass_cut.gd")

# x limits, signed road offset of the field lip, width. Both sides use their
# outer road edge after the fork. Open intervals are entrances and sight lines.
const PLOTS := [
	Vector4(67.,146.,-8.4,31.),Vector4(158.,199.,-13.5,22.),
	Vector4(92.,147.,9.7,24.),Vector4(185.,271.,17.8,23.),
	Vector4(462.,500.,-12.,28.),Vector4(509.,555.,-10.5,21.),
	Vector4(727.,774.,11.8,25.),Vector4(805.,871.,15.,28.),
	Vector4(884.,954.,12.,22.),Vector4(1341.,1395.,-13.4,28.),
	Vector4(1405.,1459.,-8.5,25.),Vector4(1468.,1518.,-15.,21.),
	Vector4(1368.,1426.,16.,24.)]
const PLAN_WIDTH:=1601
const WIDTH_SCALE:=64.

static func contour(p:Vector4,x:float)->Vector2:
	var u:=clampf(inverse_lerp(p.x,p.y,x),0.,1.)
	var turn:=2.6*sin(u*PI*1.3+p.x*.12)+1.52*sin(u*PI*2.2+.3)
	var lip:=maxf(7.6,absf(p.z)+turn)
	var span:=p.w*(.77+.21*sin(u*PI))+.95*cos(u*PI*2.)
	return Vector2(lip,span)

static func place(land:Node3D)->void:
	var plan:=Image.create_empty(PLAN_WIDTH,4,false,Image.FORMAT_RGBA8)
	plan.fill(Color(0.,0.,0.,0.))
	var district:Dictionary={}
	var district_start:float=PLOTS[0].x
	for i in PLOTS.size():
		var parcel:Vector4=PLOTS[i]
		# These two old waterfront fields, including their walls and shader mask,
		# belong on the dry side after the bay is flooded.
		if land.get("ferry_basin")==true and parcel.x in [727.,805.,884.]:parcel.z=-parcel.z-10.
		if parcel.x-district_start>242.:
			flush(land,district)
			district_start=parcel.x
		var direction:=signf(parcel.z)
		var species:=fposmod(.19+i*.373,1.)
		var crop:=(.06+species*.87)*.5+(.5 if parcel.w>23. else 0.)
		for x in range(ceili(parcel.x),floori(parcel.y)+1):
			var b:=contour(parcel,x)
			var edge:=smoothstep(0.,4.6,minf(x-parcel.x,parcel.y-x))
			var gate:=smoothstep(2.1,5.9,absf(x-gate_x(parcel)))
			plan.set_pixel(x,0 if direction<0. else 1,Color(b.x/WIDTH_SCALE,b.y/WIDTH_SCALE,crop,edge*(.47+.53*gate)))
		plant(land,parcel,i,species,district)
		# The orchard drop at the first bend already has its surveyed stone toes.
		if parcel.x!=92.:retain(land,parcel,i)
	flush(land,district)
	# Lower two scanlines carry the surveyed rock toes and the tapered talus
	# spread, allowing the underlying turf to meet the outcrop at its true foot.
	for section:Vector4 in Cut.SECTIONS:
		for x in range(ceili(section.x),floori(section.y)+1):
			var edge:=smoothstep(0.,4.4,minf(x-section.x,section.y-x))
			plan.set_pixel(x,2 if section.z<0. else 3,Color(Cut.toe_distance(section,x)/WIDTH_SCALE,section.w/20.,.0,edge))
	land.terrain_material.set_shader_parameter("field_plan",ImageTexture.create_from_image(plan))

static func accumulate(groups:Dictionary,mesh:Mesh,poses:Array[Transform3D])->void:
	if poses.is_empty():return
	if not groups.has(mesh):
		var initial:Array[Transform3D]=[]
		groups[mesh]=initial
	groups[mesh].append_array(poses)

static func flush(land:Node3D,groups:Dictionary)->void:
	for mesh:Mesh in groups:Canopy.stand(land,mesh,groups[mesh])
	groups.clear()

static func plant(land:Node3D,p:Vector4,slot:int,species:float,district:Dictionary)->void:
	var rng:=RandomNumberGenerator.new()
	rng.seed=5328+slot*419
	var trees:Array[Transform3D]=[]
	var pollards:Array[Transform3D]=[]
	var cypresses:Array[Transform3D]=[]
	var direction:=signf(p.z)
	var count:=3 if p.w>23. else 2
	for row in count:
		var fraction:=(row+.43)/count
		var x:=p.x+3.8+fposmod(row*4.7+slot*.61,7.)
		var gap:=rng.randf_range(9.4,12.4)
		while x<p.y-2.3:
			var bounds:=contour(p,x)
			var offset:=bounds.x+bounds.y*fraction+.59*sin(x*.23+row)
			var at:Vector3=land.surface(land.road(x,direction>0.,direction*offset))
			var height:=rng.randf_range(3.3,4.8)*(.89+.22*species)
			# Windward old trees are wide, the recent outer grafts have a lighter crown.
			var size:=Vector3(height*(.44+.08*species),height*.54,height*(.46+.07*species))
			var pose:=Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(size),at)
			if row==0:pollards.append(pose)
			else:trees.append(pose)
			x+=gap*rng.randf_range(.86,1.13)
	for type in 3:
		var poses:Array[Transform3D]=[]
		for i in range(type,trees.size(),3):poses.append(trees[i])
		accumulate(district,Olive.row_mesh(type),poses)
		poses.clear()
		for i in range(type,pollards.size(),3):poses.append(pollards[i])
		accumulate(district,preload("res://terraced_olive.gd").stock(type),poses)
	if slot in [0,3,6,8,10,12]:
		var bx:=p.x+3.5 if slot%2==0 else p.y-4.
		for j in 2 if slot%3==0 else 1:
			var x:=bx+j*3.2
			var bounds:=contour(p,x)
			var at:Vector3=land.surface(land.road(x,direction>0.,direction*(bounds.x+bounds.y*(.79-.67*j))))
			var h:=rng.randf_range(5.1,7.1)
			cypresses.append(Transform3D(Basis(Vector3.UP,rng.randf()*TAU).scaled(Vector3(h*.22,h,h*.19)),at+Vector3.UP*h*.5))
		accumulate(district,Canopy.cypress_mesh(slot),cypresses)

static func gate_x(p:Vector4)->float:
	if p.x==185.:return 247.
	return lerpf(p.x,p.y,.63+.09*sin(p.x))

static func retain(land:Node3D,p:Vector4,slot:int)->void:
	var direction:=signf(p.z)
	var gate:=gate_x(p)
	var lip:=.17+.13*posmod(slot,3)
	var finish:=p.y-5.-posmod(slot,3)*2.
	# End stones curl back from the road to make a field entrance that reads
	# in profile as the cart passes. The opening meets the headland in the plan.
	for run:Vector2 in [Vector2(p.x+4.,gate-2.35),Vector2(gate+2.35,finish)]:
		var trace:=PackedVector2Array()
		for i in ceili((run.y-run.x)/2.25)+1:
			var x:=minf(run.x+i*2.25,run.y)
			var b:=contour(p,x)
			var curl:=2.0*(1.-smoothstep(2.3,5.4,absf(x-gate)))
			trace.append(land.road(x,direction>0.,direction*(b.x+curl)))
		Wall.build(land,trace,direction,lip,roundi(run.x))
