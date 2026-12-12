## Root scene: switches between Main Menu, Realm, Summary, cutscenes, Node Tree and Rebirth. Esc opens the game menu
## over a run (Pause) and over the screens between runs; Settings opens from it (GDD 12.1, 12.3).
extends Control

var _screen: Control = null
var _settings: Control = null    # Settings layer while open
var _menu: Control = null       # the game menu between runs (Back, Settings, Main Menu)
var _saved_run: Variant = null   # run in progress read from the save (Continue resumes it; GDD 14.3)
var _after_cutscene := Callable()  # where a cutscene's "finished" leads (Node Tree when empty)


## Sets locale and theme, loads the last profile slot (developer flags use a throwaway profile) and opens the menu.
func _ready() -> void:
	TranslationServer.set_locale("en")
	theme = UiTheme.get_theme()
	set_anchors_preset(Control.PRESET_FULL_RECT)
	EventBus.run_ended.connect(_on_run_ended)
	_apply_cursor()
	get_window().size_changed.connect(_apply_cursor)
	add_child(load("res://scenes/ui/achievement_toast.gd").new())   # achievement toasts over every screen
	var args := OS.get_cmdline_user_args()
	for a: String in args:
		if a.begins_with("--save-dir="):  # developer: saves go to a scratch folder (developer runs then save too)
			SaveManager.dir = a.trim_prefix("--save-dir=").trim_suffix("/") + "/"
	if _dev_args(args) and SaveManager.dir == "user://":
		SaveManager.autosave = false
	else:
		_saved_run = SaveManager.load_slot(SaveManager.last_slot())
	GameSettings.window_enabled = args.is_empty()   # any developer argument keeps the command-line window
	GameSettings.apply_all()
	show_menu()
	if args.has("--menu-profiles"):  # developer: open the profile slot picker
		_screen.call("show_slots")
	if args.has("--settings"):  # developer: open the Settings layer
		open_settings()
	if args.has("--dev-profile"):  # developer: Root owned, Record Boss F50, some NodeCoin
		Profile.runs = 5
		Profile.best_floor = 57
		Profile.prologue_done = true
		Profile.nodes = {"awakening": 1, "vitality_1": 2, "sharp_click_1": 3, "coin_gain_1": 1}
		_dev_endurance(6)
		Profile.boss_killed_cycle = [10, 20, 30, 40, 50]
		Profile.nodecoin = 25000.0
		Profile.mutatecoin = 2
		show_menu()
	if args.has("--dev-act2"):  # developer: R1 with Fusion open, an army of Evolved forms and two Fusions found
		Profile.runs = 40
		Profile.prologue_done = true
		Profile.rebirths = 1
		Profile.best_floor = 100
		Profile.rebirthcoin = 2
		Profile.rb = {"rb_elemental_fusion": true, "rb_star_resonance": true}
		Profile.nodes = {"awakening": 1, "auto_upgrade": 1, "novaji_evolve": 1}
		for c: String in ["fire", "water", "light", "earth"]:
			Profile.nodes["unlock_" + c] = 1
			Profile.nodes["evolve_" + c] = 1
		_dev_endurance(6)
		Profile.fusion_collection.assign(["fire+water", "fire+light"])
		Profile.fusion_favorites.assign(["fire+water"])
		Profile.automation["exclude"] = ["earth"]
		Profile.automation["fusion_reserve"] = 0.2
		Profile.boss_killed_cycle.assign(range(10, 51, 10))
		show_menu()
	for a: String in args:
		if a.begins_with("--dev-rights="):   # developer: N Rebirth rights wait (Act 2 step bosses of this cycle are down)
			var top := Formulas.gate_floor(Profile.rebirths) + int(GameData.P["boss_every"]) * (int(a.get_slice("=", 1)) - 1)
			Profile.boss_killed_cycle.assign(range(10, top + 1, 10))
	if args.has("--dev-gate"):  # developer: the F100 gate boss is down (Rebirth waits)
		Profile.runs = 30
		Profile.prologue_done = true
		Profile.best_floor = 100
		Profile.nodes = {"awakening": 1}
		_dev_endurance(11)
		Profile.boss_killed_cycle.assign(range(10, 101, 10))
	for a: String in args:
		if a.begins_with("--test-save="):   # developer: test profile (GDD 12.5): f50, f100, r1, act2, crown
			DevSaves.apply(a.get_slice("=", 1))
			show_menu()
	if args.has("--dev-endless"):  # developer: Crown profile deep in Endless (Ascension screen, Eternal palette)
		DevSaves.apply("crown")
		Profile.asc = 12
		Profile.endless_record = 340
		Profile.endless_rewarded = 340
		Profile.eternal_power = 5
		Profile.rebirthcoin = 3
		Profile.best_floor = 340
		for f in range(210, 341, 10):
			Profile.boss_killed_cycle.append(f)
	for a: String in args:
		if a.begins_with("--dev-nodes="):   # developer: own these Nodes, e.g. --dev-nodes=kinship:2,glass_cannon:1 (Node Tree looks)
			for part: String in a.get_slice("=", 1).split(","):
				Profile.nodes[part.get_slice(":", 0)] = int(part.get_slice(":", 1))
		if a.begins_with("--dev-rebirths="):   # developer: Rebirth count (Echo branch looks)
			Profile.rebirths = int(a.get_slice("=", 1))
	if args.has("--screen=nodes"):
		show_nodes()
	if args.has("--screen=ascension"):
		show_ascension()
	if args.has("--screen=achievements"):
		show_achievements()
	if args.has("--menu"):   # developer: open the game menu over the screen (screenshots)
		open_menu.call_deferred()
	if args.has("--dev-menu"):   # developer: open the F12 menu (screenshots)
		toggle_dev_menu()
	for a: String in args:
		if a.begins_with("--toast="):   # developer: show an achievement toast (screenshots)
			EventBus.achievement_unlocked.emit.call_deferred(a.get_slice("=", 1))
	if args.has("--screen=rebirth"):
		show_rebirth()
	if args.has("--screen=cutscene"):
		_set_screen(load("res://scenes/ui/cutscene.gd").new())
	if args.has("--screen=summary"):  # developer: summary of a sample run
		var r := RunState.new()
		r.death_floor = 29
		r.floor_num = 29
		r.kills = 1482
		r.time = 822.0
		r.nc_earned = 18400.0
		r.mc_earned = 1
		r.cards_unpicked = 1
		r.death_reason = &"death"
		RunManager.run = r
		_set_screen(load("res://scenes/ui/summary.gd").new())
	if args.has("--dev-army"):  # developer: a few classes unlocked with Evolve and passives
		for id: String in ["unlock_fire", "unlock_water", "novaji_evolve", "evolve_fire", "fire_passive", "water_passive", "auto_upgrade"]:
			Profile.nodes[id] = 1
		Profile.focus["fire"] = false  # show both volley modes
	for a: String in args:
		if a.begins_with("--dev-nc="):   # developer: NodeCoin balance (Node Tree looks: some Nodes affordable, some not)
			Profile.nodecoin = float(a.get_slice("=", 1))
			EventBus.nodes_changed.emit()
		if a.begins_with("--dev-click="):   # developer: a left click at window position x,y after t s (input mapping check)
			_dev_click(a.get_slice("=", 1))
		if a.begins_with("--dev-esc="):   # developer: press Esc after each of the listed seconds, e.g. --dev-esc=2,3 (menu flow)
			for t: String in a.get_slice("=", 1).split(","):
				get_tree().create_timer(float(t)).timeout.connect(func() -> void:
					var ev := InputEventKey.new()
					ev.keycode = KEY_ESCAPE
					ev.pressed = true
					Input.parse_input_event(ev))
		if a.begins_with("--dev-cursor="):   # developer: fixed cursor at world position x,y (cursor feedback screenshots)
			RunManager.dev_cursor = Vector2(float(a.get_slice("=", 1).get_slice(",", 0)), float(a.get_slice(",", 1)))
		if a.begins_with("--dev-end="):   # developer: end the run as reason after t s, e.g. --dev-end=exhausted:3 (run end banner)
			var why := StringName(a.get_slice("=", 1).get_slice(":", 0))
			get_tree().create_timer(float(a.get_slice(":", 1))).timeout.connect(func() -> void:
				if RunManager.run != null and RunManager.state != RunManager.State.END:
					RunManager.call("_end", why))
		if a.begins_with("--dev-param="):   # developer: override one parameter, e.g. --dev-param=mouse_bolt_s:0.5
			GameData.P[a.get_slice("=", 1).get_slice(":", 0)] = float(a.get_slice(":", 1))
		if a.begins_with("--dev-stat="):   # developer: extra stat, e.g. --dev-stat=wave_density:6 (screenshots)
			RunManager.dev_bonus[a.get_slice("=", 1).get_slice(":", 0)] = float(a.get_slice(":", 1))
	if args.has("--dev-dps"):   # developer: the DPS meter starts open (screenshots)
		Profile.settings["dps_meter"] = true
	if OS.get_cmdline_user_args().has("--autoplay"):  # developer: start a run with auto strike
		RunManager.force_auto_strike = not OS.get_cmdline_user_args().has("--nostrike")
		RunManager.force_spend = not args.has("--nobuy")   # the bot buys units and Upgrades like the sim player (--nobuy: only the profile's automation)
		RunManager.force_floor_start = not args.has("--prep")   # the bot presses Start Floor at once (--prep: it waits there)
		if args.has("--prep"):   # ... and Auto Floor Start stays off, so the Revive stop can be seen
			Profile.automation["wave"] = false
		for a: String in args:
			if a.begins_with("--start="):   # developer: the start floor of the run (default: the highest)
				Profile.start_floor = a.trim_prefix("--start=").to_int()
		Guide.enabled = OS.get_cmdline_user_args().has("--guides")   # screenshots are not held by guides
		if args.has("--skip-story"):  # developer: a fresh profile goes straight to its first run
			Profile.prologue_done = true
		revive()
		if RunManager.run == null:   # the Prologue story is playing; the run starts after it
			for a: String in OS.get_cmdline_user_args():
				if a.begins_with("--shot="):
					_shot_later(a.trim_prefix("--shot="))
			return
		if args.has("--dev-army"):
			var r := RunManager.run
			r.moncoin = 4000.0
			for c: String in ["naji", "fire", "water"]:
				for i in {"naji": 13, "fire": 9, "water": 5}[c]:
					r.moncoin += Spending.unit_price(r, c)
					Spending.buy_unit(r, c)
			Spending.evolve(r, "fire")
		for a: String in args:
			if a.begins_with("--dev-boss="):   # developer: after t s jump to the boss of floor F with every hero skill unlocked and a chest on the field; optional third number: seconds later every skill is used, e.g. --dev-boss=10:2:9
				var boss_floor := int(a.get_slice("=", 1).get_slice(":", 0))
				for f: Variant in GameData.P["skill_unlock_boss"]:
					if not Profile.boss_killed_ever.has(int(f)):
						Profile.boss_killed_ever.append(int(f))
				get_tree().create_timer(float(a.get_slice(":", 1))).timeout.connect(func() -> void:
					if RunManager.run != null and RunManager.state != RunManager.State.END:
						RunManager.dev_boss(boss_floor)
						RunManager.chests.append({"pos": CombatSim.HERO_POS + Vector2(170, 48), "left": 60.0, "floor": boss_floor, "units": 1.0})
						if a.get_slice_count(":") >= 3:
							get_tree().create_timer(float(a.get_slice(":", 2))).timeout.connect(func() -> void:
								for id: String in HeroSkills.IDS:
									RunManager.use_skill(id)))
			if a.begins_with("--dev-shop="):   # developer: the Merchant comes after t s; with a second number his screen opens that many seconds later, e.g. --dev-shop=2:1
				get_tree().create_timer(float(a.get_slice("=", 1).get_slice(":", 0))).timeout.connect(func() -> void:
					RunManager.dev_shop()
					if a.get_slice_count(":") >= 2:
						get_tree().create_timer(float(a.get_slice(":", 1))).timeout.connect(func() -> void:
							if _screen_is("realm"):
								_screen.call("open_shop")))
			if a.begins_with("--dev-chest="):   # developer: a chest drops after t s; a second number opens it that many seconds later, e.g. --dev-chest=2:1.5
				get_tree().create_timer(float(a.get_slice("=", 1).get_slice(":", 0))).timeout.connect(func() -> void:
					RunManager.dev_chest()
					if a.get_slice_count(":") >= 2:
						get_tree().create_timer(float(a.get_slice(":", 1))).timeout.connect(func() -> void: RunManager.dev_chest(true)))
			if a.begins_with("--dev-skill="):   # developer: every class skill recharges in that many seconds (effect checks)
				for c: Dictionary in GameData.classes:
					c["skill_cd"] = float(a.get_slice("=", 1))
			if a.begins_with("--dev-forms="):   # developer: units of the listed classes, e.g. --dev-forms=earth:3,air:1 (effect checks)
				for part: String in a.get_slice("=", 1).split(","):
					var cid := part.get_slice(":", 0)
					if cid != "naji":
						Profile.nodes["unlock_" + cid] = 1
					RunManager.run.base[cid] = int(part.get_slice(":", 1))
					RunManager.run.purchased[cid] = int(part.get_slice(":", 1))
				StatSystem.rebuild(RunManager.run)
				EventBus.army_changed.emit()
		if args.has("--dev-act2"):   # Evolved stars ready for the Fusion Table, one Fusion on the field
			var r := RunManager.run
			r.moncoin = 1.0e6
			for c: String in ["naji", "fire", "water", "light"]:
				r.evo_stars[c] = 2
				r.evo_units[c] = 20.0
			r.fusions["fire+light"] = {"stars": 1, "units_naji": 10.0, "units_a": 10.0, "units_b": 10.0}
			r.base["water"] = 4
			r.purchased["water"] = 4
			RunManager.mark_dirty()
		for a: String in args:
			if a.begins_with("--boss="):  # developer: straight to the boss of that floor
				RunManager.dev_boss(int(a.get_slice("=", 1)))
			if a.begins_with("--tab="):  # developer: open a right-panel tab (0 Upgrade, 1 MajiMon, 2 Fusion)
				(_screen.get("panel") as Node).call_deferred("_select_tab", int(a.get_slice("=", 1)))
			if a.begins_with("--cards="):  # developer: card rights waiting (F10, F20, ...)
				for i in int(a.get_slice("=", 1)):
					RunManager.run.card_floors.append((i + 1) * int(GameData.P["card_every_floors"]))
		if args.has("--open-cards"):  # developer: open the Card Pick layer
			_screen.call_deferred("open_cards")
		if args.has("--pause"):  # developer: open the Pause overlay
			RunManager.paused = true
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--shot="):  # developer: save a screenshot after a delay, then quit
			_shot_later(a.trim_prefix("--shot="))


