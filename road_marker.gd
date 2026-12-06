extends RefCounted

# Fits the existing road survey exactly, including the width and spacing of the
# stones used by drivers to read blind bends. A chamfer keeps the sun-facing lip.
static func shape()->ArrayMesh:
	var st:=SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES);st.set_smooth_group(-1)
	var prior:=PackedVector3Array()
	for ring:Vector2 in [Vector2(-.50,.49),Vector2(-.38,.50),Vector2(.25,.46),Vector2(.37,.44),Vector2(.485,.32)]:
		var v:=PackedVector3Array()
		for corner:Vector2 in [Vector2(-1.,-.74),Vector2(-.72,-1.),Vector2(.72,-1.),Vector2(1.,-.71),Vector2(1.,.72),Vector2(.74,1.),Vector2(-.76,1.),Vector2(-1.,.74)]:
			v.append(Vector3(corner.x*ring.y,ring.x+corner.x*.012+corner.y*.008,corner.y*ring.y))
		if not prior.is_empty():
			for i in 8:
				var j:=(i+1)%8
				for vertex:Vector3 in [prior[i],prior[j],v[j],prior[i],v[j],v[i]]:st.add_vertex(vertex)
		prior=v
	for i in 8:
		for vertex:Vector3 in [Vector3(0,.5,0),prior[i],prior[(i+1)%8]]:st.add_vertex(vertex)
	st.generate_normals()
	return st.commit()

static func finish()->ShaderMaterial:
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://road_marker_lime.gdshader")
	mat.set_shader_parameter("stone",preload("res://art/limestone_scan.jpg"))
	return mat
