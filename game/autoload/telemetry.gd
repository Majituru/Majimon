## Balance log (test telemetry): one CSV per game session and one summary CSV per run under user://telemetry, each with a
## same-named mirror copy in ~/Documents/Majimon_Telemetry. It only listens to EventBus and reads RunManager / Profile;
## it never changes the game. F9 shows the log path on screen.
extends Node

## Folder of the log files (tests point `dir` elsewhere).
const DIR := "user://telemetry/"
## Columns of the session log.
const COLUMNS: Array[String] = ["session_time_s", "run_id", "run_time_s", "event", "act", "region", "floor", "coins",
	"coins_per_sec", "hp", "max_hp", "stamina", "max_stamina", "node_name", "node_cost", "details"]
## Columns of a run summary.
const SUMMARY_COLUMNS: Array[String] = ["run_id", "run_duration_s", "highest_floor", "highest_region", "coins_earned",
	"coins_spent", "nodes_bought", "end_reason"]
## Run seconds between two coins_tick rows.
const TICK_S := 5.0
## Seconds the F9 notice stays on screen.
const NOTICE_S := 5.0
## burst_damage (MC Round 18b): logged when the hero loses more than BURST_SHARE of Max HP within BURST_S of play time.
const BURST_S := 1.0
const BURST_SHARE := 0.10
## Least play time between two burst_damage rows (one burst is one row).
const BURST_GAP_S := 2.0

var enabled := true          # off when the test scene runs (no files are written)
var dir := DIR               # folder this session writes to
var mirror_dir := ""         # folder of the mirror copies (~/Documents/Majimon_Telemetry/; "" = no copies)
var path := ""               # this session's log ("" until it is open)
var mirror_path := ""        # its mirror copy ("" when there is none)
var _file: FileAccess
var _mirror: FileAccess
var _t0 := 0                 # engine ticks (ms) when the session log opened
var _run: RunState = null    # run being logged (null between runs)
var _run_id := 0             # the run's number in the profile (Profile.runs + 1 when it starts)
var _floor := 0              # last floor logged
var _region := 0             # last region logged
var _top_floor := 0          # highest floor of the run
var _earned := 0.0           # MonCoin paid into the run, its starting balance included
var _tick_next := 0.0        # run time of the next coins_tick
var _tick_earned := 0.0      # _earned at the last coins_tick
var _tick_time := 0.0        # run time of the last coins_tick
var _boss_t := -1.0          # play time the current boss fight began (-1 = no fight)
var _prep_s := 0.0           # run seconds spent in the Revive stop (Start Floor screen) this run; not play time
var _prep_from := -1.0       # run time the current Revive stop began (-1 = not in it)
var _boss_floor := 0
var _open: Dictionary = {}       # node id -> true while the node is available
var _scan_due := false           # a node scan waits for the end of the frame
var _scan_logs := false          # that scan follows a purchase or a Rebirth (a load or respec only takes a baseline)
var _bought_since := 0           # node levels bought since the last run began
var _hp_trail: Array = []         # [play time, hero HP] samples of the last BURST_S (burst_damage)
var _burst_next := 0.0            # play time before which no new burst_damage row is written
var _bought_for_run := 0         # node levels bought before this run began (its build)
var _notice: CanvasLayer
var _notice_text: Label
var _notice_left := 0.0


## Opens the log before the main scene starts its first run (the test scene writes nothing); F9 works while the game
## is paused.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var docs := OS.get_system_dir(OS.SYSTEM_DIR_DOCUMENTS)
	if docs != "":
		mirror_dir = docs.path_join("Majimon_Telemetry") + "/"
	for a: String in OS.get_cmdline_args():
		if a.begins_with("res://tests/"):
			enabled = false
	if enabled:
		_start()


