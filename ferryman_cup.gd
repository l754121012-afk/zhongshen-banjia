extends RefCounted

static func make_shell()->ArrayMesh:
	# Cross-section goes around the rolled rim and back down inside the mug.
	var profile:Array[Vector2]=[
		Vector2(.002,-.145),Vector2(.111,-.145),Vector2(.132,-.125),
		Vector2(.155,.083),Vector2(.158,.105),Vector2(.169,.114),
		Vector2(.170,.124),Vector2(.164,.130),Vector2(.151,.125),
		Vector2(.148,.105),Vector2(.124,-.110),Vector2(.002,-.110)]
	var mesh:=SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var corners:=[Vector2i(0,0),Vector2i(0,1),Vector2i(1,1),Vector2i(0,0),Vector2i(1,1),Vector2i(1,0)]
	for i in profile.size()-1:
		for j in 56:
			for k:Vector2i in corners:
				var a:=TAU*float(j+k.y)/56.
				var section:=profile[i+k.x]
				var nick:=smoothstep(.965,.998,cos(a-2.39))*smoothstep(.078,.121,section.y)
				mesh.set_uv(Vector2(float(j+k.y)/56.,section.y))
				mesh.add_vertex(Vector3(section.x*cos(a),section.y-.019*nick,section.x*sin(a)))
	mesh.generate_normals()
	return mesh.commit()
