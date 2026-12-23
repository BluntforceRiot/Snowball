extends Control
## Drawn at the window's native resolution. Each button registers its on-screen
## rectangle while drawing so hover, clicks, and scaling share one coordinate space.
const Rink=preload("res://src/rink.gd")
const DISPLAY=preload("res://assets/type/Lobster.ttf")
const BODY=preload("res://assets/type/DMSans.ttf")
const POSTER=preload("res://assets/poster.png")
const INK=Color("0b1b35")
const PANEL=Color("0d2244f4")
const SNOW=Color("fff8ea")
const ICE=Color("bddeff")
const GOLD=Color("ffce68")
const MINT=Color("73efd7")
const EDGE=Color("86bce760")
const HOT=Color("f7534c")
const TRANSLUCENT=Color("081831d9")
const FLAKE=preload("res://assets/crystal.svg")
const DUST=preload("res://assets/crust.svg")
var swirl:MultiMesh
var specks:MultiMesh
var game:Node
var font:=FontVariation.new()
var heavy:=FontVariation.new()
var buttons:Dictionary={}
var mouse:=Vector2.ZERO
var t:=0.
var bounds:=Vector2(1600,900)
var cache:Dictionary={}
var mobile:=preload("res://src/mobile_view.gd").new()


func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	mobile.setup(self)
	swirl=_cloud(19)
	specks=_cloud(148)
	for f in [font,heavy]:
		f.base_font=BODY
		f.variation_opentype={TextServerManager.get_primary_interface().name_to_tag("wght"):660 if f==font else 900}
	refresh()


func animate(delta:float)->void:
	t+=delta
	mobile.layout()
	mouse=mobile.point(get_local_mouse_position())
	var point:=hit(mouse)!=""
	Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if point else Input.CURSOR_ARROW)
	queue_redraw()


func refresh()->void:
	buttons.clear()
	queue_redraw()


func hit(at:Vector2)->String:
	for id in buttons:
		if buttons[id].has_point(at):
			return id
	return ""


func over_lane(point:Vector2)->bool:
	if mobile.compact:
		return mobile.lane_zone.has_point(point) and hit(point)==""
	return point.y>137 and point.y<bounds.y-135 and hit(point)==""


func panel(r:Rect2,fill:Color,radius:int=18,stroke:=Color.TRANSPARENT,line:int=1)->void:
	var key:=[fill,radius,stroke,line]
	if not cache.has(key):
		var skin:=StyleBoxFlat.new()
		skin.bg_color=fill
		skin.set_corner_radius_all(radius)
		skin.border_color=stroke
		skin.set_border_width_all(line if stroke.a>.01 else 0)
		skin.corner_detail=12
		cache[key]=skin
	draw_style_box(cache[key],r)


func label(value:String,c:Vector2,px:int,tint:=SNOW,face:Font=null,outline:=0,edge:=INK)->void:
	if face==null:
		face=font
	var dims:=face.get_string_size(value,HORIZONTAL_ALIGNMENT_LEFT,-1,px)
	var baseline:=c+Vector2(-dims.x*.5,(face.get_ascent(px)-face.get_descent(px))*.5)
	baseline=baseline.round()
	# In portrait, Godot normally rasterizes fonts at the 1600-wide canvas
	# scale before our safe-area transform enlarges them. Sample the final size.
	var density:=mobile.type_scale if mobile.compact else 0.
	if outline>0:
		draw_string_outline(face,baseline,value,HORIZONTAL_ALIGNMENT_LEFT,-1,px,outline,edge,
			TextServer.JUSTIFICATION_WORD_BOUND|TextServer.JUSTIFICATION_KASHIDA,TextServer.DIRECTION_AUTO,TextServer.ORIENTATION_HORIZONTAL,density)
	draw_string(face,baseline,value,HORIZONTAL_ALIGNMENT_LEFT,-1,px,tint,
		TextServer.JUSTIFICATION_WORD_BOUND|TextServer.JUSTIFICATION_KASHIDA,TextServer.DIRECTION_AUTO,TextServer.ORIENTATION_HORIZONTAL,density)


func sparkle(c:Vector2,r:float,tint:Color)->void:
	var vertices:=PackedVector2Array()
	for i in range(8):
		vertices.append(c+Vector2.from_angle(i*PI/4.)*r*(1. if i%2==0 else .236))
	draw_colored_polygon(vertices,tint)


