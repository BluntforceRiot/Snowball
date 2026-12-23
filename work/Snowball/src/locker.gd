extends Node
## The locker can only read public standings. It never sends a name or an editing
## key. A locally confirmed entry ID links a bowler to a podium position.
const VIEW=preload("res://src/locker_view.gd")
const BOWLERS=["Santa","Mrs. Claus","Rudolph"]
const REINDEER_SCORE:=251
const SUITS=["Classic", "Glacier", "Evergreen", "Aurora", "Midnight", "Polar Crown"]
const LEVELS=[0,100,150,200,250,300]
const BALLS=["Jade","Gold","Silver","Bronze","Diamond ice"]
const COLORS=["3eb489","ffcc57","d4eaff","ee945d","67faff"]
const PRIORITY=[4,1,2,3]
# Confirmed pre-locker awards, keyed only by a versioned public entry reference.
# Restoring a keepsake never grants an active podium ball or changes a score.
const EARLY_STARS={"03696003fdc176c745b5":1}
var game
var view:=VIEW.new()
var http:=HTTPRequest.new()
var bowler:=0
var display_bowler:=0
var suit:=0
var unlocked:=""
var selected:Dictionary={}
var history:Dictionary={}
var preference:Dictionary={}
var standings:Dictionary={}
var pending:=""
var failed:=false
var checking:=""
var category:=""
var collected:Array=[]
var current_entry:Dictionary={}
var display_suit:=0
var display_ball:=0
var turned:=false
var heading:=0.
var last_refresh:=-60000
var ball_chosen:=false
var coat_star:=0


func _ready()->void:
	http.timeout=7.
	http.body_size_limit=16384
	http.max_redirects=0
	add_child(http)
	http.request_completed.connect(_receive)
	selected=game.config.get_value("locker","selected",{})
	history=game.config.get_value("locker","history",{})
	preference=game.config.get_value("locker","preference",{})
	suit=clampi(game.config.get_value("locker","suit",0),0,tier(best()))
	bowler=clampi(game.config.get_value("locker","bowler",0),0,BOWLERS.size()-1)
	if not can_bowl(bowler):
		bowler=0
	_restore_early_stars()


func _restore_early_stars()->void:
	for record in game.board.records.values():
		var id:=str(int(record.id))
		var ref:=("snowball/1.2/"+str(record.mode)+"/"+id).sha256_text().left(20)
		if id!="0" and EARLY_STARS.has(ref):
			var medal:int=EARLY_STARS[ref]
			var prior:Dictionary=history.get(id,{})
			prior["earned"]=int(prior.get("earned",0))|(1<<medal)
			prior["kept"]=int(prior.get("kept",0))|(1<<medal)
			history[id]=prior


func save()->void:
	game.config.set_value("locker","bowler",bowler)
	game.config.set_value("locker","suit",suit)
	game.config.set_value("locker","history",history)
	game.config.set_value("locker","selected",selected)
	game.config.set_value("locker","preference",preference)
	game._save()


func best()->int:
	var score:=maxi(game.config.get_value("records","standard",0),game.config.get_value("records","hard",0))
	for item in game.board.records.values():
		if int(item.id)>0:
			score=maxi(score,int(item.score))
	return score


func tier(score:int)->int:
	for i in range(LEVELS.size()-1,0,-1):
		if score>=LEVELS[i]:
			return i
	return 0


func announce(points:int)->void:
	var before:=best()
	var prizes:=PackedStringArray()
	if tier(points)>tier(before):
		prizes.append(SUITS[tier(points)]+" suit")
	if before<REINDEER_SCORE and points>=REINDEER_SCORE:
		prizes.append(BOWLERS[2])
	unlocked=" + ".join(prizes)


func mode()->String:
	return "hard" if game.hard else "normal"


func entries()->Array:
	var items:Array=[]
	for item in game.board.records.values():
		if item.mode==mode() and int(item.id)>0:
			items.append(item)
	items.sort_custom(func(a,b):return a.score>b.score if a.score!=b.score else a.id<b.id)
	return items


func active()->Dictionary:
	var items:=entries()
	for item in items:
		if int(item.id)==int(selected.get(mode(),0)):
			return item
	return {} if items.is_empty() else items[0]


func wearer()->String:
	return str(int(current_entry.get("id",0)))


func choose(item:Dictionary)->void:
	current_entry=item
	if not item.is_empty():
		selected[mode()]=int(item.id)
	_update_star()


