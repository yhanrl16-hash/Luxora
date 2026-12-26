extends RefCounted
# Cell = 10*x+y. The source starts at the top, facing south.
# 0/1 mirrors, 2/3 half mirrors, 4 prism.
# name, source, crystals, walls, solution, gates, required bands, crystal offsets
const MAPS = [
 ["Primeiro raio",10,[62],[17,32,33],{15:0,35:4},[],[2],[Vector2(3,3)]],
 ["Desvio",50,[17],[55,34,35,36],{51:4,42:4,12:1},[],[4],[Vector2(-10,0)]],
 ["Escadaria",0,[67],[4,14,52,53,54],{1:4,12:4,32:0,37:0},[],[3],[Vector2(0,0)]],
 ["Luz dupla",30,[48,64],[11,12,56],{33:4,44:4},[],[5,1],[Vector2(11,0),Vector2(0,7)]],
 ["Horizonte",50,[7,48],[56,34,24,15],{51:4,42:4,2:1},[],[2,4],[Vector2(11,0),Vector2(8,0)]],
 ["Gêmeos",10,[62,67],[15,36,34,44],{11:4,22:4,27:0},[],[1,4],[Vector2(0,11),Vector2(0,11)]],
 ["Leque",30,[6,66],[37,17,57],{33:4},[],[0,6],[Vector2(-10,-10),Vector2(10,-10)]],
 ["Asas",0,[61,67],[6,23,51,55],{4:0,34:4},[],[5,0],[Vector2(-7,-6),Vector2(-10,10)]],
 ["Aurora",30,[3,18,64],[27,57,35],{31:4,13:4},[],[0,4,2],[Vector2(0,-10),Vector2(8,0),Vector2(-3,3)]],
 ["Três sóis",10,[28,61,65],[32,35,46],{12:4,23:4,43:4},[],[3,5,1],[Vector2(0,0),Vector2(-8,-8),Vector2(-8,8)]],
 ["Refração",60,[2,6,38],[65,11,55],{63:4,54:4,34:3,24:4},[],[1,4,3],[Vector2(9,-9),Vector2(4,4),Vector2(0,0)]],
 ["Constelação",0,[20,60,28,68],[6,32,37,55],{3:4,14:4,24:2,44:3,42:3,62:1,41:0,21:0,64:2},[],[3,2,4,5],[Vector2(0,0),Vector2(-11,0),Vector2(-7,0),Vector2(-22,-1)]],
 ["Passagem",10,[38],[4,14,24,34,44,54,64],{56:4},[13,55],[6],[Vector2(7,6)]],
 ["Dois mundos",30,[38,66],[4,14,24,34,44,54,64],{32:0,25:4,36:4},[52,15],[0,5],[Vector2(-10,0),Vector2(0,-9)]],
 ["Salto oblíquo",30,[14,66],[25,35,45,54,12],{33:4},[15,41],[1,6],[Vector2(-11,-11),Vector2(10,-10)]],
 ["Cascata",60,[2,65,58],[3,13,23,43,53,63,36],{61:4,52:4,32:3,17:0,47:4},[35,15],[4,3,2],[Vector2(0,7),Vector2(0,0),Vector2(-7,7)]],
 ["Eclipse",0,[60,68,28],[12,22,31,36,45,56],{3:4,14:4,24:4,18:0},[42,51],[5,1,2],[Vector2(-9,-9),Vector2(-11,11),Vector2(0,-7)]],
 ["Quatro órbitas",30,[7,28,48,67],[4,14,24,34,44,54,64],{36:4,27:4,47:4},[32,35],[0,2,4,6],[Vector2(0,-10),Vector2(-2,0),Vector2(2,0),Vector2(0,-10)]],
 ["Foco",10,[55],[15,16,52],{11:4,33:6},[],[3],[Vector2(25,-35)]],
 ["Dispersão",50,[15],[35,41,53],{51:4,33:9},[],[3],[Vector2(-25,-35)]],
 ["Meia-lua",30,[4,64],[23,43,35],{31:4,53:10},[],[2,4],[Vector2(-3,-3),Vector2(11,-13)]],
 ["Campo aberto",30,[4,64],[24,44,37],{31:4,13:13},[],[3,2],[Vector2(-9,-12),Vector2(-3,3)]],
 ["Menisco",0,[50,56],[21,15,35],{3:0,23:4,45:14},[],[2,4],[Vector2(3,3),Vector2(9,-11)]],
 ["Dupla curva",60,[10,16],[51,55,35],{63:1,43:4,25:17,21:14},[],[3,2],[Vector2(8,-7),Vector2(-11,-14)]],
 ["Fenda",10,[7,67],[15,55],{11:0,31:0,34:4},[],[0,6],[Vector2(-10,-10),Vector2(10,-10)],[[420,[[360,14,-1]]]]],
 ["Fenda dupla",30,[5,65],[16,56],{32:4},[],[1,5],[Vector2(-7,-6),Vector2(7,-6)],[[512,[[268,13,-1],[452,13,-1]]]]],
 ["Filtros",30,[4,64],[25,45],{31:4},[],[0,6],[Vector2(-10,-10),Vector2(10,-10)],[[512,[[162,22,0],[558,22,6]]]]],
 ["Diafragma",10,[56],[15,16,52],{12:4,34:6},[],[3],[Vector2(25,-35)],[[328,[[176,13,-1]]],[696,[[489,19,3]]]]],
]
# Each screen has a height coordinate and apertures [center, half-width, band].
static func screens(level):
 return level[8] if level.size()>8 else []