## Developer: sends a left click at window position "x,y[,seconds[,double]]" and prints where it landed in the world.
func _dev_click(arg: String) -> void:
	await get_tree().create_timer(float(arg.get_slice(",", 2)) if arg.get_slice_count(",") > 2 else 3.0).timeout
	var pos := Vector2(float(arg.get_slice(",", 0)), float(arg.get_slice(",", 1)))
	var mb := InputEventMouseButton.new()
	mb.button_index = MOUSE_BUTTON_LEFT
	mb.pressed = true
	mb.position = pos
	mb.global_position = pos
	mb.double_click = arg.get_slice_count(",") > 3   # a fourth field ("x,y,seconds,double") makes it a double click
	Input.parse_input_event(mb)
	await get_tree().physics_frame
	await get_tree().physics_frame
	var near := "-"
	if RunManager.run != null:
		for e in RunManager.combat.active():
			near += " %s@%s" % [e["role"], str(CombatSim.pos_of(e).round())]
	print("DEV CLICK window=%s world=%s bolts=%d enemies=%s" % [str(pos), str(RunManager.click_at.round()), RunManager.bolts.size(), near])


## Releases the custom cursor textures before the engine shuts down.
func _exit_tree() -> void:
	for shape: Input.CursorShape in [Input.CURSOR_ARROW, Input.CURSOR_POINTING_HAND]:
		Input.set_custom_mouse_cursor(null, shape)


