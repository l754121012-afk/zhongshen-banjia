extends CanvasLayer

var world
var free_look
var pointer:=preload("res://travel_pointer.gd").new()
var routes=preload("res://travel_targets.gd").new()
var panel:=PanelContainer.new()
var items:=VBoxContainer.new()
var tip:=Label.new()
var tracked_id:=""
var selection:Dictionary={}
var seconds:=0.
var tip_age:=0.
var menu_job:Node
var prior_focus:Control
var options:Array[Button]=[]

func setup(g,look)->void:
	world=g;free_look=look
	layer=85
	process_mode=Node.PROCESS_MODE_ALWAYS
	add_child(pointer)
	add_child(tip)
	tip.position=Vector2(28,123)
	style(tip,16)
	tip.text="T 问路　 J 任务事件　 右键拖动环顾"
	tip.hide()
	add_child(panel)
	var paper:=StyleBoxFlat.new()
	paper.bg_color=Color("#193330fa")
	paper.border_width_left=3;paper.border_color=Color("#d3ae6e")
	for side in [SIDE_LEFT,SIDE_RIGHT,SIDE_TOP,SIDE_BOTTOM]:paper.set_content_margin(side,20.)
	panel.add_theme_stylebox_override("panel",paper)
	panel.add_child(items);items.add_theme_constant_override("separation",9)
	panel.hide()

func style(control:Control,px:int)->void:
	control.add_theme_font_override("font",preload("res://harbour_fonts.gd").body())
	control.add_theme_font_size_override("font_size",px)
	if control is Label:
		control.add_theme_constant_override("outline_size",4)
		control.add_theme_color_override("font_outline_color",Color("#1a3331"))

func active_job():
	var camera:Camera3D=get_viewport().get_camera_3d()
	if free_look and free_look.has_method("scene_camera"):camera=free_look.scene_camera()
	if not is_instance_valid(camera):return null
	return camera.get_parent()

func allowed(job)->bool:
	if not is_instance_valid(job) or not free_look.eligible(free_look.scene_camera()):return false
	for property in ["board","office","manifest","waybill","harbour_charter","statement"]:
		if property in job:
			var ui=job.get(property)
			if is_instance_valid(ui) and ui is CanvasItem and ui.is_visible_in_tree():return false
	if "chart" in job and is_instance_valid(job.chart):
		if "large" in job.chart:
			if job.chart.large:return false
		elif job.chart.visible:return false
	if job==world and world.spring.active:
		return not world.spring.chart.visible and not world.spring.testing and world.spring.transfer<=0. and world.spring.ceremony<=0.
	return true

func add_event(data:Dictionary,id:String,name:String,at:Vector2)->void:
	data[id]={"name":name,"point":world.land.surface(at)+Vector3.UP*1.5}

func events(job)->Dictionary:
	if job!=world:return routes.events(job)
	var data:Dictionary={}
	var s=world.spring
	if s.active:
		match s.step:
			0:add_event(data,"spring-load","接泉眼",world.WIND_DOCK)
			1:
				add_event(data,"spring-wheel","送泉眼到渠首",s.HEAD)
				if not s.rescued:add_event(data,"spring-skiff","搁浅的船",s.STRANDED)
			2:add_event(data,"spring-sluice","调节渠首闸门",s.HEAD)
			3:add_event(data,"spring-orchard","打开月桂园水闸",s.GARDEN)
			4:
				if s.picked:
					add_event(data,"spring-inn","给客舍送鲜果",world.Map.LODGE)
					add_event(data,"spring-port","给海港送鲜果",world.WIND_DOCK)
					if s.rescued:add_event(data,"spring-relay","托渠首船夫捎果进港",s.MOORING+Vector2(0,-3.))
				else:add_event(data,"spring-fruit","装月桂园鲜果",s.GARDEN)
		if s.discovered:add_event(data,"spring-well","拜访海湾泉眼",s.cove.WELL)
	elif world.stage in ["pickup","drive"]:
		if world.bread_waiting and world.freight_route in [1,3]:
			add_event(data,"bread","去东岸取面包" if world.freight_route==1 else "送早餐到客舍",world.WIND_DOCK if world.freight_route==1 else world.Map.LODGE)
		elif world.stage=="drive" and not world.wind_job and not world.returning:
			add_event(data,"wine-front","送酒到神庙正阶",world.Map.STEPS)
			add_event(data,"wine-side","送酒到神庙侧院",world.Map.SIDE)
		else:add_event(data,"road-"+world.stage,"接取货物" if world.stage=="pickup" else "运抵收货处",world.target())
	return data

