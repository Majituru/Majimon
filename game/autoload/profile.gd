## Persistent player state (GDD 14.3); the single source of truth outside a run. SaveManager writes it.
extends Node

## Node Template slots (GDD 6.1).
const TEMPLATE_SLOTS := 5
## Lifetime counters kept in the save (achievements read them).
const STAT_KEYS := ["play_seconds", "kills", "evolves", "fusions_made", "cards_picked", "mythic_cards",
	"best_boss_kill_seconds", "best_run_blitz_floors",
	"charges_broken", "chests_opened", "wares_bought"]
## Automation choices kept in the profile (GDD 5.4): Realm Auto switches, Auto-Fusion Favorite, Fusion Reserve share,
## Excluded Classes. Auto Floor Start ("wave") starts off, the other switches on (MC Round 25).
const DEFAULT_AUTOMATION := {"upgrades": true, "cards": true, "strike": true, "wave": false, "fusion": true,
	"fusion_reserve": 0.0,
	"exclude": []}
## Settings that do not change the game (GDD 12.3); the Settings screen edits them.
const DEFAULT_SETTINGS := {
	"window_mode": "fullscreen", "numbers": "short", "dmg_numbers": "all", "vfx": "full", "skip_seen_cutscenes": true, "guides": true,
	"dps_meter": false,
	"audio": {"master": 0.8, "music": 0.6, "sfx": 0.7},
	"keys": {"tab_upgrade": "1", "tab_majimon": "2", "tab_fusion": "3", "pause": "Space",
		"revive": "R", "select_card": "K"},
}

var nodes: Dictionary = {}            # node id -> level
var class_order: Array[String] = []   # element classes in the order they were unlocked: the price slot of their nodes (GDD 6.6)
var node_paid: Dictionary = {}        # node id -> {"nc": float, "mc": int} really paid for its levels (what respec refunds)
var nodecoin := 0.0
var mutatecoin := 0
var rebirthcoin := 0
var rebirths := 0
var crown := false
var boss_killed_cycle: Array[int] = []
var cycle_cleared := 0                 # highest boss floor a run of this cycle went past by play (kill or Boss Pass): start floors
var runs := 0
var best_floor := 0                    # highest floor reached in any run (main menu)
var start_floor := 0                   # Revive start floor chosen in the Node Tree (0 = the highest; GDD 2.4)
var prologue_done := false
var automation: Dictionary = {}       # Realm Auto switches, Fusion Reserve and Excluded Classes (DEFAULT_AUTOMATION)
var rb: Dictionary = {}               # Rebirth node id -> true (GDD 7.3)
var rc_earned := 0                    # Rebirth Coin earned in total
var eternal_power := 0                # Eternal Power levels (GDD 7.4)
var resolve := 0                      # Resolve stacks (GDD 2.4): lost runs since the last new Region Boss of this cycle
var relic := false                    # Aurelia Sovereign Relic (F200 boss)
var asc := 0                          # Eternal Ascension level (GDD 8.2): Endless enemies use F - endless_asc_floors x asc
var endless_record := 0               # highest Endless floor reached (act2_last_floor until Endless starts)
var endless_rewarded := 0             # highest Endless boss floor whose RC thresholds are paid (GDD 8.1)
var eternity_complete := false        # the F999 Final Boss fell
var fusion_collection: Array[String] = []   # recipes ever fused (kept through death and Rebirth; GDD 4.5)
var fusion_favorites: Array[String] = []
var node_template := 0                # template slot Auto-Node Architect buys at run end
var backline: Array[String] = []      # classes chosen for Backline Focus (GDD 3.1)
var focus: Dictionary = {}            # class id -> true (Focus) / false (Spread) for its volley (GDD 4.2)
var buy_mode := 1                     # right panel x1 / x10 / Max (-1); saved (MC Round 4)
var hints_seen: Dictionary = {}       # one-time hint id -> true (GDD 12.4)
var hero_name := ""
var profile_seed := 0                  # run seeds come from it (GDD 14.3)
var boss_killed_ever: Array[int] = []
var templates: Array = []              # TEMPLATE_SLOTS x (null or {"nodes": {id: level}})
var stats: Dictionary = {}             # STAT_KEYS -> number
var settings: Dictionary = {}
var achievements: Array[String] = []
var evolved_classes: Array[String] = []   # classes ever Evolved (Fully Evolved achievement)


