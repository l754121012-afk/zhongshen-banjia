extends Node3D

# Model origin is the narrow mouthpiece. The flared opening faces over the right rail.
const HIP:=Vector3(.13,.77,.38)
const MOUTH:=Vector3(.397,1.445,.03)
const HOLD:=Vector3(.24,-.043,.18)
var age:=-1.
var breath:=0.
var hand_weight:=0.

func _ready()->void:
	var art:=preload("res://workshop.gd").new()
	var path:=[Vector3.ZERO,Vector3(.12,-.015,.012),Vector3(.22,-.04,.08),Vector3(.265,-.055,.20),Vector3(.26,-.04,.36),Vector3(.24,.02,.55),Vector3(.20,.10,.73)]
	var radii:=[.037,.048,.064,.098,.14,.195,.27]
	for i in path.size()-1:
		var delta:Vector3=path[i+1]-path[i]
		var section:=art.cyl(self,(path[i]+path[i+1])*.5,radii[i],radii[i+1],delta.length()+.005,"#b5834e" if i%2 else "#c79961",20)
		section.quaternion=Quaternion(Vector3.UP,delta.normalized())
	var forward:Vector3=(path[-1]-path[-2]).normalized()
	var mouth:=art.cyl(self,path[-1]+forward*.005,.246,.246,.012,"#573929",20)
	mouth.quaternion=Quaternion(Vector3.UP,forward)
	var lip:=art.ring(self,path[-1]+forward*.014,.26,.018,"#eed19a")
	lip.quaternion=mouth.quaternion
	position=HIP
	rotation.x=1.40

func blow()->void:
	age=0.

func advance(dt:float,duration:float)->void:
	if age<0.:return
	age+=dt
	var raised:=smoothstep(.045,.235,age)*(1.-smoothstep(duration,duration+.34,age))
	hand_weight=smoothstep(0.,.07,age)*(1.-smoothstep(duration+.22,duration+.48,age))
	breath=raised*sin(PI*clampf((age-.15)/maxf(.1,duration-.15),0.,1.))
	position=HIP.lerp(MOUTH,raised)
	rotation=Vector3(1.40*(1.-raised),0.,-.07*breath)
	if age>duration+.50:age=-1.
