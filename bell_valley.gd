extends Node3D

const Viaduct:=preload("res://cape_road_viaduct.gd")
const END:=1584.
const FORK:=504.
var JOIN:float:
	get:return 1490. if ferry_basin else 1024.
const FAR_QUAY:=990.
const WATCH:=784.
const CAMP:=584.
const PLATEAU:=1196.
var a:=preload("res://workshop.gd").new()
var craft:=preload("res://coastal_craft.gd").new()
var architecture:=preload("res://tide_art.gd").new()
var solids:Array[Vector3]=[]
var stations:Dictionary={}
var beacons:Array[Node3D]=[]
var beacon_points:Array[Vector2]=[]
var signs:Array[Label3D]=[]
var terrain_rows:Dictionary[int,PackedVector2Array]={}
var terrain_material:=ShaderMaterial.new()
const GRADE_START:=460
const GRADE_END:=1490
const GRADE_STEP:=5
var road_cuts:Array[PackedFloat32Array]=[]
var waters:Node3D
var ferry:Node3D
var boat_from:Vector3
var flag:Node3D
var beacon_lantern:=preload("res://white_sail_beacon.gd").new()
var far_lamp:Node3D
var helper:Node3D
var elder:Node3D
var cup:Node3D
var apprentice:Node3D
var captain:Node3D
var frame:Node3D
var harbor_frame:Node3D
var near_trees:Array[Transform3D]=[]
var stone_transforms:Array[Transform3D]=[]
var grasses:Array[Transform3D]=[]
var waystones:Array[Transform3D]=[]
var rng:=RandomNumberGenerator.new()
var t:=0.

func orchard_bend_delta(x:float)->float:
	# Pull the upper elbow inland and bring the lower terrace toward the water.
	return -30.*(smoothstep(68.,108.,x)-smoothstep(108.,156.,x))+36.*(smoothstep(153.,195.,x)-smoothstep(197.,243.,x))

# Horizontal survey through the eastern cape. Separate the shoulder on the
# headland from the sheltered approach around the base of the port hill.
func harbour_bend(x:float)->float:
	return 51.*(smoothstep(1423.,1480.,x)-smoothstep(1484.,1554.,x))

func cape_bend(x:float)->float:
	return 83.*(smoothstep(1045.,1150.,x)-smoothstep(1166.,1268.,x))-35.*(smoothstep(1210.,1290.,x)-smoothstep(1292.,1406.,x))

func migrate_cape_lane(p:Vector2)->Vector2:
	var common:=harbour_bend(p.x)
	var lower:=cape_bend(p.x)+common*smoothstep(1355.,JOIN,p.x)
	var former_high:=center(p.x)-common
	var former_low:=branch(p.x)-lower
	p.y+=lower if absf(p.y-former_low)<absf(p.y-former_high) else common
	return p

func center(x:float)->float:
	var entry:=smoothstep(20.,122.,x)*(1.-smoothstep(END-130.,END-22.,x))
	var ridge:float=-165.*pow(sin(PI*clampf((x-1024.)/415.,0.,1.)),2.) if ferry_basin else 0.
	var overlook:=36.*(smoothstep(480.,542.,x)-smoothstep(545.,650.,x)) if ferry_basin else 0.
	var switchbacks:=46.*sin((x-12.)*.032)*smoothstep(25.,75.,x)*(1.-smoothstep(215.,290.,x)) if ferry_basin else 0.
	return (orchard_bend_delta(x)+harbour_bend(x) if ferry_basin else 0.)+switchbacks+overlook+ridge+entry*(34.*sin(x*.013)+16.*sin(x*.029)+5.*sin(x*.053))
var inlet:=preload("res://ferry_inlet.gd").new()
var ferry_basin:=false
var bay_lane:=PackedVector2Array()
const BAY_ENTRY:=734.
func survey_bay_lane()->void:
	if not ferry_basin:return
	var mouth:=road(BAY_ENTRY)
	var quay:=road(767.,true)
	var gap:=quay.y-mouth.y
	for station:Vector2 in [Vector2(734,0),Vector2(744,.04),Vector2(752,.12),Vector2(754,.24),Vector2(747,.41),Vector2(731,.56),Vector2(725,.69),Vector2(731,.82),Vector2(751,.93),Vector2(767,1)]:
		bay_lane.append(Vector2(station.x,mouth.y+station.y*gap))

func bay_lane_gap(p:Vector2)->float:
	if bay_lane.is_empty() or p.x<718. or p.x>775.:return INF
	var gap:=INF
	for i in range(1,bay_lane.size()):
		gap=minf(gap,p.distance_squared_to(Geometry2D.get_closest_point_to_segment(p,bay_lane[i-1],bay_lane[i])))
	return sqrt(gap)

