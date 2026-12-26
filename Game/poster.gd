extends Control
var g
var font=SystemFont.new()
var headline=SystemFont.new()
const CREAM=Color("fff3d9")
const MUTED=Color("aec1d2")
const BLACK=Color("0b1c30")
const AMBER=Color("ffbf47")

func _ready():
 mouse_filter=MOUSE_FILTER_IGNORE
 for f in [font,headline]:
  f.font_names=PackedStringArray(["Avenir Next","Helvetica Neue","Arial"])
  f.font_weight=900 if f==headline else 700
 headline.font_italic=true

func label(s,x,y,px,c=CREAM,w=-1,alignment=HORIZONTAL_ALIGNMENT_LEFT,f=null):
 draw_string(font if f==null else f,Vector2(x,y),s,alignment,w,px,c)
func box(x,y,w,h,c):
 draw_rect(Rect2(x,y,w,h),c)
func slash(x,y,w,h,l,c):
 draw_colored_polygon(PackedVector2Array([Vector2(x,y),Vector2(x+w,y),Vector2(x+w-l,y+h),Vector2(x-l,y+h)]),c)
func wordmark(s,x,y,max_width,px,c):
 var size=px
 while size>16 and headline.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>max_width:size-=1
 label(s,x,y,size,c,-1,HORIZONTAL_ALIGNMENT_LEFT,headline)
func _draw():
 var ink=g.INK[g.user]
 var current=g.players[g.user*5+g.slot].profile
 slash(-8,0,628,720,100,Color("0b1c30fa"))
 slash(620,0,6,720,100,ink)
 slash(631,0,2,720,100,Color(CREAM,.8))
 for i in 3:slash(50+14*i,39,9,15,6,ink)
 label("SUMMER   2003     /     FIVE  ON  FIVE",102,53,16,ink)
 wordmark("STREETBALL",43,148,502,91,Color("236070"))
 wordmark("STREETBALL",41,143,502,91,CREAM)
 label("PICK YOUR SIDE",46,198,16,MUTED)
 label("←   →",455,198,19,CREAM)
 for i in 2:
  var x=50+i*230
  slash(x,217,221,52,9,g.INK[i] if i==g.user else Color("223a51"))
  label(["MAPLE STREET","SCHOOLYARD"][i],x-4,251,21,BLACK if i==g.user else MUTED,220,HORIZONTAL_ALIGNMENT_CENTER,headline)
 label("OPEN ON "+("OFFENSE" if g.user==0 else "DEFENSE"),46,299,15,ink)
 label("KICKING   %d"%g.kick.overall(g.players[g.slot+5*g.user]),315,299,15,ink,170,HORIZONTAL_ALIGNMENT_RIGHT)
 label("ROSTER    ↑  ↓",46,358,16,MUTED)
 label("C    "+("FULL BODY" if g.portrait else "CLOSE UP"),290,358,16,MUTED,197,HORIZONTAL_ALIGNMENT_RIGHT)
 for i in 5:
  var row=g.players[g.user*5+i].profile
  var y=400+i*42
  var selected=i==g.slot
  if selected:
   box(44,y-27,445,39,Color(ink,.13))
   box(44,y-27,4,39,ink)
  label(row.name,59,y,20,ink if selected else CREAM)
  label(row.primary,263,y,17,CREAM if selected else MUTED,210,HORIZONTAL_ALIGNMENT_RIGHT)
 slash(54,608,234,62,12,AMBER)
 label("SPACE    PLAY",48,648,23,BLACK,234,HORIZONTAL_ALIGNMENT_CENTER,headline)
 label("P    Practice",313,648,21,CREAM)
 slash(704,545,463,87,15,BLACK)
 slash(704,545,7,87,15,ink)
 wordmark(current.nickname.to_upper(),729,588,387,39,ink)
 label(current.name+"    /    "+current.ability,727,615,18,CREAM)
 var tips=["Build speed on a straight sprint.","Reach high for contested passes.","Plant your feet for a faster pass.","Build speed to power through first contact.","Shade a repeated target.","Jump the first cut in coverage.","Hold a block for longer.","Delay the rush with a change of pace.","Spin through contact at speed.","Release quickly after the snap."]
 label(tips[g.slot+5*g.user],719,660,17,CREAM)
 box(532,679,748,41,BLACK)
 label("T   "+g.SPEED_NAMES[g.speed_index]+" pace",562,706,16,CREAM)
 label("Z   "+("Close" if g.close_view else "Wide")+" camera",764,706,16,CREAM)
 label("N   Sound "+("on" if g.sounds.sound_on else "off"),966,706,16,CREAM)
 label("V.  8.4",1173,706,15,ink)