func rank()->int:
	return int(standings.get(wearer(),{}).get("rank",0))


func ice()->bool:
	return standings.get(wearer(),{}).get("ice",false)


func _update_star()->void:
	coat_star=0
	if current_entry.is_empty():
		return
	# The coat can follow the same local bowler between the two modes. Only
	# entries actually saved here contribute awards, never a public name search.
	var kept:=0
	for item in game.board.records.values():
		if item.name.to_lower()==current_entry.name.to_lower() and int(item.id)>0:
			var state:Dictionary=history.get(str(int(item.id)),{})
			kept |= int(state.get("kept",0))
	for medal in PRIORITY:
		if kept & (1<<medal):
			coat_star=medal
			return


func star()->int:
	return coat_star


func equipped()->int:
	var pick:int=preference.get(wearer(),-1)
	if pick==0:
		return 0
	if pick==-2 and rank()>0:
		return rank()
	return 4 if ice() else rank()


func wear()->void:
	game.santa.select_bowler(bowler)
	game.audio.select_bowler(bowler)
	game.santa.dress(suit,equipped(),star())


func start_match()->void:
	unlocked=""
	choose(active())
	wear()
	# A previous submission opts this bowler into a read-only check. Never
	# hold up play and never change a finish partway through a swing.
	if checking!=mode() or (pending=="" and (Time.get_ticks_msec()-last_refresh>5000 or not standings.has(wearer()))):
		refresh()


func refresh()->void:
	if not pending.is_empty():
		http.cancel_request()
	pending=""
	failed=false
	choose(active())
	if current_entry.is_empty():
		return
	checking=mode()
	category=checking
	collected=[]
	_fetch(0)


func _fetch(page:int)->void:
	pending=category
	var uri:String=game.board.endpoint+"?mode="+category+"&page="+str(page)
	if http.request(uri)!=OK:
		_unavailable()


func _unavailable()->void:
	failed=true
	pending=""
	collected=[]
	# Preserve the last verified look without changing the saved history.
	game.hud.refresh()


func _receive(result:int,code:int,_headers:PackedStringArray,body:PackedByteArray)->void:
	if pending=="":
		return
	var reply=JSON.parse_string(body.get_string_from_utf8()) if result==HTTPRequest.RESULT_SUCCESS and code==200 else null
	if typeof(reply)!=TYPE_DICTIONARY or reply.get("mode")!=category or typeof(reply.get("entries"))!=TYPE_ARRAY or not reply.has_all(["page","pages"]):
		_unavailable()
		return
	var list:Array=reply.entries
	for row in list:
		if typeof(row)!=TYPE_DICTIONARY or not row.has_all(["id","rank","name","mode"]) or typeof(row.name)!=TYPE_STRING:
			_unavailable()
			return
		if int(row.rank) in [1,2,3]:
			row["overall"]=category=="all"
			collected.append(row)
	# Include ties across pages. Ignore the rest of a long leaderboard.
	if list.size()==game.board.PAGE_SIZE and int(list.back().rank)<=3 and int(reply.page)+1<int(reply.pages):
		_fetch(int(reply.page)+1)
		return
	if category!="all":
		category="all"
		_fetch(0)
		return
	pending=""
	last_refresh=Time.get_ticks_msec()
	if checking==mode():
		resolve(collected)
	collected=[]


# Category rows carry a private local marker while the two reads are joined.
func resolve(rows:Array)->void:
	var changed:=false
	for item in entries():
		var id:=str(int(item.id))
		var podium:=0
		var spots:Dictionary={}
		for row in rows:
			if row.get("overall",false):
				if row.name.to_lower()==item.name.to_lower():
					spots[int(row.id)]=true
			elif int(row.id)==int(item.id) and row.mode==mode():
				podium=int(row.rank)
		# One of the two overall podium entries must be this device's own.
		var crystal:=spots.has(int(item.id)) and spots.size()>=2
		standings[id]={"rank":podium,"ice":crystal}
		var held:int=(1<<podium if podium>0 else 0)|(16 if crystal else 0)
		var previous:Dictionary=history.get(id,{})
		var earned:int=int(previous.get("earned",0))|held
		var kept:int=int(previous.get("kept",0))|(earned & ~held)
		var now:={"earned":earned,"kept":kept}
		if previous!=now:
			history[id]=now
			changed=true
	_update_star()
	if changed:
		save()
	var board=game.board
	if board.posted and board.panel=="list" and int(board.highlight)==int(current_entry.get("id",0)) and board.mode==mode():
		if ice():
			board.message="Two places in the overall top three!   •   Diamond ice unlocked"
		elif rank()>0:
			board.message="%s rank   #%d    •    %s ball in your locker!"%[mode().capitalize(),rank(),BALLS[rank()]]
	if game.screen=="locker":
		if not ball_chosen:
			display_ball=equipped()
		preview(0.)
	elif game.screen=="play" and game.phase in ["entrance","aim"]:
		wear()
	game.hud.refresh()


