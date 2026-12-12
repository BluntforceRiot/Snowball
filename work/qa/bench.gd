extends SceneTree
var game
var last:int
var samples={}
var total=0
var context:String=""
var scene_info={}
var graphics
var settings
var start:int

func _initialize():
	run.call_deferred()

func stats(key):
	var a=samples[key]
	var avg:=0.
	for n in a:
		avg+=n
	avg/=a.size()
	a.sort()
	print("%-12s frames %3d avg %6.1f fps med %6.2f ms p95 %6.2f p99 %6.2f worst %6.2f   " % [key,a.size(),1000./avg,a[a.size()/2],a[mini(a.size()-1,int(a.size()*.95))],a[mini(a.size()-1,int(a.size()*.99))],a[-1]],scene_info.get(key,""))

func sample(stage):
	var right=Time.get_ticks_usec()
	var ms=(right-last)*.001
	last=right
	if not samples.has(stage):
		samples[stage]=[]
	samples[stage].append(ms)
	if samples[stage].size()==15:
		scene_info[stage]="draws %s tris %s" % [int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)),int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))]

func step(label):
	await process_frame
	sample(label)

func run():
	start=Time.get_ticks_usec()
	seed(7834592)
	settings=OS.get_environment("BENCH_PRESET")
	game=load("res://src/game.tscn").instantiate()
	root.add_child(game)
	graphics=game.scene.camera.get_world_3d().environment
	if settings=="reduced" or settings=="lite":
		graphics.ssr_enabled=false
		root.msaa_3d=Viewport.MSAA_DISABLED
		root.scaling_3d_scale=.75
	if settings=="lite":
		graphics.ssao_enabled=false
		graphics.glow_enabled=false
		for c in game.scene.get_children():
			if c is DirectionalLight3D:
				c.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL
	if settings.begins_with("perf"):
		root.msaa_3d=Viewport.MSAA_DISABLED
		graphics.ssr_enabled=false
		root.scaling_3d_scale=.75 if settings!="perf-full" else 1.
		if settings=="perf-fsr":
			root.scaling_3d_mode=Viewport.SCALING_3D_MODE_FSR
		if settings=="perf-ssr":
			graphics.ssr_enabled=true
			graphics.ssr_max_steps=26
		if settings=="perf-noshadow":
			for c in game.scene.get_children():
				if c is DirectionalLight3D: c.shadow_enabled=false
	if settings=="fast" or settings=="native":
		game.action(settings)
	if settings!="capped":
		Engine.max_fps=240
	print("Testing ",settings," window ",root.size, " 3D scale ",root.scaling_3d_scale," boot ", (Time.get_ticks_usec()-start)*.001, "ms")
	for i in range(32):
		await process_frame
	last=Time.get_ticks_usec()
	if OS.get_environment("SHORT")=="1":
		game.start()
		for i in range(24):
			await process_frame
		last=Time.get_ticks_usec()
		for i in range(130):
			await step("lane")
		game.action("camera")
		for i in range(54):
			await step("close")
		game.action("roll")
		while game.phase!="result":
			await step("roll")
	else:
		game.start(true)
		while game.phase=="entrance":
			await step("entry")
		for i in range(2):
			while game.age<2.35 or absf(game.aim)>.033:
				await step("aim")
			game.action("roll")
			while game.phase!="result":
				await step("roll_"+str(i))
			while game.phase!="aim":
				await step("result")
	for k in samples:
		stats(k)
	print("end render scale ", root.scaling_3d_scale)
	game.shutdown()