func branch(x:float)->float:
	var fork:=smoothstep(FORK,FORK+105.,x)*(1.-smoothstep(JOIN-115.,JOIN,x))
	var basin:=228.*pow(sin(PI*clampf((x-FORK)/(JOIN-FORK),0.,1.)),2.) if ferry_basin else 0.
	if ferry_basin:basin+=138.*smoothstep(527.,752.,x)*(1.-smoothstep(924.,1084.,x))
	var lane:=center(x)+basin+fork*(54.+19.*sin((x-FORK)*.021))
	if ferry_basin and x>945.:
		var coast:=cape_bend(x)+176.-92.*smoothstep(1010.,1335.,x)+22.*sin((x-988.)*.031)+9.*sin(x*.049)
		coast=lerpf(coast,center(x),smoothstep(1355.,JOIN,x))
		lane=lerpf(lane,coast,smoothstep(945.,1040.,x))
	return lane
func migrate_old_lane(p:Vector2)->Vector2:
	var x:=p.x
	if x>25. and x<290.:
		var shift:=46.*sin((x-12.)*.032)*smoothstep(25.,75.,x)*(1.-smoothstep(215.,290.,x))
		return Vector2(x,p.y+shift)
	if x<=FORK or x>=1024.:return p
	var u:=clampf((x-FORK)/(1024.-FORK),0.,1.)
	var old_gap:=228.*pow(sin(PI*u),2.)+smoothstep(FORK,FORK+105.,x)*(1.-smoothstep(909.,1024.,x))*(54.+19.*sin((x-FORK)*.021))
	var side:=p.y-center(x)
	if absf(x-515.)<125. and absf(side)<9.:return p
	if side<old_gap*.5:return p
	if x>=855. and x<980.:
		var to_x:=FAR_QUAY+maxf(0.,x-862.)
		return road(to_x,true,clampf(side-old_gap,-3.,3.))
	return road(x,true,clampf(side-old_gap,-8.,10.))

func altitude(x:float)->float:
	return 13.+57.*(1.-smoothstep(100.,436.,x))+43.*smoothstep(436.,680.,x)*(1.-smoothstep(888.,1112.,x))+37.*smoothstep(1048.,1140.,x)*(1.-smoothstep(1240.,1420.,x))-11.*smoothstep(1408.,1544.,x)+4.*sin(x*.016)*smoothstep(0.,80.,x)*(1.-smoothstep(1480.,1564.,x))
# The outer rut has settled into the hillside on the first descent.
func crossfall(x:float)->float:
	var first_descent:=-.105*smoothstep(73.,94.,x)*(1.-smoothstep(144.,165.,x))
	var ford_exit:=.096*smoothstep(395.,415.,x)*(1.-smoothstep(443.,465.,x))
	return first_descent+ford_exit

func ground(p:Vector2)->float:
	var h:=natural_ground(p)
	if ferry_basin:h=inlet.shore_height(self,p,h)
	if p.x>395. and p.x<465.:
		# The mill turnout is cut into the lip of the ravine; the stream stays below it.
		var turn:=smoothstep(395.,420.,p.x)*(1.-smoothstep(442.,465.,p.x))
		var shoulder:=center(p.x)-p.y
		var pad:=turn*smoothstep(3.7,7.,shoulder)*(1.-smoothstep(11.8,17.,shoulder))
		h=lerpf(h,natural_ground(road(p.x,false,-4.2))-.08,pad)
	if absf(p.x-1112.)<15.:
		var terrace:=road(1112.,false,6.6)
		var w:=(1.-smoothstep(4.,13.,p.distance_to(terrace)))*smoothstep(3.6,6.2,p.y-center(p.x))
		h=lerpf(h,natural_ground(terrace),w)
	if not road_cuts.is_empty() and p.x>GRADE_START and p.x<GRADE_END:
		var upper:=absf(p.y-center(p.x))
		var lower:=absf(p.y-branch(p.x))
		var shoulder:=1.-smoothstep(6.,22.,minf(upper,lower))
		if shoulder>0.:
			var sample:float=(p.x-GRADE_START)/GRADE_STEP
			var i:=floori(sample)
			var outer:=smoothstep(0.,1.,upper/maxf(.01,upper+lower))
			var crest:=lerpf(road_cuts[0][i],road_cuts[0][i+1],sample-i)
			var shore:=lerpf(road_cuts[1][i],road_cuts[1][i+1],sample-i)
			var diverged:=smoothstep(8.,32.,absf(branch(p.x)-center(p.x)))
			h+=lerpf(minf(crest,shore),lerpf(crest,shore,outer),diverged)*shoulder
	return h

