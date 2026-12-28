## Sound and music (GDD 13.3, TECHNICAL 4.22). Data: res://audio/index.json (tools/audio_import.py). Sound effects come
## from one small pool with a voice limit and a cooldown per sound, a cap on combat sounds, priority stealing and a
## little pitch variation; music crossfades by screen, region and Boss fight and ducks under key moments.
## Gameplay never waits for audio: every hook reads EventBus signals, and missing files are skipped.
extends Node

## Generated sound table (see tools/audio.json for what each field means).
const INDEX := "res://audio/index.json"
## Players in the sound pool (the mixer's max_voices caps how many sound at once).
const POOL := 16
## Same-sound density: every copy already playing lowers a new one by this much (dB), so a crowd stays one layer.
const DENSITY_DB := 2.5
## Auto-Strike's landing is this much softer than a click's (automation stays in the background).
const AUTO_DB := -6.0
## A sound effect started within this many seconds of a UI button press replaces the plain click.
const UI_CLICK_WINDOW := 0.05
## Largest clock shift between the MP3 decoder and tools/audio_import.py (two 1152-sample frames at 48 kHz).
const MP3_SHIFT_MAX := 0.05
## Script file name of a screen -> screen_music key.
const SCREEN_KEYS := {"main_menu": "menu", "cutscene": "story", "node_tree_screen": "nodes", "summary": "summary",
	"rebirth_screen": "rebirth", "ascension_screen": "rebirth", "achievements_screen": "achievements", "realm": "realm"}

var sfx: Dictionary = {}           # id -> {stream, db, voices, cooldown, pitch, prio, duck, len}
var music: Dictionary = {}         # id -> {stream, loop_start, gain_db}
var region_music: Array = []
var screen_music: Dictionary = {}
var boss_music := ""
var mixer: Dictionary = {}
## Last sounds that started (newest last; tests and the DPS-free debug overlay read it).
var started: Array[StringName] = []
## The track that plays or fades in now ("" = none).
var music_id := ""
## Quitting: nothing new starts (stop_all(true)).
var muted := false
## Developer (--audio-log): prints every sound and track that starts, with the time.
var log_play := false

var _players: Array[AudioStreamPlayer] = []
var _voice: Array[Dictionary] = []   # per pool player: {id, prio, at}
var _last: Dictionary = {}           # sound id -> time it last started
var _rng := RandomNumberGenerator.new()   # pitch only; never the gameplay RNGs
var _cur: AudioStreamPlayer
var _old: AudioStreamPlayer
var _fade := 1.0                     # crossfade progress 0..1
var _duck := 0.0                     # music duck now (dB, positive)
var _duck_to := 0.0
var _duck_until := 0.0
var _combat_until := 0.0             # key moments lower combat sounds until then
var _positions: Dictionary = {}      # music id -> [position, time it stopped]
var _screen := ""
var _last_ui_sound := -10.0
var _last_hp := -1.0
var _prev_state := -1


## Builds the sound pool and the two music players, loads the index and connects the game events.
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS   # music and UI sounds go on while the game is paused
	log_play = OS.get_cmdline_user_args().has("--audio-log")
	_rng.randomize()
	GameSettings.ensure_buses()
	_load_index()
	for i in POOL:
		var p := AudioStreamPlayer.new()
		p.bus = &"SFX"
		add_child(p)
		_players.append(p)
		_voice.append({})
	for i in 2:
		var m := AudioStreamPlayer.new()
		m.bus = &"Music"
		add_child(m)
		if i == 0:
			_cur = m
		else:
			_old = m
	_connect_events()
	get_tree().node_added.connect(_on_node_added)


## On quit: stops every player and lets the streams go (nothing plays or stays loaded past the tree).
func _exit_tree() -> void:
	stop_all(true)
	sfx.clear()
	music.clear()


## Silences every sound and the music at once; mute also keeps anything new from starting (quit, tests).
func stop_all(mute := false) -> void:
	muted = muted or mute
	for p: AudioStreamPlayer in _players + [_cur, _old]:
		p.stop()
		p.stream = null
	music_id = ""


