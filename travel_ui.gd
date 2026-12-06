extends CanvasLayer

var minimap:=preload("res://coast_minimap.gd").new()
var atlas:=preload("res://coast_atlas.gd").new()
var world
var free_look
var pointer:=preload("res://travel_pointer.gd").new()
var routes=preload("res://travel_targets.gd").new()
var shade:=ColorRect.new()
var corner_slots:Dictionary={}
var corner_owner:=0
var folded_hud:Array[CanvasLayer]=[]
var panel:=preload("res://travel_folio.gd").new()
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
	add_child(minimap)
	add_child(pointer)
	add_child(tip)
	tip.position=Vector2(28,123)
	style(tip,16)
	tip.text="T 问路　 J 任务事件　 右键拖动环顾"
	tip.hide()
	add_child(shade)
	shade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	shade.color=Color("#13281d73")
	shade.mouse_filter=Control.MOUSE_FILTER_STOP
	shade.hide()
	add_child(atlas);atlas.hide()
	add_child(panel)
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
	for property in ["board","office","waybill","harbour_charter","statement"]:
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
	if world.bell_record.get("canal_stop",false) and not s.active and not world.coast.cargo_in_transit(world):
		add_event(data,"west-road","港西口 · 回双弯公路",world.coast.PORT)
		add_event(data,"canal-shift","接着运泉水" if s.step==1 or s.picked else "渠首 · 找守渠人",world.coast.water_stop(world))
		add_event(data,"quay-shift","蓝棚日班 · 北岬",world.coast.DAY)
		add_event(data,"ferry-shift","夜渡木阶 · 双灯窑",world.coast.NIGHT)
	return data

func scope(job)->String:
	return "spring" if job==world and world.spring.active else str(job.get_script().resource_path)

func resolve(job,data:Dictionary)->void:
	tracked_id=str(selection.get(scope(job),""))
	if not data.has(tracked_id):tracked_id=str(data.keys()[0]) if not data.is_empty() else ""

func _input(e:InputEvent)->void:
	if not e is InputEventKey or not e.pressed or e.echo:return
	if atlas.visible:
		if e.keycode not in [KEY_ESCAPE,KEY_G]:return
		close_atlas()
	elif e.keycode==KEY_G and not panel.visible:
		var job=active_job()
		if get_tree().paused or not allowed(job):return
		minimap.follow(job,world,1.)
		if minimap.region.is_empty():return
		prior_focus=get_viewport().gui_get_focus_owner()
		minimap.hide();pointer.hide();tip.hide();seconds=0.
		fold_scene_hud(world)
		if job!=world:fold_scene_hud(job)
		get_tree().paused=true
		shade.show()
		atlas.size=(get_viewport().get_visible_rect().size-Vector2(32,32)).min(Vector2(960,524))
		atlas.position=(get_viewport().get_visible_rect().size-atlas.size)*.5
		atlas.open(minimap,job)
	elif panel.visible:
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
	var heading:=Label.new();items.add_child(heading);heading.text="任务事件";style(heading,31)
	heading.add_theme_font_override("font",preload("res://harbour_fonts.gd").headings())
	heading.add_theme_color_override("font_color",Color("#283f39"))
	heading.add_theme_constant_override("outline_size",0)
	var rule:=ColorRect.new()
	items.add_child(rule)
	rule.custom_minimum_size=Vector2(0,1)
	rule.color=Color("#b69b6e")
	rule.mouse_filter=Control.MOUSE_FILTER_IGNORE
	var scroll:=ScrollContainer.new()
	scroll.horizontal_scroll_mode=ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus=true
	items.add_child(scroll)
	var listing:=VBoxContainer.new()
	scroll.add_child(listing)
	listing.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	listing.add_theme_constant_override("separation",7)
	var rows_height:=data.size()*54.+maxi(0,data.size()-1)*7.
	scroll.custom_minimum_size=Vector2(490.+(16. if rows_height>get_viewport().get_visible_rect().size.y-195. else 0.),minf(rows_height,get_viewport().get_visible_rect().size.y-195.))
	var focus_button:Button
	for id in data:
		var b:=Button.new();listing.add_child(b);style(b,20);options.append(b)
		b.text=str(data[id].name)
		b.alignment=HORIZONTAL_ALIGNMENT_LEFT
		b.custom_minimum_size=Vector2(490,54)
		var selected:bool=id==tracked_id
		for state in ["normal","hover","pressed","focus"]:
			var ink:=StyleBoxFlat.new()
			ink.bg_color=Color("#31584e") if selected else Color("#e9dbba")
			ink.border_color=Color("#ab603f") if selected else Color("#b39c70")
			ink.border_width_left=5 if selected else 1
			ink.content_margin_left=15.;ink.content_margin_right=145.
			if state=="focus":
				ink.draw_center=false
				ink.set_border_width_all(2);ink.border_color=Color("#af6e43")
			elif state!="normal":ink.bg_color=ink.bg_color.lightened(.11)
			b.add_theme_stylebox_override(state,ink)
		b.add_theme_color_override("font_color",Color("#f7ebd0") if selected else Color("#334c43"))
		for key in ["font_hover_color","font_focus_color","font_pressed_color"]:
			b.add_theme_color_override(key,Color("#fff4db") if selected else Color("#263e36"))
		var distance:=Label.new()
		b.add_child(distance);distance.mouse_filter=Control.MOUSE_FILTER_IGNORE
		distance.set_anchors_and_offsets_preset(Control.PRESET_RIGHT_WIDE)
		distance.offset_left=-144.;distance.offset_right=-13.
		distance.horizontal_alignment=HORIZONTAL_ALIGNMENT_RIGHT
		distance.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		style(distance,16)
		distance.add_theme_constant_override("outline_size",0)
		distance.add_theme_color_override("font_color",Color("#efcd89") if selected else Color("#58685b"))
		var metres:=roundi(route_distance(job,data[id].point))
		distance.text=("已追踪 · " if selected else "")+str(metres)+" 米"
		b.pressed.connect(choose.bind(str(id)))
		if id==tracked_id:focus_button=b
	var footer:=HBoxContainer.new();items.add_child(footer)
	var recall:=Label.new();footer.add_child(recall)
	style(recall,16);recall.add_theme_constant_override("outline_size",0)
	recall.add_theme_color_override("font_color",Color("#465a4d"))
	recall.text="选好去处后，沿途按 T 再看方向。"
	recall.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	var back:=Button.new();footer.add_child(back);style(back,16);back.text="收起　 Esc";back.pressed.connect(close_menu);back.flat=true
	for key in ["font_color","font_hover_color","font_focus_color","font_pressed_color"]:back.add_theme_color_override(key,Color("#31584e"))
	panel.reset_size()
	panel.position=(get_viewport().get_visible_rect().size-panel.size)*.5
	minimap.hide();pointer.hide();tip.hide();seconds=0.
	get_tree().paused=true
	fold_scene_hud(world)
	if job!=world:fold_scene_hud(job)
	shade.show();panel.show()
	if focus_button:focus_button.grab_focus()

