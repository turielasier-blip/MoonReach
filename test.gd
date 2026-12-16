extends SceneTree
func _initialize():
 call_deferred("test")
func test():
 var g=load("res://Hangar.tscn").instantiate()
 g.SAVE="user://test.bin"
 root.add_child(g)
 g.reset_game()
 g.profile.sound=false
 for i in 5:
  g.profile.parts=[i,i,i,i,i]
  g.back()
  g.rate=64
  g.retry()
  g.screen("burn")
  for j in 30000:
   g._physics_process(.01667)
   if g.mode=="result": break
  assert(g.mode=="result")
  assert(g.f.outcome in ["Apogeo","Misión cumplida"])
  print(i," ",g.f.outcome," ",g.f.peak," q ",g.f.max_q," cash ",g.profile.cash)
  g.back()
 g.buy(g.P.new(0,1),144)
 g.select(5)
 g.research(0,400)
 g.screen("settings")
 g.queue_free()
 await process_frame
 var x=load("res://Hangar.tscn").instantiate()
 x.SAVE="user://test.bin"
 root.add_child(x)
 assert(x.profile.labs[0]==1 and x.profile.flights==5)
 print(x.profile)
 quit()