## Reads index.json and loads every stream that exists (music loops from loop_start to the file's end).
func _load_index() -> void:
	if not FileAccess.file_exists(INDEX):
		return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(INDEX))
	if not d is Dictionary:
		return
	var idx: Dictionary = d
	mixer = idx.get("mixer", {})
	region_music = idx.get("region_music", [])
	screen_music = idx.get("screen_music", {})
	boss_music = str(idx.get("boss_music", ""))
	for id: String in (idx.get("sfx", {}) as Dictionary):
		var e: Dictionary = idx["sfx"][id]
		if ResourceLoader.exists(str(e["file"])):
			e["stream"] = load(str(e["file"]))
			sfx[StringName(id)] = e
	for id: String in (idx.get("music", {}) as Dictionary):
		var e: Dictionary = idx["music"][id]
		if ResourceLoader.exists(str(e["file"])):
			var s: AudioStream = load(str(e["file"]))
			if s is AudioStreamMP3:
				# the decoder's clock runs later than the tool's: up to ~11 ms in Godot 4.7; Godot 4.8 ignores the LAME
				# gapless header (encoder delay + end padding), 26-45 ms. The file ends at loop_end on that same clock,
				# so the loop start moves by the same shift (at most MP3_SHIFT_MAX: two MP3 frames)
				var shift := clampf(s.get_length() - float(e["loop_end"]), 0.0, MP3_SHIFT_MAX)
				(s as AudioStreamMP3).loop = true
				(s as AudioStreamMP3).loop_offset = float(e["loop_start"]) + shift
			e["stream"] = s
			music[id] = e


## Seconds since start, also while paused.
func _now() -> float:
	return Time.get_ticks_msec() / 1000.0


## Plays sound `id` unless its cooldown or voice limit says no; true when it started.
## Rules (GDD 13.3): cooldown per sound; at most `voices` copies (prio 2+ steals its own oldest copy, combat texture
## is dropped); combat sounds (prio 1) share max_combat; over max_voices a sound steals the oldest lower-priority one.
func play(id: StringName, db_add := 0.0) -> bool:
	var e: Dictionary = sfx.get(id, {})
	if e.is_empty() or muted:
		return false
	var now := _now()
	if now - float(_last.get(id, -100.0)) < float(e["cooldown"]):
		return false
	var prio := int(e["prio"])
	var same := 0
	var combat := 0
	var busy := 0
	var oldest_same := -1
	for i in POOL:
		if not _players[i].playing:
			_voice[i] = {}
			continue
		busy += 1
		var v := _voice[i]
		if v.get("id") == id:
			same += 1
			if oldest_same < 0 or float(v["at"]) < float(_voice[oldest_same]["at"]):
				oldest_same = i
		if int(v.get("prio", 0)) == 1:
			combat += 1
	var slot := -1
	if same >= int(e["voices"]):
		if prio == 1:
			return false
		slot = oldest_same
	elif prio == 1 and combat >= int(mixer.get("max_combat", 7)):
		return false
	elif busy >= mini(POOL, int(mixer.get("max_voices", 14))):
		slot = _steal(prio)
		if slot < 0:
			return false
	if slot < 0:
		for i in POOL:
			if not _players[i].playing:
				slot = i
				break
	if slot < 0:
		return false
	var p := _players[slot]
	p.stop()
	p.stream = e["stream"]
	var vol := float(e["db"]) + db_add - DENSITY_DB * float(same)
	if prio == 1 and now < _combat_until:
		vol -= float(mixer.get("combat_duck_db", 4.0))
	p.volume_db = vol
	var pv := float(e["pitch"])
	p.pitch_scale = 1.0 + (_rng.randf_range(-pv, pv) if pv > 0.0 else 0.0)
	p.play()
	_voice[slot] = {"id": id, "prio": prio, "at": now}
	_last[id] = now
	if prio >= 2:
		_last_ui_sound = now
	if int(e["duck"]) > 0:
		duck(float(e["duck"]), float(e.get("len", 1.0)))
	if prio >= 3:
		_combat_until = now + float(e.get("len", 1.0))
	if log_play:
		print("audio %7.2f sfx %s (%d same, %d busy)" % [now, id, same, busy])
	started.append(id)
	if started.size() > 32:
		started.pop_front()
	return true


## Oldest playing voice with a lower priority than prio (-1 when every voice matters as much).
func _steal(prio: int) -> int:
	var best := -1
	for i in POOL:
		var v := _voice[i]
		if not _players[i].playing or v.is_empty() or int(v["prio"]) >= prio:
			continue
		if best < 0 or float(v["at"]) < float(_voice[best]["at"]):
			best = i
	return best


## Lowers the music by amount_db for at least hold_s (key moments; the largest duck wins).
func duck(amount_db: float, hold_s: float) -> void:
	_duck_to = maxf(_duck_to if _now() < _duck_until else 0.0, amount_db)
	_duck_until = maxf(_duck_until, _now() + hold_s)


