extends RefCounted

# Both buildings use the 2.5 × 2.2 district-house shell. Fixtures are baked
# together per house so the individual stones and shutters share a draw call.
var surface:SurfaceTool
var tint:Color
var origin:=Transform3D.IDENTITY

func build(lodge:Node3D,press:Node3D)->void:
	detail(lodge,false,true)
	detail(press,true)

func detail(house:Node3D,is_press:bool,is_inn:=false)->void:
	surface=SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	origin=Transform3D.IDENTITY
	for side in [-1,1]:
		origin=Transform3D(Basis(Vector3.UP,side*PI*.5),Vector3(side*1.25,0,0))
		plinth(2.2,.065)
		# The gable closes the old roof cavity at the end of the ridge.
		paint("#cfbc9e")
		tri(Vector3(-1.28,2.48,.006),Vector3(0,2.96,.006),Vector3(1.28,2.48,.006))
		louvres(-side*.09,1.42,.59,.71)
		# A high timber tie and a narrow loft vent above the shutters.
		box(Vector3(0,2.45,.06),Vector3(2.55,.10,.14),"#71523f")
		box(Vector3(0,2.64,.025),Vector3(.32,.16,.035),"#403b33")
		for j in 3:box(Vector3(-.11+j*.11,2.64,.053),Vector3(.033,.16,.043),"#967650")
	for side in [-1,1]:
		origin=Transform3D(Basis(Vector3.UP,0. if side==1 else PI),Vector3(0,0,side*1.10))
		plinth(2.5,.068)
		box(Vector3(0,2.48,.075),Vector3(2.90,.15,.16),"#684631")
		for j in 9:
			box(Vector3(-1.31+j*.327,2.51,.184),Vector3(.105,.118,.28),"#93744f",Basis(Vector3.RIGHT,.23))
		if side==1:
			louvres(-.48,1.5,.59,.68)
			door(is_press)
		elif is_press:
			louvres(0,1.38,.78,.89)
	origin=Transform3D.IDENTITY
	grounded_footing(house)
	roof(is_press)
	if is_press:
		press_lean_to()
		press_door_steps(house)
	if is_inn:inn_kitchen()
	var material:=StandardMaterial3D.new()
	material.vertex_color_use_as_albedo=true
	material.roughness=.93
	material.cull_mode=BaseMaterial3D.CULL_DISABLED
	var mesh_node:=MeshInstance3D.new()
	mesh_node.name="PressJoinery" if is_press else "LodgeJoinery"
	mesh_node.mesh=surface.commit()
	mesh_node.material_override=material
	house.add_child(mesh_node)

func grounded_footing(house:Node3D)->void:
	var land=house.get_parent()
	var corners:=[Vector2(-1.289,-1.144),Vector2(1.289,-1.144),Vector2(1.289,1.144),Vector2(-1.289,1.144)]
	for i in 4:
		var a:Vector2=corners[i]
		var b:Vector2=corners[(i+1)%4]
		var wall:Vector2=b-a
		var segments:=ceili(wall.length()/.39)
		var outward:=Vector3(wall.y,0,-wall.x).normalized()
		for j in segments:
			var start:=a.lerp(b,float(j)/segments)
			var end:=a.lerp(b,float(j+1)/segments)
			var left:=Vector3(start.x,.025,start.y)
			var right:=Vector3(end.x,.025,end.y)
			var ground_l:float=house.to_local(land.surface(start_on_map(house,left))).y-.065
			var ground_r:float=house.to_local(land.surface(start_on_map(house,right))).y-.065
			if minf(ground_l,ground_r)>-.07:continue
			ground_l=minf(.014,ground_l)
			ground_r=minf(.014,ground_r)
			paint("#988873")
			quad(left,right,Vector3(right.x,ground_r,right.z),Vector3(left.x,ground_l,left.z))
			for row in ceili((.025-minf(ground_l,ground_r))/.156):
				var seam:=(right-left)*.013
				var stone_l:=left+outward*.005+seam
				var stone_r:=right+outward*.005-seam
				var y:=.019-row*.156
				var lo:=Vector3(stone_l.x,maxf(ground_l,y-.146),stone_l.z)
				var ro:=Vector3(stone_r.x,maxf(ground_r,y-.146),stone_r.z)
				var lt:=Vector3(stone_l.x,maxf(ground_l,y),stone_l.z)
				var rt:=Vector3(stone_r.x,maxf(ground_r,y),stone_r.z)
				paint(["#ad9b83","#b5a38b","#aa9984","#b9a48a"][(i+j*7+row)%4])
				quad(lt,rt,ro,lo)

