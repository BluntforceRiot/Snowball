extends RefCounted
## The phone layout draws into safe logical points. The ice and the poster
## still reach the glass edges. All hit tests use the inverse of this transform.
const Rink=preload("res://src/rink.gd")
var h
var g
var browser
var enabled:=false
var compact:=false
var upright:=false
var scale:=1.
var type_scale:=1.
var origin:=Vector2.ZERO
var extent:=Vector2.ZERO
var width:=0.
var height:=0.
var cx:=0.
var cy:=0.
var fullscreen:=false
var standalone:=false
var revision:=-1
var last_area:=Rect2()
var screen_size:=Vector2.ZERO
var last_check:=-1000
var locker_page:=0
var insets:=Vector4.ZERO
var lane_zone:=Rect2()
var menu_bg:=Color("091e3af5")
var surface:=Color("143453f5")
var dark:=Color("06182fed")
var line:=Color("73b7d899")


func setup(hud)->void:
	h=hud
	g=h.game
	enabled=OS.has_feature("web") or (g.qa and OS.get_environment("SNOWBALL_MOBILE_QA")=="1")
	if OS.has_feature("web"):
		browser=JavaScriptBridge.get_interface("snowballScreen")
	layout(true)


func layout(force:bool=false)->void:
	if not enabled:
		return
	var size:Vector2=h.size
	if size.x<1 or size.y<1:
		return
	var now:=Time.get_ticks_msec()
	if not force and size==screen_size and now-last_check<180:
		return
	last_check=now
	if browser:
		if not force and size==screen_size and int(browser.revision)==revision:
			return
		revision=int(browser.revision)
		insets=Vector4(browser.left,browser.top,browser.right,browser.bottom)
		fullscreen=browser.active
		standalone=browser.installed
	elif size==screen_size and not force:
		return
	screen_size=size
	var offset:=size*Vector2(insets.x,insets.y)
	var space:=size-offset-size*Vector2(insets.z,insets.w)
	var aspect:=space.aspect()
	var short_edge:=minf(browser.shortEdge,9999.) if browser else 380.
	compact=short_edge<615. or aspect<1.49 or insets!=Vector4.ZERO
	upright=aspect<1.17
	if compact:
		origin=offset
		scale=minf(space.x/380.,space.y/612.) if upright else minf(space.x/672.,space.y/350.)
	else:
		origin=Vector2.ZERO
		scale=1.
	# Keep a small number of font atlases while the URL bar changes size.
	type_scale=clampf(ceilf(h.get_canvas_transform().get_scale().x*scale),2.,4.)
	extent=space/scale
	width=extent.x
	height=extent.y
	cx=width*.5
	cy=height*.5
	last_area=Rect2(-1,-1,0,0)
	h.refresh()


func point(pixel:Vector2)->Vector2:
	return (pixel-origin)/scale


func sync_fullscreen()->void:
	if not browser:
		return
	var r:Rect2=h.buttons.get("full",Rect2())
	if r==last_area:
		return
	last_area=r
	var place:Vector2=(origin+r.position*scale)/screen_size*100.
	var span:Vector2=r.size*scale/screen_size*100.
	browser.place(place.x,place.y,span.x,span.y)


func begin()->void:
	h.draw_set_transform(origin,0,Vector2.ONE*scale)


func label(text:String,x:float,y:float,px:int,tint:Color,limit:float=0.,bold:bool=true)->void:
	var face:Font=h.heavy if bold else h.font
	if limit>0.:
		var length:=face.get_string_size(text,0,-1,px).x
		if length>limit:
			px=maxi(9,floori(px*limit/length))
	h.label(text,Vector2(x,y),px,tint,face)


func button(id:String,rect:Rect2,title:String,selected:bool=false,px:int=15,accent:bool=false)->void:
	var fill:Color=(h.MINT if accent else h.GOLD) if selected else surface
	var ink:Color=h.INK if selected else h.SNOW
	if id=="":
		fill=dark
		ink=h.ICE
	else:
		h.buttons[id]=rect
		if rect.has_point(h.mouse):
			fill=fill.lightened(.075)
	var radius:=mini(15,int(rect.size.y*.32))
	h.panel(Rect2(rect.position+Vector2(0,2),rect.size),Color("041122ab"),radius)
	h.panel(rect,fill,radius,h.SNOW if selected else line,1)
	var c:=rect.get_center()
	label(title,c.x,c.y,px,ink,rect.size.x-10.)


func split(ids:Array,names:Array,index:int,r:Rect2,px:int=15)->void:
	h.panel(r,dark,15,line,1)
	var w:float=(r.size.x-6.)/ids.size()
	for i in range(ids.size()):
		var box:=Rect2(r.position+Vector2(3.+w*i,3),Vector2(w,r.size.y-6))
		h.buttons[ids[i]]=Rect2(r.position+Vector2(w*i,0),Vector2(w+3 if i==ids.size()-1 else w,r.size.y))
		if index==i:
			h.panel(box,h.MINT,12)
		label(names[i],box.get_center().x,box.get_center().y,px,h.INK if i==index else h.SNOW,w-8)


