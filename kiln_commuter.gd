extends RefCounted

const Art = preload("res://workshop.gd")
const Linen = preload("res://kiln_linen.gdshader")
static var swatches: Dictionary = {}
var art := Art.new()

func linen(color: String, stripes := false, loose := false) -> ShaderMaterial:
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

# The tie has a broad stitched base, a bias-cut tip and a little free movement.
func scarf_end(parent: Node3D, at: Vector3, longer: bool) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in 6:
		var t := i / 5.
		var width := lerpf(.096,.016,t)
		for side in [-1.,1.]:
			st.set_uv(Vector2((side+1.)*.5,t))
			st.set_normal(Vector3(.3,.1,-1.).normalized())
			var z := -.08 - t * (.26 if longer else .14) + .04*sin(t*PI)
			st.add_vertex(Vector3(t*(.29 if longer else .40)+width*side,-t*(.39 if longer else .18)+side*.025*t,z))
	var strip := MeshInstance3D.new()
	strip.mesh = st.commit()
	parent.add_child(strip)
	strip.position = at
	strip.material_override = linen("#be5940",true,true)

func dress(actor: Node3D) -> void:
	for part: MeshInstance3D in actor.find_children("*","MeshInstance3D",true,false):
		if part.name in [&"head_E7D8B9", &"head_E4A647"]:
			# The courier wings and their brass rivets are separate from the eyes and tunic.
			part.hide()
		var pigment := String(part.name).trim_prefix("body_").trim_prefix("head_")
		match pigment:
			"267A73": part.material_override = linen("#546e74")
			"B95747": part.material_override = linen("#b4533c")
			"BC5849": part.hide() # Remove the courier's projecting cap peak.
	var scarf := art.group(actor,Vector3(0,1.805,-.024))
	scarf.name = "KilnKerchief"
	scarf.rotation.z = -.085
	var binding := art.cyl(scarf,Vector3.ZERO,.423,.428,.158,"#b4533c",24)
	binding.scale.z = .90
	binding.material_override = linen("#b4533c",true)
	var knot := art.ball(scarf,Vector3(.32,.0,-.21),Vector3(.23,.16,.20),"#b4533c",true)
	knot.material_override = linen("#c06548")
	scarf_end(scarf,knot.position,true)
	scarf_end(scarf,knot.position,false)
	var smock := art.ball(actor,Vector3(0,.87,.12),Vector3(.76,.72,.50),"#415866",true)
	smock.material_override = linen("#465f65")
	var arm := actor.get_node("ArmR") as Node3D
	var cuff := art.cyl(arm,Vector3(0,-.10,0),.147,.144,.22,"#a74936",14)
	cuff.scale.z = 1.08
	cuff.material_override = linen("#a74936",true)
	var clasp := art.ball(actor,Vector3(.235,1.125,.259),Vector3(.131,.13,.064),"#509d91")
	var glaze := art.material("#509d91")
	glaze.roughness = .25
	glaze.metallic_specular = .68
	clasp.material_override = glaze
