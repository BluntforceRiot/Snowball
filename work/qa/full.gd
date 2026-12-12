extends SceneTree
const Rink=preload("res://src/rink.gd")
var game
var failures:=0
func _initialize():
	run.call_deferred()
func expect(result:bool,message:String):
	if not result:
		failures+=1
		print("Failed: ",message)
func run():
	var rng=RandomNumberGenerator.new()
	rng.seed=63023826
	var sim=Rink.new()
	var wild:=0
	var grip:=0
	var central:=0
	var mean:=0.
	var left:=0
	for i in range(100000):
		sim.grip=0
		sim.mishap=""
		sim.launch(0.,1,true,rng)
		mean+=sim.target
		if sim.deviation<0:
			left+=1
		if abs(sim.target)<.085:
			central+=1
		if sim.grip:
			grip+=1
			if grip<41:
				sim.advance(1.15)
				expect(sim.gutter and sim.knocked==0,"early grip gutter")
				sim.rack(true)
		elif sim.mishap!="":
			wild+=1
	sim.rack(true)
	for i in range(150):
		sim.launch(.032,-1,false,rng)
		expect(sim.target==.032 and sim.mishap=="" and sim.spin_amount==1.,"Standard fixed target")
	print("100,000 Hard right hooks, central: ",central," negative: ",left," mean: ",mean/100000.," wild: ",wild," early grip: ",grip)
	expect(grip>460 and grip<760 and wild>460 and wild<760 and central>66500 and central<69700,"distribution")
	game=load("res://src/game.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	game.action("settings")
	game.action("credits")
	game.action("back")
	expect(game.screen=="settings","credits back")
	game.action("family")
	game.action("back")
	expect(game.screen=="title","settings back")
	for type in game.audio.lines:
		for i in range(24):
			game.audio.say(type,2)
			var index=game.audio.lines[type].find(game.audio.caption)
			expect(not game.audio.RESTRICTED.get(type,[]).has(index),"filtered line")
			expect(game.audio.voice.stream!=null,"voice stream")
	game.audio.hush()
	game.spread.seed=24454
	for mode in ["standard","hard"]:
		game.action(mode)
		game.action("play")
		if game.phase=="entrance":
			for n in range(74):
				game._process(.07)
		expect(game.phase=="aim","intro")
		game.action("back")
		var before=game.age
		game._process(.08)
		expect(game.age==before and game.screen=="pause","pause")
		game.action("back")
		var shots:=0
		var bonk:=0
		while game.screen=="play" and shots<=21:
			expect(game.phase=="aim","aim")
			expect(game.effects.guide.visible==(mode=="standard"),"guide")
			expect(game.rink.active.count(true)==game.card.rack,"same number standing as scorecard")
			if mode=="standard":
				expect(game.sweep_speed==game.SWEEP_RATES[shots],"fresh rack tempo")
				for tick in range(210):
					if absf(game.aim)<.014:
						break
					game._process(1./120.)
				expect(absf(game.aim)<.014,"sweep crossed center")
			if mode=="hard":
				game.action("hand")
				game.action(["right","straight","left"][shots%3])
				for tick in range(60+shots%12):
					game._process(1./90.)
			game.action("roll")
			var steps:=0
			while game.phase!="aim" and game.screen=="play" and steps<150:
				game._process(.065)
				if game.phase=="result" and game.age<.05 and game.wildlife.squish>=0:
					bonk+=1
				steps+=1
			shots+=1
		print(mode, " ", shots, " rolls ", game.card.frames, " total ",game.card.total()," animal hits ",bonk)
		expect(game.screen=="finished" and game.card.finished() and shots in range(12,22),"game complete")
		if mode=="standard":
			expect(game.card.total()==300,"perfect game")
		game.action("menu")
	# A real 60 Hz first throw and spare, using only the automatic meter.
	game.action("standard")
	game.action("play")
	if game.lefty:
		game.action("hand")
	game.action("straight")
	var front_tip: float = game.effects.target.position.z
	var initial_speed: float = game.sweep_speed
	for ticks in [42, 41]:
		for tick in range(ticks):
			game._process(1.0 / 60.0)
		var locked: float = game.aim
		game.action("roll")
		var released := false
		for step in range(150):
			game._process(.05)
			if game.phase=="rolling" and not released:
				released = true
				expect(is_equal_approx(game.rink.target,locked),"standard locked release")
			if game.phase=="aim":
				break
		expect(released and game.phase=="aim","back to aiming")
		if ticks==42:
			expect(game.card.rack==1 and game.ball_number==2,"one pin left")
			expect(game.sweep_speed==initial_speed,"keep tempo on spare")
			expect(game.effects.target.position.z<front_tip-2.0,"guide reaches last row")
		else:
			expect(game.card.frames[0]==[9,1] and game.spares==1,"spare converted")
			expect(game.card.rack==10 and game.sweep_speed!=initial_speed,"fresh rack changes tempo")
			expect(is_equal_approx(game.effects.target.position.z,front_tip),"guide back at head pin")
	print("FAILURES = ",failures)
	game.audio.hush()
	game.audio.music.stop()
	for effect in game.audio.effects:
		effect.stop()
	await create_timer(.4).timeout
	quit(1 if failures else 0)