## The current screen changed (main.gd::_set_screen); its music follows on the next frame.
func set_screen(c: Node) -> void:
	var file := (c.get_script() as Script).resource_path.get_file().get_basename() if c != null and c.get_script() else ""
	_screen = str(SCREEN_KEYS.get(file, file))


## Track the game wants now: Boss fight, the run's region, or the screen's theme ("" keeps what plays).
func wanted_music() -> String:
	var RM := RunManager
	if _screen == "realm" and RM.run != null:
		if RM.state == RM.State.END:
			return ""   # the run's last moment keeps its track until the Summary
		if RM.state == RM.State.BOSS and music.has(boss_music):
			return boss_music
		if not region_music.is_empty():
			var r := (Formulas.region_number(RM.run.floor_num) - 1) % region_music.size()
			return str(region_music[r])
		return ""
	return str(screen_music.get(_screen, ""))


## Crossfades to track id (the old one fades out; a track heard again soon resumes where it stopped).
func play_music(id: String) -> void:
	if id == music_id or not music.has(id) or muted:
		return
	if music_id != "" and _cur.playing:
		_positions[music_id] = [_cur.get_playback_position(), _now()]
	var t := _old
	_old = _cur
	_cur = t
	music_id = id
	var e: Dictionary = music[id]
	_cur.stream = e["stream"]
	var at := 0.0
	var back: Array = _positions.get(id, [])
	if not back.is_empty() and _now() - float(back[1]) < float(mixer.get("resume_window_s", 90.0)):
		at = float(back[0])
	_cur.volume_db = -60.0
	_cur.play(at)
	if log_play:
		print("audio %7.2f music %s from %.1f s" % [_now(), id, at])
	_fade = 0.0


## Every frame: follows the wanted track, runs the crossfade and the music duck (pause lowers it too).
func _process(delta: float) -> void:
	var want := wanted_music()
	if want != "":
		play_music(want)
	var xf := maxf(0.05, float(mixer.get("crossfade_s", 1.6)))
	_fade = minf(1.0, _fade + delta / xf)
	var now := _now()
	var target := _duck_to if now < _duck_until else 0.0
	if get_tree().paused:
		target = maxf(target, float(mixer.get("pause_duck_db", 9.0)))
	var rate := delta / maxf(0.01, float(mixer.get("duck_attack_s", 0.08)) if target > _duck else float(mixer.get("duck_release_s", 0.9)))
	_duck = move_toward(_duck, target, maxf(target, _duck) * rate + 0.001)
	var gain := float((music.get(music_id, {}) as Dictionary).get("gain_db", 0.0))
	_cur.volume_db = gain - _duck + linear_to_db(maxf(_fade, 0.001))
	if _old.playing:
		var og := float((music.get(_old_id(), {}) as Dictionary).get("gain_db", 0.0))
		_old.volume_db = og - _duck + linear_to_db(maxf(1.0 - _fade, 0.001))
		if _fade >= 1.0:
			_old.stop()


## Id of the track the old player still holds (for its gain while it fades out).
func _old_id() -> String:
	for id: String in music:
		if (music[id] as Dictionary)["stream"] == _old.stream:
			return id
	return ""