func draw()->void:
	var page:String=g.screen
	var title:bool=page=="title" or (page in ["settings","credits","help","video","scores"] and g.return_to=="title")
	if not title:
		h._snow()
	begin()
	if title:
		_poster(page=="title")
	if page=="locker":
		_locker()
	elif page=="play":
		if g.phase=="entrance":
			button("skip",Rect2(width-106,height-57,96,46),"Skip")
		else:
			_lane()
	elif page!="title":
		h.draw_rect(Rect2(-origin/scale,screen_size/scale),Color("020c20a9"))
		if page=="scores":
			_scores()
		else:
			_sheet(page)
	if g.show_fps and page=="play":
		var y:=139. if upright else 76.
		h.panel(Rect2(10,y,72,24),dark,8)
		label("%d FPS"%Engine.get_frames_per_second(),46,y+12,12,h.MINT)
	h.draw_set_transform(Vector2.ZERO)


func fade(r:Rect2,a:Color,b:Color,vertical:bool)->void:
	var v:=PackedVector2Array([r.position,Vector2(r.end.x,r.position.y),r.end,Vector2(r.position.x,r.end.y)])
	h.draw_polygon(v,PackedColorArray([a,a,b,b] if vertical else [a,b,b,a]))


func _poster(controls:bool)->void:
	var canvas:=Rect2(-origin/scale,screen_size/scale)
	var texture:Vector2=h.POSTER.get_size()
	var logo:=Vector2.ZERO
	var px:=0
	var x:=0.
	var y:=0.
	var span:=0.
	var row:=0.
	var gap:=0.
	if upright:
		# Keep the main snowman, Santa and the ball together over the controls.
		row=clampf(height*.066,45.,54.)
		gap=clampf(height*.014,9.,15.)
		span=minf(width-38.,428.)
		x=cx-span*.5
		y=height-(4.*row+3.*gap+10.)-clampf(height*.067,36.,66.)
		logo=Vector2(cx,y-clampf(height*.085,50.,74.))
		px=int(minf(span*.235,96.))
		var start:=minf(46.,logo.y*.13)
		var art_h:=maxf(logo.y-start+24.,canvas.size.x/1.78)
		var art_w:=art_h*texture.aspect()
		var left:=clampf(cx-art_w*.704,canvas.end.x-art_w,canvas.position.x)
		h.draw_rect(canvas,Color("06162f"))
		h.draw_texture_rect(h.POSTER,Rect2(left,start,art_w,art_h),false)
		fade(Rect2(canvas.position.x,start,canvas.size.x,50.),Color("06162f"),Color("06162f00"),true)
		var top:=logo.y-116.
		fade(Rect2(canvas.position.x,top,canvas.size.x,139.),Color("06162f00"),Color("06162f"),true)
		h.draw_rect(Rect2(canvas.position.x,top+139.,canvas.size.x,canvas.end.y-top-139.),Color("06162f"))
		fade(Rect2(canvas.position.x,canvas.position.y,canvas.size.x,90.+origin.y/scale),Color("06162f9e"),Color("06162f00"),true)
	else:
		var factor:=maxf(canvas.size.x/texture.x,canvas.size.y/texture.y)
		var frame:=texture*factor
		var pos:=canvas.position+(canvas.size-frame)*.5
		pos.y=canvas.position.y
		h.draw_texture_rect(h.POSTER,Rect2(pos,frame),false)
		fade(Rect2(canvas.position,Vector2(canvas.size.x*.615,canvas.size.y)),Color("041932ed"),Color("00122b00"),false)
		row=clampf(height*.12,43.,53.)
		gap=clampf(height*.0195,7.,11.)
		span=clampf(width*.387,265.,351.)
		x=maxf(15.,width*.218-span*.5)
		y=cy-(4.*row+3.*gap+6.)*.5+minf(42.,height*.111)
		logo=Vector2(x+span*.5,y-54.)
		px=mini(81,int(span*.241))
	for i in range(92):
		var p:=Vector2(fposmod(i*73.82+sin(i+h.t*.52)*11.,canvas.size.x),fposmod(i*97.58+h.t*(5.+i%19),canvas.size.y))
		h.draw_circle(canvas.position+p,.47+(i%3)*.43,Color(1,1,1,.34+.18*cos(i+h.t)),true,-1,true)
	if not controls:
		return
	if upright:
		h.icon("mute",Vector2(36,36),"mute")
		label("K E W E E N A W    •    M I",cx,36,11,h.SNOW,191.)
	else:
		h.icon("mute",Vector2(width-93,35),"mute")
	h.icon("full",Vector2(width-35,35),"full")
	h.draw_set_transform(origin+logo*scale,-.061,Vector2.ONE*scale)
	h.label("Snowball",Vector2(0,6),px,Color("0d4a66"),h.DISPLAY,10,Color("04152c"))
	h.label("Snowball",Vector2(0,4),px,Color("45baca"),h.DISPLAY,4,Color("145081"))
	h.label("Snowball",Vector2.ZERO,px,h.SNOW,h.DISPLAY,1,Color.WHITE)
	begin()
	for signum in [-1.,1.]:
		h.sparkle(logo+Vector2(signum*px*1.98,-signum*9.),7.,h.GOLD)
	split(["standard","hard"],["Normal","Hard"],int(g.hard),Rect2(x,y,span,row),16)
	y+=row+gap
	button("play",Rect2(x,y,span,row+8),"Play",true,23)
	y+=row+gap+8
	var half:float=(span-gap)*.5
	button("locker",Rect2(x,y,half,row),"Locker")
	var star:int=g.locker.star()
	h.sparkle(Vector2(x+half*.185,y+row*.5),6.,Color(g.locker.COLORS[star]) if star else h.GOLD)
	button("leaderboard",Rect2(x+half+gap,y,half,row),"Leaderboard")
	y+=row+gap
	button("help",Rect2(x,y,half,row),"How to play")
	button("settings",Rect2(x+half+gap,y,half,row),"Settings")
	if g.best()>0:
		h.label("Personal best   "+str(g.best()),Vector2(x+span*.5,y+row+17),13,h.GOLD,h.heavy,3)
	elif upright:
		label("L A K E   S U P E R I O R",cx,y+row+24,10,h.ICE)


