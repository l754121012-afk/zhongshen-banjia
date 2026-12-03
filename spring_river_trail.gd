extends Node3D

# Chronological wheel prints drive both the drawn banks and the boat's contact test.
const SPACING:=.42
const DELAY:=.65
const REACH:=26.
const HALF_WIDTH:=1.62 # Width in saves created before speed controlled the stream.
const SLOW_WIDTH:=2.32
const FAST_WIDTH:=.74
var terrain
var ribbon:=MeshInstance3D.new()
var prints:Array[Vector2]=[]
var measures:Array[float]=[]
var stamps:Array[float]=[]
var widths:Array[float]=[]
var banks:Array[float]=[]
var stations:Array[Vector2]=[]
var distances:Array[float]=[]
var elapsed:=0.
var last_cart:=Vector2.ZERO
var odometer:=0.
var front:=0.
var back:=0.
var redraw_wait:=0.
var skin:=ShaderMaterial.new()

func setup(land)->void:
	terrain=land
	add_child(ribbon)
	ribbon.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var shader:=Shader.new()
	shader.code="""
shader_type spatial;
render_mode cull_disabled;
uniform float front_m = 0.;
uniform vec4 hull = vec4(0.);
uniform vec2 bow = vec2(1.,0.);
varying vec2 ground_xz;
varying float ridge;
void vertex(){
	ground_xz=(MODEL_MATRIX*vec4(VERTEX,1.)).xz;
	float side=abs(UV.x*2.-1.);
	// The head piles up just behind its nose, then flattens down the banks.
	float crest=front_m-UV.y-.48-.62*side*side;
	ridge=exp(-crest*crest*4.);
	VERTEX.y+=ridge*.23*(1.-side*.55);
}
void fragment(){
	float edge=abs(UV.x*2.0-1.0);
	float course=UV.y*.91-TIME*.74;
	float ripple=sin(course*3.8+sin(UV.x*8.2+UV.y*.36)*1.5);
	float seam=sin(UV.y*2.1+UV.x*12.0-TIME*1.15);
	float creek=UV.x+.055*sin(course*1.2)+.034*sin(course*2.4);
	float stream=sin(creek*26.+.7*sin(course*1.8));
	vec3 deep=vec3(.029,.235,.264);
	vec3 shallow=vec3(.18,.45,.39);
	vec3 base=mix(deep,shallow,smoothstep(.20,.98,edge)+.05*sin(course*.9));
	float foam=smoothstep(.86,.98,edge+.03*seam)*smoothstep(-.75,.55,seam);
	float glint=smoothstep(.83,.999,ripple)*smoothstep(.32,.86,seam);
	float thread=smoothstep(.84,.99,stream)*smoothstep(.1,.9,sin(course*1.3+creek*14.));
	float lateral=UV.x*2.-1.;
	float nose=front_m-UV.y-.47-.60*lateral*lateral;
	float fleck=.62+.38*sin(UV.x*35.+sin(TIME*3.));
	float lip=(1.-smoothstep(.07,.24,abs(nose)))*fleck;
	float second=(1.-smoothstep(.045,.17,abs(nose-1.05)))*smoothstep(-.65,.55,seam)*.45;
	vec2 relative=ground_xz-hull.xy;
	float along=dot(relative,bow);
	float beam=abs(dot(relative,vec2(-bow.y,bow.x)));
	// A wet hull pushes water aside at the bow and leaves two widening creases.
	float aft=1.50-along;
	float fold=abs(beam-(.31+max(aft,0.)*.29));
	float wake=(1.-smoothstep(.075,.26,fold))*smoothstep(-.2,.4,aft)*(1.-smoothstep(3.,5.9,aft))*hull.z;
	float lift_wave=abs(length(vec2(along*.67,beam))-(1.08+hull.w*.90));
	float lifting=(1.-smoothstep(.07,.23,lift_wave))*sin(hull.w*3.14159);
	float crest=max(lip+second,max(wake*(.68+.23*seam),lifting));
	base=mix(base,vec3(.14,.49,.53),ridge*.70);
	ALBEDO=mix(base,vec3(.76,.90,.79),clamp(foam*.55+glint*.30+thread*.14+crest*.83,0.,.95));
	ALPHA=mix(.94,.20,smoothstep(.72,1.,edge));
	ROUGHNESS=.34;
	SPECULAR=.48;
}
"""
	skin.shader=shader
	ribbon.material_override=skin

func hull_flow(point:Vector2,heading:float,motion:float,lift:float)->void:
	skin.set_shader_parameter("hull",Vector4(point.x,point.y,motion,lift))
	skin.set_shader_parameter("bow",Vector2(cos(heading),-sin(heading)))

func reset_trail()->void:
	skin.set_shader_parameter("hull",Vector4.ZERO)
	prints.clear();measures.clear();stamps.clear();widths.clear();banks.clear()
	stations.clear();distances.clear()
	elapsed=0.;odometer=0.;front=0.;back=0.;redraw_wait=0.
	ribbon.mesh=null