func scope(job)->String:
	return "spring" if job==world and world.spring.active else str(job.get_script().resource_path)

func resolve(job,data:Dictionary)->void:
	tracked_id=str(selection.get(scope(job),""))
	if not data.has(tracked_id):tracked_id=str(data.keys()[0]) if not data.is_empty() else ""

func _input(e:InputEvent)->void:
	if not e is InputEventKey or not e.pressed or e.echo:return
	if panel.visible:
		if e.keycode in [KEY_J,KEY_ESCAPE]:
			close_menu()
		else:return
	elif e.keycode in [KEY_J,KEY_T]:
		var job=active_job()
		if not allowed(job) or get_tree().paused:return
		var data:=events(job)
		if data.is_empty():return
		resolve(job,data)
		if e.keycode==KEY_J:open_menu(job,data)
		else:seconds=4.;tip_age=7.
	else:return
	get_viewport().set_input_as_handled()

func open_menu(job,data:Dictionary)->void:
	menu_job=job
	prior_focus=get_viewport().gui_get_focus_owner()
	options.clear()
	for c in items.get_children():items.remove_child(c);c.queue_free()
	var heading:=Label.new();items.add_child(heading);heading.text="任务事件";style(heading,27)
	var focus_button:Button
	for id in data:
		var b:=Button.new();items.add_child(b);style(b,20);options.append(b)
		b.text=("追踪中　" if id==tracked_id else "追踪　　")+str(data[id].name)
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size=Vector2(338,43)
		b.pressed.connect(choose.bind(str(id)))
		if id==tracked_id:focus_button=b
	var back:=Button.new();items.add_child(back);style(back,16);back.text="返回　 Esc";back.pressed.connect(close_menu)
	panel.reset_size()
	panel.position=(get_viewport().get_visible_rect().size-panel.size)*.5
	pointer.hide();tip.hide();seconds=0.
	get_tree().paused=true;panel.show()
	if focus_button:focus_button.grab_focus()

func choose(id:String)->void:
	if not is_instance_valid(menu_job):close_menu();return
	selection[scope(menu_job)]=id;tracked_id=id
	world.file_postmarks()
	close_menu();seconds=4.;tip_age=7.

func close_menu()->void:
	if not panel.visible:return
	panel.hide();get_tree().paused=false;menu_job=null
	if is_instance_valid(prior_focus) and prior_focus.is_visible_in_tree():prior_focus.grab_focus()

func _exit_tree()->void:
	if panel.visible and is_inside_tree():get_tree().paused=false

func _process(dt:float)->void:
	if panel.visible:return
	var job=active_job()
	if not allowed(job) or get_tree().paused:
		seconds=0.;tip.hide();pointer.hide();return
	var travelling:bool=job.get("stage") in ["drive","sail","sea","depot","hill","upper"] or job==world and world.spring.active
	if travelling:tip_age+=dt
	tip.visible=travelling and tip_age<5.
	if tip.visible:
		var ferry_hud=job.get("ferry_guide")
		if is_instance_valid(ferry_hud) and ferry_hud.visible:
			tip.position.y=158. if not ferry_hud.counter.is_empty() else (85. if job.first_lamp_crossing() else 118.)
		else:tip.position.y=123.
	seconds=maxf(0.,seconds-dt)
	if seconds<=0.:pointer.hide();return
	var data:=events(job);resolve(job,data)
	if tracked_id.is_empty():pointer.hide();seconds=0.;return
	var dest:Vector3=data[tracked_id].point
	var from:Vector3=job.cam.global_position
	if "pos" in job and job.pos is Vector2:from=Vector3(job.pos.x,dest.y,job.pos.y)
	if job.has_method("cell_world"):
		match job.stage:
			"depot":from=job.courier.global_position
			"sea","upper":from=job.ferry.global_position
			"hill":from=job.truck.global_position
	if "porter" in job and "stage" in job and job.stage in ["yard","altar","carry","porter_load","porter_drop"]:
		if job.porter is Vector2:from=Vector3(job.porter.x,dest.y,job.porter.y)
		elif is_instance_valid(job.porter) and "courier" in job.porter:from=job.porter.courier.global_position
	pointer.locate(get_viewport().get_camera_3d(),dest,str(data[tracked_id].name),Vector2(from.x,from.z).distance_to(Vector2(dest.x,dest.z)))
