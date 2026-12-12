extends SceneTree
var game
func _initialize():
	run.call_deferred()
func frames(count:int):
	for i in range(count):
		await process_frame
func space():
	var e:=InputEventKey.new()
	e.keycode=KEY_SPACE
	e.pressed=true
	game._input(e)
	e.pressed=false
	game._input(e)
func through_roll():
	print("Locked marker ", game.aim," at ",game.age)
	space()
	while game.phase!="result":
		await process_frame
	print("Take ",game.outcome," ",game.audio.caption)
	while game.phase!="aim":
		await process_frame
func run():
	seed(3571)
	game=load("res://src/game.tscn").instantiate()
	root.add_child(game)
	game.audio.family=true
	game.quality=2
	game._apply_graphics()
	await frames(75)
	space()
	while game.phase=="entrance":
		await process_frame
	game.next_taunt=1.73
	await frames(75)
	game.action("camera")
	await frames(146)
	# Leave a back-row pin, cover it, then throw straight and hook strikes.
	while absf(game.aim + .36) > .026:
		await process_frame
	await through_roll()
	while absf(game.aim + .42) > .026:
		await process_frame
	await through_roll()
	while absf(game.aim) > .028:
		await process_frame
	await through_roll()
	game.action("hand")
	game.action("right")
	while absf(game.aim + .83) > .025:
		await process_frame
	await through_roll()
	await frames(18)
	game.action("menu")
	await frames(50)
	game.shutdown()
