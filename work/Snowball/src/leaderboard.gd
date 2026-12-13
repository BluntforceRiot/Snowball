extends Node
## Sharing and removal always require explicit confirmation.
## The player explicitly asks to browse, publish, or remove a score.
const URL := "https://snowball-scoreboard.landslidedefeater.chatgpt.site/api/scores"
const SHEET = preload("res://src/standings_view.gd")
const MODES := ["all", "normal", "hard"]
const PAGE_SIZE := 6

var game
var view := SHEET.new()
var http := HTTPRequest.new()
var letters := RegEx.new()
var endpoint := URL
var from_results := false
var panel := "list"
var nickname := ""
var skipped := false
var posted := false
var mode := "all"
var pending := ""
var message := ""
var page := 0
var pages := 1
var count := 0
var rows: Array = []
var highlight := 0
var deleting: Dictionary = {}
var records: Dictionary = {}
var slot := ""


func _ready() -> void:
	letters.compile(r"^\p{L}+$")
	http.timeout = 12.0
	http.body_size_limit = 16384
	http.max_redirects = 0
	add_child(http)
	http.request_completed.connect(_completed)
	records = game.config.get_value("leaderboard", "entries", {})


func new_game() -> void:
	skipped = false
	posted = false
	highlight = 0
	nickname = ""
	message = ""


func _remember() -> void:
	game.config.set_value("leaderboard", "entries", records)
	game._save()


func open(form: bool) -> void:
	from_results = game.screen == "finished"
	panel = "form" if form else "list"
	mode = ("hard" if game.hard else "normal") if from_results else "all"
	nickname = ""
	message = ""
	game.return_to = game.screen
	game.show_screen("scores")
	if not form:
		browse(mode, 0)


func back() -> void:
	if pending == "list":
		http.cancel_request()
		pending = ""
	if pending != "":
		return
	message = ""
	if panel == "remove":
		_mine(page)
	elif panel == "mine":
		browse("all", 0)
	else:
		game.show_screen("finished" if from_results else "title")
	game.hud.refresh()


func key(event: InputEventKey) -> void:
	if event.keycode == KEY_ESCAPE:
		back()
	elif panel == "form" and pending == "":
		if event.keycode == KEY_BACKSPACE:
			action("erase")
		elif event.keycode in [KEY_ENTER,KEY_KP_ENTER]:
			action("send")
		elif event.unicode > 0 and not event.ctrl_pressed and not event.meta_pressed:
			_append(String.chr(event.unicode))
	elif panel == "list" and pending == "":
		if event.keycode == KEY_RIGHT:
			action("next")
		elif event.keycode == KEY_LEFT:
			action("previous")


func _append(letter: String) -> void:
	if letters.search(letter) == null or nickname.length() >= 12:
		message = "Use 1 to 12 letters only."
		return
	nickname += letter
	message = ""


func action(command: String) -> void:
	if command == "back":
		back()
		return
	if pending != "":
		return
	if panel == "form":
		if command.begins_with("key_"):
			var ch := command.trim_prefix("key_")
			_append(ch if nickname.is_empty() else ch.to_lower())
		elif command == "erase":
			nickname = nickname.left(maxi(nickname.length()-1, 0))
			message = ""
		elif command == "send":
			_post()
	elif panel == "remove" and command == "confirm":
		_request("remove", {"action":"remove", "mode":deleting.mode, "key":deleting.key})
	elif panel in ["list", "mine"]:
		if command.begins_with("filter_"):
			browse(command.trim_prefix("filter_"), 0)
		elif command == "mine":
			_mine(0)
		elif command == "refresh":
			browse(mode, page)
		elif command in ["previous", "next"]:
			var dest := page + (1 if command == "next" else -1)
			if dest >= 0 and dest < pages:
				if panel == "mine":
					_mine(dest)
				else:
					browse(mode, dest)
		elif command.begins_with("remove_") and panel == "mine":
			deleting = rows[command.trim_prefix("remove_").to_int()]
			message = ""
			panel = "remove"
	game.hud.refresh()


func _mine(index: int) -> void:
	panel = "mine"
	message = ""
	var items: Array = records.values()
	items.sort_custom(func(a,b): return a.score>b.score)
	count = items.size()
	pages = maxi(1, ceili(float(count) / PAGE_SIZE))
	page = clampi(index,0,pages-1)
	rows = items.slice(page*PAGE_SIZE, (page+1)*PAGE_SIZE)


