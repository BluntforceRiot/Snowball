extends Node
## Dialogue has a dedicated channel so heckles never talk over the next call.
var music:=AudioStreamPlayer.new()
var voice:=AudioStreamPlayer.new()
var effects:Array[AudioStreamPlayer]=[]
var lines:Dictionary
var pools:Dictionary={}
var clip_cache:Dictionary={}
var recent:Dictionary={}
var previous_gear:=""
var bowler:=0
const CAST=["santa","mrs","rudolph"]
# These older recordings address Santa, his beard or his list, or refer to
# the original bowler as "he". Keep them out of the shared pool for guests.
const SANTA_ONLY={
	"idle":[0,2,3,4,5,8,9,10,14,15], "miss":[2,4,16,17,22],
	"few":[2,4], "many":[4], "one":[0,10], "spare":[6,10],
	"double":[0,1,4,6,8], "final":[0,1], "gutter":[0,1], "medal":[1,2], "star":[3],
}
var caption:=""
var caption_left:=0.
var speaker:=-1
var muted:=false
var voices_on:=true
var music_on:=true
var captions_on:=true
var title:=true
var cursor:=0
var family:=OS.has_feature("web")
const RESTRICTED:={"miss":[1,2],"many":[3],"strike":[0,5],"panic":[0]}


func _ready() -> void:
	lines=JSON.parse_string(FileAccess.get_file_as_string("res://audio/lines.json"))
	add_child(music)
	add_child(voice)
	voice.volume_db=-4.0
	music.stream=preload("res://audio/lake.ogg")
	music.stream.loop=true
	music.volume_db=-19.
	for i in range(12):
		var source:=AudioStreamPlayer.new()
		add_child(source)
		effects.append(source)
	# Keep the short sound bank in memory. File loading during a collision
	# can otherwise cost an entire frame on a slow disk or a tablet.
	for item in ["step","motor","click","zip","push","roll","boing","chirp","miss","snow0","snow1","snow2","snow3","yell0","yell1","yell2","complete","spare","strike"]:
		clip(item)
	for category in lines:
		for n in range(lines[category].size()):
			clip("voices/"+category+str(n))
	update_mix()


func update_mix() -> void:
	AudioServer.set_bus_mute(0,muted)
	if music_on and not music.playing:
		music.play()
	elif not music_on:
		music.stop()
	if not voices_on:
		hush()


func hush() -> void:
	voice.stop()
	speaker=-1
	caption_left=0
	caption=""


func tick(delta: float) -> void:
	var volume:= -16. if title else -25.
	if voice.playing:
		volume-=5.
	music.volume_db=move_toward(music.volume_db,volume,delta*31.)
	if voice.stream_paused:
		return
	caption_left-=delta
	if caption_left<=0.:
		caption=""
	if not voice.playing:
		speaker=-1


func clip(item: String) -> AudioStream:
	if not clip_cache.has(item):
		clip_cache[item]=load("res://audio/"+item+".wav")
	return clip_cache[item]


func play(item: String, db: float=-5., pitch: float=1.) -> void:
	if muted:
		return
	var effect:=effects[cursor]
	cursor=(cursor+1)%effects.size()
	effect.stream=clip(item)
	effect.pitch_scale=pitch
	effect.volume_db=db
	effect.play()


func select_bowler(id:int)->void:
	if bowler!=id:
		bowler=id
		pools.clear()


func reaction(event:String,opening:bool=false)->String:
	var prefix:String=CAST[bowler]+"_"
	if event=="idle" and (opening or randf()<.39):
		return prefix+"idle"
	if event in ["miss","gutter"] and randf()<.53:
		return prefix+"miss"
	if event in ["strike","double"] and randf()<.4:
		return prefix+"strike"
	return event


func allowed(category:String)->Array:
	var order:=range(lines[category].size())
	if family:
		for index in RESTRICTED.get(category,[]):
			order.erase(index)
	if bowler!=0:
		for index in SANTA_ONLY.get(category,[]):
			order.erase(index)
	return order


func banter(ball:int,suit:int,star:int,opening:bool)->String:
	if not opening and randf()>.38:
		return "idle"
	var options:Array[String]=[]
	if ball==4:
		options.append("ice")
	elif ball>0:
		options.append("medal")
	if suit>0:
		options.append("suit")
	if star>0:
		options.append("star")
	if options.is_empty():
		return "idle"
	if options.size()>1:
		options.erase(previous_gear)
	previous_gear=options.pick_random()
	return previous_gear


func say(category: String, character: int) -> void:
	if not voices_on and not captions_on:
		return
	if not pools.has(category) or pools[category].is_empty():
		var order:=allowed(category)
		# At a shuffle boundary, keep the last few jokes out of the
		# first half of the new bag. Every eligible line still plays once.
		var later:Array=[]
		for previous in recent.get(category,[]):
			if previous in order:
				order.erase(previous)
				later.append(previous)
		order.shuffle()
		later.shuffle()
		pools[category]=later+order
	var index:int=pools[category].pop_back()
	if not recent.has(category):
		recent[category]=[]
	recent[category].append(index)
	var count:int=allowed(category).size()
	while recent[category].size()>mini(5,count/2):
		recent[category].pop_front()
	speaker=character
	caption=lines[category][index]
	voice.stream=clip("voices/"+category+str(index))
	voice.pitch_scale=randf_range(.96,1.06)
	caption_left=maxf(1.64,voice.stream.get_length()+.31)
	if voices_on:
		voice.play()

