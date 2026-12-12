extends SceneTree
var game
var view:=SubViewport.new()
var folder:=OS.get_environment("SNOWBALL_TEST_DIR")
func _initialize():
	setup.call_deferred()

func snap(page:String):
	for i in range(5):
		await process_frame
	await RenderingServer.frame_post_draw
	var frame=view.get_texture().get_image()
	print(page," ",frame.get_size()," ",game.screen," ",game.phase," ",game.hud.bounds)
	frame.save_png(folder+"/"+page+"-uhd.png")

func setup():
	view.size=Vector2i(3840,2160)
	view.size_2d_override=Vector2i(1600,900)
	view.size_2d_override_stretch=true
	view.msaa_3d=Viewport.MSAA_4X
	view.screen_space_aa=Viewport.SCREEN_SPACE_AA_FXAA
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(view)
	game=load("res://src/game.tscn").instantiate()
	view.add_child(game)
	game.set_process(false)
	game.action("native")
	game.start(true)
	game.age=1.46
	game.clock=1.46
	game._cutscene()
	await snap("arrival")
	game._skip()
	game.clock=0.74
	game.aim=-.65
	game.hook=1
	game.age=1.35
	game._draw_scene()
	await snap("lane")
	game.action("camera")
	game.focus_timer=1.1
	game._draw_scene()
	await snap("pins")
	game.shutdown()
