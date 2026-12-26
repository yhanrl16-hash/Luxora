extends Node2D
const O=preload("res://optics.gd")
const START=Vector2(84,236)
const GOLD=Color("ffce79")
const ICE=Color("77edff")
const NAMES=["Espelho","Divisor","Prisma","Biconvexa","Bicôncava","Plano-convexa","Plano-côncava","Menisco positivo","Menisco negativo"]
var lens_menu=false
const LENS_PLUS=Color("71ffe0")
const LENS_MINUS=Color("ecacff")
var num=0
var unlocked=0
var level=[]
var board={}
var history=[]
var selected=0
var drag=-1
var active=-1
var serial=0
var before={}
var offset=Vector2.ZERO
var turning=false
var slider=false
var finger=-1
var turn_start=0.0
var pointer=Vector2.ZERO
var result={}
var time=0.0
var hint=-1
var won=false
var moves=0
var config=ConfigFile.new()
var save_path="user://luz.cfg"

func _ready():
 config.load(save_path)
 unlocked=clampi(config.get_value("game","open",0),0,O.MAPS.size())
 start(mini(unlocked,O.MAPS.size()-1))

func start(n):
 lens_menu=false
 num=n
 level=O.MAPS[n]
 board={}
 history=[]
 won=false
 moves=0
 active=-1
 turning=false
 drag=-1
 hint=-1
 selected=0
 choose()
 update_light()

func count_left(i):
 var total=0
 for v in level[4].values(): total+=int(v>>1==i)
 if i>=3: total=maxi(1,total)
 for v in board.values(): total-=int(v.type==i)
 return total

func choose():
 if count_left(selected)>0: return
 for code in level[4].values():
  var i=code>>1
  if count_left(i)>0:
   selected=i
   return

func update_light():
 result=O.trace(level,board)
 won=result.lit.size()==level[2].size()
 if won and num>=unlocked:
  unlocked=num+1
  config.set_value("game","open",unlocked)
  config.save(save_path)

func pos(k):
 return O.pos(k)

func near_item(p,r=35.0):
 var found=-1
 for id in board:
  var dist=p.distance_to(board[id].p)
  if dist<r:
   r=dist
   found=id
 return found

func valid(p):
 for screen in O.screens(level):
  if absf(p.y-screen[0])<41: return false
 if not O.AREA.grow(-34).has_point(p): return false
 for k in level[2]+O.portals(level)+[level[1]]:
  if p.distance_to(O.target(level,k) if k in level[2] else pos(k))<62: return false
 for k in level[3]:
  var delta=(p-pos(k)).abs()-Vector2(39,39)
  if Vector2(maxf(0,delta.x),maxf(0,delta.y)).length()<34: return false
 for id in board:
  if id!=drag and p.distance_to(board[id].p)<67: return false
 return true

func hint_text():
 var t=level[4][hint]
 var target=O.model(hint,t).p
 var id=near_item(target,66)
 if id!=-1:
  if board[id].type!=t>>1: return "Afaste a peça do círculo dourado"
  if target.distance_to(board[id].p)>3: return "Centralize a peça no círculo dourado"
  return "Use o anel para girar até a linha dourada"
 if t>=6: return "Lentes • "+NAMES[t>>1]+" no círculo dourado"
 if not count_left(t>>1): return "Mova um "+NAMES[t>>1].to_lower()+" para o círculo"
 return "Coloque um "+NAMES[t>>1].to_lower()+" no círculo"

func show_hint():
 hint=-1
 for k in level[4]:
  var m=O.model(k,level[4][k])
  var id=near_item(m.p,2)
  if id<0 or board[id].type!=m.type or (m.type!=2 and absf(sin(board[id].angle-m.angle))>0.002):
   hint=k
   selected=m.type
   return

func press(p):
 pointer=p
 slider=false
 if lens_menu:
  lens_menu=false
  for j in 6:
   if Rect2(lens_card(j)-Vector2(149,86),Vector2(298,172)).has_point(p):
    if count_left(j+3)>0:
     selected=j+3
     active=-1
    break
  return
 if p.x<175 and p.y<70 and not won:
  lens_menu=true
  return
 if active in board and board[active].type!=2 and p.y>=124 and p.y<=184:
  before=board.duplicate(true)
  turning=true
  slider=true
  drag=active
  motion(p)
  return
 if p.y<124:
  if p.x<122 and num>0: start(num-1)
  elif p.x>598 and num<mini(unlocked,O.MAPS.size()-1): start(num+1)
  return
 if won and p.y>=1024:
  start((num+1)%O.MAPS.size())
  return
 if p.y>=1162:
  if p.x<244:
   if history.size():
    board=history.pop_back()
    moves-=1
    hint=-1
    active=-1
    choose()
    update_light()
  elif p.x<476: start(num)
  else: show_hint()
  return
 before=board.duplicate(true)
 turning=false
 offset=Vector2.ZERO
 if p.y>=1024:
  var i=clampi(int((p.x-12)/232),0,2)
  active=-1
  if count_left(i):
   selected=i
   drag=-2
  return
 var id=near_item(p)
 if id!=-1:
  active=id
  drag=id
  offset=board[id].p-p
 elif active in board and board[active].type!=2 and p.distance_to(board[active].p)<=78:
  drag=active
  turning=true
  turn_start=(p-board[drag].p).angle()
 elif valid(p) and count_left(selected)>0:
  drag=-2
  motion(p)
 else: active=-1