func ready_water()->bool:
	return stations.size()>=2 and front-back>.2

func head_position()->Vector2:
	return follow_point(0.)

func follow_point(behind:float)->Vector2:
	if stations.is_empty():return last_cart
	var p:=clampf(front-behind,back,front)
	var i:=distances.bsearch(p)
	if i<=0:return stations[0]
	if i>=stations.size():return stations.back()
	return stations[i-1].lerp(stations[i],inverse_lerp(distances[i-1],distances[i],p))

func sampled_width(d:float)->float:
	var i:=measures.bsearch(d)
	if i<=0:return widths[0]
	if i>=widths.size():return widths.back()
	return lerpf(widths[i-1],widths[i],inverse_lerp(measures[i-1],measures[i],d))

func bank_width(d:float)->float:
	var ends:=minf(smoothstep(0.,1.7,d-back),smoothstep(0.,1.35,front-d))
	return (.12+sampled_width(d)*ends)*(.96+.085*sin(d*1.10)+.045*sin(d*2.17))

func wet_at(p:Vector2)->bool:
	if not ready_water():return false
	for i in range(1,stations.size()):
		var a:=stations[i-1];var b:=stations[i]
		var delta:=b-a
		var t:=clampf((p-a).dot(delta)/maxf(.00001,delta.length_squared()),0.,1.)
		var w:=lerpf(banks[i-1],banks[i],t)
		if p.distance_squared_to(a.lerp(b,t))<=w*w:return true
	return false

func tick(dt:float,cart:Vector2)->void:
	elapsed+=dt
	if prints.is_empty() or cart.distance_to(last_cart)>9.:
		reset_trail()
		prints.append(cart);measures.append(0.);stamps.append(0.);widths.append(SLOW_WIDTH);last_cart=cart
		return
	var distance:=cart.distance_to(last_cart)
	if distance<.001:
		# Do not interpolate a future leg through time spent parked here.
		if elapsed-stamps.back()>DELAY and front>=odometer-.001:stamps[-1]=elapsed
	else:
		if elapsed-stamps.back()>dt*1.5 and odometer>0.:
			prints.append(last_cart);measures.append(odometer);stamps.append(elapsed-dt);widths.append(widths.back())
		var outlet_speed:=distance/maxf(.00001,dt)
		var target_width:=lerpf(SLOW_WIDTH,FAST_WIDTH,smoothstep(1.5,5.,outlet_speed))
		widths.append(lerpf(widths.back(),target_width,1.-exp(-distance/.55)))
		odometer+=distance
		last_cart=cart
		prints.append(cart);measures.append(odometer);stamps.append(elapsed)
	if prints.size()>512:compact_old_prints()
	var cutoff:=elapsed-DELAY
	var i:=stamps.bsearch(cutoff)
	var new_front:=odometer
	if i==0:new_front=measures[0]
	elif i<stamps.size():new_front=lerpf(measures[i-1],measures[i],inverse_lerp(stamps[i-1],stamps[i],cutoff))
	redraw_wait-=dt
	if new_front-front<.004 or redraw_wait>0.:return
	redraw_wait=1./24.
	front=new_front;back=maxf(0.,front-REACH)
	while measures.size()>2 and measures[1]<back:
		prints.pop_front();measures.pop_front();stamps.pop_front();widths.pop_front()
	rebuild()

# Keep precise timestamps around the wavefront. Behind it, travelled distance alone
# determines the mesh, so densely sampled slow turns need only sub-bank precision.
func compact_old_prints()->void:
	var keep:=1
	for i in range(1,prints.size()):
		if i<prints.size()-1 and stamps[i]<elapsed-DELAY-.12 and measures[i]-measures[keep-1]<.12:continue
		prints[keep]=prints[i];measures[keep]=measures[i];stamps[keep]=stamps[i];widths[keep]=widths[i]
		keep+=1
	prints.resize(keep);measures.resize(keep);stamps.resize(keep);widths.resize(keep)
func sample_print(d:float)->Vector2:
	var i:=measures.bsearch(d)
	if i<=0:return prints[0]
	if i>=prints.size():return prints.back()
	return prints[i-1].lerp(prints[i],inverse_lerp(measures[i-1],measures[i],d))