# Cut high spots to a maximum centreline grade using actual bend length.
func survey_grades()->void:
	var cuts:Array[PackedFloat32Array]=[]
	for lower:bool in [false,true]:
		var original:=PackedFloat32Array()
		var lengths:=PackedFloat32Array()
		var prior:=road(GRADE_START,lower)
		for x in range(GRADE_START,GRADE_END+1,GRADE_STEP):
			var at:=road(x,lower)
			original.append(ground(at));lengths.append(prior.distance_to(at));prior=at
		var bed:=original.duplicate()
		for i in range(1,bed.size()):bed[i]=minf(bed[i],bed[i-1]+lengths[i]*.27)
		for i in range(bed.size()-2,-1,-1):bed[i]=minf(bed[i],bed[i+1]+lengths[i+1]*.27)
		for i in bed.size():
			bed[i]-=original[i]
			if lower:
				var x:=GRADE_START+i*GRADE_STEP
				bed[i]*=1.-smoothstep(WATCH-58.,WATCH-15.,x)*(1.-smoothstep(FAR_QUAY+18.,FAR_QUAY+66.,x))
		cuts.append(bed)
	road_cuts=cuts

func natural_ground(p:Vector2)->float:
	var x:=p.x
	var z:=p.y-center(x)
	var split:=branch(x)-center(x)
	var old_weight:=smoothstep(4.,maxf(8.,split*.80),z)*smoothstep(5.,65.,split)
	var depression:=old_weight*13.*smoothstep(FORK,FORK+200.,x)*(1.-smoothstep(JOIN-230.,JOIN,x))
	# The orchard overlook divides here: the rim carries the mountain road,
	# while the ferry lane drops back to the original surveyed quay.
	var rim:=0.
	if ferry_basin:
		rim=48.*smoothstep(390.,500.,x)*(1.-.43*smoothstep(510.,647.,x))*(1.-smoothstep(740.,1010.,x))
		rim*=1.-old_weight*smoothstep(FORK,FORK+165.,x)
	var d:=minf(absf(z),absf(z-split))
	var bank:=smoothstep(5.3,26.,d)
	if ferry_basin:
		var coast_height:=-1.4+16.*smoothstep(FAR_QUAY+8.,1160.,x)+3.*sin(x*.022)*smoothstep(1000.,1130.,x)
		# Raise the coast road onto the shoulder, then descend through the cove.
		coast_height+=30.*(smoothstep(1022.,1149.,x)-smoothstep(1160.,1340.,x))
		depression=old_weight*(altitude(x)-coast_height)*smoothstep(562.,776.,x)*(1.-smoothstep(1320.,JOIN-24.,x))
	var h:=crossfall(x)*clampf(z,-7.,7.)*(1.-smoothstep(10.,24.,d))+altitude(x)+rim-depression+bank*(3.*sin(x*.024+z*.075)+3.8*sin(z*.064)+2.)
	if ferry_basin and x>1035. and x<1425.:
		var nose:float=(smoothstep(1035.,1132.,x)-smoothstep(1150.,1243.,x))+.68*(smoothstep(1284.,1342.,x)-smoothstep(1355.,1425.,x))
		var seaward:=z-split
		# A lower, slanting rock spine in front of the road, with a drainage
		# hollow behind it. The opposing side rises into the inland shoulder.
		h+=nose*(9.*smoothstep(27.,66.,seaward)-14.*smoothstep(72.,120.,seaward))
		h+=nose*15.*smoothstep(11.,54.,-seaward)*(1.-smoothstep(76.,134.,-seaward))
	if ferry_basin and x>478. and x<817.:
		# A shallow saddle between the orchards opens the view to both slips.
		var axis:=41.+(x-505.)*.77
		var hollow:=1.-smoothstep(36.,112.,absf(p.y-axis))
		h-=27.*smoothstep(478.,602.,x)*(1.-smoothstep(644.,817.,x))*hollow
	if ferry_basin and x>685. and x<1050. and absf(z-split)<33.:
		h=maxf(h,-1.1)
	h+=smoothstep(36.,118.,-z)*(25.+14.*sin(x*.012)+9.*sin(z*.058))
	h-=smoothstep(28.,125.,z-split)*(18.+12.*sin(x*.008))
	# The orchard descends in cultivated steps; the spring has scoured a
	# deeper channel on the opposite shoulder beyond the aqueduct.
	if x>70. and x<180.:
		var grove:=smoothstep(72.,97.,x)*(1.-smoothstep(143.,178.,x))
		h-=grove*(3.4*smoothstep(6.4,10.,z)+4.8*smoothstep(13.,17.,z)+3.2*smoothstep(21.,27.,z))*(1.-smoothstep(44.,79.,z))
		h+=grove*3.8*smoothstep(9.,19.,-z)
	elif x>405. and x<485.:
		var gorge:=smoothstep(405.,420.,x)*(1.-smoothstep(458.,485.,x))
		var bank_side:=-z+.78*sin(x*.29)
		h-=gorge*(1.8*smoothstep(7.1,10.5,bank_side)+6.7*smoothstep(14.4,20.5,bank_side))*(1.-smoothstep(23.,43.,bank_side))
		h+=gorge*(5.1*smoothstep(8.,18.,z)+4.*smoothstep(19.,31.,z))*(1.-smoothstep(45.,70.,z))
	# The waterfront occupies three cuts in the original hillside. Preserve the
	# carriage lane and the old ground at both town limits.
	if x>1493. and x<1620. and z< -5.4:
		var edge:=smoothstep(1493.,1521.,x)*(1.-smoothstep(1600.,1620.,x))
		var shore:=smoothstep(5.4,11.,-z)*(1.-smoothstep(53.,74.,-p.y))
		var upper:=.34+2.75*smoothstep(17.4,22.7,-p.y)+3.90*smoothstep(31.5,36.2,-p.y)+4.1*smoothstep(46.,51.,-p.y)
		h=lerpf(h,altitude(END)+upper,edge*shore)
	h=lerpf(h,altitude(END)-.42,smoothstep(END-55.,END-24.,x)*smoothstep(2.,7.,p.y))
	return lerpf(h,-5.2,smoothstep(END-85.,END-25.,x)*smoothstep(12.,20.,p.y))
