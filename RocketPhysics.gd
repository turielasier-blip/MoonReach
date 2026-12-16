extends RefCounted
const P=preload("res://Part.gd")
const G=9.80665
var pos:=Vector3.ZERO
var vel:=Vector3.ZERO
var dry:=0.0
var fuel:float
var initial:float
var force:float
var isp:float
var area:float
var cd:float
var control:float
var q_limit:float
var g_limit:float
var thermal:float
var response:float
var time:=0.0
var peak:=0.0
var speed:=0.0
var q:=0.0
var max_q:=0.0
var load_g:=0.0
var throttle:=0.0
var tilt:=Vector2.ZERO
var outcome:=""
var stress:=0.0

func _init(parts:Array,eff:int):
 for s in 5:
  dry+=P.MASS[s][parts[s]]
 var e:int=parts[2]
 fuel=P.FUEL[parts[1]]
 initial=fuel
 force=P.KN[e]*1000
 isp=P.ISP[e]*(1+.035*eff)
 response=3+e
 area=PI*pow((.62+.09*parts[1])/2,2)
 cd=P.CD[parts[0]]+.05-.008*parts[3]
 control=1+.2*parts[3]+.15*parts[4]
 q_limit=P.Q[parts[4]]*1000
 g_limit=6+parts[4]*7
 thermal=320+420*parts[0]

func twr()->float:
 return force/((dry+initial)*G)

func dv()->float:
 return isp*G*log(1+initial/dry)

# Integración semiimplícita en SI. Eje vertical local Y.
func step(dt:float,target:float,stick:Vector2):
 time+=dt
 var h:float=max(pos.y,0)
 var rho:=1.225*exp(-h/8500)
 var gravity:=G*pow(6371000.0/(6371000+h),2)
 throttle=move_toward(throttle,target,dt*response) if fuel>0 else 0.0
 var burnt:float=min(fuel,force*throttle*dt/(isp*G))
 var thrust:=burnt*isp*G/dt
 var mass:=dry+fuel-burnt*.5
 fuel-=burnt
 q=.5*rho*vel.length_squared()
 max_q=max(max_q,q)
 var gust:=Vector2(sin(time*2),cos(time*3))*.055*rho
 tilt+=(stick*1.35+gust-tilt*control)*dt
 var axis:=Vector3(tilt.x,1,tilt.y).normalized()
 var acc:Vector3=(axis*thrust-vel.normalized()*q*cd*area)/mass
 load_g=acc.length()/G
 # Proxy térmico y tolerancia breve a sobrecargas.
 var heat:=.00048*vel.length_squared()*sqrt(rho)
 var risk:float=max(q/q_limit,load_g/g_limit,heat/thermal,tilt.length()/1.05)
 stress=max(0,stress+dt*(risk-1 if risk>1 else -.4))
 if stress>.15:
  outcome="Fallo estructural"
  return
 vel+=(acc-Vector3.UP*gravity)*dt
 if h<=0 and vel.y<0:
  vel.y=0
 pos+=vel*dt
 speed=max(speed,vel.length())
 peak=max(peak,pos.y)
 if peak>=3000000:
  outcome="Misión cumplida"
 elif peak>0 and vel.y<=0:
  outcome="Apogeo"
 elif peak==0 and time>2:
  outcome="Sin despegue"

func forecast()->float:
 for i in 60000:
  step(.04,1,Vector2.ZERO)
  if outcome!="": break
 return peak

