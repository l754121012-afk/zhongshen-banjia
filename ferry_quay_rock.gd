extends RefCounted

# The stair socket and the level working floor match all four original landings.
# Their open-sea faces follow the bedding of the local rock instead of a drum.
static func build(parent:Node3D,index:int)->void:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var sea_floor:=PackedVector3Array()
	var tide_ledge:=PackedVector3Array()
	var shoulder:=PackedVector3Array()
	var parapet:=PackedVector3Array()
	var spans:=[Vector2(8.65,6.55),Vector2(8.45,6.80),Vector2(8.70,7.25),Vector2(8.75,6.65)]
	var span:Vector2=spans[index]
	const N:=36
	for j in N:
		var a:=TAU*j/N
		var seed:=float(index)*1.47
		var fault:=sin(a*3.+seed)*.049+sin(a*7.+seed*.71)*.034
		var gate:=1.-smoothstep(-.90,-.38,cos(a))
		# The lowest nose disappears under the first steps. The civic floor
		# begins behind them, where the venue sits 1.68 m above sea level.
		var x:=9.15+cos(a)*span.x*(1.+fault)
		var z:=sin(a)*span.y*(1.+fault)
		var radial:=Vector2(cos(a),sin(a))
		sea_floor.append(Vector3(x+radial.x*.60,-1.55,z+radial.y*.75))
		tide_ledge.append(Vector3(x+radial.x*(.26+.28*sin(6.*a)), -.14+.17*sin(a*4.+seed),z+radial.y*.25))
		shoulder.append(Vector3(x-radial.x*.50,.56+.24*sin(3.*a+seed),z-radial.y*.44))
		parapet.append(Vector3(x-radial.x*(.91+gate*.65),1.68,z-radial.y*.85))
	for j in N:
		var k:=(j+1)%N
		var base:=Color("#505a62").lerp(Color("#677077"),.5+.5*sin(j*1.7+index))
		quad(st,sea_floor[j],tide_ledge[j],tide_ledge[k],sea_floor[k],base.darkened(.18))
		quad(st,tide_ledge[j],shoulder[j],shoulder[k],tide_ledge[k],base)
		quad(st,shoulder[j],parapet[j],parapet[k],shoulder[k],base.lightened(.065))
		face(st,parapet[j],Vector3(9.15,1.68,0.),parapet[k],Color("#a39983"))
	var mesh:=MeshInstance3D.new()
	mesh.mesh=st.commit()
	var stone:=ShaderMaterial.new()
	stone.shader=preload("res://ferry_quay_rock.gdshader")
	mesh.material_override=stone
	parent.add_child(mesh)

static func quad(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3,col:Color)->void:
	face(st,a,b,c,col)
	face(st,a,c,d,col)

static func face(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,col:Color)->void:
	var n:=(b-a).cross(c-a).normalized()
	for v:Vector3 in [c,b,a]:
		st.set_normal(n)
		st.set_color(col)
		st.add_vertex(v)