func pill(id:String,r:Rect2,caption:String,selected:bool=false,px:int=23)->void:
	buttons[id]=r
	var hover:=r.has_point(mouse)
	var fill:=GOLD if selected else PANEL
	if hover:
		fill=fill.lightened(.14 if selected else .17)
	var base:=Color("bd642b") if selected else Color("06142b")
	panel(Rect2(r.position+Vector2(0,4),r.size),base,17)
	panel(r,fill,17,Color("fff2bf") if selected else (MINT if hover else EDGE),2)
	label(caption,r.get_center(),px,INK if selected else SNOW,heavy)


func little(id:String,r:Rect2,caption:String,active:bool=false)->void:
	buttons[id]=r
	var hover:=r.has_point(mouse)
	if active or hover:
		panel(r,MINT if active else Color("335578"),11)
	label(caption,r.get_center(),20,INK if active else SNOW,heavy)


func icon(id:String,c:Vector2,kind:String)->void:
	var r:=Rect2(c-Vector2.ONE*26,Vector2.ONE*52)
	buttons[id]=r
	var hover:=r.has_point(mouse)
	var color:=MINT if hover else SNOW
	panel(r,Color("22476e") if hover else TRANSLUCENT,18,EDGE,2)
	match kind:
		"pause":
			for side in [-1,1]:
				panel(Rect2(c+Vector2(side*5-2.5,-9),Vector2(5,18)),color,2)
		"full":
			for x in [-1,1]:
				for y in [-1,1]:
					var corner:=c+Vector2(10*x,9*y)
					draw_line(corner,corner-Vector2(6*x,0),color,2.7,true)
					draw_line(corner,corner-Vector2(0,6*y),color,2.7,true)
		"mute":
			draw_colored_polygon(PackedVector2Array([c+Vector2(-11,-4),c+Vector2(-6,-4),c+Vector2(0,-10),
				c+Vector2(0,10),c+Vector2(-6,4),c+Vector2(-11,4)]),color)
			if game.audio.muted:
				draw_line(c+Vector2(5,-4),c+Vector2(12,4),HOT,3.,true)
				draw_line(c+Vector2(5,4),c+Vector2(12,-4),HOT,3.,true)
			else:
				for radius in [7.,12.]:
					draw_arc(c,radius,-.825,.825,12,color,2.3,true)


func _draw()->void:
	if game==null or not is_node_ready():
		return
	bounds=size
	mobile.layout()
	buttons.clear()
	if mobile.compact:
		mobile.draw()
	else:
		_desktop()
	mobile.sync_fullscreen()


func _desktop()->void:
	var screen:String=game.screen
	if screen=="locker":
		_snow()
		game.locker.view.draw(self,game.locker)
		return
	if screen=="title" or (screen in ["help","settings","credits","video","scores"] and game.return_to=="title"):
		_title(screen=="title")
	else:
		_snow()
		if game.phase=="entrance":
			if screen=="play":
				pill("skip",Rect2(bounds.x-172,bounds.y-87,137,55),"Skip",false,22)
		else:
			_score()
			if screen=="play":
				_lane()
	if screen=="scores":
		game.board.view.draw(self,game.board)
	if screen in ["settings","pause","finished","help","credits","video"]:
		_sheet(screen)
	if game.show_fps:
		panel(Rect2(33,127,126,37),TRANSLUCENT,11,EDGE,1)
		label("%d FPS"%Engine.get_frames_per_second(),Vector2(96,146),18,MINT,heavy)