func post(item:Dictionary,place:int)->String:
	choose(item)
	save()
	refresh()
	if place in [1,2,3]:
		return BALLS[place]+" ball"
	return ""


func forget(id:int)->void:
	for data in [preference,history,standings]:
		data.erase(str(id))
	if int(selected.get(mode(),0))==id:
		selected.erase(mode())
	choose(active())
	save()
	refresh()


func open()->void:
	choose(active())
	display_bowler=bowler
	display_suit=suit
	display_ball=equipped()
	ball_chosen=false
	turned=star()>0
	heading=.29 if turned else PI+.055
	game.show_screen("locker")
	game.effects.guide.visible=false
	game.santa.visible=true
	game.santa.ball.visible=true
	game.santa.set_hand(false)
	game.santa.reset_pose()
	preview(0.)
	refresh()


func preview(dt:float)->void:
	var s=game.santa
	s.select_bowler(display_bowler)
	s.dress(display_suit,display_ball,star())
	heading=lerp_angle(heading,.29 if turned else PI+.055,1.-exp(-8.*dt))
	s.rotation.y=heading
	s.pose(game.hud.t*.61,0.,0.,0.,0.)
	# Center the whole silhouette, including the outstretched hand.
	var offset:float=cos(heading)*.16
	s.position=Vector3(-1.215-offset,.022,2.48)
	s.ball.global_position=s.hand.global_position
	var cam=game.scene.camera
	cam.fov=45. if display_bowler==2 else 44.
	cam.position=Vector3(0,1.33,6.37)
	cam.look_at(Vector3(0,1.11 if display_bowler==2 else 1.06,2.56))
	if game.hud.mobile.compact:
		game.hud.mobile.frame_bowler(s,cam,offset)
	else:
		cam.projection=Camera3D.PROJECTION_PERSPECTIVE
	game.effects.shadow_at(10,s.ball.position,.97)
	game.scene.drift(game.hud.t,.28)


func can_bowl(id:int)->bool:
	return id<2 or best()>=REINDEER_SCORE


func can_wear()->bool:
	return can_bowl(display_bowler) and display_suit<=tier(best()) and (display_ball==0 or display_ball==rank() or (display_ball==4 and ice()))


func action(cmd:String)->void:
	if cmd.begins_with("character_"):
		display_bowler=clampi(cmd.get_slice("_",1).to_int(),0,BOWLERS.size()-1)
		turned=false
	elif cmd.begins_with("suit_"):
		display_suit=clampi(cmd.get_slice("_",1).to_int(),0,SUITS.size()-1)
	elif cmd.begins_with("ball_"):
		display_ball=clampi(cmd.get_slice("_",1).to_int(),0,BALLS.size()-1)
		ball_chosen=true
	elif cmd=="turn":
		turned=not turned
	elif cmd=="next_bowler":
		var list:=entries()
		if not list.is_empty():
			choose(list[(list.find(current_entry)+1)%list.size()])
			display_ball=equipped()
			ball_chosen=false
			save()
	elif cmd=="recheck":
		refresh()
	elif cmd in ["wear","back"]:
		if cmd=="wear":
			if not can_wear():
				return
			bowler=display_bowler
			suit=display_suit
			if ball_chosen and not current_entry.is_empty():
				# A suit selection alone never disables future podium rewards.
				if display_ball==0:
					preference[wearer()]=0
				elif display_ball==4:
					preference[wearer()]=-1
				else:
					preference[wearer()]=-2 if ice() else -1
			save()
		game.scene.camera.projection=Camera3D.PROJECTION_PERSPECTIVE
		game.santa.reset_pose()
		game.santa.set_hand(game.lefty)
		wear()
		game.show_screen("title")
		return
	preview(0.)
	game.hud.refresh()
