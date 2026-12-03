extends RefCounted

const SKIN:=preload("res://lodge_island_rock.gdshader")
const GRAIN:=preload("res://art/lodge_gravel.jpg")
const X_STEPS:=76
const Z_STEPS:=36
var surface_vertices:=PackedVector3Array()
var surface_cells:Dictionary={}

# Profile knots run west to east. Columns are x, back coast z, front coast z, ridge height.
const SHORE: Array[Vector4] = [
	Vector4(-45,-5.3,-4.2,1.4),Vector4(-41,-8,1.3,4.4),Vector4(-36,-13,4.4,7.2),
	Vector4(-32,-15.6,10.7,8.1),Vector4(-28,-17.7,16.2,9.8),Vector4(-24,-17,18.7,12.7),
	Vector4(-21,-17.5,15.7,15.4),Vector4(-17,-19.2,13.4,17.7),Vector4(-13,-19.5,14.0,19.3),
	Vector4(-10,-17.8,12.4,18.3),Vector4(-7,-16.8,10.2,17.6),Vector4(-3,-15.3,7.8,17.4),
	Vector4(1,-16.7,7.2,15.7),Vector4(5,-17.6,5.1,13.2),Vector4(9,-16,8.2,12.8),
	Vector4(13,-14.1,12,12.3),Vector4(18,-12.7,14,10.6),Vector4(23,-12,15.7,8.8),
	Vector4(26,-11.1,17.2,7.3),Vector4(30,-10.4,14.4,7.7),Vector4(33,-9.1,9.6,6.2),
	Vector4(37,-6.9,8.4,4.4),Vector4(41,-5.6,3.4,2.9),Vector4(45,-2.4,-1.1,1.1)
]

func profile(x:float)->Vector4:
	var i:=0
	while i<SHORE.size()-2 and x>SHORE[i+1].x:i+=1
	var a:=SHORE[i]
	var b:=SHORE[i+1]
	return a.lerp(b,clampf((x-a.x)/(b.x-a.x),0.,1.))

func height_at(x:float,z:float)->float:
	if absf(x)>45.:return -1.2
	var band:=profile(x)
	if z<band.y or z>band.z:return -1.2
	var ridge_z:=lerpf(band.y,band.z,.29+.055*sin(x*.19))
	var side_width:=ridge_z-band.y if z<ridge_z else band.z-ridge_z
	var u:=clampf(absf(z-ridge_z)/side_width,0.,1.)
	var shore_d:=minf(z-band.y,band.z-z)
	var weight:=smoothstep(0.,3.5,shore_d)
	var h:=band.w*(1.-.64*pow(u,1.22))
	# A high limestone spine shows behind the occupied summit, broken by a saddle.
	var rib:=exp(-pow((x+14.+.28*z)/6.8,2.)-pow((z+10.)/4.1,2.))
	var notch:=exp(-pow((x+6.2)/2.9,2.)-pow((z+10.)/3.9,2.))
	h+=2.6*minf(1.,rib*1.7)-1.35*notch
	var folds:=sin(x*.47+z*.17)*1.0+sin(x*.83-z*.51)*.53+sin(z*.91+x*.28)*.27
	h+=folds*weight
	# An oblique bed of harder rock forms a short, windward shoulder above
	# the settlement. Its shallow top steps down into a gap east of the peak.
	var ridge_local:=Vector2(x+16.6,z+9.15).rotated(-.25)
	var shelf:=maxf(absf(ridge_local.x)-4.9,absf(ridge_local.y)-2.3)
	var summit:=21.40-.076*ridge_local.x+.22*sin(ridge_local.x*.77)
	h=lerpf(summit,h,smoothstep(-.12,1.5,shelf))
	# Unevenly spaced scarps catch the light below the high shoulder.
	var fracture:=z+.95*sin(x*.49)+x*.08
	if z>ridge_z:
		h-=.88*smoothstep(.12,.64,fracture-2.)
		h-=.96*smoothstep(.05,.54,fracture-6.6)
		# A broad slip face breaks into a recessed gully and two resistant spurs.
		var gully:=exp(-pow((x+8.7+.32*z)/2.4,2.))
		var toe:=exp(-pow((x+17.-.35*z)/3.7,2.))+.72*exp(-pow((x-10.+.26*z)/3.2,2.))
		h+=(2.1*toe-2.65*gully)*weight*smoothstep(-3.,5.,z)
	h=lerpf(.27+.13*sin(x),maxf(.65,h),smoothstep(0.,1.55+.42*cos(x*.7),shore_d))
	h=table_height(x,z,h,Vector2(-19.,3.),Vector2(5.9,3.8),10.4)
	h=table_height(x,z,h,Vector2(-4.,-3.),Vector2(5.4,3.8),15.8)
	h=table_height(x,z,h,Vector2(17.,3.),Vector2(5.8,3.8),8.4)
	return h