func _title(controls:bool)->void:
	var factor:=maxf(bounds.x/POSTER.get_width(),bounds.y/POSTER.get_height())
	var frame:=Vector2(POSTER.get_size())*factor
	draw_texture_rect(POSTER,Rect2((bounds-frame)*.5,frame),false)
	# The shade fades before the character art so the title stays legible in tall windows.
	var quad:=PackedVector2Array([Vector2.ZERO,Vector2(bounds.x*.53,0),Vector2(bounds.x*.53,bounds.y),Vector2(0,bounds.y)])
	var shade:=Color("00112caf")
	draw_polygon(quad,PackedColorArray([shade,Color.TRANSPARENT,Color.TRANSPARENT,shade]))
	for i in range(84):
		var f:=i*41.83
		var p:=Vector2(fposmod(f*1.86+sin(i+t*.64)*14.,bounds.x),fposmod(f*6.321+t*(8.+i%20),bounds.y))
		draw_circle(p,1.05+.62*(i%3),Color(1,1,1,.22+.16*cos(i+t)),true,-1.,true)
	if not controls:
		return
	var c:=Vector2(bounds.x*.218,bounds.y*.49)
	var location:=c+Vector2(-3,-224)
	var tag:="K E W E E N A W     •     M I C H I G A N"
	label(tag,location,17,MINT,heavy,3)
	for dir in [-1,1]:
		sparkle(location+Vector2(190*dir,0),8.,GOLD)
	draw_set_transform(c+Vector2(-6,-128),-.068)
	var px:=int(minf(162.,bounds.x*.364/DISPLAY.get_string_size("Snowball",0,-1,100).x*100.))
	label("Snowball",Vector2(1,11),px,Color("08324a"),DISPLAY,18,Color("06132c"))
	label("Snowball",Vector2(0,7),px,Color("1a89a1"),DISPLAY,9,Color("135981"))
	label("Snowball",Vector2.ZERO,px,SNOW,DISPLAY,3,Color.WHITE)
	draw_set_transform(Vector2.ZERO)
	var x:=c.x-196
	var y:=c.y-8
	panel(Rect2(x,y,392,60),TRANSLUCENT,18,EDGE,2)
	var selection:=Rect2(x+5+(191 if game.hard else 0),y+5,191,50)
	panel(selection,MINT,13)
	buttons["standard"]=Rect2(x,y,196,60)
	buttons["hard"]=Rect2(x+196,y,196,60)
	label("Normal",Vector2(x+98,y+30),22,ICE if game.hard else INK,heavy)
	label("Hard",Vector2(x+294,y+30),22,INK if game.hard else ICE,heavy)
	pill("play",Rect2(x,y+78,392,77),"Play",true,36)
	pill("help",Rect2(x,y+179,189,55),"How to play",false,21)
	pill("settings",Rect2(x+203,y+179,189,55),"Settings",false,21)
	pill("leaderboard",Rect2(x,y+251,217,56),"Leaderboard",false,22)
	pill("locker",Rect2(x+229,y+251,163,56),"Locker",false,23)
	var star:int=game.locker.star()
	sparkle(Vector2(x+252,y+279),10.,Color(game.locker.COLORS[star]) if star>0 else GOLD)
	if game.best()>0:
		label("Personal best   %d"%game.best(),Vector2(c.x,y+344),23,GOLD,heavy,6)
	if OS.has_feature("web"):
		icon("mute",Vector2(bounds.x-127,53),"mute")
		icon("full",Vector2(bounds.x-60,53),"full")
		return
	var b:=Rect2(40,bounds.y-78,103,49)
	buttons["quit"]=b
	label("Quit",b.get_center(),22,MINT if b.has_point(mouse) else SNOW,heavy,5)
	icon("mute",Vector2(bounds.x-127,53),"mute")
	icon("full",Vector2(bounds.x-60,53),"full")


func _score()->void:
	var card=game.card
	var base:=Vector2(bounds.x*.5-454,24)
	panel(Rect2(base,Vector2(908,96)),TRANSLUCENT,20,EDGE,2)
	var totals:PackedInt32Array=card.cumulative()
	for i in range(10):
		var x:=base.x+46+i*78
		var active:bool=i==game.frame
		if active:
			panel(Rect2(x-36,base.y+6,72,84),MINT,13)
		elif i>0 and i-1!=game.frame:
			draw_line(Vector2(x-39,base.y+14),Vector2(x-39,base.y+82),EDGE,1.5)
		label(str(i+1),Vector2(x,base.y+21),17,INK if active else ICE,heavy)
		label(card.marks(i),Vector2(x,base.y+45),16,INK if active else GOLD,heavy)
		if totals[i]>=0:
			label(str(totals[i]),Vector2(x,base.y+70),23,INK if active else SNOW,heavy)
		elif active:
			draw_circle(Vector2(x,base.y+71),3.3,INK,true,-1.,true)
	var total_x:=base.x+845
	label("TOTAL",Vector2(total_x,base.y+26),16,GOLD,heavy)
	label(str(card.total()),Vector2(total_x,base.y+61),38,SNOW,heavy)
	var badge:=Rect2(32,30,202,80)
	panel(badge,TRANSLUCENT,18,EDGE,2)
	label(("HARD" if game.hard else "NORMAL")+"   /   "+("L" if game.lefty else "R")+"H",Vector2(133,53),16,MINT,heavy)
	label("Frame %d   ·   Ball %d"%[game.frame+1,game.ball_number],Vector2(133,83),20,SNOW,heavy)
	if game.screen=="play":
		icon("mute",Vector2(bounds.x-134,65),"mute")
		icon("back",Vector2(bounds.x-66,65),"pause")


