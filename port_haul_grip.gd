extends Node3D

# Each arm is solved from its existing shoulder to the point where the palm
# contacts the haul line. The elbow bends outward, keeping the bight off the body.
const Art=preload("res://workshop.gd")
var art:=Art.new()
var shoulder:Node3D
var sleeve:MeshInstance3D
var rolled:MeshInstance3D
var forearm:MeshInstance3D
var wrist:MeshInstance3D
var fist:Node3D
var side:=1.

func fit(joint:Node3D,handedness:float,sleeve_color:="#287e76")->void:
	shoulder=joint
	side=handedness
	sleeve=art.cyl(self,Vector3.ZERO,.143,.158,1.,sleeve_color,16)
	rolled=art.cyl(self,Vector3.ZERO,.147,.146,1.,"#ded4b5",16)
	forearm=art.cyl(self,Vector3.ZERO,.091,.118,1.,"#d49970",14)
	wrist=art.cyl(self,Vector3.ZERO,.099,.105,1.,"#885935",16)
	fist=art.group(self)
	var glove:=art.hero(fist,"courier_mallet_grasp")
	glove.scale.x=side
func segment(piece:MeshInstance3D,a:Vector3,b:Vector3)->void:
	var length:=a.distance_to(b)
	piece.position=(a+b)*.5
	piece.quaternion=Quaternion(Vector3.UP,(b-a)/maxf(.001,length))
	piece.scale.y=maxf(.001,length)

func reach(target:Vector3,rope_axis:Vector3)->Vector3:
	var pivot:=to_local(shoulder.global_position)
	var span:=target-pivot
	var direction:=span.normalized()
	var distance:=clampf(span.length(),.16,.72)
	var palm:=pivot+direction*distance
	var elbow_out:Vector3=(global_basis.inverse()*shoulder.get_parent().global_basis)*(Vector3(side*.82,-1.,-.45))
	var perpendicular:=elbow_out-direction*elbow_out.dot(direction)
	var arm:=.36
	var elbow:=pivot+direction*distance*.5+perpendicular.normalized()*sqrt(maxf(0.,arm*arm-distance*distance*.25))
	var fold:=elbow.lerp(pivot,.12)
	segment(sleeve,elbow,pivot)
	segment(rolled,elbow.lerp(palm,.09),fold)
	var z:=rope_axis.normalized()
	var back:=(elbow-palm).slide(z)
	if back.length_squared()<.0001:back=Vector3.RIGHT.slide(z)
	if back.length_squared()<.0001:back=Vector3.UP.slide(z)
	var y:=back.normalized()
	fist.basis=Basis(y.cross(z).normalized(),y,z)
	var wrist_joint:=palm+fist.basis*Vector3(0,.066,-.017)
	segment(forearm,wrist_joint,elbow)
	segment(wrist,wrist_joint.lerp(elbow,-.03),wrist_joint.lerp(elbow,.18))
	fist.position=palm
	
	return palm