func _score()->void:
	var card=g.card
	var span:=minf(width-20. if upright else width-263.,568.)
	var x:float=cx-span*.5
	var y:=68. if upright else 8.
	var r:=Rect2(10,8,155 if upright else 113,52)
	h.panel(r,dark,14,line)
	label(("Hard" if g.hard else "Normal")+"  ·  Ball %d"%g.ball_number,r.get_center().x,23,13,h.MINT,r.size.x-6.)
	label("Frame %d / 10"%(g.frame+1),r.get_center().x,43,15,h.SNOW)
	var total_x:=215. if upright else x+span*.9
	if upright:
		total_x=165.+(width-284.)*.5
		h.panel(Rect2(171,8,width-294,52),dark,14,line)
	h.icon("mute",Vector2(width-94,34),"mute")
	h.icon("back",Vector2(width-36,34),"pause")
	h.panel(Rect2(x,y,span,53),dark,14,line)
	var cell:float=(span-(0 if upright else 56)-6.)/10.
	var points:PackedInt32Array=card.cumulative()
	for i in range(10):
		var at:float=x+3.+(i+.5)*cell
		var current:bool=i==g.frame
		if current:
			h.panel(Rect2(at-cell*.5,y+3,cell,47),h.MINT,10)
		elif i>0 and i-1!=g.frame:
			h.draw_line(Vector2(at-cell*.5,y+8),Vector2(at-cell*.5,y+45),h.EDGE,1.)
		var marks:String=card.marks(i).replace("   "," ")
		label(str(i+1),at,y+11,10,h.INK if current else h.ICE)
		label(marks,at,y+25,12,h.INK if current else h.GOLD,cell-2.)
		if points[i]>=0:
			label(str(points[i]),at,y+40,13,h.INK if current else h.SNOW)
		elif current:
			h.draw_circle(Vector2(at,y+40),2.,h.INK)
	if not upright:
		total_x=x+span-30.
	label("TOTAL",total_x,22,11,h.GOLD)
	label(str(card.total()),total_x,42,21,h.SNOW)


