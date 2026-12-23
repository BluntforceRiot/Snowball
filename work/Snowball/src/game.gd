extends Node
const S=preload("res://src/sculpt.gd")
const Rink=preload("res://src/rink.gd")
const Scorecard=preload("res://src/scorecard.gd")
const Lakeshore=preload("res://src/lakeshore.gd")
const Player=preload("res://src/player.gd")
const Snowman=preload("res://src/snowman.gd")
const Wildlife=preload("res://src/wildlife.gd")
const Details=preload("res://src/details.gd")
const Sound=preload("res://src/sound.gd")
const Interface=preload("res://src/interface.gd")

const SWING=.55
# One constant tempo per fresh rack, including the two bonus balls.
# This keeps a spare at the same tempo without changing the locked aim.
const SWEEP_RATES := [3.00, 3.30, 2.82, 3.12, 2.74, 3.20, 2.97, 3.34, 2.87, 3.08, 2.78, 3.24]
const GAME_FILE="user://snowball.cfg"
var scene:=Lakeshore.new()
var santa:=Player.new()
var wildlife:=Wildlife.new()
var effects:=Details.new()
var audio:=Sound.new()
var hud:=Interface.new()
var board:=preload("res://src/leaderboard.gd").new()
var locker:=preload("res://src/locker.gd").new()
var pins:Array[Node3D]=[]
var rink:=Rink.new()
var card:=Scorecard.new()
var spread:=RandomNumberGenerator.new()
var config:=ConfigFile.new()
var screen:="title"
var return_to:="title"
var phase:="aim"
var hard:=false
var lefty:=false
var hook:=0
var aim:=0.
var sweep:=1.
var sweep_speed: float = SWEEP_RATES[0]
var age:=0.
var clock:=0.
var next_taunt:=0.
var gear_call_used:=false
var fired:=false
var screamed:=false
var splashed:=false
var reset_all:=true
var frame:=0
var ball_number:=1
var streak:=0
var strikes:=0
var spares:=0
var outcome:=""
var camera_blend:=0.
var new_record:=false
var focus_timer:=0.
var next_step:=0.
var seen_intro:=false
var qa:=false
var closing:=false
var quality:=0
var frame_cap:=120
var show_fps:=false
var warm_frames:=6


func _ready() -> void:
	qa=OS.get_environment("SNOWBALL_TEST_DIR")!=""
	get_tree().auto_accept_quit=false
	if not OS.has_feature("web"):
		DisplayServer.window_set_min_size(Vector2i(800,450))
	Engine.max_fps=120
	spread.randomize()
	if not qa:
		config.load(GAME_FILE)
	lefty=config.get_value("play","left",false)
	hook=clampi(config.get_value("play","hook",0),-1,1)
	hard=config.get_value("play","hard",false)
	quality=clampi(config.get_value("video","quality",0),0,2)
	frame_cap=config.get_value("video","fps",120)
	show_fps=config.get_value("video","counter",false)
	for key in ["muted","voices_on","music_on","captions_on","family"]:
		audio.set(key,config.get_value("audio",key,audio.get(key)))
	board.game=self
	add_child(board)
	locker.game=self
	add_child(locker)
	add_child(audio)
	scene.build(self)
	santa.build(scene)
	wildlife.build(scene)
	effects.build(scene)
	for i in range(10):
		var pin:=Snowman.new()
		pin.build(scene,i)
		pins.append(pin)
	_batch_meshes()
	locker.choose(locker.active())
	locker.wear()
	_apply_graphics()
	get_viewport().size_changed.connect(_resize_view)
	var ui:=CanvasLayer.new()
	ui.layer=5
	add_child(ui)
	hud.game=self
	ui.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_new_shot(true)
	_draw_scene()
	show_screen("title")


func best() -> int:
	return config.get_value("records","hard" if hard else "standard",0)


func _save() -> void:
	if qa:
		return
	config.set_value("play","left",lefty)
	config.set_value("play","hook",hook)
	config.set_value("play","hard",hard)
	config.set_value("video","quality",quality)
	config.set_value("video","fps",frame_cap)
	config.set_value("video","counter",show_fps)
	for key in ["muted","voices_on","music_on","captions_on","family"]:
		config.set_value("audio",key,audio.get(key))
	config.save(GAME_FILE)


