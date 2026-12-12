extends SceneTree
## Exercise a local scoreboard while keeping player data and public scores untouched.
var game
var folder := OS.get_environment("SNOWBALL_TEST_DIR")
var fails := 0
var view := SubViewport.new()

func _initialize() -> void:
	run.call_deferred()

func check(ok:bool,msg:String) -> void:
	if not ok:
		fails+=1
		printerr("Failed: ",msg)

func snap(tag:String) -> void:
	game.hud.refresh()
	for i in range(5):
		await process_frame
	if DisplayServer.get_name()!="headless":
		await RenderingServer.frame_post_draw
		view.get_texture().get_image().save_jpg(folder+"/"+tag+".jpg",.94)

func finish() -> void:
	game.start()
	for n in range(20):
		var fallen := 7 if n%2==0 else 1
		game.card.record(fallen)
	game._finish_roll()
	check(game.card.total()==80 and game.screen=="finished","finished")

func wait_board() -> void:
	var until:=Time.get_ticks_msec()+13000
	while game.board.pending!="" and Time.get_ticks_msec()<until:
		await create_timer(.04).timeout
	print(game.board.panel," ", game.board.message, " rows=", game.board.rows.size())
	check(game.board.pending=="","completion")

func run() -> void:
	if folder=="":
		quit(2)
		return
	view.size=Vector2i(1200,675)
	view.size_2d_override=Vector2i(1600,900)
	view.size_2d_override_stretch=true
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	game=load("res://src/game.tscn").instantiate()
	view.add_child(game)
	game.set_process(false)
	var board=game.board
	board.endpoint="http://127.0.0.1:8792/api/scores"
	game.config.set_value("records","standard",168)
	await snap("title")
	finish()
	await snap("prompt")
	game.action("decline")
	check(board.skipped and board.pending=="" and game.screen=="finished","skip")
	await snap("skipped")
	game.action("back")
	check(game.screen=="title" and game.best()==168,"local score retained")
	game.action("hard")
	finish()
	game.action("submit")
	game.action("send")
	check(board.pending=="" and not board.message.is_empty(),"empty name")
	for ch in "ABCDEFGHIJKLM":
		game.action("key_"+ch)
	check(board.nickname=="Abcdefghijkl","name limited to 12")
	for i in range(12):
		game.action("erase")
	var e:=InputEventKey.new()
	e.keycode=KEY_M
	e.unicode=77
	e.pressed=true
	var mute:bool=game.audio.muted
	game._input(e)
	check(game.audio.muted==mute and board.nickname=="M","name entry bypasses shortcuts")
	for ch in "IKA":
		game.action("key_"+ch)
	await snap("entry")
	game.action("send")
	await wait_board()
	check(board.posted and board.mode=="hard" and board.highlight>0,"score accepted")
	if not board.posted:
		quit(1)
		return
	await snap("standing")
	game.action("filter_normal")
	await wait_board()
	check(board.mode=="normal" and board.rows.all(func(x):return x.mode=="normal"),"mode filter")
	game.action("filter_all")
	await wait_board()
	check(board.rows.any(func(row):return row.name=="Mika" and row.score==80 and row.mode=="hard"),"combined list")
	game.action("mine")
	await snap("mine")
	game.action("remove_0")
	await snap("confirm")
	game.action("confirm")
	await wait_board()
	check(board.records.size()==0,"remove own score")
	game.action("back")
	await wait_board()
	check(not board.rows.any(func(row):return row.id==board.highlight),"removed publicly")
	await snap("empty")
	game.action("back")
	check(game.screen=="finished","back to result")
	game.action("back")
	game.action("leaderboard")
	await wait_board()
	game.action("back")
	check(game.screen=="title","back to start")
	print("FAILURES = ",fails)
	game.audio.hush()
	game.audio.music.stop()
	await create_timer(.15).timeout
	quit(1 if fails else 0)
