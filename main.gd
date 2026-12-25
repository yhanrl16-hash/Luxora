extends Node2D
const O=preload("res://optics.gd")
const START=Vector2(84,236)
const GOLD=Color("ffce79")
const ICE=Color("77edff")
const PALETTE=[Color("44ffbb"),Color("ff668c"),Color("8399ff"),GOLD]
const NAMES=["Espelho","Divisor","Prisma"]
var num=0
var unlocked=0
var level=[]
var board={}
var history=[]
var selected=0
var drag=-1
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
 num=n
 level=O.MAPS[n]
 board={}
 history=[]
 won=false
 moves=0
 drag=-1
 hint=-1
 selected=0
 choose()
 update_light()

func count_left(i):
 var total=0
 for v in level[4].values(): total+=int(v>>1==i)
 for v in board.values(): total-=int(v>>1==i)
 return total

func choose():
 if count_left(selected)>0: return
 for i in 3:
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
 return START+Vector2(O.cell(k))*92

func slot(p):
 var v=Vector2i(((p-START)/92).round())
 return v.x*10+v.y if Rect2i(0,0,7,9).has_point(v) else -1

func valid(k):
 return k>=0 and k!=level[1] and k not in level[2] and k not in level[3] and k not in O.portals(level)

func record():
 history.append(board.duplicate())
 moves+=1
 hint=-1

func hint_text():
 var t=level[4][hint]
 if hint in board:
  if board[hint]>>1==t>>1: return "Toque na peça marcada para girar"
  return "Devolva a peça marcada à bandeja"
 if not count_left(t>>1): return "Mova um "+NAMES[t>>1].to_lower()+" para o círculo"
 return "Coloque um "+NAMES[t>>1].to_lower()+" no círculo dourado"

func press(p):
 pointer=p
 if p.y<135:
  if p.x<122 and num>0: start(num-1)
  elif p.x>598 and num<mini(unlocked,O.MAPS.size()-1): start(num+1)
  return
 if won:
  if p.y>1030: start((num+1)%O.MAPS.size())
  return
 if p.y>=1162:
  if p.x<244:
   if history.size():
    board=history.pop_back()
    moves-=1
    hint=-1
    choose()
    update_light()
  elif p.x<476: start(num)
  else:
   hint=-1
   for k in level[4]:
    if board.get(k,-1)!=level[4][k]:
     hint=k
     selected=level[4][k]>>1
     break
 elif p.y>=1020:
  var i=clampi(int((p.x-12)/232),0,2)
  if count_left(i):
   selected=i
   drag=-2
 else:
  var k=slot(p)
  if valid(k): drag=k

func release(p):
 var src=drag
 drag=-1
 if src==-1: return
 var dest=slot(p)
 if src in board and p.y>=1020:
  record()
  board.erase(src)
 elif valid(dest):
  if src==dest and src in board:
   if board[src]==4: return
   record()
   board[src]=board[src]^1
  elif dest not in board:
   if src in board:
    record()
    board[dest]=board[src]
    board.erase(src)
   elif count_left(selected)>0:
    record()
    board[dest]=selected*2+int(selected<2)
   else: return
  else: return
 else: return
 choose()
 update_light()

func _notification(what):
 if what==NOTIFICATION_APPLICATION_FOCUS_OUT:
  drag=-1

func _input(e):
 if e is InputEventMouseButton and e.button_index==MOUSE_BUTTON_LEFT:
  if e.canceled: drag=-1
  elif e.pressed: press(e.position)
  else: release(e.position)
 elif e is InputEventMouseMotion: pointer=e.position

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

func piece(p,t):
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
  var d=Vector2(21,21 if t%2==0 else -21)
  line(p-d,p+d,c,11)
  line(p-d,p+d,Color.WHITE,4)
  if t>=2:
   for a in [-1,1]: draw_circle(p+d.orthogonal()*0.54*a,6,c)

func _draw():
 for j in 115:
  draw_circle(Vector2((j*571)%720,(j*j*37)%1280),1+j%2,Color(ICE,0.16+0.11*sin(time+j)))
 label("L U X O R A",360,56,29,GOLD)
 label("%02d   /   %s"%[num+1,level[0]],360,113,39)
 if num>0: label("‹",72,105,67,ICE)
 if num<mini(unlocked,O.MAPS.size()-1): label("›",648,105,67,ICE)
 label("%d de %d cristais     •     %d movimentos"%[result.lit.size(),level[2].size(),moves],360,162,24,ICE)
 panel(Vector2(360,604),650,840,Color("091329"),Color("304564"))
 for x in 7:
  for y in 9:
   var p=pos(x*10+y)
   draw_circle(p,3,Color("395170"))
 for k in level[3]:
  var p=pos(k)
  panel(p,78,78,Color("202e49"),Color("405272"))
  for j in [-1,0,1]:
   line(p+Vector2(-18,j*12+6),p+Vector2(18,j*12-6),Color("526581"),3)
 for seg in result.lines:
  var a=START+seg[0]*92
  var b=START+seg[1]*92
  for w in [32,21,12,6,3]:
   line(a,b,Color(ICE,0.95 if w<=6 else 0.09) if w>3 else Color.WHITE,w)
  draw_circle(a.lerp(b,fmod(time*1.7,1.0)),4,Color.WHITE)
 var sun=pos(level[1])
 glow(sun,53,GOLD)
 for j in 12:
  var d=Vector2.from_angle(j*TAU/12+time*0.28)
  line(sun+d*23,sun+d*34,GOLD,4)
 draw_circle(sun,18,GOLD)
 draw_circle(sun,11,Color.WHITE)
 for i in level[2].size():
  var k=level[2][i]
  var p=pos(k)
  var c=PALETTE[i]
  var on=k in result.lit
  glow(p,66 if on else 37,c)
  draw_arc(p,33+2*sin(time*3),0,TAU,48,c,4 if on else 2,true)
  var gem=PackedVector2Array([p+Vector2.UP*26,p+Vector2.RIGHT*17,p+Vector2.DOWN*26,p+Vector2.LEFT*17])
  draw_colored_polygon(gem,c if on else Color(c,0.18))
  for j in 4:
   line(gem[j],gem[(j+1)%4],c,3)
   line(gem[j],p,Color.WHITE if on else c,2)
  if on: draw_circle(p,8,Color.WHITE)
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
  piece(pos(k),board[k])
 if hint>=0:
  draw_arc(pos(hint),41,0,TAU,50,GOLD,5,true)
  if hint not in board: piece(pos(hint),level[4][hint])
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
 var msg=["Espelho reflete • Toque para girar","Divisor reflete e deixa a luz passar","Prisma abre dois raios a 45°"][selected]
 if num==0: msg="Toque na grade para colocar e na peça para girar"
 if num==12: msg="Portais violetas mantêm a direção do raio"
 if hint>=0: msg=hint_text()
 if drag in board: msg="Arraste até aqui para devolver a peça"
 label(msg,360,1152,22,GOLD)
 for i in 3:
  var p=Vector2(134+i*226,1210)
  panel(p,211,74,Color("101e35"),Color("324767"))
  label(["Desfazer","Reiniciar","Dica"][i],p.x,1219,25)
 if drag!=-1 and (drag<0 or pointer.distance_to(pos(drag))>20):
  var dest=slot(pointer)
  if valid(dest) and dest not in board:
   draw_arc(pos(dest),40,0,TAU,40,ICE,3,true)
  piece(pointer,board.get(drag,selected*2+int(selected<2)))
