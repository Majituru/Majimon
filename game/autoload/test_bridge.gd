## TEST-ONLY bridge for an outside tester (debug builds only; user request 17 Dec 2026): with --test-bridge=<port> and
## --save-dir=<folder> the game listens on 127.0.0.1 for one JSON line per command and holds its clock (the scene tree is
## paused) until the tester says "advance"; it reads the game as data, does what the player's buttons do, plays the
## hand (clicks, weak point, chests, skills) at a human's pace while the clock runs, and shows the screen itself: the
## buttons and texts on it, a real mouse click / key press, a picture.
extends Node

## Protocol version the tester's side checks on "hello".
const VERSION := 3
## Milliseconds the held game sleeps per frame (a fixed-fps game would spin at full CPU while it waits).
const HOLD_SLEEP_MS := 4
## Physics steps an advance always runs before it may stop because the game waits for the player (a guide closes on
## its own frame once the player has done what it shows).
const BLOCK_GRACE_STEPS := 3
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
## The hand when the tester has set nothing: it does not click, break charges, open chests or press skills.
const HANDS_OFF := {"cps": 0.0, "jitter": 0.1, "miss": 0.0, "weak": [], "weak_miss": 0.0, "chest": [], "skills": {},
	"skill_delay": [0.3, 1.0]}
## World pixels a missed click lands away from its target (a random pick in this range, any direction).
const MISS_PX := Vector2(45.0, 110.0)
## Auto strip switches: automation key -> the Node (or Rebirth node) that unlocks it (right_panel.gd AUTO).
const AUTO_KEYS := {"strike": "auto_strike", "upgrades": "auto_upgrade", "units": "rb_auto_recruit",
	"cards": "auto_pick_cards", "wave": "auto_wave_start"}

## Physics steps a second of the game at normal speed (project setting; "speed" multiplies it).
const STEP_HZ := 60
## Controls one "ui" answer lists at most (the rest are counted).
const UI_LIMIT := 250
## Width in pixels a screenshot is scaled down to when the window is wider.
const SHOT_WIDTH := 1280
## Real seconds the ring that shows where the tester clicked stays on screen.
const MARK_S := 0.7

var active := false                 # the bridge is listening (debug build + both command-line flags)
var game_t := 0.0                   # game seconds that passed while the bridge let the clock run
var hands: Dictionary = HANDS_OFF.duplicate(true)   # the hand model in use (the "hands" command sets it)
var _server := TCPServer.new()
var _peer: StreamPeerTCP = null
var _buf := PackedByteArray()
var _events: Array[Dictionary] = []   # events since the last reply
var _dropped := 0                   # events dropped since the last reply (EVENT_LIMIT)
var _adv: Dictionary = {}           # the advance in progress: {id, left, until, t0, real0, steps, real_limit}; empty = the game is held
var brief := false                  # answers carry the short state (_brief_state) instead of the full one; "observe" is always full
var _busy := false                  # an answer is being prepared over a few frames (settle, screenshot): commands wait
var _stop := ""                     # why the advance in progress must stop ("" = go on)
var _rng := RandomNumberGenerator.new()   # the hand's own stream: the game's random streams are untouched
var _click_wait := 0.0              # seconds until the hand's next click is due
var _weak_wait := -1.0              # seconds until the weak point click of the current charge (-1: none planned, INF: done / missed)
var _chest_plans: Array[Dictionary] = []   # chests the hand has seen: {pos, wait}
var _skill_wait: Dictionary = {}    # skill id -> seconds until the hand presses it (planned when it became usable)
var _mark: Node2D = null            # the ring drawn where the tester's last screen click landed (a watcher sees the click)
var _mark_at := Vector2.ZERO        # screen point of that click
var _mark_t0 := -1                  # real time of that click in milliseconds (-1 = no ring)
var _hand_stats := {"clicks": 0, "misses": 0, "weak_hit": 0, "weak_skipped": 0, "chests": 0, "skills": 0}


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
	_rng.seed = 1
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


## Counts the game time of an advance, plays the hand, and ends the advance: its time is up, a waited event came, a
## waited condition holds, or the game waits for the player.
func _physics_process(delta: float) -> void:
	if _adv.is_empty() or get_tree().paused or _busy:
		return
	game_t += delta
	_adv["left"] = float(_adv["left"]) - delta
	_adv["steps"] = int(_adv["steps"]) + 1
	_hand_tick(delta)
	if _stop == "" and int(_adv["steps"]) >= BLOCK_GRACE_STEPS:
		_stop = _blocked()
	if _stop == "":
		_stop = _condition(_adv["until"])
	if _stop == "" and float(_adv["left"]) <= 0.0:
		_stop = "time"
	if _stop == "" and (Time.get_ticks_usec() - int(_adv["real0"])) / 1.0e6 >= float(_adv["real_limit"]):
		_stop = "real_limit"   # the tester's own call must not wait too long; it just advances again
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


## The first condition of an advance's "until" list that holds now ("" = none): "can_buy" (the cheapest purchase of
## the run is affordable), "hp<0.4" (hero HP below that share of Max HP), "moncoin>=500".
func _condition(until: Array) -> String:
	var run := RunManager.run
	if run == null or RunManager.state == RunManager.State.END:
		return ""
	for u: Variant in until:
		var s := str(u)
		if s == "can_buy" and Formulas.can_afford(run.moncoin, Spending.cheapest_price(run)):
			return s
		if s.begins_with("hp<") and run.max_hp > 0.0 and run.hero_hp / run.max_hp < float(s.trim_prefix("hp<")):
			return s
		if s.begins_with("moncoin>=") and run.moncoin >= float(s.trim_prefix("moncoin>=")):
			return s
	return ""


