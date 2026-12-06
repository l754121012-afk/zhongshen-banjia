extends RefCounted

# Wrap sewn from one square of madder-dyed linen. Two crossed folds draw up
# toward the side knot, and the folded hem follows the brow at a slight angle.
func sew(binding:Node3D)->void:
	var mesh:=MeshInstance3D.new()
	mesh.mesh=preload("res://art/workers/sewn_headcloth.res")
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://inn_kerchief.gdshader")
	mat.set_shader_parameter("flax",preload("res://art/kiln_linen.png"))
	mesh.material_override=mat;binding.add_child(mesh)