## Clears everything (new profile).
func reset() -> void:
	nodes = {}
	class_order = []
	node_paid = {}
	nodecoin = 0.0
	mutatecoin = 0
	rebirthcoin = 0
	rebirths = 0
	crown = false
	boss_killed_cycle = []
	cycle_cleared = 0
	runs = 0
	best_floor = 0
	start_floor = 0
	prologue_done = false
	automation = DEFAULT_AUTOMATION.duplicate(true)
	rb = {}
	rc_earned = 0
	eternal_power = 0
	resolve = 0
	relic = false
	asc = 0
	endless_record = int(GameData.P["act2_last_floor"])
	endless_rewarded = int(GameData.P["act2_last_floor"])
	eternity_complete = false
	fusion_collection = []
	fusion_favorites = []
	node_template = 0
	backline = []
	focus = {}
	buy_mode = 1
	hints_seen = {}
	hero_name = ""
	profile_seed = 0
	boss_killed_ever = []
	templates = []
	templates.resize(TEMPLATE_SLOTS)
	stats = {}
	for k: String in STAT_KEYS:
		stats[k] = 0.0 if k == "play_seconds" or k == "best_boss_kill_seconds" else 0
	settings = DEFAULT_SETTINGS.duplicate(true)
	achievements = []
	evolved_classes = []


## Makes the reset state valid before the first save is read; counts Evolves (and Evolved classes) for the lifetime
## stats.
func _ready() -> void:
	reset()
	EventBus.class_evolved.connect(func(cid: String, _bonus: int) -> void:
		bump("evolves")
		if not evolved_classes.has(cid):
			evolved_classes.append(cid))


## A fresh random profile seed (new profile).
func new_seed() -> void:
	var r := RandomNumberGenerator.new()
	r.randomize()
	profile_seed = r.randi()


## Seed of the next run: derived from the profile seed and the run count.
func run_seed() -> int:
	return hash([profile_seed, runs])


## First call for a hint id returns true and marks it seen (FTUE hints show once per profile, GDD 12.4).
func hint_once(id: String) -> bool:
	if hints_seen.has(id):
		return false
	hints_seen[id] = true
	SaveManager.request_save()
	return true


## Adds to a lifetime counter.
func bump(stat: String, v: float = 1.0) -> void:
	stats[stat] = stats.get(stat, 0) + (v if stat == "play_seconds" else int(v))


## The profile as save JSON (GDD 14.3 schema); run is added by SaveManager.
func to_dict() -> Dictionary:
	var st := stats.duplicate()
	st["runs"] = runs
	var rb_list: Array[String] = []
	for id: String in rb:
		if bool(rb[id]):
			rb_list.append(id)
	return {
		"profile_seed": profile_seed, "hero_name": hero_name,
		"currencies": {"nc": nodecoin, "mc": mutatecoin, "rc": rebirthcoin, "rc_earned": rc_earned},
		"nodes": nodes.duplicate(), "templates": templates.duplicate(true), "node_template": node_template,
		"class_order": class_order.duplicate(), "node_paid": node_paid.duplicate(true),
		"rebirths": rebirths, "rb_nodes": rb_list, "eternal_power": eternal_power, "relic": relic,
		"resolve": resolve,
		"endless": {"asc": asc, "record": endless_record, "rewarded": endless_rewarded, "complete": eternity_complete},
		"fusion_collection": fusion_collection.duplicate(), "fusion_favorites": fusion_favorites.duplicate(),
		"boss_killed_cycle": boss_killed_cycle.duplicate(), "boss_killed_ever": boss_killed_ever.duplicate(),
		"cycle_cleared": cycle_cleared,
		"best_floor": best_floor, "start_floor": start_floor, "crown": crown, "prologue_done": prologue_done,
		"automation": automation.duplicate(true), "backline": backline.duplicate(), "focus": focus.duplicate(),
		"buy_mode": buy_mode,
		"hints_seen": hints_seen.duplicate(), "settings": settings.duplicate(true), "stats": st,
		"achievements": achievements.duplicate(), "evolved_classes": evolved_classes.duplicate(),
	}