## Sets the game's mouse cursor (art/ui/cursor.png, made with PixelLab): drawn at a whole multiple of its pixels that
## grows with the window, hot spot at the arrow tip (GDD 13.1).
func _apply_cursor() -> void:
	var tex := Visuals.texture("ui", "cursor")
	if tex == null or DisplayServer.get_name() == "headless":
		return
	var k := clampi(int(get_window().size.y / 720.0 + 0.01), 1, 4)
	var img := tex.get_image()
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	img.resize(img.get_width() * k, img.get_height() * k, Image.INTERPOLATE_NEAREST)
	for shape: Input.CursorShape in [Input.CURSOR_ARROW, Input.CURSOR_POINTING_HAND]:
		Input.set_custom_mouse_cursor(ImageTexture.create_from_image(img), shape, Visuals.CURSOR_TIP * k)


## Developer profiles: the first n Endurance Nodes at full level, so the Stamina matches the profile's Record Boss.
func _dev_endurance(n: int) -> void:
	for i in range(1, n + 1):
		Profile.nodes["endurance_%d" % i] = int(GameData.node_by_id["endurance_%d" % i]["max_lv"])


## True when the command line asks for a developer run (it must not touch the player's save).
func _dev_args(args: PackedStringArray) -> bool:
	for a: String in args:
		if a.begins_with("--dev") or a.begins_with("--screen=") or a == "--autoplay":
			return true
	return false


