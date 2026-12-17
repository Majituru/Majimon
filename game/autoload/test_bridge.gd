## TEST-ONLY bridge for an outside tester (debug builds only; user request 17 Dec 2026): with --test-bridge=<port> and
## --save-dir=<folder> the game listens on 127.0.0.1 for one JSON line per command and holds its clock (the scene tree is
## paused) until the tester says "advance"; it reads the game as data and calls the game's own functions.
extends Node

## Protocol version the tester's side checks on "hello".
const VERSION := 1
## Milliseconds the held game sleeps per frame (a fixed-fps game would spin at full CPU while it waits).
const HOLD_SLEEP_MS := 4
## Signals of EventBus the bridge records as events: name -> argument names.
const EVENTS := {
	"run_state_changed": ["state"], "fight_cleared": ["floor"], "floor_cleared": ["floor"],
	"boss_killed": ["floor", "first"], "boss_passed": ["floor"], "run_ended": ["reason", "floor"],
	"card_earned": ["pending"], "card_picked": ["id", "auto"], "shop_offered": ["wares"], "ware_bought": ["id"],
	"chest_dropped": ["pos", "seconds"], "chest_opened": ["pos", "moncoin", "nodecoin"], "floor_overrun": ["floor"],
	"boss_charge": ["what", "pos", "value"], "hero_skill_used": ["id", "seconds"], "class_evolved": ["id", "stars"],
	"fusion_made": ["id", "stars", "discovered"], "node_bought": ["id", "level", "cost"],
	"rebirth_right_earned": ["rights"], "rebirth_done": ["rebirths"], "achievement_unlocked": ["id"],
}
## Events kept between two replies at most (the oldest go first; a long advance through hordes stays small).
const EVENT_LIMIT := 400

var active := false                 # the bridge is listening (debug build + both command-line flags)
var game_t := 0.0                   # game seconds that passed while the bridge let the clock run
var _server := TCPServer.new()
var _peer: StreamPeerTCP = null
var _buf := PackedByteArray()
var _events: Array[Dictionary] = []   # events since the last reply
var _dropped := 0                   # events dropped since the last reply (EVENT_LIMIT)
var _adv: Dictionary = {}           # the advance in progress: {id, left, until, t0, real0}; empty = the game is held
var _stop := ""                     # why the advance in progress must stop ("" = go on)


## Starts listening when the game was started for a tester; a release build or a missing flag leaves the bridge off.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var port := 0
	var scratch := false
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--test-bridge="):
			port = int(a.get_slice("=", 1))
		if a.begins_with("--save-dir="):
			scratch = true
	if port <= 0 or not OS.is_debug_build():
		set_process(false)
		set_physics_process(false)
		return
	if not scratch:   # the player's own save must never be played by a tester
		push_error("test bridge: --save-dir=<folder> is required; the bridge stays off")
		set_process(false)
		set_physics_process(false)
		return
	var err := _server.listen(port, "127.0.0.1")
	if err != OK:
		push_error("test bridge: cannot listen on port %d (error %d)" % [port, err])
		set_process(false)
		set_physics_process(false)
		return
	active = true
	for sig: String in EVENTS:
		_watch(sig, (EVENTS[sig] as Array).size())
	_hold.call_deferred()
	print("TEST BRIDGE listening on 127.0.0.1:%d" % port)


## Records one EventBus signal as an event (a signal's argument count decides the handler).
func _watch(sig: String, n: int) -> void:
	match n:
		1: EventBus.connect(sig, func(a: Variant) -> void: _event(sig, [a]))
		2: EventBus.connect(sig, func(a: Variant, b: Variant) -> void: _event(sig, [a, b]))
		3: EventBus.connect(sig, func(a: Variant, b: Variant, c: Variant) -> void: _event(sig, [a, b, c]))


## Adds an event with the game time it happened at; an event the running advance waits for stops it.
func _event(sig: String, args: Array) -> void:
	var names: Array = EVENTS[sig]
	var e := {"event": sig, "t": snappedf(game_t, 0.001)}
	for i in names.size():
		e[names[i]] = _plain(args[i])
	if sig == "run_state_changed":
		e["state"] = RunManager.State.keys()[int(args[0])]
	_events.append(e)
	if _events.size() > EVENT_LIMIT:
		_events.pop_front()
		_dropped += 1
	if _adv.is_empty() or _stop != "":
		return
	var until: Array = _adv["until"]
	if until.has(sig) or (sig == "run_state_changed" and until.has("state:" + str(e["state"]))):
		_stop = sig if sig != "run_state_changed" else "state:" + str(e["state"])


## Holds the game: the scene tree is paused, so nothing moves (combat, timers, screens) until the next advance.
func _hold() -> void:
	get_tree().paused = true


## Counts the game time of an advance and ends it: its time is up, a waited event came, or the game waits for the player.
func _physics_process(delta: float) -> void:
	if _adv.is_empty() or get_tree().paused:
		return
	game_t += delta
	_adv["left"] = float(_adv["left"]) - delta
	if _stop == "":
		_stop = _blocked()
	if _stop == "" and float(_adv["left"]) <= 0.0:
		_stop = "time"
	if _stop != "":
		_finish_advance()