func _lane()->void:
	_score()
	var ready:bool=g.phase=="aim"
	var bar_y:=height-(133. if upright else 71.)
	var bar_w:=minf(width-20.,436.) if upright else minf(width-465.,372.)
	var mid:=cx if upright else minf(cx,width-276.-bar_w*.5)
	var cap_y:=bar_y-25.
	lane_zone=Rect2(0,128 if upright else 65,width,bar_y-(132 if upright else 70))
	if ready or g.phase=="swing":
		var x:=mid-bar_w*.5
		var meter_y:=bar_y+15.
		h.panel(Rect2(x,bar_y,bar_w,64),dark,16,line)
		var span:=bar_w*.43
		h.draw_line(Vector2(mid-span,meter_y),Vector2(mid+span,meter_y),Color("90b6cd"),2.,true)
		for i in range(-8,9):
			var at:=Vector2(mid+i*span*.125,meter_y)
			var tick:=Vector2(0,6. if i%4==0 else 3.)
			h.draw_line(at-tick,at+tick,h.SNOW if i==0 else h.ICE,2. if i==0 else 1.,true)
		var dot:=Vector2(mid+g.aim/Rink.MAX_AIM*span,meter_y)
		h.draw_circle(dot,8.,h.INK,true,-1,true)
		h.draw_circle(dot,6.5,h.GOLD,true,-1,true)
		if ready:
			h.panel(Rect2(x+5,bar_y+29,bar_w-10,30),h.GOLD,11)
			label("Roll",mid,bar_y+44,18,h.INK)
			h.buttons["roll"]=Rect2(x,bar_y,bar_w,64)
			var y:=height-(56. if upright else 57.)
			var left:=x if upright else 10.
			var hand_w:=94. if upright else 99.
			button("hand",Rect2(left,y,hand_w,46),"Left hand" if g.lefty else "Right hand",false,14)
			var box:=Rect2(left+hand_w+6,y,bar_w-hand_w-6,46) if upright else Rect2(width-267,y,257,46)
			split(["left","straight","right"],["Left hook","Straight","Right hook"],g.hook+1,box,13)
			var center:=Vector2(42. if g.lefty else width-42.,bar_y-69.) if upright else Vector2(150.,y+23.)
			var map:=Rect2(center-Vector2(31,25),Vector2(62,50))
			h.panel(map,dark,14,line)
			h.buttons["camera"]=map
			var n:=0
			for row in range(4):
				for j in range(row+1):
					var p:=center+Vector2((j-row*.5)*12.,15-row*10.)
					h.draw_circle(p,4.,h.SNOW if g.rink.active[n] else Color("365573"),true,-1,true)
					if g.rink.active[n]:
						h.draw_circle(p,2.,g.pins[n].tone,true,-1,true)
					n+=1
			if upright:
				lane_zone.size.y-=40.
		else:
			label("Locked in",mid,bar_y+42,16,h.GOLD)
	if g.phase=="result":
		h.label(g.outcome,Vector2(cx,height*.674),51,h.GOLD,h.DISPLAY,6)
	if g.rink.mishap!="" and g.phase in ["rolling","result"]:
		h.label(g.rink.mishap,Vector2(cx,145 if upright else 85),17,h.GOLD,h.heavy,3)
	if g.audio.caption!="" and g.audio.captions_on:
		var cap:String=g.audio.caption
		var w:=minf(width-24.,h.font.get_string_size(cap,0,-1,15).x+29.)
		if g.phase in ["rolling","result"]:
			cap_y=height-40.
		h.panel(Rect2(cx-w*.5,cap_y-16,w,32),dark,11)
		label(cap,cx,cap_y,15,h.SNOW,w-17,false)


