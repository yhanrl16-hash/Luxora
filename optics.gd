extends RefCounted
# Cell = 10*x+y. The source starts at the top, facing south.
# 0/1 mirrors, 2/3 half mirrors, 4 prism.
const MAPS = [
 ["Primeiro raio",10,[65],[17,32,33],{15:0}],
 ["Desvio",50,[17],[55,34,35,36],{52:1,12:1}],
 ["Escadaria",0,[67],[4,14,52,53,54],{2:0,32:0,37:0}],
 ["Luz dupla",30,[38,64],[11,12,56],{34:2}],
 ["Horizonte",50,[7,58],[56,34,24,15],{52:3,2:1,55:1,45:1,48:0}],
 ["Gêmeos",10,[62,67],[25,26,34,44],{12:2,17:0}],
 ["Leque",30,[6,66],[37,17,57],{33:4}],
 ["Asas",0,[61,67],[6,23,51,55],{4:0,34:4}],
 ["Aurora",30,[3,18,64],[27,57,35],{31:4,13:4}],
 ["Três sóis",10,[18,61,65],[32,35,46],{13:2,43:4}],
 ["Refração",60,[2,6,38],[65,12,55],{64:1,34:3,24:4}],
 ["Constelação",0,[20,60,28,68],[6,32,37,55],{4:0,24:2,44:3,42:3,62:1,41:0,21:0,64:2}],
 ["Passagem",10,[6],[4,14,24,34,44,54,64],{56:1},[13,55]],
 ["Dois mundos",30,[7,65],[4,14,24,34,44,54,64,36],{32:0,55:2,57:1},[52,15]],
 ["Salto oblíquo",30,[14,66],[25,35,45,54,12],{33:4},[15,41]],
 ["Cascata",60,[2,65,58],[3,13,23,43,53,63,36],{62:1,32:3,17:0,47:4},[35,15]],
 ["Eclipse",0,[60,68,28],[12,22,31,36,45,56],{4:2,24:4,8:0},[42,51]],
 ["Quatro órbitas",30,[8,16,55,66],[4,14,24,34,44,54,64],{36:2,56:3,38:1,18:2},[32,35]]
]
static func cell(k:int)->Vector2i:
 return Vector2i(k/10,k%10)

static func portals(level:Array)->Array:
 return level[5] if level.size()>5 else []

const AREA=Rect2(35,184,650,840)
static func pos(k):
 return Vector2(84,236)+Vector2(cell(k))*92

static func model(k,t):
 return {"p":pos(k),"type":t>>1,"angle":PI/4 if t%2==0 else -PI/4}

static func solution(level):
 var items={}
 for k in level[4]: items[k]=model(k,level[4][k])
 return items

static func edges(box):
 var a=box.position
 var b=box.end
 var c=Vector2(a.x,b.y)
 var d=Vector2(b.x,a.y)
 return [[a,c],[c,b],[b,d],[d,a]]

# Project onto the optical axis for lenses, portals and receivers.
static func along(p,d,center,radius):
 var v=center-p
 if absf(v.cross(d))>radius: return INF
 var dist=v.dot(d)
 return dist if dist>0.05 else INF

static func trace(level,items):
 var gates=portals(level)
 var walls=edges(AREA)
 for k in level[3]: walls.append_array(edges(Rect2(pos(k)-Vector2(39,39),Vector2(78,78))))
 var lit={}
 var lines=[]
 var colors=[]
 for band in range(-3,4):
  var path=trace_band(level,items,gates,walls,band)
  colors.append(path.lines)
  lit.merge(path.lit)
  if band==0: lines=path.lines
 return {"lines":lines,"lit":lit,"colors":colors}

static func trace_band(level,items,gates,walls,band):
 # Seven parallel rays hit different points on the actual optical surface.
 var queue=[[pos(level[1])+Vector2(band*6,0),Vector2.DOWN,1,false,-1]]
 var seen={}
 var lit={}
 var lines=[]
 # Bounded even when a nearly parallel ray keeps bouncing between two splitters.
 while queue.size() and lines.size()<192:
  var ray=queue.pop_back()
  var p=ray[0]
  var d=ray[1]
  var side=ray[2]
  var dispersed=ray[3]
  var state=Vector4i(roundi(p.x*20),roundi(p.y*20),roundi(d.x*10000),roundi(d.y*10000))
  if seen.has(state): continue
  seen[state]=true
  var far=p+d*1400
  var dist=1400.0
  var kind="stop"
  var hit=-1
  for edge in walls:
   var x=Geometry2D.segment_intersects_segment(p,far,edge[0],edge[1])
   if x!=null: dist=minf(dist,p.distance_to(x))
  for k in level[2]+gates+[level[1]]:
   var t=along(p,d,pos(k),27)
   if t<dist:
    dist=t
    kind="fixed"
    hit=k
  for id in items:
   if id==ray[4]: continue
   var m=items[id]
   var t=INF
   if m.type==2:
    t=along(p,d,m.p,24)
   else:
    var axis=Vector2.from_angle(m.angle)
    var den=d.cross(axis)
    if absf(den)>0.00001:
     var v=m.p-p
     if absf(v.cross(d)/den)<=33.0: t=v.cross(axis)/den
   if t>0.05 and t<dist:
    dist=t
    kind="piece"
    hit=id
  var q=p+d*dist
  lines.append([p,q,side])
  if kind=="fixed":
   if hit in gates:
    var exit_point=pos(gates[1-gates.find(hit)])+(q-pos(hit))
    queue.append([exit_point,d,side,dispersed,-1])
   elif hit in level[2]: lit[hit]=true
  elif kind=="piece":
   var m=items[hit]
   if m.type==2:
    for s in [-1,1]:
     var angle=s*PI/4-side*band*0.043
     queue.append([q,d.rotated(angle).normalized(),side,true,hit])
   else:
    if m.type==1: queue.append([q,d,side,dispersed,hit])
    var reflected=d.bounce(Vector2.from_angle(m.angle).orthogonal()).normalized()
    # Mild separation on the first mirror, stronger dispersion in prisms.
    if not dispersed: reflected=reflected.rotated(side*band*0.012)
    queue.append([q,reflected,-side,true,hit])
 return {"lines":lines,"lit":lit}
