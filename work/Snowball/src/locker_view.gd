extends RefCounted
## The locker displays the live 3D rig used on the lane. All menu regions use the
## game's logical coordinate system, including on the touch build.

func draw(h,b)->void:
	var c:Vector2=h.bounds*.5
	var x:=c.x+38.
	var y:=c.y-408.
	var half:=x+352.
	var well:=Color("142f51")
	h.panel(Rect2(x,y,704,816),Color("071931f8"),34,Color("69b6cb"),2)
	h.label("Bowler’s locker",Vector2(half,y+60),59,h.SNOW,h.DISPLAY)
	h.sparkle(Vector2(half-230,y+60),14.,h.GOLD)
	h.sparkle(Vector2(half+230,y+60),14.,h.GOLD)
	var m:String=b.mode().capitalize()
	var who:String=b.current_entry.get("name","")
	var note:=m+"   •   "+(who if who!="" else "Local player")
	if b.entries().size()>1:
		h.pill("next_bowler",Rect2(x+42,y+107,362,49),note+"    ›",false,17 if who.length()>9 else 21)
	else:
		h.label(note,Vector2(x+214,y+131),18 if who.length()>9 else 23,h.MINT,h.heavy)
	h.label("Best   "+str(b.best())+" / 300",Vector2(x+541,y+131),23,h.GOLD,h.heavy)
	var top:int=b.tier(b.best())
	for i in range(b.SUITS.size()):
		var rect:=Rect2(x+39+(i%2)*318,y+177+floori(i*.5)*76,307,66)
		var selected:bool=i==b.display_suit
		var free:=i<=top
		h.buttons["suit_"+str(i)]=rect
		var center:=rect.get_center()
		h.panel(rect,Color("16495a") if selected else (well if free else h.INK),15,
			h.MINT if selected else (h.ICE if rect.has_point(h.mouse) else h.EDGE),2 if selected else 1)
		var swatch:Color=Color(b.game.santa.PALETTES[i][1])
		var dot:=center+Vector2(-122,0)
		h.draw_circle(dot,17.,swatch,true,-1.,true)
		h.draw_arc(dot,17.,0.,TAU,30,Color(b.game.santa.PALETTES[i][4]),2.5,true)
		h.sparkle(dot,9.,h.INK if i==5 else h.SNOW)
		h.label(b.SUITS[i],center+Vector2(-14,0),22,h.SNOW if free else h.ICE,h.heavy)
		if free:
			var tick:=center+Vector2(121,0)
			h.draw_polyline(PackedVector2Array([tick+Vector2(-9,0),tick+Vector2(-2,7),tick+Vector2(11,-8)]),h.MINT,3.,true)
		else:
			h.label(str(b.LEVELS[i]),center+Vector2(121,0),19,h.GOLD,h.heavy)
	var hint:="All six suits unlocked!"
	if not b.can_bowl(b.display_bowler):
		hint="Score 251 or more in either mode to unlock Rudolph."
	elif b.display_suit>top:
		hint="Score %d in either mode for %s."%[b.LEVELS[b.display_suit],b.SUITS[b.display_suit]]
	elif top==4 and not b.can_bowl(2):
		hint="One more point to unlock Rudolph the reindeer!"
	elif top+1<b.LEVELS.size():
		hint="Next suit    •    %s at %d points"%[b.SUITS[top+1],b.LEVELS[top+1]]
	h.label(hint,Vector2(half,y+428),22,h.ICE)
	h.draw_line(Vector2(x+44,y+456),Vector2(x+660,y+456),h.EDGE,1.)
	h.label("Bowling balls",Vector2(x+157,y+495),33,h.SNOW,h.DISPLAY)
	if who!="":
		var status:="Refresh ranks"
		if b.pending!="": status="Checking…"
		elif b.failed: status="Offline   •   Retry"
		elif b.rank()>0: status=m+"   #"+str(b.rank())+"   ↻"
		h.pill("recheck",Rect2(x+412,y+472,248,46),status,false,19)
	else:
		h.label("Preview any finish",Vector2(x+536,y+495),19,h.ICE)
	for i in range(b.BALLS.size()):
		var rect:=Rect2(x+39+i*126,y+533,120,100)
		var selected:bool=i==b.display_ball
		var free:bool=i==0 or b.rank()==i or (i==4 and b.ice())
		h.buttons["ball_"+str(i)]=rect
		h.panel(rect,Color("16495a") if selected else h.INK,15,h.MINT if selected else (h.ICE if rect.has_point(h.mouse) else h.EDGE),2 if selected else 1)
		var ball:=rect.get_center()-Vector2(0,14)
		var tint:=Color(b.COLORS[i])
		h.draw_circle(ball,25.,tint.darkened(.48),true,-1.,true)
		for j in range(9):
			h.draw_circle(ball-Vector2(.68,.73)*j,24.-1.9*j,tint.lerp(tint.lightened(.59),j/8.),true,-1.,true)
		h.sparkle(ball-Vector2(8,10),9.,Color.WHITE)
		if i==4:
			h.sparkle(ball+Vector2(19,-15),11.,h.MINT)
		if free:
			h.draw_circle(ball+Vector2(40,-17),4.,h.MINT)
		h.label("Ice" if i==4 else b.BALLS[i],rect.get_center()+Vector2(0,27),20,h.SNOW if free else h.ICE,h.heavy)
	var tip:="Jade is always yours."
	if b.display_ball==4:
		tip="Diamond ice   •   Two spots in the overall top three!" if b.ice() else "Hold two spots in the overall top three with one name."
	elif b.display_ball>0:
		tip="Hold #%d on the %s board to roll %s."%[b.display_ball,m,b.BALLS[b.display_ball]]
	elif who=="":
		tip="Post a top-three score to earn a medal ball."
	h.label(tip,Vector2(half,y+669),21,h.ICE)
	h.pill("back",Rect2(x+39,y+715,223,65),"Back",false,24)
	var apply:=Rect2(x+276,y+715,387,65)
	if b.can_wear():
		h.pill("wear",apply,"Equip & return",true,25)
	else:
		h.panel(apply,well,17,h.EDGE)
		h.label("Preview only",apply.get_center(),23,h.ICE,h.heavy)
	var focus:=Vector2(c.x-378,c.y)
	for i in range(b.BOWLERS.size()):
		var title:String=b.BOWLERS[i]
		if not b.can_bowl(i):
			title+="  ·  251"
		h.pill("character_"+str(i),Rect2(focus.x-328+221*i,focus.y-407,212,62),title,b.display_bowler==i,23)
	if b.star()>0:
		h.panel(Rect2(focus.x-322,focus.y+338,386,61),h.PANEL,17,h.EDGE)
		var color:=Color(b.COLORS[b.star()])
		h.sparkle(focus+Vector2(-288,368),13.,color)
		h.label(b.BALLS[b.star()]+" keepsake star",focus+Vector2(-114,368),21,color,h.heavy)
	h.pill("turn",Rect2(focus.x+(77 if b.star()>0 else -123),focus.y+338,246,61),"Turn around",false,23)
