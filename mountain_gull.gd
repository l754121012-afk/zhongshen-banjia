extends MultiMeshInstance3D

const COUNT:=13
var builder:=SurfaceTool.new()
var wing_uv:=Vector2.ZERO

func triangle(a:Vector3,b:Vector3,c:Vector3,paint:Color)->void:
	var normal:=(c-a).cross(b-a).normalized()
	if wing_uv.x>.5 and normal.y<0.:
		var swap:=b;b=c;c=swap
		normal=-normal
	for v:Vector3 in [a,b,c]:
		builder.set_uv(wing_uv)
		builder.set_color(paint.srgb_to_linear())
		builder.set_normal(normal);builder.add_vertex(v)

func body(section:Vector3,front:Vector3,radius:Vector2,finish:Vector2,color:Color)->void:
	for i in 8:
		var angle:=TAU*i/8.;var next:=TAU*(i+1)/8.
		var v:=Vector3(0,sin(angle),cos(angle));var w:=Vector3(0,sin(next),cos(next))
		var r:=Vector3(0,radius.x,radius.y);var f:=Vector3(0,finish.x,finish.y)
		var shade:=color.darkened(.11) if sin(angle)<-.2 else color
		triangle(section+r*v,section+r*w,front+f*v,shade)
		triangle(front+f*v,section+r*w,front+f*w,shade)

func make()->void:
	builder.begin(Mesh.PRIMITIVE_TRIANGLES)
	var cream:=Color("#ddd9c6");var pearl:=Color("#dddccf")
	body(Vector3(-.34,-.01,0),Vector3(-.17,0,0),Vector2(.009,.022),Vector2(.071,.091),cream)
	body(Vector3(-.17,0,0),Vector3(.09,.024,0),Vector2(.071,.091),Vector2(.095,.10),cream)
	body(Vector3(.09,.024,0),Vector3(.21,.07,0),Vector2(.095,.10),Vector2(.067,.065),pearl)
	body(Vector3(.21,.07,0),Vector3(.28,.08,0),Vector2(.067,.065),Vector2(.030,.037),pearl)
	body(Vector3(.28,.08,0),Vector3(.37,.063,0),Vector2(.030,.037),Vector2(.002,.002),Color("#c79a52"))
	for side:float in [-1.,1.]:
		triangle(Vector3(-.17,.017,0),Vector3(-.44,.021,.105*side),Vector3(-.42,.035,0),cream)
	wing_uv=Vector2.RIGHT
	# Leading edge, raised wrist and flexed primaries, with a cambered crown.
	var leading:=[Vector3(.11,.035,.055),Vector3(.14,.122,.23),Vector3(.105,.162,.39),Vector3(.006,.136,.52),Vector3(-.135,.093,.64),Vector3(-.255,.055,.73)]
	var trailing:=[Vector3(-.17,.018,.055),Vector3(-.16,.063,.23),Vector3(-.13,.093,.39),Vector3(-.169,.088,.52),Vector3(-.211,.061,.64),Vector3(-.258,.054,.731)]
	for side:float in [-1.,1.]:
		var reflect:=Vector3(1,1,side)
		for i in leading.size()-1:
			var inner:Vector3=leading[i]*reflect;var outer:Vector3=leading[i+1]*reflect
			var back:Vector3=trailing[i]*reflect;var tip:Vector3=trailing[i+1]*reflect
			var ridge:=inner.lerp(back,.38)+Vector3.UP*.016;var r2:=outer.lerp(tip,.38)+Vector3.UP*.01
			var shade:=Color("#676d70") if i>2 else Color("#b7bab4")
			triangle(inner,outer,ridge,shade);triangle(outer,r2,ridge,shade)
			triangle(ridge,r2,back,shade.lightened(.10))
			triangle(back,r2,tip,shade.darkened(.08))
	var skin:=ShaderMaterial.new();skin.shader=preload("res://gull_flight.gdshader")
	builder.set_material(skin)
	var mesh:=builder.commit()
	builder=null
	multimesh=MultiMesh.new();multimesh.transform_format=MultiMesh.TRANSFORM_3D
	multimesh.use_custom_data=true;multimesh.mesh=mesh;multimesh.instance_count=COUNT
	custom_aabb=AABB(Vector3(-32.,-28.,-82.),Vector3(64.,86.,164.))
	cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;hide()

func position_at(land,base_x:float,i:int,wave:float)->Vector3:
	var s:=base_x+cos(wave*.31)*16.+(i%5-2)*2.5
	var p:Vector2=land.road(s,false,9.+sin(wave*.44)*11.+i*.59)
	return land.surface(p)+Vector3.UP*(6.6+sin(wave*.5)*1.8+i*.29)

func flight_pose(land,base_x:float,i:int,wave:float,camera:Camera3D)->Transform3D:
	var at:=position_at(land,base_x,i,wave)
	var forward:=at.direction_to(position_at(land,base_x,i,wave+.022))
	forward.y=clampf(forward.y,-.38,.38)
	forward=forward.normalized()
	var flank:=forward.cross(Vector3.UP).normalized()
	var facing:=Basis(forward,flank.cross(forward),flank).rotated(forward,.19*sin(wave*.33))
	if is_instance_valid(camera):
		var offset:=at-camera.global_position
		var clearance:=offset.length()
		if clearance<3.7:
			var outward:=offset/clearance if clearance>.01 else Vector3.UP
			at=camera.global_position+outward*3.7
	return Transform3D(facing,at-position)

func wing_pose(t:float,i:int)->float:
	var cycle:=fposmod(t+i*.61,3.8+.095*i)
	var strokes:=smoothstep(0.,.22,cycle)*(1.-smoothstep(1.35,1.85,cycle))
	return .49+.40*strokes*sin(cycle*9.8+i)

func flock(land,base_x:float,t:float,camera:Camera3D)->void:
	visible=base_x>=0.
	if not visible:return
	position=land.surface(land.road(base_x))
	for i in COUNT:
		multimesh.set_instance_transform(i,flight_pose(land,base_x,i,t*.66+i*.61,camera))
		multimesh.set_instance_custom_data(i,Color(wing_pose(t,i),0.,0.))