func rebuild()->void:
	skin.set_shader_parameter("front_m",front)
	stations.clear();distances.clear();banks.clear()
	var count:=maxi(2,ceili((front-back)/SPACING)+1)
	for i in count:
		var d:=lerpf(back,front,float(i)/(count-1))
		distances.append(d);stations.append(sample_print(d));banks.append(bank_width(d))
	var verts:=PackedVector3Array()
	var uv:=PackedVector2Array()
	var ids:=PackedInt32Array()
	for i in count:
		var tangent:=stations[mini(i+1,count-1)]-stations[maxi(i-1,0)]
		if tangent.length_squared()<.0001 and i>0:tangent=stations[i]-stations[i-1]
		var normal:=Vector2(-tangent.y,tangent.x).normalized()
		for j in 5:
			var across:float=(j-2)*.50
			var point:=stations[i]+normal*across*banks[i]
			verts.append(Vector3(point.x,terrain.ground(point)+.10,point.y))
			uv.append(Vector2(j*.25,distances[i]))
		if i>0:
			for j in 4:
				var k:=(i-1)*5+j
				ids.append_array(PackedInt32Array([k,k+5,k+1,k+1,k+5,k+6]))
	var arrays:=[];arrays.resize(Mesh.ARRAY_MAX)
	var normals:=PackedVector3Array();normals.resize(verts.size());normals.fill(Vector3.UP)
	arrays[Mesh.ARRAY_VERTEX]=verts;arrays[Mesh.ARRAY_NORMAL]=normals;arrays[Mesh.ARRAY_TEX_UV]=uv;arrays[Mesh.ARRAY_INDEX]=ids
	var surface:=ArrayMesh.new()
	surface.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	ribbon.mesh=surface

# Save the visible centerline plus the short sequence still travelling behind the truck.
# Times are relative to the save, so loading after a long absence cannot advance the river.
func export_wake()->Dictionary:
	if prints.is_empty():return {}
	var rows:=PackedVector4Array()
	var saved_widths:=PackedFloat32Array()
	var idx:=measures.bsearch(front)
	var arrival:float=stamps[clampi(idx,0,stamps.size()-1)]
	if idx>0 and idx<measures.size() and measures[idx]>measures[idx-1]:
		arrival=lerpf(stamps[idx-1],stamps[idx],inverse_lerp(measures[idx-1],measures[idx],front))
	var head_time:=clampf(arrival-elapsed,-60.,0.)
	if stations.is_empty():
		var seed:=prints[0]
		rows.append(Vector4(seed.x,seed.y,front,head_time));saved_widths.append(widths[0])
	else:
		for i in stations.size():
			var pt:=stations[i]
			rows.append(Vector4(pt.x,pt.y,distances[i],head_time-float(stations.size()-1-i)*.016))
			saved_widths.append(sampled_width(distances[i]))
	# At rest a second row can share the last coordinate but have a newer timestamp.
	var pending:=measures.size()-idx
	var stride:=maxi(1,ceili(pending/62.))
	for i in range(idx,measures.size()):
		if i!=measures.size()-1 and (i-idx)%stride!=0:continue
		var rel:=clampf(stamps[i]-elapsed,head_time,0.)
		var last:=rows[rows.size()-1]
		if measures[i]<last.z or (is_equal_approx(measures[i],last.z) and rel<=last.w):continue
		rows.append(Vector4(prints[i].x,prints[i].y,measures[i],rel))
		saved_widths.append(widths[i])
	return {"front":front,"rows":rows,"widths":saved_widths}

func restore_wake(data:Variant)->bool:
	reset_trail()
	if not data is Dictionary:return false
	var source:Variant=data.get("rows",null)
	var head:Variant=data.get("front",null)
	if not source is PackedVector4Array or typeof(head) not in [TYPE_FLOAT,TYPE_INT]:return false
	var rows:PackedVector4Array=source
	if rows.is_empty() or rows.size()>144 or not is_finite(float(head)):return false
	var saved_widths:=PackedFloat32Array()
	if data.has("widths"):
		var source_widths:Variant=data["widths"]
		if not source_widths is PackedFloat32Array or source_widths.size()!=rows.size():return false
		saved_widths=source_widths
		for w in saved_widths:
			if not is_finite(w) or w<FAST_WIDTH-.001 or w>SLOW_WIDTH+.001:return false
	else:
		saved_widths.resize(rows.size());saved_widths.fill(HALF_WIDTH)
	var first:=rows[0]
	var last:=first
	for row in rows:
		if not row.is_finite() or absf(row.x)>10000. or absf(row.y)>10000.:return false
		if row.z<0. or row.z>10000000. or row.z<last.z or row.z-first.z>128.:return false
		if row.w< -65. or row.w>0. or row.w<last.w:return false
		var delta:=Vector2(row.x-last.x,row.y-last.y)
		if delta.length()>row.z-last.z+.05:return false
		last=row
	if float(head)<first.z-.001 or float(head)>last.z+.001 or float(head)-first.z>REACH+.05:return false
	for row in rows:
		prints.append(Vector2(row.x,row.y));measures.append(row.z);stamps.append(row.w)
	widths.assign(saved_widths)
	last_cart=prints.back();odometer=measures.back();front=clampf(float(head),first.z,odometer)
	back=maxf(first.z,front-REACH)
	if front-back>.003:rebuild()
	return true