## Creates this session's log file and starts listening; `force` opens it in the test scene too.
func _start(force := false) -> void:
	if not force and not enabled:
		return
	enabled = true
	DirAccess.make_dir_recursive_absolute(dir)
	if mirror_dir != "":
		DirAccess.make_dir_recursive_absolute(mirror_dir)
	var file_name := _unique("balance_log_%s" % _stamp())
	path = dir + file_name
	_file = FileAccess.open(path, FileAccess.WRITE)
	if _file == null:
		push_warning("telemetry: cannot write %s" % path)
		enabled = false
		path = ""
		return
	_mirror = _open_mirror(file_name)
	mirror_path = mirror_dir + file_name if _mirror != null else ""
	_t0 = Time.get_ticks_msec()
	_run = null
	_run_id = 0
	_bought_since = 0
	_write([_file, _mirror], COLUMNS)
	_listen(true)
	_baseline()
	_log("game_started", null, {"details": "version=%s;engine=%s" % [str(GameData.P.get("version", "")),
		Engine.get_version_info()["string"]]})


## Connects (or disconnects) the EventBus signals the log listens to.
func _listen(on: bool) -> void:
	var links := [[EventBus.run_state_changed, _on_state], [EventBus.run_ended, _on_run_ended],
		[EventBus.boss_killed, _on_boss_killed], [EventBus.moncoin_paid, _on_paid], [EventBus.node_bought, _on_node_bought],
		[EventBus.nodes_changed, _on_nodes_changed], [EventBus.profile_loaded, _baseline],
		[EventBus.rebirth_done, _on_rebirth], [EventBus.test_clicker_toggled, _on_test_clicker],
		[EventBus.boss_passed, _on_boss_passed]]
	for pair: Array in links:
		var sig: Signal = pair[0]
		var f: Callable = pair[1]
		if on and not sig.is_connected(f):
			sig.connect(f)
		elif not on and sig.is_connected(f):
			sig.disconnect(f)


## Closes the session log and stops listening (game exit; tests close theirs).
func _stop() -> void:
	_listen(false)
	_close()
	mirror_path = ""
	enabled = false
	_run = null


## Closes the session log.
func _exit_tree() -> void:
	_close()


## Closes the session log and its mirror copy.
func _close() -> void:
	for f: FileAccess in [_file, _mirror]:
		if f != null:
			f.close()
	_file = null
	_mirror = null


## Opens the mirror copy of a log file (same name in mirror_dir), or null when there is no mirror folder or it cannot
## be written (the original is kept either way).
func _open_mirror(file_name: String) -> FileAccess:
	if mirror_dir == "":
		return null
	var f := FileAccess.open(mirror_dir + file_name, FileAccess.WRITE)
	if f == null:
		push_warning("telemetry: cannot write the copy %s" % (mirror_dir + file_name))
	return f


## MonCoin paid into the run.
func _on_paid(mc: float) -> void:
	_earned += mc


## The TEST-ONLY click simulator went on (or changed its rate) or off: details = clicks per second.
func _on_test_clicker(on: bool, cps: int) -> void:
	var r := _run if _run != null and RunManager.run == _run else null
	_log("test_clicker_on" if on else "test_clicker_off", r, {"details": str(cps)})


## F9 shows the log path for a few seconds.
func _input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k != null and k.pressed and not k.echo and k.keycode == KEY_F9:
		_show_path()
		get_viewport().set_input_as_handled()


## Floor and region changes and the coins_tick rows of a run in play; the F9 notice timer.
func _process(delta: float) -> void:
	if _notice_left > 0.0:
		_notice_left -= delta
		if _notice_left <= 0.0:
			_notice.visible = false
	if not enabled or _run == null or RunManager.run != _run or not _playing(RunManager.state):
		return
	_check_floor()
	var now := play_time(_run)
	_check_burst(now)
	if now >= _tick_next:
		var span := now - _tick_time
		var cps := (_earned - _tick_earned) / span if span > 0.0 else 0.0
		_log("coins_tick", _run, {"coins_per_sec": cps,
			"details": "nc=%s;kills=%d" % [_num(Profile.nodecoin), _run.kills]})
		_tick_earned = _earned
		_tick_time = now
		while _tick_next <= now:
			_tick_next += TICK_S


