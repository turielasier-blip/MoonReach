extends Node3D
const P=preload("res://Part.gd")
const Flight=preload("res://RocketPhysics.gd")
var SAVE:="user://perfil.bin"
const CYAN="5ce8df"
const AMBER="ffb44c"
const WHITE="eef6ff"
const MUTED="97adc4"
const LEVELS=[0,11000,50000,85000,100000,160000,1000000]
const LAYERS=["Troposfera","Estratosfera","Mesosfera","Termosfera","Línea de Kármán","Altitud de órbita baja","Espacio lejano"]
var studio:=preload("res://Studio.gd").new()
var ui:=CanvasLayer.new()
var mode:="menu"
var slot:=0
var profile:Dictionary
var f:Flight
var timer:=0.0
var power:=1.0
var rate:=4
var hud:Label
var status:Label
var bar:ColorRect
var reward:=0
var bonus:=0
var motor:=AudioStreamPlayer.new()
var click:=AudioStreamPlayer.new()
var total:Label

func fresh()->Dictionary:
 return {"cash":80,"parts":[0,0,0,0,0],"owned":[],"record":0.0,"labs":[0,0,0],"sound":true,"hq":true,"flights":0}

func save():
 var file:=FileAccess.open(SAVE,FileAccess.WRITE)
 if file: file.store_var(profile)

func wave(engine:bool)->AudioStreamWAV:
 var a:=AudioStreamWAV.new()
 a.mix_rate=22050
 a.format=AudioStreamWAV.FORMAT_16_BITS
 var data:=PackedByteArray()
 var size:=22050 if engine else 3600
 data.resize(size*2)
 var noise:=0.0
 for i in size:
  noise=lerp(noise,randf_range(-1,1),.18)
  var sample:=noise+.17*sin(i*TAU*65/22050) if engine else sin(i*.153+i*i*.000009)*exp(-i*.0012)
  data.encode_s16(i*2,int(sample*14500))
 a.data=data
 if engine:
  a.loop_mode=AudioStreamWAV.LOOP_FORWARD
  a.loop_end=size
 return a

func _ready():
 profile=fresh()
 if FileAccess.file_exists(SAVE):
  var data=FileAccess.open(SAVE,FileAccess.READ).get_var()
  if data is Dictionary: profile.merge(data,true)
 add_child(studio)
 add_child(ui)
 add_child(motor)
 add_child(click)
 motor.stream=wave(true)
 click.stream=wave(false)
 apply_settings()
 prepare()
 screen("menu")

func apply_settings():
 studio.sun.shadow_enabled=profile.hq
 get_viewport().msaa_3d=Viewport.MSAA_2X if profile.hq else Viewport.MSAA_DISABLED

func beep(pitch:float=1):
 if profile.sound:
  click.pitch_scale=pitch
  click.play()

func prepare():
 f=Flight.new(profile.parts,profile.labs[1])
 studio.build(profile.parts)
 power=1

func style(color:String,line:String)->StyleBoxFlat:
 var s:=StyleBoxFlat.new()
 s.bg_color=Color(color)
 s.border_color=Color(line)
 s.set_border_width_all(1)
 s.set_corner_radius_all(8)
 return s

func put(n:Control,x,y,w,h):
 ui.add_child(n)
 n.position=Vector2(x,y)
 n.size=Vector2(w,h)

func panel(x,y,w,h):
 var n:=Panel.new()
 n.add_theme_stylebox_override("panel",style("071321f4","30455a"))
 put(n,x,y,w,h)

func label(t:String,x,y,size:int=19,c:String=WHITE)->Label:
 var n:=Label.new()
 n.text=t
 n.add_theme_font_size_override("font_size",size)
 n.add_theme_color_override("font_color",Color(c))
 n.mouse_filter=Control.MOUSE_FILTER_IGNORE
 put(n,x,y,0,0)
 return n