## Ends the advance in progress: holds the game and answers with why it stopped, the events and the new state.
func _finish_advance() -> void:
	_hold()
	var adv := _adv
	var real := (Time.get_ticks_usec() - int(adv["real0"])) / 1.0e6
	var out := {"stopped_by": _stop, "elapsed": snappedf(game_t - float(adv["t0"]), 0.001), "real_s": snappedf(real, 0.001)}
	await _settle()
	_adv = {}
	_stop = ""
	_reply(adv["id"], out, true)


## Lets the screen catch up with the game without letting game time pass: two frames run with the clock at zero and the run not stepping (no
## physics step, timers stand still), so buttons and texts show the state the answer reports; then the game is held again.
func _settle() -> void:
	_busy = true
	var scale := Engine.time_scale
	Engine.time_scale = 0.0
	RunManager.set_physics_process(false)   # the run steps a fixed 1/60 s whatever the clock says: it must not step here
	get_tree().paused = false
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().paused = true
	RunManager.set_physics_process(true)
	Engine.time_scale = scale
	_busy = false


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
	if _mark != null and _mark_t0 >= 0:
		_mark.queue_redraw()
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
			_send({"req": null, "ok": false, "error": "not a JSON object"})
			continue
		_run(msg)


## Runs one command. Every command but "advance" answers at once or a frame later; none of them lets game time pass.
func _run(msg: Dictionary) -> void:
	var id: Variant = msg.get("req")
	var cmd := str(msg.get("cmd", ""))
	if not _adv.is_empty() or _busy:
		_send({"req": id, "ok": false, "error": "an advance is running; wait for its answer"})
		return
	match cmd:
		"hello":
			_reply(id, {"version": VERSION, "godot": Engine.get_version_info()["string"], "save_dir": SaveManager.dir,
				"headless": DisplayServer.get_name() == "headless"}, false)
		"observe":
			var was_brief := brief
			brief = false
			_reply(id, {}, true)
			brief = was_brief
		"advance":
			_start_advance(id, msg)
		"hands":
			var herr := _set_hands(msg)
			if herr == "":
				_reply(id, {"hands": hands, "hand_stats": _hand_stats}, false)
			else:
				_send({"req": id, "ok": false, "error": herr})
		"act":
			var out := {}
			var err := _act(str(msg.get("what", "")), msg, out)
			if err == "":
				await _settle()
				_reply(id, out, true)
			else:
				_send({"req": id, "ok": false, "error": err})
		"ui":
			_reply(id, _ui(msg), false)
		"ui_click":
			_ui_click(id, msg)
		"ui_key":
			_ui_key(id, msg)
		"screenshot":
			_screenshot(id, msg)
		"quit":
			_reply(id, {}, false)
			_peer.poll()
			get_tree().paused = false
			get_tree().quit()
		_:
			_send({"req": id, "ok": false, "error": "unknown command: " + cmd})


## Lets the game run for "seconds" of game time (default 1), or until one of the "until" events or conditions, or until
## the game waits for the player; "speed" scales the clock of a game that runs in real time (a fixed-fps game runs flat out).
## "real_limit" (default 60) ends it after that many real seconds ("real_limit"), so the tester's call never hangs.
func _start_advance(id: Variant, msg: Dictionary) -> void:
	var until: Array = msg.get("until", []) if msg.get("until") is Array else []
	var speed := clampf(float(msg.get("speed", 1.0)), 0.1, 64.0)
	Engine.time_scale = speed   # the game steps a fixed 1/60 s: more steps a second, each still 1/60 s of game time
	Engine.physics_ticks_per_second = maxi(1, roundi(STEP_HZ * speed))
	Engine.max_physics_steps_per_frame = maxi(8, ceili(speed * 2.0))
	_adv = {"id": id, "left": maxf(float(msg.get("seconds", 1.0)), 0.0), "until": until, "t0": game_t,
		"real0": Time.get_ticks_usec(), "steps": 0, "real_limit": clampf(float(msg.get("real_limit", 60.0)), 1.0, 600.0)}
	_stop = _condition(until)
	if _stop != "" or float(_adv["left"]) <= 0.0:
		if _stop == "":
			_stop = "time"
		_finish_advance()
		return
	get_tree().paused = false


# --- The hand -----------------------------------------------------------------------------------------------------

## Sets the hand model (only the given fields change; "off": true resets it): cps (clicks a second on the monster
## nearest the hero), jitter, miss (share of clicks that land beside the target), weak ([min, max] seconds to click a
## Boss weak point; [] = never), weak_miss (share of charges the hand does not break), chest ([min, max] seconds to
## open a chest; [] = never), skills ({id: "ready" | "boss" | "hp<0.5" | "off"}), skill_delay, seed.
func _set_hands(msg: Dictionary) -> String:
	if bool(msg.get("off", false)):
		hands = HANDS_OFF.duplicate(true)
	for k: String in ["cps", "jitter", "miss", "weak_miss"]:
		if msg.has(k):
			hands[k] = maxf(0.0, float(msg[k]))
	for k: String in ["weak", "chest", "skill_delay"]:
		if msg.has(k):
			var r: Variant = msg[k]
			if not (r is Array) or ((r as Array).size() != 0 and (r as Array).size() != 2):
				return "%s must be [] or [min, max] seconds" % k
			hands[k] = r
	if msg.has("skills"):
		if not (msg["skills"] is Dictionary):
			return "skills must be {id: mode}"
		for sid: String in msg["skills"]:
			if not HeroSkills.IDS.has(sid):
				return "unknown skill: " + sid
		hands["skills"] = msg["skills"]
	if msg.has("seed"):
		_rng.seed = int(msg["seed"])
	if float(hands["cps"]) > float(GameData.P["mouse_click_cap_cps"]):
		return "cps is above the game's click cap (%s)" % str(GameData.P["mouse_click_cap_cps"])
	return ""