func start_on_map(house:Node3D,at:Vector3)->Vector2:
	var p:=house.to_global(at)
	return Vector2(p.x,p.z)

func plinth(width:float,depth:float)->void:
	var shades:=["#aea18b","#c4af94","#b7a58d","#c9b79e","#978b79"]
	for row in 2:
		var left:=-width*.5
		var i:=0
		while left<width*.5-.001:
			var w:=minf(.28 if row==1 and i==0 else .51+.065*sin(9.7*i+row),width*.5-left)
			box(Vector3(left+w*.5,.079+row*.161,depth*.7),Vector3(maxf(.008,w-.013),.151,depth+.025*(i%2)),shades[(i*3+row)%5])
			left+=w;i+=1
	box(Vector3(0,.332,.054),Vector3(width+.07,.057,.12),"#cbb79b")

func louvres(x:float,y:float,w:float,h:float)->void:
	var timber:="#486560"
	var stone:="#d6c4a3"
	# A proud casing and a shadowed reveal enclose the dark open interior.
	box(Vector3(x,y,.148),Vector3(w+.048,h+.044,.038),"#383a35")
	for side in [-1,1]:
		box(Vector3(x+side*(w*.5+.075),y,.135),Vector3(.102,h+.17,.24),stone)
		var leaf_x:float=x+side*(w*.5+.194)
		box(Vector3(leaf_x,y,.17),Vector3(.174,h+.045,.062),timber)
		for k in 6:
			box(Vector3(leaf_x,y-h*.39+k*h*.157,.222),Vector3(.158,.078,.066),"#68847a",Basis(Vector3.RIGHT,-.48))
	box(Vector3(x,y+h*.5+.077,.15),Vector3(w+.31,.135,.27),stone)
	box(Vector3(x,y-h*.5-.047,.17),Vector3(w+.31,.085,.32),"#bfa78a")
	box(Vector3(x,y,.194),Vector3(.031,h,.06),"#877359")
	box(Vector3(x,y+.08,.194),Vector3(w,.034,.055),"#877359")

func door(is_press:bool)->void:
	var x:=.58
	var radius:=.36
	box(Vector3(x,.70,.094),Vector3(.71,1.40,.085),"#463f32")
	for j in 6:
		box(Vector3(x-.284+j*.114,.65,.161),Vector3(.107,1.25,.038),"#765a3e" if is_press else "#466661")
	for side in [-1,1]:
		for k in 5:
			box(Vector3(x+side*.407,.13+k*.26,.124),Vector3(.115,.248,.22),"#c7b495" if k%2 else "#d4c4a8")
	# Individual radial voussoirs retain the open arch silhouette over the door.
	for j in 9:
		var a:=j*PI/9.+.012
		var b:=(j+1)*PI/9.-.012
		var p:=Vector3(x,1.29,.24)
		var va:=Vector3(cos(a),sin(a),0);var vb:=Vector3(cos(b),sin(b),0)
		paint("#dac9aa" if j%3 else "#c6af8a")
		quad(p+va*radius,p+va*.475,p+vb*.475,p+vb*radius)
		quad(p+va*radius,p+vb*radius,p+vb*radius-Vector3.BACK*.12,p+va*radius-Vector3.BACK*.12)
		paint("#554733")
		tri(p-Vector3.BACK*.08,p+va*radius-Vector3.BACK*.08,p+vb*radius-Vector3.BACK*.08)
	box(Vector3(x+.2,.71,.20),Vector3(.063,.09,.08),"#b99452")
	box(Vector3(x,.048,.23),Vector3(.97,.091,.42),"#baab91")

func roof(is_press:bool)->void:
	var shades:=["#ab6349","#bb7051","#b0674a","#bf7959","#a95d43"]
	for side in [-1,1]:
		for j in 16:
			var x:=-1.39+j*.185
			# Rounded clay covers taper down over each course. The scalloped
			# ends cast small separate shadows along the eave.
			for course in 4:
				var z0:=.015+course*.344
				var z1:=z0+.36
				paint(shades[(j*7+course*3+(1 if is_press else 0))%5])
				for arc in 5:
					var a:=PI*arc/5.;var b:=PI*(arc+1)/5.
					var p0:=Vector3(x+.071*cos(a),3.096-.32*z0+.056*sin(a),side*z0)
					var p1:=Vector3(x+.071*cos(b),3.096-.32*z0+.056*sin(b),side*z0)
					var p2:=Vector3(x+.080*cos(b),3.096-.32*z1+.059*sin(b),side*z1)
					var p3:=Vector3(x+.080*cos(a),3.096-.32*z1+.059*sin(a),side*z1)
					if side==1:quad(p0,p1,p2,p3)
					else:quad(p3,p2,p1,p0)
	# Flared rim and dark opening on the chimney, visible over the tiled slope.
	box(Vector3(.83,3.56,-.47),Vector3(.48,.105,.55),"#b87850")
	box(Vector3(.83,3.619,-.47),Vector3(.27,.013,.34),"#544538")

