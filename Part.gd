extends Resource
# Catálogo indexado por anclaje y generación.
const SLOTS = ["Cofia","Depósito","Motor","Aletas","Aviónica"]
const NAMES = [
 ["Pico","Aguja","Delta","Cuarzo","Helios"],
 ["RP-1","Metano","Criogénico","Hidrógeno","Plasma"],
 ["Brasa","Pulso","Vórtice","Titán","Quásar"],
 ["Alba","Vector","Halley","Sable","Orión"],
 ["Nodo","Atlas","Argos","Zenit","Éter"]]
const MASS = [[9,8,7,6,5],[35,52,84,135,210],[32,45,65,91,130],[12,11,10,9,8],[42,46,52,60,74]]
const COST = [0,240,1150,4800,14500]
const CD = [.43,.31,.22,.15,.09]
const FUEL = [32,135,450,1250,3200]
const KN = [3.8,8,17,40,89]
const ISP = [185,248,316,416,570]
const Q = [48,95,170,290,480]
var slot:int
var tier:int
var id:String
var title:String
var price:int
var mass:float
var detail:String
var model:PackedScene

func _init(s:int=0,i:int=0):
 slot=s
 tier=i
 id="%d-%d"%[s,i]
 title=NAMES[s][i]
 mass=MASS[s][i]
 price=int(COST[i]*[.6,1,1,.5,.75][s])
 detail=["Cd %.2f · %d °C"%[CD[i],320+i*420],"%d kg · Ø %.2f m"%[FUEL[i],.62+.09*i],"%.1f kN · %d s"%[KN[i],ISP[i]],"+%d%% control · Cd %.3f"%[i*20,.05-i*.008],"%d kPa · %d G"%[Q[i],6+i*7]][s]