## Opens the main menu (Continue when a saved run waits); a notice opens its profile picker with that line.
func show_menu(notice := "") -> void:
	var m: Control = load("res://scenes/ui/main_menu.gd").new()
	m.set("notice", notice)
	if _saved_run is Dictionary:
		m.set("saved_floor", int(_saved_run["snapshot"]["run"]["floor_num"]))
	_set_screen(m)


## Revive: starts a run on the start floor chosen in the Node Tree and opens the Realm; a saved run continues from the
## start of its floor instead.
## The very first Revive plays the Prologue story first, then the first monsters come (GDD 6.2).
func revive() -> void:
	if not Profile.prologue_done and not (_saved_run is Dictionary):
		Profile.prologue_done = true
		SaveManager.request_save()
		_play_cutscene([], "", "", revive)
		return
	_set_screen(load("res://scenes/realm/realm.gd").new())
	if _saved_run is Dictionary:
		var saved: Dictionary = _saved_run
		_saved_run = null
		RunManager.resume(saved)
		return
	var last: StringName = &"" if RunManager.run == null else RunManager.run.death_reason
	RNG.seed_run(Profile.run_seed())
	RunManager.start_run(Profile.start_floor)
	RunManager.begin_intro(&"get_up" if last == &"death" else &"revive")   # a short beat: the hero rises, then the start floor


