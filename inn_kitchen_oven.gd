extends RefCounted

# A low masonry bake oven fits below the existing lean-to eaves. Model the
# chamber, arch throat and hearth in section so the mouth stays dark in daylight.
const X:=2.06
const Y:=.80
const Z:=.49
var st:=SurfaceTool.new()
var light:=SurfaceTool.new()
var draw:SurfaceTool

func quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3,tint:Color)->void:
	var n:=(b-a).cross(c-a).normalized()
	for p in [a,c,b,a,d,c]:
		draw.set_color(tint)
		draw.set_normal(n)
		draw.add_vertex(p)

func point(angle:float,r:float,z:float)->Vector3:
	return Vector3(X+cos(angle)*r,Y+.06+sin(angle)*r,z)

func build(house:Node3D)->void:
	st.begin(Mesh.PRIMITIVE_TRIANGLES);light.begin(Mesh.PRIMITIVE_TRIANGLES)
	draw=st
	for i in 20:
		var a:=PI*i/20.
		var b:=PI*(i+1)/20.
		var sand:=Color("#cfb18c").lerp(Color("#9b7758"),.12+.10*sin(3.*a))
		# Slightly flattened barrel vault runs back under the kitchen roof.
		quad(point(a,.49,Z-.08),point(b,.49,Z-.08),point(b,.49,-.40),point(a,.49,-.40),sand)
		quad(point(a,.306,Z),point(b,.306,Z),point(b,.306,Z-.33),point(a,.306,Z-.33),Color("#7c5d45"))
		quad(point(a,.308,Z-.046),point(a,.489,Z-.046),point(b,.489,Z-.046),point(b,.308,Z-.046),sand)
		for r in 3:
			var u:=a+.009
			var v:=b-.009
			var p0:=point(u,.311,Z+.005);var p1:=point(v,.311,Z+.005)
			var p2:=point(v,.405,Z+.012);var p3:=point(u,.405,Z+.012)
			if r==0:quad(p0,p1,p2,p3,Color("#aa694e") if i%3 else Color("#c58a61"))
			elif r==1:quad(p0,p3,p3-Vector3.BACK*.062,p0-Vector3.BACK*.062,Color("#92624c"))
			else:quad(p1,p0,p0-Vector3.BACK*.062,p1-Vector3.BACK*.062,Color("#916447"))
		var rear:=Vector3(X,Y+.06,Z-.329)
		quad(rear,point(a,.305,Z-.329),point(b,.305,Z-.329),rear,Color("#463b35"))
	# Worn apron and a blackened stone hearth carrying scattered live coals.
	quad(Vector3(X-.47,Y,Z+.14),Vector3(X+.47,Y,Z+.14),Vector3(X+.47,Y,Z-.36),Vector3(X-.47,Y,Z-.36),Color("#847259"))
	draw=light
	var rng:=RandomNumberGenerator.new();rng.seed=9573
	for i in 18:
		var a:=Vector3(X+rng.randf_range(-.234,.234),Y+.034+rng.randf_range(0,.027),Z-rng.randf_range(.13,.25))
		var sz:=rng.randf_range(.013,.036)
		var tint:=Color("#c65c23").lerp(Color("#f5b357"),rng.randf())
		quad(a-Vector3.RIGHT*sz,a+Vector3.UP*sz*.71,a+Vector3.RIGHT*sz,a-Vector3.UP*sz*.22,tint)
	for pair in [[st,false],[light,true]]:
		var node:=MeshInstance3D.new()
		var builder:SurfaceTool=pair[0]
		node.mesh=builder.commit()
		var finish:=ShaderMaterial.new()
		finish.shader=preload("res://inn_oven_stone.gdshader")
		finish.set_shader_parameter("embers",pair[1])
		finish.set_shader_parameter("grain",preload("res://art/limestone_scan.jpg"))
		node.material_override=finish
		house.add_child(node)
