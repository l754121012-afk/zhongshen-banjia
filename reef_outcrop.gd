extends RefCounted

# Flat, dipping stone beds share a single mesh. The submerged base extends
# under the waterline, so the shape survives a low camera or a side approach.
static func build(parent:Node3D,rock:Vector3)->ShaderMaterial:
	var stone:=SurfaceTool.new()
	stone.begin(Mesh.PRIMITIVE_TRIANGLES)
	var seed_angle:=fmod(rock.x*1.7+rock.z*.38,TAU)
	block(stone,Vector3.ZERO,Vector2(rock.y*.91,rock.y*.62),.98,seed_angle)
	block(stone,Vector3(rock.y*.39,0.,rock.y*.34),Vector2(rock.y*.58,rock.y*.36),.61,seed_angle+.20)
	block(stone,Vector3(-rock.y*.62,0.,-rock.y*.13),Vector2(rock.y*.40,rock.y*.27),.42,seed_angle-.17)
	var wet:=ShaderMaterial.new()
	wet.shader=preload("res://reef_basalt.gdshader")
	var body:=MeshInstance3D.new()
	body.mesh=stone.commit()
	body.material_override=wet
	parent.add_child(body)
	return wet

static func block(st:SurfaceTool,at:Vector3,size:Vector2,h:float,angle:float)->void:
	var ridge:=PackedVector3Array()
	var ledge:=PackedVector3Array()
	var base:=PackedVector3Array()
	for i in 8:
		var a:=TAU*i/8.+angle*.13
		var spread:=.90+.11*sin(i*3.6+angle)
		var flat:=Vector3(cos(a)*size.x*spread,0,sin(a)*size.y*spread).rotated(Vector3.UP,angle)
		var lean:=Vector3(.18,0,-.11).rotated(Vector3.UP,angle)*size.x
		base.append(at+flat*1.10+Vector3.DOWN*.4)
		ledge.append(at+flat*(.94+.08*sin(a*2.))+Vector3.UP*(.21+.085*cos(a)))
		ridge.append(at+flat*.60+lean+Vector3.UP*h*(.53+.24*cos(a+.6)+.047*sin(a*3.)))
	var peak:=at+Vector3(.16*size.x,h,-.12*size.y).rotated(Vector3.UP,angle)
	for i in 8:
		var k:=(i+1)%8
		face(st,base[i],ledge[i],ledge[k])
		face(st,base[i],ledge[k],base[k])
		face(st,ledge[i],ridge[i],ridge[k])
		face(st,ledge[i],ridge[k],ledge[k])
		face(st,ridge[i],peak,ridge[k])

static func face(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3)->void:
	var n:=(b-a).cross(c-a).normalized()
	for v:Vector3 in [c,b,a]:
		st.set_normal(n)
		st.add_vertex(v)