func _lane()->void:
	var cx:=bounds.x*.5
	var foot:=bounds.y-86.
	var ready:bool=game.phase=="aim"
	if ready or game.phase=="swing":
		# Timing gauge. The indicator shows the arm's direction even on Hard.
		panel(Rect2(cx-252,foot-54,504,112),TRANSLUCENT,24,EDGE,2)
		draw_line(Vector2(cx-206,foot-18),Vector2(cx+206,foot-18),Color("6387aa"),3.,true)
		for i in range(-8,9):
			var x:=cx+i*25.75
			var h:=9. if i%4==0 else 5.
			draw_line(Vector2(x,foot-18-h),Vector2(x,foot-18+h),SNOW if i==0 else ICE,2.3,true)
		var pointer:=Vector2(cx+game.aim/Rink.MAX_AIM*206,foot-18)
		draw_circle(pointer,12.,Color("233456"),true,-1,true)
		draw_circle(pointer,9.2,GOLD,true,-1,true)
		if ready:
			var roll:=Rect2(cx-152,foot+2,304,52)
			buttons["roll"]=roll
			panel(Rect2(cx-99,foot+10,87,33),GOLD if roll.has_point(mouse) else SNOW,8)
			label("TAP" if OS.has_feature("web") else "SPACE",Vector2(cx-55,foot+26),16,INK,heavy)
			label("Roll",Vector2(cx+44,foot+25),25,SNOW,heavy)
			panel(Rect2(33,foot-20,206,73),TRANSLUCENT,20,EDGE,2)
			little("hand",Rect2(42,foot-10,188,52),"Left hand" if game.lefty else "Right hand")
			var right:=bounds.x-453.
			panel(Rect2(right,foot-20,420,73),TRANSLUCENT,20,EDGE,2)
			for i in range(3):
				little(["left","straight","right"][i],Rect2(right+9+134*i,foot-10,134,52),
					["Left hook","Straight","Right hook"][i],game.hook==i-1)
			_map()
		else:
			label("Locked in",Vector2(cx,foot+21),22,GOLD,heavy)
	if game.phase=="result":
		var spring:=1.+.11*sin(game.age*12.)*exp(-game.age*6.)
		draw_set_transform(Vector2(cx,bounds.y*.685),-.054,Vector2.ONE*spring)
		label(game.outcome,Vector2(0,7),90,Color("9e4827"),DISPLAY,12)
		label(game.outcome,Vector2.ZERO,90,GOLD,DISPLAY,6)
		draw_set_transform(Vector2.ZERO)
	if game.rink.mishap!="" and game.phase in ["rolling","result"]:
		label(game.rink.mishap,Vector2(cx,166),30,GOLD,heavy,7)
	if game.audio.caption!="" and game.audio.captions_on:
		var y:=bounds.y-191 if ready else bounds.y-84
		var line:String=game.audio.caption
		var w:=font.get_string_size(line,0,-1,25).x+52
		panel(Rect2(cx-w*.5,y-25,w,51),Color("071635eb"),18)
		label(line,Vector2(cx,y),25,SNOW)


func _map()->void:
	var c:=Vector2(bounds.x-102,bounds.y-191)
	var r:=Rect2(c-Vector2(69,63),Vector2(138,124))
	panel(r,TRANSLUCENT,22,EDGE,2)
	buttons["camera"]=r
	var n:=0
	for row in range(4):
		for j in range(row+1):
			var p:=c+Vector2((j-row*.5)*24.,28-row*22)
			var up:bool=game.rink.active[n]
			draw_circle(p,8.1,SNOW if up else Color("3a5273"),true,-1,true)
			if up:
				draw_circle(p+Vector2(0,2),4.,game.pins[n].tone,true,-1,true)
			n+=1


