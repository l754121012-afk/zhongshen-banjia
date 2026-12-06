extends SceneTree
# Run headless against the game project to rebuild the fixed portrait meshes.
func _initialize()->void:
	var actor:Node3D=load("res://art/courier_acting.glb").instantiate()
	var skin:=actor.get_node("Gaze/head_E5AD80") as MeshInstance3D
	var outputs:Dictionary={"rounded_face":rounded_face(skin),"sewn_headcloth":headcloth()}
	for id:String in outputs:
		var mesh:ArrayMesh=outputs[id]
		var err:=ResourceSaver.save(mesh,"res://art/workers/"+id+".res",ResourceSaver.FLAG_COMPRESS)
		if err!=OK:push_error(error_string(err));actor.free();quit(1);return
		print(id," vertices ",mesh.surface_get_array_len(0)," indices ",mesh.surface_get_array_index_len(0))
	actor.free()
	quit()

func rounded_face(part:MeshInstance3D)->ArrayMesh:
	var smooth:=SurfaceTool.new()
	smooth.begin(Mesh.PRIMITIVE_TRIANGLES)
	for surface in part.mesh.get_surface_count():
		var arrays:=part.mesh.surface_get_arrays(surface)
		var vertices:PackedVector3Array=arrays[Mesh.ARRAY_VERTEX]
		var normals:PackedVector3Array=arrays[Mesh.ARRAY_NORMAL]
		var indices:PackedInt32Array=arrays[Mesh.ARRAY_INDEX]
		for i in range(0,indices.size(),3):
			var a:=vertices[indices[i]]
			var b:=vertices[indices[i+1]]
			var c:=vertices[indices[i+2]]
			if maxf(maxf(absf(a.length()-.5),absf(b.length()-.5)),absf(c.length()-.5))<.003:
				round_face_triangle(smooth,a,b,c,2)
			else:
				for j in 3:
					smooth.set_normal(normals[indices[i+j]])
					smooth.add_vertex(vertices[indices[i+j]])
	smooth.index()
	return smooth.commit()

func round_face_triangle(builder:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,depth:int)->void:
	if depth==0:
		for p:Vector3 in [a,b,c]:
			builder.set_normal(p.normalized())
			builder.add_vertex(p)
		return
	var ab:=(a+b).normalized()*.5
	var bc:=(b+c).normalized()*.5
	var ca:=(c+a).normalized()*.5
	round_face_triangle(builder,a,ab,ca,depth-1)
	round_face_triangle(builder,ab,b,bc,depth-1)
	round_face_triangle(builder,ca,bc,c,depth-1)
	round_face_triangle(builder,ab,bc,ca,depth-1)
func headcloth()->ArrayMesh:
	var cap:=SurfaceTool.new()
	cap.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in 28:
		for i in 80:
			for w:Vector2i in [Vector2i(0,0),Vector2i(1,1),Vector2i(1,0),Vector2i(0,0),Vector2i(0,1),Vector2i(1,1)]:
				var u:float=(i+w.x)/80.
				var v:float=(j+w.y)/28.
				var theta:=u*TAU
				var left:=cut(theta-.002,v)
				var right:=cut(theta+.002,v)
				var bottom:=cut(theta,maxf(0.,v-.002))
				var top:=cut(theta,minf(1.,v+.002))
				var n:=(right-left).cross(top-bottom).normalized()
				cap.set_normal(n)
				cap.set_uv(Vector2(u,v))
				cap.add_vertex(cut(theta,v))
	cap.index()
	return cap.commit()

func cut(theta:float,v:float)->Vector3:
	var roll:=.009*sin(theta*4.+v*3.)+.008*sin(theta*3.-v*2.)
	var skirt:=.019*sin(theta-1.)+.008*cos(2.*theta)
	var spread:=cos((maxf(0.,v-.28)/.72)*PI*.5)
	var folds:=.011*cos((v+.09*sin(theta-.3))*PI*7.)*(1.-v)
	var under:=smoothstep(0.,.08,v)*.034
	var radius:=.425*spread+under*spread+folds*(1.-smoothstep(.56,.94,v))+roll*(1.-v)
	var top:=.24*sin(v*PI*.5)
	var height:=-.088+top+skirt*(1.-v)+.061*v+.025*sin(theta+.2)*sin(v*PI)
	return Vector3(sin(theta)*radius+.053*v,height,cos(theta)*radius*.88-.048*v)