# Interpolate the same two triangles used by the landscape. On distant hills the
# mesh is coarse, so analytic heights would leave small houses and trees floating.
func surface(p:Vector2)->Vector3:
	if ferry_basin and p.x>=Viaduct.START and p.x<=Viaduct.END:
		var lateral:=p.y-branch(p.x)
		if absf(lateral)<=Viaduct.HALF:return Viaduct.deck(self,p.x,lateral)
	var x:=floori(p.x/5.)*5
	if not terrain_rows.has(x) or not terrain_rows.has(x+5):return Vector3(p.x,ground(p),p.y)
	var a:PackedVector2Array=terrain_rows[x]
	var b:PackedVector2Array=terrain_rows[x+5]
	var t:float=(p.x-x)/5.
	var lo:=0;var hi:=a.size()-1
	while hi-lo>1:
		var mid:=floori((lo+hi)*.5)
		if lerpf(a[mid].x,b[mid].x,t)<=p.y:lo=mid
		else:hi=mid
	var low_z:=lerpf(a[lo].x,b[lo].x,t)
	var high_z:=lerpf(a[hi].x,b[hi].x,t)
	if p.y<low_z or p.y>high_z:return Vector3(p.x,ground(p),p.y)
	var diagonal:=lerpf(a[hi].x,b[lo].x,t)
	var h:float
	if p.y<=diagonal:
		var w:float=(p.y-low_z)/maxf(.00001,a[hi].x-a[lo].x)
		h=lerpf(a[lo].y,b[lo].y,t)+w*(a[hi].y-a[lo].y)
	else:
		var w:float=(high_z-p.y)/maxf(.00001,b[hi].x-b[lo].x)
		h=lerpf(a[hi].y,b[hi].y,t)+w*(b[lo].y-b[hi].y)
	return Vector3(p.x,h,p.y)
func road(x:float,old:=false,lateral:=0.)->Vector2:return Vector2(x,(branch(x) if old else center(x))+lateral)

func ferry_reserve(p:Vector2)->bool:
	if not ferry_basin or p.x<180. or p.x>1490.:return false
	return inlet.depth(self,p)>-3. or (p.x>=770. and p.x<=877. and p.y>=branch(p.x)-5. and p.y<branch(p.x)+83.)

func planting_slope_ok(p:Vector2)->bool:
	var span_x:=absf(surface(p+Vector2.RIGHT*1.5).y-surface(p-Vector2.RIGHT*1.5).y)
	var span_z:=absf(surface(p+Vector2.DOWN*1.5).y-surface(p-Vector2.DOWN*1.5).y)
	return span_x*span_x+span_z*span_z<5.76

func dry_bank(at: Vector3) -> bool:
	if ferry_reserve(Vector2(at.x,at.z)):return false
	if at.z < -44.0 or at.z > 300.0:
		return true
	var waterline := -3.8
	if at.x > END-94.0 and at.x < END+116.0 and at.z > 12.0 and at.z < 157.0:
		# The protected basin sits higher than the open sea. The sloping harbor
		# mouth joins the two levels between these pairs of rectangular shores.
		var reach := preload("res://white_sail_waterfront.gd").basin_fraction(Vector2(at.x-END, at.z))
		var basin_height := surface(road(END)).y - .9
		waterline = maxf(waterline,lerpf(basin_height,-4.09,smoothstep(0.0,1.0,reach)))
	return at.y > waterline + .18
func region(x:float)->int:
	if x<280.:return 0
	if x<FORK:return 1
	if x<JOIN:return 2
	if x<1312.:return 3
	return 4