func table_height(x:float,z:float,h:float,center:Vector2,extent:Vector2,level:float)->float:
	var outside:=(Vector2(x,z)-center).abs()-extent
	return lerpf(level,h,smoothstep(0.,3.6,outside.max(Vector2.ZERO).length()))

func build(parent:Node3D)->void:
	var tool:=SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var previous:=PackedVector3Array()
	for i in X_STEPS+1:
		var row:=PackedVector3Array()
		var station:=lerpf(-45.,45.,float(i)/X_STEPS)
		for j in Z_STEPS+1:
			var v:=float(j)/Z_STEPS
			var x:=station
			if i>0 and i<X_STEPS:x+=.28*sin(float(i)*3.12+j*1.76)
			var band:=profile(x)
			if j>0 and j<Z_STEPS:v+=.006*sin(i*.89+j*2.13)
			var z:=lerpf(band.y,band.z,v)
			z=clampf(z,band.y,band.z)
			row.append(Vector3(x,height_at(x,z),z))
		if i>0:
			for j in Z_STEPS:
				var a:=previous[j]
				var b:=row[j]
				var c:=row[j+1]
				var d:=previous[j+1]
				if (i+j)%2:
					face(tool,a,b,d);face(tool,b,c,d)
				else:
					face(tool,a,b,c);face(tool,a,c,d)
			seal(tool,row[0],previous[0])
			seal(tool,previous[Z_STEPS],row[Z_STEPS])
			var a_low:=Vector3(previous[0].x,-1.2,previous[0].z)
			var b_low:=Vector3(row[0].x,-1.2,row[0].z)
			var c_low:=Vector3(row[Z_STEPS].x,-1.2,row[Z_STEPS].z)
			var d_low:=Vector3(previous[Z_STEPS].x,-1.2,previous[Z_STEPS].z)
			face(tool,a_low,c_low,b_low);face(tool,a_low,d_low,c_low)
		if i==0 or i==X_STEPS:
			for j in Z_STEPS:
				if i==0:seal(tool,row[j],row[j+1])
				else:seal(tool,row[j+1],row[j])
		previous=row
	# The front rock faces project beyond the slopes. Recesses beneath their noses
	# remain visible from the road even at the end of the shadow cascade.
	crag_bank(tool,PackedVector2Array([
		Vector2(-12.8,3.4),Vector2(-10.,2.8),Vector2(-6.8,2.0),
		Vector2(-2.7,2.2),Vector2(.3,2.65),Vector2(3.1,2.0),Vector2(5.3,1.85)]),2.2,4.1,17)
	crag_bank(tool,PackedVector2Array([
		Vector2(-27.,9.4),Vector2(-24.4,9.7),Vector2(-21.9,9.3),
		Vector2(-18.7,9.35),Vector2(-15.5,8.75),Vector2(-13.4,8.4)]),1.65,2.9,28)
	crag_bank(tool,PackedVector2Array([
		Vector2(8.,6.2),Vector2(11.4,7.6),Vector2(15.,8.2),
		Vector2(18.5,8.6),Vector2(21.2,9.0),Vector2(24.4,9.4)]),1.9,3.15,35)
	crag_bank(tool,PackedVector2Array([
		Vector2(-22.7,-7.8),Vector2(-20.2,-7.6),Vector2(-17.7,-6.8),
		Vector2(-14.8,-6.15),Vector2(-12.6,-6.6),Vector2(-11.2,-6.55)]),.88,2.7,55)
	# On the reverse slope, prevailing weather carves two detached steps
	# beneath the woodland instead of a second copy of the front scarp.
	crag_bank(tool,PackedVector2Array([
		Vector2(-7.4,-12.3),Vector2(-10.8,-13.1),Vector2(-13.7,-13.25),
		Vector2(-17.2,-13.6),Vector2(-20.5,-13.1),Vector2(-23.4,-12.75)]),1.7,3.4,6,-1.)
	crag_bank(tool,PackedVector2Array([
		Vector2(22.,-7.1),Vector2(18.6,-8.1),Vector2(15.4,-8.9),
		Vector2(11.2,-9.1),Vector2(8.4,-9.9),Vector2(4.8,-10.4)]),1.1,2.3,48,-1.)
	# The broken blocks accumulate at the mouths of two gullies, leaving
	# bare wall between them and a low gap where the sea enters the inlet.
	for block:Vector4 in [
		Vector4(-22.,12.7,2.7,.65),Vector4(-19.7,12.4,1.6,1.20),
		Vector4(-13.3,8.0,2.9,.34),Vector4(-11.0,8.4,2.0,1.48),
		Vector4(-8.4,6.35,2.3,.55),Vector4(-7.1,5.9,1.8,1.6),
		Vector4(-5.6,6.3,1.45,-.25),Vector4(-3.8,6.8,1.25,1.8),
		Vector4(5.6,4.2,1.8,-.65),Vector4(8.3,5.6,2.5,1.25),
		Vector4(10.7,7.3,2.0,-1.46),Vector4(14.6,11.1,2.15,.96),
		Vector4(21.3,11.7,2.4,-.45),Vector4(23.9,12.48,1.55,1.32)]:
		fallen_block(tool,block)
	# Sea erosion has isolated one low leaning stack and a broken skirt in the bay.
	sea_stack(tool,Vector2(6.2,13.3),Vector3(2.35,3.56,1.30),.73)
	sea_stack(tool,Vector2(9.05,14.25),Vector3(1.26,1.16,1.06),1.85)
	var finish:=ShaderMaterial.new()
	finish.shader=SKIN
	finish.set_shader_parameter("aggregate",GRAIN)
	tool.set_material(finish)
	var island:=MeshInstance3D.new()
	island.name="LimestoneIsland"
	island.mesh=tool.commit()
	finish.set_shader_parameter("relief_map",skyline_map(island.mesh))
	parent.add_child(island)

