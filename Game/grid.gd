extends RefCounted
const Y=.9144
const SIZES={60:30.,70:35.,80:40.,100:160./3.}
static func selected():
 for option in OS.get_cmdline_user_args():
  if option.begins_with("field="):
   var size=int(option.get_slice("=",1))
   if SIZES.has(size):return size
 return 70
static var LENGTH:int=selected()
static var MID:int=LENGTH/2
static var GOAL:float=MID*Y
static var BACK:float=GOAL+10.*Y
static var W:float=SIZES[LENGTH]*Y*.5
static var START:float=GOAL-15.*Y
static var LABELS:Array=labels()
static func labels():
 var a=[0]
 for i in range(10,MID,10):
  a.append(MID-i)
  a.append(i-MID)
 return a
static func spot(x,d):
 var n=clampi(roundi(MID+x*d/Y),0,LENGTH)
 return str(MID) if n==MID else ("OWN %d"%n if n<MID else "OPP %d"%(LENGTH-n))
static func target(x,d):
 return minf(GOAL,x*d+10.*Y)*d
