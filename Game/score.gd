extends Control
const Grid=preload("res://grid.gd")
var g
var font=SystemFont.new()
const NIGHT=Color("102338")
const INK=Color("132c45f7")
const MILK=Color("fff3d9")
const FADE=Color("b8cadd")
const SUN=Color("ffc34e")
var cards=[]
func _ready():
 mouse_filter=MOUSE_FILTER_IGNORE
 font.font_names=PackedStringArray(["Avenir Next","Helvetica Neue","Arial"])
 font.font_weight=800
 for i in 10:cards.append(load("res://cards/%02d.png"%(i+1)))
func text(s,x,y,px,c=MILK,w=-1,align=HORIZONTAL_ALIGNMENT_LEFT):
 draw_string(font,Vector2(x,y),str(s),align,w,px,c)
func block(x,y,w,h,c):
 draw_rect(Rect2(x,y,w,h),c)
func mid(s,x,y,px,c=MILK,w=200):
 text(s,x-w*.5,y,px,c,w,HORIZONTAL_ALIGNMENT_CENTER)
var draw_us=0
func _draw():
 var start=Time.get_ticks_usec()
 paint_hud()
 draw_us=Time.get_ticks_usec()-start
func paint_hud():
 var offense=g.side==g.user
 var team=g.INK[g.user]
 var focus=g.display_control()
 if g.auto:
  focus=g.qb if g.state in ["set","snap","kick"] or g.kick.active else (g.pass_to if g.state=="air" else g.held)
  team=g.INK[focus/5]
 var p=g.players[focus]
 var presnap=g.state=="set"
 var ending=g.state in ["dead","final"]
 if presnap and offense and not g.auto and not g.kick.active:
  for j in 4:
   var pos=g.cam.unproject_position(g.players[g.O[j+1]].position)
   var path=g.routes[j]
   var handoff=g.play==3 and j==2
   var color=SUN if handoff else Color(team,.76)
   if handoff:path=[g.point(-1.53,1.1*g.flank),g.point(-.2,3.7*g.flank),g.point(5.,4.55*g.flank)]
   for goal in path:
    var end=g.cam.unproject_position(goal)
    if pos.distance_to(end)>1:
     var clipped=end
     if end.x<14 or end.x>1266:
      var t=(clampf(end.x,14.,1266.)-pos.x)/(end.x-pos.x)
      clipped=pos.lerp(end,t)
     draw_dashed_line(pos,clipped,color,3.5 if handoff else 2.,8.)
     if clipped!=end:
      var back=(pos-end).normalized()
      for turn in [-.57,.57]:draw_line(clipped,clipped+back.rotated(turn)*11.,color,2.,true)
      pos=clipped
      break
     pos=end
   if pos.x>15. and pos.x<1265.:draw_circle(pos,4.,color)
 if not g.kick.active and not ending:
  # Yard references stay at the edge of the TV frame even on a tight camera.
  for yard in Grid.LABELS:
   var floor_point=Vector3(yard*Grid.Y,0,g.sight.z)
   var x=g.cam.unproject_position(floor_point).x
   if x<35 or x>1245:continue
   block(x-17,601,34,26,Color("102338ba"))
   mid(str(Grid.MID-absi(yard)),x,620,15,MILK,34)
 var badges=[]
 for i in 10:
  var a=g.players[i]
  if g.kick.active or g.cam.is_position_behind(a.position):continue
  if ending and a.act=="Down":continue
  var pt=g.cam.unproject_position(a.position)
  var ink=g.INK[i/5]
  var target=g.O.find(i)
  var badge=offense and target>0 and g.play!=3 and not g.committed and (presnap or (g.held==g.qb and g.state=="live") or g.state=="snap") and not g.auto
  if not pt.is_finite():continue
  # Draw below the boots in screen space so nearby bodies cannot hide the team.
  var mine=i==focus and not g.auto
  var foot=pt+Vector2(0,12 if mine else 9)
  var size=12 if mine else 9
  if mine:draw_circle(foot,size+3,MILK)
  draw_circle(foot,size+1,NIGHT)
  draw_circle(foot,size-1,ink)
  if i<5:
   draw_line(foot+Vector2(-5,0),foot+Vector2(5,0),NIGHT,3,true)
  else:
   for s in [-1,1]:
    draw_line(foot+Vector2(s*5,-2),foot+Vector2(0,3),NIGHT,3,true)
  if badge:
   var v=g.cam.unproject_position(a.position+Vector3.UP*(a.profile.height*1.86))
   var x=clampf(v.x,19.,1261.)
   var y=clampf(v.y,84.,602.)
   var qb_foot=g.cam.unproject_position(g.players[g.qb].position)+Vector2(0,12)
   if Vector2(x,y).distance_to(qb_foot)<38.:
    x=clampf(qb_foot.x-41*g.dir,20.,1260.)
    draw_line(Vector2(x,y),v,NIGHT,2.,true)
   for previous in badges:
    if absf(x-previous.x)<30 and absf(y-previous.y)<30:
     y=previous.y-32 if previous.y>118 else previous.y+32
   badges.append(Vector2(x,y))
   if g.queued==target-1 or i==g.pass_to:draw_circle(Vector2(x,y),18,MILK)
   draw_circle(Vector2(x,y),14,NIGHT)
   draw_circle(Vector2(x,y),11,ink if not g.blocked.has(i) else FADE)
   mid(target,x,y+6,16,NIGHT,24)
  elif i==focus and not g.auto:
   var head=a.position+Vector3.UP*(a.profile.height*1.94)
   if g.cam.is_position_behind(head):continue
   var t=g.cam.unproject_position(head)
   if not t.is_finite() or not Rect2(-10,-10,1300,740).has_point(t):continue
   draw_colored_polygon([t+Vector2(-8,-4),t+Vector2(8,-4),t+Vector2(0,6)],ink)
 if (g.state in ["set","live","snap"] and not g.kick.active) or (g.state=="dead" and g.contact):
  var carrier=g.players[g.held]
  var at=g.cam.unproject_position(carrier.position+Vector3.UP*1.88*carrier.profile.height)
  if not presnap and not ending and (g.held!=g.control or g.auto):
   draw_circle(at,8,NIGHT)
   draw_circle(at,5,SUN)
  var grip=g.cam.unproject_position(g.ball.position)
  if presnap:
   draw_circle(grip,6,NIGHT)
   draw_circle(grip,4,Color("bd6939"))
   draw_line(grip+Vector2(-2,0),grip+Vector2(2,0),MILK,1.6,true)
  draw_arc(grip,8.,0,TAU,24,NIGHT,3.1,true)
  draw_arc(grip,8.,0,TAU,24,SUN,1.55,true)
 if g.state=="air" or (g.kick.active and g.kick.phase=="flight"):
  var v=g.cam.unproject_position(g.ball.position)
  draw_arc(v,11,0,TAU,20,NIGHT,4.,true)
  draw_arc(v,11,0,TAU,20,MILK,2.,true)
  if g.state=="air":
   var landing=g.cam.unproject_position(g.landing)
   draw_arc(landing,14,0,TAU,28,NIGHT,4.,true)
   draw_arc(landing,14,0,TAU,28,SUN,2.,true)
   if g.play!=3:
    var frac=clampf(g.air/g.duration,0.,1.)
    draw_arc(landing,18,-PI*.5,TAU*frac-PI*.5,32,MILK,2.5,true)
 block(0,0,1280,59,NIGHT)
 block(0,56,1280,3,g.INK[g.side])
 text("STREETBALL",24,37,23)
 text("03",189,37,23,SUN)
 for k in 2:
  var x=248+229*k
  if k==g.side:block(x-12,10,210,37,Color("234058"))
  text(g.TEAMS[k],x,37,18,g.INK[k])
  text(g.score[k],x+152,38,26)
 var stage=stage_name()
 text(stage,720,36,15,FADE)
 var dist=maxi(1,ceili(absf(g.goal-g.line)/Grid.Y-.0001))
 text(Grid.spot(g.players[g.held].position.x if g.returning else g.line,g.dir),1009,37,15,SUN)
 text("RETURN" if g.returning else ["1ST","2ND","3RD","4TH"][g.down-1]+" & "+(str(dist) if absf(g.goal)<Grid.GOAL-.0001 else "GOAL"),865,37,17)
 text(("AUTO" if g.auto else ("OFFENSE" if offense else "DEFENSE"))+("   ▶" if g.dir==1 else "   ◀"),1100,36,17,team)
 block(0,627,1280,93,NIGHT)
 block(0,627,6,93,team)
 text(p.profile.name.to_upper(),25,665,22,team)
 text(p.profile.ability,25,691,16)
 block(25,701,192,4,Color("37566b"))
 block(25,701,192*p.energy,4,team)
 if g.kick.active and not ending:
  draw_kick()
 elif presnap:
  if not g.auto and not offense and not g.recap.is_empty():
   var help=["Stay with your receiver","Protect the deep halves","Disrupt short routes","Extra rush, less help deep"][g.call]
   block(497,70,286,32,INK)
   mid(help,640,92,16,MILK,277)
  if g.recap.is_empty() and not g.auto:
   var tip="SPACE   Snap      1 – 4   Throw      WASD   Run" if offense else "SPACE   Start      TAB   Switch      F   Tackle"
   if offense and g.play==3:tip="SPACE   Snap      Follow gold with WASD"
   block(389,68,502,34,INK)
   mid(tip,640,91,16,MILK,492)
  var calls=g.PLAYS if offense else g.CALLS
  for k in 4:
   var x=279+k*172
   var hot=k==(g.play if offense else g.call)
   block(x,645,166,39,team if hot else Color("243d55"))
   mid(calls[k],x+83,671,17,NIGHT if hot else MILK,162)
  text("← →  Play   "+("M  Flip   " if offense else "")+"T  "+g.SPEED_NAMES[g.speed_index]+"  "+str(roundi(100*g.TEMPO[g.speed_index]))+"%     C  Cards     V  Auto     Z  Zoom     Esc  Help"+("     Tab  Teams" if g.recap.is_empty() else ""),280,708,15,FADE)
  if offense and not g.auto and g.drive<6:
   var yards=roundi(Grid.MID+17.-g.line*g.dir/Grid.Y)
   var in_range=Grid.BACK+7*Grid.Y-g.line*g.dir<=g.kick.max_range(g.kick.recommended(g))+.00001
   mid("P   Punt     K   FG  %d yd"%yards+("" if in_range else "  /  OUT"),1118,703,16,FADE if in_range else SUN,290)
  if g.drive>=6:mid("One snap for two",1118,703,16,FADE,290)
  mid("AUTO   /   V to join" if g.auto else "SPACE    SNAP",1118,666,21,SUN,293)
 elif g.state=="final":
  mid("FINAL SCORE",640,677,22,FADE)
 elif ending:
  text(g.result,292,667,23,SUN)
  var follow="Gain   %+.1f yards"%(g.gain/Grid.Y)
  if g.turnover:
   var next_drive=g.next_drive_index()
   follow=g.TEAMS[(next_drive+g.opener)%2]+"   /   Next possession"
   if next_drive>=4 and next_drive%2==0:
    follow="Final score" if g.score[0]!=g.score[1] else ("Overtime" if next_drive==4 else "Two-point round")
  elif g.contact:follow+="      /      "+g.contact.defender.profile.name
  text(follow,292,695,16,FADE)
  mid("NEXT PLAY" if g.auto else "SPACE    NEXT",1118,679,22,team,290)
 else:
  var options="Tab   Switch       F   Wrap       E   Dive" if not g.blocked.has(g.control) else "F   Shed block       Tab   Switch"
  if not offense and g.state=="air" and g.play!=3:options="Tab   Switch      F   Swat      E   Play the ball"
  if offense:options="1 – 4   Pass      B + number   Bullet      L + number   Lob" if g.held==g.qb and not g.committed and g.play!=3 and g.state!="air" else "Q   Spin       F   Stiff arm       E   Dive       Space   Hurdle"
  if g.auto:options="V   Take control       Z   Camera       Esc   Pause"
  elif g.state=="air" and offense:options="WASD   Adjust catch and run" if g.play!=3 else "WASD   Steer after the exchange"
  text(options,282,665,19)
  text(("Watching "+g.TEAMS[g.side]+"    /    "+g.PLAYS[g.play]+"    vs    "+g.CALLS[g.call]) if g.auto else "W A S D    Move         Shift    Sprint         Esc    Pause",282,696,16,FADE)
  if g.state=="live" and g.stalled>=7.:
   mid("ADVANCE    %.1f"%maxf(0.,11.-g.stalled),1110,675,20,SUN,308)
  elif g.pressure_level>.26 and g.state=="live" and g.held==g.qb and not g.committed:
   mid("PRESSURE" if offense else "CLOSING IN",1110,668,18,SUN,308)
   block(1020,682,180,6,Color("37566b"))
   block(1020,682,180*g.pressure_level,6,Color("ff845c"))
  elif g.ttl>0:mid(g.flash,1110,676,20,SUN,308)
 if g.kick.active and ending and g.state=="dead":
  block(445,80,390,49,NIGHT)
  mid(g.result,640,113,24,SUN,375)
 if g.show_card>=0 or g.paused or g.state=="final":
  block(0,0,1280,720,Color("091929dc"))
  if g.show_card>=0:
   var a=g.players[g.show_card].profile
   draw_texture_rect(cards[g.show_card],Rect2(185,37,448,646),false)
   block(185,37,448,45,NIGHT)
   text("STREETBALL",199,68,22,MILK)
   text("SUMMER 03    /    %02d OF 10"%(g.show_card+1),394,67,16,g.INK[g.show_card/5])
   text(a.nickname.to_upper(),689,157,37,g.INK[g.show_card/5])
   text(a.mood+"   /   "+a.primary,690,193,20)
   var j=0
   for key in ["Acceleration","Stamina","Balance","Ball Security","Tackling","Coverage"]:
    var y=261+43*j
    text(key,690,y,17,FADE)
    block(861,y-12,176,9,INK)
    block(861,y-12,a.ratings[key]*1.76,9,g.INK[g.show_card/5])
    text(roundi(a.ratings[key]),1056,y,17)
    j+=1
   text("KICKING    %d      Power   %d      Accuracy   %d"%[g.kick.overall(g.players[g.show_card]),a.ratings["Kick Power"],a.ratings["Kick Accuracy"]],690,523,18,SUN)
   text("←  →   Browse        C   Return",690,573,18,SUN)
  elif g.state=="final":
   mid(g.TEAMS[0 if g.score[0]>g.score[1] else 1]+" WINS",640,303,47,SUN,1000)
   mid("%d    –    %d"%g.score,640,390,64,MILK,640)
   for k in 2:
    mid("%d snaps   /   %d off yd   /   %d TD"%totals(k),410+460*k,452,21,g.INK[k],450)
   mid("R   Play again        H   Title",640,545,22,FADE,600)
  else:
   mid("MAPLE STREET     /     HOW TO PLAY",640,110,26,SUN,980)
   mid("Two drives each    /    Four downs for ten yards    /    Blue marks the snap, gold the target",640,162,18,MILK,1040)
   var columns=[
    ["OFFENSE","1 – 4    Pass before the blue line","WASD    Adjust the catch","M    Mirror before the snap","Q    Spin       F    Stiff arm","E    Dive       Space    Hurdle"],
    ["DEFENSE","Tab    Switch players","F    Wrap or shed a block","E    Dive or play the ball","F    Swat near the catch","F    Jump to block a kick"]]
   for k in 2:
    var cx=410+460*k
    block(cx-211,195,422,239,Color("162e42"))
    for j in 6:mid(columns[k][j],cx,230+36*j,19,SUN if j==0 else MILK,405)
   mid("WASD   Move      Shift   Sprint      T   Pace before snap      V   Auto      F7   Practice before snap",640,474,18,MILK,1000)
   mid("K   Field goal     P   Punt     ← →   Kicker     Space   Start, lock power, lock aim",640,514,18,MILK,990)
   mid("Picks are live.    C   Fair catch on a punt     /     B + number   Bullet     L + number   Lob",640,554,17,FADE,960)
   mid("ESC    Resume       H    Return to title",640,594,20,g.INK[g.user],840)
   mid("Z   "+("Close" if g.close_view else "Wide")+" camera      N   Sound "+("on" if g.sounds.sound_on else "off")+"      "+g.SPEED_NAMES[g.speed_index]+" pace",640,636,17,FADE,800)