## A random pick in a [min, max] range.
func _pick(r: Array) -> float:
	return _rng.randf_range(float(r[0]), float(r[1]))


## Plays the hand for one step of game time: the weak point, chests, skills, then one click when its pause is over.
## Every click goes through the world view's own click handler, like a real click (TestClicker._send).
func _hand_tick(dt: float) -> void:
	var run := RunManager.run
	if run == null or RunManager.paused or RunManager.card_open or RunManager.guide_open:
		return
	var world: Node2D = TestClicker.world_view()
	if world == null:
		return
	_hand_weak(dt, world)
	_hand_chests(dt, world)
	_hand_skills(dt)
	var cps := float(hands["cps"])
	if cps <= 0.0:
		return
	_click_wait -= dt
	if _click_wait > 0.0 or RunManager.click_cd > 1.0e-6:
		return
	var at: Vector2 = TestClicker.target()
	if not at.is_finite():
		_click_wait = maxf(_click_wait, 0.0)   # waits for a monster without saving clicks up
		return
	if _rng.randf() < float(hands["miss"]):
		at += Vector2.from_angle(_rng.randf() * TAU) * _rng.randf_range(MISS_PX.x, MISS_PX.y)
		_hand_stats["misses"] += 1
	TestClicker._send(world, at)
	_hand_stats["clicks"] += 1
	var j := float(hands["jitter"])
	_click_wait = maxf(_click_wait + (1.0 / cps) * (1.0 + _rng.randf_range(-j, j)), -0.5 / cps)


## The Boss weak point: a charge that starts gets one click after the hand's reaction time, unless the hand misses it.
func _hand_weak(dt: float, world: Node2D) -> void:
	if RunManager.charge_left <= 0.0:
		_weak_wait = -1.0
		return
	var r: Array = hands["weak"]
	if r.is_empty() or _weak_wait == INF:
		return
	if _weak_wait < 0.0:
		if _rng.randf() < float(hands["weak_miss"]):
			_weak_wait = INF
			_hand_stats["weak_skipped"] += 1
		else:
			_weak_wait = _pick(r)
		return
	_weak_wait -= dt
	if _weak_wait > 0.0:
		return
	_weak_wait = INF
	TestClicker._send(world, RunManager.weak_at)
	_hand_stats["weak_hit"] += 1


## Chests: each chest the hand sees gets one click after the hand's reaction time.
func _hand_chests(dt: float, world: Node2D) -> void:
	var r: Array = hands["chest"]
	if r.is_empty():
		_chest_plans.clear()
		return
	var live: Array[Vector2] = []
	for c: Dictionary in RunManager.chests:
		live.append(c["pos"])
	for i in range(_chest_plans.size() - 1, -1, -1):
		if not live.has(_chest_plans[i]["pos"]):
			_chest_plans.remove_at(i)
	for p: Vector2 in live:
		var known := false
		for plan: Dictionary in _chest_plans:
			known = known or plan["pos"] == p
		if not known:
			_chest_plans.append({"pos": p, "wait": _pick(r)})
	for plan: Dictionary in _chest_plans:
		if float(plan["wait"]) == INF:
			continue
		plan["wait"] = float(plan["wait"]) - dt
		if float(plan["wait"]) <= 0.0:
			plan["wait"] = INF
			TestClicker._send(world, plan["pos"])
			_hand_stats["chests"] += 1


## Skills: a skill whose mode holds ("ready": whenever it can be used in a fight, "boss": in a Boss fight,
## "hp<x": hero HP below that share) is pressed after the hand's reaction time.
func _hand_skills(dt: float) -> void:
	var modes: Dictionary = hands["skills"]
	for sid: String in modes:
		var mode := str(modes[sid])
		var st := RunManager.state
		var fighting := st == RunManager.State.FIGHT or st == RunManager.State.BOSS
		var want := fighting and RunManager.skill_usable(sid) and not RunManager.combat.active().is_empty()
		if want and mode == "boss":
			want = st == RunManager.State.BOSS
		elif want and mode.begins_with("hp<"):
			want = RunManager.run.hero_hp / maxf(1.0, RunManager.run.max_hp) < float(mode.trim_prefix("hp<"))
		elif mode != "ready" and mode != "boss":
			want = false
		if not want:
			_skill_wait.erase(sid)
			continue
		if not _skill_wait.has(sid):
			_skill_wait[sid] = _pick(hands["skill_delay"])
			continue
		_skill_wait[sid] = float(_skill_wait[sid]) - dt
		if float(_skill_wait[sid]) <= 0.0:
			_skill_wait.erase(sid)
			if RunManager.use_skill(sid):
				_hand_stats["skills"] += 1


# --- What the player does -----------------------------------------------------------------------------------------

