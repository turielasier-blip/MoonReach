extends Node3D
const P=preload("res://Part.gd")
const WHITE="e2e8ec"
const DARK="182539"
const GOLD="ff6825"
const ICE="65faff"
const STEEL="61758a"
var cam:=Camera3D.new()
var bay:=Node3D.new()
var pad:=Node3D.new()
var ship:Node3D
var arm:=Node3D.new()
var plume:Node3D
var bell:Node3D
var lamp:OmniLight3D
var sky_mat:=ShaderMaterial.new()
var env:=Environment.new()
var mats:={}
var focus:float=4
var selected:=-1
var highlight:=0.0
var heights:=[]
var yaw:=.28
var zoom:=15.0
var smoke:=CPUParticles3D.new()
var sun:=DirectionalLight3D.new()

func mat(c:String)->StandardMaterial3D:
 if mats.has(c): return mats[c]
 var m:=StandardMaterial3D.new()
 m.albedo_color=Color(c)
 m.metallic=.54
 m.roughness=.32
 m.clearcoat_enabled=true
 if c in [ICE,"fff3cc","ff4116"]:
  m.emission_enabled=true
  m.emission=Color(c)*3
 if c==STEEL:
  var img:=Image.create(128,128,false,Image.FORMAT_RGB8)
  for y in 128:
   for x in 128:
    img.set_pixel(x,y,Color.WHITE*(.52 if x%32==0 or y%64==0 else randf_range(.89,1.)))
  m.albedo_texture=ImageTexture.create_from_image(img)
 mats[c]=m
 return m

func geo(parent:Node3D,mesh:Mesh,p:Vector3,c:String)->MeshInstance3D:
 var n:=MeshInstance3D.new()
 n.mesh=mesh
 n.position=p
 n.material_override=mat(c)
 parent.add_child(n)
 return n

func box(n:Node3D,x,y,z,w,h,d,c:String)->MeshInstance3D:
 var b:=BoxMesh.new()
 b.size=Vector3(w,h,d)
 return geo(n,b,Vector3(x,y,z),c)

func tube(n:Node3D,y,h,r,c:String,t=-1,x=0,z=0)->MeshInstance3D:
 var b:=CylinderMesh.new()
 b.height=h
 b.bottom_radius=r
 b.top_radius=r if t<0 else t
 return geo(n,b,Vector3(x,y,z),c)