func road_dist(p:Vector2)->float:return minf(bay_lane_gap(p),minf(absf(p.y-center(p.x)),absf(p.y-branch(p.x))))
func valid(p:Vector2)->bool:
	if ferry_basin and Viaduct.blocked(self,p,.47):return false
	if ferry_basin and p.x>180. and p.x<1490. and inlet.depth(self,p)>-.8:return false
	if p.x< -16. or p.x>END+18. or p.y<center(p.x)-40. or p.y>branch(p.x)+43.:return false
	for obstacle in solids:
		if absf(obstacle.x-p.x)<obstacle.y and Vector2(obstacle.x,obstacle.z).distance_squared_to(p)<obstacle.y*obstacle.y:return false
	return true
func vehicle_clear(p:Vector2,yaw:float)->bool:
	if not valid(p):return false
	if ferry_basin and p.x>Viaduct.START-3. and p.x<Viaduct.END+3.:
		var axle_tip:=Vector2.from_angle(yaw)*1.63
		for point in [p-axle_tip,p,p+axle_tip]:
			if Viaduct.blocked(self,point,1.05):return false
	var axle:=Vector2.from_angle(yaw)*1.63
	for obstacle in solids:
		if absf(p.x-obstacle.x)>obstacle.y+3.:continue
		var center:=Vector2(obstacle.x,obstacle.z)
		var nearest:=Geometry2D.get_closest_point_to_segment(center,p-axle,p+axle)
		if center.distance_squared_to(nearest)<pow(obstacle.y+1.02,2):return false
	return true

func tint(p:Vector2)->Color:
	var d:=road_dist(p)
	var palette:=[Color("#94a56b"),Color("#c6ac77"),Color("#a8ac82"),Color("#848c81"),Color("#bbaf83")]
	var c:Color=palette[region(p.x)]
	c=c.lightened(.075*(1.+sin(p.x*.049+p.y*.055)))
	var track:=Color("#d1b689") if absf(p.y-center(p.x))<absf(p.y-branch(p.x))+.1 else Color("#c5a77f")
	return c.lerp(track,1.-smoothstep(3.3,6.,d))

func mesh_strip(x0:int,x1:int)->void:
	var st:=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var verts:=0
	var rowsize:=0
	for x in range(x0,x1+1,5):
		var z0:=center(x);var z1:=branch(x)
		var across:Array[float]=[-180.,-100.,-55.,(-47. if x>1480 else -55.),(-36. if x>1480 else -30.),-30.,(-23. if x>1480 else -30.),-17.,(-12. if x>1480 else -17.),-9.,-5.,-3.6,0.,3.6,5.,8.]
		var intervals:=24 if ferry_basin else 9
		for k in range(1,intervals):across.append(8.+maxf(0.,z1-z0-16.)*k/float(intervals))
		var side:=maxf(z1-z0,16.)
		# Shared strip boundaries and the placement sampler use matching column indices.
		if ferry_basin:
			across.append(z1-z0)
			var shore:=inlet.coast_z(self,x)-z0
			for offset:float in [-36.,-25.,-16.,-9.,-4.,0.,4.,9.,19.]:across.append(shore+offset)
			for off:float in [18.,22.,25.,29.,34.,40.,49.,58.,69.,78.,86.,92.,98.,104.,116.]:across.append(side+off)
		for add:float in [-8.,-5.,-3.6,0.,3.6,5.,9.,16.,26.,42.,64.,110.,190.]:across.append(side+add)
		across.sort();rowsize=across.size()
		var samples:=PackedVector2Array()
		for off in across:
			var pt:=Vector2(x,z0+off)
			var pos:=Vector3(pt.x,ground(pt),pt.y)
			if ferry_basin:pos.y-=Viaduct.excavation(self,pt)
			samples.append(Vector2(pt.y,pos.y))
			var n:=Vector3(ground(pt-Vector2(.5,0))-ground(pt+Vector2(.5,0)),1.,ground(pt-Vector2(0,.5))-ground(pt+Vector2(0,.5))).normalized()
			st.set_normal(n);st.set_uv2(Vector2(inlet.depth(self,pt) if ferry_basin else -300.,0.));st.set_uv(Vector2(pt.y-z0,pt.y-z1));st.add_vertex(pos)
			verts+=1
		terrain_rows[x]=samples
	for i in range(verts-rowsize):
		if i%rowsize==rowsize-1:continue
		for idx in [i,i+rowsize,i+1,i+1,i+rowsize,i+rowsize+1]:st.add_index(idx)
	var mesh:=MeshInstance3D.new();mesh.mesh=st.commit()
	mesh.material_override=terrain_material;add_child(mesh)

func xf(at:Vector3,scale3:Vector3,yaw:=0.)->Transform3D:
	return Transform3D(Basis(Vector3.UP,yaw).scaled(scale3),at)
