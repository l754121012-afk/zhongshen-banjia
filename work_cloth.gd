extends RefCounted

const Linen = preload("res://kiln_linen.gdshader")
static var swatches: Dictionary = {}

static func linen(color: String, stripes := false, loose := false) -> ShaderMaterial:
	var key := str([color, stripes, loose])
	if not swatches.has(key):
		var mat := ShaderMaterial.new()
		mat.shader = Linen
		mat.set_shader_parameter("linen", preload("res://art/kiln_linen.png"))
		mat.set_shader_parameter("dye", Color(color))
		mat.set_shader_parameter("woven_band", stripes)
		mat.set_shader_parameter("loose", loose)
		swatches[key] = mat
	return swatches[key]