func _ready():
 for n in [bay,pad,cam,sun]: add_child(n)
 pad.add_child(arm)
 var world:=WorldEnvironment.new()
 env.background_mode=Environment.BG_SKY
 env.sky=Sky.new()
 sky_mat.shader=preload("res://Cielo.gdshader")
 env.sky.sky_material=sky_mat
 env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
 env.ambient_light_color=Color("acc8ef")
 env.ambient_light_energy=.55
 env.tonemap_mode=Environment.TONE_MAPPER_ACES
 env.glow_enabled=true
 world.environment=env
 add_child(world)
 sun.rotation_degrees=Vector3(-39,-38,0)
 sun.light_energy=1.15
 sun.shadow_enabled=true
 cam.fov=38
 cam.position=Vector3(4,4,14)
 box(bay,0,-.2,0,44,.4,44,DARK)
 for j in 4:
  var wall:=Node3D.new()
  bay.add_child(wall)
  wall.rotation.y=j*PI/2
  box(wall,0,8,-17,35,18,.5,STEEL)
  for i in range(-16,17,4):
   box(wall,i,8,-16,1,18,1,DARK)
   box(wall,i,8,-15.45,.15,12,.1,ICE)
   box(wall,i,.01,0,.035,.01,32,STEEL)
  for y in [2,8,13]:
   box(wall,0,y,-15,34,.4,3,DARK)
   box(wall,0,y+.87,-13.6,34,.07,.07,GOLD)
   for i in range(-16,17,2): box(wall,i,y+.45,-13.6,.05,.85,.05,GOLD)
  box(wall,0,11,-7,31,.7,.7,GOLD)
  box(wall,0,10.6,-7,29,.07,.25,"fff3cc")
  for i in 12:
   box(wall,3,.03,i*.55,.36,.02,.23,GOLD).rotation.y=.4
 var key:=OmniLight3D.new()
 bay.add_child(key)
 key.position=Vector3(-3,6,4)
 key.omni_range=14
 key.light_energy=3.4
 tube(bay,.08,.17,2.8,STEEL)
 tube(bay,.18,.05,2.65,ICE)
 tube(bay,.22,.07,2.59,DARK)
 tube(pad,-.23,.92,4,STEEL)
 box(pad,0,-1.1,0,200,1,170,"457467")
 box(pad,0,-.58,44,6,.05,85,DARK)
 for i in 36:
  var a:=i*TAU/36
  var ridge:=randf_range(4,21)
  tube(pad,-3,ridge,randf_range(18,33),"355165",randf_range(1,9),cos(a)*85,sin(a)*85)
  tube(pad,-3,ridge*.66,17,"365d59",3,cos(a)*57,sin(a)*57)
 for k in 18:
  box(pad,0,-.54,k*4,.14,.02,2,WHITE)
  for side in [-1,1]:
   box(pad,side*3.2,-.44,k*4,.14,.2,.3,ICE)
 for k in 24:
  var az:=k*TAU/24
  box(pad,3.7*sin(az),.24,3.7*cos(az),.52,.04,.22,GOLD).rotation.y=az
 for x in [-4,-3]:
  box(pad,x,5,0,.25,12,.65,STEEL)
  for i in 10: box(pad,x,i,0,.31,.16,.71,GOLD)
 for i in 10: box(pad,-3.5,i,0,1.45,.13,.3,WHITE).rotation.z=.76*(-1 if i%2 else 1)
 box(pad,-3.6,11,0,.08,4,.08,WHITE)
 tube(pad,13,.2,.13,"ff4116",-1,-3.6)
 for i in [3,6]: box(arm,-2,i,0,3,.25,.5,GOLD)
 for i in 4:
  tube(pad,2,5,1.3,WHITE,-1,6+3*i,-9)
  for band in [0,1,3,4]: tube(pad,band,.12,1.32,STEEL,-1,6+3*i,-9)
  tube(pad,4.7,.5,1.3,STEEL,.7,6+3*i,-9)
 add_child(smoke)
 smoke.amount=120
 smoke.lifetime=2
 smoke.direction=Vector3.UP
 smoke.spread=89
 smoke.initial_velocity_min=2
 smoke.initial_velocity_max=6
 smoke.gravity=Vector3.UP
 smoke.mesh=SphereMesh.new()
 var fog:=StandardMaterial3D.new()
 fog.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
 fog.albedo_color=Color(.85,.89,.93,.21)
 smoke.material_override=fog
 smoke.emitting=false