# A bank is made of neighboring blocks with inclined tops, near-vertical faces,
# and a darker undercut. At each end the rock folds back into the parent slope.
func crag_bank(tool:SurfaceTool,crest:PackedVector2Array,depth:float,drop:float,variation:int,forward_sign:=1.)->void:
	var previous:=PackedVector3Array()
	for i in crest.size():
		var p:=crest[i]
		var side:=0. if i==0 or i==crest.size()-1 else 1.
		var reach:=depth*(.96+.58*cos(variation+i*1.64))*side
		var top:=height_at(p.x,p.y-forward_sign*1.5)-.12
		var foot_z:=p.y+forward_sign*(reach+1.45)
		var foot:=minf(height_at(p.x,foot_z)-.33,top-drop)
		var dip:=.58*sin(p.x*.77+variation)
		var lip:=Vector3(p.x+.22*cos(i*1.91),top-.22+dip,p.y+forward_sign*reach)
		var toe:=Vector3(p.x+.26*sin(i),foot,foot_z)
		var profile_row:=PackedVector3Array([
			Vector3(p.x,top-.31,p.y-forward_sign*1.8),
			lip,lip+Vector3(.34,-drop*(.31+.13*cos(i*1.42)),-.28*forward_sign),
			lip+Vector3(-.27,-drop*(.53+.10*cos(i*1.42)),-.86*side*forward_sign),
			lip+Vector3(-.23,-drop*.84,.61*side*forward_sign),
			toe,toe+Vector3(0.,-.32,-1.7*forward_sign)])
		if i>0:
			if (i+variation)%3==0 and i<crest.size()-1:
				var edge:=PackedVector3Array()
				var cut:=PackedVector3Array()
				for row_index in profile_row.size():
					edge.append(previous[row_index].lerp(profile_row[row_index],.68))
					var slip:=previous[row_index].lerp(profile_row[row_index],.81)
					slip.z-=forward_sign*(.72 if row_index>0 and row_index<5 else .24)
					slip.y-=.39
					cut.append(slip)
				join_crag(tool,previous,edge,variation+i,1.)
				join_crag(tool,edge,cut,variation+i,.66)
				join_crag(tool,cut,profile_row,variation+i+1,1.04)
			else:
				join_crag(tool,previous,profile_row,variation+i,1.)
		previous=profile_row

