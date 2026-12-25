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
 ["Constelação",0,[20,60,28,68],[6,32,37,55],{4:0,24:2,44:3,42:3,62:1,41:0,21:0,64:2}]
]
static func cell(k:int)->Vector2i:
 return Vector2i(k/10,k%10)

static func trace(level:Array,pieces:Dictionary)->Dictionary:
 var source=cell(level[1])
 var queue=[[source,Vector2i.DOWN]]
 var seen={}
 var lit={}
 var lines=[]
 while queue.size():
  var ray=queue.pop_back()
  var p=ray[0]
  var d=ray[1]
  var state=Vector4i(p.x,p.y,d.x,d.y)
  if seen.has(state): continue
  seen[state]=true
  var q=p+d
  if not Rect2i(0,0,7,9).has_point(q):
   lines.append([Vector2(p),Vector2(p)+Vector2(d)*0.45])
   continue
  var k=q.x*10+q.y
  if k in level[3]:
   lines.append([Vector2(p),Vector2(p)+Vector2(d)*0.58])
   continue
  lines.append([Vector2(p),Vector2(q)])
  if k in level[2]:
   lit[k]=true
  elif q!=source:
   var t=pieces.get(k,-1)
   if t<0 or t==2 or t==3: queue.append([q,d])
   if t==4:
    for signum in [-1,1]:
     var v=Vector2(d).rotated(signum*PI/4).normalized()
     queue.append([q,Vector2i(v.round())])
   elif t>=0:
    queue.append([q,Vector2i(d.y,d.x)*(1 if t%2==0 else -1)])
 return {"lines":lines,"lit":lit}
