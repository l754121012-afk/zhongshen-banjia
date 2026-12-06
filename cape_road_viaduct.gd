extends RefCounted
# The road crosses a seasonal wash on five masonry vaults. Deck sampling is
# shared between the rendered ribbon and the truck's ground query.
const START:=1210.
const END:=1290.
const SPAN:=16.
const HALF:=8.5
const Course:=preload("res://bell_channel_bridge.gd")
const Stone:=preload("res://quarry_stone.gd")

static func excavation(land,p:Vector2)->float:
	if p.x<=START or p.x>=END:return 0.
	var along:=smoothstep(START,START+21.,p.x)*(1.-smoothstep(END-18.,END,p.x))
	var lateral:float=p.y-land.branch(p.x)
	return along*20.*smoothstep(-70.,-18.,lateral)*(1.-smoothstep(86.,144.,lateral))

static func deck(land,x:float,lateral:float)->Vector3:
	# Stations lie one metre apart, matching the visual deck triangles.
	var i:=floorf(x)
	var t:=x-i
	var a:Vector2=land.road(i,true)
	var b:Vector2=land.road(i+1.,true)
	var h:=lerpf(land.ground(a),land.ground(b),t)
	return Vector3(x,h+.045,lerpf(a.y,b.y,t)+lateral)

static func blocked(land,p:Vector2,margin:float)->bool:
	if p.x<START+1. or p.x>END-1.:return false
	return absf(absf(p.y-land.branch(p.x))-(HALF-.10))<margin

static func build(land)->void:
	var stone:=SurfaceTool.new()
	var carriage:=SurfaceTool.new()
	stone.begin(Mesh.PRIMITIVE_TRIANGLES);carriage.begin(Mesh.PRIMITIVE_TRIANGLES)
	stone.set_material(Stone.blocks("#bcab8d","#8f7968"))
	carriage.set_material(Stone.blocks("#c3af8d","#a7957a"))
	for i in range(int(START),int(END)):
		var x:=float(i)
		var t:=fposmod(x-START,SPAN)
		var a:=deck(land,x,0.);var b:=deck(land,x+1.,0.)
		var outer0:=sqrt(maxf(0.,1.-pow((t-8.)/7.,2.)))
		var outer1:=sqrt(maxf(0.,1.-pow((t+1.-8.)/7.,2.)))
		var depth_a:=27. if t<1. else 9.8-7.6*outer0
		var depth_b:=27. if t>=15. else 9.8-7.6*outer1
		var front:=Vector3.BACK*HALF
		Course.quad(carriage,a-front,b-front,b+front,a+front,Vector3.UP,.93)
		for side:float in [-1.,1.]:
			var u:=a+side*front;var v:=b+side*front
			var lip:=Vector3.UP*.65
			Course.quad(stone,u-Vector3.UP*depth_a,v-Vector3.UP*depth_b,v+lip,u+lip,Vector3.BACK*side,.89)
			var edge:=Vector3.BACK*side*.55
			Course.quad(stone,u+lip,v+lip,v+lip-edge,u+lip-edge,Vector3.UP,.98)
			Course.quad(stone,u+lip-edge,v+lip-edge,v-edge,u-edge,-Vector3.BACK*side,.90)
		Course.quad(stone,a-front-Vector3.UP*depth_a,b-front-Vector3.UP*depth_b,b+front-Vector3.UP*depth_b,a+front-Vector3.UP*depth_a,Vector3.DOWN,.73)
	var bridge:=MeshInstance3D.new()
	bridge.name="CapeRoadViaduct"
	bridge.mesh=stone.commit();carriage.commit(bridge.mesh)
	land.add_child(bridge)