## Does one thing the player can do right now, through the function its button calls; returns "" or why it cannot be
## done. `out` takes what the action shows the player (a card offer).
func _act(what: String, msg: Dictionary, out: Dictionary) -> String:
	var main := get_tree().current_scene
	var screen := _screen()
	var run := RunManager.run
	var in_run := run != null and RunManager.state != RunManager.State.END and RunManager.state != RunManager.State.IDLE
	match what:
		# --- between runs ---
		"revive":   # Revive button of the Node Tree / Continue of the menu: a new profile gets the Prologue first
			if in_run:
				return "a run is being played"
			if _screen_name() == "summary" and not _clickable("ui.summary.revive"):
				return "the Summary's buttons are not active yet (click guard); advance a little"
			main.call("revive")
		"next":   # a click on a cutscene panel or on the run end banner
			if screen != null and screen.has_method("_advance"):
				screen.call("_advance")
			elif _banner() != null:
				_banner().call("skip")
			else:
				return "nothing to click through on this screen"
		"continue":   # the button that closes a screen between runs (Summary, cutscene, Rebirth...)
			if screen == null or _screen_name() == "realm":
				return "this screen has no way on"
			if screen.has_signal("upgrade_pressed"):   # the Summary's Node Tree button
				if not _clickable("ui.summary.upgrade"):
					return "the Summary's buttons are not active yet (click guard); advance a little"
				screen.emit_signal("upgrade_pressed")
			elif screen.has_signal("finished"):
				screen.emit_signal("finished")
			else:
				return "this screen has no way on"
		"buy_node":
			var nid := str(msg.get("id", ""))
			if _screen_name() != "node_tree_screen":
				return "Nodes are bought on the Node Tree (screen: %s)" % _screen_name()
			if not GameData.node_by_id.has(nid):
				return "unknown node: " + nid
			var n := maxi(1, int(msg.get("n", 1)))
			for i in n:
				if not Profile.buy_node(nid):
					return "cannot buy %s%s" % [nid, "" if i == 0 else " (bought %d of %d)" % [i, n]]
		"respec":
			if _screen_name() != "node_tree_screen":
				return "respec is on the Node Tree"
			Profile.respec()
		"set_start_floor":
			var f := int(msg.get("floor", 0))
			if _screen_name() != "node_tree_screen":
				return "the start floor is chosen on the Node Tree"
			if f != 0 and not RunManager.start_floors().has(f):
				return "not a start floor; choices: %s" % str(RunManager.start_floors())
			Profile.start_floor = f
			SaveManager.request_save()
		"rebirth":
			if _screen_name() != "rebirth_screen" or not Profile.rebirth_ready():
				return "no Rebirth waits on this screen"
			screen.call("_on_rebirth")
		"buy_rb":
			if _screen_name() != "rebirth_screen":
				return "Rebirth nodes are bought on the Rebirth screen"
			if not Profile.buy_rb(str(msg.get("id", ""))):
				return "cannot buy that Rebirth node"
		"open_rebirth":
			if in_run:
				return "a run is being played"
			main.call("show_rebirth")
		"open_nodes":
			if in_run:
				return "a run is being played"
			main.call("show_nodes")
		# --- in a run ---
		"start_floor":   # Start Floor button of the Revive stop
			if run == null or RunManager.state != RunManager.State.PREP:
				return "the run is not at the Revive stop"
			RunManager.leave_prep()
		"distribute":   # Auto-distribute button of the Revive stop; in a fight: the same cheapest-first buying by hand
			if not in_run:
				return "no run"
			if not Spending.distribute(run):
				return "nothing affordable"
		"set_brief":   # tester's own switch: short state in answers
			brief = bool(msg.get("on", true))
		"buy_upgrade":
			var line := str(msg.get("line", ""))
			if not in_run:
				return "no run"
			if not _lines(run).has(line):
				return "that row is not on the panel; rows: %s" % str(_lines(run))
			var mode := int(msg.get("mode", 1))
			if not Spending.buy_upgrade(run, line, Spending.amount(run, line, mode)) \
					and not (mode < 0 and Spending.buy_upgrade(run, line, 1)):
				return "cannot afford %s" % line
		"buy_unit":
			var cid := str(msg.get("class", ""))
			if not in_run:
				return "no run"
			if not GameData.class_by_id.has(cid) or not Profile.class_unlocked(cid):
				return "that class is not unlocked"
			if not Spending.buy_units(run, cid, int(msg.get("mode", 1))):
				return "cannot afford a %s" % cid
		"evolve":
			var ecid := str(msg.get("class", ""))
			if not in_run or not GameData.class_by_id.has(ecid):
				return "no run or unknown class"
			if not Spending.evolve(run, ecid):
				return "cannot Evolve %s now" % ecid
		"fuse":
			if not in_run or not FusionTable.fuse(run, str(msg.get("id", ""))):
				return "cannot fuse that now"
		"open_cards":   # Select Card: the offer of the oldest waiting right is made on first look
			if not in_run or run.pending_cards() == 0:
				return "no card right waits"
			out["offer"] = _cards(RunManager.card_offer())
			out["rerolls_left"] = run.rerolls_left
		"pick_card":
			var card := str(msg.get("id", ""))
			if not in_run or not run.offer.has(card):
				return "that card is not on offer (open_cards first)"
			RunManager.pick_card(card)
		"reroll_cards":
			if not in_run or run.rerolls_left <= 0 or run.offer.is_empty() or run.double_left:
				return "no reroll"
			RunManager.reroll_cards()
			out["offer"] = _cards(run.offer)
		"buy_ware":
			if not in_run or not Spending.buy_ware(run, str(msg.get("id", ""))):
				return "cannot buy that ware"
		"skill":
			if not RunManager.use_skill(str(msg.get("id", ""))):
				return "that skill cannot be used now"
		"click":   # one left click at a world point (a chosen target: the Back Row, a chest)
			var world: Node2D = TestClicker.world_view()
			if world == null or not in_run:
				return "no field to click"
			TestClicker._send(world, Vector2(float(msg.get("x", 0.0)), float(msg.get("y", 0.0))))
		"retreat":
			if not in_run:
				return "no run"
			RunManager.retreat()
		"set_auto":
			var key := str(msg.get("key", ""))
			if not AUTO_KEYS.has(key):
				return "unknown Auto switch; keys: %s" % str(AUTO_KEYS.keys())
			if not _auto_unlocked(key):
				return "that Auto switch is locked"
			var on := bool(msg.get("on", true))
			if key == "strike":
				if bool(Profile.automation.get("strike", true)) != on:
					RunManager.toggle_auto_strike()
			else:
				Profile.automation[key] = on
				SaveManager.request_save()
				if key == "cards" and on:
					RunManager.auto_pick_cards()
		"set_buy_mode":
			var bm := int(msg.get("mode", 1))
			if not [1, 10, -1].has(bm):
				return "mode is 1, 10 or -1 (Max)"
			Profile.buy_mode = bm
		"close_guide":   # the guide's Skip / OK button
			var g := _guide()
			if g == null:
				return "no guide is open"
			g.call("close")
		"set_guides":   # Settings: guides on / off
			Profile.settings["guides"] = bool(msg.get("on", true))
			SaveManager.request_save()
		_:
			return "unknown action: " + what
	return ""


