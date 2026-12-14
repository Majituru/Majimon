## State of one run (lost on death except what Profile already holds).
class_name RunState
extends RefCounted

var start_floor := 1
var floor_num := 1
var moncoin := 0.0
var upg: Dictionary = {}          # upgrade line key -> level ("mouse_attack", "hero_vitality", "cp:<class>", "pas:<class>")
var base: Dictionary = {}         # class id -> base units on the field
var purchased: Dictionary = {}    # class id -> units bought this run (Evolve-spent included; unit price counter)
var evo_stars: Dictionary = {}    # class id -> Evolved stars
var evo_units: Dictionary = {}    # class id -> units that built those stars (power, GDD 4.3)
var cards: Dictionary = {}        # card id -> stacks (step 5)
var fusions: Dictionary = {}      # recipe id "a+b" -> {stars, units_naji, units_a, units_b} (GDD 4.5)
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
		purchased[id] = 0
		evo_stars[id] = 0
		evo_units[id] = 0.0


## True when any form of a class is on the field (passives and Power rows need this); a Fusion holds NajiMon and
## both of its elements (sim.present_classes).
func present(cid: String) -> bool:
	if int(base.get(cid, 0)) > 0 or int(evo_stars.get(cid, 0)) > 0:
		return true
	for fid: String in fusions:
		if int(fusions[fid]["stars"]) > 0 and (cid == "naji" or fid.split("+").has(cid)):
			return true
	return false


## Stars of a Fusion type (0 if never made this run).
func fusion_stars(fid: String) -> int:
	return int((fusions.get(fid, {}) as Dictionary).get("stars", 0))


## Fusion types on the field (stars > 0); with_cid limits them to recipes holding that element.
func fusion_types(with_cid := "") -> int:
	var n := 0
	for fid: String in fusions:
		if int(fusions[fid]["stars"]) > 0 and (with_cid == "" or fid.split("+").has(with_cid)):
			n += 1
	return n


## Weighted stars (GDD 4.5): every Evolved star counts 1, every Fusion star fusion_star_weight.
func weighted_stars() -> int:
	var n := 0
	for cid: String in evo_stars:
		n += int(evo_stars[cid])
	for fid: String in fusions:
		n += int(GameData.P["fusion_star_weight"]) * int(fusions[fid]["stars"])
	return n


## Class ids with any form on the field, in data order.
func present_classes() -> Array[String]:
	var out: Array[String] = []
	for c: Dictionary in GameData.classes:
		if present(str(c["id"])):
			out.append(str(c["id"]))
	return out


## Fields of the floor-start snapshot (GDD 14.3): everything a floor replays from.
const SNAPSHOT_KEYS := ["start_floor", "floor_num", "moncoin", "upg", "base", "purchased", "evo_stars", "evo_units",
	"hero_hp", "max_hp", "stamina", "max_stamina", "second_wind_used", "kills", "packs_killed", "nc_earned", "time", "record_boss", "bosses_passed", "kills_at_boss_win", "blitz_floors",
	"fusions", "fusion_bank", "asc_charges", "record_at_start", "overrun_floors", "resolve", "wares", "shop"]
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
		elif k == "fusions":
			fusions = {}
			for fid: String in (v as Dictionary):
				var f: Dictionary = v[fid]
				fusions[fid] = {"stars": int(f["stars"]), "units_naji": float(f["units_naji"]),
					"units_a": float(f["units_a"]), "units_b": float(f["units_b"])}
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
				m[key] = float(v[key]) if k == "evo_units" else int(v[key])
			set(k, m)


## Card rights waiting for a pick.
func pending_cards() -> int:
	return card_floors.size()


## Units on the field: base units plus units inside Evolved stars and Fusions.
func army_size() -> int:
	var n := 0
	for id: String in base:
		n += int(base[id]) + int(evo_units[id])
	for fid: String in fusions:
		var f: Dictionary = fusions[fid]
		n += int(float(f["units_naji"]) + float(f["units_a"]) + float(f["units_b"]))
	return n


## Level of an upgrade line.
func level(line: String) -> int:
	return int(upg.get(line, 0))
