extends RefCounted
## Tracks the active rack, frames, and deferred strike and spare bonuses.

var frames: Array[Array] = []
var cursor := 0
var rack := 10


func _init(frame_count: int = 10) -> void:
	for index in range(frame_count):
		frames.append([])


func finished() -> bool:
	return cursor >= frames.size()


func roll_number() -> int:
	return 0 if finished() else frames[cursor].size() + 1


# Return true when the next shot needs a full rack.
func record(knocked: int) -> bool:
	if finished():
		return false
	var entry := frames[cursor]
	entry.append(clampi(knocked, 0, rack))
	rack -= int(entry.back())

	if cursor < frames.size() - 1:
		if entry[0] == 10 or entry.size() == 2:
			cursor += 1
			rack = 10
			return true
		return false

	if entry.size() == 3 or (entry.size() == 2 and entry[0] + entry[1] < 10):
		cursor += 1
		return false
	if rack == 0:
		rack = 10
		return true
	return false


func cumulative() -> PackedInt32Array:
	var scores := PackedInt32Array()
	var total := 0
	var rolls := []
	var offsets := PackedInt32Array()
	for entry in frames:
		offsets.append(rolls.size())
		rolls.append_array(entry)

	for index in range(frames.size()):
		var entry := frames[index]
		var offset := offsets[index]
		if entry.is_empty():
			scores.append(-1)
		elif index == frames.size() - 1:
			if finished():
				for pins in entry:
					total += int(pins)
				scores.append(total)
			else:
				scores.append(-1)
		elif entry[0] == 10:
			if rolls.size() > offset + 2:
				total += 10 + int(rolls[offset + 1]) + int(rolls[offset + 2])
				scores.append(total)
			else:
				scores.append(-1)
		elif entry.size() < 2:
			scores.append(-1)
		elif entry[0] + entry[1] == 10:
			if rolls.size() > offset + 2:
				total += 10 + int(rolls[offset + 2])
				scores.append(total)
			else:
				scores.append(-1)
		else:
			total += int(entry[0]) + int(entry[1])
			scores.append(total)
	return scores


func total() -> int:
	var points := cumulative()
	for index in range(points.size() - 1, -1, -1):
		if points[index] >= 0:
			return points[index]
	return 0


func marks(frame_index: int) -> String:
	var entry := frames[frame_index]
	var symbols := PackedStringArray()
	for index in range(entry.size()):
		var pins := int(entry[index])
		var same_rack: bool = (index == 1 or (index == 2 and entry[0] == 10))
		if same_rack and pins > 0 and entry[index - 1] < 10 and pins + entry[index - 1] == 10:
			symbols.append("/")
		elif pins == 10:
			symbols.append("X")
		elif pins > 0:
			symbols.append(str(pins))
		else:
			symbols.append("–")
	return "   ".join(symbols)