func _sheet(page:String)->void:
	var w:=minf(width-24.,431. if upright else 535.)
	var tall:=upright
	var rows:Array
	var hh:float={"settings":481,"video":427,"help":493,"credits":432,"pause":388,"finished":472}[page] if tall else minf(385.,height-18.)
	var top:float=cy-hh*.5
	var x:=cx-w*.5+16.
	var inner:=w-32.
	var half:float=(inner-9)*.5
	var bottom:=top+hh-60.
	var title:String={"settings":"Settings","video":"Graphics","help":"How to play","credits":"Credits","pause":"Paused","finished":"New record!" if g.new_record else "Game over"}[page]
	h.panel(Rect2(cx-w*.5,top,w,hh),menu_bg,23,line,1)
	h.label(title,Vector2(cx,top+(39 if tall else 28)),43 if tall else 36,h.SNOW,h.DISPLAY)
	var header:=top+(81. if tall else 58.)
	var steps:=bottom-header
	if page=="pause":
		var items:=[["back","Resume"],["settings","Settings"],["full",_full_label()],["help","How to play"],["menu","End game"]]
		for i in range(items.size()):
			var stride:float=steps/4.
			button(items[i][0],Rect2(x,header+stride*i,inner,minf(49.,stride-6)),items[i][1],i==0,18 if i==0 else 16)
		return
	if page=="finished":
		var before:float=bottom-(63. if tall else 54.)
		var record:float=header+(41. if tall else 21.)
		label(str(g.card.total()),cx,record,66 if tall else 51,h.GOLD)
		label("%d strikes    •    %d spares    •    %s best %d"%[g.strikes,g.spares,"Hard" if g.hard else "Normal",g.best()],cx,record+(60 if tall else 41),15,h.MINT,inner)
		if g.locker.unlocked!="":
			label("Unlocked "+g.locker.unlocked+"!",cx,record+(105 if tall else 68),16,h.GOLD,inner)
		if not g.board.posted and not g.board.skipped:
			label("Submit your score to see where you rank?",cx,before-(36 if tall else 19),15,h.SNOW,inner)
			button("submit",Rect2(x,before,half,45),"Yes, enter name",true)
			button("decline",Rect2(x+half+9,before,half,45),"No thanks")
		else:
			button("leaderboard",Rect2(x,before,inner,45),"View leaderboard")
		button("play",Rect2(x,bottom,half,45),"Play again",g.board.posted or g.board.skipped)
		button("back",Rect2(x+half+9,bottom,half,45),"Main menu")
		return
	if page=="settings":
		var prefs:=[["mute","Sound",not g.audio.muted],["music","Music",g.audio.music_on],["voices","Voices",g.audio.voices_on],
			["captions","Captions",g.audio.captions_on],["family","Family voices",g.audio.family],["full",_full_label(),fullscreen]]
		var cols:=1 if tall else 2
		var tick:float=(steps-56.)/(6. if tall else 3.)
		var size:=inner if tall else half
		for i in range(6):
			var pref:Array=prefs[i]
			var r:=Rect2(x+(size+9.)*(i%cols),header+floorf(float(i)/cols)*tick,size,tick-5.)
			h.buttons[pref[0]]=r
			h.panel(r,surface,13,line)
			var c:=r.get_center()
			var text_x:float=r.position.x+(size-44.)*.5
			label(pref[1],text_x,c.y,16,h.SNOW,size-61.)
			if i==5:
				label("↗",r.end.x-31,c.y,19,h.MINT)
			else:
				h.panel(Rect2(r.end.x-56,c.y-13,45,26),h.MINT if pref[2] else Color("46607c"),12)
				h.draw_circle(Vector2(r.end.x-(24. if pref[2] else 43.),c.y),9.5,h.INK if pref[2] else h.SNOW,true,-1,true)
		button("video",Rect2(x,bottom-51,half,43),"Graphics")
		button("credits",Rect2(x+half+9,bottom-51,half,43),"Credits")
	elif page=="video":
		var stride:float=steps/4.15
		split(["smooth","fast","native"],["Smooth","Fast","Native"],g.quality,Rect2(x,header,inner,45))
		label(["Balanced lighting and detail","Lighter effects for slower devices","Full detail at screen resolution"][g.quality],cx,header+stride+9.,14,h.ICE,inner)
		label("Frame limit",x+half*.5,header+stride*2.+16.,16,h.SNOW)
		split(["fps60","fps120"],["60","120"],int(g.frame_cap==120),Rect2(x+half+9,header+stride*2.-7,half,46))
		label("FPS counter",x+half*.5,header+stride*3.+16.,16,h.SNOW)
		button("counter",Rect2(x+half+9,header+stride*3.-7,half,46),"On" if g.show_fps else "Off",g.show_fps,15,true)
	elif page=="help":
		rows=["Tap Roll or the ice to lock the gold marker.","Try the middle for a straight shot.","Each fresh rack changes the sweep speed.","Tap the hand to switch sides.","Choose a straight shot or a hook.","Tap the pin map for a closer look.","Hard hides the guide and adds variation."]
		for i in range(rows.size()):
			var at:float=header+(i+.41)*steps/rows.size()
			h.sparkle(Vector2(x+7,at),5.,h.GOLD)
			label(rows[i],cx+6,at,15,h.MINT if i==0 or i==6 else h.SNOW,inner-24.,false)
	elif page=="credits":
		var info:=[["Engine","Godot 4.8  ·  MIT"],["Fonts","Lobster and DM Sans  ·  SIL OFL"],["Voices","Piper  ·  LibriTTS-R  ·  CC BY 4.0"],
			["Art and sound","Procedural 3D, ImageGen and original music"],["Snowball "+ProjectSettings.get_setting("application/config/version"),"Licenses included"]]
		for i in range(info.size()):
			var at:float=header+(i+.42)*steps/info.size()
			label(info[i][0],cx,at-9.,13,h.MINT)
			label(info[i][1],cx,at+9.,14,h.SNOW,inner,false)
	button("back",Rect2(x,bottom,inner,45),"Back",page=="help")


func _full_label()->String:
	if fullscreen: return "Exit full screen"
	if standalone: return "App display"
	return "Full screen"


func _wardrobe()->Rect2:
	if upright:
		var w:=minf(width-20.,450.)
		var depth:=clampf(height*.447,328.,390.)
		return Rect2(cx-w*.5,height-depth-10.,w,depth)
	var w:=minf(width*.519,452.)
	var depth:=minf(height-14.,405.)
	return Rect2(width-w-10.,cy-depth*.5,w,depth)


func _preview()->Rect2:
	var panel:=_wardrobe()
	if upright:
		return Rect2(0,2,width,panel.position.y-53.)
	return Rect2(0,4,panel.position.x,height-62.)


