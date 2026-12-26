extends "keys.gd"
func run():
 var t=preload("res://tactics.gd").new()
 for direction in [-1,1]:
  var gap=Vector3.RIGHT*direction*4.
  var across=Vector3.BACK*3.
  var eta=t.intercept_time(gap,across,5.)
  check(absf((gap+across*eta).length()-5.*eta)<.001,"meet perpendicular runner")
  check(is_equal_approx(t.intercept_time(gap,-gap,4.),.5),"head-on closure")
  check(is_finite(t.intercept_time(gap,gap*2.,4.)),"unreachable runner")
 print("Failures ",errors)
 quit(errors)
