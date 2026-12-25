extends SceneTree
const O=preload("res://optics.gd")
func _init():
 var errors=0
 var loop=O.trace(["Loop",10,[68],[],{},[42,2]],{12:O.model(12,2)})
 if loop.lines.size()!=4 or not loop.lit.is_empty(): errors+=1
 var reflection=O.trace(O.MAPS[0],O.solution(O.MAPS[0]))
 var directions={}
 for path in reflection.colors:
  if path.size()<2 or path[0][2]!=-path[1][2]:
   errors+=1
   continue
  directions[roundi((path[1][1]-path[1][0]).angle()*10000)]=true
 if directions.size()!=7: errors+=1
 var prism=O.trace(O.MAPS[6],O.solution(O.MAPS[6]))
 var branches={}
 for path in prism.colors:
  if path.size()!=3: errors+=1
  for segment in path.slice(1):
   branches[roundi((segment[1]-segment[0]).angle()*10000)]=true
 if branches.size()!=14: errors+=1
 print("Mirror directions: ",directions.size(),", prism directions: ",branches.size())
 var tilted=O.solution(O.MAPS[0])
 tilted[15].angle=deg_to_rad(48.2)
 var edge=O.trace(["Edge",10,[66],[],{}],tilted)
 if not edge.lit.has(66) or edge.lines[1][1].distance_to(O.pos(66))<28: errors+=1
 for l in O.MAPS:
  var res=O.trace(l,O.solution(l))
  if res.lit.size()!=l[2].size() or O.trace(l,{}).lit.size()==l[2].size():
   print(l[0],res.lit)
   errors+=1
  for k in l[4]:
   if k in l[2] or k in l[3] or k==l[1] or k in O.portals(l):
    print("overlap ",k)
    errors+=1
 print("Maps: ",O.MAPS.size()," errors: ",errors)
 quit(errors)