## True for the states of a run in play (not idle, not ended).
func _playing(s: int) -> bool:
	return s != RunManager.State.IDLE and s != RunManager.State.END


## Run seconds of play: the run's clock less the time spent in the Revive stop (the Start Floor screen waits for the
## player; nothing is played there).
func play_time(r: RunState) -> float:
	var waiting := r.time - _prep_from if _prep_from >= 0.0 else 0.0
	return maxf(0.0, r.time - _prep_s - waiting)


## Closes a Revive stop in progress: its seconds join the run's waiting time and a prep_ended row tells how long it was.
func _end_prep(r: RunState) -> void:
	if _prep_from < 0.0:
		return
	var waited := maxf(0.0, r.time - _prep_from)
	_prep_s += waited
	_prep_from = -1.0
	_log("prep_ended", r, {"details": "prep_s=%s" % _num(waited)})


## A run state change: a new run, the floor it is on, the Revive stop, the start of a boss fight.
func _on_state(s: int) -> void:
	var r: RunState = RunManager.run
	if r == null or not _playing(s):
		return
	if r != _run:
		_begin_run(r)
	if s == RunManager.State.PREP:
		if _prep_from < 0.0:
			_prep_from = r.time
	else:
		_end_prep(r)
	_check_floor()
	if s == RunManager.State.BOSS and (_boss_t < 0.0 or _boss_floor != r.floor_num):
		_boss_t = play_time(r)
		_boss_floor = r.floor_num
		_log("boss_fight_started", r, {"details": _monster(r.floor_num, "boss")})


## A new run is being played (a fresh Revive or a saved run that continues).
func _begin_run(r: RunState) -> void:
	_run = r
	_run_id = Profile.runs + 1
	_hp_trail.clear()
	_burst_next = 0.0
	_floor = 0
	_region = 0
	_top_floor = 0
	_earned = r.moncoin
	_prep_s = 0.0   # a saved run that continues keeps its clock (its earlier waiting is not known)
	_prep_from = -1.0
	_tick_earned = _earned
	_tick_time = r.time
	_tick_next = r.time + TICK_S
	_boss_t = -1.0
	_bought_for_run = _bought_since
	_bought_since = 0
	_log("run_started", r, {"details": "start_floor=%d;resumed=%s;slot=%d;profile_runs=%d;rebirths=%d;resolve=%d;nc=%s" % [
		r.start_floor, str(r.time > 0.0), SaveManager.slot, Profile.runs, Profile.rebirths, r.resolve, _num(Profile.nodecoin)]})


## Logs floor_reached / region_reached when the run's floor changed.
func _check_floor() -> void:
	var F := _run.floor_num
	if F == _floor:
		return
	_floor = F
	_top_floor = maxi(_top_floor, F)
	_log("floor_reached", _run, {})
	var reg := Formulas.region_number(F)
	if reg != _region:
		_region = reg
		_log("region_reached", _run, {"details": str(GameData.region_for_floor(F).get("name", ""))})


## A boss fell: its name and fight time; milestone bosses get a second row.
func _on_boss_killed(F: int, _first: bool) -> void:
	if _run == null:
		return
	var dur := play_time(_run) - _boss_t if _boss_t >= 0.0 else 0.0
	var details := "%s;%s" % [_monster(F, "boss"), _num(dur)]
	_log("boss_killed", _run, {"details": details})
	if Formulas.is_milestone_floor(F):
		_log("milestone_boss_killed", _run, {"details": details})
	_boss_t = -1.0


## A boss already killed this cycle stepped aside in a Cruise floor (Boss Pass, GDD 2.4): no fight, its own row.
func _on_boss_passed(F: int) -> void:
	if _run == null or RunManager.run != _run:
		return
	_log("boss_passed", _run, {"details": _monster(F, "boss")})