func join_crag(tool:SurfaceTool,left:PackedVector3Array,right:PackedVector3Array,seed_value:int,light:float)->void:
	var shades:=[Color(.98,.10,.12),Color(.94,0.,.24),Color(.56,0.,.18),
		Color(.72,0.,.36),Color(.84,0.,.47),Color(.65,0.,.27)]
	for k in left.size()-1:
		var dye:Color=shades[k]
		dye.r*=light*(.89+.10*sin(seed_value*2.97+k*.52))
		face(tool,left[k],right[k],right[k+1],dye)
		face(tool,left[k],right[k+1],left[k+1],dye)

func fallen_block(tool:SurfaceTool,b:Vector4)->void:
	var center:=Vector3(b.x,height_at(b.x,b.y),b.y)
	var rng:=RandomNumberGenerator.new()
	rng.seed=roundi((b.x+51.)*217.)
	var basal:=PackedVector3Array()
	var waist:=PackedVector3Array()
	var crown:=PackedVector3Array()
	var corners:=8
	for i in corners:
		var a:=TAU*i/corners+rng.randf_range(-.13,.13)
		var r:=rng.randf_range(.82,1.05)
		var offset:=Vector3(cos(a)*1.18,0.,sin(a)*.78)*r*b.z
		offset=offset.rotated(Vector3.UP,b.w)
		var edge:=center+offset
		var ground:=height_at(edge.x,edge.z)
		var bottom:=minf(ground-.28,center.y-b.z*.43)
		basal.append(Vector3(edge.x,bottom,edge.z))
		waist.append(center+offset+Vector3.UP*b.z*(.19+.13*sin(a)))
		crown.append(center+offset*.72+Vector3(.04,.39+.22*cos(a+b.w),-.15)*b.z)
	var top:=center+Vector3(0.,.47*b.z,-.12*b.z)
	for i in corners:
		var j:=(i+1)%corners
		var shadow:=Color(.69+.09*cos(i+b.w),0.,.32)
		face(tool,basal[i],basal[j],waist[j],shadow)
		face(tool,basal[i],waist[j],waist[i],shadow)
		var side:=Color(.84+.11*sin(i*1.82+b.w),0.,.50)
		face(tool,waist[i],waist[j],crown[j],side)
		face(tool,waist[i],crown[j],crown[i],side)
		face(tool,crown[i],crown[j],top,Color(.99,.17,.68))

func sea_stack(tool:SurfaceTool,center:Vector2,extent:Vector3,bearing:float)->void:
	var lower:=PackedVector3Array()
	var rings:=[Vector3(-.42,1.16,0),Vector3(.11,1.,0),Vector3(.26,.67,-.10),
		Vector3(.47,.75,-.04),Vector3(.78,.67,-.11),Vector3(.97,.42,-.17)]
	var shades:=[.66,.79,.55,.91,.99]
	for j in rings.size():
		var ring:Vector3=rings[j]
		var rim:=PackedVector3Array()
		for i in 8:
			var angle:=TAU*i/8.+bearing
			var radius:=ring.y*(.85+.16*sin(i*2.41+bearing))
			var uneven:=.07*sin(i*2.2+bearing)
			var offset:=Vector3(extent.x*cos(angle)*radius+ring.z*extent.x,
				extent.y*(ring.x+uneven),extent.z*sin(angle)*radius)
			rim.append(Vector3(center.x,0,center.y)+offset.rotated(Vector3.UP,bearing))
		if j>0:
			for i in 8:
				var next:=(i+1)%8
				var hue:=Color(float(shades[j-1]),0.,.32)
				face(tool,lower[i],lower[next],rim[next],hue)
				face(tool,lower[i],rim[next],rim[i],hue)
		if j==rings.size()-1:
			var top:=Vector3(center.x-extent.x*.15,extent.y*1.01,center.y)
			for i in 8:face(tool,rim[i],rim[(i+1)%8],top,Color(.98,.12,.64))
		lower=rim