func button(t:String,x,y,w,h,action:Callable,active=false,locked=false,size=17):
 var n:=Button.new()
 n.text=t
 n.disabled=locked
 n.focus_mode=Control.FOCUS_NONE
 n.add_theme_font_size_override("font_size",size)
 n.add_theme_stylebox_override("normal",style(CYAN if active else "14273b","33536a"))
 n.add_theme_stylebox_override("hover",style("21616b",CYAN))
 n.add_theme_stylebox_override("pressed",style("125162",WHITE))
 n.add_theme_stylebox_override("disabled",style("101c2b","263649"))
 n.add_theme_color_override("font_color",Color("061624" if active else WHITE))
 n.pressed.connect(func(): beep(); action.call())
 put(n,x,y,w,h)

func screen(next:String):
 mode=next
 for child in ui.get_children():
  ui.remove_child(child)
  child.queue_free()
 panel(24,18,1392,67)
 label("◢   Z É N I T    /    AEROSPACE",48,37,21,CYAN)
 label("MISIÓN   %03d      /      RÉCORD   %.2f km"%[profile.flights+1,profile.record/1000],518,40,16,MUTED)
 label("₡  %d"%profile.cash,1180,33,26,AMBER)
 match mode:
  "menu","guide","settings","reset": menu()
  "shop": shop()
  "pad":
   panel(42,593,369,187)
   label("PLATAFORMA   /   01",66,615,20,CYAN)
   button("IGNICIÓN    [ ESPACIO ]",65,656,324,56,screen.bind("burn"),true)
   button("Volver al hangar",65,722,324,40,back)
  "burn","fly":
   if mode=="burn":
    timer=1.2
    if profile.sound: motor.play()
   panel(1056,112,360,540)
   label("TELEMETRÍA   /   EN VIVO",1082,135,18,CYAN)
   hud=label("",1082,184,21)
   bar=ColorRect.new()
   bar.color=Color(CYAN)
   put(bar,1082,579,300,9)
   status=label("",50,122,28,AMBER)
   button("Tiempo ×%d"%rate,1080,601,150,38,cycle,false,mode=="burn")
   button("Abortar",1240,601,147,38,abort)
   panel(32,712,624,64)
   label("WASD   Orientación      ↑ ↓   Potencia      T   Tiempo",53,730,18)
  "result": summary()

func menu():
 panel(56,158,455,552)
 label("DIVISIÓN   /   07",90,195,17,CYAN)
 label("ZÉNIT",86,222,72)
 label("Programa de vuelo experimental",90,320,19,MUTED)
 if mode=="menu":
  for i in 4:
   button(["Continuar" if profile.flights else "Jugar","Guía rápida","Ajustes","Nueva partida"][i],90,384+70*i,385,56,screen.bind(["shop","guide","settings","reset"][i]),i==0)
 elif mode=="guide":
  label("Compra módulos para ganar altura.\nEquilibra motor y depósito.\nCon TWR ≤ 1 no podrás despegar.\nMejora la aviónica si falla la estructura.\n\nRatón    Girar y acercar en el hangar\nWASD    Inclinar durante el vuelo\n↑ ↓         Regular potencia\nT            Cambiar velocidad del tiempo",90,365,17)
 elif mode=="reset":
  label("Se borrará el progreso guardado.",90,380)
  button("Confirmar y empezar",90,455,385,55,reset_game,true)
 else:
  for i in 3:
   button(["Audio   "+("Sí" if profile.sound else "No"),"Sombras y MSAA   "+("Sí" if profile.hq else "No"),"Alternar pantalla completa"][i],90,370+68*i,385,54,toggle.bind(i))
 if mode!="menu": button("Atrás",90,620,385,52,screen.bind("menu"))

func toggle(i:int):
 if i==0: profile.sound=!profile.sound
 if i==1: profile.hq=!profile.hq
 if i==2:
  var window:=get_window()
  window.mode=Window.MODE_WINDOWED if window.mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
 apply_settings()
 save()
 screen("settings")

func reset_game():
 profile=fresh()
 save()
 apply_settings()
 back()

func back():
 prepare()
 screen("shop")

func select(i:int):
 studio.highlight=1.0
 studio.selected=i
 slot=i
 screen("shop")

