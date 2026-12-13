extends RefCounted
## Uses the same 1600 × 900 logical space, colors, type and hit boxes as the lane.

func draw(h, board) -> void:
	var c: Vector2 = h.bounds * .5
	h.draw_rect(Rect2(Vector2.ZERO,h.bounds),Color("03112bbb"))
	h.panel(Rect2(c-Vector2(470,382),Vector2(940,764)),h.PANEL,35,Color("6ab5ca"),2)
	match board.panel:
		"form": _form(h,board,c)
		"remove": _remove(h,board,c)
		_: _list(h,board,c)


func _form(h,b,c:Vector2) -> void:
	h.label("Post your score",c+Vector2(0,-303),65,h.SNOW,h.DISPLAY)
	h.label("%s    •    %d points" % [b.mode.capitalize(),b.game.card.total()],c+Vector2(0,-234),31,h.GOLD,h.heavy)
	h.label("First name or nickname   ·   Up to 12 letters",c+Vector2(0,-176),25,h.ICE)
	h.panel(Rect2(c+Vector2(-284,-144),Vector2(568,71)),h.INK,16,h.MINT,2)
	h.label(b.nickname+("▏" if b.nickname.length()<12 else ""),c+Vector2(0,-109),36,h.SNOW,h.heavy)
	var keyboard := ["QWERTYUIOP","ASDFGHJKL","ZXCVBNM"]
	for line in range(3):
		var keys: String = keyboard[line]
		var width := keys.length()*81 + (153 if line==2 else 0)
		var x := c.x - width*.5
		var y := c.y - 48 + line*78
		for i in range(keys.length()):
			h.pill("key_"+keys[i],Rect2(x+81*i,y,72,62),keys[i],false,26)
		if line==2:
			h.pill("erase",Rect2(x+81*keys.length(),y,144,62),"Delete",false,23)
	var note: String = "Everyone can see your name, score and mode."
	if b.message!="":
		note=b.message
	h.label(note,c+Vector2(0,216),23,h.ICE if b.message=="" else h.GOLD)
	if b.pending=="":
		h.pill("back",Rect2(c.x-326,c.y+267,284,68),"Cancel",false,25)
		h.pill("send",Rect2(c.x-14,c.y+267,340,68),"Post score",true,27)
	else:
		h.label("Posting…",c+Vector2(0,299),28,h.MINT,h.heavy)


func _remove(h,b,c:Vector2) -> void:
	h.label("Remove this score?",c+Vector2(0,-205),60,h.SNOW,h.DISPLAY)
	h.label(b.deleting.name,c+Vector2(0,-93),39,h.MINT,h.heavy)
	h.label("%s   •   %d points"%[b.deleting.mode.capitalize(),int(b.deleting.score)],c+Vector2(0,-35),30,h.GOLD,h.heavy)
	h.label("Your personal best stays on this device.",c+Vector2(0,41),24,h.ICE)
	if b.message!="":
		h.label(b.message,c+Vector2(0,98),22,h.GOLD)
	if b.pending=="":
		h.pill("back",Rect2(c.x-316,c.y+167,295,64),"Keep score",false,24)
		h.pill("confirm",Rect2(c.x+19,c.y+167,295,64),"Remove",true,24)
	else:
		h.label("Removing…",c+Vector2(0,185),28,h.MINT,h.heavy)


func _list(h,b,c:Vector2) -> void:
	var mine: bool = b.panel=="mine"
	h.label("Your scores" if mine else "World leaderboard",c+Vector2(0,-321),62,h.SNOW,h.DISPLAY)
	if mine:
		h.label("Scores you’ve shared from this device",c+Vector2(0,-231),25,h.MINT)
	else:
		h.panel(Rect2(c+Vector2(-397,-268),Vector2(794,63)),h.INK,15,h.EDGE)
		for i in range(3):
			var id: String = b.MODES[i]
			h.little("filter_"+id,Rect2(c.x-391+i*261,c.y-262,259,51),["All scores","Normal","Hard"][i],b.mode==id)
	var cols := [-349,-118,136,328] if not mine else [-298,-76,85,311]
	var fields := ["RANK","BOWLER","MODE","SCORE"] if not mine else ["BOWLER","MODE","SCORE",""]
	for i in range(4):
		h.label(fields[i],c+Vector2(cols[i],-174),18,h.ICE,h.heavy)
	for i in range(b.rows.size()):
		var row: Dictionary = b.rows[i]
		var y: float = c.y-127+i*53
		var active: bool = not mine and b.highlight==int(row.id)
		h.panel(Rect2(c.x-397,y-24,794,48),Color("174956") if active else (Color("18365a") if i%2==0 else h.INK),10,h.MINT if active else Color.TRANSPARENT,2)
		if not mine:
			var tint:Color=Color(b.game.locker.COLORS[int(row.rank)]) if 1<=row.rank and row.rank<=3 else h.ICE
			if row.rank<=3:
				h.sparkle(Vector2(c.x+cols[0]-28,y),9.,tint)
			h.label("#%d"%int(row.rank),Vector2(c.x+cols[0],y),24,tint,h.heavy)
		var field := 0 if mine else 1
		var weight: int = 24
		while weight>15 and h.heavy.get_string_size(row.name,HORIZONTAL_ALIGNMENT_LEFT,-1,weight).x>(241 if mine else 288):
			weight-=1
		h.label(row.name,Vector2(c.x+cols[field],y),weight,h.SNOW,h.heavy)
		h.label(row.mode.capitalize(),Vector2(c.x+cols[field+1],y),21,h.MINT if row.mode=="normal" else h.GOLD,h.heavy)
		h.label(str(int(row.score)) if row.id else "?",Vector2(c.x+cols[field+2],y),25,h.SNOW,h.heavy)
		if mine:
			h.pill("remove_"+str(i),Rect2(c.x+212,y-21,173,39),"Remove",false,19)
	if b.rows.is_empty():
		var note: String = "No scores shared on this device." if mine else "No scores yet. Be the first on the ice!"
		if b.pending!="":
			note = "Loading scores…"
		elif b.message!="":
			note = b.message
		h.label(note,c+Vector2(0,-4),25,h.ICE)
	if b.message!="" and not b.rows.is_empty():
		h.label(b.message,c+Vector2(0,190),21,h.MINT,h.heavy)
	elif b.pending=="" and not b.rows.is_empty():
		h.label("%d %s"%[b.count,"score" if b.count==1 else "scores"],c+Vector2(0,190),21,h.ICE)
	if b.pages>1:
		if b.page>0:
			h.little("previous",Rect2(c.x-310,c.y+209,191,47),"Previous")
		if b.page+1<b.pages:
			h.little("next",Rect2(c.x+119,c.y+209,191,47),"Next")
		h.label("%d / %d"%[b.page+1,b.pages],c+Vector2(0,232),21,h.ICE)
	if mine:
		h.pill("back",Rect2(c.x-190,c.y+273,380,62),"Back",true,24)
	else:
		h.pill("back",Rect2(c.x-395,c.y+273,236,62),"Back",true,24)
		h.pill("mine",Rect2(c.x-140,c.y+273,277,62),"Your scores",false,23)
		h.pill("refresh",Rect2(c.x+156,c.y+273,239,62),"Refresh",false,23)
