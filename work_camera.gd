extends RefCounted

# The hands, tool and work surface share a deep focus band. Only distant
# scenery is softened, during an authored close-up on Forward+.
var optics:=CameraAttributesPractical.new()
var supported:=RenderingServer.get_current_rendering_method()=="forward_plus"

func focus(camera:Camera3D,subject:Vector3,strength:float)->void:
	if not supported:return
	if strength<=.001:
		if camera.attributes==optics:camera.attributes=null
		return
	var depth:float=(subject-camera.global_position).dot(-camera.global_basis.z)
	optics.dof_blur_far_enabled=true
	optics.dof_blur_far_distance=maxf(2.2,depth*1.36)
	optics.dof_blur_far_transition=maxf(3.6,depth*1.72)
	optics.dof_blur_amount=.064*strength
	if camera.attributes!=optics:camera.attributes=optics