func scatter(mesh:Mesh,poses:Array[Transform3D],color:String,finish:Material=null)->void:
	if poses.is_empty():return
	var batch:=MultiMesh.new();batch.transform_format=MultiMesh.TRANSFORM_3D;batch.mesh=mesh;batch.instance_count=poses.size()
	for j in poses.size():batch.set_instance_transform(j,poses[j])
	var item:=MultiMeshInstance3D.new();item.multimesh=batch;item.material_override=finish if finish else a.material(color);add_child(item)
func populate()->void:
	preload("res://coast_wild_herbs.gd").plant(self)

	var rock:=preload("res://quarry_stone.gd").fieldstone()
	var post:=preload("res://road_marker.gd").shape()
	for x in range(16,int(END),6):
		var side:float=rng.randf_range(9.,69.)*(1. if rng.randf()>.50 else -1.)
		var p:=road(x,side>0.,side);var h:=rng.randf_range(2.5,6.1)
		if ferry_reserve(p) or road_dist(p)<8. or (absf(x-WATCH)<28 or absf(x-CAMP)<30 or x>END-70):continue
		var here:=surface(p)
		if region(x) in [0,2,4] or rng.randf()>.77:
			if dry_bank(here) and planting_slope_ok(p):near_trees.append(xf(here+Vector3.UP*h*.55,Vector3(h*.32,h*1.10,h*.35)))
		else:
			var span:=rng.randf_range(1.8,7.3)
			stone_transforms.append(xf(here,Vector3(span,span*rng.randf_range(.65,1.8),span*.93),rng.randf()*TAU))
		for k in 2:
			var patch:=road(x+k*2.,k==1,rng.randf_range(6.,11.)*(1. if k==1 else -1.))
			if patch.x>1515. and patch.y>center(patch.x)+4.5:continue
			if ferry_reserve(patch):continue
			grasses.append(xf(surface(patch)-Vector3.UP*.03,Vector3(1.2,.43,.9)))
	for x in range(28,int(END),23):
		for side in [-1.,1.]:
			var point:=road(x,side>0.,side*5.9)
			waystones.append(xf(surface(point)+Vector3.UP*.46,Vector3(.30,.92,.32)))
	preload("res://bell_bend_banks.gd").new().build(self)
	bend_shoulder(120.,1.)
	bend_shoulder(431.,-1.)
	for batch in [stone_transforms,grasses,near_trees,waystones]:
		for i in range(batch.size()-1,-1,-1):
			var pose:Transform3D=batch[i]
			var at:=Vector2(pose.origin.x,pose.origin.z)
			var radius:=minf(2.8,pose.basis.x.length()*.57)
			if traffic_turnout(at,radius) or orchard_work_path(at,radius):batch.remove_at(i)
	preload("res://mediterranean_canopy.gd").stand(self,preload("res://mediterranean_canopy.gd").cypress_mesh(0),near_trees)
	scatter(rock,stone_transforms,"#a19986",preload("res://quarry_stone.gd").bedrock("#aeaa92",.55));scatter(preload("res://coast_wild_herbs.gd").stock(2),grasses,"#839861",preload("res://coast_wild_herbs.gd").stock(2).surface_get_material(0));scatter(post,waystones,"#d8c6a1",preload("res://road_marker.gd").finish())

func orchard_work_path(p:Vector2,radius:float)->bool:
	if p.x<231.-radius or p.x>252.+radius:return false
	var local:=Vector2(p.x,p.y-center(p.x))
	var closest:=Geometry2D.get_closest_point_to_segment(local,Vector2(234.5,11.2),Vector2(249.8,12.7))
	return local.distance_squared_to(closest)<pow(1.45+radius,2.)

func traffic_turnout(p:Vector2,radius:=0.)->bool:
	var offset:=p.y-center(p.x)
	if p.x>=395.-radius and p.x<=465.+radius:
		var bay:=smoothstep(395.,424.,p.x)*(1.-smoothstep(438.,465.,p.x))
		if bay>.035 and absf(offset+2.+7.*bay)<2.5+radius:return true
	if p.x>=238.-radius and p.x<=261.+radius:
		if offset>5.-radius and offset<15.4+radius:
			var local:=Vector2(p.x,offset)
			var path:=[Vector2(248.,5.05),Vector2(253.,8.2),Vector2(253.,12.15),Vector2(247.,14.)]
			for i in 3:
				if local.distance_to(Geometry2D.get_closest_point_to_segment(local,path[i],path[i+1]))<.88+radius:return true
		var width:=3.05*smoothstep(238.,245.,p.x)*(1.-smoothstep(252.,261.,p.x))
		return offset>3.-radius and offset<4.6+width+radius
	return false

