extends RefCounted

func make(holder:Node3D)->Node3D:
	var piece:=Node3D.new()
	holder.add_child(piece)
	var bread=preload("res://inn_breakfast_loaf.gd")
	var heel:=MeshInstance3D.new()
	heel.mesh=bread.bread_mesh(bread.Portion.HEEL)
	heel.material_override=heel.mesh.surface_get_material(0).duplicate()
	piece.add_child(heel)
	heel.rotation.y=-PI*.5
	heel.position=Vector3(0.,-.012,-.138)
	return piece