func motion(p):
 pointer=p
 if drag==-1: return
 if drag==-2:
  if not valid(p): return
  serial+=1
  drag=serial
  active=drag
  board[drag]={"p":p,"angle":-PI/4,"type":selected}
 if slider:
  board[drag].angle=clampf((p.x-138.0)/424.0,0,1)*TAU
 elif turning:
  var v=p-board[drag].p
  if v.length()<12: return
  board[drag].angle=before[drag].angle+v.angle()-turn_start
 elif valid(p+offset):
  board[drag].p=p+offset
 result=O.trace(level,board)

func cancel_drag():
 if drag!=-1:
  board=before
  active=drag if drag in board else -1
  drag=-1
  turning=false
  update_light()

func release(p):
 if drag==-1: return
 motion(p)
 if drag in board and not turning:
  if p.y>=1024: board.erase(drag)
  # Keep the last legal position when crossing a wall or board edge.
 if before!=board:
  history.append(before)
  moves+=1
  hint=-1
 drag=-1
 turning=false
 choose()
 update_light()

func _notification(what):
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
  finger=-1
  cancel_drag()

func _input(e):
 if e is InputEventScreenTouch:
  if e.canceled and e.index==finger:
   finger=-1
   cancel_drag()
  elif e.pressed and finger==-1:
   finger=e.index
   press(e.position)
  elif not e.pressed and e.index==finger:
   finger=-1
   release(e.position)
  return
 if e is InputEventScreenDrag:
  if e.index==finger: motion(e.position)
  return
 if finger!=-1 or e.device==InputEvent.DEVICE_ID_EMULATION: return
 if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
  if e.canceled: cancel_drag()
  elif e.pressed: press(e.position)
  else: release(e.position)
 elif e is InputEventMouseMotion: motion(e.position)

func _process(dt):
 time+=dt
 queue_redraw()