func frame_bowler(s,cam,offset:float)->void:
	# Shift the projection toward the preview without tilting the character
	# or clipping its antlers when rotating a phone in the middle of a turn.
	var box:=_preview()
	var center:Vector2=(origin+box.get_center()*scale)/screen_size
	var aspect:=screen_size.aspect()
	var depth:=3.89
	var f:float=minf(box.size.y/2.51,box.size.x/2.19)*scale/screen_size.y
	var vertical:float=cam.near/(depth*f)
	var shift:=Vector2((.5-center.x)*aspect,center.y-.5)*vertical
	s.position.x=-offset
	s.ball.global_position=s.hand.global_position
	cam.set_frustum(vertical,shift,cam.near,cam.far)


func _locker()->void:
	var b=g.locker
	var box:=_wardrobe()
	var preview:=_preview()
	var mid:=box.get_center().x
	var x:=box.position.x+12.
	var w:=box.size.x-24.
	var y:=box.position.y
	var foot:=box.end.y-56.
	var turn:=preview.get_center().x
	if b.star()>0:
		var tint:=Color(b.COLORS[b.star()])
		var note:=Rect2(turn-144.,preview.end.y,169.,43)
		h.panel(note,dark,12,line)
		h.sparkle(note.position+Vector2(16,21),9.,tint)
		label(b.BALLS[b.star()]+" star",turn-50.,preview.end.y+21.,14,tint,137.)
		turn+=91.
	button("turn",Rect2(turn-57.,preview.end.y,114,43),"Turn around",false,14)
	h.panel(box,menu_bg,22,line,1)
	var who:String=b.current_entry.get("name","")
	if who.is_empty():
		h.label("Locker",Vector2(x+56,y+28),32,h.SNOW,h.DISPLAY)
		label("Best   %d / 300"%b.best(),box.end.x-94.,y+28,15,h.GOLD)
	else:
		var title:String=b.mode().capitalize()+"  ·  "+who
		if b.entries().size()>1:
			button("next_bowler",Rect2(x,y+7,w*.61,42),title+"   ›",false,14)
		else:
			label(title,x+w*.306,y+28,15,h.MINT,w*.59)
		var rank:="Refresh"
		if b.pending!="": rank="Checking…"
		elif b.failed: rank="Retry"
		elif b.rank()>0: rank="Rank #%d   ↻"%b.rank()
		button("recheck",Rect2(x+w*.63,y+7,w*.37,42),rank,false,14)
	split(["tab_0","tab_1","tab_2"],["Bowler","Suits","Balls"],locker_page,Rect2(x,y+56,w,44))
	var top:=y+107.
	var drop:float=(foot-33.-top)/3.
	var hint:="Best score   %d / 300"%b.best()
	match locker_page:
		0:
			for i in range(3):
				var text:String=b.BOWLERS[i]
				if not b.can_bowl(i): text+="   ·   251 pts"
				button("character_"+str(i),Rect2(x,top+drop*i,w,drop-4.),text,i==b.display_bowler,16,true)
			hint="Three bowlers unlocked" if b.can_bowl(2) else "Score 251 on Normal or Hard for Rudolph."
		1:
			var tier:int=b.tier(b.best())
			for i in range(6):
				var r:=Rect2(x+(i%2)*(w+6.)*.5,top+floorf(i*.5)*drop,(w-6)*.5,drop-4.)
				var on:bool=i==b.display_suit
				button("suit_"+str(i),r,"",on,14,true)
				var dot:=Vector2(r.position.x+16,r.get_center().y)
				h.draw_circle(dot,8.,Color(g.santa.PALETTES[i][1]),true,-1.,true)
				h.draw_arc(dot,8.,0.,TAU,20,Color(g.santa.PALETTES[i][4]),1.5,true)
				var text:String=b.SUITS[i]
				if i>tier: text+=" · "+str(b.LEVELS[i])
				label(text,r.get_center().x+11.,dot.y,14,h.INK if on else h.SNOW,r.size.x-35.)
			if tier+1<b.LEVELS.size():
				hint="Best %d    •    Next suit at %d"%[b.best(),b.LEVELS[tier+1]]
		2:
			for i in range(5):
				var r:=Rect2(x+i*(w+4.)/5.,top+drop*.26,(w-16.)/5.,drop*2.36)
				var live:bool=i==0 or b.rank()==i or (i==4 and b.ice())
				h.buttons["ball_"+str(i)]=r
				var selected:bool=b.display_ball==i
				h.panel(r,Color("114758") if selected else surface,12,h.MINT if selected else line,2 if selected else 1)
				var ball:=r.get_center()-Vector2(0,12)
				var tint:=Color(b.COLORS[i])
				for j in range(8):
					h.draw_circle(ball-Vector2(.7,.7)*j,17.-1.5*j,tint.darkened(.32).lerp(tint.lightened(.54),j/7.),true,-1.,true)
				h.sparkle(ball-Vector2(5,7),6.,Color.WHITE)
				label("Ice" if i==4 else b.BALLS[i],ball.x,ball.y+29.,13,h.SNOW,r.size.x-2.)
				if live: h.draw_circle(Vector2(ball.x,ball.y+44.),3.,h.MINT)
			hint="Jade is always available."
			if b.display_ball==4: hint="Hold two of the overall top three spots."
			elif b.display_ball: hint="Rank #%d in %s for %s."%[b.display_ball,b.mode().capitalize(),b.BALLS[b.display_ball]]
	var tab:=locker_page
	if not b.can_bowl(b.display_bowler):
		tab=0
		hint="Score 251 on Normal or Hard for Rudolph."
	elif b.display_suit>b.tier(b.best()):
		tab=1
		hint="Score %d for the %s suit."%[b.LEVELS[b.display_suit],b.SUITS[b.display_suit]]
	elif not b.can_wear() and tab!=2:
		tab=2
		hint="Pick an available ball to equip this look."
	label(hint,mid,foot-18.,14,h.ICE,w)
	button("back",Rect2(x,foot,w*.36,44),"Back")
	if b.can_wear():
		button("wear",Rect2(x+w*.36+8,foot,w*.64-8,44),"Equip & return",true)
	elif tab!=locker_page:
		button("choose_"+str(tab),Rect2(x+w*.36+8,foot,w*.64-8,44),["Choose bowler","Choose suit","Choose ball"][tab])
	else:
		button("",Rect2(x+w*.36+8,foot,w*.64-8,44),"Preview only")


