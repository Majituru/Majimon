## State of one run (lost on death except what Profile already holds).
class_name RunState
extends RefCounted

var start_floor := 1
var floor_num := 1
var moncoin := 0.0
var upg: Dictionary = {}          # upgrade line key -> level ("mouse_attack", "hero_vitality", "cp:<class>", "pas:<class>")
var base: Dictionary = {}         # class id -> 1 while its single MajiMon is on the field in base form (Round 47 A)
var evolved: Dictionary = {}      # class id -> 1 while its MajiMon is in its Evolved form (one purchase, Round 56 E; base is 0 then)
var evo_base: Dictionary = {}     # class id -> its Power level when it evolved (the row text only; power uses the total level)
var cards: Dictionary = {}        # card id -> stacks (step 5)
var fusions: Dictionary = {}      # recipe id "a+b" -> 1: bought this run (its parts stay Evolved; power from "fp:<id>", GDD 4.5)
var wares: Dictionary = {}        # Merchant wares bought this run: id -> count (GDD 5.4.1)
var shop: Dictionary = {}         # open Merchant offer {floor, wares: [ids], unit}; empty = none
var fusion_bank := 0.0            # MonCoin set aside by Fusion Reserve (auto-buy leaves it; fees use it first)
var hero_hp := 0.0
var max_hp := 0.0
var stamina := 0.0                # run clock (GDD 2.6): drains while walking and fighting waves; 0 ends the run
var max_stamina := 0.0
var second_wind_used := false
var kills := 0
var shops := 0          # Merchants offered this run (the first sells at shop_first_mult)
var packs_killed := 0   # whole enemies (a pack counts once): Vampiric Harvest counts these
var nc_earned := 0.0
var mc_earned := 0
var rc_earned := 0                # Endless RC thresholds paid this run (GDD 8.1)
var asc_charges := 0              # Eternal Ascension charges, added to the profile when the run ends (GDD 8.2)
var record_at_start := 0          # Endless record when the run began (the Ascension band is measured from it)
var time := 0.0
var prep_time := 0.0                # seconds spent at the Revive stop (nothing is played there; the Run Summary leaves them out)
var record_boss := 0
var card_floors: Array[int] = []  # floors whose card right still waits, oldest first (GDD 9.1)
var offer: Array[String] = []     # offer shown for the oldest right; kept until a pick (Later keeps it)
var rerolls_left := 0             # free rerolls left on that offer (Card Reroll Node)
var double_left := false          # Double Card fired: one more pick from the same offer
var last_card_floor := 0          # last floor that granted a card right (a replayed floor grants none; GDD 14.3)
var nc_floor_paid := 0.0          # NodeCoin of the current floor already written to the profile (resume guard)
var nc_floor_seen := 0.0          # NodeCoin the current floor attempt has produced so far
var bosses_passed := 0
var blitz_floors := 0              # floors skipped at Revive (finished regions below the start floor, GDD 2.4)
var overrun_floors := 0            # floors that fell to Overrun
var resolve := 0                   # Resolve stacks this run started with (GDD 2.4); fixed for the whole run
var empty_start := false           # the run started at a region start with 0 MonCoin (Round 58): its first floors are softer
var kills_at_boss_win := -1        # kills when the last Region Boss of this run fell (-1: none); the Summary calls a
                                   # Stamina end right after that win "Boss defeated", not a loss (MC Round 42)
var new_boss := false              # a Region Boss was killed for the first time this cycle (clears Resolve at the end)
var cards_unpicked := 0
var death_reason: StringName = &""
var death_floor := 0


## Starts every class counter at zero.
func _init() -> void:
	for c: Dictionary in GameData.classes:
		var id := str(c["id"])
		base[id] = 0
		evolved[id] = 0


## True when any form of a class is on the field (passives and Power rows need this); a Fusion holds NajiMon and
## both of its elements (sim.present_classes).
func present(cid: String) -> bool:
	if int(base.get(cid, 0)) > 0 or is_evolved(cid):
		return true
	for fid: String in fusions:
		if cid == "naji" or fid.split("+").has(cid):
			return true
	return false


## The class's MajiMon is in its Evolved form.
func is_evolved(cid: String) -> bool:
	return int(evolved.get(cid, 0)) > 0


## The recipe was bought this run (its Fusion is on the field).
func has_fusion(fid: String) -> bool:
	return fusions.has(fid)


## Fusion types on the field; with_cid limits them to recipes holding that element.
func fusion_types(with_cid := "") -> int:
	var n := 0
	for fid: String in fusions:
		if with_cid == "" or fid.split("+").has(with_cid):
			n += 1
	return n


## Form weight (GDD 4.5, Round 56 E; Sovereign's Decree): every Evolved form counts 1, every Fusion fusion_weight.
func form_weight() -> int:
	var n := 0
	for cid: String in evolved:
		n += 1 if is_evolved(cid) else 0
	return n + int(GameData.P["fusion_weight"]) * fusions.size()