## The run ended: a lost boss fight, the Endless unlock and the F999 finish, the run_ended row and the run summary.
func _on_run_ended(reason: StringName, _floor_num: int) -> void:
	var r: RunState = RunManager.run
	if r == null:
		return
	if r != _run:
		_begin_run(r)
	_end_prep(r)   # a Retreat from the Revive stop
	_check_floor()
	var why := _end_reason(reason)
	if _boss_t >= 0.0 and reason in [&"death", &"exhausted", &"retreat"]:
		_log("boss_failed", r, {"details": "%s;%s;%s;hp_left=%s%%" % [_monster(r.floor_num, "boss"), _num(play_time(r) - _boss_t),
			why, _num(100.0 * _boss_left())]})
	if reason == &"crown":
		_log("endless_unlocked", r, {})
	if reason == &"f999":
		_log("game_finished", r, {})
	var played := play_time(r)
	var cps := _earned / played if played > 0.0 else 0.0
	_log("run_ended", r, {"coins_per_sec": cps, "details": why})
	_write_summary(r, why)
	_boss_t = -1.0
	_run = null


## run_ended details: stamina_out, killed_by:<monster>, or the reason itself (retreat, gate, crown, f999, cap).
func _end_reason(reason: StringName) -> String:
	if reason == &"exhausted":
		return "stamina_out"
	if reason == &"death":
		return "killed_by:" + _killer()
	return str(reason)


## The monster that most likely landed the last hit: a boss on the field, else the attacking enemy with the highest
## damage per second (read from the combat pool when the run ends).
func _killer() -> String:
	var F := RunManager.run.floor_num
	var best := ""
	var best_v := -1.0
	for e: Dictionary in RunManager.combat.enemies:
		if float(e.get("hp", 0.0)) <= 0.0 or bool(e.get("harmless", false)):
			continue
		if bool(e.get("boss", false)):
			return _monster(F, "boss")
		if float(e["dist"]) > float(e["stop"]) + 0.01:
			continue
		var v := float(e.get("dmg", 0.0)) / maxf(0.01, float(e.get("interval", 1.0)))
		if v > best_v:
			best_v = v
			best = str(e.get("role", ""))
	if best == "":
		return _monster(F, "boss") if _boss_t >= 0.0 else "unknown"
	return _monster(F, best)


## burst_damage (MC Round 18b): the hero lost more than BURST_SHARE of Max HP within BURST_S; the row names what was
## hitting: monster x count (one hit each, before armor), the rage multiplier and the bodies in reach. Listens only.
func _check_burst(now: float) -> void:
	_hp_trail.append([now, _run.hero_hp])
	while not _hp_trail.is_empty() and now - float(_hp_trail[0][0]) > BURST_S:
		_hp_trail.pop_front()
	var top := 0.0
	for s: Array in _hp_trail:
		top = maxf(top, float(s[1]))
	var lost := top - _run.hero_hp
	if now < _burst_next or _run.max_hp <= 0.0 or lost <= BURST_SHARE * _run.max_hp:
		return
	_burst_next = now + BURST_GAP_S
	var F := _run.floor_num
	var by: Dictionary = {}   # monster name -> [count, one hit]
	var reach := 0
	for e: Dictionary in RunManager.combat.enemies:
		if float(e.get("hp", 0.0)) <= 0.0 or bool(e.get("harmless", false)) or float(e["dist"]) > float(e["stop"]) + 0.01:
			continue
		reach += 1
		var name := _monster(F, "boss") if bool(e.get("boss", false)) else _monster(F, str(e.get("role", "")))
		var cur: Array = by.get(name, [0, 0.0])
		by[name] = [int(cur[0]) + 1, maxf(float(cur[1]), float(e.get("dmg", 0.0)))]
	var parts: Array[String] = []
	for n: String in by:
		parts.append("%s x%d hit=%s" % [n, int(by[n][0]), _num(float(by[n][1]))])
	_log("burst_damage", _run, {"details": "lost=%s;share=%s;reach=%d;rage=%s;crowd=%s;%s" % [_num(lost),
		_num(lost / _run.max_hp), reach, _num(RunManager.rage_mult()), _num(Formulas.crowd_hit_mult(reach)), "|".join(parts)]})


