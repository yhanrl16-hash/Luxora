extends SceneTree
const O=preload("res://optics.gd")
func _init():
 var errors=0
 var loop=O.trace(["Loop",10,[68],[],{},[42,2]],{12:2})
 if loop.lines.size()!=13 or not loop.lit.is_empty(): errors+=1
 for l in O.MAPS:
  var res=O.trace(l,l[4])
  if res.lit.size()!=l[2].size() or O.trace(l,{}).lit.size()==l[2].size():
   print(l[0],res.lit)
   errors+=1
  for k in l[4]:
   if k in l[2] or k in l[3] or k==l[1] or k in O.portals(l):
    print("overlap ",k)
    errors+=1
 print("Maps: ",O.MAPS.size()," errors: ",errors)
 quit(errors)
