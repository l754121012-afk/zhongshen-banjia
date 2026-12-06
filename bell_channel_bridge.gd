extends RefCounted

# Seven true openings. Arch rings transfer their load to shared piers; the
# stone spandrels carry a continuous water channel above the crown.
const Stone:=preload("res://quarry_stone.gd")
const Cut:=preload("res://bell_pass_cut.gd")
const RADIUS:=4.85
const SPAN:=11.4
const HALF_WIDTH:=1.18
const ROAD_X:=416.
const TURN_CLEARANCE:=7.

static func pier_z(center:float,joint:int)->float:
	return center+(joint-3.5)*SPAN-(TURN_CLEARANCE if joint<4 else 0.)

static func pier_gap(at:Vector2,yaw:float,center:float)->float:
	var axle:=Vector2.from_angle(yaw)*1.65
	var gap:=INF
	for joint in 8:
		var z:=pier_z(center,joint)
		if absf(at.y-z)>5.:continue
		var corners:=[Vector2(ROAD_X-1.4,z-1.),Vector2(ROAD_X+1.4,z-1.),Vector2(ROAD_X+1.4,z+1.),Vector2(ROAD_X-1.4,z+1.)]
		for edge in 4:
			var pair:=Geometry2D.get_closest_points_between_segments(at-axle,at+axle,corners[edge],corners[(edge+1)%4])
			gap=minf(gap,pair[0].distance_to(pair[1])-1.29)
	return gap

static func blocks(land,from:Vector2,to:Vector2,yaw:float)->bool:
	if absf(to.x-ROAD_X)>5.:return false
	var center:float=land.center(ROAD_X)
	var next:=pier_gap(to,yaw,center)
	return next<0. and next<pier_gap(from,yaw,center)-.000001

static func build(land:Node3D)->void:
	var axis:Vector3=land.surface(land.road(ROAD_X))
	var spring:=axis.y+2.90
	var deck:=spring+RADIUS+1.04
	var core:=SurfaceTool.new()
	var dressing:=SurfaceTool.new()
	for mesh:SurfaceTool in [core,dressing]:mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	core.set_material(Stone.blocks("#bdaf92","#877a68"))
	dressing.set_material(Stone.blocks("#c6b39a","#8e7963",false))
	for bay in range(-3,4):
		var z:=axis.z+bay*SPAN-(TURN_CLEARANCE if bay<0 else (TURN_CLEARANCE*.5 if bay==0 else 0.))
		arch(core,dressing,axis.x,z,spring,deck,bay)
	for joint in 8:
		var z:=pier_z(axis.z,joint)
		var bottom:=spring
		for dx:float in [-1.45,1.45]:
			for dz:float in [-.98,.98]:
				var point:Vector3=land.surface(Vector2(axis.x+dx,z+dz))
				bottom=minf(bottom,point.y-.72)
		var width:=SPAN*.5-RADIUS
		prism(core,Vector3(axis.x,bottom,z),Vector3(HALF_WIDTH+.22,.0,width+.15),spring-bottom,Vector2(HALF_WIDTH,width),.91)
		prism(dressing,Vector3(axis.x,spring-.22,z),Vector3(HALF_WIDTH+.14,0.,width+.10),.23,Vector2(HALF_WIDTH+.12,width+.10),.95)
	# Continuous beam, drip moulding and two lips of the actual channel.
	var extent:=SPAN*3.5+TURN_CLEARANCE*.5
	axis.z-=TURN_CLEARANCE*.5
	for layer:Vector4 in [Vector4(deck,HALF_WIDTH+.17,.22,.84),Vector4(deck+.22,HALF_WIDTH+.05,.42,1.)]:
		prism(dressing,Vector3(axis.x,layer.x,axis.z),Vector3(layer.y,0.,extent+.10),layer.z,Vector2(layer.y,extent+.10),layer.w)
	for side:float in [-1.,1.]:
		prism(dressing,Vector3(axis.x+side*.91,deck+.64,axis.z),Vector3(.24,0.,extent+.10),.37,Vector2(.22,extent+.10),.94)
	var mesh:=core.commit()
	dressing.commit(mesh)
	var bridge:=MeshInstance3D.new()
	bridge.name="SevenArchWatercourse"
	bridge.mesh=mesh
	bridge.visibility_range_end=610.
	bridge.visibility_range_end_margin=30.
	land.add_child(bridge)