func show_screen(next:String)->void:
	screen=next
	var at_title:=next=="title" or (next in ["help","settings","credits","video","scores"] and return_to=="title")
	scene.visible=not at_title or warm_frames>0
	scene.canvas.visible=not at_title
	audio.title=at_title
	if at_title:
		audio.hush()
	audio.voice.stream_paused=next in ["pause","help","settings","credits","video"]
	for effect in audio.effects:
		effect.stream_paused=next in ["pause","help","settings","credits","video"]
		if at_title:
			effect.stop()
	hud.refresh()


func shutdown() -> void:
	if closing:
		return
	closing=true
	set_process(false)
	set_process_input(false)
	audio.music.stop()
	audio.hush()
	for effect in audio.effects:
		effect.stop()
	await get_tree().create_timer(.25).timeout
	get_tree().quit()


func _notification(what:int)->void:
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready() and not OS.has_feature("web"):
		shutdown()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and is_node_ready() and screen=="play" and not qa:
		show_screen("pause")


func start(intro:bool=false) -> void:
	card=Scorecard.new()
	board.new_game()
	locker.start_match()
	clock=0.
	phase="aim"
	streak=0
	strikes=0
	spares=0
	new_record=false
	effects.particles.clear()
	effects.puff.visible_instance_count=0
	audio.hush()
	_new_shot(true)
	_draw_scene()
	show_screen("play")
	if intro and not seen_intro:
		seen_intro=true
		_intro()


func _new_shot(full:bool)->void:
	locker.wear()
	phase="aim"
	age=0.
	sweep=1. if card.cursor%2==0 else -1.
	aim=-Rink.MAX_AIM*sweep
	frame=card.cursor
	ball_number=card.roll_number()
	if full:
		var slot := frame if frame < 9 else 9 + ball_number - 1
		sweep_speed = SWEEP_RATES[slot]
	rink.rack(full)
	rink.set_hand(lefty)
	santa.set_hand(lefty)
	camera_blend=0.
	fired=false
	screamed=false
	splashed=false
	focus_timer=0.
	outcome=""
	gear_call_used=false
	next_taunt=randf_range(2.8,4.2)
	if frame==0 and ball_number==1:
		next_taunt=.52
	var kind:=0
	if ball_number==1 and frame in [1,4,7,9]:
		kind=1 if frame in [1,7] else 2
	wildlife.reset(kind)
	if frame==9 and ball_number==1:
		audio.say("final",0)


func _standing() -> int:
	var available: Array[int]=[]
	for i in range(10):
		if rink.active[i] and not rink.down[i]:
			available.append(i)
	return -1 if available.is_empty() else available.pick_random()


func _launch() -> void:
	if phase!="aim":
		return
	phase="swing"
	age=0.
	focus_timer=0.
	audio.hush()
	audio.play("zip",-12.,1.32)
	hud.refresh()


func _release()->void:
	phase="rolling"
	age=0.
	rink.launch(aim,hook,hard,spread)
	audio.play("push",-6.)
	audio.play("roll",-10.,1.06)
	effects.burst(Vector3(rink.position.x,.034,rink.position.y),8)


func _advance_ball(delta:float)->void:
	var scale_time:=1.
	if wildlife.event and rink.time>.273 and rink.time<.803:
		scale_time=.47 if wildlife.event==1 and rink.time>.436 else .56
	elif rink.position.y< -4.82 and rink.time<1.31:
		scale_time=.54
	rink.advance(delta*scale_time)
	if rink.time>.276 and not fired:
		fired=true
		audio.say("panic",_standing())
	if rink.time>.684 and not screamed and not rink.gutter:
		screamed=true
		if audio.voices_on:
			audio.play("yell"+str(randi()%3),-14.,randf_range(.88,1.125))
	if rink.gutter and not splashed:
		splashed=true
		audio.play("miss",-6.)
		effects.burst(santa.ball.position,18)
	if not rink.newly_hit.is_empty():
		for id in rink.newly_hit:
			var pt:=rink.points[id]
			effects.burst(Vector3(pt.x,.45,pt.y),17)
		audio.play("snow"+str(randi()%4),-7. if rink.knocked<3 else -12.,randf_range(.8,1.24))
		rink.newly_hit.clear()
	if rink.time>=2.02:
		_score()


