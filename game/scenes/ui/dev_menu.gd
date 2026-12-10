## Developer menu (GDD 12.5, 14.6): F12 in debug builds only. Loads the late-game test profiles, adds currencies and
## jumps to the next boss. Developer-only: its labels are plain English on purpose (GDD 14.6 exception; never in a
## release build, so they are not game text).
extends CanvasLayer

## Main scene asks to rebuild the current screen after a profile change.
signal profile_changed

var _box: VBoxContainer


## Builds the panel.
func _ready() -> void:
	layer = 9
	var pc := PanelContainer.new()
	var sb := UiTheme.card(16, Color("#2A1830"))
	sb.border_color = Color("#FF7AA2")
	sb.set_border_width_all(2)
	pc.add_theme_stylebox_override("panel", sb)
	pc.position = Vector2(16, 16)
	add_child(pc)
	_box = VBoxContainer.new()
	_box.add_theme_constant_override("separation", 6)
	pc.add_child(_box)
	_box.add_child(UiTheme.label("DEV (F12)", 16, Color("#FF7AA2"), "button"))
	# "Rebirth N" = how many times the profile has been reborn (the old labels said R1 / R5)
	_add("Test profile: Act 1, record Boss F50", func() -> void: _load("f50"))
	_add("Test profile: Act 1, F100 gate ahead (record F90)", func() -> void: _load("f100"))
	_add("Test profile: Rebirth 1, fresh start", func() -> void: _load("r1"))
	_add("Test profile: Act 2 frontier (record past F150)", func() -> void: _load("act2"))
	_add("Test profile: Crown, Endless from F201", func() -> void: _load("crown"))
	_add("+1000 floor drops of MonCoin", _add_moncoin)
	_add("+1000 floor drops of NodeCoin", func() -> void:
		Profile.add_nodecoin(Formulas.nodecoin(maxi(1, Profile.best_floor), false) * 1000.0))
	_add("+5 MutateCoin", func() -> void: Profile.add_mutatecoin(5))
	_add("+5 Rebirth Coin", func() -> void:
		Profile.rebirthcoin += 5
		EventBus.currency_changed.emit(&"rebirthcoin", float(Profile.rebirthcoin)))
	_add("Jump to the next boss", _next_boss)
	_add("Check achievements", func() -> void: AchievementSystem.unlock_new())
	_add("Close", queue_free)


## One menu button.
func _add(text: String, cb: Callable) -> void:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(280, 34)
	b.add_theme_font_size_override("font_size", 14)
	b.pressed.connect(cb)
	_box.add_child(b)


## Loads a test profile and rebuilds the screen. Saving stops until the game restarts, so the test profile never
## overwrites the player's own save slot.
func _load(kind: String) -> void:
	if RunManager.run != null and RunManager.state != RunManager.State.END:
		RunManager.suspend()
	SaveManager.autosave = false
	DevSaves.apply(kind)
	profile_changed.emit()


## Adds MonCoin to the running run (1000 Front-row drops of the current floor).
func _add_moncoin() -> void:
	var run := RunManager.run
	if run == null:
		return
	run.moncoin += Formulas.moncoin(run.floor_num) * 1000.0
	EventBus.currency_changed.emit(&"moncoin", run.moncoin)


## Fights the boss of the current ten-floor block now.
func _next_boss() -> void:
	var run := RunManager.run
	if run == null or RunManager.state == RunManager.State.END:
		return
	var every := int(GameData.P["boss_every"])
	var F := mini((run.floor_num + every - 1) / every * every, Formulas.max_floor(Profile.rebirths, Profile.crown))
	RunManager.dev_boss(F)
