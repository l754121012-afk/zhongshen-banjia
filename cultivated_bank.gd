extends RefCounted
## Dry-stone terraces follow the contours; trees and cottages share their actual planting surface.
const Olive = preload("res://lodge_olive.gd")
const Craft = preload("res://coastal_craft.gd")
const Art = preload("res://workshop.gd")
const TERRACE = preload("res://cultivated_bank.gdshader")
const RADII = [.0,.135,.23,.248,.36,.38,.49,.51,.63,.654,.76,.78,.86,.91,1.]
const LEVELS = [1.,.99,.91,.83,.79,.69,.65,.54,.49,.39,.33,.24,.19,.08,-.20]
const SIDES := 64
static var finish:ShaderMaterial

static func border(theta:float,seed_no:int)->float:
	return 1.+.105*cos(3.*theta+.51*seed_no)+.058*sin(5.*theta+seed_no)+.035*cos(8.*theta-.6)

static func site(theta:float,r:float,h:float,span:Vector3,seed_no:int)->Vector3:
	var rib:=border(theta,seed_no)
	var ridge:=1.+.15*sin(theta+seed_no)*smoothstep(0.,.45,r)+.052*cos(theta*3.-.7)*r
	var wild:=smoothstep(-.35,.70,cos(theta*1.8+seed_no))*.85
	var slope:=1.-pow(r,1.38)*1.20
	var elevation:=lerpf(h,slope,wild)
	return Vector3(cos(theta)*span.x*r*rib,span.y*elevation*ridge,sin(theta)*span.z*r*rib)

static func terrain(parent:Node3D,origin:Vector3,span:Vector3,seed_no:int,settlement:bool)->void:
	if finish==null:
		finish=ShaderMaterial.new()
		finish.shader=TERRACE
		finish.set_shader_parameter("scrub",preload("res://art/hillside_scrub.jpg"))
		finish.set_shader_parameter("rock",preload("res://art/limestone_scan.jpg"))
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tris:=[0,2,1,0,3,2]
	for row in range(1,RADII.size()):
		var wall:bool=float(LEVELS[row-1])-float(LEVELS[row])>.075 and float(RADII[row])-float(RADII[row-1])<.06
		var pigment:Color=[Color("#96a368"),Color("#bea965"),Color("#819068"),Color("#b59a5e")][(row/2+seed_no)%4]
		for j in SIDES:
			var theta:=TAU*j/SIDES
			var next:=TAU*(j+1)/SIDES
			var pts:=[site(theta,RADII[row-1],LEVELS[row-1],span,seed_no),site(next,RADII[row-1],LEVELS[row-1],span,seed_no),site(next,RADII[row],LEVELS[row],span,seed_no),site(theta,RADII[row],LEVELS[row],span,seed_no)]
			var wild:=smoothstep(-.35,.70,cos(theta*1.8+seed_no))
			var n:Vector3=(pts[3]-pts[0]).cross(pts[2]-pts[0]).normalized()
			if n.y<0.:n=-n
			if n.length_squared()<.5:n=Vector3.UP
			for idx in tris:
				st.set_normal(n)
				st.set_uv(Vector2(1.-wild if wall else 0.,float(row)))
				st.set_color(pigment.lerp(Color("#687d59"),wild*.82).srgb_to_linear())
				st.add_vertex(pts[idx])
	var hill:=MeshInstance3D.new()
	hill.mesh=st.commit()
	hill.material_override=finish
	hill.position=origin
	parent.add_child(hill)
	var clusters:=[[],[],[]]
	for row in [4,8,10]:
		var r:float=lerpf(RADII[row-1],RADII[row],.48)
		var h:float=lerpf(LEVELS[row-1],LEVELS[row],.48)
		for j in range(2,24):
			if (j/5+row+seed_no)%4==0:continue
			var theta:=TAU*j/25.+.071*sin(row*1.2)
			var at:=site(theta,r,h,span,seed_no)
			var sz:float=clampf(span.x/30.,.66,1.3)*(.89+.21*sin(j*1.8+row))
			var t:=Transform3D(Basis(Vector3.UP,j*1.7).scaled(Vector3.ONE*sz),at-Vector3.UP*.06)
			clusters[(row+j)%3].append(t)
	for k in 3:
		if clusters[k].is_empty():continue
		var grove:=MultiMesh.new()
		grove.transform_format=MultiMesh.TRANSFORM_3D
		grove.mesh=Olive.row_mesh(k)
		grove.instance_count=clusters[k].size()
		for j in clusters[k].size():grove.set_instance_transform(j,clusters[k][j])
		var trees:=MultiMeshInstance3D.new()
		trees.multimesh=grove
		hill.add_child(trees)
	if settlement:
		var hamlet:=Node3D.new()
		hill.add_child(hamlet)
		var craft:=Craft.new()
		var art:=Art.new()
		for j in 3:
			var angle:=j*2.10+seed_no
			var at:=site(angle,.106,.993,span,seed_no)
			var cottage:=craft.villa(hamlet,at,3.7+.35*j,3.0+.3*j,angle-.48,seed_no+j)
			var footing:=art.box(cottage,Vector3(0,-.86,.47),Vector3(4.6+.35*j,1.75,4.43+.26*j),"#a5977d")
			footing.material_override=preload("res://quarry_stone.gd").blocks("#a5987f","#827762")
			art.cypress(hamlet,at+Vector3(2.85,-.12,.9),1.1+j*.12)
		craft.batch(hamlet)
