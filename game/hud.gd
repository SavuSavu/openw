extends Control
var g
var big=false
var fingers={}
var touch_active=false
var ink=Color("111c29ed")
var gold=Color("ffcd49")
var mint=Color("6feacc")
var white=Color("f7f5eb")
var font=ThemeDB.fallback_font
func _ready():
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	touch_active=DisplayServer.is_touchscreen_available()
func held(i): return fingers.values().has(i)
func keys():
	return [Vector2(79,size.y-84),Vector2(207,size.y-84),size-Vector2(209,84),size-Vector2(80,84),size-Vector2(82,210),Vector2(80,size.y-210),Vector2(size.x-86,174)]
func touch(e):
	touch_active=true
	fingers.erase(e.index)
	if e is InputEventScreenTouch and not e.pressed: return
	if big:
		if e is InputEventScreenTouch: big=false
		return
	for i in keys().size():
		if keys()[i].distance_to(e.position)<57:
			fingers[e.index]=i
			if i>4 and e is InputEventScreenTouch: g.action(KEY_E if i==5 else KEY_M)
			return
	if e is InputEventScreenDrag: g.orbit-=e.relative.x*.006

func label(p,s,n=18,c=Color.WHITE,align=HORIZONTAL_ALIGNMENT_LEFT,w=-1):
	draw_string(font,p,s,align,w,n,c)
func plate(r,c):
	var b=StyleBoxFlat.new()
	b.bg_color=c
	b.set_corner_radius_all(13)
	draw_style_box(b,r)
func projected(p):
	return Vector2(p.x,p.z)
func map_view():
	var width=minf(size.x,size.y)-96 if big else 196.
	var corner=(size-Vector2.ONE*width)/2 if big else Vector2(30,size.y-width-32-(229 if touch_active else 0))
	var mid=corner+Vector2.ONE*width*.5
	var scale_m=width/(1540 if big else 390)
	var origin=Vector2.ZERO if big else projected(g.pos)
	var maxv=width*.5-5
	plate(Rect2(corner-Vector2.ONE*3,Vector2.ONE*(width+6)),ink)
	for x in range(-7,8):
		var dx=(100*x-origin.x)*scale_m
		var dz=(100*x-origin.y)*scale_m
		var road=Color("526575")
		if abs(dx)<maxv: draw_line(mid+Vector2(dx,-maxv),mid+Vector2(dx,maxv),road,5)
		if abs(dz)<maxv: draw_line(mid+Vector2(-maxv,dz),mid+Vector2(maxv,dz),road,5)
	var at=mid+(projected(g.pos)-origin)*scale_m
	var dest=mid+(projected(g.goal())-origin)*scale_m
	var edge=mid+(dest-mid).clamp(Vector2.ONE*-maxv,Vector2.ONE*maxv)
	var via=Vector2(at.x,edge.y) if abs(g.pos.x-roundf(g.pos.x/100)*100)<12 else Vector2(edge.x,at.y)
	draw_polyline(PackedVector2Array([at,via,edge]),gold,3,true)
	draw_circle(edge,6,gold)
	if big:
		for i in g.PLACES.size():
			var p=mid+(projected(g.STOPS[i])-origin)*scale_m
			draw_circle(p,4,white)
			label(p+Vector2(7,-6),g.PLACES[i],14)
		label(corner+Vector2(10,25),"BUCUREȘTI   /   M  CLOSE",16,gold)
	if g.heat>0: draw_circle(mid+((projected(g.police.position)-origin)*scale_m).clamp(-Vector2.ONE*maxv,Vector2.ONE*maxv),5,Color.TOMATO)
	var dir=Vector2.UP.rotated(-g.yaw)
	draw_colored_polygon(PackedVector2Array([at+dir*11,at+dir.rotated(2.42)*10,at+dir.rotated(-2.42)*10]),mint)
func _draw():
	if big:
		draw_rect(Rect2(Vector2.ZERO,size),Color(0,0,0,.62))
		map_view()
		return
	plate(Rect2(28,26,358,82),ink)
	draw_rect(Rect2(42,41,4,49),gold)
	label(Vector2(60,55),("DELIVER   %ds"%int(g.timer) if g.loaded else "PICK UP")+"    /    %d m"%int(g.pos.distance_to(g.goal())),15,gold)
	label(Vector2(59,89),g.PLACES[g.stop_id()],24,white)
	plate(Rect2(size.x-216,26,188,82),ink)
	label(Vector2(size.x-198,58),"%d LEI"%g.cash,22,mint)
	label(Vector2(size.x-198,88),"PATROL   %ds"%ceili(g.heat) if g.heat>0 else "%02d  DELIVERIES"%g.done,15,Color.TOMATO if g.heat>0 else white)
	if g.display_time>0:
		plate(Rect2(size.x/2-205,34,410,47),ink)
		label(Vector2(size.x/2-200,64),g.notice,17,white,HORIZONTAL_ALIGNMENT_CENTER,400)
	var delta_goal=g.goal()-g.pos
	var bearing=atan2(delta_goal.x,-delta_goal.z)+g.yaw+g.orbit
	var d=Vector2.UP.rotated(bearing)
	var p=Vector2(size.x/2,125)
	draw_colored_polygon(PackedVector2Array([p+d*19,p+d.rotated(2.25)*15,p-d*4,p+d.rotated(-2.25)*15]),gold)
	map_view()
	var x=size.x-204 if not touch_active else size.x*.5-90
	plate(Rect2(x,size.y-109,176,77),ink)
	label(Vector2(x+16,size.y-56),"%03d"%int(abs(g.speed)*3.6),39,white)
	label(Vector2(x+105,size.y-57),"KM/H" if g.driving else "FOOT",15,gold)
	if touch_active:
		for i in keys().size():
			var k=keys()[i]
			draw_circle(k,50,Color("193043aa") if not held(i) else Color("348f8c"))
			label(k+Vector2(-49,7),["LEFT","RIGHT","REV","GO","BRAKE","EXIT" if g.driving else "ENTER","MAP"][i],19,white,HORIZONTAL_ALIGNMENT_CENTER,98)
	else:
		plate(Rect2(size.x*.5-355,size.y-68,710,38),ink)
		var hint="WASD  Move     SPACE  Brake / Run     E  Car     M  Map     R  Reset     C  Paint     Q  Quality"
		if g.remote: hint+="     N  Net"
		label(Vector2(size.x*.5-352,size.y-43),hint,15,white,HORIZONTAL_ALIGNMENT_CENTER,704)
