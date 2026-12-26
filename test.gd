extends SceneTree
const O=preload("res://optics.gd")
var errors=0

func check(ok,message):
 if not ok:
  printerr(message)
  errors+=1

func _init():
 var loop=O.trace(["Loop",10,[68],[],{},[42,2],[1]],{12:O.model(12,2)})
 check(loop.lines.size()==4 and loop.lit.is_empty(),"Loop")
 var white=O.trace(["White",10,[18],[],{},[],[3]],{})
 check(white.contacts[18].has(O.WHITE) and white.lit.is_empty(),"White crystal bypass")
 var reflection=O.trace(O.MAPS[0],{15:O.model(15,0)})
 check(reflection.lines.size()==2 and reflection.white.size()==2,"Mirror changed white light")
 var split=O.trace(["Split",10,[18,62],[],{},[],[0,6]],{12:O.model(12,2)})
 check(split.white.size()==3 and split.lit.is_empty(),"Splitter changed white light")
 var level=O.MAPS[6].duplicate(true)
 var prism=O.trace(level,O.solution(level))
 check(prism.white.size()==1 and prism.lines.size()==15,"Prism path count")
 for i in 7:
  check(prism.colors[i].size()==2,"Missing color %d"%i)
 check(prism.lit.size()==2,"Matching pair")
 level[6]=[6,6]
 var partial=O.trace(level,O.solution(level))
 check(partial.lit.size()==1 and partial.lit.has(level[2][1]),"Partial match")
 level[6]=[6,0]
 var wrong=O.trace(level,O.solution(level))
 check(wrong.contacts.size()==2 and wrong.lit.is_empty(),"Wrong color accepted")
 for j in 6:
  var lens={"type":j+3,"p":Vector2.ZERO,"angle":0.0}
  var central=O.refract_lens(Vector2.DOWN,Vector2.ZERO,lens)
  check(central.is_equal_approx(Vector2.DOWN),"Center changed")
  var d=O.refract_lens(Vector2.DOWN,Vector2(10,0),lens)
  check((d.x<0)==(j%2==0),"Wrong convergence")
  check(absf(10+d.x*O.FOCAL[j]/d.y)<0.001,"Focal distance")
 var slit=O.MAPS[24]
 var blocked=O.trace(slit,{})
 check(is_equal_approx(blocked.white[0][1].y,420),"Opaque wall leaked")
 var through=O.trace(slit,{11:O.model(11,0),31:O.model(31,0)})
 check(through.white[-1][1].y>420,"Slit blocked light")
 var double=O.screens(O.MAPS[25])[0]
 check(O.passes(double,268,1) and O.passes(double,452,5) and not O.passes(double,360,1),"Double slit")
 var filtered=O.MAPS[26].duplicate(true)
 var gate=O.screens(filtered)[0]
 check(O.passes(gate,162,0) and not O.passes(gate,162,1) and not O.passes(gate,162,O.WHITE),"Color gate")
 gate[1][0][2]=2
 check(not O.trace(filtered,O.solution(filtered)).lit.has(4),"Wrong filter leaked")
 print("Six focal lengths, slit, double slit and filter verified")
 var directions={}
 for l in O.MAPS:
  var pieces=O.solution(l)
  var res=O.trace(l,pieces)
  var forward=O.direction(l)
  directions[forward]=directions.get(forward,0)+1
  var beam=res.white[0]
  check(beam[0]==O.pos(l[1]) and (beam[1]-beam[0]).normalized().is_equal_approx(forward),l[0]+" launch")
  check(not O.AREA.has_point(beam[0]-forward*60),l[0]+" edge")
  for margin in res.margins:
   if margin[0].distance_to(beam[0])<11:
    check(absf((margin[0]-beam[0]).dot(forward))<0.001,l[0]+" lens margin")
  check(res.lit.size()==l[2].size(),l[0]+" incomplete")
  for id in pieces:
   if pieces[id].type>=3:
    var reduced=pieces.duplicate()
    reduced.erase(id)
    check(O.trace(l,reduced).lit.size()<l[2].size(),l[0]+" lens has no effect")
  for k in l[4]:
   check(k not in l[2] and k not in l[3] and k!=l[1] and k not in O.portals(l),l[0]+" overlap")
   if pieces[k].type==2: pieces.erase(k)
  check(O.trace(l,pieces).lit.is_empty(),l[0]+" no prism")
 check(directions.size()==4,"Missing side")
 print("Emission directions ",directions)
 print("Maps: ",O.MAPS.size()," errors: ",errors)
 quit(errors)