## Restores the profile from save JSON (JSON numbers come back as float: ints are converted).
func from_dict(d: Dictionary) -> void:
	reset()
	profile_seed = int(d.get("profile_seed", 0))
	hero_name = str(d.get("hero_name", ""))
	var cur: Dictionary = d.get("currencies", {})
	nodecoin = float(cur.get("nc", 0.0))
	mutatecoin = int(cur.get("mc", 0))
	rebirthcoin = int(cur.get("rc", 0))
	rc_earned = int(cur.get("rc_earned", 0))
	for id: String in (d.get("nodes", {}) as Dictionary):
		if GameData.node_by_id.has(id):
			nodes[id] = mini(int(d["nodes"][id]), int(GameData.node_by_id[id]["max_lv"]))
	for c in d.get("class_order", []):
		if class_unlocked(str(c)) and not class_order.has(str(c)):
			class_order.append(str(c))
	for c: String in GameData.P["slot_tree_order"]:   # a class owned without a place in the order goes last, in tree order
		if class_unlocked(c) and not class_order.has(c):
			class_order.append(c)
	var pd: Dictionary = d.get("node_paid", {})
	for id: String in pd:
		if nodes.has(id) and pd[id] is Dictionary:
			node_paid[id] = {"nc": float(pd[id].get("nc", 0.0)), "mc": int(pd[id].get("mc", 0))}
	var tl: Array = d.get("templates", [])
	for i in mini(tl.size(), TEMPLATE_SLOTS):
		if tl[i] is Dictionary:
			var tn := {}
			for id: String in (tl[i]["nodes"] as Dictionary):
				if GameData.node_by_id.has(id):
					tn[id] = mini(int(tl[i]["nodes"][id]), int(GameData.node_by_id[id]["max_lv"]))
			var to: Array[String] = []
			for c in tl[i].get("order", []):
				to.append(str(c))
			templates[i] = {"nodes": tn, "order": to}
	node_template = clampi(int(d.get("node_template", 0)), 0, TEMPLATE_SLOTS - 1)
	rebirths = int(d.get("rebirths", 0))
	for id in d.get("rb_nodes", []):
		if GameData.rb_by_id.has(str(id)):
			rb[str(id)] = true
	eternal_power = int(d.get("eternal_power", 0))
	resolve = clampi(int(d.get("resolve", 0)), 0, int(GameData.P["resolve_max"]))
	relic = bool(d.get("relic", false))
	var en: Dictionary = d.get("endless", {})
	asc = int(en.get("asc", 0))
	endless_record = int(en.get("record", endless_record))
	endless_rewarded = int(en.get("rewarded", endless_rewarded))
	eternity_complete = bool(en.get("complete", false))
	for fid in d.get("fusion_collection", []):
		if GameData.fusion_by_id.has(str(fid)) and not fusion_collection.has(str(fid)):
			fusion_collection.append(str(fid))
	for fid in d.get("fusion_favorites", []):
		if GameData.fusion_by_id.has(str(fid)) and not fusion_favorites.has(str(fid)):
			fusion_favorites.append(str(fid))
	for f in d.get("boss_killed_cycle", []):
		boss_killed_cycle.append(int(f))
	for f in d.get("boss_killed_ever", []):
		boss_killed_ever.append(int(f))
	cycle_cleared = int(d.get("cycle_cleared", record_boss()))
	best_floor = int(d.get("best_floor", 0))
	start_floor = int(d.get("start_floor", 0))
	crown = bool(d.get("crown", false))
	prologue_done = bool(d.get("prologue_done", false))
	var au: Dictionary = d.get("automation", {})
	for k: String in automation:
		if not au.has(k):
			continue
		if k == "fusion_reserve":
			automation[k] = clampf(float(au[k]), 0.0, float(GameData.P["fusion_reserve_max"]))
		elif k == "exclude":
			var ex: Array[String] = []
			for c in au[k]:
				if GameData.class_by_id.has(str(c)):
					ex.append(str(c))
			automation[k] = ex
		else:
			automation[k] = bool(au[k])
	for c in d.get("backline", []):
		backline.append(str(c))
	var fo: Dictionary = d.get("focus", {})
	for c: String in fo:
		focus[c] = bool(fo[c])
	buy_mode = int(d.get("buy_mode", 1))
	hints_seen = (d.get("hints_seen", {}) as Dictionary).duplicate()
	var saved_settings: Dictionary = d.get("settings", {})
	for k: String in saved_settings:
		if settings.has(k) and settings[k] is Dictionary and saved_settings[k] is Dictionary:
			(settings[k] as Dictionary).merge(saved_settings[k], true)   # a new key keeps its default
		elif settings.has(k):
			settings[k] = saved_settings[k]
	var st: Dictionary = d.get("stats", {})
	runs = int(st.get("runs", 0))
	for k: String in STAT_KEYS:
		if st.has(k):
			stats[k] = float(st[k]) if k == "play_seconds" or k == "best_boss_kill_seconds" else int(st[k])
	for a in d.get("achievements", []):
		achievements.append(str(a))
	for c in d.get("evolved_classes", []):
		if GameData.class_by_id.has(str(c)) and not evolved_classes.has(str(c)):
			evolved_classes.append(str(c))
	EventBus.nodes_changed.emit()


