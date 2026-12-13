extends SceneTree
## Synthetic data and a loopback service only. SNOWBALL_TEST_DIR skips all save I/O.
var game
var errors:=0
var b
const LOCAL:="http://127.0.0.1:8792/api/scores"

func _initialize()->void:
	run.call_deferred()

func check(ok:bool,msg:String)->void:
	if not ok:
		printerr("Failed: ",msg)
		errors+=1

func wait_for_board()->void:
	var end:=Time.get_ticks_msec()+12000
	while (b.pending!="" or game.board.pending!="") and Time.get_ticks_msec()<end:
		await create_timer(.03).timeout
	check(not b.failed and b.pending=="" and game.board.pending=="","local refresh")

func post(mode:String,player:String,k:int)->void:
	game.action("hard" if mode=="hard" else "standard")
	game.start()
	for i in range(10):
		game.card.record(k)
		game.card.record(0)
	game._finish_roll()
	game.action("submit")
	for ch in player:
		game.action("key_"+ch)
	game.action("send")
	await wait_for_board()
	check(game.board.posted,"score accepted")
	game.action("back")
	game.action("back")

func run()->void:
	if OS.get_environment("SNOWBALL_TEST_DIR").is_empty():
		quit(2)
		return
	game=load("res://src/game.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.board.endpoint=LOCAL
	b=game.locker
	for i in range(1,b.LEVELS.size()):
		check(b.tier(b.LEVELS[i]-1)==i-1 and b.tier(b.LEVELS[i])==i,"threshold %d"%i)
	game.action("locker")
	game.action("suit_5")
	game.action("wear")
	check(game.screen=="locker" and b.suit==0,"cannot equip a locked suit")
	game.action("back")
	game.config.set_value("records","hard",200)
	game.action("locker")
	game.action("suit_3")
	game.action("wear")
	check(game.screen=="title" and b.suit==3,"legacy best works in either mode")
	for hand in [false,true]:
		game.lefty=hand
		game.start()
		for angle in [-2.46,0.,2.46]:
			game._new_shot(true)
			game.aim=angle
			game.phase="swing"
			for t in [0.,.3,.68,.86,.99999]:
				game.age=t*game.SWING
				game._draw_scene()
				check(not game.santa.holes.visible,"hidden holes")
				check(game.santa.ball.position.distance_to(game.santa.hand.global_position)<.001,"ball follows hand")
			var last:Vector3=game.santa.ball.position
			game._release()
			game._draw_scene()
			check(game.santa.ball.position.distance_to(last)<.002,"hand-off continuity")
			game._advance_ball(.095)
			game._draw_scene()
			check(game.santa.holes.visible,"wells roll into view")
		game.show_screen("title")
	print("Grip, both hands, release, preview locks and all suit thresholds checked")
	# Exercise the unchanged service API and local entry ID matching.
	await post("normal","Mika",8)
	check(b.rank()==1 and b.equipped()==1 and not b.ice(),"gold")
	await post("hard","Mika",7)
	check(b.rank()==1 and b.ice() and b.equipped()==4,"two overall places")
	await post("normal","Ari",9)
	check(b.rank()==1 and not b.ice(),"different local player")
	game.action("locker")
	await wait_for_board()
	game.action("next_bowler")
	check(b.current_entry.name=="Mika" and b.rank()==2 and b.ice() and b.star()==1,"passed by player and still holds ice")
	game.action("ball_2")
	game.action("wear")
	check(b.equipped()==2,"choose silver over diamond")
	await post("normal","Max",9)
	check(b.rank()==1,"tie for first")
	game.action("locker")
	await wait_for_board()
	game.action("next_bowler")
	check(b.current_entry.name=="Mika" and b.rank()==3 and not b.ice() and b.star()==4,"lost ice keeps crystal star")
	game.action("back")
	await post("normal","Liv",9)
	game.action("locker")
	await wait_for_board()
	game.action("next_bowler")
	check(b.rank()==0 and b.equipped()==0 and b.star()==4,"off podium")
	game.action("back")
	var before:int=b.star()
	b._unavailable()
	check(before==b.star(),"offline does not count as a loss")
	# Remove only the disposable rows this test created on loopback.
	game.action("leaderboard")
	await wait_for_board()
	game.action("mine")
	var count:int=game.board.records.size()
	for i in range(count):
		game.action("remove_0")
		game.action("confirm")
		await wait_for_board()
	check(game.board.records.is_empty() and b.standings.is_empty(),"cleared local fixtures")
	print("Podium, overall, ties, keepsakes, local players and cleanup checked")
	print("FAILURES = ",errors)
	game.audio.hush()
	game.audio.music.stop()
	await create_timer(.15).timeout
	quit(1 if errors else 0)