func draw_kick():
 var k=g.kick
 var accuracy=k.phase=="aim"
 var specialist=k.kicker
 if k.phase=="ready":
  var cap=roundi(k.max_range(specialist)/Grid.Y)
  var comfort=roundi(k.reliable(specialist)/Grid.Y)
  var yd=roundi(k.distance/Grid.Y)
  var status="OUT OF RANGE" if k.needed()>1.00001 else ("CHALLENGING" if yd>comfort else "IN RANGE")
  block(35,84,347,228,INK)
  block(35,84,347,4,g.INK[g.side])
  var card=cards[specialist.num]
  var dims=card.get_size()
  draw_texture_rect_region(card,Rect2(48,102,95,137),Rect2(dims*Vector2(.022,.078),dims*Vector2(.47,.47)))
  text(specialist.profile.name,156,124,19,MILK)
  text(("PUNTING   %d"%specialist.stats.Punting) if k.is_punt else "KICKING   %d"%k.overall(specialist),156,152,17,SUN)
  text("Power %d    Accuracy %d"%[specialist.stats["Kick Power"],specialist.stats["Kick Accuracy"]],156,179,15,FADE)
  text(("Projected   %d yd"%yd) if k.is_punt else "%d yd reliable   /   %d max"%[comfort,cap],156,207,15,MILK)
  text("RECOMMENDED" if specialist==k.recommended(g) else "MANUAL",156,235,14,g.INK[g.side])
  text(("PUNT    /    %d yd"%yd) if k.is_punt else "%d YD    /    "%yd+status,50,266,19,SUN)
  text(("←  →    Change kicker" if not k.coach else "Special teams"),50,294,16,FADE)
 var label="SET POWER" if k.phase=="power" else ("CENTER AIM" if accuracy else ("PUNT" if k.is_punt else "FIELD GOAL"))
 text(label+"    "+str(roundi(k.distance/Grid.Y))+" YD",277,660,19,SUN)
 if k.phase=="flight":
  text(("Fair catch called" if g.fair_requested else "C    Fair catch") if k.is_punt and k.coach and not g.auto else ("Follow the punt" if k.is_punt else "Watch the uprights"),278,692,16,MILK)
  return
 if k.coach:
  text("F    Jump as the kicker swings" if not g.auto else "Computer kick",278,692,16,MILK)
  mid("SPACE    SNAP" if k.phase=="ready" else ("F    JUMP" if k.phase=="strike" else "GET READY"),1101,676,19,SUN,325)
  return
 if k.phase not in ["power","ready","aim"]:
  text("Kick in progress",278,692,16,MILK)
  return
 if k.phase=="ready" and k.needed()>1.00001:
  text("← →   Change kicker     /     K   Back      P   Punt",278,694,16,FADE)
  mid("OUT OF RANGE",1105,677,20,SUN,310)
  return
 var hint=("P   Cancel" if k.is_punt else "K   Cancel") if k.phase=="ready" else ("Center aim   /   Power adds drift" if accuracy else "Reach the green zone")
 text(hint,278,694,15,FADE)
 var x=556
 var width=414
 var band=clampf(k.needed(),0,1)
 var marker=k.power
 block(x-2,651,width+4,24,Color("344c65"))
 if accuracy:
  var half=clampf((.17 if k.is_punt else (k.WIDTH-k.RADIUS)/maxf(.01,2.*k.drift())),0.,.5)
  block(x+width*(.5-half),653,2*width*half,20,Color("299a87"))
  block(x+width*.5-1,649,2,28,MILK)
  marker=(k.aim+1.)*.5
 else:
  block(x+band*width,653,(1.-band)*width,20,Color("299a87"))
  block(x+band*width-1,649,2,28,MILK)
 block(x+width*marker-3,645,6,37,SUN)
 var msg="Power   %d%%"%roundi(k.power*100) if accuracy else ("Aim downfield" if k.is_punt else ("Out of range" if k.needed()>1. else "Minimum   %d%%"%ceili(100*k.needed())))
 mid(msg,x+207,704,15,FADE,410)
 mid("SPACE   "+("START" if k.phase=="ready" else ("KICK" if accuracy else "LOCK")),1122,677,20,MILK,286)

func stage_name():
 if g.state=="final":return "FINAL"
 return "DRIVE %d / 4"%(g.drive+1) if g.drive<4 else ("OVERTIME" if g.drive<6 else "2 PT   /   %d"%((g.drive-6)/2+1))

func totals(k):
 var snaps=0
 var yards=0.
 var td=0
 for row in g.recap:
  if row[5]==k:
   snaps+=1
   if row[6]:yards+=row[3]/Grid.Y
  if row[4]==k and (row[2].begins_with("TOUCHDOWN") or row[2].begins_with("RETURN TD")):td+=1
 return [snaps,roundi(yards),td]