func _scores()->void:
	var b=g.board
	var w:=minf(width-16.,444. if upright else 659.)
	var depth:=minf(height-15.,641. if upright else 457.)
	if b.panel=="remove":
		depth=274.
		w=minf(w,431.)
	var box:=Rect2(cx-w*.5,cy-depth*.5,w,depth)
	h.panel(box,menu_bg,22,line,1)
	var x:=box.position.x+11.
	var y:=box.position.y
	var span:=w-22.
	var foot:=box.end.y-57.
	if b.panel=="remove":
		h.label("Remove this score?",Vector2(cx,y+39),33,h.SNOW,h.DISPLAY)
		label(b.deleting.name,cx,y+86,23,h.MINT,span)
		label("%s   •   %d points"%[b.deleting.mode.capitalize(),int(b.deleting.score)],cx,y+120,18,h.GOLD)
		label("Your personal best stays on this device.",cx,y+160,14,h.ICE,span)
		label(b.message,cx,y+190,14,h.GOLD,span)
		if b.pending=="":
			button("back",Rect2(x,foot,span*.5-4,45),"Keep score",true)
			button("confirm",Rect2(cx+4,foot,span*.5-4,45),"Remove")
		else:
			label("Removing…",cx,foot+20,16,h.MINT)
	elif b.panel=="form":
		_form(b,x,y,span,foot)
	else:
		_standings(b,x,y,span,foot)


func _form(b,x:float,y:float,span:float,foot:float)->void:
	var pos:=cx if upright else x+span*.244
	h.label("Post your score",Vector2(pos,y+(43 if upright else 32)),39 if upright else 31,h.SNOW,h.DISPLAY)
	label("%s   •   %d points"%[b.mode.capitalize(),g.card.total()],cx if upright else x+span*.74,y+(96 if upright else 32),18,h.GOLD)
	label("First name or nickname   ·   12 letters max",cx,y+(143 if upright else 69),14,h.ICE,span)
	var y_field:=y+(166. if upright else 85.)
	h.panel(Rect2(x+6,y_field,span-12,52 if upright else 40),h.INK,13,h.MINT,1)
	label(b.nickname+("▏" if b.nickname.length()<12 else ""),cx,y_field+(26 if upright else 20),22,h.SNOW,span-18.)
	var keys_top:=y_field+(83. if upright else 46.)
	var row_h:=minf(67.,(foot-keys_top-(66. if upright else 28.))/3.)
	var cell:=span*.1
	for i in range(3):
		var keys:String=["QWERTYUIOP","ASDFGHJKL","ZXCVBNM"][i]
		var start:=x+([0.,.5,.5][i] as float)*cell
		var at:=keys_top+i*row_h
		for j in range(keys.length()):
			button("key_"+keys[j],Rect2(start+j*cell+1.5,at,cell-3.,row_h-5),keys[j],false,17)
		if i==2:
			button("erase",Rect2(start+cell*7.+1.5,at,2.*cell-3.,row_h-5),"Delete",false,14)
	var note:String=b.message if b.message!="" else "Your name, score and mode will be public."
	label(note,cx,foot-(40. if upright else 17.),14,h.GOLD if b.message!="" else h.ICE,span,false)
	if b.pending=="":
		button("back",Rect2(x,foot,span*.442,45),"Cancel")
		button("send",Rect2(x+span*.46,foot,span*.54,45),"Post score",true)
	else:
		label("Posting…",cx,foot+21,16,h.MINT)


