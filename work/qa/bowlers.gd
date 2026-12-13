extends SceneTree
## Cross the reindeer threshold with two legal games, then test cosmetic
## combinations on a disposable profile without touching any public standings.
var game
var failures:=0


func _initialize()->void:
	run.call_deferred()


func check(ok:bool,what:String)->void:
	if not ok:
		failures+=1
		printerr("Failed: ",what)


func finish_game(points:int)->void:
	game.start()
	for i in range(9):
		game.card.record(10)
	game.card.record(2 if points==250 else 3)
	game.rink.knocked=2 if points==250 else 1
	game._score()
	game._finish_roll()
	check(game.card.finished() and game.card.total()==points,"legal finish")
	check(game.best()==points,"mode best")
	game.show_screen("title")


func run()->void:
	if OS.get_environment("SNOWBALL_TEST_DIR").is_empty():
		quit(2)
		return
	game=load("res://src/game.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.board.endpoint="http://127.0.0.1:8792/api/scores"
	var b=game.locker
	var p=game.santa
	for hard in [false,true]:
		game.config.set_value("records","standard",0)
		game.config.set_value("records","hard",0)
		game.hard=hard
		game.action("locker")
		game.action("character_1")
		game.action("wear")
		check(b.bowler==1 and p.bowler==1 and game.audio.bowler==1,"Mrs. Claus starts unlocked")
		finish_game(250)
		check(b.unlocked=="Midnight suit","250 gets the suit alone")
		game.action("locker")
		game.action("character_2")
		game.action("wear")
		check(game.screen=="locker" and p.bowler==2 and b.bowler==1,"250 previews Rudolph")
		game.action("back")
		check(p.bowler==1,"back restores equipped character")
		finish_game(251)
		check(b.unlocked=="Rudolph","251 earns Rudolph")
		game.hard=not hard
		game.action("locker")
		game.action("character_2")
		game.action("wear")
		check(game.screen=="title" and b.bowler==2 and p.bowler==2 and game.audio.bowler==2,"cross-mode unlock")
		check(game.config.get_value("locker","bowler",-1)==2,"saved selection")
		game.action("locker")
		game.action("character_0")
		game.action("wear")
	print("250 vs 251 tested through both scorecards")
	game.config.set_value("records","hard",300)
	game.hard=true
	game.board.records={"test_hard":{"name":"Test","mode":"hard","score":251,"id":77}}
	b.history["77"]={"kept":2,"earned":6}
	b.choose(b.active())
	b.standings["77"]={"rank":2,"ice":false}
	b.checking="hard"
	for avatar in range(3):
		for coat in range(6):
			game.action("locker")
			b.http.cancel_request()
			b.pending=""
			b.last_refresh=Time.get_ticks_msec()
			game.action("character_"+str(avatar))
			game.action("suit_"+str(coat))
			for finish in range(5):
				game.action("ball_"+str(finish))
				check(p.keepsake.is_visible_in_tree() and p.star_id==1 and p.ball_id==finish,"gold star in preview")
			game.action("ball_2")
			game.action("wear")
			check(b.bowler==avatar and b.suit==coat and b.equipped()==2,"equipped")
			game.start()
			for left in [false,true]:
				game.lefty=left
				game._new_shot(true)
				game._draw_scene()
				check(p.keepsake.is_visible_in_tree() and p.star_id==1 and p.ball_id==2,"gold and silver on lane")
				check(p.head.visible==(avatar==0),"single visible character")
				for id in p.characters:
					var skin=p.characters[id]
					check(skin.face.visible==(avatar==id) and skin.outfit.visible==(avatar==id),"no overlapping characters")
					if avatar==id:
						check(skin.tiara.visible==(coat==5),"crown selection")
				check(not p.holes.visible and p.ball.position.distance_to(p.hand.global_position)<.001,"grip")
			game.show_screen("title")
	print("3 characters x 6 suits x 5 finishes in the locker, both hands on the lane")
	print("FAILURES = ",failures)
	game.audio.hush()
	game.audio.music.stop()
	for source in game.audio.effects:
		source.stop()
	await create_timer(.45).timeout
	quit(1 if failures else 0)