func browse(filter: String, index: int) -> void:
	if filter not in MODES:
		return
	panel = "list"
	mode = filter
	page = index
	rows = []
	pages = 1
	count = 0
	_request("list")


func _post() -> void:
	if not from_results or posted or not game.card.finished():
		return
	if nickname.length() > 12 or letters.search(nickname) == null:
		message = "Enter a first name or nickname using 1 to 12 letters."
		return
	mode = "hard" if game.hard else "normal"
	slot = nickname.to_lower() + "_" + mode
	if not records.has(slot):
		# An editing key is random per name and mode. It never appears in the public list.
		var random := Crypto.new().generate_random_bytes(32)
		if random.size() != 32:
			message = "Couldn’t prepare a post. Your local score is safe."
			return
		records[slot] = {"key":random.hex_encode(), "name":nickname, "mode":mode, "score":0, "id":0}
		# Keep the key even if an acknowledgement is lost.
		_remember()
	_request("post", {"action":"post", "name":nickname, "mode":mode, "key":records[slot].key,
		"score":game.card.total(), "frames":game.card.frames})


func _request(operation: String, data: Dictionary = {}) -> void:
	message = ""
	pending = operation
	var err: int
	if operation == "list":
		err = http.request(endpoint+"?mode="+mode+"&page="+str(page))
	else:
		err = http.request(endpoint, ["Content-Type: text/plain;charset=UTF-8"],
			HTTPClient.METHOD_POST, JSON.stringify(data))
	if err != OK:
		_failure("connection")
	game.hud.refresh()


func _failure(reason: String) -> void:
	var op := pending
	pending = ""
	message = "Can’t reach the leaderboard. Try again when online."
	if op=="post":
		message = "No confirmation. Retry or check Your scores."
	if reason == "name":
		message = "Please choose another first name or nickname."
		if records.has(slot) and records[slot].id == 0:
			records.erase(slot)
			_remember()
	elif reason == "wait":
		message = "Too many requests. Please wait a minute and retry."
	elif reason == "card":
		message = "Couldn’t verify this scorecard. Your local score is safe."
	game.hud.refresh()


func _completed(result: int, status: int, _headers: PackedStringArray, body: PackedByteArray) -> void:
	if pending == "":
		return
	var obj = JSON.parse_string(body.get_string_from_utf8()) if result == HTTPRequest.RESULT_SUCCESS else null
	if typeof(obj) != TYPE_DICTIONARY or status != 200:
		_failure(str(obj.get("error","")) if typeof(obj)==TYPE_DICTIONARY else "")
		return
	if pending == "remove" and obj.get("removed") == true:
		records.erase(str(deleting.name).to_lower()+"_"+str(deleting.mode))
		pending = ""
		game.locker.forget(int(deleting.id))
		deleting = {}
		_remember()
		_mine(page)
		message = "Score removed. Your personal best stays on this device."
		return
	if obj.get("mode") != mode or typeof(obj.get("entries")) != TYPE_ARRAY or obj.entries.size() > PAGE_SIZE:
		_failure("invalid")
		return
	for row in obj.entries:
		if typeof(row) != TYPE_DICTIONARY or typeof(row.get("name")) != TYPE_STRING or row.name.length() > 12 or letters.search(row.name)==null or row.get("mode") not in ["normal","hard"] or not row.has_all(["score","rank","id"]):
			_failure("invalid")
			return
	rows = obj.entries
	page = int(obj.get("page",0))
	pages = maxi(1,int(obj.get("pages",1)))
	count = int(obj.get("count",0))
	message = ""
	if pending=="list" and page==0 and game.locker.pending=="" and mode in ["all",game.locker.mode()]:
		game.locker.refresh()
	if pending == "post":
		var saved = obj.get("saved")
		if typeof(saved) != TYPE_DICTIONARY or not saved.has_all(["id","score","name"]):
			_failure("invalid")
			return
		highlight = int(saved.id)
		records[slot].id = highlight
		records[slot].score = int(saved.score)
		records[slot].name = str(saved.name)
		_remember()
		posted = true
		panel = "list"
		message = "Score posted!" if obj.get("improved",false) else "Your higher or equal score stays on the board."
		for row in rows:
			if int(row.id) == highlight:
				var prize:=str(game.locker.post(records[slot],int(row.rank)))
				message += "    %s rank   #%d" % [mode.capitalize(), int(row.rank)]
				if prize!="":
					message="%s rank   #%d    •    %s in your locker!"%[mode.capitalize(),int(row.rank),prize]
	pending = ""
	game.hud.refresh()
