extends RefCounted

# A rubble core retains the bank. Separate unequal coping stones reveal where
# the wall turns, subsides, or meets the field, even in a glancing driving view.
const RUBBLE := preload("res://bell_field_wall.gdshader")
const GRAIN := preload("res://art/lodge_gravel.jpg")
static var materials:Array[ShaderMaterial]=[]
const Cut := preload("res://bell_pass_cut.gd")

static func build(land:Node3D,trace:PackedVector2Array,uphill:float,exposed:float,seed_value:int)->void:
	if trace.size()<2:return
	var rng:=RandomNumberGenerator.new()
	rng.seed=seed_value
	var core:=SurfaceTool.new()
	var crown:=SurfaceTool.new()
	for surface:SurfaceTool in [core,crown]:surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	if materials.is_empty():
		for capstone in [false,true]:
			var mat:=ShaderMaterial.new()
			mat.shader=RUBBLE
			mat.set_shader_parameter("aggregate",GRAIN)
			mat.set_shader_parameter("cliff_scan",Cut.SCAN)
			mat.set_shader_parameter("coping",capstone)
			materials.append(mat)
	core.set_material(materials[0])
	crown.set_material(materials[1])
	for i in trace.size()-1:
		var a:=row(land,trace[i],uphill,exposed)
		var b:=row(land,trace[i+1],uphill,exposed)
		for k in 3:
			var outward:=Vector3(0.,0.,(-uphill if k==0 else uphill))
			if k==1:outward=Vector3.UP
			quad(core,a[k],b[k],b[k+1],a[k+1],outward,.90)
		if i==0:quad(core,a[0],a[1],a[2],a[3],Vector3.LEFT,.86)
		if i==trace.size()-2:quad(core,b[0],b[1],b[2],b[3],Vector3.RIGHT,.86)
	var start:=trace[0].x
	var end:=trace[-1].x
	var x:=start
	var segment:=0
	while x<end-.12:
		var next:=minf(end,x+rng.randf_range(.69,1.67))
		while segment<trace.size()-2 and trace[segment+1].x<x:segment+=1
		var far_segment:=segment
		while far_segment<trace.size()-2 and trace[far_segment+1].x<next:far_segment+=1
		var a:=cap(land,along(trace,segment,x+.023),uphill,exposed,rng)
		var b:=cap(land,along(trace,far_segment,next-.023),uphill,exposed,rng)
		var tone:=rng.randf_range(.76,.99)
		for k in 5:
			var facing:=Vector3(0.,.11,(-uphill if k<2 else uphill))
			if k==2:facing=Vector3.UP
			quad(crown,a[k],b[k],b[k+1],a[k+1],facing,tone)
		for k in range(1,5):
			Cut.triangle(crown,a[0],a[k],a[k+1],Vector3.LEFT,tone)
			Cut.triangle(crown,b[0],b[k],b[k+1],Vector3.RIGHT,tone)
		x=next
	var item:=MeshInstance3D.new()
	var combined:=core.commit()
	crown.commit(combined)
	item.name="FieldRetainingWall_%d"%roundi(start)
	item.mesh=combined
	item.visibility_range_end=225.
	item.visibility_range_end_margin=17.
	land.add_child(item)

static func along(trace:PackedVector2Array,i:int,x:float)->Vector2:
	return trace[i].lerp(trace[i+1],clampf(inverse_lerp(trace[i].x,trace[i+1].x,x),0.,1.))

static func head(land:Node3D,p:Vector2,uphill:float,exposed:float)->Vector3:
	var base:Vector3=land.surface(p)
	var soil:Vector3=land.surface(p+Vector2(0.,uphill*.91))
	base.y=maxf(base.y,soil.y)+exposed+.087*sin(p.x*.33)
	return base

static func row(land:Node3D,p:Vector2,uphill:float,exposed:float)->PackedVector3Array:
	var crest:=head(land,p,uphill,exposed)
	var face:Vector3=land.surface(p-Vector2(0.,uphill*.55))-Vector3.UP*.35
	var back:Vector3=land.surface(p+Vector2(0.,uphill*.52))-Vector3.UP*.35
	return PackedVector3Array([face,crest-Vector3(0.,0.,uphill*.30),crest+Vector3(0.,0.,uphill*.29),back])

static func cap(land:Node3D,p:Vector2,uphill:float,exposed:float,rng:RandomNumberGenerator)->PackedVector3Array:
	var c:=head(land,p,uphill,exposed)
	var width:=rng.randf_range(.31,.41)
	var height:=rng.randf_range(.11,.22)
	var shape:=PackedVector3Array()
	for yz:Vector2 in [Vector2(-.035,-width*.93),Vector2(height*.55,-width),Vector2(height,-width+.07),Vector2(height*.94,width-.08),Vector2(height*.53,width),Vector2(-.035,width*.90)]:
		shape.append(c+Vector3(0.,yz.x,uphill*yz.y))
	return shape

static func quad(mesh:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,d:Vector3,outward:Vector3,tone:float)->void:
	Cut.triangle(mesh,a,b,c,outward,tone)
	Cut.triangle(mesh,a,c,d,outward,tone)
