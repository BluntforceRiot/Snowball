extends SceneTree

const Rink = preload("res://src/rink.gd")
const Scores = preload("res://src/scorecard.gd")

func _initialize() -> void:
	for rolls in [[10,10,10,10,10,10,10,10,10,10,10,10], [5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5,5],
			[10,7,3,9,0,10,0,8,8,2,0,6,10,10,10,8,1]]:
		var card = Scores.new()
		for roll in rolls:
			card.record(roll)
		print(card.total(), " ",card.cumulative(), " ",card.marks(9))
	var result := []
	for i in range(-44,45):
		var sim=Rink.new()
		sim.launch(i*.05)
		sim.advance(2.35)
		result.append(sim.knocked)
	print(result)
	quit()
