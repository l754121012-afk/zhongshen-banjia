extends RefCounted

static var roofs:Dictionary={}
static var patterns:Dictionary={}

static func cover(p:Node3D,w:float,d:float,h:float,clay:String)->void:
	var key:=[w,d,h]
	var hw:=w*.5+.3
	var hd:=d*.5+.32
	var rise:=d*.24
	if not patterns.has(key):
		var roof:=SurfaceTool.new()
		roof.begin(Mesh.PRIMITIVE_TRIANGLES)
		var rows:=maxi(2,ceili(hd/.54))
		var caps:=ceili(2.*hw/.39)
		for side:float in [-1.,1.]:
			# Bedded tiles sit in lime mortar; a shaded joint must not open to sky.
			for uv:Vector2 in [Vector2(0,0),Vector2(1,1),Vector2(1,0),Vector2(0,0),Vector2(0,1),Vector2(1,1)]:
				if side>0.:uv.x=1.-uv.x
				roof.set_color(Color(.64,.59,.54))
				roof.set_normal(Vector3(0,1.,side*rise/hd).normalized())
				roof.set_uv(uv)
				roof.add_vertex(Vector3(lerpf(-hw,hw,uv.x),h+rise*(1.-uv.y)-.013,uv.y*hd*side))
			for tile in caps:
				for row in rows:
					var warm:=.5+.5*sin(tile*12.13+row*7.18+side)
					for arc in 5:
						for corner:Vector2 in [Vector2(0,0),Vector2(1,1),Vector2(1,0),Vector2(0,0),Vector2(0,1),Vector2(1,1)]:
							if side>0.:corner.x=1.-corner.x
							var part:=float(arc+corner.x)/5.
							var x:float=lerpf(-hw,hw,(tile+part)/caps)
							var down:float=(row+corner.y)/rows
							var barrel:=pow(maxf(0.,sin(part*PI)),.68)
							var y:=h+rise*(1.-down)+barrel*(.051+.009*corner.y)+.013*corner.y+.004*warm
							var z:=side*(down*hd+.021*corner.y)
							roof.set_color(Color(.86+.14*warm,.86+.12*warm,.86+.08*warm))
							roof.set_normal(Vector3(-.56*cos(part*PI),1.,side*rise/hd).normalized())
							roof.set_uv(Vector2(part,corner.y))
							roof.add_vertex(Vector3(x,y,z))
		patterns[key]=roof.commit()
	if not roofs.has(clay):
		var mat:=ShaderMaterial.new()
		mat.shader=preload("res://white_sail_roofs.gdshader")
		mat.set_shader_parameter("clay",Color(clay))
		mat.set_shader_parameter("grain",preload("res://art/lodge_gravel.jpg"))
		roofs[clay]=mat
	var tiles:=MeshInstance3D.new()
	tiles.mesh=patterns[key];tiles.material_override=roofs[clay];p.add_child(tiles)
	preload("res://workshop.gd").new().beam(p,Vector3(-hw,h+rise,0.),Vector3(hw,h+rise,0.),.13,clay)
