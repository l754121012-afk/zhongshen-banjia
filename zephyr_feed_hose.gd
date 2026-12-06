extends Node3D

# A slack woven coupling joins the delivered sack to the fixed pressure main.
# Each short section follows the sack as it empties. The pressure front moves
# towards the mill; the brass hoops constrain the cloth between them.
var art:=preload("res://workshop.gd").new()
var spans:Array[MeshInstance3D]=[]
var hoops:Array[MeshInstance3D]=[]
var receiver:Node3D
var collar:MeshInstance3D
const PIECES:=16

func build(tower:Node3D)->void:
	receiver=art.group(tower,Vector3(-5.83,.36,.43))
	for i in PIECES:
		var sleeve:=art.cyl(self,Vector3.ZERO,1.,1.,1.,"#648e88" if i%4 else "#927a50",14)
		sleeve.material_override=preload("res://harbour_materials.gd").sample(3,"#59807a" if i%4 else "#9d8158",.37,false,.58)
		spans.append(sleeve)
		if i%4==0:hoops.append(art.ring(self,Vector3.ZERO,.172,.024,"#be9b61"))
	collar=art.ring(self,Vector3.ZERO,.185,.032,"#bb9360")
	hide()

func draw_feed(sack:Node3D,amount:float,age:float)->void:
	show()
	var b:=receiver.global_position
	var origin:=sack.global_position
	var heading:=Vector3(b.x-origin.x,0,b.z-origin.z).normalized()
	var a:=origin+heading*(.43+.32*amount)+Vector3.UP*(.45+.27*amount)
	var bend:=a.lerp(b,.54)+heading.cross(Vector3.UP)*.52
	bend.y=minf(a.y,b.y)-.17
	var previous:=a
	for i in PIECES:
		var u:float=(i+1.)/PIECES
		var at:=a.bezier_interpolate(a.lerp(bend,.7),bend,b,u)
		var axis:=at-previous
		if axis.length_squared()<.000001:continue
		var pose:=Basis(Quaternion(Vector3.UP,axis.normalized()))
		var start:=age-.24-u*.65
		var pulse:=exp(-pow((start-.21)/.23,2.))+.48*exp(-pow((start-1.08)/.29,2.))
		var rad:=.142+.066*pulse+.025*amount
		var tube:=spans[i]
		tube.global_position=(at+previous)*.5
		tube.global_basis=pose.scaled_local(Vector3(rad,axis.length()+.018,rad))
		if i%4==0:
			var hoop:=hoops[i>>2]
			hoop.global_position=previous;hoop.global_basis=pose
		if i==0:collar.global_position=a;collar.global_basis=pose
		previous=at