func choose(id:String)->void:
	if not is_instance_valid(menu_job):close_menu();return
	selection[scope(menu_job)]=id;tracked_id=id
	world.file_postmarks()
	close_menu();seconds=4.;tip_age=7.

func fold_scene_hud(owner_node:Node)->void:
	for child in owner_node.get_children():
		if child is CanvasLayer and child!=self and child.visible and not child.is_ancestor_of(self):
			folded_hud.append(child)
			child.hide()

func unfold_scene_hud()->void:
	for hud in folded_hud:
		if is_instance_valid(hud):hud.show()
	folded_hud.clear()
	shade.hide()

func close_atlas()->void:
	atlas.hide();unfold_scene_hud();get_tree().paused=false
	if is_instance_valid(prior_focus) and prior_focus.is_visible_in_tree():prior_focus.grab_focus()

func close_menu()->void:
	if not panel.visible:return
	panel.hide();unfold_scene_hud()
	get_tree().paused=false;menu_job=null
	if is_instance_valid(prior_focus) and prior_focus.is_visible_in_tree():prior_focus.grab_focus()

func _exit_tree()->void:
	if (panel.visible or atlas.visible) and is_inside_tree():
		unfold_scene_hud()
		get_tree().paused=false

func release_corner()->void:
	for slot:Dictionary in corner_slots.values():
		var item=slot.ref.get_ref()
		if is_instance_valid(item) and is_equal_approx(item.position.y,slot.pushed):item.position.y=slot.base
	corner_slots.clear();corner_owner=0

func fit_corner(job)->void:
	if corner_owner!=job.get_instance_id():release_corner();corner_owner=job.get_instance_id()
	var frame:=minimap.get_global_rect().grow(7.)
	for key in ["cargo_label","seal","book_button"]:
		var item=job.get(key)
		if not is_instance_valid(item) or not item is Control:continue
		var rect:Rect2=item.get_global_rect()
		var base:float=item.position.y
		if corner_slots.has(key) and is_equal_approx(base,corner_slots[key].pushed):
			base=corner_slots[key].base;rect.position.y+=base-item.position.y
		if item.is_visible_in_tree() and rect.intersects(frame):
			var pushed:=base+frame.end.y-rect.position.y
			if not is_equal_approx(item.position.y,pushed):item.position.y=pushed
			if not corner_slots.has(key) or corner_slots[key].base!=base or corner_slots[key].pushed!=pushed:
				corner_slots[key]={"ref":weakref(item),"base":base,"pushed":pushed}
		else:
			if corner_slots.has(key):item.position.y=base;corner_slots.erase(key)

func _process(dt:float)->void:
	if panel.visible or atlas.visible:return
	var job=active_job()
	if not allowed(job) or get_tree().paused:
		minimap.hide();release_corner();seconds=0.;tip.hide();pointer.hide();return
	minimap.follow(job,world,dt)
	if job.has_method("next_harbour") and job.chart.visible:minimap.hide()
	if minimap.visible:fit_corner(job)
	else:release_corner()
	var travelling:bool=job.get("stage") in ["drive","sail","sea","depot","hill","upper"] or job==world and world.spring.active
	if travelling:tip_age+=dt
	tip.visible=travelling and tip_age<5. and not (job.has_method("watching_mirror") and job.watching_mirror())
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
	pointer.locate(get_viewport().get_camera_3d(),dest,str(data[tracked_id].name),route_distance(job,dest))

func route_distance(job,dest:Vector3)->float:
	var from:Vector3=job.cam.global_position
	if "pos" in job and job.pos is Vector2:from=Vector3(job.pos.x,dest.y,job.pos.y)
	if job.get("layby") and job.layby.outside:from=job.land.surface(job.porter)
	if job.get("roadside")==true and job.stage=="visit":from=job.land.surface(job.visit_pos)
	if job.has_method("cell_world"):
		match job.stage:
			"depot":from=job.courier.global_position
			"sea","upper":from=job.ferry.global_position
			"hill":from=job.truck.global_position
	if "porter" in job and "stage" in job and job.stage in ["yard","altar","carry","porter_load","porter_drop"]:
		if job.porter is Vector2:from=Vector3(job.porter.x,dest.y,job.porter.y)
		elif is_instance_valid(job.porter) and "courier" in job.porter:from=job.porter.courier.global_position
	return Vector2(from.x,from.z).distance_to(Vector2(dest.x,dest.z))
