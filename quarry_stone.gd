extends RefCounted

const AGGREGATE = preload("res://art/lodge_gravel.jpg")
const CLIFF_SCAN = preload("res://art/limestone_scan.jpg")
const OUTCROP = preload("res://aegean_cliff.gdshader")
const MASONRY = preload("res://coastal_masonry.gdshader")
static var library:Dictionary={}

# Shores at the same height share one material. The few adjustable gauge stones
# retain their dry finish so successive levels never duplicate other variants.
static var tide_finishes:Dictionary={}
static func set_waterline(geometry:GeometryInstance3D,elevation:float)->void:
	var finish:=geometry.material_override as ShaderMaterial
	if not geometry.has_meta(&"dry_quarry_finish"):
		geometry.set_meta(&"dry_quarry_finish",finish)
	var dry:=geometry.get_meta(&"dry_quarry_finish") as ShaderMaterial
	var key:=[dry,elevation]
	if not tide_finishes.has(key):
		var damp:=dry.duplicate() as ShaderMaterial
		damp.set_shader_parameter("water_elevation",elevation)
		tide_finishes[key]=damp
	geometry.material_override=tide_finishes[key]

static func bedrock(tint:String,height:=.81)->ShaderMaterial:
	var key:=[tint,height]
	if not library.has(key):
		var mat:=ShaderMaterial.new()
		mat.shader=OUTCROP
		mat.set_shader_parameter("aggregate",AGGREGATE)
		mat.set_shader_parameter("cliff_scan",CLIFF_SCAN)
		mat.set_shader_parameter("tint",Color(tint))
		mat.set_shader_parameter("bed_height",height)
		library[key]=mat
	return library[key]

static func blocks(tint:String,mortar:String,courses:=true)->ShaderMaterial:
	var key:=[tint,mortar,courses]
	if not library.has(key):
		var mat:=ShaderMaterial.new()
		mat.shader=MASONRY
		mat.set_shader_parameter("aggregate",AGGREGATE)
		mat.set_shader_parameter("cliff_scan",CLIFF_SCAN)
		mat.set_shader_parameter("base",Color(tint))
		mat.set_shader_parameter("mortar",Color(mortar))
		mat.set_shader_parameter("show_courses",courses)
		library[key]=mat
	return library[key]

# One chipped fieldstone profile for the instanced road shoulder. Thickest at
# the foot, with a tilted joint and a projecting lip on its weathered side.
static func fieldstone()->ArrayMesh:
	var stone:=SurfaceTool.new()
	stone.begin(Mesh.PRIMITIVE_TRIANGLES)
	stone.set_smooth_group(-1)
	var rows:Array[PackedVector3Array]=[]
	for row in 4:
		var ring:=PackedVector3Array()
		for j in 8:
			var az:=TAU*j/8.
			var r:float=[.43,.53,.42,.29][row]
			var h:float=[-.4,.01,.21,.34][row]
			r*=1.+.10*cos(3.*az+.36)+.05*sin(2.*az+row*.5)
			ring.append(Vector3(cos(az)*r-.11*row/3.,h+.12*cos(az+.71)+.028*sin(az*3.),sin(az)*r*.91))
		rows.append(ring)
	for j in 8:
		var k:=(j+1)%8
		for row in 3:
			stone.set_color(Color.WHITE.darkened(.06*row))
			for v:Vector3 in [rows[row][j],rows[row][k],rows[row+1][k],rows[row][j],rows[row+1][k],rows[row+1][j]]:
				stone.add_vertex(v)
		stone.set_color(Color.WHITE)
		for v:Vector3 in [rows[3][j],rows[3][k],Vector3(-.13,.41,.02)]:stone.add_vertex(v)
	stone.generate_normals()
	return stone.commit()
