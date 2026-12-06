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


# Tidal shoreline measured from the same survey as the driveable lanes.
# Positive depths are seaward. The two headlands narrow towards their slips.
var sampled_coast:Dictionary[int,float]={}
func coast_z(land,x:float)->float:
	var i:=roundi(x*2.)
	if absf(x*2.-i)>.00001 or x< -40. or x>1740.:return survey_coast(land,x)
	if not sampled_coast.has(i):sampled_coast[i]=survey_coast(land,x)
	return sampled_coast[i]

func survey_coast(land,x:float)->float:
	var shelf:=74.+16.*sin(x*.019)+11.*sin(x*.046)
	# Alternate long noses and narrow coves along the outer banks.
	var exposed:float=(1.-smoothstep(290.,370.,x))+smoothstep(1010.,1095.,x)*(1.-smoothstep(1395.,1480.,x))
	shelf+=exposed*(21.*sin(x*.039+.8)+9.*sin(x*.081)+5.*sin(x*.154))
	var lip:=lerpf(shelf,13.,smoothstep(702.,784.,x)*(1.-smoothstep(land.FAR_QUAY,land.FAR_QUAY+75.,x)))
	var phase:=clampf(inverse_lerp(786.,land.FAR_QUAY-2.,x),0.,1.)
	var throat:=pow(sin(PI*phase),.88)*(1.+.09*sin(phase*TAU*2.))
	var coast:float=land.branch(x)+lip-throat*minf(448.,land.branch(x)-land.center(x)-43.)
	# The orchard bends across an inland shelf. Its cliff does not follow every steering input.
	var grove:float=smoothstep(-15.,40.,x)*(1.-smoothstep(265.,360.,x))
	if grove>0.:
		var outer:=151.+21.*sin(x*.028)+8.*sin(x*.077)
		coast=lerpf(coast,maxf(outer,land.center(x)+85.),grove)
	var east:=smoothstep(1027.,1095.,x)*(1.-smoothstep(1400.,1470.,x))
	if east>0.:
		var noses:=64.*(smoothstep(1050.,1128.,x)-smoothstep(1148.,1230.,x))+48.*(smoothstep(1260.,1318.,x)-smoothstep(1334.,1390.,x))
		coast=lerpf(coast,land.branch(x)+72.+noses+8.*sin(x*.071),east)
	return coast

func depth(land,p:Vector2)->float:
	return p.y-coast_z(land,p.x)

func shore_height(land,p:Vector2,base:float)->float:
	if p.x>1530.:return base
	var weight:=1.-smoothstep(1440.,1530.,p.x)
	var z:=depth(land,p)
	var foreshore:=level-clampf(z*.42,-10.,13.)
	var old_height:=lerpf(base,foreshore,weight*smoothstep(-33.,-1.,z))
	var exposed:float=(1.-smoothstep(290.,370.,p.x))+smoothstep(1010.,1095.,p.x)*(1.-smoothstep(1395.,1480.,p.x))
	if exposed<=0. or z< -55. or z>4.:return old_height
	var joint:=3.5*sin(p.x*.084)+2.2*sin(p.x*.18+.4)
	var toe:=smoothstep(-5.,4.,-z+joint*.36)
	var bench:=smoothstep(11.,19.,-z+joint)
	var crown:=smoothstep(28.,46.,-z-joint)
	var shelf_height:=lerpf(foreshore,level+4.4,toe)
	shelf_height=lerpf(shelf_height,lerpf(level,base,.43),bench)
	return lerpf(old_height,lerpf(shelf_height,base,crown),exposed*weight)

func shore_point(land,u:float,v:float)->Vector2:
	var x:=CENTER+u*LENGTH
	return Vector2(x,coast_z(land,x)+(v+1.)*WIDTH)

func outline(land)->PackedVector2Array:
	var loop:=PackedVector2Array()
	for x in range(180,1491,5):loop.append(Vector2(x,coast_z(land,x)))
	loop.append(Vector2(1490,585));loop.append(Vector2(180,585))
	return loop

func build(land)->void:
	var foam:=SurfaceTool.new()
	foam.begin(Mesh.PRIMITIVE_TRIANGLES)
	for x in range(185,1490,3):
		var z:=coast_z(land,x)
		var next_z:=coast_z(land,x+3.)
		for uv:Vector2 in [Vector2(0.,0.),Vector2(3.,24.),Vector2(3.,0.),Vector2(0.,0.),Vector2(0.,24.),Vector2(3.,24.)]:
			var station:=x+uv.x
			var fade:=smoothstep(185.,242.,station)*(1.-smoothstep(1430.,1490.,station))
			foam.set_color(Color(1.,1.,1.,fade))
			foam.set_uv(Vector2(station,uv.y))
			foam.add_vertex(Vector3(station,level+.11,(z if uv.x==0. else next_z)+uv.y))
	var surf:=MeshInstance3D.new()
	var finish:=ShaderMaterial.new();finish.shader=preload("res://bay_surf.gdshader")
	surf.mesh=foam.commit();surf.material_override=finish;surf.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	land.add_child(surf)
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
