extends RefCounted
## Horizontal impulse solver. The player motion, pin tumbles, and camera use
## this same fixed-step simulation, even when impact time is slowed down.

const PITCH := 0.89
const HEAD := -6.15
const START := Vector2(-0.35, 1.8)
const EDGE := 1.89
const BALL_RADIUS := 0.357
# The ball meets the tapered waist. Tumbling snowmen hit one another
# across their wider bases. All masses are relative to one snowman.
const WAIST_RADIUS := 0.290
const BASE_RADIUS := 0.310
const BALL_WEIGHT := 2.30
const BALL_RESTITUTION := 0.50
const PIN_RESTITUTION := 0.64
const TIP_IMPULSE := 1.40
const SLIDE_DRAG := 3.20
# Resolve simultaneous contacts in mirrored order for a left-handed throw.
const RIGHT_ORDER: Array[int] = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9]
const LEFT_ORDER: Array[int] = [0, 2, 1, 5, 4, 3, 9, 8, 7, 6]
const SPEED := 8.6
const STEP := 1.0 / 180.0
const MAX_AIM := 2.46

var spots: Array[Vector2] = []
var active: Array[bool] = []
var down: Array[bool] = []
var points: Array[Vector2] = []
var speeds: Array[Vector2] = []
var hit_times: Array[float] = []
var spins: Array[Vector2] = []
var newly_hit: Array[int] = []
var _order: Array[int] = RIGHT_ORDER
var origin := START
var turn := 0
var mishap := ""
var grip := 0
var spin_amount := 1.0
var deviation := 0.0
var target := 0.0
var position := START
var velocity := Vector2.ZERO
var time := 0.0
var remainder := 0.0
var gutter := false
var knocked := 0
var first_hit := -1.0


func _init() -> void:
	for row in range(4):
		for col in range(row + 1):
			spots.append(Vector2((col - row * 0.5) * PITCH, HEAD - row * PITCH * 0.866))
	rack(true)


func rack(full: bool) -> void:
	if full:
		active.clear()
		for i in range(10):
			active.append(true)
	else:
		for i in range(10):
			active[i] = active[i] and not down[i]
	points = spots.duplicate()
	for items in [down, speeds, hit_times, spins]:
		items.clear()
	for i in range(10):
		down.append(false)
		speeds.append(Vector2.ZERO)
		hit_times.append(-1.0)
		spins.append(Vector2.ZERO)
	position = START
	velocity = Vector2.ZERO
	time = 0.0
	remainder = 0.0
	gutter = false
	mishap = ""
	grip = 0
	spin_amount = 1.0
	deviation = 0.0
	first_hit = -1.0
	knocked = 0
	newly_hit.clear()


func set_hand(left: bool) -> void:
	_order = LEFT_ORDER if left else RIGHT_ORDER
	origin=Vector2(-START.x if left else START.x,START.y)
	position=origin


func path(aim: float, hook: int, fraction: float, spin: float=1.) -> Vector2:
	# After the oil runs out, lateral acceleration curves the ball toward the pocket.
	var break_amount := maxf(0.0,(fraction-.31)/.69)
	return Vector2(lerpf(origin.x,aim,fraction)+hook*.88*spin*break_amount*break_amount,
			lerpf(origin.y,HEAD,fraction))


func launch(aim: float, hook: int = 0, hard: bool = false, rng: RandomNumberGenerator = null) -> void:
	target=aim
	turn=hook
	if hard:
		# A single signed normal draw controls direction and severity. Only
		# the tails (about 1.2% of rolls) can produce an exceptional delivery.
		deviation=rng.randfn()
		var severity:=absf(deviation)
		var side:=signf(deviation)
		var error:=deviation*.085 + side*.04*pow(maxf(0.,severity-1.),3.)
		if severity>2.50:
			var excess:=severity-2.5
			if hook!=0 and side==signf(hook):
				mishap="Early grip!"
				grip=hook
			else:
				mishap="Wild release!"
				error=side*minf(2.65,1.22+excess*2.13)
		target+=error
		spin_amount=clampf(1.+deviation*hook*.049,.86,1.14)
	velocity = (Vector2(target, HEAD) - origin).normalized() * SPEED