## The current screen of the root scene (null before the first one).
func _screen() -> Node:
	var main := get_tree().current_scene
	return null if main == null else main.get("_screen") as Node


## The first node under the current screen whose script file is `file` (null when none).
func _find(file: String) -> Node:
	var screen := _screen()
	if screen == null:
		return null
	for c: Node in screen.find_children("*", "", true, false):
		var s: Script = c.get_script()
		if s != null and s.resource_path.get_file() == file:
			return c
	return null


## A button of the current screen with this text key is visible and enabled (a player could click it now).
func _clickable(text_key: String) -> bool:
	var screen := _screen()
	if screen == null:
		return false
	for c: Node in screen.find_children("*", "Button", true, false):
		var b := c as Button
		if b.text == tr(text_key) and b.is_visible_in_tree() and not b.disabled:
			return true
	return false


## The run end banner while it is up (null otherwise).
func _banner() -> Node:
	return _find("run_end_banner.gd")


## The open guide (null when none).
func _guide() -> Node:
	return _find("guide_layer.gd") if RunManager.guide_open else null


## Name of the screen the player is on: the file name of its script ("main_menu", "realm", "node_tree_screen"...).
func _screen_name() -> String:
	var screen := _screen()
	if screen == null or screen.get_script() == null:
		return ""
	return (screen.get_script() as Script).resource_path.get_file().get_basename()


## Upgrade rows the right panel shows in this run.
func _lines(run: RunState) -> Array[String]:
	var out: Array[String] = []
	out.assign(Spending.ALWAYS_LINES)
	out.append_array(Spending.class_lines(run))
	return out


## An Auto strip switch is unlocked (its Node or Rebirth node is owned).
func _auto_unlocked(key: String) -> bool:
	var id: String = AUTO_KEYS[key]
	return Profile.has_rb(id) if id.begins_with("rb_") else Profile.node_level(id) > 0


## Cards of an offer as the Card Pick screen shows them.
func _cards(ids: Array) -> Array:
	var out := []
	for id: String in ids:
		var c: Dictionary = GameData.card_by_id[id]
		out.append({"id": id, "name": c["name"], "rarity": c["rarity"], "effects": c["effects"],
			"stacks": int(RunManager.run.cards.get(id, 0)), "max_stack": c["max_stack"]})
	return out


## Answers a command: its own fields, the events since the last answer and (with_state) what the player sees now.
func _reply(id: Variant, out: Dictionary, with_state: bool) -> void:
	out["req"] = id
	out["ok"] = true
	out["t"] = snappedf(game_t, 0.001)
	if with_state:
		out["events"] = _events.duplicate()
		if _dropped > 0:
			out["events_dropped"] = _dropped
		_events.clear()
		_dropped = 0
		out["state"] = _brief_state() if brief else observe()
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
			"buy_mode": Profile.buy_mode, "rebirth_rights": Profile.rebirth_rights(),
		},
	}
	var g := _guide()
	if g != null:
		d["guide"] = {"id": g.get("id"), "text": g.call("text", str(g.get("id")))}
	var run := RunManager.run
	var in_run := run != null and RunManager.state != RunManager.State.END and RunManager.state != RunManager.State.IDLE
	if not in_run:
		d["node_tree"] = _node_tree()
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
		"cards_waiting": run.pending_cards(), "card_offer": _cards(run.offer),
		"army": run.base.duplicate(), "evolved": run.evo_stars.duplicate(), "fusions": run.fusions.keys(),
		"cards": run.cards.duplicate(), "wares": run.wares.duplicate(),
		"ended": str(run.death_reason),
	}
	if in_run:
		(d["run"] as Dictionary).merge(_panel(run))
	return d