func shop():
 panel(24,105,413,680)
 label("01    /    ENSAMBLAJE",46,127,18,CYAN)
 for i in 6:
  button((P.SLOTS+["Empresa"])[i],44+126*(i%3),171+48*floor(i/3.0),119,41,select.bind(i),slot==i,false,15)
 if slot<5:
  var current:=P.new(slot,profile.parts[slot])
  for i in 5:
   var p:=P.new(slot,i)
   var used:=current.id==p.id
   var owned:bool=i==0 or p.id in profile.owned
   var cost:int=0 if owned else p.price
   var y:=280+i*96
   label("%02d   %s"%[i+1,p.title],48,y,20,CYAN if used else WHITE)
   label(p.detail,48,y+31,15,MUTED)
   label("%.0f kg   (%+.0f)"%[p.mass,p.mass-current.mass],48,y+53,14,MUTED)
   var title:="Equipado" if used else ("Equipar" if owned else "₡ %d"%cost)
   if cost>profile.cash: title="Faltan %d"%(cost-profile.cash)
   button(title,288,y+10,129,53,buy.bind(p,cost),!owned,used or cost>profile.cash,15)
 else:
  for i in 3:
   var lv:int=profile.labs[i]
   var cost:=int(400*pow(2,lv))
   label(["Presupuesto +15%","Impulso +3,5%","Bono récord +25%"][i],48,295+i*142)
   label("NIVEL   %d / 10"%lv,48,326+i*142,16,MUTED)
   button("₡ %d"%cost if lv<10 else "Máximo",48,358+i*142,346,45,research.bind(i,cost),false,lv>=10 or cost>profile.cash)
 panel(1020,105,396,680)
 label("02    /    INGENIERÍA",1045,127,18,CYAN)
 var sim:=Flight.new(profile.parts,profile.labs[1])
 var prediction:=sim.forecast()
 var rows=[
 ["Masa seca","%.0f kg"%f.dry],["Propelente","%.0f kg"%f.initial],["Masa total","%.0f kg"%(f.initial+f.dry)],
 ["Empuje","%.1f kN"%(f.force/1000)],["TWR inicial","%.2f"%f.twr()],["Delta-v","%.0f m/s"%f.dv()],
 ["Combustión","%.1f s"%(f.initial*f.isp*Flight.G/f.force)],["Cd / Área","%.3f / %.2f m²"%[f.cd,f.area]],["Estabilidad","%.2f"%f.control],["Max-Q previsto","%.1f kPa"%(sim.max_q/1000)],["Límite","%.0f kPa"%(f.q_limit/1000)]]
 for i in rows.size():
  label(rows[i][0],1045,176+i*35,17,MUTED)
  label(rows[i][1],1245,176+i*35,17,("ff735d" if f.twr()<=1 else CYAN) if i==4 else WHITE)
 var gauge:=ColorRect.new()
 gauge.color=Color(AMBER if sim.max_q>f.q_limit else CYAN)
 put(gauge,1045,561,0,4)
 gauge.create_tween().tween_property(gauge,"size:x",345.0*minf(1,sim.max_q/f.q_limit),.38)
 label("ALTITUD PREVISTA",1045,575,15,MUTED)
 label("%.2f km"%[prediction/1000],1045,596,33)
 label("≈ ₡ %d   /   %s"%[income(sim),sim.outcome],1045,648,17,AMBER)
 button("A PLATAFORMA   →",1045,701,345,59,screen.bind("pad"),true,f.twr()<=1)
 button("Menú",462,726,110,48,screen.bind("menu"))
 label("Arrastra para girar   /   Rueda para zoom",590,741,15)

func buy(p:P,cost:int):
 if cost>profile.cash: return
 profile.cash-=cost
 studio.highlight=1.0
 studio.selected=p.slot
 if cost: profile.owned.append(p.id)
 profile.parts[p.slot]=p.tier
 save()
 beep(1.6)
 back()

func research(i:int,cost:int):
 profile.cash-=cost
 profile.labs[i]+=1
 save()
 back()