## Share of the boss's Max HP still left (boss_failed, MC Round 19); 1 when no boss is on the field.
func _boss_left() -> float:
	for e: Dictionary in RunManager.combat.enemies:
		if bool(e.get("boss", false)) and float(e.get("max_hp", 0.0)) > 0.0:
			return clampf(float(e["hp"]) / float(e["max_hp"]), 0.0, 1.0)
	return 1.0


## Name of the region monster that plays a role on floor F (regions.json), or the role itself.
func _monster(F: int, role: String) -> String:
	for m: Dictionary in GameData.region_for_floor(F).get("monsters", []):
		if str(m["role"]) == role:
			return str(m["name"])
	return role


## A node level was bought: node_purchased with its cost and the balance left (fee = the NodeCoin an Unlock costs
## next to its MutateCoin).
func _on_node_bought(id: String, level: int, cost: float, fee: float) -> void:
	var mc := str(GameData.node_by_id[id]["currency"]) == "mc"
	_bought_since += 1
	_scan_logs = true
	_log("node_purchased", null, {"node_name": tr("node.%s.name" % id), "node_cost": cost,
		"coins": float(Profile.mutatecoin) if mc else Profile.nodecoin,
		"details": "id=%s;level=%d;currency=%s%s" % [id, level, "mc" if mc else "nc", ";nc_fee=%s" % str(fee) if fee > 0.0 else ""]})


## Nodes changed (a purchase, respec, Rebirth or a profile load): scan at the end of the frame. Only a scan after a
## purchase or a Rebirth logs node_unlocked; a load or a respec takes the new state as its baseline.
func _on_nodes_changed() -> void:
	if not _scan_due:
		_scan_due = true
		_scan_later.call_deferred()


## A Rebirth can open nodes that need Rebirths.
func _on_rebirth(_rebirths: int) -> void:
	_scan_logs = true
	_on_nodes_changed()


## The deferred node scan.
func _scan_later() -> void:
	_scan_due = false
	_scan_open(_scan_logs)
	_scan_logs = false


## Takes the profile's available nodes as they are (a profile load or the session start).
func _baseline() -> void:
	_open.clear()
	_scan_open(false)


## Marks the nodes whose rules allow a purchase (Rebirth need met, parent rule met, not barred; the price is not
## checked); logs the newly available ones.
func _scan_open(log_new: bool) -> void:
	for n: Dictionary in GameData.nodes:
		var id := str(n["id"])
		var ok := Profile.rebirths >= int(n.get("req_rebirth", 0)) and Profile.node_parent_ok(id) \
			and Profile.node_barred_by(id) == ""
		if ok and not _open.has(id):
			_open[id] = true
			if log_new:
				var cost := Profile.node_next_cost(id)
				_log("node_unlocked", null, {"node_name": tr("node.%s.name" % id),
					"node_cost": cost if cost >= 0.0 else "", "coins": Profile.nodecoin, "details": "id=%s" % id})
		elif not ok and _open.has(id):
			_open.erase(id)


## Writes one log row: the run's values when a run is given, then the extra columns.
func _log(event: String, r: RunState, extra: Dictionary) -> void:
	if not enabled or _file == null:
		return
	var row := {"session_time_s": _num((Time.get_ticks_msec() - _t0) / 1000.0), "event": event,
		"run_id": _run_id if _run_id > 0 else ""}
	if r != null:
		var F := r.floor_num
		row["run_time_s"] = _num(play_time(r))
		row["act"] = 1 if F <= 100 else (2 if F <= 200 else 3)
		row["region"] = Formulas.region_number(F)
		row["floor"] = F
		row["coins"] = r.moncoin
		row["hp"] = r.hero_hp
		row["max_hp"] = r.max_hp
		row["stamina"] = r.stamina
		row["max_stamina"] = r.max_stamina
	for k: String in extra:
		row[k] = extra[k]
	var cells: Array[String] = []
	for c: String in COLUMNS:
		var v: Variant = row.get(c, "")
		cells.append(_num(float(v)) if v is float else str(v))
	_write([_file, _mirror], cells)


