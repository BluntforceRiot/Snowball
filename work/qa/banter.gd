extends SceneTree
## Check the family filter, resources and joke rotation, including bag boundaries.
const Sound=preload("res://src/sound.gd")
var fails:=0

func _initialize()->void:
	run.call_deferred()

func check(ok:bool,msg:String)->void:
	if not ok:
		fails+=1
		printerr("Failed: ",msg)

func run()->void:
	var cast:=Sound.new()
	root.add_child(cast)
	seed(18227)
	cast.music_on=false
	cast.voices_on=false
	cast.captions_on=true
	cast.update_mix()
	for safe in [false,true]:
		cast.family=safe
		cast.pools.clear()
		var size:=0
		for group in cast.lines:
			var bank:Array=cast.lines[group]
			var denied:Array=cast.RESTRICTED.get(group,[]) if safe else []
			var eligible:=bank.size()-denied.size()
			size+=eligible
			var last:=""
			for cycle in range(4):
				var heard:={}
				for i in range(eligible):
					cast.say(group,0)
					var n:=bank.find(cast.caption)
					check(n>=0 and n not in denied,"family filter "+group)
					check(cast.caption!=last and not heard.has(n),"repeat in "+group)
					check(cast.voice.stream!=null and cast.voice.stream.get_length()>.09,"empty voice "+group)
					check(not cast.voice.playing,"captions-only should be silent")
					last=cast.caption
					heard[n]=true
		print("Family mode ",safe," · ",size," distinct lines")
	check(cast.banter(4,0,0,true)=="ice","ice reaction")
	check(cast.banter(1,0,0,true)=="medal","medal reaction")
	check(cast.banter(0,3,0,true)=="suit","suit reaction")
	check(cast.banter(0,0,1,true)=="star","star reaction")
	check(cast.banter(0,0,0,true)=="idle","classic banter")
	for id in range(3):
		cast.select_bowler(id)
		var prefix:String=cast.CAST[id]+"_"
		check(cast.reaction("idle",true)==prefix+"idle","first-frame greeting")
		for safe in [true,false]:
			cast.family=safe
			cast.pools.clear()
			for group in cast.SANTA_ONLY:
				for i in range(cast.allowed(group).size()+2):
					cast.say(group,1)
					var index:int=cast.lines[group].find(cast.caption)
					check(id==0 or index not in cast.SANTA_ONLY[group],"wrong bowler "+group)
					check(not safe or index not in cast.RESTRICTED.get(group,[]),"family mode "+group)
			for kind in ["miss","strike","gutter","double","idle"]:
				var special:=0
				for n in range(80):
					var selected:=cast.reaction(kind)
					check(selected==kind or selected.begins_with(prefix),"reaction matches bowler")
					if selected!=kind:
						special+=1
				check(special>0 and special<80,"mix of generic and bowler jokes")
	cast.voices_on=true
	cast.say("ice",1)
	check(cast.voice.playing and cast.speaker==1,"audible take")
	cast.hush()
	print("FAILURES = ",fails)
	await create_timer(.46).timeout
	quit(1 if fails else 0)
