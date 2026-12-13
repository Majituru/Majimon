## Guides (GDD 12.4): the first time the player can use a feature the game stops, lights the place up and says how.
## An action guide ends when the player does the thing; an info guide ends with "Got it". Each shows once on this
## computer, for every profile (MC Round 22); Settings can show them again.
class_name Guide
extends RefCounted

## Guide ids in the order they are checked.
const STEPS: Array[String] = ["charge", "chest", "upgrades", "buy_majimon", "evolve", "card_ready", "start_wave", "shop",
	"skill", "fusion", "auto_strike", "over_cap", "new_skill_rally", "new_skill_guard"]
## Guides that only explain (closed with "Got it"); the others wait for the player's action.
const INFO: Array[String] = ["new_skill_rally", "new_skill_guard", "fusion", "auto_strike", "over_cap"]
## Seconds between two guides, so they never chain without a breath.
const GAP_S := 2.5

## Off for tests, the bot and developer screenshots.
static var enabled := true
static var _start: Dictionary = {}   # values remembered when a guide opens (levels, counters)


## The guide was already shown on this profile or on any other profile of this computer.
static func seen(id: String) -> bool:
	return Profile.hints_seen.has("guide_" + id) or SaveManager.guides_seen().has(id)


## Marks a guide as shown, on this profile and for the whole account.
static func mark(id: String) -> void:
	Profile.hints_seen["guide_" + id] = true
	SaveManager.mark_guide(id)
	SaveManager.request_save()


## Settings: every guide shows once more (account list and this profile's marks are cleared).
static func reset_seen() -> void:
	SaveManager.reset_guides()
	for id: String in STEPS:
		Profile.hints_seen.erase("guide_" + id)
	SaveManager.request_save()


## Guides are on in the settings and for this session.
static func active() -> bool:
	return enabled and bool(Profile.settings.get("guides", true))


## The first guide whose moment has come ("" when none): the run is in play and the feature can be used right now.
static func due(run: RunState, st: int) -> String:
	if run == null or not active():
		return ""
	var fighting: bool = st == RunManager.State.FIGHT or st == RunManager.State.BOSS
	var prep: bool = st == RunManager.State.PREP
	if not (fighting or prep or st == RunManager.State.FLOOR_TRANSITION) or RunManager.intro_left > 0.0:
		return ""
	for id in STEPS:
		if not seen(id) and _ready_now(id, run, fighting):
			return id
	return ""


## The moment of one guide has come.
static func _ready_now(id: String, run: RunState, fighting: bool) -> bool:
	var RM: Node = RunManager
	match id:
		"charge":
			return RM.charge_left > 0.0
		"chest":
			return not (RM.chests as Array).is_empty()
		"upgrades":
			return Formulas.can_afford(run.moncoin, Spending.price(run, "mouse_attack", 1))
		"buy_majimon":
			return Profile.class_unlocked("naji") and int(run.purchased["naji"]) == 0 \
				and Formulas.can_afford(run.moncoin, Spending.unit_price(run, "naji"))
		"evolve":
			return evolve_class(run) != ""
		"card_ready":
			return run.pending_cards() > 0 and not RM.auto_pick_on()
		"shop":
			return not run.shop.is_empty()
		"skill":
			return fighting and ready_skill() != "" and not RM.combat.active().is_empty()
		"fusion":
			return FusionTable.unlocked() and FusionTable.auto_choice(run) != ""
		"auto_strike":
			return fighting and StatSystem.flag("auto_strike") and run.time > 1.5
		"start_wave":
			return RM.state == RunManager.State.PREP
		"over_cap":
			return over_cap_line(run) != ""
		"new_skill_rally", "new_skill_guard":   # a later skill's first ready moment: its name and key (MC Round 12)
			return fighting and seen("skill") and RM.skills.ready(id.trim_prefix("new_skill_"))
	return false


## Remembers where the player stands when a guide opens (to see the action happen).
static func begin(id: String, run: RunState) -> void:
	_start = {"mouse": run.level("mouse_attack"), "naji": int(run.purchased["naji"]), "evolves": int(Profile.stats["evolves"]),
		"skills": int(Profile.stats["skills_used"]), "cards": run.pending_cards(), "class": evolve_class(run), "id": id}


## The player did what the guide shows (or it is no longer possible): the guide closes and the game goes on.
static func done(id: String, run: RunState) -> bool:
	var RM: Node = RunManager
	if run == null or RunManager.state == RunManager.State.END:
		return true
	match id:
		"charge":
			return RM.charge_left <= 0.0
		"chest":
			return (RM.chests as Array).is_empty()
		"upgrades":
			return run.level("mouse_attack") > int(_start.get("mouse", 0))
		"buy_majimon":
			return int(run.purchased["naji"]) > int(_start.get("naji", 0))
		"evolve":
			return int(Profile.stats["evolves"]) > int(_start.get("evolves", 0)) or evolve_class(run) == ""
		"card_ready":
			return RM.card_open or run.pending_cards() < int(_start.get("cards", 1))
		"shop":
			return RM.card_open or run.shop.is_empty()
		"skill":
			return int(Profile.stats["skills_used"]) > int(_start.get("skills", 0))
		"start_wave":
			return RM.state != RunManager.State.PREP
	return false


## The first class that can Evolve now ("" when none).
static func evolve_class(run: RunState) -> String:
	for c: String in run.base:
		if Spending.evolve_ready(run, c):
			return c
	return ""


## The first always-visible Upgrade row over its soft cap ("" when none): the Upgrade Cap hint (MC Round 9b).
static func over_cap_line(run: RunState) -> String:
	if run == null:
		return ""
	var lines: Array[String] = []
	lines.assign(Spending.ALWAYS_LINES)
	lines.append_array(Spending.class_lines(run))   # MajiMon Power rows too (AG Review 24)
	for line: String in lines:
		if not line.begins_with("sk:") and Spending.over_cap(run, line):
			return line
	return ""


## The first hero skill that is ready ("" when none).
static func ready_skill() -> String:
	for id in HeroSkills.IDS:
		if RunManager.skills.ready(id):
			return id
	return ""