## The short state: what a tester needs between two decisions (the full one comes with "observe").
func _brief_state() -> Dictionary:
	var d := {"screen": _screen_name(), "waits_for": _blocked(), "nodecoin": Profile.nodecoin, "mutatecoin": Profile.mutatecoin,
		"runs": Profile.runs, "resolve": Profile.resolve,
		"record_boss": 0 if Profile.boss_killed_cycle.is_empty() else int(Profile.boss_killed_cycle.max())}
	var g := _guide()
	if g != null:
		d["guide"] = str(g.get("id"))
	var run := RunManager.run
	if run == null:
		return d
	var army := {}
	for cid: String in run.base:
		if int(run.base[cid]) > 0 or int(run.evo_stars[cid]) > 0:
			army[cid] = [int(run.base[cid]), int(run.evo_stars[cid])]
	var boss: Variant = null
	for e: Dictionary in RunManager.combat.enemies:
		if bool(e.get("boss", false)):
			boss = [e["hp"], e["max_hp"]]
	d["run"] = {"state": RunManager.State.keys()[RunManager.state], "floor": run.floor_num, "time": snappedf(run.time, 0.1),
		"hp": [run.hero_hp, run.max_hp], "stamina": [snappedf(run.stamina, 0.1), run.max_stamina], "moncoin": run.moncoin,
		"kills": run.kills, "nc_earned": run.nc_earned, "left": RunManager.creatures_left(), "boss": boss,
		"cards_waiting": run.pending_cards(), "shop": run.shop.get("wares", []), "army": army, "ended": str(run.death_reason)}
	return d


## The right panel, the Merchant, the skill bar and the Auto strip as data: every row with its price and whether the
## MonCoin is enough.
func _panel(run: RunState) -> Dictionary:
	var rows := []
	for line: String in _lines(run):
		var cost := Spending.price(run, line, 1)
		rows.append({"line": line, "level": run.level(line), "price": cost,
			"can_buy": Formulas.can_afford(run.moncoin, cost), "over_cap": Spending.over_cap(run, line)})
	var units := []
	for c: Dictionary in GameData.classes:
		var cid: String = c["id"]
		if not Profile.class_unlocked(cid):
			continue
		var cost := Spending.unit_price(run, cid)
		var u := {"class": cid, "units": int(run.base[cid]), "stars": int(run.evo_stars[cid]), "price": cost,
			"can_buy": Formulas.can_afford(run.moncoin, cost)}
		if Profile.evolve_unlocked(cid):
			u["evolve_need"] = Spending.evolve_req()
			u["evolve_fee"] = Spending.evolve_fee(run, cid)
			u["can_evolve"] = Spending.evolve_ready(run, cid) and Formulas.can_afford(run.moncoin, Spending.evolve_fee(run, cid))
		units.append(u)
	var shop := []
	for wid: String in run.shop.get("wares", []):
		var w: Dictionary = GameData.ware_by_id[wid]
		var cost := Spending.ware_price(run, wid)
		shop.append({"id": wid, "name": w["name"], "stats": w["stats"], "price": cost,
			"can_buy": Formulas.can_afford(run.moncoin, cost)})
	var skills := {}
	for sid: String in HeroSkills.IDS:
		if HeroSkills.unlocked(sid):
			skills[sid] = {"usable": RunManager.skill_usable(sid), "cooldown_s": snappedf(float(RunManager.skills.cd[sid]), 0.1)}
	var auto := {}
	for key: String in AUTO_KEYS:
		if _auto_unlocked(key):
			auto[key] = bool(Profile.automation.get(key, false))
	return {"upgrades": rows, "units": units, "shop": shop, "skills": skills, "auto": auto,
		"mouse_single_target": RunManager.mouse_single()}


## The Node Tree as the player sees it between runs: Nodes that can be bought now, and the next ones the coins do not
## reach yet (their parent is owned), cheapest first.
func _node_tree() -> Dictionary:
	var can := []
	var short := []
	for n: Dictionary in GameData.nodes:
		var id: String = n["id"]
		var cost := Profile.node_next_cost(id)
		if cost < 0.0 or Profile.rebirths < int(n.get("req_rebirth", 0)) or Profile.node_barred_by(id) != "" \
				or not Profile.node_parent_ok(id):
			continue
		var row := {"id": id, "name": n["name"], "branch": n["branch"], "level": Profile.node_level(id),
			"max_lv": n["max_lv"], "cost": cost, "currency": n["currency"], "effects": n["effects"], "unlocks": n.get("unlocks", [])}
		if Profile.can_buy_node(id):
			can.append(row)
		else:
			short.append(row)
	var by_cost := func(a: Dictionary, b: Dictionary) -> bool: return float(a["cost"]) < float(b["cost"])
	can.sort_custom(by_cost)
	short.sort_custom(by_cost)
	return {"can_buy": can, "too_expensive": short.slice(0, 12), "start_floors": RunManager.start_floors()}


# --- The screen ---------------------------------------------------------------------------------------------------

