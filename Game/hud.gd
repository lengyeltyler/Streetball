extends CanvasLayer
const NAVY=Color("10243af5")
const PAPER=Color("fff4ce")
const MINT=Color("54ffe2")
const GOLD=Color("ffbb50")
var top
var bottom
var center
var note
var status
var hint
var keys
var panel
var commands
var controls
var fills=[]
var tracks=[]
var labels=[]
var typeface=SystemFont.new()

func slab(parent,x,y,w,h,c):
 var n=ColorRect.new()
 n.position=Vector2(x,y)
 n.size=Vector2(w,h)
 n.color=c
 parent.add_child(n)
 return n

func words(parent,x,y,w,h,txt,sz,c,align=0):
 var n=Label.new()
 n.position=Vector2(x,y)
 n.size=Vector2(w,h)
 n.text=txt
 n.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
 n.horizontal_alignment=align
 n.add_theme_font_override("font",typeface)
 n.add_theme_font_size_override("font_size",sz)
 n.add_theme_color_override("font_color",c)
 parent.add_child(n)
 return n

func _ready():
 typeface.font_names=PackedStringArray(["Avenir Next","DejaVu Sans","Arial"])
 typeface.font_weight=700
 top=slab(self,0,0,1280,76,NAVY)
 slab(top,0,0,9,76,MINT)
 words(top,26,6,240,40,"STREETBALL",29,PAPER)
 words(top,28,42,260,23,"MAPLE STREET    /    FALL  2003",13,MINT)
 status=words(top,310,4,660,37,"",20,PAPER,1)
 hint=words(top,284,39,712,25,"",15,MINT,1)
 for i in 2:
  var x=1000+i*134
  var c=MINT if i==0 else GOLD
  labels.append(words(top,x,12,132,27,"",14,c))
  tracks.append(slab(top,x,46,110,6,Color("385369")))
  fills.append(slab(top,x,46,110,6,c))
 center=slab(self,380,101,520,48,NAVY)
 note=words(center,0,0,520,48,"",19,PAPER,1)
 bottom=slab(self,0,633,1280,87,NAVY)
 slab(bottom,0,0,1280,3,GOLD)
 keys=words(bottom,6,7,1268,40,"",16,PAPER,1)
 commands=words(bottom,5,44,1270,32,"X  Clips    P  Watch    1–7  Modes      M  Players      Tab  Swap      R  Reset      B  Ratings      C  Assist      T  Slow      V  Zoom    H  Help    F7  Title",15,MINT,1)
 controls=commands.text
 panel=slab(self,124,90,1032,530,NAVY)
 slab(panel,0,0,1032,6,GOLD)
 words(panel,32,18,940,50,"PRACTICE BOOK     /     MAPLE STREET",26,GOLD)
 var rows=[
 "1    ROUTES     Throw to B, then run right. Solo control follows the receiver.",
 "2    OPEN FIELD     A scores right. B closes in and times a wrap or diving tackle.",
 "3    TRENCHES     A blocks for six seconds. B rushes left past the yellow line.",
 "4    RETURN     A punts. B moves to the gold spot and returns left.",
 "5    PICKS     B intercepts and runs left.       6    SHOTGUN     A snaps to B.",
 "P1    WASD move    Shift sprint    F action    G alternate    Space jump    E dive    Q skill",
 "P2    Arrows move    J sprint    K action    L alternate    I jump    O dive    U skill",
 "Action throws short, punts, blocks, rushes or tackles. Hold it to catch with assist off.",
 "Alternate throws deep, spins, pass blocks or sheds. Skill fakes on routes or stiff-arms.",
 "7   FREE RUN     F toggles the ball. R resets. Use 1–6 for drills and M for two players.",
 "B cycles A through V5, 35 and 90. N toggles sound. H closes help. F7 returns to title."
 ]
 for i in rows.size():
  words(panel,32,72+i*39,975,37,rows[i],17,MINT if i in [5,6] else PAPER)
 panel.hide()

func paint(g):
 var size=get_viewport().get_visible_rect().size
 top.position.x=(size.x-1280)*.5
 bottom.position=Vector2(top.position.x,size.y-87)
 center.position.x=(size.x-520)*.5
 panel.position=(size-panel.size)*.5
 panel.visible=g.help
 var profile=["V5","35","90"][g.practice_grade]
 status.text="%02d   /   %s      •      %s      •      %04.1f s" % [g.mode+1,g.DRILLS[g.mode],"2P" if g.duo else "SOLO",g.clock]
 hint.text=g.GOALS[g.mode]
 for i in 2:
  var p=g.players[i]
  labels[i].text=("%s   %s    %.1f m/s"%["A" if i==0 else "B",profile if i==0 else "V5",p.v.length()])
  fills[i].size.x=110*p.energy
 center.visible=not g.help and (g.result!="" or not g.started or g.toast>0)
 note.text=g.result+"     /     R  RESET" if g.result!="" else ("ENTER   /   START REP      •      H   /   CONTROLS" if not g.started else g.notice)
 var action=["F  Quick    G  Deep    Q  Fake","F  Tackle    G  Spin    Q  Stiff arm","F  Block / rush    G  Protect / shed","F  Punt / tackle    G  Spin","F  Throw / pick    G  Deep","F  Snap / receive","F  Ball    G  Spin"][g.mode]
 var row="WASD  Move     Shift  Sprint     "+action+"     Space  Jump     E  Dive"
 if g.duo:row="P1   WASD   Shift   F / G   Space   E   Q             P2   Arrows   J   K / L   I   O   U"
 keys.text=row+"       |       Catch "+("AUTO" if g.auto_catch else "HOLD")+("    •   SLOW" if g.slow else "")

 commands.text=controls
 for item in [labels[1],fills[1],tracks[1]]:item.visible=not g.review and g.mode!=6
 if g.mode==6:
  status.text="FREE RUN     /     MARCUS REED     •     6.5"
  note.text="WASD   /   MOVE       •       P   /   WATCH" if not g.started else g.notice
  keys.text="WASD  Move     Shift  Sprint     F  Ball     Space  Jump     E  Dive"+("     G  Spin     Q  Stiff arm" if g.with_ball else "")
  commands.text="X  All clips      P  Watch      1–6  Drills      R  Reset      T  Slow      V  Zoom    H  Help    F7  Title"+("     •   SLOW" if g.slow else "")
 if g.review:
  center.hide()
  status.text="MOTION REVIEW    /    "+g.TAKES[g.review_id]
  hint.text="%02d / 07      •      %s      •      %.2f s"%[g.review_id+1,"PAUSED" if g.review_pause else ("SLOW" if g.slow else "REAL TIME"),g.review_time]
  keys.text="Space   Pause / play         Period   Step frame         Left / Right   Change take         R   Restart"
  commands.text="T   Slow motion             P or Esc   Return to practice"

 if g.gallery!=null:
  var viewer=g.gallery
  center.hide()
  for item in [labels[1],fills[1],tracks[1]]:item.hide()
  status.text="MARCUS REED     /     %02d OF %02d      •      %s"%[viewer.index+1,g.book.moves.size(),viewer.move.name.to_upper()]
  hint.text="%s     /     %s     /     %.2f of %.2f s     /     %s"%[viewer.move.group,["Front","Side","Face"][viewer.view],minf(viewer.clock,viewer.duration),viewer.duration,"PAUSED" if viewer.paused else ("SLOW" if g.slow else "PLAY")]
  keys.text="Left / Right   Select clip       Space   Pause / play       , / .   Step back / forward"
  commands.text="V   Change view       T   Slow motion       R   Restart       X or Esc   Return to practice"
