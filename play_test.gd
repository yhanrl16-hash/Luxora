extends SceneTree
const Game=preload("res://main.gd")
var g
func _init():
 call_deferred("run")
func tap(p,end=null):
 for down in [true,false]:
  var e=InputEventMouseButton.new()
  e.position=p if down or end==null else end
  e.button_index=MOUSE_BUTTON_LEFT
  e.pressed=down
  g._input(e)
func rotate_by(center,delta):
 var handle=Vector2.RIGHT*54
 if center.x>600: handle=-handle
 tap(center+handle,center+handle.rotated(delta))

func touch(from,to):
 var down=InputEventScreenTouch.new()
 down.position=from
 down.pressed=true
 g._input(down)
 var move=InputEventScreenDrag.new()
 move.position=to
 g._input(move)
 var up=InputEventScreenTouch.new()
 up.position=to
 g._input(up)

func run():
 g=Game.new()
 g.save_path="user://test_only.cfg"
 DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
 root.add_child(g)
 assert(g.tray==[0,1,2])
 assert(g.count_left(3)==0)
 for n in [18,19,20,21,22,23,27]:
  g.start(n)
  assert(g.tray.size()==(5 if n==23 else 4))
  await process_frame
  for slot in range(3,g.tray.size()):
   var kind=g.tray[slot]
   var card=g.tray_rect(slot).get_center()
   var point_on_board=Vector2.ZERO
   for item in Game.O.solution(g.level).values():
    if item.type==kind: point_on_board=item.p
   assert(g.valid(point_on_board))
   touch(card,point_on_board)
   assert(g.board[g.active].type==kind and g.count_left(kind)==0)
   await process_frame
   touch(point_on_board,card)
   assert(g.board.is_empty() and g.count_left(kind)==1)
   tap(Vector2(100,1210))
   assert(g.count_left(kind)==0)
   tap(Vector2(360,1200))
   assert(g.count_left(kind)==1)
 print("Tray, returns, undo and reset OK")
 g.start(0)
 var point=Vector2(177.25,435.5)
 touch(Vector2(134,1074),point)
 assert(g.board[g.active].p==point)
 touch(point,point+Vector2(0,31.25))
 assert(g.board[g.active].p==point+Vector2(0,31.25))
 touch(Vector2(300,155),Vector2(211,155))
 assert(absf(g.board[g.active].angle-73.0/424*TAU)<0.0001)
 assert(g.result.white.size()>0 and g.result.white.size()==g.result.lines.size())
 print("Native touch: placement, drag and angle OK")
 touch(Vector2(360,1200),Vector2(360,1200))
 tap(g.pos(21))
 tap(g.pos(21),g.pos(22))
 assert(g.near_item(g.pos(22))!=-1)
 tap(Vector2(100,1210))
 assert(g.near_item(g.pos(21))!=-1)
 tap(g.pos(21),Vector2(200,1090))
 assert(g.board.is_empty())
 tap(Vector2(134,1074))
 var free=Vector2(180.25,458.75)
 tap(free)
 var id=g.active
 assert(g.board[id].p==free)
 g.press(free)
 g.motion(free+Vector2(46,0))
 assert(g.result.lines.size()==1)
 g.cancel_drag()
 assert(g.result.lines.size()==2)
 var delta=deg_to_rad(17.3)
 rotate_by(free,delta)
 assert(absf(g.board[id].angle+PI/4-delta)<0.00001)
 var ray=g.result.lines[1]
 assert((ray[1]-ray[0]).normalized().distance_to(Vector2.LEFT.rotated(2*delta))<0.0001)
 tap(Vector2(100,1210))
 assert(absf(g.board[id].angle+PI/4)<0.00001)
 tap(Vector2(360,1200))
 tap(Vector2(580,1200))
 assert(g.hint==15 and g.hint_text().contains("Coloque"))
 tap(g.pos(15))
 tap(Vector2(580,1200))
 assert(g.hint_text().contains("girar"))
 tap(Vector2(360,1200))
 g.press(g.pos(15))
 g.notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
 g.release(g.pos(15))
 assert(g.board.is_empty())
 # A single matched crystal cannot advance the campaign.
 g.level=Game.O.MAPS[6].duplicate(true)
 g.level[6]=[6,6]
 g.board=Game.O.solution(g.level)
 g.update_light()
 assert(g.result.lit.size()==1 and not g.won and g.unlocked==0)
 tap(Vector2(650,85))
 assert(g.num==0)
 g.start(0)
 for n in Game.O.MAPS.size():
  assert(g.num==n)
  var initial=g.result.white[0].duplicate()
  tap(Vector2(360,1200))
  assert(g.result.white[0]==initial)
  g.show_hint()
  assert(g.hint==g.level[4].keys()[0])
  for gate in Game.O.portals(g.level):
   tap(g.pos(gate))
   assert(g.board.is_empty())
  for k in g.level[4]:
   var t=g.level[4][k]
   var m=Game.O.model(k,t)
   var slot=g.tray.find(m.type)
   assert(slot>=0)
   var center=g.tray_rect(slot).get_center()
   if t>=6:
    touch(center,center)
    assert(g.selected==m.type)
    touch(m.p,m.p)
   else:
    tap(center,m.p)
   if g.won: break
   if m.type!=2 and m.angle>0: rotate_by(m.p,PI/2)
   if g.won: break
  if not g.won: print("Failed ",n+1,g.board)
  assert(g.won)
  await process_frame
  print(n+1," solved in ",g.moves)
  tap(Vector2(360,1140))
 var fresh=Game.new()
 fresh.save_path=g.save_path
 root.add_child(fresh)
 assert(fresh.unlocked==Game.O.MAPS.size())
 DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
 print("PASS")
 quit()