func bend_shoulder(apex:float,outside:float)->void:
	# Progressively closer stones trace the outside of the turn as it tightens.
	for offset in [-37.,-23.,-12.,-3.,5.,13.]:
		var p:=road(apex+offset,false,6.8*outside)
		var crest:=1.-minf(1.,absf(offset)/37.)
		var scale3:=Vector3(1.15+.55*crest,.66+.27*crest,1.02)
		var foot:=surface(p)
		stone_transforms.append(xf(foot+Vector3.UP*.28,scale3))
		if apex<200. and offset in [-23.,5.]:
			stone_transforms.append(xf(foot+Vector3.UP*.77,Vector3(.73,.41,.65)))
		elif apex>400.:
			grasses.append(xf(surface(p+Vector2(0.,-.72)),Vector3(.74,.95,.54)))
func text3(parent:Node3D,pos:Vector3,words:String,size_px:=.010)->Label3D:
	var l:=Label3D.new();parent.add_child(l);l.position=pos;l.billboard=BaseMaterial3D.BILLBOARD_ENABLED;l.text=words;l.font=preload("res://harbour_fonts.gd").body();l.font_size=30;l.pixel_size=size_px;l.modulate=Color("#ffe9b6");l.outline_size=8;return l
func block(p:Vector2,r:float)->void:solids.append(Vector3(p.x,r,p.y))
func site(p:Vector2)->Node3D:return a.group(self,surface(p))
func frameset(parent:Node3D,at:Vector3)->Node3D:
	var mount:=a.group(parent,at)
	for side in [-1,1]:
		a.beam(mount,Vector3(0,0,side*1.47),Vector3(0,4.3,side*1.47),.18,"#795b43")
		for x in [-1,1]:a.beam(mount,Vector3(x*.84,0,side*1.47),Vector3(0,2.2,side*1.47),.09,"#ad8b58")
	a.beam(mount,Vector3(0,4.33,-1.73),Vector3(0,4.33,1.73),.22,"#99714a")
	return mount
