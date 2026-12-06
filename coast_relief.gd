extends RefCounted
## Marching squares sampled from the same elevation function as the truck wheels.
## Return pairs of map-space vertices for a single batched canvas draw.
static func lines(terrain,area:Rect2,columns:int,rows:int,interval:float)->PackedVector2Array:
	var points:=PackedVector2Array()
	var heights:=PackedFloat32Array()
	var cell:=area.size/Vector2(columns,rows)
	for z in rows+1:
		for x in columns+1:
			var p:=area.position+Vector2(x,z)*cell
			points.append(p);heights.append(terrain.ground(p))
	var traces:=PackedVector2Array()
	for z in rows:
		for x in columns:
			var a:=z*(columns+1)+x
			var indices:=[a,a+1,a+columns+2,a+columns+1]
			var lo:=INF
			var hi:=-INF
			for i:int in indices:
				lo=minf(lo,heights[i]);hi=maxf(hi,heights[i])
			var level:=ceilf((lo+.0001)/interval)*interval
			while level<hi:
				for side in 4:
					var i:int=indices[side]
					var j:int=indices[(side+1)%4]
					if (heights[i]<level)==(heights[j]<level):continue
					traces.append(points[i].lerp(points[j],inverse_lerp(heights[i],heights[j],level)))
				level+=interval
	return traces