func _sheet(page:String)->void:
	draw_rect(Rect2(Vector2.ZERO,bounds),Color("041126ab"))
	var c:=bounds*.5
	var x:=c.x-247
	var y:=c.y
	var titles:={"video":"Graphics","help":"How to play","settings":"Settings","pause":"Paused","finished":"Game over","credits":"Credits"}
	panel(Rect2(c-Vector2(337,335),Vector2(674,670)),PANEL,35,Color("6ab5ca"),2)
	if page=="finished" and game.new_record:
		titles.finished="New record!"
	label(titles[page],c-Vector2(0,245),73,SNOW,DISPLAY)
	var back:="Back"
	if page=="help":
		var steps=[
			["Space  /  Click","Time the sweep and roll"],
			["Marker","Speed changes with each fresh rack"],
			["Release","Press once to lock the shot and roll"],
			["H","Switch throwing hand"],
			["Q    W    E","Left hook, straight, right hook"],
			["C    F3","Inspect the pins or show your FPS"],
			["M    F11    Esc","Mute, fullscreen, pause"]]
		if OS.has_feature("web"):
			steps=[
				["Roll","Tap Roll to time the moving marker"],
				["Marker","Speed changes with each fresh rack"],
				["Lane","Tap anywhere on the ice to roll"],
				["Hand","Switch your throwing hand"],
				["Hook","Choose a curve or a straight shot"],
				["Pin map","Tap for a close-up of the snowmen"],
				["Pause","Change sound, captions or family mode"]]
		for i in range(steps.size()):
			var loc:=y-168+i*47
			label(steps[i][0],Vector2(c.x-194,loc),18,MINT,heavy)
			label(steps[i][1],Vector2(c.x+71,loc),19,SNOW)
		label("Hard hides the path and adds a little variation.",c+Vector2(0,173),20,GOLD)
		label("Once in a while, a throw goes wild or grips early.",c+Vector2(0,199),19,ICE)
	elif page=="settings":
		var settings:=[["mute","Sound",not game.audio.muted],["music","Music",game.audio.music_on],
			["voices","Voices",game.audio.voices_on],["captions","Captions",game.audio.captions_on],
			["family","Family voices",game.audio.family]]
		settings.append(["full","Full screen",mobile.fullscreen if OS.has_feature("web") else get_window().mode==Window.MODE_FULLSCREEN])
		for i in range(settings.size()):
			var s:Array=settings[i]
			var ry:=y-190+i*(68 if settings.size()==5 else 57)
			label(s[1],Vector2(c.x-155,ry+25),24,SNOW,heavy)
			pill(s[0],Rect2(c.x+80,ry,140,49),"On" if s[2] else "Off",s[2],21)
		pill("video",Rect2(x,y+161,239,47),"Graphics",false,20)
		pill("credits",Rect2(x+255,y+161,239,47),"Credits",false,20)
	elif page=="video":
		label("Rendering quality",Vector2(c.x,y-164),23,MINT,heavy)
		for i in range(3):
			pill(["smooth","fast","native"][i],Rect2(c.x-269+i*182,y-128,173,56),["Smooth","Fast","Native"][i],game.quality==i,21)
		var notes:=["Balanced lighting and up to 810p for the 3D scene.",
			"Lighter effects and a smaller 3D image for speed.",
			"Full resolution, including 4K on a 4K display."]
		label(notes[game.quality],Vector2(c.x,y-34),20,ICE)
		label("Frame limit",Vector2(c.x-166,y+43),23,SNOW,heavy)
		pill("fps60",Rect2(c.x-23,y+14,130,55),"60 FPS",game.frame_cap==60,19)
		pill("fps120",Rect2(c.x+117,y+14,140,55),"120 FPS",game.frame_cap==120,19)
		label("FPS counter",Vector2(c.x-166,y+124),23,SNOW,heavy)
		pill("counter",Rect2(c.x+117,y+96,140,53),"On" if game.show_fps else "Off",game.show_fps,20)
		label("The scorecard stays sharp at every setting.",Vector2(c.x,y+191),19,ICE)
	elif page=="credits":
		for i in range(5):
			var info:Array=[["Engine","Godot 4.8  ·  MIT"],["Type","Lobster and DM Sans  ·  SIL OFL"],
				["Synthetic voices","Piper  ·  LibriTTS-R  ·  CC BY 4.0"],["Art","ImageGen and procedural 3D models"],
				["Soundtrack","Original score and sound effects"]][i]
			label(info[0],Vector2(c.x,y-166+i*76),18,MINT,heavy)
			label(info[1],Vector2(c.x,y-139+i*76),22,SNOW)
		label("Snowball %s  ·  Licenses included" % ProjectSettings.get_setting("application/config/version"),c+Vector2(0,205),18,ICE)
	elif page=="pause":
		pill("back",Rect2(x,y-156,494,70),"Resume",true,30)
		pill("settings",Rect2(x,y-57,494,61),"Settings")
		pill("help",Rect2(x,y+32,494,61),"How to play")
		pill("menu",Rect2(x,y+121,494,61),"End game")
		if OS.has_feature("web"):
			pill("full",Rect2(x,y+209,494,61),mobile._full_label())
		else:
			label("Press Esc to resume",c+Vector2(0,245),20,ICE)
		return
	elif page=="finished":
		var final_score:int=game.card.total()
		var mode:="Hard" if game.hard else "Normal"
		label(str(final_score),c-Vector2(0,139),94,GOLD,heavy)
		label("STRIKES    %d        SPARES    %d"%[game.strikes,game.spares],c-Vector2(0,52),21,SNOW,heavy)
		label(mode+" best    "+str(game.best()),c+Vector2(0,-7),23,MINT)
		if not game.locker.unlocked.is_empty():
			panel(Rect2(c.x-311,c.y+350,622,58),PANEL,18,GOLD,2)
			label("Unlocked "+game.locker.unlocked+"!   •   Menu → Locker",c+Vector2(0,379),21,GOLD,heavy)
		if not game.board.posted and not game.board.skipped:
			label("Submit your score to see where you rank?",c+Vector2(0,58),24,SNOW,heavy)
			pill("submit",Rect2(x-10,y+99,277,65),"Yes, enter name",true,24)
			pill("decline",Rect2(x+282,y+99,222,65),"No thanks",false,24)
		else:
			pill("leaderboard",Rect2(x,y+60,494,63),"View leaderboard",false,25)
		pill("play",Rect2(x-10,y+218,251,66),"Play again",game.board.skipped or game.board.posted,24)
		pill("back",Rect2(x+257,y+218,247,66),"Main menu",false,24)
		return
	pill("back",Rect2(x,y+239,494,56),back,page=="help")