func face(tool:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,dye:=Color.WHITE)->void:
	var normal:=(c-a).cross(b-a).normalized()
	tool.set_color(dye)
	tool.set_normal(normal)
	tool.add_vertex(a);tool.add_vertex(b);tool.add_vertex(c)

func seal(tool:SurfaceTool,a:Vector3,b:Vector3)->void:
	var low_a:=Vector3(a.x,-1.2,a.z)
	var low_b:=Vector3(b.x,-1.2,b.z)
	face(tool,a,b,low_b);face(tool,a,low_b,low_a)

# Rasterize the upper silhouette in island space once. The rock shader uses it
# for contact shadows from the adjoining ledges even beyond the sun cascade.
func skyline_map(mesh:ArrayMesh)->ImageTexture:
	const WIDTH:=144
	const DEPTH:=72
	var heights:=PackedFloat32Array()
	heights.resize(WIDTH*DEPTH)
	heights.fill(-1.5)
	surface_vertices=mesh.surface_get_arrays(0)[Mesh.ARRAY_VERTEX]
	surface_cells.clear()
	var verts:=surface_vertices
	for i in range(0,verts.size(),3):
		var a:=verts[i]
		var b:=verts[i+1]
		var c:=verts[i+2]
		var u:=Vector2((b.x-a.x)*1.5,(b.z-a.z)*1.5)
		var v:=Vector2((c.x-a.x)*1.5,(c.z-a.z)*1.5)
		var det:=u.cross(v)
		if absf(det)<.002:continue
		var mins:=Vector2i((Vector2(minf(a.x,minf(b.x,c.x)),minf(a.z,minf(b.z,c.z)))/4.).floor())
		var maxs:=Vector2i((Vector2(maxf(a.x,maxf(b.x,c.x)),maxf(a.z,maxf(b.z,c.z)))/4.).floor())
		for cz in range(mins.y,maxs.y+1):
			for cx in range(mins.x,maxs.x+1):
				var cell:=Vector2i(cx,cz)
				if not surface_cells.has(cell):surface_cells[cell]=[]
				surface_cells[cell].append(i)
		var p:=Vector2((a.x+48.)*1.5-.5,(a.z+24.)*1.5-.5)
		var lo:Vector2i=Vector2i((p+u.min(v).min(Vector2.ZERO)).floor()).max(Vector2i.ZERO)
		var hi:Vector2i=Vector2i((p+u.max(v).max(Vector2.ZERO)).ceil()).min(Vector2i(WIDTH-1,DEPTH-1))
		for z in range(lo.y,hi.y+1):
			for x in range(lo.x,hi.x+1):
				var d:=Vector2(x,z)-p
				var s:=d.cross(v)/det
				var t:=u.cross(d)/det
				if minf(s,t)<0. or s+t>1.:continue
				var h:=a.y+(b.y-a.y)*s+(c.y-a.y)*t
				var k:=x+z*WIDTH
				heights[k]=maxf(heights[k],h)
	var grayscale:=PackedByteArray()
	grayscale.resize(heights.size())
	for i in heights.size():
		grayscale[i]=roundi(clampf((heights[i]+2.)/26.,0.,1.)*255.)
	var image:=Image.create_from_data(WIDTH,DEPTH,false,Image.FORMAT_R8,grayscale)
	return ImageTexture.create_from_image(image)
# Supports use the visible triangulation, including protruding rock noses.
# Sampling only the analytic slope can suspend a tree at a narrow shelf edge.
func rendered_height_at(x:float,z:float)->float:
	if surface_vertices.is_empty():return height_at(x,z)
	var cell:=Vector2i((Vector2(x,z)/4.).floor())
	var result:=-1.2
	for i:int in surface_cells.get(cell,[]):
		var a:=surface_vertices[i]
		var b:=surface_vertices[i+1]
		var c:=surface_vertices[i+2]
		var u:=Vector2(b.x-a.x,b.z-a.z)
		var v:=Vector2(c.x-a.x,c.z-a.z)
		var d:=Vector2(x-a.x,z-a.z)
		var denominator:=u.cross(v)
		var along_u:=d.cross(v)/denominator
		var along_v:=u.cross(d)/denominator
		if minf(along_u,along_v)<-.00001 or along_u+along_v>1.00001:continue
		result=maxf(result,a.y+(b.y-a.y)*along_u+(c.y-a.y)*along_v)
	return result