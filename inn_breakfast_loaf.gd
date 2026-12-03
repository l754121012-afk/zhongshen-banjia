extends RefCounted

enum Portion { WHOLE, OPEN_LOAF, HEEL }
const CUT:=.39
const LENGTH:=.30
const AROUND:=40
const ALONG:=54
static var baked:Dictionary={}

# The loose heel and the loaf left in the basket share one irregular tear.
static func bread_mesh(portion:Portion)->ArrayMesh:
	if baked.has(portion):return baked[portion]
	var surface:=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var start:float=asin(CUT) if portion==Portion.HEEL else -PI*.5
	var finish:float=asin(CUT) if portion==Portion.OPEN_LOAF else PI*.5
	for column in ALONG+1:
		var u:=lerpf(start,finish,float(column)/ALONG)
		for ring in AROUND+1:
			var angle:=TAU*ring/AROUND
			var normal_u:=clampf(u,-PI*.5+.002,PI*.5-.002)
			var along:=crust(normal_u+.001,angle)-crust(normal_u-.001,angle)
			var circle:=crust(normal_u,angle+.001)-crust(normal_u,angle-.001)
			surface.set_normal(circle.cross(along).normalized())
			surface.set_uv2(Vector2.ZERO)
			surface.add_vertex(crust(u,angle))
	for column in ALONG:
		for ring in AROUND:
			var a:=column*(AROUND+1)+ring
			var b:=a+AROUND+1
			for index:int in [a,b,a+1,b,b+1,a+1]:surface.add_index(index)
	if portion!=Portion.WHOLE:
		var base:=(ALONG+1)*(AROUND+1)
		var face_normal:=Vector3.RIGHT if portion==Portion.OPEN_LOAF else Vector3.LEFT
		for radial in 7:
			for ring in AROUND+1:
				var angle:=TAU*ring/AROUND
				var t:=radial/6.
				var edge:=crust(asin(CUT),angle)
				var middle:=Vector3(LENGTH*CUT,.076,0)
				var face:=middle.lerp(edge,t)
				face.x+=.008*sin(angle*5.+t*7.)*sin(t*PI)*t
				surface.set_normal(face_normal)
				surface.set_uv2(Vector2(t,1.))
				surface.add_vertex(face)
		for radial in 6:
			for ring in AROUND:
				var a:=base+radial*(AROUND+1)+ring
				var b:=a+AROUND+1
				var indices:Array=[a,a+1,b,b,a+1,b+1] if portion==Portion.OPEN_LOAF else [a,b,a+1,b,b+1,a+1]
				for index in indices:surface.add_index(index)
	var finish_mat:=ShaderMaterial.new()
	finish_mat.shader=preload("res://inn_bread_crust.gdshader")
	surface.set_material(finish_mat)
	var mesh:=surface.commit()
	baked[portion]=mesh
	return mesh

static func crust(u:float,angle:float)->Vector3:
	var length_coord:=sin(u)
	var radius:=maxf(0.,cos(u))
	var z:=sin(angle)*.149*radius*(1.+.056*sin(u*4.+.5))
	var rise:=cos(angle)
	var y:=.077+radius*rise*(.155 if rise>0. else .095)
	y=maxf(y,-.004+.005*cos(u*2.))
	var x:=length_coord*LENGTH
	var top:=smoothstep(.10,.76,rise)*smoothstep(.15,.56,radius)
	var mark:=absf(fposmod(x*7.6-z*2.85+.5,1.)-.5)
	y+=top*(.010*exp(-pow((mark-.13)/.07,2.))-.022*exp(-pow(mark/.08,2.)))
	x+=.008*sin(angle*3.+.7)*radius + .005*cos(angle*7.)*radius
	return Vector3(x,y,z)
