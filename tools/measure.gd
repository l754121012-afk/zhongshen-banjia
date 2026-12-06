extends SceneTree
func _initialize()->void:call_deferred("measure")
func measure()->void:
 var game=load("res://ringbay/Island.tscn").instantiate()
 root.add_child(game);game.set_physics_process(false)
 var samples:Array[int]=[]
 for road:Dictionary in game.land.routes:
  if not (road.a=="mill" and road.b=="pass" or road.a=="quarry" and road.b=="terraces"):continue
  for i in 135:
   var idx:=int((.2+i*.004)*road.path.size())
   var a:Array=road.path[idx];var b:Array=road.path[idx+1]
   game.pos=Vector2(a[0],a[2]);game.yaw=Vector2(b[0]-a[0],b[2]-a[2]).angle()
   game.place_truck();game.camera_follow(1.)
   var before:=Time.get_ticks_usec()
   await process_frame;await RenderingServer.frame_post_draw
   if i>14:samples.append(Time.get_ticks_usec()-before)
 samples.sort();print("FRAME median/p95 ms ",samples[samples.size()/2]*.001," / ",samples[int(samples.size()*.95)]*.001)
 quit()