func _standings(b,x:float,y:float,span:float,foot:float)->void:
	var mine:bool=b.panel=="mine"
	var pos:=cx if upright else x+span*.222
	var heading:="Your scores" if mine else "World leaderboard"
	h.label(heading,Vector2(pos,y+(34 if upright else 28)),34 if upright else 27,h.SNOW,h.DISPLAY)
	if mine:
		label("Posted from this device",cx if upright else x+span*.741,y+(84 if upright else 28),15,h.MINT)
	else:
		var filters:=Rect2(x,y+68,span,46) if upright else Rect2(x+span*.45,y+7,span*.55,42)
		split(["filter_all","filter_normal","filter_hard"],["All scores","Normal","Hard"],b.MODES.find(b.mode),filters,14)
	var cards:=mine and not upright
	var row_top:=y+(151 if upright else (58 if cards else 75))
	var row_end:=foot-(95 if upright else 29)
	var row_h:float=(row_end-row_top)/(3. if cards else 6.)
	var cols:=[.205,.523,.698,.885] if mine else [.093,.403,.715,.909]
	var heads:=["BOWLER","MODE","SCORE",""] if mine else ["RANK","BOWLER","MODE","SCORE"]
	for j in range(0 if cards else 4):
		label(heads[j],x+span*cols[j],row_top-(16 if upright else 12),11,h.ICE)
	for i in range(b.rows.size()):
		var entry:Dictionary=b.rows[i]
		if cards:
			var item:=Rect2(x+(i%2)*(span+8.)*.5,row_top+floorf(i*.5)*row_h,(span-8.)*.5,row_h-4.)
			var mid:=item.get_center().y
			var text_x:=item.position.x+(item.size.x-96.)*.5
			h.panel(item,surface,10)
			label(entry.name,text_x,mid-10,15,h.SNOW,item.size.x-110.)
			label("%s   •   %s"%[entry.mode.capitalize(),str(int(entry.score)) if entry.id else "?"],text_x,mid+10,13,h.MINT if entry.mode=="normal" else h.GOLD)
			button("remove_"+str(i),Rect2(item.end.x-96.,mid-22.,90.,44.),"Remove",false,13)
			continue
		var at:=row_top+row_h*(i+.5)
		var active:bool=not mine and int(entry.id)==b.highlight
		h.panel(Rect2(x,at-row_h*.5,span,row_h-2),Color("165065") if active else (surface if i%2==0 else dark),9)
		var col:=0 if mine else 1
		if not mine:
			var podium:bool=int(entry.rank) in [1,2,3]
			var tint:Color=Color(g.locker.COLORS[int(entry.rank)]) if podium else h.ICE
			label("#%d"%int(entry.rank),x+span*cols[0],at,15,tint,span*.17)
		label(entry.name,x+span*cols[col],at,15,h.SNOW,span*(.37 if mine else .416))
		label(entry.mode.capitalize(),x+span*cols[col+1],at,13,h.MINT if entry.mode=="normal" else h.GOLD,span*.19)
		label(str(int(entry.score)) if entry.id else "?",x+span*cols[col+2],at,16,h.SNOW,span*.144)
		if mine:
			button("remove_"+str(i),Rect2(x+span*.786,at-row_h*.5+1,span*.208-2,row_h-6),"Remove",false,13)
	var note:String=b.message
	if b.pending!="":
		note="Loading scores…"
	elif note.is_empty() and b.rows.is_empty():
		note="No scores shared here yet." if mine else "No scores yet. Be the first on the ice!"
	elif note.is_empty():
		note="%d %s"%[b.count,"score" if b.count==1 else "scores"]
	label(note,cx,(row_top+row_end)*.5 if b.rows.is_empty() else row_end+(18 if upright else 13),14,h.MINT if b.message!="" else h.ICE,span-4.,false)
	var paged:bool=b.pages>1
	if paged:
		var nav_y:=foot-52. if upright else foot
		var nav_cx:=cx if upright else x+span*.708
		if b.page>0:
			button("previous",Rect2(nav_cx-(125 if upright else 96),nav_y,89 if upright else 63,44),"Previous" if upright else "Prev",false,14)
		if b.page+1<b.pages:
			button("next",Rect2(nav_cx+34,nav_y,89 if upright else 63,44),"Next",false,14)
		label("%d / %d"%[b.page+1,b.pages],nav_cx,nav_y+22.,13,h.ICE,64.)
	if mine:
		button("back",Rect2(x,foot,span if upright or not paged else span*.46,45),"Back",true)
	else:
		var ww:=span*.338 if not upright and paged else span*.33
		button("back",Rect2(x,foot,span*.193 if not upright and paged else span*.27,45),"Back",true)
		button("mine",Rect2(x+(span*.204 if not upright and paged else span*.286),foot,ww,45),"Your scores")
		button("refresh",Rect2(x+span*(.878 if not upright and paged else .634),foot,span*(.122 if not upright and paged else .366),45),"Refresh",false,14)