func build(parts:Array):
 if ship: ship.queue_free()
 ship=Node3D.new()
 add_child(ship)
 ship.position.y=.28
 var sockets:Array[Node3D]=[]
 for s in 5:
  var socket:=Node3D.new()
  socket.name=P.SLOTS[s]
  sockets.append(socket)
  ship.add_child(socket)
 var r:float=.62+.09*parts[1]
 var h:float=3.45+.48*parts[1]
 var top:float=h+2
 var tank:=sockets[1]
 tube(tank,1+h/2,h,r,WHITE)
 for i in 9:
  tube(tank,1+i*h/8,.024,r+.012,STEEL)
 for i in [-1,1]:
  tube(tank,1+h/2,h,.049,STEEL,-1,i*r,0)
  for j in 5: tube(tank,1+j*h/5,.1,.07,GOLD,-1,i*r,0)
 tube(tank,h+.55,.58,r+.02,GOLD)
 for i in 12:
  var a:=i*TAU/12
  box(tank,r*sin(a),1.52,r*cos(a),.12,.8,.034,DARK).rotation.y=a
 var hull:=sockets[4]
 tube(hull,top-.5,1,r,DARK)
 for i in parts[4]+2: tube(hull,top-.14-i*.13,.045,r+.01,ICE)
 tube(hull,top-.93,.12,r+.04,STEEL)
 var nose:=sockets[0]
 var length:float=1.35+.32*parts[0]
 tube(nose,top+length*.5,length,r,WHITE,.07)
 tube(nose,top+length+.12,.24,.085,GOLD,0)
 tube(nose,top+.08,.16,r+.01,GOLD,r*.9)
 for i in 4:
  var fin:=Node3D.new()
  sockets[3].add_child(fin)
  fin.rotation.y=i*PI/2+.5
  var w:float=.62+parts[3]*.11
  var prism:=PrismMesh.new()
  prism.size=Vector3(w,1.54,.11)
  prism.left_to_right=0
  geo(fin,prism,Vector3(r+w*.46,1.17,0),GOLD)
  box(fin,r+w*.45,.45,0,w,.15,.13,DARK)
 bell=sockets[2]
 bell.position.y=1
 tube(bell,-.19,.41,r*.61,STEEL,r)
 var b:float=.36+.065*parts[2]
 tube(bell,-.64,.63,b,DARK,.2)
 for i in 7: tube(bell,-.95+i*.08,.036,b+.02-(b-.2)*i*.127,STEEL)
 tube(bell,-.97,.05,b*.85,"ff4116")
 plume=Node3D.new()
 bell.add_child(plume)
 plume.position.y=-1
 tube(plume,-1.7,3.4,.01,"ff4116",b)
 tube(plume,-1,2,.05,"fff3cc",b*1.14)
 lamp=OmniLight3D.new()
 plume.add_child(lamp)
 lamp.light_color=Color.ORANGE
 lamp.omni_range=6
 lamp.position.y=-.6
 plume.hide()
 focus=(top+length)/2
 heights=[top+length*.4,1+h*.5,1.0,1.4,top-.5]

func update_view(mode:String,f,dt:float):
 bay.visible=mode in ["menu","shop","guide","settings","reset"]
 pad.visible=!bay.visible and f.pos.y<260
 pad.position=-f.pos
 sky_mat.set_shader_parameter("height_km",f.pos.y*.001)
 var firing:bool=mode=="burn" or (mode=="fly" and f.throttle>0)
 smoke.emitting=(firing and f.pos.y<6) or (mode=="result" and f.outcome=="Fallo estructural")
 smoke.position.y=focus if mode=="result" else -f.pos.y
 if mode=="burn": arm.position.x=max(-3,arm.position.x-dt*2.5)
 if mode=="pad": arm.position.x=0
 plume.visible=firing
 if firing:
  var k:float=1+.8*(1-exp(-f.pos.y/18000))
  plume.scale=Vector3(k,randf_range(.8,1.3)*max(.25,f.throttle),k)
  lamp.light_energy=randf_range(4,9)
 ship.rotation=Vector3(f.tilt.y,0,-f.tilt.x)
 bell.rotation.z=.05*sin(f.time*14) if firing else 0
 if mode=="menu": yaw+=dt*.13
 var a:float=yaw if bay.visible else .08
 var dist:float=zoom+focus*3.9-12.4 if bay.visible else 19+maxf(0,focus-3.4)*4.2
 var center:=Vector3.UP*(focus if bay.visible else focus-1)
 if mode=="shop" and selected in range(5):
  highlight=move_toward(highlight,0,dt*.65)
  center.y=lerpf(focus,heights[selected],highlight*.72)
  dist=lerpf(dist,10,highlight)
 if mode=="result" and f.outcome=="Fallo estructural":
  for i in ship.get_child_count():
   var piece:=ship.get_child(i) as Node3D
   piece.position+=Vector3(cos(i*2.4),sin(i*2.4),0)*dt*1.6
   piece.rotation.z+=dt*(i-2)*.24
 cam.fov=rad_to_deg(2*atan(tan(deg_to_rad(19))*maxf(1,dist/14.5))) if bay.visible else 38
 if bay.visible:
  dist=minf(14.5,dist)
  if cam.position.length()>16: cam.position=center+Vector3(sin(a)*dist,1,cos(a)*dist)
 cam.position=cam.position.lerp(center+Vector3(sin(a)*dist,1,cos(a)*dist),1-exp(-dt*5))
 cam.look_at(center)
 if mode=="result": cam.h_offset=-1.3
 else: cam.h_offset=0
 if firing: cam.position.x+=randf_range(-.05,.05)*(1+f.q/f.q_limit)





