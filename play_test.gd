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
func run():
 g=Game.new()
 g.save_path="user://test_only.cfg"
 DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
 root.add_child(g)
 tap(g.pos(21))
 tap(g.pos(21),g.pos(22))
 assert(g.board.has(22))
 tap(Vector2(100,1210))
 assert(g.board.has(21))
 tap(g.pos(21),Vector2(200,1090))
 assert(g.board.is_empty())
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
 for n in Game.O.MAPS.size():
  assert(g.num==n)
  for gate in Game.O.portals(g.level):
   tap(g.pos(gate))
   assert(g.board.is_empty())
  for k in g.level[4]:
   var t=g.level[4][k]
   tap(Vector2(134+226*(t>>1),1074),g.pos(k))
   if g.won: break
   if g.board[k]!=t: tap(g.pos(k))
   if g.won: break
  assert(g.won)
  print(n+1," solved in ",g.moves)
  tap(Vector2(360,1140))
 var fresh=Game.new()
 fresh.save_path=g.save_path
 root.add_child(fresh)
 assert(fresh.unlocked==Game.O.MAPS.size())
 DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
 print("PASS")
 quit()