## Deletes a profile slot (its Delete button clicked twice, GDD 14.3): the files go; the active slot starts over as a new
## profile (a waiting run is dropped), another slot just becomes empty. The menu reopens on the picker with a notice.
func _delete_profile(slot: int) -> void:
	if slot == SaveManager.slot:
		RunManager.suspend()
		_saved_run = null
		SaveManager.delete_slot(slot)
		_saved_run = SaveManager.load_slot(slot)
		GameSettings.apply_all()
	else:
		SaveManager.delete_slot(slot)
	show_menu(tr("ui.menu.deleted"))


## Switches the active profile slot: the current one is saved, the chosen one loaded.
func _select_profile(slot: int) -> void:
	SaveManager.save_now()
	_saved_run = SaveManager.load_slot(slot)
	GameSettings.apply_all()
	show_menu()


## Opens the game menu (Esc, the gear button): in a run the game pauses and the Realm shows the Pause overlay; on the
## screens between runs the same card opens with Back, Settings and Main Menu. The main menu and stories have none.
func open_menu() -> void:
	if _menu != null or _settings != null:
		return
	if _in_run():
		RunManager.paused = true
		return
	if _screen == null or _screen_is("main_menu") or _screen_is("cutscene") or _screen_is("realm"):
		return
	var layer := CanvasLayer.new()
	layer.layer = 6   # under Settings (7)
	add_child(layer)
	_menu = load("res://scenes/ui/pause_menu.gd").new()
	_menu.set("in_run", false)
	_menu.set("screen", (_screen.get_script() as Script).resource_path.get_file().get_basename())
	_menu.theme = theme
	_menu.connect("settings_requested", open_settings)
	_menu.connect("quit_requested", func() -> void:
		SaveManager.save_now()
		show_menu())
	_menu.connect("closed", close_menu)
	layer.add_child(_menu)


## Closes the menu between runs.
func close_menu() -> void:
	if _menu == null:
		return
	_menu.get_parent().queue_free()
	_menu = null


## A run is being played (not ended, not suspended).
func _in_run() -> bool:
	var st := RunManager.state
	return RunManager.run != null and st != RunManager.State.END and st != RunManager.State.IDLE and _screen_is("realm")


## The current screen's script is res://.../<name>.gd.
func _screen_is(name: String) -> bool:
	return _screen != null and (_screen.get_script() as Script).resource_path.get_file() == name + ".gd"