func _cloud(count:int)->MultiMesh:
	var cloud:=MultiMesh.new()
	cloud.transform_format=MultiMesh.TRANSFORM_2D
	cloud.use_colors=true
	var plane:=QuadMesh.new()
	plane.size=Vector2(2.,2.)
	cloud.mesh=plane
	cloud.instance_count=count
	for i in range(count):
		cloud.set_instance_color(i,Color(1.,1.,1.,.36+.36*(i%9)/8.))
	return cloud


func _snow_batched()->void:
	# Two instanced draws replace hundreds of tiny circles and branches.
	for index in range(2):
		var cloud:=swirl if index==1 else specks
		var count:int=cloud.instance_count
		if game.quality==1:
			count=8 if index==1 else 68
		cloud.visible_instance_count=count
		for i in range(count):
			var depth:=float(i%9)/8.
			var t:float=game.clock
			var y:=fposmod(i*173.71+t*(44.+93.*depth)+index*128.,bounds.y+47.)-22.
			var x:=fposmod(i*329.31+t*(13.+depth*16.)+sin(i*2.744+t*.86)*33.,bounds.x+45.)-21.
			var radius:=5.6+float(i%5)*1.52 if index==1 else 1.54+4.72*depth
			var transform:=Transform2D(i*.761+t*.78 if index==1 else 0., Vector2.ONE*radius,0.,Vector2(x,y))
			cloud.set_instance_transform_2d(i,transform)
		draw_multimesh(cloud,FLAKE if index==1 else DUST)


func _snow()->void:
	if OS.has_feature("web") or game.quality!=2:
		_snow_batched()
		return
	var weather:float=game.clock
	for i in range(177):
		var depth:=float(i%9)/8.
		var rate:=weather*(44.+93.*depth)
		var y:=fposmod(i*173.71+rate,bounds.y+47.)-22.
		var x:=fposmod(i*329.31+weather*(13.+depth*16.)+sin(i*2.744+weather*.86)*33.,bounds.x+45.)-21.
		var c:=Vector2(x,y)
		var tint:=Color(.89,.961,1.,.32+.26*depth)
		if i%9!=7:
			var r:=.77+2.36*depth
			draw_circle(c,r*1.81,Color(.71,.83,1.,.11),true,-1,true)
			draw_circle(c,r,tint,true,-1,true)
			continue
		var size_factor:=5.+float(i%5)*1.36
		for arm in range(6):
			var a:=i*.761+weather*.78+arm*TAU/6.
			var d:=Vector2.from_angle(a)*size_factor
			draw_line(c,c+d,tint,1.41,true)
			for side in [-1,1]:
				draw_line(c+d*.56,c+d*.56+d.rotated(.917*side)*.36,tint,1.14,true)