## Why the game cannot go on without the player ("" = it can): a guide, the Card Pick screen, a pause or the Revive stop.
func _blocked() -> String:
	if RunManager.guide_open:
		return "guide_open"
	if RunManager.card_open:
		return "card_open"
	if RunManager.paused:
		return "paused"
	if RunManager.run != null and RunManager.state == RunManager.State.PREP and RunManager.intro_left <= 0.0 \
			and not RunManager.auto_start_on():
		return "prep"
	return ""


## Ends the advance in progress: holds the game and answers with why it stopped, the events and the new state.
func _finish_advance() -> void:
	_hold()
	var adv := _adv
	_adv = {}
	var real := (Time.get_ticks_usec() - int(adv["real0"])) / 1.0e6
	var out := {"stopped_by": _stop, "elapsed": snappedf(game_t - float(adv["t0"]), 0.001), "real_s": snappedf(real, 0.001)}
	_stop = ""
	_reply(adv["id"], out, true)


## Takes the tester's connection and commands (one JSON object per line); a held game sleeps a little every frame.
func _process(_delta: float) -> void:
	if _server.is_connection_available():
		_peer = _server.take_connection()
		_peer.set_no_delay(true)
		_buf.clear()
	if _peer != null:
		_peer.poll()
		if _peer.get_status() != StreamPeerTCP.STATUS_CONNECTED:
			_peer = null
			if not _adv.is_empty():   # the tester went away mid-advance: the game is held again
				_adv = {}
				_stop = ""
				_hold()
		else:
			var n := _peer.get_available_bytes()
			if n > 0:
				_buf.append_array(_peer.get_data(n)[1])
				_read_lines()
	if _adv.is_empty():
		OS.delay_msec(HOLD_SLEEP_MS)


## Splits the received bytes into lines and runs each complete one.
func _read_lines() -> void:
	while true:
		var at := _buf.find(10)
		if at < 0:
			return
		var line := _buf.slice(0, at).get_string_from_utf8().strip_edges()
		_buf = _buf.slice(at + 1)
		if line == "":
			continue
		var msg: Variant = JSON.parse_string(line)
		if not (msg is Dictionary):
			_send({"id": null, "ok": false, "error": "not a JSON object"})
			continue
		_run(msg)


## Runs one command. Every command but "advance" answers at once; none of them lets game time pass.
func _run(msg: Dictionary) -> void:
	var id: Variant = msg.get("id")
	var cmd := str(msg.get("cmd", ""))
	if not _adv.is_empty():
		_send({"id": id, "ok": false, "error": "an advance is running; wait for its answer"})
		return
	match cmd:
		"hello":
			_reply(id, {"version": VERSION, "godot": Engine.get_version_info()["string"], "save_dir": SaveManager.dir,
				"headless": DisplayServer.get_name() == "headless"}, false)
		"observe":
			_reply(id, {}, true)
		"advance":
			_start_advance(id, msg)
		"act":
			var err := _act(str(msg.get("what", "")))
			if err == "":
				_reply(id, {}, true)
			else:
				_send({"id": id, "ok": false, "error": err})
		"quit":
			_reply(id, {}, false)
			_peer.poll()
			get_tree().paused = false
			get_tree().quit()
		_:
			_send({"id": id, "ok": false, "error": "unknown command: " + cmd})


## Lets the game run for "seconds" of game time (default 1), or until one of the "until" events, or until the game
## waits for the player; "speed" scales the clock of a game that runs in real time (a fixed-fps game runs flat out).
func _start_advance(id: Variant, msg: Dictionary) -> void:
	var until: Array = msg.get("until", []) if msg.get("until") is Array else []
	var speed := clampf(float(msg.get("speed", 1.0)), 0.1, 64.0)
	Engine.time_scale = speed
	Engine.max_physics_steps_per_frame = maxi(8, ceili(speed * 2.0))
	_stop = _blocked()
	_adv = {"id": id, "left": maxf(float(msg.get("seconds", 1.0)), 0.0), "until": until, "t0": game_t,
		"real0": Time.get_ticks_usec()}
	if _stop != "" or float(_adv["left"]) <= 0.0:
		if _stop == "":
			_stop = "time"
		_finish_advance()
		return
	get_tree().paused = false