## Opens Settings over the current screen; in a run the game pauses first (the Pause overlay waits under it).
func open_settings() -> void:
	if _settings != null:
		return
	var st := RunManager.state
	if RunManager.run != null and st != RunManager.State.END and st != RunManager.State.IDLE:
		RunManager.paused = true
	var layer := CanvasLayer.new()
	layer.layer = 7   # over Card Pick (5) and Pause (6)
	add_child(layer)
	_settings = load("res://scenes/ui/settings_screen.gd").new()
	_settings.theme = theme
	_settings.connect("closed", close_settings)
	layer.add_child(_settings)


## Closes the Settings layer.
func close_settings() -> void:
	if _settings == null:
		return
	_settings.get_parent().queue_free()
	_settings = null


## Pause → Quit: saves, stops the run and opens the menu, where Continue resumes from the start of the floor.
func quit_to_menu() -> void:
	var saved: Variant = RunManager.save_dict()
	SaveManager.save_now()
	_saved_run = null if saved == null else JSON.parse_string(JSON.stringify(saved, "", true, true))
	RunManager.suspend()
	show_menu()


## Esc is the menu key and cannot be rebound (GDD 12.3): it closes Settings when open, else toggles the game menu (the
## Pause overlay in a run, the menu card between runs). On the main menu it opens Settings.
## F12 opens the developer menu (debug builds).
func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k != null and k.pressed and not k.echo and k.keycode == KEY_F12 and OS.is_debug_build():
		toggle_dev_menu()
		get_viewport().set_input_as_handled()
		return
	if k == null or not k.pressed or k.echo or k.keycode != KEY_ESCAPE:
		return
	var screen := "" if _screen == null else (_screen.get_script() as Script).resource_path.get_file().get_basename()
	match esc_action(_settings != null, _menu != null, _in_run(), screen):
		"close_settings":
			close_settings()
		"close_menu":
			close_menu()
		"pause":
			RunManager.paused = not RunManager.paused
		"settings":
			open_settings()
		"menu":
			open_menu()
	get_viewport().set_input_as_handled()


## What Esc does: "close_settings", "close_menu", "pause" (toggles the Pause overlay of a run), "settings" (the main
## menu has no game menu), "menu" (the game menu between runs) or "" (stories and the run-end moment take no menu).
static func esc_action(settings_open: bool, menu_open: bool, in_run: bool, screen: String) -> String:
	if settings_open:
		return "close_settings"
	if menu_open:
		return "close_menu"
	if in_run:
		return "pause"
	if screen == "main_menu":
		return "settings"
	if screen == "" or screen == "cutscene" or screen == "realm":
		return ""
	return "menu"


## Developer menu (F12, debug builds only; GDD 12.5): opens or closes it; a test profile rebuilds the main menu.
func toggle_dev_menu() -> void:
	var cur := get_node_or_null("DevMenu")
	if cur != null:
		cur.queue_free()
		return
	var m: CanvasLayer = load("res://scenes/ui/dev_menu.gd").new()
	m.name = "DevMenu"
	m.connect("profile_changed", show_menu)
	add_child(m)


## A run ended: the Realm shows the run end banner for a short beat (the hero's ending clip and one word; a click
## skips it), then the next screen opens. Without a Realm on screen (or with a zero pause) it opens at once.
func _on_run_ended(reason: StringName, floor_num: int) -> void:
	if _screen != null and _screen.has_method("show_run_end") and float(GameData.P["run_end_pause_s"]) > 0.0:
		var banner: Control = _screen.call("show_run_end", reason, floor_num)
		banner.connect("finished", _after_run_end.bind(reason), CONNECT_ONE_SHOT)
	else:
		_after_run_end(reason)


## After the run end banner: the gate boss opens the Rebirth screen (the first time after the Act 1 ending); the F200
## boss plays the finale (Crown, GDD 7.4); every other run (death, exhaustion, retreat, floor limit) shows the Summary,
## then the Node Tree.
func _after_run_end(reason: StringName) -> void:
	match reason:
		&"gate":
			if Profile.rebirths == 0:
				_play_cutscene(["story.act1_end.line1", "story.act1_end.line2"], "story.act1_end.title",
					"ui.cutscene.act1", show_rebirth)
			else:
				show_rebirth()
		&"crown":
			_play_cutscene(["story.finale.line", "story.finale.relic"], "story.finale.title", "ui.cutscene.finale",
				Callable())
		&"f999":   # the Final Boss fell: Eternity Complete (GDD 8.1), then the Ascension screen
			_play_cutscene(["story.eternity.line"], "story.eternity.title", "ui.cutscene.eternity", show_ascension)
		_:
			_set_screen(load("res://scenes/ui/summary.gd").new())