func layer(h:float)->int:
 var index:=0
 for i in LEVELS.size():
  if h>=LEVELS[i]: index=i
 return index

func income(sim:Flight)->int:
 if sim.peak<5 or sim.outcome=="Cancelado": return 0
 return int((110+sqrt(sim.peak)*6+sim.speed*.4+220*layer(sim.peak))*(1+.15*profile.labs[0])*(.45 if sim.outcome not in ["Apogeo","Misión cumplida"] else 1.0))

func finish():
 motor.stop()
 reward=income(f)
 bonus=0
 if f.peak>profile.record and f.outcome!="Cancelado":
  bonus=int((100+350*(layer(f.peak)-layer(profile.record)))*(1+.25*profile.labs[2])) if reward else 0
  profile.record=f.peak
 profile.cash+=reward+bonus
 profile.flights+=1
 save()
 beep(1.8 if bonus else .7)
 screen("result")

func summary():
 panel(42,128,457,639)
 label("INFORME    /    %03d"%profile.flights,70,158,17,CYAN)
 label(f.outcome,70,198,33)
 label("%.2f km   ·   %.0f m/s"%[f.peak/1000,f.speed],70,264,25)
 label("Hasta %s\nMax-Q     %.1f kPa\nDuración     %.1f s"%[LAYERS[layer(f.peak)],f.max_q/1000,f.time],70,315,18,MUTED)
 label("Vuelo     +%d     /     Récord     +%d"%[reward,bonus],70,437,18)
 total=label("",70,479,38,AMBER)
 total.create_tween().tween_method(counter,0,reward+bonus,.65)
 button("Volver al hangar",70,582,400,62,back,true)
 button("Relanzar",70,663,400,62,retry)

func counter(v:int):
 if mode=="result": total.text="+ ₡ %d"%v

func retry():
 prepare()
 screen("pad")

func cycle():
 rate= {1:4,4:16,16:64,64:1}[rate]
 screen("fly")

func abort():
 f.outcome="Cancelado"
 finish()

func _physics_process(dt:float):
 if mode=="burn":
  timer-=dt
  hud.text="IGNICIÓN   %.1f"%timer
  if timer<=0: screen("fly")
  return
 if mode!="fly": return
 power=clamp(power+dt*Input.get_axis("ui_down","ui_up"),.12,1)
 var stick:=Vector2(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
 var before:=layer(f.peak)
 var speedup:int=rate
 for i in speedup*2:
  f.step(dt*.5,power,stick)
  if f.outcome!="":
   finish()
   return
 if layer(f.peak)>before: beep(1.35)
 motor.volume_db=linear_to_db(max(.0001,f.throttle))
 status.text=("¡NUEVO RÉCORD!   " if f.peak>profile.record else "")+LAYERS[layer(f.peak)]
 hud.text="%.0f m\n%.1f m/s\n\nTiempo   %.1f s\nPotencia   %.0f %%\nCarga   %.2f G\nPresión   %.1f kPa\nMax-Q   %.1f kPa\n\n%s\nCombustible   %.1f kg"%[f.peak,f.vel.length(),f.time,f.throttle*100,f.load_g,f.q/1000,f.max_q/1000,"¡SOBRECARGA!" if f.stress>0 else "",f.fuel]
 bar.size.x=300*f.fuel/f.initial

func _process(dt:float):
 studio.update_view(mode,f,dt)

func _unhandled_input(event:InputEvent):
 if event is InputEventKey and event.pressed and !event.echo:
  if mode=="pad" and event.keycode==KEY_SPACE: screen("burn")
  elif mode=="fly" and event.keycode==KEY_T: cycle()
 if mode!="shop": return
 if event is InputEventMouseMotion and event.button_mask&MOUSE_BUTTON_MASK_LEFT:
  studio.yaw-=event.relative.x*.008
 if event is InputEventMouseButton and event.pressed:
  if event.button_index==MOUSE_BUTTON_WHEEL_UP: studio.zoom=max(7,studio.zoom-1)
  if event.button_index==MOUSE_BUTTON_WHEEL_DOWN: studio.zoom=min(22,studio.zoom+1)