static func arch(core:SurfaceTool,dress:SurfaceTool,x:float,z:float,spring:float,deck:float,bay:int)->void:
	var extra:=TURN_CLEARANCE*.5 if bay==0 else 0.
	for piece in 17:
		var a:=PI*piece/17.
		var b:=PI*(piece+1)/17.
		var r_outer:=RADIUS+.70
		# Leave a narrow incised joint between true radial voussoirs.
		var ca:=a+.0036 if piece>0 else a
		var cb:=b-.0036 if piece<16 else b
		var tone:=.78+.18*absf(sin(piece*4.71+bay*.63))
		for s:float in [-1.,1.]:
			var front:=x+s*(HALF_WIDTH+.11+(.058 if piece==8 else 0.))
			var mid:=x+s*HALF_WIDTH
			var lower0:=arch_point(front,z,spring,RADIUS,ca,extra)
			var lower1:=arch_point(front,z,spring,RADIUS,cb,extra)
			var upper0:=arch_point(front,z,spring,r_outer,ca,extra)
			var upper1:=arch_point(front,z,spring,r_outer,cb,extra)
			quad(dress,lower0,upper0,upper1,lower1,Vector3(s,0.,0.),tone)
			var p0:=arch_point(mid,z,spring,r_outer,a,extra)
			var p1:=arch_point(mid,z,spring,r_outer,b,extra)
			var crest0:=Vector3(mid,deck+.01,p0.z)
			var crest1:=Vector3(mid,deck+.01,p1.z)
			quad(core,p0,crest0,crest1,p1,Vector3(s,0.,0.),.93)
			quad(dress,upper0,upper1,p1,p0,Vector3(0.,1.,0.),tone*.84)
		var under:=Vector3(0.,-sin((a+b)*.5),-cos((a+b)*.5))
		quad(dress,arch_point(x-HALF_WIDTH-.10,z,spring,RADIUS,a,extra),arch_point(x+HALF_WIDTH+.10,z,spring,RADIUS,a,extra),
			arch_point(x+HALF_WIDTH+.10,z,spring,RADIUS,b,extra),arch_point(x-HALF_WIDTH-.10,z,spring,RADIUS,b,extra),under,tone*.85)
	# Wedge fill outside the springers closes the face over a shared pier.
	for s:float in [-1.,1.]:
		for end:float in [-1.,1.]:
			var i:=Vector3(x+s*HALF_WIDTH,spring,z+end*(RADIUS+.70+extra))
			var j:=Vector3(x+s*HALF_WIDTH,spring,z+end*(SPAN*.5+extra))
			quad(core,i,j,Vector3(j.x,deck+.01,j.z),Vector3(i.x,deck+.01,i.z),Vector3(s,0.,0.),.89)

static func arch_point(x:float,z:float,y:float,r:float,angle:float,extra:float)->Vector3:
	return Vector3(x,y+r*sin(angle),z+(r+extra)*cos(angle))

static func prism(st:SurfaceTool,at:Vector3,base:Vector3,h:float,top:Vector2,tone:float)->void:
	var lo:=PackedVector3Array()
	var hi:=PackedVector3Array()
	for corner:Vector2 in [Vector2(-1.,-1.),Vector2(1.,-1.),Vector2(1.,1.),Vector2(-1.,1.)]:
		lo.append(at+Vector3(corner.x*base.x,0.,corner.y*base.z))
		hi.append(at+Vector3(corner.x*top.x,h,corner.y*top.y))
	for i in 4:
		var j:=(i+1)%4
		var normal:=(lo[i]+lo[j])*.5-at
		quad(st,lo[i],hi[i],hi[j],lo[j],normal,tone)
	quad(st,hi[0],hi[1],hi[2],hi[3],Vector3.UP,tone)
	quad(st,lo[0],lo[1],lo[2],lo[3],Vector3.DOWN,tone*.82)

static func quad(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3,outward:Vector3,tone:float)->void:
	Cut.triangle(st,a,b,c,outward,tone)
	Cut.triangle(st,a,c,d,outward,tone)