func _score()->void:
	var was_full:=card.rack==10
	var strike:=was_full and rink.knocked==10
	var spare:=not was_full and rink.knocked==card.rack
	reset_all=card.record(rink.knocked)
	phase="result"
	age=0.
	var quip:="many"
	if strike:
		strikes+=1
		streak+=1
		quip="double" if streak>=2 else "strike"
		outcome="Strike!"
		if streak==2:
			outcome="Double!"
		elif streak==3:
			outcome="Turkey!"
			quip="turkey"
		elif streak>3:
			outcome="%d in a row!"%streak
		audio.play("strike",-7.)
	else:
		streak=0
		if spare:
			spares+=1
			quip="spare"
			outcome="Spare!"
			audio.play("spare",-7.)
		elif rink.knocked==0:
			quip="miss"
			if rink.gutter:
				var choice:=randf()
				if santa.ball_id>0 and choice<.27:
					quip="blingmiss"
				elif choice<.60:
					quip="gutter"
			outcome="Gutter ball!" if rink.gutter else "Miss!"
			if not splashed:
				audio.play("miss",-7.)
		else:
			outcome="%d down!"%rink.knocked
			if rink.active.count(true)-rink.knocked==1:
				quip="one"
			elif rink.knocked<=4:
				quip="few"
	if strike or spare:
		for side in [-1,1]:
			effects.burst(Vector3(side*1.19,.16,-6.48),65,true)
	if wildlife.grabbed and frame==4 and not strike and rink.knocked>0:
		quip="animal"
	audio.say(audio.reaction(quip),_standing())
	if card.finished():
		locker.announce(card.total())
		new_record=card.total()>best()
		if new_record:
			config.set_value("records","hard" if hard else "standard",card.total())
			_save()
	hud.refresh()


func _finish_roll()->void:
	if card.finished():
		audio.play("complete",-7.)
		show_screen("finished")
		return
	_new_shot(reset_all)
	hud.refresh()


func _process(dt:float)->void:
	if warm_frames>0:
		warm_frames-=1
		if warm_frames==0 and audio.title:
			scene.visible=false
	var delta:=minf(.10,dt)
	audio.tick(delta)
	hud.animate(delta)
	if screen=="locker":
		locker.preview(delta)
		return
	if screen!="play":
		return
	age+=delta
	clock+=delta
	if phase=="entrance":
		effects.animate(delta)
		_cutscene()
		return
	if phase=="aim":
		focus_timer=maxf(0.,focus_timer-delta)
		# Reflect the overshoot, so the meter keeps the same period at any FPS.
		aim+=delta*sweep*sweep_speed
		if absf(aim)>=Rink.MAX_AIM:
			aim=signf(aim)*(2.*Rink.MAX_AIM-absf(aim))
			sweep*=-1
		if age>=next_taunt:
			var category:="idle"
			var opening:=not gear_call_used and frame==0 and ball_number==1
			if not gear_call_used:
				if not opening or randf()<.49:
					category=audio.banter(santa.ball_id,santa.suit_id,santa.star_id,opening)
				gear_call_used=true
			audio.say(audio.reaction(category,opening),_standing())
			next_taunt=age+randf_range(4.2,6.2)
	elif phase=="swing" and age>=SWING:
		_release()
	elif phase=="rolling":
		_advance_ball(delta)
	elif phase=="result":
		rink.time+=delta
		if age>1.87:
			_finish_roll()
	effects.animate(delta)
	_draw_scene()