# ---------------------------------------------------------------------------
# Hooks: game events -> sounds (the only place that knows which sound an event makes)
# ---------------------------------------------------------------------------
## Connects every EventBus signal that makes a sound.
func _connect_events() -> void:
	EventBus.mouse_cast.connect(func(_t: Vector2, manual: bool) -> void:
		if manual:   # the player's own click; Auto-Strike's spell leaves silently
			play(&"cast"))
	EventBus.mouse_landed.connect(_on_mouse_landed)
	EventBus.enemy_fell.connect(func(_p: Vector2, _role: StringName, is_boss: bool) -> void:
		if not is_boss:
			play(&"enemy_die"))
	EventBus.hero_hp_changed.connect(_on_hero_hp)
	EventBus.majimon_hit.connect(_on_majimon_hit)
	EventBus.run_state_changed.connect(_on_state)
	EventBus.boss_charge.connect(_on_boss_charge)
	EventBus.boss_rage.connect(func() -> void: play(&"boss_appear"))   # the Boss enters Rage: its roar again (Round 56 B)
	EventBus.boss_ability.connect(func(_id: String) -> void: _boss_skill.call_deferred())
	EventBus.boss_killed.connect(func(_f: int, _first: bool) -> void: play(&"boss_die"))
	EventBus.chest_dropped.connect(func(_p: Vector2, _s: float) -> void: play(&"chest_drop"))
	EventBus.chest_opened.connect(func(_p: Vector2, _m: float, _n: float) -> void: play(&"chest_open"))
	EventBus.floor_cleared.connect(func(_f: int) -> void: play(&"floor_clear"))
	EventBus.card_earned.connect(func(_n: int) -> void: play(&"notify"))
	EventBus.card_offered.connect(func(_ids: Array, _r: int) -> void:
		if RunManager.card_open:
			play(&"card_flip"))
	EventBus.card_picked.connect(func(_id: String, auto: bool) -> void:
		if not auto:
			play(&"card_pick"))
	EventBus.shop_offered.connect(func(_w: Array) -> void: play(&"merchant"))
	EventBus.ware_bought.connect(func(_w: String) -> void: play(&"buy"))
	EventBus.class_evolved.connect(func(_c: String, _s: int) -> void: play(&"evolve"))
	EventBus.fusion_made.connect(func(_f: String, _s: int, _d: bool) -> void: play(&"fusion"))
	EventBus.achievement_unlocked.connect(func(_id: String) -> void: play(&"achievement"))
	EventBus.rebirth_right_earned.connect(func(_n: int) -> void: play(&"notify"))
	EventBus.rebirth_done.connect(func(_n: int) -> void: play(&"rebirth"))
	EventBus.blitz_finished.connect(func(_a: int, to: int, _m: float, _n: float) -> void:
		if to >= 1:
			play(&"coin_lump"))
	EventBus.run_intro.connect(func(_k: StringName, _s: float) -> void: play(&"revive"))
	EventBus.run_ended.connect(_on_run_ended)


## The Boss's charged attack: it starts, lands (not broken) or is broken by the player.
func _on_boss_charge(what: StringName, _p: Vector2, _v: float) -> void:
	if what == &"start":
		play(&"boss_charge")
	elif what == &"hit":
		play(&"boss_slam")
	elif what == &"broken":
		play(&"boss_stagger")


## A Boss ability (decided at the frame's end: when the charged attack started in the same moment, it speaks alone).
func _boss_skill() -> void:
	if _now() - float(_last.get(&"boss_charge", -100.0)) > 0.5:
		play(&"boss_skill")


## The hero lost health: a dull thud (small regen ticks and full heals are silent).
func _on_hero_hp(hp: float, max_hp: float) -> void:
	if _last_hp >= 0.0 and hp < _last_hp - 0.005 * max_hp:
		play(&"hero_hurt")
	_last_hp = hp


## A Mouse spell landed: the crit sound replaces the hit; Auto-Strike's hits sound softer than the player's clicks.
## (Army crits are silent: basic attacks make no sound.)
func _on_mouse_landed(_p: Vector2, manual: bool, crit: bool) -> void:
	play(&"crit" if crit else &"hit", 0.0 if manual else AUTO_DB)


## A Majimon skill landed on its main target: the element's sound (basic attacks are silent; GDD 13.3).
func _on_majimon_hit(cid: String, _evolved: bool, _enemy: Dictionary, skill: bool, primary: bool) -> void:
	if not skill or not primary:
		return
	var c: Dictionary = GameData.class_by_id.get(cid, {})
	var el := str(c.get("element", "normal"))
	play(StringName("skill_" + el) if sfx.has(StringName("skill_" + el)) else &"skill_normal")


## Run state changes: the Boss appears, or Start Floor ends the Revive stop.
func _on_state(state: int) -> void:
	var RM := RunManager
	if state == RM.State.BOSS and _prev_state != RM.State.BOSS:
		play(&"boss_appear")
	elif state == RM.State.FIGHT and _prev_state == RM.State.PREP:
		play(&"wave_start")
	if state == RM.State.IDLE:
		_last_hp = -1.0
	_prev_state = state


## End of a run: victory at the F100 gate or the Crown, silence on Retreat, otherwise defeat.
func _on_run_ended(reason: StringName, _f: int) -> void:
	match reason:
		&"gate", &"crown":
			play(&"victory")
		&"retreat":
			pass
		_:
			play(&"defeat")


## Every button clicks softly, unless a more telling sound (buy, Node, card...) started with the same press.
func _on_node_added(n: Node) -> void:
	if n is BaseButton:
		(n as BaseButton).pressed.connect(_on_button_pressed, CONNECT_DEFERRED)


## A button was pressed: the plain click, unless a more telling sound just started.
func _on_button_pressed() -> void:
	if _now() - _last_ui_sound > UI_CLICK_WINDOW:
		play(&"ui_click")