static func passes(screen,x,band):
 for gap in screen[1]:
  if absf(x-gap[0])<=gap[1] and (gap[2]==WHITE or gap[2]==band):
   return true
 return false

# Signed focal distances in board pixels, in order of the six lens shapes.
const FOCAL=[120.0,-120.0,175.0,-175.0,235.0,-235.0]

static func refract_lens(d,point,m):
 var tangent=Vector2.from_angle(m.angle)
 var normal=tangent.orthogonal()
 if d.dot(normal)<0: normal=-normal
 var slope=d.dot(tangent)/maxf(0.00001,d.dot(normal))
 var height=(point-m.p).dot(tangent)
 return (normal+tangent*(slope-height/FOCAL[m.type-3])).normalized()

static func cell(k:int)->Vector2i:
 return Vector2i(k/10,k%10)

static func portals(level:Array)->Array:
 return level[5]

const WHITE=-1
const SPACING=0.012
const CORE=9.0
static func target(level,k):
 return pos(k)+level[7][level[2].find(k)] if level.size()>7 else pos(k)

const AREA=Rect2(35,184,650,840)
static func pos(k):
 return Vector2(84,236)+Vector2(cell(k))*92

static func model(k,t):
 var angle=PI/4 if t%2==0 else -PI/4
 var center=pos(k)
 if t>=6:
  angle=-angle
  center+=Vector2.from_angle(angle)*20
 return {"p":center,"type":t>>1,"angle":angle}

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
 var colors=[[],[],[],[],[],[],[]]
 var white=[]
 var contacts={}
 var queue=[[pos(level[1]),Vector2.DOWN,WHITE,-1]]
 # Two marginal rays visualize the width of a white beam through a lens.
 var margins=[]
 for m in items.values():
  if m.type>=3:
   for signum in [-1,1]:
    queue.push_front([pos(level[1])+Vector2(signum*10,0),Vector2.DOWN,-2,-1])
   break
 var seen={}
 # Bounded even when a nearly parallel ray keeps bouncing between two splitters.
 while queue.size() and lines.size()+margins.size()<1024:
  var ray=queue.pop_back()
  var p=ray[0]
  var d=ray[1]
  var band=ray[2]
  var state=Vector4i(roundi(p.x*20),roundi(p.y*20),roundi(d.x*10000),roundi(d.y*10000))
  if not seen.has(band): seen[band]={}
  if seen[band].has(state): continue
  seen[band][state]=true
  var far=p+d*1400
  var dist=1400.0
  var kind="stop"
  var hit=-1
  for edge in walls:
   var x=Geometry2D.segment_intersects_segment(p,far,edge[0],edge[1])
   if x!=null: dist=minf(dist,p.distance_to(x))
  if absf(d.y)>0.00001:
   for screen in screens(level):
    var t=(screen[0]-p.y)/d.y
    if t>0.05 and t<dist and not passes(screen,p.x+t*d.x,band):
     dist=t
  for k in level[2]+gates+[level[1]]:
   var t=along(p,d,target(level,k) if k in level[2] else pos(k),27)
   if t<dist:
    dist=t
    kind="fixed"
    hit=k
  for id in items:
   if id==ray[3]: continue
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
  var segment=[p,q,band]
  if band==-2:
   margins.append(segment)
  else:
   lines.append(segment)
   if band==WHITE: white.append(segment)
   else: colors[band].append(segment)
  if kind=="fixed":
   if hit in gates:
    var exit_point=pos(gates[1-gates.find(hit)])+(q-pos(hit))
    queue.append([exit_point,d,band,-1])
   elif hit in level[2] and band!=-2:
    var miss=q.distance_to(target(level,hit))
    if not contacts.has(hit): contacts[hit]={}
    contacts[hit][band]=q-target(level,hit)
    if band==level[6][level[2].find(hit)] and band!=WHITE and miss<=CORE:
     lit[hit]=true
  elif kind=="piece":
   var m=items[hit]
   if m.type==2:
    if band==-2: continue
    # Only white light produces new colors. Later prisms preserve each band.
    var bands=range(7) if band==WHITE else [band]
    for s in [-1,1]:
     for color in bands:
      var angle=s*PI/4
      if band==WHITE: angle-=(color-3)*SPACING
      queue.append([q,d.rotated(angle).normalized(),color,hit])
   elif m.type>=3:
    queue.append([q,refract_lens(d,q,m),band,hit])
   else:
    if m.type==1: queue.append([q,d,band,hit])
    var reflected=d.bounce(Vector2.from_angle(m.angle).orthogonal()).normalized()
    queue.append([q,reflected,band,hit])
 return {"lines":lines,"lit":lit,"white":white,"colors":colors,"contacts":contacts,"margins":margins}
