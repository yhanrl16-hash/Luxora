extends SceneTree
const O=preload("res://optics.gd")
func _init():
 var errors=0
 var loop=O.trace(["Loop",10,[68],[],{},[42,2]],{12:O.model(12,2)})
 if loop.lines.size()!=4 or not loop.lit.is_empty(): errors+=1
 var reflection=O.trace(O.MAPS[0],O.solution(O.MAPS[0])).lines
 if reflection[0][2]!=-reflection[1][2] or reflection[1][4]<=reflection[1][3]: errors+=1
 var prism=O.trace(O.MAPS[6],O.solution(O.MAPS[6])).lines
 if prism.size()!=3 or prism[1][2]!=-prism[2][2]: errors+=1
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
