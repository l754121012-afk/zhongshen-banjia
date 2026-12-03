extends RefCounted

func build(land:Node3D)->void:
	var random:=RandomNumberGenerator.new()
	random.seed=71581
	var chips:=SurfaceTool.new()
	chips.begin(Mesh.PRIMITIVE_TRIANGLES)
	for cluster in 36:
		var x:=random.randf_range(4.8,30.)
		var t:=clampf((x-2.)/22.,0.,1.)
		var z:=lerpf(8.5,-7.4,smoothstep(2.,24.,x))
		var tangent:=Vector2(1.,-15.9*6.*t*(1.-t)/22.).normalized()
		var normal:=tangent.orthogonal()
		var bank:=random.randf_range(1.65,2.95)*(-1. if cluster%2 else 1.)
		# Loose aggregate gathers beyond the wheel tracks.
		var center:=Vector2(x,z)+normal*bank
		for fleck in random.randi_range(3,8):
			var p:=center+tangent*random.randf_range(-.66,.66)+normal*random.randf_range(-.29,.29)
			if absf(p.x-3.)<4.9 and absf(p.y-9.)<3.:continue
			var size:=random.randf_range(.035,.14) if absf(bank)>1. else random.randf_range(.032,.077)
			var at:Vector3=land.surface(p)+Vector3.UP*.009
			var angle:=random.randf_range(0.,TAU)
			var tint:=Color("#baae8a").lerp(Color("#816c52"),random.randf())
			var cap:=at+Vector3(size*.14,size*.47,-size*.13)
			for k in 5:
				var a:=angle+k*TAU/5.
				var b:=a+TAU/5.
				chips.set_color(tint.lightened(.10) if k<2 else tint.darkened(.10))
				for v:Vector3 in [at+Vector3(cos(a)*size,.0,sin(a)*size*.74),cap,at+Vector3(cos(b)*size,.0,sin(b)*size*.74)]:
					chips.add_vertex(v)
	threshold(chips,land,random)
	chips.generate_normals()
	var gravel:=MeshInstance3D.new()
	gravel.name="LodgeLooseLimestone"
	gravel.mesh=chips.commit()
	var stone:=StandardMaterial3D.new()
	stone.vertex_color_use_as_albedo=true
	stone.vertex_color_is_srgb=true
	stone.cull_mode=BaseMaterial3D.CULL_DISABLED
	stone.roughness=.94
	gravel.material_override=stone
	gravel.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	land.add_child(gravel)

# Two worn courses lead out of the dirt into the mosaic courtyard. The apron is
# heaviest at the threshold and breaks up into isolated pieces out on the bend.
func threshold(chips:SurfaceTool,land:Node3D,random:RandomNumberGenerator)->void:
	var start:=Vector2(15.,-2.8)
	var bend:=Vector2(11.1,.45)
	var mouth:=Vector2(8.8,5.55)
	var end:=Vector2(3.9,9.1)
	for side:float in [-1.,1.]:
		for i in 36:
			var t:float=(i+.23*side)/36.
			var p:=start.bezier_interpolate(bend,mouth,end,t)
			var along:=start.bezier_derivative(bend,mouth,end,t).normalized()
			var across:=along.orthogonal()
			if t<.42 and random.randf()>.38+t:continue
			p+=across*side*(1.08+random.randf_range(-.07,.07))
			var length:=random.randf_range(.18,.36)
			var width:=random.randf_range(.12,.25)*(1.+t*.36)
			var tint:=Color("#9d835d").lerp(Color("#d3c197"),random.randf())
			var rim:=PackedVector3Array()
			for j in 6:
				var angle:=TAU*j/6.+.15
				var v:=p+along*cos(angle)*length+across*sin(angle)*width
				var top:Vector3=land.surface(v)
				if absf(v.x-3.)<=4.90 and absf(v.y-9.)<=2.90:top.y=maxf(top.y,.093)
				rim.append(top+Vector3.UP*.014)
			var crown:Vector3=(rim[0]+rim[3])*.5+Vector3.UP*.028
			for j in 6:
				chips.set_color(tint.darkened(.07) if j<2 else tint)
				for v:Vector3 in [rim[j],crown,rim[(j+1)%6]]:chips.add_vertex(v)