func _tip(index: int) -> void:
	down[index] = true
	newly_hit.append(index)
	hit_times[index] = time
	knocked += 1
	spins[index] = speeds[index].normalized()


func _hit_ball(index: int) -> void:
	var offset := points[index] - position
	var distance := offset.length()
	var reach := BALL_RADIUS + WAIST_RADIUS
	if distance > reach or distance < 0.00001:
		return
	var normal := offset / distance
	var closing := (velocity - speeds[index]).dot(normal)
	if closing <= 0.0:
		return
	# Leave the guided flight on first contact, even if the pin stays up.
	if first_hit < 0.0:
		first_hit = time
	var impulse := (1.0 + BALL_RESTITUTION) * closing / (1.0 + 1.0 / BALL_WEIGHT)
	if not down[index] and impulse < TIP_IMPULSE:
		# A graze slides past the planted base without moving the pin.
		velocity -= normal * closing
		position -= normal * (reach - distance)
		return
	var transfer := normal * impulse
	speeds[index] += transfer
	velocity -= transfer / BALL_WEIGHT
	points[index] += normal * (reach - distance)
	if not down[index]:
		_tip(index)


func _hit_pair(i: int, j: int) -> void:
	if not (down[i] or down[j]):
		return
	var diff := points[j] - points[i]
	var distance := diff.length()
	var overlap := BASE_RADIUS * 2.0 - distance
	if overlap <= 0.0 or distance < 0.00001:
		return
	var normal := diff / distance
	var closing := (speeds[i] - speeds[j]).dot(normal)
	if closing < 0.0:
		return
	var impulse := closing * (1.0 + PIN_RESTITUTION) * 0.5
	if down[i] != down[j] and impulse < TIP_IMPULSE:
		# The standing base absorbs a weak push. Separate the moving
		# snowman completely so the same bump cannot hit again next tick.
		var moving := i if down[i] else j
		var away := -normal if down[i] else normal
		speeds[moving] += away * closing
		points[moving] += away * overlap
		return
	var transfer := normal * impulse
	speeds[i] -= transfer
	speeds[j] += transfer
	if not down[i]:
		_tip(i)
	if not down[j]:
		_tip(j)
	var push := normal * overlap * 0.5
	points[i] -= push
	points[j] += push


func _step() -> void:
	time += STEP
	if first_hit<0 and not gutter:
		var fraction := (position.y + velocity.y*STEP - origin.y)/(HEAD-origin.y)
		var next := path(target,turn,fraction,spin_amount)
		if grip!=0:
			next.x+=grip*6.41*pow(maxf(0.,fraction-.063),1.82)
		velocity.x=(next.x-position.x)/STEP
		position=next
	else:
		position += velocity * STEP
	if absf(position.x) > EDGE and first_hit < 0:
		gutter = true
		velocity.x = 0.0
		position.x = signf(position.x) * (EDGE + 0.16)
	# Until the first row is in reach there can be no contacts.
	if gutter or (first_hit < 0.0 and position.y > HEAD + BALL_RADIUS + WAIST_RADIUS):
		return
	for i in _order:
		if not active[i]:
			continue
		if down[i]:
			points[i] += speeds[i] * STEP
			speeds[i] = speeds[i].move_toward(Vector2.ZERO, STEP * SLIDE_DRAG)
		_hit_ball(i)
	if knocked == 0:
		return
	for a in range(_order.size() - 1):
		var i := _order[a]
		if not active[i]:
			continue
		for b in range(a + 1, _order.size()):
			var j := _order[b]
			if active[j]:
				_hit_pair(i, j)


func advance(delta: float) -> void:
	remainder += delta
	while remainder >= STEP:
		_step()
		remainder -= STEP