func inn_kitchen()->void:
	# A low oven wing steps down towards the water behind the guest room.
	box(Vector3(-.38,.79,-1.49),Vector3(1.78,1.58,.94),"#d3ae82")
	box(Vector3(-.38,.15,-1.49),Vector3(1.86,.30,1.01),"#ac9373")
	var pitch:=Basis(Vector3.RIGHT,-.28)
	box(Vector3(-.38,1.71,-1.56),Vector3(2.08,.16,1.25),"#9b6347",pitch)
	for j in 12:
		box(Vector3(-1.33+j*.173,1.80,-1.56),Vector3(.070,.062,1.27),"#b77553",pitch)
	# The chimney hood stands above a shaded slot, on four brick piers.
	box(Vector3(.83,3.70,-.47),Vector3(.41,.18,.46),"#4e4036")
	for x in [-.17,.17]:
		for z in [-.19,.19]:
			box(Vector3(.83+x,3.74,-.47+z),Vector3(.085,.25,.085),"#b58460")
	box(Vector3(.83,3.88,-.47),Vector3(.59,.09,.62),"#b26e4c")
	for side in [-1,1]:
		box(Vector3(.83,3.98,-.47+side*.15),Vector3(.61,.082,.35),"#c58056",Basis(Vector3.RIGHT,side*.35))
	# Washed terracotta dado keeps the courtyard shadows warm under the awning.
	for side in [-1,1]:
		origin=Transform3D(Basis(Vector3.UP,side*PI*.5),Vector3(side*1.25,0,0))
		dado(2.19)
	origin=Transform3D(Basis.IDENTITY,Vector3(0,0,1.10))
	dado(2.49)
	# Half drawn flax curtain and the lit edge of an inside serving shelf.
	box(Vector3(-.68,1.51,.183),Vector3(.13,.59,.025),"#bd9664")
	for j in 3:
		box(Vector3(-.731+j*.043,1.51,.205),Vector3(.01,.58,.013),"#e1c89f")
	box(Vector3(-.49,1.37,.237),Vector3(.48,.039,.097),"#8c6244")
	for j in 3:
		var x:=-.56+j*.11
		box(Vector3(x,1.417,.222),Vector3(.078,.047,.057),"#bd9b66")
		box(Vector3(x,1.452,.222),Vector3(.096,.018,.067),"#e6d2a5")
	origin=Transform3D.IDENTITY

	# Open-front side kitchen. Its counter stays behind the breakfast guest;
	# the staggered roof and two dark bays distinguish the inn at cart distance.
	box(Vector3(2.01,.71,-.55),Vector3(1.59,1.42,.20),"#c6a482")
	box(Vector3(2.77,.73,.01),Vector3(.19,1.46,1.26),"#d6b791")
	box(Vector3(2.03,.35,.14),Vector3(1.48,.70,.77),"#b17f62")
	box(Vector3(2.03,.72,.14),Vector3(1.56,.09,.87),"#bfa786")
	box(Vector3(2.03,1.51,.07),Vector3(1.81,.15,1.46),"#825a43",Basis(Vector3.RIGHT,.24))
	for i in 11:
		box(Vector3(1.23+i*.158,1.61,.07),Vector3(.105,.08,1.49),"#ac694d" if i%3 else "#b97952",Basis(Vector3.RIGHT,.24))
	for x in [1.43,2.69]:
		box(Vector3(x,.70,.67),Vector3(.10,1.40,.11),"#88684d")
		box(Vector3(x,.12,.67),Vector3(.18,.24,.19),"#c6b495")
	box(Vector3(2.06,1.35,.67),Vector3(1.56,.13,.13),"#75543f")
	for i in 3:
		pottery(Vector3(1.65,.78+i*.042,.29),.173,.079,"#c8b393")
	pottery(Vector3(2.03,.77,.13),.116,.20,"#b57e50")
	pottery(Vector3(2.42,.77,.22),.17,.26,"#927a59")

	# The yard wall faces across the table. A crock of water, nested plates
	# and a drying cloth sit on its inside ledge, below the guest's eyeline.
	box(Vector3(2.45,.54,2.22),Vector3(.40,.084,1.24),"#8d7154")
	for z in [1.76,2.66]:
		box(Vector3(2.52,.43,z),Vector3(.14,.24,.09),"#a28365",Basis(Vector3.BACK,-.40))
	box(Vector3(2.42,.591,2.49),Vector3(.40,.02,.31),"#b4aa8b")
	box(Vector3(2.225,.516,2.49),Vector3(.021,.16,.31),"#ac9d80")
	for z in [2.40,2.57]:
		box(Vector3(2.211,.514,z),Vector3(.012,.16,.022),"#68817a")
	for i in 3:pottery(Vector3(2.44,.59+i*.03,2.49),.129,.047,"#d0bf99")
	pottery(Vector3(2.45,.584,1.86),.125,.178,"#b88761")