## Plays a panel cutscene (empty keys = the Prologue's own), then `after` (Node Tree when not valid).
func _play_cutscene(keys: Array, title_key: String, label_key: String, after: Callable) -> void:
	var c: Control = load("res://scenes/ui/cutscene.gd").new()
	if not keys.is_empty():
		c.set("keys", keys)
		c.set("title_key", title_key)
		c.set("label_key", label_key)
	_after_cutscene = after
	_set_screen(c)


## Opens the Eternal Ascension screen (Endless; from the Node Tree or after the F999 Final Boss).
func show_ascension() -> void:
	_set_screen(load("res://scenes/ui/ascension_screen.gd").new())


## Opens the Rebirth screen (offer after the gate boss, or the Rebirth Tree from the Node Tree).
func show_rebirth() -> void:
	_set_screen(load("res://scenes/ui/rebirth_screen.gd").new())


## A screen's "finished": a cutscene goes where it was told, every other screen to the Node Tree.
func _on_screen_finished() -> void:
	var next := _after_cutscene
	_after_cutscene = Callable()
	if next.is_valid():
		next.call()
	else:
		show_nodes()


## Opens the Node Tree.
func show_nodes() -> void:
	_set_screen(load("res://scenes/ui/node_tree_screen.gd").new())


## Opens the Achievements screen (main menu; GDD 12.1).
func show_achievements() -> void:
	_set_screen(load("res://scenes/ui/achievements_screen.gd").new())


## Replaces the current screen. Screens between runs get the gear button that opens the game menu: the Node Tree has
## it in its top bar ("menu_requested"), the others get it in the top right corner.
func _set_screen(c: Control) -> void:
	close_menu()
	if _screen != null:
		_screen.queue_free()
	_screen = c
	Audio.set_screen(c)   # its music follows (GDD 13.3)
	c.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(c)
	if c.has_signal("menu_requested"):
		c.connect("menu_requested", open_menu)
	elif _screen_is("summary") or _screen_is("rebirth_screen") or _screen_is("ascension_screen"):
		var gear := UiTheme.menu_button(40.0)
		gear.position = Vector2(1232, 4)
		gear.pressed.connect(open_menu)
		c.add_child(gear)
	if c.has_signal("nodes_pressed"):
		c.connect("nodes_pressed", show_nodes)
	if c.has_signal("achievements_pressed"):
		c.connect("achievements_pressed", show_achievements)
	if c.has_signal("back_pressed"):
		c.connect("back_pressed", show_menu)
	if c.has_signal("revive_pressed"):
		c.connect("revive_pressed", revive)
	if c.has_signal("profile_selected"):
		c.connect("profile_selected", _select_profile)
	if c.has_signal("profile_deleted"):
		c.connect("profile_deleted", _delete_profile)
	if c.has_signal("settings_requested"):
		c.connect("settings_requested", open_settings)
	if c.has_signal("quit_requested"):
		c.connect("quit_requested", quit_to_menu)
	if c.has_signal("upgrade_pressed"):
		c.connect("upgrade_pressed", show_nodes)
	if c.has_signal("finished"):
		c.connect("finished", _on_screen_finished)
	if c.has_signal("rebirth_pressed"):
		c.connect("rebirth_pressed", show_rebirth)
	if c.has_signal("ascension_pressed"):
		c.connect("ascension_pressed", show_ascension)


## Developer screenshot: waits (optional "path:seconds"), saves the viewport as PNG and quits. "path:seconds:count:gap"
## saves `count` pictures `gap` seconds apart as path_00.png, path_01.png, ... (animation checks).
func _shot_later(arg: String) -> void:
	var parts := arg.split(":")
	var secs := 6.0 if parts.size() < 2 else float(parts[1])
	await get_tree().create_timer(secs).timeout
	await RenderingServer.frame_post_draw
	if parts.size() >= 4:
		for i in int(parts[2]):
			get_viewport().get_texture().get_image().save_png("%s_%02d.png" % [parts[0].trim_suffix(".png"), i])
			await get_tree().create_timer(float(parts[3])).timeout
			await RenderingServer.frame_post_draw
	else:
		get_viewport().get_texture().get_image().save_png(parts[0])
	get_tree().quit()