## Does one thing the player can do right now; returns "" or why it cannot be done. (Step 1: the screens between runs.)
func _act(what: String) -> String:
	var main := get_tree().current_scene
	var screen: Node = null if main == null else main.get("_screen")
	match what:
		"revive":   # Revive button of the Node Tree / Continue of the menu: a new profile gets the Prologue first
			if RunManager.run != null and RunManager.state != RunManager.State.END and RunManager.state != RunManager.State.IDLE:
				return "a run is being played"
			main.call("revive")
		"start_floor":   # Start Floor button of the Revive stop
			if RunManager.run == null or RunManager.state != RunManager.State.PREP:
				return "the run is not at the Revive stop"
			RunManager.leave_prep()
		"next":   # a click on a cutscene panel or on the run end banner
			if screen != null and screen.has_method("_advance"):
				screen.call("_advance")
			elif _banner() != null:
				_banner().call("skip")
			else:
				return "nothing to click through on this screen"
		"continue":   # the button that closes a screen between runs (Summary, cutscene, Rebirth...)
			if screen == null or not screen.has_signal("finished") or _screen_name() == "realm":
				return "this screen has no way on"
			screen.emit_signal("finished")
		_:
			return "unknown action: " + what
	return ""


## The run end banner while it is up (null otherwise).
func _banner() -> Node:
	for n: Node in get_tree().get_nodes_in_group("run_end_banner"):
		return n
	var main := get_tree().current_scene
	var screen: Node = null if main == null else main.get("_screen")
	if screen == null:
		return null
	for c: Node in screen.find_children("*", "Control", true, false):
		var s: Script = c.get_script()
		if s != null and s.resource_path.get_file() == "run_end_banner.gd":
			return c
	return null


## Name of the screen the player is on: the file name of its script ("main_menu", "realm", "node_tree_screen"...).
func _screen_name() -> String:
	var main := get_tree().current_scene
	var screen: Node = null if main == null else main.get("_screen")
	if screen == null or screen.get_script() == null:
		return ""
	return (screen.get_script() as Script).resource_path.get_file().get_basename()


## Answers a command: its own fields, the events since the last answer and (with_state) what the player sees now.
func _reply(id: Variant, out: Dictionary, with_state: bool) -> void:
	out["id"] = id
	out["ok"] = true
	out["t"] = snappedf(game_t, 0.001)
	if with_state:
		out["events"] = _events.duplicate()
		if _dropped > 0:
			out["events_dropped"] = _dropped
		_events.clear()
		_dropped = 0
		out["state"] = observe()
	_send(out)


## Sends one JSON line to the tester.
func _send(out: Dictionary) -> void:
	if _peer == null:
		return
	_peer.put_data((JSON.stringify(out) + "\n").to_utf8_buffer())


## What the player sees now, as data: the screen, what holds the game, the run and the profile.
func observe() -> Dictionary:
	var d := {
		"screen": _screen_name(),
		"waits_for": _blocked(),
		"banner": _banner() != null,
		"profile": {
			"nodecoin": Profile.nodecoin, "mutatecoin": Profile.mutatecoin, "rebirthcoin": Profile.rebirthcoin,
			"rebirths": Profile.rebirths, "runs": Profile.runs, "best_floor": Profile.best_floor,
			"record_boss": 0 if Profile.boss_killed_cycle.is_empty() else int(Profile.boss_killed_cycle.max()),
			"resolve": Profile.resolve, "start_floor": Profile.start_floor, "nodes": Profile.nodes.duplicate(),
			"prologue_done": Profile.prologue_done,
		},
	}
	var run := RunManager.run
	if run == null:
		d["run"] = null
		return d
	var roles := {}
	var boss: Variant = null
	for e: Dictionary in RunManager.combat.enemies:
		if bool(e.get("boss", false)):
			boss = {"hp": e["hp"], "max_hp": e["max_hp"]}
		else:
			roles[e["role"]] = int(roles.get(e["role"], 0)) + 1
	d["run"] = {
		"state": RunManager.State.keys()[RunManager.state], "zone": RunManager.Zone.keys()[RunManager.zone],
		"floor": run.floor_num, "start_floor": run.start_floor, "time": snappedf(run.time, 0.01),
		"hp": run.hero_hp, "max_hp": run.max_hp, "stamina": snappedf(run.stamina, 0.01), "max_stamina": run.max_stamina,
		"stamina_drain_per_s": snappedf(RunManager.stamina_drain_per_s(), 0.001) if RunManager.stamina_draining() else 0.0,
		"moncoin": run.moncoin, "kills": run.kills, "nodecoin_earned": run.nc_earned,
		"creatures_left": RunManager.creatures_left(), "enemies": roles, "boss": boss,
		"boss_charging_s": snappedf(RunManager.charge_left, 0.01), "chests": RunManager.chests.size(),
		"cards_waiting": run.pending_cards(), "shop": run.shop.get("wares", []),
		"army": run.base.duplicate(), "evolved": run.evo_stars.duplicate(), "fusions": run.fusions.keys(),
		"upgrades": run.upg.duplicate(), "cards": run.cards.duplicate(), "wares": run.wares.duplicate(),
		"ended": str(run.death_reason),
	}
	return d


## Turns a signal argument into something JSON can carry.
func _plain(v: Variant) -> Variant:
	if v is Vector2:
		return [snappedf((v as Vector2).x, 0.1), snappedf((v as Vector2).y, 0.1)]
	if v is StringName:
		return str(v)
	if v is float:
		return snappedf(v, 0.001) if absf(v) < 1.0e9 else v
	return v