## The run summary: one small CSV per run.
func _write_summary(r: RunState, why: String) -> void:
	var file_name := _unique("run_summary_%s" % _stamp())
	var f := FileAccess.open(dir + file_name, FileAccess.WRITE)
	if f == null:
		push_warning("telemetry: cannot write %s" % (dir + file_name))
	var files := [f, _open_mirror(file_name)]
	_write(files, SUMMARY_COLUMNS)
	_write(files, [str(_run_id), _num(play_time(r)), str(_top_floor), str(Formulas.region_number(maxi(1, _top_floor))),
		_num(_earned), _num(maxf(0.0, _earned - r.moncoin)), str(_bought_for_run), why])
	for x: FileAccess in files:
		if x != null:
			x.close()


## Writes one CSV line to each open file (the log and its mirror copy) and flushes it to disk (nothing is lost if the
## game stops).
func _write(files: Array, cells: Array) -> void:
	var out: Array[String] = []
	for c: Variant in cells:
		var s := str(c)
		if s.contains(",") or s.contains("\"") or s.contains("\n"):
			s = "\"" + s.replace("\"", "\"\"") + "\""
		out.append(s)
	var line := ",".join(out)
	for f: FileAccess in files:
		if f != null:
			f.store_line(line)
			f.flush()


## A number for the log: two decimals, scientific (mantissa "e" exponent, six decimals) from 1e15. Godot's format
## strings have no %e (MC Round 53), so the mantissa and exponent are written by hand; Python float() reads both.
func _num(x: float) -> String:
	if is_nan(x) or is_inf(x):
		return "nan" if is_nan(x) else ("inf" if x > 0.0 else "-inf")
	if absf(x) < 1.0e15:
		return "%.2f" % x
	var e := int(floor(log(absf(x)) / log(10.0)))
	var m := x / pow(10.0, e)
	if absf(m) >= 9.9999995:   # 9.9999999e20 would print as 10.000000e20
		m /= 10.0
		e += 1
	elif absf(m) < 1.0:        # log() landed one step high
		m *= 10.0
		e -= 1
	return "%.6fe+%02d" % [m, e]


## Local time as YYYYMMDD_HHMMSS.
func _stamp() -> String:
	var d := Time.get_datetime_dict_from_system()
	return "%04d%02d%02d_%02d%02d%02d" % [d["year"], d["month"], d["day"], d["hour"], d["minute"], d["second"]]


## A file name (stem + ".csv", then _2, _3 ...) that exists neither in dir nor in mirror_dir, so no old log or copy is
## ever overwritten and both copies share one name.
func _unique(stem: String) -> String:
	var file_name := stem + ".csv"
	var n := 2
	while FileAccess.file_exists(dir + file_name) or mirror_dir != "" and FileAccess.file_exists(mirror_dir + file_name):
		file_name = "%s_%d.csv" % [stem, n]
		n += 1
	return file_name


## Shows the absolute path of the session log for NOTICE_S seconds.
func _show_path() -> void:
	if _notice == null:
		_notice = CanvasLayer.new()
		_notice.layer = 120
		add_child(_notice)
		var pc := PanelContainer.new()
		pc.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.INSET, 12))
		pc.position = Vector2(16, 660)
		pc.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_notice.add_child(pc)
		_notice_text = UiTheme.label("", 15, UiTheme.TEXT)
		pc.add_child(_notice_text)
	var text := tr("ui.telemetry.off")
	if enabled and path != "":
		text = tr("ui.telemetry.path").format({"path": ProjectSettings.globalize_path(path)})
		if mirror_path != "":
			text += "\n" + tr("ui.telemetry.mirror").format({"path": ProjectSettings.globalize_path(mirror_path)})
	_notice_text.text = text
	_notice.visible = true
	_notice_left = NOTICE_S