## Stores the current tree in a template slot (GDD 6.1).
func save_template(i: int) -> void:
	templates[i] = {"nodes": nodes.duplicate(), "order": class_order.duplicate()}
	SaveManager.request_save()


## Applies a template: free respec, then the template's node levels bought cheapest first while the balance lasts.
## Parents come first by construction (a level is only bought when its parent already has one). Returns levels bought.
func apply_template(i: int) -> int:
	if not templates[i] is Dictionary:
		return 0
	respec()
	return fill_template(i)


## Sum of an "add" or "count" stat over the owned Nodes alone (no run, no cards), capped like StatSystem.add.
func node_stat(stat: String) -> float:
	var v := 0.0
	for id: String in nodes:
		for e: Array in (GameData.node_by_id[id]["effects"] as Array):
			if str(e[0]) == stat:
				v += float(e[1]) * int(nodes[id])
	var cap: Variant = GameData.stats[stat]["cap"]
	return v if cap == null else minf(v, float(cap))


## Current level of a Normal Node (0 if not bought).
func node_level(id: String) -> int:
	return int(nodes.get(id, 0))


## Record Boss: highest boss floor killed in this rebirth cycle (0 = none).
func record_boss() -> int:
	var best := 0
	for f: int in boss_killed_cycle:
		best = maxi(best, f)
	return best


## True when a Rebirth node is owned.
func has_rb(id: String) -> bool:
	return bool(rb.get(id, false))


## Class is unlocked: NajiMon by the Root, the others by their Unlock node (GDD 4.2).
func class_unlocked(cid: String) -> bool:
	return node_level("awakening" if cid == "naji" else "unlock_" + cid) > 0


## The class's Evolve node is owned (GDD 4.3).
func evolve_unlocked(cid: String) -> bool:
	return node_level("novaji_evolve" if cid == "naji" else "evolve_" + cid) > 0


## The class's Evolved Start node is owned (Round 47 B): its MajiMon starts every run Evolved.
func evolved_start(cid: String) -> bool:
	return evolve_unlocked(cid) and node_level("evo_start_" + cid) > 0


## The element's passive node is owned (NajiMon has none; GDD 4.4).
func passive_active(cid: String) -> bool:
	return cid != "naji" and node_level(cid + "_passive") > 0


## True when the class's volley hits one enemy (Focus); false when its bolts split across nearby enemies (Spread).
func focus_on(cid: String) -> bool:
	return bool(focus.get(cid, int(GameData.P["volley_focus_default"]) == 1))


## Switches a class between Focus and Spread (kept across runs).
func toggle_focus(cid: String) -> void:
	focus[cid] = not focus_on(cid)
	SaveManager.request_save()


## Classes that may hit the back row directly: the player's picks, filled in class order up to the Backline Focus count.
func backline_classes(count: int) -> Array[String]:
	var out: Array[String] = []
	for c in backline:
		if out.size() < count and class_unlocked(c):
			out.append(c)
	for c: Dictionary in GameData.classes:
		var id := str(c["id"])
		if out.size() >= count:
			break
		if class_unlocked(id) and not out.has(id):
			out.append(id)
	return out


## Adds NodeCoin earned in a run (written at once, GDD 2.5).
func add_nodecoin(v: float) -> void:
	nodecoin += v
	EventBus.currency_changed.emit(&"nodecoin", nodecoin)


## Adds MutateCoin.
func add_mutatecoin(v: int) -> void:
	mutatecoin += v
	EventBus.currency_changed.emit(&"mutatecoin", float(mutatecoin))