func build_sites()->void:
	var yard:=site(road(0));stations.yard=yard;frame=frameset(yard,Vector3(-3,0,-5))
	for timber:MeshInstance3D in frame.get_children():
		timber.material_override=preload("res://foundry_lift.gd").gantry_stock()
	# Light reflected off the pale casting apron reaches the striker's shadow side.
	var bounce:=OmniLight3D.new()
	frame.add_child(bounce)
	bounce.position=Vector3(-2.19,1.31,1.04)
	bounce.light_color=Color("#ffd9ac")
	bounce.light_energy=.48
	bounce.omni_range=4.5
	bounce.omni_attenuation=1.7
	bounce.light_specular=.25
	craft.villa(yard,Vector3(-19,0,-14),7.,4.4,.2,1)
	for z in [-6.52,-3.48]:
		a.column(yard,Vector3(-.5,0,z),3.)
	a.beam(yard,Vector3(-.5,3.15,-6.52),Vector3(-.5,3.15,-3.48),.25,"#ac8163")
	apprentice=a.courier(yard,true);apprentice.position=Vector3(-5.76,0,-5.98);apprentice.rotation.y=.54
	# The mould maker wears his own shop leathers, fitted after the speaking rig binds.
	var camp:=site(road(CAMP,true,10.));stations.camp=camp
	craft.cloth(camp,Vector3(0,3.3,-.8),4.2,"#b96846")
	for x in [-1.9,1.9]:a.beam(camp,Vector3(x,0,-.7),Vector3(x,3.34,-.7),.09,"#77614b")
	craft.barrel(camp,Vector3(1.8,0,1.8),.8);a.crate(camp,Vector3(-1.2,0,0),1.2)
	helper=a.courier(camp,true);helper.position=Vector3(.46,0,.2)
	var watch:=site(road(WATCH,true,8.6));stations.watch=watch
	var terrace:=a.box(watch,Vector3(0,.10,0),Vector3(6,.3,4),"#c5ad88")
	terrace.material_override=preload("res://quarry_stone.gd").blocks("#c5af8e","#91816d")
	var bench:=a.box(watch,Vector3(0,.81,0),Vector3(2.6,.24,.7),"#926f4a")
	var oak:=ShaderMaterial.new()
	oak.shader=preload("res://inn_serving_table.gdshader")
	oak.set_shader_parameter("oak_scan",preload("res://art/westwind_timber.jpg"))
	bench.material_override=oak
	for x in [-.99,.99]:a.box(watch,Vector3(x,.42,0),Vector3(.17,.7,.53),"#7b634e")
	elder=a.courier(watch,true);elder.position=Vector3(-.2,.17,-.86);elder.rotation.y=PI
	preload("res://old_ferryman.gd").new().dress(elder)
	cup=a.group(elder,Vector3(-.29,1.06,.41))
	var enamel:=ShaderMaterial.new()
	enamel.shader=preload("res://cup_enamel.gdshader")
	var cup_wall:=MeshInstance3D.new()
	cup_wall.mesh=preload("res://ferryman_cup.gd").make_shell()
	cup_wall.material_override=enamel;cup.add_child(cup_wall)
	a.ring(cup,Vector3(-.16,.02,0),.081,.022,"#a79f85").rotation.x=PI/2
	var spoon:=a.group(elder.get_node("ArmR"),Vector3(0,-.43,.08))
	a.beam(spoon,Vector3(-.02,0,0),Vector3(-.42,.04,.04),.019,"#bc9d73")
	a.ball(spoon,Vector3(-.44,.045,.04),Vector3(.15,.061,.12),"#c0aea0")
	var port:=site(road(END));stations.port=port;harbor_frame=frameset(port,Vector3(1.8,0,6.5))
	var timber:=ShaderMaterial.new()
	timber.shader=preload("res://port_oiled_timber.gdshader")
	for beam:MeshInstance3D in harbor_frame.get_children():
		beam.material_override=timber
	var pier:=ShaderMaterial.new()
	pier.shader=preload("res://white_sail_pier.gdshader")
	pier.set_shader_parameter("timber",preload("res://art/westwind_timber.jpg"))
	for j in 27:
		var plank:=a.box(port,Vector3((j-13)*.65,-.12,12.5),Vector3(.63,.28,8.6),"#ac8967")
		plank.material_override=pier
	var tower:=a.group(port,Vector3(19,0,8.3))
	var tower_stone:=a.cyl(tower,Vector3.UP*3.1,1.8,1.26,6.2,"#d5bf9b")
	tower_stone.material_override=craft.mineral("#c3b495","#9d917f")
	far_lamp=a.ball(tower,Vector3.UP*6.9,Vector3(1.1,1.35,1.1),"#ffcf72",true)
	preload("res://white_sail_exchange.gd").new().lantern(tower,far_lamp)
	beacon_lantern.build(far_lamp)
	for j in 5:a.column(port,Vector3(-7.+j*4.,-.6,16.8),1.55)
	ferry=a.group(port);boat_from=Vector3(28.,-.7,52.)
	architecture.make_ferry(ferry)
	captain=a.courier(ferry,true);preload("res://bell_household.gd").new().dress(captain,true);captain.position=Vector3(1.,.2,0);captain.rotation.y=-PI/2
	ferry.position=boat_from
	var basin:=a.box(port,Vector3(11,-1.,59.),Vector3(102.,.20,88.),"#5798a1")
	var sea_mat:=ShaderMaterial.new();sea_mat.shader=preload("res://tide_sea.gdshader");basin.material_override=sea_mat;sea_mat.set_shader_parameter("harbour_shelf",true);sea_mat.set_shader_parameter("open_cove",ferry_basin)
	for point:float in [65.,FORK-9.,FORK+95.,FORK+105.,WATCH-65.,WATCH+65.,JOIN+45.,PLATEAU+180.,END-50.]:
		var old:bool=point>FORK and point<JOIN
		var p:=road(point,old,7.)
		if ferry_basin and inlet.depth(self,p)>-2.:continue
		var shrine:=site(p)
		a.column(shrine,Vector3.ZERO,1.48);a.cyl(shrine,Vector3.UP*1.72,.39,.54,.4,"#9a785b")
		var glow:=a.ball(shrine,Vector3.UP*2.12,Vector3(.52,.71,.52),"#e8b467",true);beacons.append(glow);beacon_points.append(p);block(p,.68)
func build()->void:
	survey_bay_lane()
	if ferry_basin:
		inlet.level=-3.8
		survey_grades()
	rng.seed=31644;terrain_material.shader=preload("res://bell_ground.gdshader")
	terrain_material.set_shader_parameter("limestone_scan",preload("res://art/limestone_scan.jpg"))
	terrain_material.set_shader_parameter("shore_beds",preload("res://art/limestone_beds.jpg"))
	terrain_material.set_shader_parameter("aggregate",preload("res://art/lodge_gravel.jpg"))
	terrain_material.set_shader_parameter("hillside_scrub",preload("res://art/hillside_scrub.jpg"))
	for x in range(-30,int(END)+30,150):mesh_strip(x,x+150)
	if ferry_basin:Viaduct.build(self)
	populate();build_sites()
	if ferry_basin:inlet.build(self)
	waters=a.box(self,Vector3(END*.5,-4.,(540. if ferry_basin else 128.)),Vector3(END*2.+600,.4,(1770. if ferry_basin else 344.)),"#478e96")
	var wave:=ShaderMaterial.new();wave.shader=preload("res://tide_sea.gdshader");waters.material_override=wave;wave.set_shader_parameter("harbour_shelf",true)
	if ferry_basin:wave.set_shader_parameter("open_cove",true)