func label(s,x,y,size,c=Color.WHITE):
 var font=ThemeDB.fallback_font
 draw_string(font,Vector2(x-font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x/2,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)

func panel(center,w,h,c,border):
 var style=StyleBoxFlat.new()
 style.bg_color=c
 style.border_color=border
 style.set_border_width_all(2)
 style.set_corner_radius_all(18)
 var extent=Vector2(w,h)
 draw_style_box(style,Rect2(center-extent/2,extent))

func glow(p,r,c):
 for j in range(1,10):
  draw_circle(p,r*j/9.0,Color(c,0.045))

func line(a,b,c,width):
 draw_line(a,b,c,width,true)

const SPECTRUM=[Color("ff304c"),Color("ff8c24"),Color("ffec32"),Color("40ff78"),Color("23dfff"),Color("4667ff"),Color("bc52ff")]
func draw_spectrum():
 for edge in result.margins:
  line(edge[0],edge[1],Color(0.86,0.94,1,0.65),1.6)
 for segment in result.white:
  var a=segment[0]
  var b=segment[1]
  line(a,b,Color(0.75,0.89,1.0,0.09),30)
  line(a,b,Color(0.85,0.94,1.0,0.28),18)
  line(a,b,Color.WHITE,11)
 # Paint the compact colored fan over the white incident beam.
 for layer in 2:
  for i in 7:
   var c=SPECTRUM[i]
   for segment in result.colors[i]:
    var a=segment[0]
    var b=segment[1]
    var length=a.distance_to(b)
    if length<0.01: continue
    if layer==0:
     line(a,b,Color(c,0.16),9)
    else:
     line(a,b,c,2.8)
     draw_circle(a.lerp(b,fmod(time*155.0/length,1.0)),1.6,c.lightened(0.35))

func lens_card(j):
 return Vector2(200+320*(j%2),396+201*floori(j/2.0))

func lens_shape(p,kind,angle):
 var i=kind-3
 var c=LENS_PLUS if O.FOCAL[i]>0 else LENS_MINUS
 var tangent=Vector2.from_angle(angle)
 var normal=tangent.orthogonal()
 var outline=PackedVector2Array()
 for side in [-1,1]:
  for step in 21:
   var u=(1.0-step/10.0)*side
   var bulge=1-u*u
   var w=0.0
   match i:
    0: w=side*(2+11*bulge)
    1: w=side*(14-10*bulge)
    2: w=-6 if side<0 else -3+15*bulge
    3: w=-8 if side<0 else 11-14*bulge
    4: w=-10+6*bulge if side<0 else -7+18*bulge
    5: w=-12+17*bulge if side<0 else 3+6*bulge
   outline.append(p+tangent*(u*30)+normal*w)
 glow(p,36,c)
 draw_colored_polygon(outline,Color(c,0.38))
 outline.append(outline[0])
 draw_polyline(outline,c,2.8,true)
 draw_circle(p,2,Color.WHITE)

func draw_lens_menu():
 draw_rect(Rect2(0,0,720,1280),Color(0.01,0.025,0.07,0.94))
 label("Lentes",360,165,43,GOLD)
 label("Escolha uma lente e toque no tabuleiro",360,223,25)
 for j in 6:
  var p=lens_card(j)
  var c=LENS_PLUS if j%2==0 else LENS_MINUS
  panel(p,298,172,Color("15233c"),c)
  lens_shape(p-Vector2(0,41),j+3,PI/2)
  label(NAMES[j+3],p.x,p.y+22,24)
  var action="Converge" if j%2==0 else "Diverge"
  label(action if count_left(j+3)>0 else "Em uso",p.x,p.y+59,21,c)
 label("Toque fora das opções para voltar",360,988,23,ICE)

func draw_screens():
 for screen in O.screens(level):
  var y=screen[0]
  var left=O.AREA.position.x
  for gap in screen[1]:
   var a=gap[0]-gap[1]
   var b=gap[0]+gap[1]
   var c=GOLD if gap[2]<0 else SPECTRUM[gap[2]]
   draw_rect(Rect2(left,y-7,a-left,14),Color("60748e"))
   if gap[2]>=0: line(Vector2(a,y),Vector2(b,y),Color(c,0.72),9)
   for x in [a,b]: line(Vector2(x,y-11),Vector2(x,y+11),c,4)
   left=b
  draw_rect(Rect2(left,y-7,O.AREA.end.x-left,14),Color("60748e"))

func piece(p,t,angle=PI/4):
 if t>=6:
  lens_shape(p,t>>1,angle)
  return
 var c=[ICE,Color("c99aff"),Color("ff94bd")][t>>1]
 glow(p,44,c)
 draw_arc(p,33,0,TAU,48,Color(c,0.55),2,true)
 if t==4:
  var tri=PackedVector2Array([p+Vector2(0,-27),p+Vector2(26,17),p+Vector2(-26,17)])
  draw_colored_polygon(tri,Color(c,0.23))
  for i in 3:
   line(tri[i],tri[(i+1)%3],c,4)
   line(p,tri[i],Color.WHITE,2)
 else:
  var d=Vector2.from_angle(angle)*33
  line(p-d,p+d,c,11)
  line(p-d,p+d,Color.WHITE,4)
  if t>=2:
   for a in [-1,1]: draw_circle(p+d.orthogonal()*0.54*a,6,c)

func _draw():
 for j in 115:
  draw_circle(Vector2((j*571)%720,(j*j*37)%1280),1+j%2,Color(ICE,0.16+0.11*sin(time+j)))
 if not won:
  panel(Vector2(91,38),150,54,Color("15233c"),ICE)
  label("Lentes",91,47,24,ICE)
 label("L U X O R A    1.5",360,56,29,GOLD)
 label("%02d   /   %s"%[num+1,level[0]],360,113,39)
 if num>0: label("‹",72,105,67,ICE)
 if num<mini(unlocked,O.MAPS.size()-1): label("›",648,105,67,ICE)
 if active in board and board[active].type!=2:
  var angle=TAU if board[active].angle==TAU else fposmod(board[active].angle,TAU)
  label("Girar",78,163,24,GOLD)
  line(Vector2(138,154),Vector2(562,154),Color("415574"),9)
  var knob=Vector2(138+424*angle/TAU,154)
  line(Vector2(138,154),knob,GOLD,8)
  draw_circle(knob,16,GOLD)
  draw_circle(knob,7,Color("172840"))
  label("%.1f°"%rad_to_deg(angle),629,163,24,GOLD)
 else:
  label("%d de %d cristais     •     %d movimentos"%[result.lit.size(),level[2].size(),moves],360,162,24,ICE)
 panel(Vector2(360,604),650,840,Color("091329"),Color("304564"))
 for k in level[3]:
  var p=pos(k)
  panel(p,78,78,Color("202e49"),Color("405272"))
  for j in [-1,0,1]:
   line(p+Vector2(-18,j*12+6),p+Vector2(18,j*12-6),Color("526581"),3)
 draw_spectrum()
 draw_screens()
 var sun=pos(level[1])
 glow(sun,53,GOLD)
 for j in 12:
  var d=Vector2.from_angle(j*TAU/12+time*0.28)
  line(sun+d*23,sun+d*34,GOLD,4)
 draw_circle(sun,18,GOLD)
 draw_circle(sun,11,Color.WHITE)
 for i in level[2].size():
  var k=level[2][i]
  var p=O.target(level,k)
  var c=SPECTRUM[level[6][i]]
  var on=k in result.lit
  glow(p,66 if on else 37,c)
  draw_arc(p,33+2*sin(time*3),0,TAU,48,c,4 if on else 2,true)
  var gem=PackedVector2Array([p+Vector2.UP*26,p+Vector2.RIGHT*17,p+Vector2.DOWN*26,p+Vector2.LEFT*17])
  draw_colored_polygon(gem,c if on else Color(c,0.18))
  for j in 4:
   line(gem[j],gem[(j+1)%4],c,3)
   line(gem[j],p,Color.WHITE if on else c,2)
  draw_circle(p,O.CORE,Color.WHITE if on else Color("091329"))
  draw_arc(p,O.CORE,0,TAU,32,c,2,true)
  if not on and result.contacts.has(k):
   draw_arc(p,37,0,TAU,48,Color(c,0.45),1.5,true)
 for k in O.portals(level):
  var center=pos(k)
  var violet=Color("bc83ff")
  glow(center,43,violet)
  draw_circle(center,23,Color("180b36"))
  draw_arc(center,22,0,TAU,48,violet,3,true)
  for j in 3:
   var angle=time*1.5+j*TAU/3
   draw_arc(center,31,angle,angle+1.5,24,violet,4,true)
   draw_circle(center+Vector2.from_angle(angle)*31,4,Color.WHITE)
 for k in board:
  var m=board[k]
  piece(m.p,m.type*2,m.angle)
 if active in board and board[active].type!=2:
  var item=board[active]
  draw_arc(item.p,54,0,TAU,80,GOLD,2,true)
  for signum in [-1,1]:
   var h=item.p+Vector2.from_angle(item.angle)*54*signum
   draw_circle(h,10,GOLD)
   draw_circle(h,5,Color("202e49"))
 if hint>=0:
  var model=O.model(hint,level[4][hint])
  draw_arc(model.p,41,0,TAU,50,GOLD,5,true)
  if model.type!=2:
   var vec=Vector2.from_angle(model.angle)*39
   line(model.p-vec,model.p+vec,GOLD,3)
 if won:
  panel(Vector2(360,1138),650,177,Color("143442"),ICE)
  label("Fase concluída!" if num<O.MAPS.size()-1 else "Constelação completa!",360,1129,38,GOLD)
  label("Toque para avançar" if num<O.MAPS.size()-1 else "Jogar novamente",360,1183,28)
  return
 for i in 3:
  var p=Vector2(134+226*i,1074)
  panel(p,211,85,Color("172840"),ICE if selected==i else Color("2a4058"))
  piece(p-Vector2(62,0),i*2)
  label(NAMES[i],p.x+34,1072,23)
  label("× %d"%count_left(i),p.x+34,1101,22,ICE)
 var msg=["Centro para mover • Anel para girar","Divisor reflete e deixa a luz passar","Prisma separa a luz branca em cores"][mini(2,selected)]
 if num==0: msg="Use o prisma para levar amarelo ao centro"
 if num==12: msg="Portais violetas mantêm a direção do raio"
 for k in result.contacts:
  if k not in result.lit:
   msg="A luz branca precisa de um prisma" if result.contacts[k].has(O.WHITE) else "Alinhe a cor do cristal com o centro"
   break
 if num>=18 and num<24: msg="Abra Lentes para ajustar o trajeto"
 if num>=24: msg=["Passe pela fenda dourada","Use as duas fendas","Só passa a cor indicada","Fenda e filtro verde"][num-24]
 if selected>=3:
  msg=NAMES[selected]+(" • Converge" if O.FOCAL[selected-3]>0 else " • Diverge")
 if hint>=0: msg=hint_text()
 if active in board and board[active].type!=2 and hint<0:
  msg="Arraste o centro ou use a barra Girar"
 if drag in board and not turning: msg="Arraste até aqui para devolver a peça"
 label(msg,360,1152,22,GOLD)
 for i in 3:
  var p=Vector2(134+i*226,1210)
  panel(p,211,74,Color("101e35"),Color("324767"))
  label(["Desfazer","Reiniciar","Dica"][i],p.x,1219,25)
 if drag==-2 and pointer.y<1024:
  piece(pointer,selected*2,-PI/4)
 if drag in board and not turning and not valid(pointer+offset):
  draw_arc(pointer+offset,34,0,TAU,40,Color("ff738e"),3,true)
 if lens_menu: draw_lens_menu()
