extends RefCounted

static var cheek_surface:ArrayMesh
var piece:MeshInstance3D
var pigment:ShaderMaterial
var has_script:=false
var line:=""
var syllable:=0
var syllable_time:=0.
var aperture:=0.
var width:=0.
var breath:=0.
var expression:=0.
var speaking_age:=0.
var was_speaking:=false

func fit(head:Node3D)->void:
	if not cheek_surface:
		var skin:=SurfaceTool.new()
		skin.begin(Mesh.PRIMITIVE_TRIANGLES)
		for row in 8:
			for col in 24:
				for corner:Vector2i in [Vector2i(0,0),Vector2i(1,1),Vector2i(1,0),Vector2i(0,0),Vector2i(0,1),Vector2i(1,1)]:
					var u:=float(col+corner.x)/24.
					var v:=float(row+corner.y)/8.
					var x:=(u-.5)*.293
					var y:=.102+(v-.5)*.190
					var z:=.020+.335*sqrt(maxf(.01,1.-pow(x/.38,2.)-pow((y-.25)/.34,2.)))+.016
					skin.set_uv(Vector2(u,v))
					skin.set_normal(Vector3(x*2.7,(y-.25)*3.,1.).normalized())
					skin.add_vertex(Vector3(x,y,z))
		cheek_surface=skin.commit()
	piece=MeshInstance3D.new()
	pigment=ShaderMaterial.new()
	piece.name="ArticulatedMouth"
	piece.mesh=cheek_surface
	pigment.shader=preload("res://speaker_lips.gdshader")
	piece.material_override=pigment
	piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	head.add_child(piece)

func read(words:String)->void:
	has_script=true
	if words==line:return
	line=words
	syllable=0
	syllable_time=0.
	if line.is_empty() and pigment:
		aperture=0.;width=0.;breath=0.
		pigment.set_shader_parameter("aperture",0.)
		pigment.set_shader_parameter("spread",0.)

func duration(c:String)->float:
	if c in "……":return .24
	if c in "。！？!?":return .32
	if c in "，、；：":return .21
	return .132+.016*float(c.unicode_at(0)%4)

func animate(dt:float,now:float,mood:float,speaking:bool,individual:float)->void:
	var opening:=0.
	var shape:=0.
	var inhale:=0.
	if has_script:
		syllable_time+=dt
		while syllable<line.length() and syllable_time>=duration(line[syllable]):
			syllable_time-=duration(line[syllable])
			syllable+=1
		if syllable<line.length():
			var c:=line[syllable]
			var at:=syllable_time/duration(c)
			if c in "，、；：。！？!?……":
				inhale=sin(at*PI)
			else:
				var vowel:=pow(maxf(0.,sin(PI*at)),.67)
				var stressed:=(syllable==0 or line[syllable-1] in "。！？……")
				opening=(.28+.41*vowel)*(.78+.22*float(c.unicode_at(0)%3)/2.)
				if c in "爸妈把别帮慢跑碰没摆半搬":
					opening*=smoothstep(.18,.72,at)
				if c in "啊吧哪哎看开岸帆喊港来呀大哈":opening+=.25*vowel
				if stressed:opening+=.18*vowel
				shape=-.76 if c in "我说过雾路屋不口送住钟头有手就" else (.42 if c in "你也听见呢一细里" else .05)
	else:
		if speaking and not was_speaking:speaking_age=0.
		speaking_age+=dt
		var phrasing:=fmod(speaking_age,1.83+individual*.09)
		if speaking and phrasing<1.48:
			var pulse:=.5-.5*cos(TAU*speaking_age*(3.8+.14*individual))
			opening=.14+.53*pulse
			shape=.51*sin(speaking_age*8.+individual)
		elif speaking:inhale=sin(PI*clampf((phrasing-1.48)/.35,0.,1.))
	was_speaking=speaking
	var ease:=1.-exp(-dt*24.)
	aperture=lerpf(aperture,opening,ease)
	width=lerpf(width,shape,ease)
	breath=lerpf(breath,inhale,1.-exp(-dt*11.))
	expression=lerpf(expression,mood,1.-exp(-dt*7.))
	pigment.set_shader_parameter("aperture",aperture)
	pigment.set_shader_parameter("spread",width)
	pigment.set_shader_parameter("attitude",expression)