func pottery(at:Vector3,r:float,h:float,shade:String)->void:
	var profile:=[Vector2(.41,0),Vector2(.60,.10),Vector2(1.,.84),Vector2(.98,1.),Vector2(.84,.99),Vector2(.56,.33)]
	for band in profile.size()-1:
		paint("#8d7152" if band==4 else shade)
		var lo:Vector2=profile[band]
		var hi:Vector2=profile[band+1]
		for seg in 16:
			var a:=Vector3(cos(seg*TAU/16.),0,sin(seg*TAU/16.))
			var b:=Vector3(cos((seg+1)*TAU/16.),0,sin((seg+1)*TAU/16.))
			quad(at+a*r*lo.x+Vector3.UP*h*lo.y,at+a*r*hi.x+Vector3.UP*h*hi.y,at+b*r*hi.x+Vector3.UP*h*hi.y,at+b*r*lo.x+Vector3.UP*h*lo.y)

func dado(width:float)->void:
	box(Vector3(0,.54,.021),Vector3(width,.36,.043),"#b78463")
	box(Vector3(0,.746,.024),Vector3(width,.045,.049),"#d6bd92")
	box(Vector3(0,.782,.024),Vector3(width,.019,.050),"#986d51")

func press_door_steps(house:Node3D)->void:
	# Descend parallel to the facade, inside the depth of the original doorstep.
	var terrain=house.get_parent()
	var door_x:=.58
	var z:=1.334
	var last:=Vector3(-.90,0,z)
	var grade:float=house.to_local(terrain.surface(start_on_map(house,last))).y
	var count:=clampi(ceili((.07-grade)/.107),1,8)
	var run:float=(door_x-last.x)/count
	var rise:float=(.07-grade)/count
	for i in count:
		var at:=Vector3(door_x-(i+.5)*run,.07-rise*i,z)
		var base:float=house.to_local(terrain.surface(start_on_map(house,at))).y-.055
		var height:=maxf(.07,at.y-base)
		box(at-Vector3.UP*height*.5,Vector3(run+.008,height,.378),"#ad987e")
		box(at-Vector3.UP*.025,Vector3(run+.028,.054,.409),"#c4b499")

func press_lean_to()->void:
	# Against the uphill rear wall, away from the cart's swept path.
	box(Vector3(.16,1.63,-1.53),Vector3(2.35,.14,1.04),"#b26e4f",Basis(Vector3.RIGHT,-.22))
	for x in [-.87,1.16]:
		box(Vector3(x,.77,-1.93),Vector3(.12,1.54,.12),"#746045")
		box(Vector3(x,1.36,-1.74),Vector3(.075,.63,.09),"#886847",Basis(Vector3.RIGHT,.70))
	box(Vector3(.15,1.46,-1.93),Vector3(2.24,.13,.14),"#674933")
	box(Vector3(.12,.36,-1.54),Vector3(1.59,.33,.52),"#b9a489")

func paint(color:String)->void:
	tint=Color(color).srgb_to_linear()

func tri(a:Vector3,b:Vector3,c:Vector3)->void:
	var normal:Vector3=(origin.basis*((b-a).cross(c-a))).normalized()
	for v in [c,b,a]:
		surface.set_color(tint)
		surface.set_normal(normal)
		surface.add_vertex(origin*v)

func quad(a:Vector3,b:Vector3,c:Vector3,d:Vector3)->void:
	tri(a,b,c);tri(a,c,d)

func box(at:Vector3,size:Vector3,color:String,rot:=Basis.IDENTITY)->void:
	paint(color)
	var v:Array[Vector3]=[]
	for z in [-1.,1.]:
		for y in [-1.,1.]:
			for x in [-1.,1.]:v.append(at+rot*(Vector3(x,y,z)*size*.5))
	for face in [[4,5,7,6],[1,0,2,3],[5,1,3,7],[0,4,6,2],[6,7,3,2],[0,1,5,4]]:
		quad(v[face[0]],v[face[1]],v[face[2]],v[face[3]])