## The buttons and texts a player sees now: kind, text, rect [x, y, w, h] in screen pixels (1280x720) and what is wrong
## with it (disabled, cut_off by the screen edge, clipped text, raw_key = a text key shown untranslated). "kind":
## buttons | labels | all; "contains": only rows whose text has it; "all": also rows that lie outside the screen.
func _ui(msg: Dictionary) -> Dictionary:
	var kind := str(msg.get("kind", "all"))
	var has := str(msg.get("contains", "")).to_lower()
	var every := bool(msg.get("all", false))
	var view := get_viewport().get_visible_rect()
	var rows := []
	var more := 0
	for c: Node in get_tree().root.find_children("*", "Control", true, false):
		var row := _ui_row(c as Control, view, every)
		if row.is_empty() or (kind == "buttons" and row["kind"] != "button") or (kind == "labels" and row["kind"] != "label"):
			continue
		if has != "" and not str(row["text"]).to_lower().contains(has):
			continue
		if rows.size() >= UI_LIMIT:
			more += 1
		else:
			rows.append(row)
	var out := {"screen": _screen_name(), "size": [view.size.x, view.size.y], "ui": rows}
	if more > 0:
		out["not_listed"] = more
	return out


## One row of the "ui" list for a control ({} = not listed: hidden, empty, off screen, or a text inside a button).
func _ui_row(ctl: Control, view: Rect2, every: bool) -> Dictionary:
	if not ctl.is_visible_in_tree() or ctl.get_viewport() != get_viewport() or ctl.modulate.a <= 0.01:
		return {}
	var is_btn := ctl is BaseButton
	var text := ""
	if ctl is Button:
		text = (ctl as Button).text
	elif ctl is Label:
		text = (ctl as Label).text
	elif ctl is RichTextLabel:
		text = (ctl as RichTextLabel).get_parsed_text()
	elif not is_btn:
		return {}
	if is_btn and text.strip_edges() == "":
		text = _inner_text(ctl)
	elif not is_btn and (text.strip_edges() == "" or _button_above(ctl) != null):
		return {}
	var r := _screen_rect(ctl)
	if not view.intersects(r) and not every:
		return {}
	var row := {"kind": "button" if is_btn else "label", "text": text,
		"rect": [roundf(r.position.x), roundf(r.position.y), roundf(r.size.x), roundf(r.size.y)]}
	if ctl.tooltip_text != "":
		row["tip"] = ctl.tooltip_text
	if is_btn and (ctl as BaseButton).disabled:
		row["disabled"] = true
	if is_btn and (ctl as BaseButton).toggle_mode:
		row["on"] = (ctl as BaseButton).button_pressed
	if not view.intersects(r):
		row["off_screen"] = true
	elif not view.grow(1.0).encloses(r):
		row["cut_off"] = true
	if text.length() > 3 and not text.contains(" ") and text.contains(".") and text == text.to_lower() and tr(text) != text:
		row["raw_key"] = true
	if ctl is Label and _label_clipped(ctl as Label):
		row["clipped"] = true
	return row


## A label shows less than its text: lines that do not fit its height, or one line wider than the label.
func _label_clipped(l: Label) -> bool:
	if l.get_visible_line_count() < l.get_line_count():
		return true
	if l.autowrap_mode != TextServer.AUTOWRAP_OFF or not l.clip_text:
		return false
	var w := l.get_theme_font("font").get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, l.get_theme_font_size("font_size")).x
	return w > l.size.x + 1.0


## The texts of the labels inside a button that has no text of its own (a Node tile), joined.
func _inner_text(ctl: Control) -> String:
	var parts: PackedStringArray = []
	for c: Node in ctl.find_children("*", "Label", true, false):
		var l := c as Label
		if l.is_visible_in_tree() and l.text.strip_edges() != "":
			parts.append(l.text.strip_edges())
	return " | ".join(parts)


## The button a control sits inside (null when none).
func _button_above(ctl: Control) -> BaseButton:
	var p := ctl.get_parent()
	while p != null:
		if p is BaseButton:
			return p as BaseButton
		p = p.get_parent()
	return null


## A control's rectangle in screen pixels (its own scale and its canvas layer included).
func _screen_rect(ctl: Control) -> Rect2:
	return ctl.get_global_transform_with_canvas() * Rect2(Vector2.ZERO, ctl.size)


## Short description of a control for an answer: its text (or its class and name).
func _describe(ctl: Control) -> String:
	if ctl == null:
		return ""
	var b := ctl as BaseButton if ctl is BaseButton else _button_above(ctl)
	var of: Control = b if b != null else ctl
	var text := ""
	if of is Button and (of as Button).text != "":
		text = (of as Button).text
	elif of is BaseButton:
		text = _inner_text(of)
	elif of is Label:
		text = (of as Label).text
	return "%s '%s'" % ["button" if of is BaseButton else of.get_class(), text if text != "" else str(of.name)]