func _draw_scene()->void:
	var ready:=phase=="aim"
	var delivered:=phase in ["rolling","result"]
	var flight:=rink.time
	var pose:=0. if ready else (1. if delivered else age/SWING)
	santa.visible=not delivered or (phase=="rolling" and camera_blend<.52)
	santa.pose(clock,pose, smoothstep(0.,.365,flight),aim,smoothstep(.58,.97,sin(age*1.18)) if ready and age>4. else 0.)
	santa.ball.visible=not delivered or (flight<1.82 and rink.position.y> -10.5)
	if delivered:
		santa.ball.position=Vector3(rink.position.x,Rink.BALL_RADIUS-(.16 if rink.gutter else 0.),rink.position.y)
		santa.roll(flight,hook)
		wildlife.race(flight,santa.ball.position,audio)
	effects.shadow_at(10,santa.ball.position,.978 if santa.ball.visible else 0.)
	effects.guide.visible=(ready or phase=="swing") and not hard
	if effects.guide.visible:
		effects.line(rink,aim,hook,clock)
	var scare:float=smoothstep(.287,.78,flight)*(1.-smoothstep(1.18,1.67,flight))
	for i in range(10):
		var pin=pins[i]
		var pt:=rink.points[i]
		var elapsed:=flight-rink.hit_times[i]
		var popped:=rink.down[i]
		pin.visible=rink.active[i] and (not popped or (elapsed<1.234 and pt.y> -10.9 and absf(pt.x)<3.16))
		effects.shadows[i].visible=false
		if not pin.visible:
			continue
		pin.position=Vector3(pt.x,.481,pt.y)
		pin.rotation=Vector3.ZERO
		pin.scale=Vector3.ONE
		if popped:
			var speed:=rink.spins[i]
			var bounce:=absf(sin(elapsed*5.765))*maxf(0.,1.062-elapsed*1.12)
			pin.position.y+=bounce*(.72+i*.039)
			pin.rotation=Vector3(speed.y*elapsed*8.4,elapsed*3.46,-speed.x*elapsed*7.83)
			pin.scale*=1.-smoothstep(.943,1.226,elapsed)
		elif ready and age<.442:
			var entrance:=minf(1.,age*3.4)
			pin.position.y+=sin(entrance*PI)*.093
		pin.act(clock,audio.speaker==i,scare,popped,phase=="result" and not popped)
		effects.shadow_at(i,pin.position,maxf(.01,pin.scale.x-absf(pin.position.y-.48)*.65))
	var approach:=smoothstep(.532,1.169,flight) if wildlife.event else smoothstep(.14,.956,flight)
	var pullback:=smoothstep(.80,1.86,age) if phase=="result" else 0.
	camera_blend=approach*(1.-pullback)
	if ready and focus_timer>0.:
		camera_blend=smoothstep(0.,.34,minf(2.25-focus_timer,focus_timer))
	var camera:=scene.camera
	var side:=1. if not lefty else -1.
	var from:=Vector3(0,2.34,6.72)
	var to:=Vector3(.32*side,1.56,-2.66)
	var look:=Vector3(0,.36,-1.18).lerp(Vector3(0,.498,-7.21),camera_blend)
	var aspect:=get_viewport().get_visible_rect().size.aspect()
	var narrow:=1.-smoothstep(.54,1.24,aspect)
	from+=Vector3(-.46*side,1.29,.33)*narrow
	look+=Vector3(-.175*side,-.36,-.55)*narrow*(1.-camera_blend)
	camera.position=from.lerp(to,camera_blend)
	if rink.first_hit>=0. and flight-rink.first_hit<.26:
		var force:=.023*(1.-(flight-rink.first_hit)/.26)
		camera.position+=Vector3(sin(clock*84.),cos(clock*108.),0)*force
	camera.fov=lerpf(38.5,35.2,camera_blend)
	camera.fov=maxf(camera.fov,rad_to_deg(2.*atan(lerpf(.345,.459,camera_blend)/maxf(aspect,.32))))
	camera.look_at(look)
	scene.drift(clock,.262+camera_blend*.037+narrow*.065)


func _input(event:InputEvent)->void:
	if event is InputEventMouseButton and event.pressed:
		var mouse:Vector2=hud.mobile.point(event.position)
		if event.button_index==MOUSE_BUTTON_LEFT:
			var command:String=hud.hit(mouse)
			if command!="":
				action(command)
			elif screen=="play" and phase=="aim" and hud.over_lane(mouse):
				_launch()
		elif event.button_index==MOUSE_BUTTON_RIGHT and screen=="play":
			action("spin")
		return
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	if screen=="locker":
		match event.keycode:
			KEY_ESCAPE: action("back")
			KEY_ENTER,KEY_KP_ENTER: action("wear")
			KEY_LEFT,KEY_UP: action("suit_"+str(wrapi(locker.display_suit-1,0,locker.SUITS.size())))
			KEY_RIGHT,KEY_DOWN: action("suit_"+str(wrapi(locker.display_suit+1,0,locker.SUITS.size())))
			KEY_SPACE: action("turn")
			KEY_1,KEY_2,KEY_3: action("character_"+str(event.keycode-KEY_1))
		return
	if screen=="scores":
		board.key(event)
		return
	var key:int=event.keycode
	if key==KEY_ESCAPE:
		action("back")
	elif key==KEY_F11 or (key==KEY_ENTER and event.alt_pressed):
		action("full")
	elif key==KEY_F3:
		action("counter")
	elif key==KEY_M:
		action("mute")
	elif key in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]:
		if screen=="play":
			if phase=="entrance":
				_skip()
			elif phase=="result" and age>.4:
				_finish_roll()
			else:
				_launch()
		elif screen in ["title","finished"]:
			action("play")
		else:
			action("back")
	elif key==KEY_D and screen=="title":
		action("mode")
	elif screen=="play" and phase=="aim":
		match key:
			KEY_H: action("hand")
			KEY_Q: action("left")
			KEY_W: action("straight")
			KEY_E: action("right")
			KEY_C: action("camera")