## True when the parent of a node has at least one level (root has no parent; GDD 6.2). A chain step (Endurance II) has
## no stricter rule: its price keeps it out of reach until the lower step is nearly full (decision 12 Dec 2026 (2)).
func node_parent_ok(id: String) -> bool:
	var n: Dictionary = GameData.node_by_id[id]
	return n["parent"] == null or node_level(str(n["parent"])) > 0


## Id of an owned node that excludes this one (mutually exclusive paths, GDD 6.6), or "" when none does.
func node_barred_by(id: String) -> String:
	for x: String in GameData.node_by_id[id].get("excludes", []):
		if node_level(x) > 0:
			return x
	return ""


## Price of level L of a node in its own currency (GDD 6.6, Round 56 D): the Passive, Affinity and Evolved Start of an
## element class are priced by the slot of the class (the order it was unlocked in; a locked class shows the next slot).
func node_level_cost(id: String, L: int) -> float:
	var n: Dictionary = GameData.node_by_id[id]
	var slot: Variant = n.get("slot")
	if slot is Array and n["currency"] != "mc":
		return Formulas.node_slot_cost(str(slot[0]), Formulas.class_slot(class_order, str(slot[1])), L)
	return float(n["costs"][L - 1])


## Price of the next level of a node, or -1 when maxed.
func node_next_cost(id: String) -> float:
	var lv := node_level(id)
	if lv >= int(GameData.node_by_id[id]["max_lv"]):
		return -1.0
	return node_level_cost(id, lv + 1)


## NodeCoin fee an Unlock node costs next to its MutateCoin (GDD 6.6, Round 56 D): by the number of classes unlocked
## so far; 0 for every other node and for an owned Unlock.
func node_next_fee(id: String) -> float:
	var slot: Variant = GameData.node_by_id[id].get("slot")
	if not slot is Array or str(slot[0]) != "unlock" or node_level(id) > 0:
		return 0.0
	return Formulas.node_slot_cost("unlock", Formulas.class_slot(class_order, str(slot[1])))


## True when the next level can be bought now.
func can_buy_node(id: String) -> bool:
	var n: Dictionary = GameData.node_by_id[id]
	if rebirths < int(n.get("req_rebirth", 0)) or node_barred_by(id) != "":
		return false
	if not node_parent_ok(id):
		return false
	var cost := node_next_cost(id)
	if cost < 0.0:
		return false
	if n["currency"] == "mc":
		var fee := node_next_fee(id)
		return mutatecoin >= int(cost) and (fee <= 0.0 or Formulas.can_afford(nodecoin, fee))
	return Formulas.can_afford(nodecoin, cost)


## Buys one level of a node; returns true on success.
func buy_node(id: String) -> bool:
	if not can_buy_node(id):
		return false
	var n: Dictionary = GameData.node_by_id[id]
	var cost := node_next_cost(id)
	var fee := node_next_fee(id)
	# starts from what the owned levels cost: a node without a node_paid entry (an old save) keeps its earlier levels
	# in the record, so a later respec refunds all of them (AG R56-D)
	var paid: Dictionary = node_refund(id).duplicate()
	if n["currency"] == "mc":
		mutatecoin -= int(cost)
		nodecoin = maxf(0.0, nodecoin - fee)
		paid = {"nc": float(paid["nc"]) + fee, "mc": int(paid["mc"]) + int(cost)}
	else:
		nodecoin = maxf(0.0, nodecoin - cost)
		paid = {"nc": float(paid["nc"]) + cost, "mc": int(paid["mc"])}
	node_paid[id] = paid
	var first := node_level(id) == 0
	nodes[id] = node_level(id) + 1
	var slot: Variant = n.get("slot")
	if first and slot is Array and str(slot[0]) == "unlock" and not class_order.has(str(slot[1])):
		class_order.append(str(slot[1]))
	if first:
		for e: Array in n["effects"]:
			_auto_toggle_on(str(e[0]))
	EventBus.node_bought.emit(id, node_level(id), cost, fee)   # balance log only (Telemetry)
	EventBus.nodes_changed.emit()
	SaveManager.request_save()
	return true


## What the owned levels of a node cost: the recorded payment (node_paid), else its list prices (a save from before
## the record; SaveManager fills the nodes whose prices changed since).
func node_refund(id: String) -> Dictionary:
	if node_paid.has(id):
		return node_paid[id]
	var n: Dictionary = GameData.node_by_id[id]
	var total := 0.0
	for i in node_level(id):
		total += float(n["costs"][i])
	return {"nc": 0.0, "mc": int(total)} if n["currency"] == "mc" else {"nc": total, "mc": 0}