## A real mouse click on the screen, through the game's whole input path (so a covered or dead button does nothing):
## "text" (a button with that text; "nth" picks among several) or "x", "y" (screen pixels; the field too); "button":
## left | right; "double": a double click. Answers where it clicked, what lay under the pointer and, for a button,
## whether it was pressed. The tree is unpaused only while the events are delivered: no game time passes.
func _ui_click(id: Variant, msg: Dictionary) -> void:
	var view := get_viewport().get_visible_rect()
	var target: BaseButton = null
	var at := Vector2(float(msg.get("x", 0.0)), float(msg.get("y", 0.0)))
	if msg.has("text"):
		var want := str(msg["text"]).to_lower()
		var exact: Array[BaseButton] = []
		var part: Array[BaseButton] = []
		for c: Node in get_tree().root.find_children("*", "BaseButton", true, false):
			var row := _ui_row(c as Control, view, false)
			if row.is_empty():
				continue
			var t := str(row["text"]).to_lower()
			if t == want or t.split(" | ").has(want):
				exact.append(c as BaseButton)
			elif t.contains(want):
				part.append(c as BaseButton)
		var found := exact if not exact.is_empty() else part
		var nth := int(msg.get("nth", 0))
		if found.is_empty() or nth < 0 or nth >= found.size():
			_send({"req": id, "ok": false, "error": "no button with that text on screen (%d match)" % found.size()})
			return
		target = found[nth]
		var r := _screen_rect(target).intersection(view)
		at = r.get_center()
	elif not (msg.has("x") and msg.has("y")):
		_send({"req": id, "ok": false, "error": "give text, or x and y"})
		return
	var fired := [false]
	var on_press := func() -> void: fired[0] = true
	if target != null:
		target.pressed.connect(on_press)
	var index := MOUSE_BUTTON_RIGHT if str(msg.get("button", "left")) == "right" else MOUSE_BUTTON_LEFT
	var was := get_tree().paused
	get_tree().paused = false
	var mv := InputEventMouseMotion.new()
	mv.position = at
	mv.global_position = at
	get_viewport().push_input(mv, true)
	var under := _describe(get_viewport().gui_get_hovered_control())
	for n in (2 if bool(msg.get("double", false)) else 1):
		for pressed: bool in [true, false]:
			var ev := InputEventMouseButton.new()
			ev.button_index = index
			ev.pressed = pressed
			ev.double_click = pressed and n == 1
			ev.button_mask = (MOUSE_BUTTON_MASK_RIGHT if index == MOUSE_BUTTON_RIGHT else MOUSE_BUTTON_MASK_LEFT) if pressed else 0
			ev.position = at
			ev.global_position = at
			get_viewport().push_input(ev, true)
	get_tree().paused = was
	if target != null and is_instance_valid(target) and target.pressed.is_connected(on_press):
		target.pressed.disconnect(on_press)
	_show_mark(at)
	var out := {"at": [roundf(at.x), roundf(at.y)], "under": under}
	if target != null:
		out["pressed"] = fired[0]
	await _settle()   # what the click starts (a screen change, a new price) is on screen before the state is read
	_reply(id, out, true)


## A real key press and release through the game's input path: "key" is a key name ("Escape", "Q", "Space", "1").
func _ui_key(id: Variant, msg: Dictionary) -> void:
	var code := OS.find_keycode_from_string(str(msg.get("key", "")))
	if code == KEY_NONE:
		_send({"req": id, "ok": false, "error": "unknown key name"})
		return
	var was := get_tree().paused
	get_tree().paused = false
	for pressed: bool in [true, false]:
		var ev := InputEventKey.new()
		ev.keycode = code
		ev.physical_keycode = code
		ev.pressed = pressed
		get_viewport().push_input(ev, true)
	get_tree().paused = was
	await _settle()
	_reply(id, {"key": OS.get_keycode_string(code)}, true)


## Saves a picture of the window as it is drawn now to "path" (PNG, at most SHOT_WIDTH wide); a game without a window
## draws nothing and cannot.
func _screenshot(id: Variant, msg: Dictionary) -> void:
	if DisplayServer.get_name() == "headless":
		_send({"req": id, "ok": false, "error": "a headless game draws nothing; launch with headless=false"})
		return
	_busy = true
	await RenderingServer.frame_post_draw
	_busy = false
	var img := get_viewport().get_texture().get_image()
	if img == null or img.is_empty():
		_send({"req": id, "ok": false, "error": "no picture"})
		return
	if img.get_width() > SHOT_WIDTH:
		img.resize(SHOT_WIDTH, roundi(img.get_height() * float(SHOT_WIDTH) / img.get_width()), Image.INTERPOLATE_BILINEAR)
	var path := str(msg.get("path", ""))
	var err := img.save_png(path)
	if err != OK:
		_send({"req": id, "ok": false, "error": "cannot write %s (error %d)" % [path, err]})
		return
	_reply(id, {"path": path, "size": [img.get_width(), img.get_height()]}, false)


## Draws a ring where the tester clicked, for MARK_S real seconds (someone watching the window sees the click).
func _show_mark(at: Vector2) -> void:
	if _mark == null:
		var layer := CanvasLayer.new()
		layer.layer = 127
		add_child(layer)
		_mark = Node2D.new()
		layer.add_child(_mark)
		_mark.draw.connect(_draw_mark)
	_mark_at = at
	_mark_t0 = Time.get_ticks_msec()
	_mark.queue_redraw()


## The click ring: it grows and fades over its life.
func _draw_mark() -> void:
	if _mark_t0 < 0:
		return
	var k := (Time.get_ticks_msec() - _mark_t0) / (MARK_S * 1000.0)
	if k >= 1.0:
		_mark_t0 = -1
		return
	_mark.draw_arc(_mark_at, 10.0 + 14.0 * k, 0.0, TAU, 32, Color(1.0, 1.0, 1.0, 1.0 - k), 3.0, true)
	_mark.draw_arc(_mark_at, 7.0 + 14.0 * k, 0.0, TAU, 32, Color(0.0, 0.0, 0.0, 0.6 * (1.0 - k)), 2.0, true)


## Turns a signal argument into something JSON can carry.
func _plain(v: Variant) -> Variant:
	if v is Vector2:
		return [snappedf((v as Vector2).x, 0.1), snappedf((v as Vector2).y, 0.1)]
	if v is StringName:
		return str(v)
	if v is float:
		return snappedf(v, 0.001) if absf(v) < 1.0e9 else v
	return v
