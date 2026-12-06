extends RefCounted
## Shore survey in the old ferry road's local coordinates.
const CENTER:=784.
const LENGTH:=83.
const WIDTH:=40.
const OFFSET:=60.
var level:=0.
var floats:Array[Node3D]=[]
var glasses:Array[StandardMaterial3D]=[]
var last_count:=-1

func signal_lights(count:int,clock:float)->void:
	for i in floats.size():
		var buoy:=floats[i]
		buoy.position.y=level+.10+.10*sin(clock*1.7+i)
		buoy.rotation.z=.036*sin(clock*1.3+i*2.)
		if count!=last_count:
			var lit:=i<count
			glasses[i].albedo_color=Color("#ffdc84") if lit else Color("#417a73")
			glasses[i].emission_enabled=lit
	last_count=count


func radius(land,p:Vector2)->float:
	return Vector2((p.x-CENTER)/LENGTH,(p.y-land.branch(p.x)-OFFSET)/WIDTH).length()

func shore_height(land,p:Vector2,base:float)->float:
	if absf(p.x-CENTER)>LENGTH*1.23:return base
	var r:=radius(land,p)
	if r>=1.23:return base
	var shore:=level+lerpf(-2.7,1.05,smoothstep(.83,1.08,r))
	return lerpf(shore,base,smoothstep(1.07,1.23,r))

func shore_point(land,u:float,v:float)->Vector2:
	var x:=CENTER+u*LENGTH
	return Vector2(x,land.branch(x)+OFFSET+v*WIDTH)

func outline(land)->PackedVector2Array:
	var loop:=PackedVector2Array()
	for i in 97:loop.append(shore_point(land,cos(TAU*i/96.),sin(TAU*i/96.)))
	return loop

func build(land)->void:
	var mesh:=SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(64):
		var lo:float=cos(PI*i/64.)
		var hi:float=cos(PI*(i+1)/64.)
		var near0:Vector2=shore_point(land,lo,-sin(PI*i/64.))
		var far0:Vector2=shore_point(land,lo,sin(PI*i/64.))
		var near1:Vector2=shore_point(land,hi,-sin(PI*(i+1)/64.))
		var far1:Vector2=shore_point(land,hi,sin(PI*(i+1)/64.))
		for p:Vector2 in [near0,far1,near1,near0,far0,far1]:
			mesh.set_normal(Vector3.UP);mesh.set_uv(p*.08);mesh.add_vertex(Vector3(p.x,level,p.y))
	var sheet:=MeshInstance3D.new()
	sheet.mesh=mesh.commit()
	var water:=ShaderMaterial.new()
	water.shader=preload("res://tide_sea.gdshader")
	sheet.material_override=water;land.add_child(sheet)
	# The ferry landing spans the bank and reaches open water.
	var bank:=shore_point(land,0.,-1.)
	var dock=land.a.group(land,Vector3(bank.x,level+.86,bank.y))
	for i in range(-6,10):
		land.a.box(dock,Vector3(0,0,i*.70),Vector3(2.3,.15,.67),"#92765a")
	for z in [-3.,1.,5.8]:
		for x in [-1.03,1.03]:
			land.a.cyl(dock,Vector3(x,-.9,z),.12,.14,2.7,"#665443",8)

	for marker:Vector2 in [Vector2(-.35,.20),Vector2(-.15,.48),Vector2(.20,.70)]:
		var loc:=shore_point(land,marker.x,marker.y)
		var buoy=land.a.group(land,Vector3(loc.x,level+.1,loc.y))
		land.a.cyl(buoy,Vector3.ZERO,.72,.56,.58,"#9d5537",10)
		land.a.cyl(buoy,Vector3.UP*.61,.18,.13,1.2,"#70563e",8)
		var lens=land.a.ball(buoy,Vector3.UP*1.45,Vector3(.76,1.04,.76),"#417a73",true)
		var glass:=StandardMaterial3D.new()
		glass.emission=Color("#f4ab50");glass.emission_energy_multiplier=1.7;glass.roughness=.25
		lens.material_override=glass
		land.a.cyl(buoy,Vector3.UP*1.94,.49,.13,.24,"#59604e",8)
		floats.append(buoy);glasses.append(glass)