## Free respec: refunds every node except the root (GDD 6.1) with exactly what was paid for it, and clears the class
## order: the next tree is priced by its own order (GDD 6.6, Round 56 D).
func respec() -> void:
	for id: String in nodes.keys():
		var n: Dictionary = GameData.node_by_id[id]
		if n["parent"] == null:
			continue
		var back := node_refund(id)
		mutatecoin += int(back["mc"])
		nodecoin += float(back["nc"])
		nodes.erase(id)
		node_paid.erase(id)
	class_order = []
	EventBus.nodes_changed.emit()
	SaveManager.request_save()


## Adds a recipe to the Fusion Collection; true when it is new (GDD 4.5).
func discover_fusion(fid: String) -> bool:
	if fusion_collection.has(fid):
		return false
	fusion_collection.append(fid)
	SaveManager.request_save()
	return true


## Adds or removes a discovered recipe from the favourites (Auto-Fusion Favorite makes them).
func toggle_favorite(fid: String) -> void:
	if fusion_favorites.has(fid):
		fusion_favorites.erase(fid)
	elif fusion_collection.has(fid):
		fusion_favorites.append(fid)
	SaveManager.request_save()


## The class is in Excluded Classes: auto-spend never buys or evolves it (manual buys stay free; GDD 5.4).
func excluded(cid: String) -> bool:
	return (automation["exclude"] as Array).has(cid)


## Adds or removes a class from Excluded Classes.
func toggle_exclude(cid: String) -> void:
	var ex: Array = automation["exclude"]
	if ex.has(cid):
		ex.erase(cid)
	else:
		ex.append(cid)
	SaveManager.request_save()


## MutateCoin tier of Region Boss first kills: 0 base, 1 Mutate Abundance I, 2 Mutate Abundance II.
func mutate_tier() -> int:
	if has_rb("rb_mutate_abundance_2"):
		return 2
	return 1 if has_rb("rb_mutate_abundance_1") else 0


## Rebirth rights waiting in this cycle (GDD 7.1): one per Rebirth step boss killed (F100, F110 ... F190).
func rebirth_rights() -> int:
	return 0 if crown else Formulas.rebirth_rights(rebirths, record_boss())


## A Rebirth right waits (the Rebirth button stays on the Node screen until it is used; GDD 7.1).
func rebirth_ready() -> bool:
	return rebirth_rights() > 0


## Applies Rebirth steps without any reset: the count and the Rebirth Coin of each step (the Crown uses it for rights
## that still wait when F200 falls).
func grant_rebirth_steps(steps: int) -> void:
	if steps <= 0:
		return
	var rc := steps * int(GameData.P["rebirth_rc_per_rebirth"])
	rebirths += steps
	rebirthcoin += rc
	rc_earned += rc
	EventBus.currency_changed.emit(&"rebirthcoin", float(rebirthcoin))


## Rebirth (GDD 7.2, sim.do_rebirth): every waiting right is used at once (count and RC up by that many steps, at
## least one); the Normal tree (Root kept; Merge Mastery with Keep Merge),
## NodeCoin, MutateCoin (Mutate Abundance II: a start amount) and this cycle's bosses reset. Remembered Path counts the
## bosses up to remembered_path_floor as killed and pays their MutateCoin at once.
func do_rebirth() -> void:
	var P := GameData.P
	grant_rebirth_steps(maxi(1, rebirth_rights()))
	resolve = 0
	var keep_merge := node_level("merge_mastery") if has_rb("rb_keep_merge") else 0
	var kept := {}
	for id: String in nodes:
		if GameData.node_by_id[id]["parent"] == null:
			kept[id] = nodes[id]
	if keep_merge > 0:
		kept["merge_mastery"] = keep_merge
	nodes = kept
	class_order = []   # the next cycle's classes are priced by their new order (Round 56 D)
	for id: String in node_paid.keys():
		if not kept.has(id):
			node_paid.erase(id)
	nodecoin = 0.0
	mutatecoin = int(P["mutate_abundance_rebirth_mc"]) if has_rb("rb_mutate_abundance_2") else 0
	boss_killed_cycle = []
	cycle_cleared = 0   # Remembered Path's bosses below do not open start floors: the player must play the region
	if has_rb("rb_remembered_path"):
		var every := int(P["boss_every"])
		for f in range(every, Formulas.remembered_path_floor(rebirths) + 1, every):
			boss_killed_cycle.append(f)
			mutatecoin += Formulas.boss_mutatecoin(mutate_tier())
	EventBus.nodes_changed.emit()
	EventBus.rebirth_done.emit(rebirths)
	EventBus.currency_changed.emit(&"nodecoin", nodecoin)
	EventBus.currency_changed.emit(&"mutatecoin", float(mutatecoin))
	EventBus.currency_changed.emit(&"rebirthcoin", float(rebirthcoin))
	SaveManager.request_save()