## Class ids with any form on the field, in data order.
func present_classes() -> Array[String]:
	var out: Array[String] = []
	for c: Dictionary in GameData.classes:
		if present(str(c["id"])):
			out.append(str(c["id"]))
	return out


## Lifts the packed fields of a run saved with stars (before Round 56 E) to the one-purchase model: a class with stars is
## Evolved, a Fusion with stars is owned; the Evolved row and the Fusion Power row are raised until the new power is not
## lower than the old one (old Evolved power = legacy_evolve_power_mult x (1 + legacy_evolve_star_bonus x (stars - 1)),
## an old Fusion carried its stars x the parts at legacy_evolve_power_mult).
static func lift_stars(d: Dictionary) -> void:
	if not d.has("evo_stars"):
		return
	var P := GameData.P
	var old_mult := float(P["legacy_evolve_power_mult"])
	var upg: Dictionary = d.get("upg", {})
	var stars: Dictionary = d["evo_stars"]
	var evo := {}
	var evo_at := {}
	for cid: String in stars:
		var s := int(stars[cid])
		evo[cid] = 1 if s > 0 else 0
		if s <= 0:
			continue
		var L := int(upg.get("cp:" + cid, 0))
		evo_at[cid] = L
		var old := Formulas.class_units(L) * old_mult * (1.0 + float(P["legacy_evolve_star_bonus"]) * (s - 1))
		while Formulas.evolved_units(L) < old and L < 5000:
			L += 1
		if L > 0:
			upg["cp:" + cid] = L
	var owned := {}
	var fus: Dictionary = d.get("fusions", {})
	for fid: String in fus:
		var s := int((fus[fid] as Dictionary).get("stars", 0)) if fus[fid] is Dictionary else int(fus[fid])
		if s <= 0:
			continue
		owned[fid] = 1
		var lv := 0
		while Formulas.fusion_units(lv) * float(P["evolve_power_mult"]) < s * old_mult and lv < 5000:
			lv += 1
		if lv > 0:
			upg["fp:" + fid] = lv
	d.erase("evo_stars")
	d["evolved"] = evo
	d["evo_base"] = evo_at
	d["fusions"] = owned
	d["upg"] = upg


## Fields of the floor-start snapshot (GDD 14.3): everything a floor replays from.
const SNAPSHOT_KEYS := ["start_floor", "floor_num", "moncoin", "upg", "base", "evolved", "evo_base",
	"hero_hp", "max_hp", "stamina", "max_stamina", "second_wind_used", "kills", "packs_killed", "nc_earned", "time", "record_boss", "bosses_passed", "kills_at_boss_win", "blitz_floors",
	"fusions", "fusion_bank", "asc_charges", "record_at_start", "overrun_floors", "resolve", "wares", "shop", "empty_start"]
## Fields saved live (they change mid-floor and must not replay): cards and rights, MutateCoin count.
const LIVE_KEYS := ["cards", "card_floors", "offer", "rerolls_left", "double_left", "last_card_floor", "mc_earned",
	"rc_earned", "new_boss"]


## The listed fields as JSON-ready values.
func pack(keys: Array) -> Dictionary:
	var d := {}
	for k: String in keys:
		var v: Variant = get(k)
		d[k] = v.duplicate(true) if v is Dictionary or v is Array else v
	return d


## Restores listed fields from JSON (numbers come back as float: int fields and int maps are converted).
func unpack(d: Dictionary) -> void:
	for k: String in d:
		if not k in self:
			continue
		var cur: Variant = get(k)
		var v: Variant = d[k]
		if cur is int:
			set(k, int(v))
		elif cur is float:
			set(k, float(v))
		elif cur is bool:
			set(k, bool(v))
		elif k == "card_floors":
			card_floors.clear()
			for x in v:
				card_floors.append(int(x))
		elif k == "offer":
			offer.clear()
			for x in v:
				offer.append(str(x))
		elif k == "evolved":   # every class keeps its entry, whatever the save holds
			for cid: String in (v as Dictionary):
				evolved[cid] = int(v[cid])
		elif k == "fusions":
			fusions = {}
			for fid: String in (v as Dictionary):
				if GameData.fusion_by_id.has(fid):
					fusions[fid] = 1
		elif k == "shop":
			shop = {}
			if not (v as Dictionary).is_empty():
				var ids: Array[String] = []
				for x in v["wares"]:
					ids.append(str(x))
				shop = {"floor": int(v["floor"]), "wares": ids, "unit": float(v["unit"])}
		elif cur is Dictionary:
			var m := {}
			for key: String in (v as Dictionary):
				m[key] = int(v[key])
			set(k, m)


## Card rights waiting for a pick.
func pending_cards() -> int:
	return card_floors.size()


## Level of an upgrade line.
func level(line: String) -> int:
	return int(upg.get(line, 0))