func action(cmd:String)->void:
	if cmd=="full" and hud.mobile.browser:
		hud.mobile.browser.toggle()
		return
	if screen=="locker":
		if cmd.begins_with("tab_") or cmd.begins_with("choose_"):
			hud.mobile.locker_page=cmd.get_slice("_",1).to_int()
			hud.refresh()
		else:
			locker.action(cmd)
		audio.play("click",-14.,randf_range(.96,1.045))
		return
	if screen=="scores":
		board.action(cmd)
		return
	var ready:=screen=="play" and phase=="aim"
	match cmd:
		"locker":
			hud.mobile.locker_page=0
			locker.open()
		"leaderboard":
			board.open(false)
		"submit":
			if screen=="finished" and not board.posted:
				board.open(true)
		"decline":
			board.skipped=true
		"play":
			start(true)
		"skip":
			_skip()
		"mode":
			hard=not hard
			locker.choose(locker.active())
		"standard","hard":
			hard=cmd=="hard"
			locker.choose(locker.active())
		"family":
			audio.family=not audio.family
			audio.hush()
			audio.pools.clear()
		"menu":
			if phase=="entrance":
				_skip()
			show_screen("title")
		"back":
			if screen=="title":
				return
			if screen in ["credits","video"]:
				show_screen("settings")
			elif screen in ["help","settings"]:
				show_screen(return_to)
			elif screen=="finished":
				show_screen("title")
			else:
				show_screen("pause" if screen=="play" else "play")
		"help","settings":
			if not screen in ["credits","video"]:
				return_to=screen
			show_screen(cmd)
		"credits","video":
			show_screen(cmd)
		"smooth","fast","native":
			quality=["smooth","fast","native"].find(cmd)
			_apply_graphics()
		"fps60","fps120":
			frame_cap=60 if cmd=="fps60" else 120
			Engine.max_fps=frame_cap
		"counter":
			show_fps=not show_fps
		"mute":
			audio.muted=not audio.muted
		"music","voices","captions":
			var key:=cmd+"_on"
			audio.set(key,not audio.get(key))
		"full":
			var win:=get_window()
			win.mode=Window.MODE_WINDOWED if win.mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
		"quit":
			shutdown()
			return
		"hand","left","right","straight","spin","camera","roll":
			if not ready:
				return
			match cmd:
				"hand":
					lefty=not lefty
					santa.set_hand(lefty)
					rink.set_hand(lefty)
				"left":hook=-1
				"right":hook=1
				"straight":hook=0
				"spin":hook=wrapi(hook+1,-1,2)
				"camera":focus_timer=0. if focus_timer>0. else 2.25
				"roll":
					_launch()
					return
	audio.update_mix()
	audio.play("click",-14.,randf_range(.96,1.045))
	_save()
	hud.refresh()



func _intro()->void:
	phase="entrance"
	age=0.
	next_step=2.45
	camera_blend=0.
	effects.guide.visible=false
	effects.shadows[10].visible=false
	santa.visible=true
	scene.ride.arrive(5.22)
	audio.play("motor",-11.)
	_cutscene()