## The 16 RC nodes (Crown and Eternal Power excluded) are all owned.
func rc_tree_complete() -> bool:
	for n: Dictionary in GameData.rebirth_nodes:
		if str(n["path"]) != "hidden" and not has_rb(str(n["id"])):
			return false
	return true


## A Rebirth node may be bought now: RC enough and parent owned; the Crown comes only with the Relic; Eternal Power
## (repeatable) opens after the Crown and the whole RC tree (GDD 7.3-7.4).
func can_buy_rb(id: String) -> bool:
	var n: Dictionary = GameData.rb_by_id[id]
	if n["special_cost"] != null:
		return false
	if not bool(n["repeatable"]) and has_rb(id):
		return false
	if n["parent"] != null and not has_rb(str(n["parent"])):
		return false
	if bool(n["repeatable"]) and not rc_tree_complete():
		return false
	return rebirthcoin >= int(n["cost"])


## Buys a Rebirth node (Eternal Power: one more level); returns success.
func buy_rb(id: String) -> bool:
	if not can_buy_rb(id):
		return false
	var n: Dictionary = GameData.rb_by_id[id]
	rebirthcoin -= int(n["cost"])
	if bool(n["repeatable"]):
		eternal_power += 1
	else:
		rb[id] = true
		if id == "rb_auto_fusion":
			automation["fusion"] = true
	EventBus.rb_bought.emit(id)
	EventBus.nodes_changed.emit()
	EventBus.currency_changed.emit(&"rebirthcoin", float(rebirthcoin))
	SaveManager.request_save()
	return true


## F200 boss (GDD 7.4): the Aurelia Sovereign Relic drops and opens the Crown of Eternity (Endless follows).
func take_relic() -> void:
	relic = true
	crown = true
	asc += int(GameData.P["crown_ascension"])   # Crown reward: Endless starts with Eternal Ascension levels (GDD 8.2)
	rb["rb_crown_of_eternity"] = true
	EventBus.nodes_changed.emit()
	SaveManager.request_save()


## Auto-Node Architect (GDD 7.3): buys the selected template's missing levels cheapest first while the balance lasts
## (no respec). Returns levels bought.
func fill_template(i: int) -> int:
	if i < 0 or i >= TEMPLATE_SLOTS or not templates[i] is Dictionary:
		return 0
	var want: Dictionary = templates[i]["nodes"]
	var order: Array = templates[i].get("order", [])
	var bought := 0
	while true:
		var next_class := ""   # the template's classes are unlocked in its own order: the prices follow that order
		for c: String in order:
			if want.has("unlock_" + c) and node_level("unlock_" + c) == 0:
				next_class = c
				break
		var best := ""
		var best_cost := INF
		for id: String in want:
			if not GameData.node_by_id.has(id) or node_level(id) >= int(want[id]) or not can_buy_node(id):
				continue
			var slot: Variant = GameData.node_by_id[id].get("slot")
			if next_class != "" and slot is Array and str(slot[0]) == "unlock" and str(slot[1]) != next_class:
				continue
			var c := node_next_cost(id)
			if GameData.node_by_id[id]["currency"] == "mc":
				c = 0.0   # MutateCoin levels do not compete with NodeCoin prices
			if c < best_cost:
				best_cost = c
				best = id
		if best == "":
			break
		buy_node(best)
		bought += 1
	return bought


## An automation switch starts on when its node is first bought (GDD 18.2).
func _auto_toggle_on(stat: String) -> void:
	if stat == "auto_upgrade":
		automation["upgrades"] = true
	elif stat == "auto_pick_cards":
		automation["cards"] = true
