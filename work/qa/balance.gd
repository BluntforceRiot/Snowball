extends SceneTree
## Exercise the in-game solver with a fresh rack on every release.
## Timing error is only an analysis model. Standard never draws random aim error.
const Rink = preload("res://src/rink.gd")
const Game = preload("res://src/game.gd")
const TICK := Rink.MAX_AIM / 8.0
var failures := 0


func check(ok: bool, context: String) -> void:
	if not ok:
		failures += 1
		printerr("Failed: ", context)


func bowl(aim: float, hook: int = 0, left: bool = false) -> RefCounted:
	var sim := Rink.new()
	sim.set_hand(left)
	sim.launch(aim, hook)
	sim.advance(2.02)
	return sim


func check_racks() -> void:
	var counts := [0, 0, 0]
	for hook in [-1, 0, 1]:
		for mark in range(-246, 247):
			var right := bowl(mark * .01, hook)
			var left := bowl(-mark * .01, -hook, true)
			check(right.knocked == left.knocked and right.gutter == left.gutter, "mirrored scores")
			for pin in range(10):
				check(right.down[pin] == left.down[Rink.LEFT_ORDER[pin]], "mirrored leave")
			if right.knocked == 10:
				counts[hook + 1] += 1
	print("Strikes over 493 evenly spaced releases, left hook / straight / right hook: ", counts)
	for n in counts:
		check(n >= 12 and n <= 40, "each shot type has a useful, narrow strike window")
	for side in [-1, 1]:
		var miss := bowl(side * TICK)
		check(miss.knocked >= 6 and miss.knocked < 10, "one tick off leaves a spare attempt")
		check(bowl(side * Rink.MAX_AIM).gutter, "outside release")
		check(bowl(side * .05).knocked == 10, "room for a slightly early or late release")
	check(bowl(0.0).knocked == 10, "clean center")
	# Check all ten single-pin pickups from both hands with slight timing error.
	for left in [false, true]:
		for pin in range(10):
			for margin in [-.18, 0., .18]:
				var sim := Rink.new()
				sim.set_hand(left)
				sim.active.fill(false)
				sim.active[pin] = true
				var spot: Vector2 = sim.spots[pin]
				var fraction := (spot.y - sim.origin.y) / (Rink.HEAD - sim.origin.y)
				var target := sim.origin.x + (spot.x - sim.origin.x) / fraction
				sim.launch(target + margin)
				sim.advance(2.02)
				check(sim.knocked == 1 and sim.down[pin], "single-pin pickup %d" % (pin + 1))
	# Keep the actual survivor in play for ball two. Do not respawn a full rack.
	var spare := bowl(-.36)
	check(spare.knocked == 9, "near miss")
	spare.rack(false)
	spare.launch(-.42)
	spare.advance(2.02)
	check(spare.knocked == 1 and spare.active.count(true) == 1, "convert near miss")


func check_timing() -> void:
	# Integrate an independent, centered timing distribution over the actual
	# strike locations at each tempo. This is not a probability cap.
	var marks: Array[int] = []
	var middle := 0
	for i in range(-820, 821):
		if bowl(i * .001).knocked == 10:
			marks.append(i)
			if absi(i) <= 500 and i % 10 == 0:
				middle += 1
	print("Straight strikes in the central 101 positions: ", middle)
	check(middle >= 15 and middle <= 25, "central strike window")
	for error_ms in [35, 45, 50, 60]:
		var perfect := 1.0
		var total := 0.0
		for speed in Game.SWEEP_RATES:
			var spread: float = error_ms * speed
			var strike := 0.0
			for mark in marks:
				strike += exp(-.5 * mark * mark / (spread * spread)) / (spread * sqrt(TAU))
			perfect *= strike
			total += strike
		print("Timing SD %d ms, %.1f%% strikes, about one 300 in %d games" %
				[error_ms, total * 100.0 / Game.SWEEP_RATES.size(), roundi(1.0 / perfect)])


func _initialize() -> void:
	check_racks()
	check_timing()
	print("FAILURES = ", failures)
	quit(1 if failures else 0)
