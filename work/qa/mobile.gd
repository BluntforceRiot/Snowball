extends SceneTree
## Run with a display and a disposable SNOWBALL_TEST_DIR for the captures.
## Assert that every active button is reachable and maps to the right action.
var failures:=0
var game
var view:=SubViewport.new()
var folder:=OS.get_environment("SNOWBALL_TEST_DIR")
var code:=""
func _initialize():
	if folder.is_empty() or not DirAccess.dir_exists_absolute(folder):
		printerr("Set SNOWBALL_TEST_DIR to a temporary directory")
		quit(2)
		return
	OS.set_environment("SNOWBALL_MOBILE_QA","1")
	main.call_deferred()
func snap(tag):
	game.hud.refresh()
	for i in range(3):
		await process_frame
	await RenderingServer.frame_post_draw
	var im:=view.get_texture().get_image()
	print(code," ",tag)
	if im.save_png(folder+"/"+code+"-"+tag+".png")!=OK:
		failures+=1
	var h=game.hud
	var m=h.mobile
	var keys:={}
	for id in h.buttons:
		var r:Rect2=h.buttons[id]
		if (not Rect2(Vector2.ZERO,m.extent+Vector2.ONE).encloses(r)) or h.hit(r.get_center())!=id:
			failures+=1
			print("Failed ",code," ",tag," ",id," ",r)
		for other in h.buttons:
			if other!=id and r.intersection(h.buttons[other]).get_area()>1.:
				failures+=1
				print("Failed overlap ",code," ",tag," ",id," ",other)
		keys[id]=[r.get_center().x*m.scale+m.origin.x,r.get_center().y*m.scale+m.origin.y]
	FileAccess.open(folder+"/"+code+"-"+tag+".json",FileAccess.WRITE).store_string(JSON.stringify(keys))
func main():
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	view.size=Vector2i(390,844)
	game=load("res://src/game.tscn").instantiate()
	view.add_child(game)
	game.set_process(false)
	game.board.endpoint="http://127.0.0.1:8792/api/scores"
	game.hud.t=1.5
	game.quality=2
	game._apply_graphics()
	var sizes={"v":Vector2i(390,844),"h":Vector2i(844,390),"tab":Vector2i(768,1024),"se":Vector2i(375,617),"land":Vector2i(667,310),"square":Vector2i(750,740),"ipad":Vector2i(1024,768),"mini":Vector2i(320,568)}
	for key in sizes:
		code=key
		view.size=sizes[key]
		game.hud.mobile.insets=Vector4.ZERO
		if key=="v":game.hud.mobile.insets=Vector4(0,47./844.,0,34./844.)
		if key=="h":game.hud.mobile.insets=Vector4(47./844.,0,47./844.,21./390.)
		for i in range(2):await process_frame
		game.hud.mobile.layout(true)
		game.show_screen("title")
		game.lefty=false
		game.hard=false
		await snap("title")
		game.action("locker")
		await snap("locker")
		game.action("character_2")
		await snap("deer")
		game.action("tab_1")
		game.action("suit_3")
		await snap("suits")
		game.action("tab_2")
		game.action("ball_4")
		await snap("balls")
		game.action("back")
		game.action("settings")
		await snap("settings")
		game.action("video")
		await snap("video")
		game.action("back")
		game.action("back")
		game.action("help")
		await snap("help")
		game.action("back")
		game.start()
		game.clock=.81
		game.aim=.13
		game.audio.say("idle",1)
		game._draw_scene()
		await snap("aim")
		game.lefty=true
		game.hard=true
		game.santa.set_hand(true)
		game._draw_scene()
		await snap("left")
		game.action("camera")
		game.focus_timer=1.4
		game._draw_scene()
		await snap("zoom")
		game.action("back")
		await snap("pause")
		game.locker.unlocked="Midnight suit + Rudolph"
		game.show_screen("finished")
		await snap("end")
		game.action("submit")
		game.action("key_F")
		game.action("key_I")
		await snap("form")
		var b=game.board
		b.panel="list"
		b.mode="all"
		b.page=1
		b.pages=3
		b.count=16
		b.rows=[]
		for i in range(6):
			b.rows.append({"id":71+i,"mode":"hard" if i%2 else "normal","name":"SnowmanTestX","score":220-i,"rank":i+1})
		b.message="Your higher or equal score stays on the board.    Normal rank   #14"
		await snap("list")
		b.panel="mine"
		b.message=""
		await snap("mine")
		game.action("remove_1")
		await snap("remove")
		game.show_screen("title")
	game.audio.hush()
	game.audio.music.stop()
	for source in game.audio.effects:source.stop()
	await create_timer(.45).timeout
	print("Mobile layout failures: ",failures)
	quit(1 if failures else 0)
