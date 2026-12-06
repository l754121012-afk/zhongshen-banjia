extends RefCounted

# The road was cut through tilted limestone beds. Each face recedes into
# the real hillside so the shelves also have a back when viewed in orbit.
const ROCK := preload("res://bell_cutstone.gdshader")
const GRAIN := preload("res://art/lodge_gravel.jpg")
const SCAN := preload("res://art/limestone_scan.jpg")
const SECTIONS := [
	Vector4(267.,315.,-8.6,11.8),Vector4(317.,357.,-10.3,13.5),
	Vector4(384.,410.,-14.8,7.2),Vector4(1049.,1080.,-19.4,9.8),
	Vector4(1085.,1156.,-19.5,48.2),Vector4(1103.,1150.,25.5,37.4),Vector4(1260.,1299.,-17.3,10.8),
	Vector4(282.,301.,12.2,2.2),Vector4(326.,348.,14.7,3.2),
	Vector4(365.,376.,13.9,1.8),Vector4(395.,408.,15.1,2.8),Vector4(454.,491.,-39.1,10.7),
	Vector4(475.,512.,-44.5,15.8),Vector4(450.,472.,34.5,2.5)]

static func toe_distance(section:Vector4,x:float)->float:
	var u:=inverse_lerp(section.x,section.y,x)
	return absf(section.z)+2.2*sin(u*8.1)+.82*sin(u*20.6)

static func build(land:Node3D)->void:
	var material:=ShaderMaterial.new()
	material.shader=ROCK
	material.set_shader_parameter("aggregate",GRAIN)
	material.set_shader_parameter("cliff_scan",SCAN)
	for section:Vector4 in SECTIONS:
		var mesh:=SurfaceTool.new()
		mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
		mesh.set_material(material)
		section_mesh(land,mesh,section)
		var bank:=MeshInstance3D.new()
		bank.name="LimestoneCut_%d"%roundi(section.x)
		bank.mesh=mesh.commit()
		land.add_child(bank)

static func section_mesh(land:Node3D,st:SurfaceTool,span:Vector4)->void:
	var rnd:=RandomNumberGenerator.new()
	rnd.seed=roundi(span.x*79.+span.y)
	var direction:=signf(span.z)
	var x:=span.x
	var last:=PackedVector3Array()
	while x<=span.y:
		var u:=inverse_lerp(span.x,span.y,x)
		var taper:=smoothstep(0.,.13,u)*(1.-smoothstep(.81,1.,u))
		var height:=span.w*taper*(.84+.17*sin(u*10.8+span.x)+.075*cos(u*24.6))
		var edge:=toe_distance(span,x)
		var toe:Vector3=land.surface(land.road(x,false,direction*edge))
		var setback:=rnd.randf_range(-1.45,1.38)+.87*sin(u*17.1)
		var foot:=toe.y-.43
		var ridge:=Vector3(x,foot+height*.99,toe.z+direction*(4.3+height*.31+setback))
		var back:Vector3=land.surface(land.road(x,false,direction*(edge+13.+height*.58)))
		var lower_y:=height*(.27+.11*sin(u*12.))
		var upper_y:=height*(.63+.103*sin(u*11.-.8))
		var quarried:=height/maxf(span.w,1.)
		var lip:=quarried*(.31+.78*smoothstep(-.4,.7,sin(u*19.7+span.x)))
		# Fallen heel, lower bedding, overhang, recessed marl, second bed and crown.
		var row:=PackedVector3Array([
			toe+Vector3(0,-.69,0),
			Vector3(x+.22,foot+height*.12,toe.z+direction*(1.4+quarried)),
			Vector3(x+setback,foot+lower_y,toe.z+direction*(2.2+setback)),
			Vector3(x+setback,foot+lower_y+.18*quarried,toe.z+direction*(2.24+lip+setback)),
			Vector3(x+setback*.66,foot+upper_y-.22,toe.z+direction*(4.0+setback*1.3)),
			Vector3(x+setback*.66,foot+upper_y,toe.z+direction*(4.08-lip+setback*1.3)),
			Vector3(x+setback*.45,foot+upper_y+.24,toe.z+direction*(3.8+setback)),
			ridge, ridge+Vector3(0,-.23,direction*2.4),
			back-Vector3.UP*.65])
		if not last.is_empty():
			for band in row.size()-1:
				var facing:=Vector3(0,.32,-direction)
				if band in [2,5,7]:facing=Vector3.UP
				if band==4:facing=Vector3.DOWN
				if band==8:facing=Vector3(0,.37,direction)
				var tint:float=[.72,.90,1.,.67,.55,.92,.93,1.,.81][band]
				tint*=rnd.randf_range(.93,1.04)
				triangle(st,last[band],row[band],row[band+1],facing,tint)
				triangle(st,last[band],row[band+1],last[band+1],facing,tint)
		last=row
		if x==span.y:break
		x=minf(x+rnd.randf_range(2.5,5.55),span.y)

static func triangle(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,outward:Vector3,tone:float)->void:
	var normal:=(c-a).cross(b-a)
	if normal.length_squared()<.00001:return
	if normal.dot(outward)<0.:
		var swap:=b
		b=c
		c=swap
		normal=-normal
	st.set_color(Color(tone,tone,tone))
	st.set_normal(normal.normalized())
	for v:Vector3 in [a,b,c]:st.add_vertex(v)