func _cutscene()->void:
	var drive:=1.-pow(1.-clampf(age/1.74,0.,1.),1.85)
	scene.ride.arrive(5.22*(1.-drive))
	if age<1.38:
		effects.burst(scene.ride.position+Vector3(-1.08,.288,-.23),3)
	if age>next_step and age<4.73:
		audio.play("step",-14.,randf_range(.82,1.155))
		next_step+=.247
		if age>3.25:
			effects.burst(Vector3(santa.position.x,.12,santa.position.z),6)
	santa.arrive(scene.ride,age)
	for i in range(10):
		pins[i].act(clock,false,0.,false,false)
	var follow:=smoothstep(1.81,4.81,age)
	var drift_in:=smoothstep(0.,1.68,age)
	var view_from:=Vector3(-4.95,1.36,1.89).lerp(Vector3(-3.17,1.37,1.641),drift_in)
	scene.camera.position=view_from.lerp(Vector3(0,2.34,6.72),follow)
	scene.camera.fov=lerpf(32.,38.5,follow)
	var look:=Vector3(-5.471,.924,-4.05).lerp(Vector3(-4.81,.933,-3.84),drift_in)
	look=look.lerp(santa.position+Vector3.UP*.885,smoothstep(1.98,3.64,age))
	look=look.lerp(Vector3(0,.36,-1.18),smoothstep(3.66,4.94,age))
	var aspect:=get_viewport().get_visible_rect().size.aspect()
	var narrow:=1.-smoothstep(.54,1.24,aspect)
	scene.camera.position+=Vector3(-.46*(1. if not lefty else -1.),1.29,.33)*narrow*follow
	look+=Vector3(-.175*(1. if not lefty else -1.),-.36,-.55)*narrow*follow
	scene.camera.fov=maxf(scene.camera.fov,rad_to_deg(2.*atan(lerpf(.41,.345,follow)/maxf(aspect,.32))))
	scene.camera.look_at(look)
	scene.drift(clock,.417-follow*.155)
	if age>=4.97:
		_skip()


func _skip()->void:
	for effect in audio.effects:
		if effect.stream==audio.clip("motor"):
			effect.stop()
	santa.reset_pose()
	effects.particles.clear()
	effects.puff.visible_instance_count=0
	scene.ride.arrive(0.)
	_new_shot(true)
	_draw_scene()
	hud.refresh()


func _batch_meshes()->void:
	var moving: Array=[scene.ride,santa,santa.ball,effects,wildlife]
	moving.append_array(pins)
	S.bake(scene,moving)
	S.bake(scene.ride,scene.ride.wheels)
	for wheel in scene.ride.wheels:
		S.bake(wheel,[])
	var parts: Array=[santa.torso,santa.hem,santa.head,santa.arm,santa.balance,santa.hat,santa.pom,santa.ball,santa.holes]
	parts.append_array(santa.legs)
	for part in parts:
		S.bake(part,parts)
	for pin in pins:
		var joints: Array=[pin.figure,pin.head,pin.grin,pin.voice_mouth]
		joints.append_array(pin.eyes)
		joints.append_array(pin.arms)
		joints.append_array(pin.brows)
		for piece in joints:
			S.bake(piece,joints)
	var critters: Array=[wildlife.hare,wildlife.marten,wildlife.jay,wildlife.snack]
	critters.append_array(wildlife.wings)
	critters.append_array(wildlife.ears)
	critters.append_array(wildlife.paws)
	for part in critters:
		S.bake(part,critters)

# The scorecard, type and controls always use the display's actual resolution.
# Only the 3D render target changes. Keep it constant during a delivery.
func _resize_view() -> void:
	var view:=get_viewport()
	var dims:Vector2i=view.size if view is Window else view.get_texture().get_size()
	var edge:=maxf(1.,maxf(dims.x/16.,dims.y/9.))
	var pixels:float=[810.,648.,10000.][quality]
	if OS.has_feature("web"):
		pixels=[810.,576.,10000.][quality]
		if dims.x<dims.y:
			edge=maxf(1.,maxf(dims.y/16.,dims.x/9.))
		hud.mobile.layout(true)
		if screen=="pause" and phase!="entrance" and hud.is_node_ready():
			_draw_scene()
	view.scaling_3d_scale=clampf(pixels/(9.*edge),.25,1.)


func _apply_graphics()->void:
	Engine.max_fps=frame_cap
	var native:=quality==2
	var forward:=RenderingServer.get_current_rendering_method()=="forward_plus"
	var env:=scene.camera.get_world_3d().environment
	get_viewport().msaa_3d=Viewport.MSAA_2X if native and not OS.has_feature("web") else Viewport.MSAA_DISABLED
	env.ssr_enabled=native and forward
	env.ssao_enabled=quality!=1 and forward
	env.glow_enabled=quality!=1 and not OS.has_feature("web")
	scene.ice.set_shader_parameter("light_traces",not env.ssr_enabled)
	if OS.has_feature("web"):
		scene.tablet_preset(quality==1)
	if forward:
		RenderingServer.environment_set_ssao_quality(RenderingServer.ENV_SSAO_QUALITY_MEDIUM if native else RenderingServer.ENV_SSAO_QUALITY_LOW,true,.5,2 if native else 1,50.,300.)
		RenderingServer.directional_shadow_atlas_set_size(1024 if quality==1 else 2048,true)
	_resize_view()
