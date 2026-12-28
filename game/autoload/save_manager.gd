## Save files (GDD 14.3): one JSON per profile slot, atomic write (.tmp -> .bak -> .json), .bak fallback, version migration.
## Writes are requested by game events and done once at the end of the frame.
extends Node

## Current save format; migrate() lifts older files step by step.
const SAVE_VERSION := 3
## Profile slots (0..SLOTS-1).
const SLOTS := 3

var dir := "user://"          # tests point this at a scratch folder
var slot := 0                  # active profile slot
var autosave := true           # off in tests and developer runs
var _pending := false
var _account: Dictionary = {}    # account.json: data shared by every profile (guides seen)
var _account_dir := ""           # dir the account data was read from ("" = not read yet)


## Saves on quit (window close) so the floor's NodeCoin guard and card state are current.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_now()


## Path of a slot file with an extension (json, bak, tmp).
func path(s: int, ext: String) -> String:
	return dir + "save_%d.%s" % [s, ext]


## Asks for a save at the end of this frame (several triggers in one frame write once).
func request_save() -> void:
	if not autosave or _pending:
		return
	_pending = true
	_flush.call_deferred()


## Deferred write of a requested save.
func _flush() -> void:
	_pending = false
	save_now()


## Writes the active slot now (no-op when autosave is off).
func save_now() -> void:
	if autosave:
		write_slot(slot, build())


## The whole save document: profile plus the run in progress (null between runs).
func build() -> Dictionary:
	var d := Profile.to_dict()
	d["save_version"] = SAVE_VERSION
	d["game_version"] = str(GameData.P.get("version", "2.0")) + ".0"
	d["run"] = RunManager.save_dict()
	return d


## Atomic write: .tmp is written and closed, the old .json becomes .bak, then .tmp becomes .json.
func write_slot(s: int, data: Dictionary) -> bool:
	DirAccess.make_dir_recursive_absolute(dir)
	var tmp := path(s, "tmp")
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		push_error("save: cannot write %s" % tmp)
		return false
	f.store_string(JSON.stringify(data, "", true, true))
	f.close()
	var json := path(s, "json")
	var bak := path(s, "bak")
	if FileAccess.file_exists(json):
		if FileAccess.file_exists(bak):
			DirAccess.remove_absolute(bak)
		DirAccess.rename_absolute(json, bak)
	return DirAccess.rename_absolute(tmp, json) == OK


## Reads a slot: the .json, or the .bak when the .json is missing or broken; {} when neither parses.
func read_slot(s: int) -> Dictionary:
	for ext: String in ["json", "bak"]:
		var p := path(s, ext)
		if not FileAccess.file_exists(p):
			continue
		var j := JSON.new()   # instance parse: a broken file is not an engine error, the .bak is tried next
		if j.parse(FileAccess.get_file_as_string(p)) != OK:
			continue
		var parsed: Variant = j.data
		if parsed is Dictionary and (parsed as Dictionary).has("save_version"):
			return migrate(parsed)
	return {}


## Lifts an older save to SAVE_VERSION one version at a time.
func migrate(data: Dictionary) -> Dictionary:
	var v := int(data.get("save_version", 1))
	while v < SAVE_VERSION:
		v += 1
		if v == 2:
			_to_v2(data)
		elif v == 3:
			_to_v3(data)
	data["save_version"] = v
	return data


## Version 3 (Round 56 E, GDD 4.3, 4.5): Evolve and Fusion are one purchase each, no stars. A run saved mid-way keeps
## its Evolved forms and Fusions, with their rows raised so nothing is weaker than it was (RunState.lift_stars).
func _to_v3(data: Dictionary) -> void:
	var saved: Variant = data.get("run")
	if not (saved is Dictionary) or not ((saved as Dictionary).get("snapshot") is Dictionary):
		return
	var r: Variant = ((saved as Dictionary)["snapshot"] as Dictionary).get("run")
	if r is Dictionary:
		RunState.lift_stars(r)


## Version 2 (Round 56 D, GDD 6.6): node prices follow the order the classes were unlocked in. An old save gets the
## tree order, is never charged again, and keeps what it really paid (the old prices) for a later respec; a node whose
## level count changed keeps at least its old effect.
func _to_v2(data: Dictionary) -> void:
	var P := GameData.P
	var owned: Dictionary = data.get("nodes", {})
	var order: Array = []
	for c: String in P["slot_tree_order"]:
		if int(owned.get("unlock_" + c, 0)) > 0:
			order.append(c)
	data["class_order"] = order
	var paid := {}
	var old_costs: Dictionary = P["legacy_node_costs"]
	for id: String in old_costs:
		var lv := int(owned.get(id, 0))
		if lv <= 0:
			continue
		var costs: Array = old_costs[id]["costs"]
		var total := 0.0
		for i in mini(lv, costs.size()):
			total += float(costs[i])
		paid[id] = {"nc": 0.0, "mc": int(total)} if str(old_costs[id]["cur"]) == "mc" else {"nc": total, "mc": 0}
	data["node_paid"] = paid
	var remap: Dictionary = P["legacy_node_levels"]
	var trees: Array = [owned]
	for t: Variant in data.get("templates", []):
		if t is Dictionary:
			trees.append(t.get("nodes", {}))
			if not t.has("order"):   # an old template replays the tree order too (AG R56-D)
				var t_order: Array = []
				for c: String in P["slot_tree_order"]:
					if int((t.get("nodes", {}) as Dictionary).get("unlock_" + c, 0)) > 0:
						t_order.append(c)
				t["order"] = t_order
	for tree: Dictionary in trees:
		for id: String in remap:
			var lv := int(tree.get(id, 0))
			if lv > 0:
				tree[id] = int((remap[id] as Array)[mini(lv, (remap[id] as Array).size()) - 1])


## Loads a slot into Profile (a fresh profile when the slot is empty) and makes it active; returns the saved run or null.
func load_slot(s: int) -> Variant:
	slot = s
	_write_meta()
	var data := read_slot(s)
	Profile.reset()
	if data.is_empty():
		Profile.new_seed()
		EventBus.profile_loaded.emit()
		return null
	Profile.from_dict(data)
	EventBus.profile_loaded.emit()
	return data.get("run")


## Deletes a slot's save files (.json, .bak, .tmp): the slot is empty again (GDD 14.3). The caller reloads the active
## slot when it is the one deleted. Settings and Steam achievements are not part of a slot and stay.
func delete_slot(s: int) -> void:
	for ext: String in ["json", "bak", "tmp"]:
		var p := path(s, ext)
		if FileAccess.file_exists(p):
			DirAccess.remove_absolute(p)


## Short facts of a slot for the profile picker ({} when empty).
func slot_info(s: int) -> Dictionary:
	var data := read_slot(s)
	if data.is_empty():
		return {}
	var st: Dictionary = data.get("stats", {})
	return {
		"name": str(data.get("hero_name", "")), "best_floor": int(data.get("best_floor", 0)),
		"runs": int(st.get("runs", 0)), "rebirths": int(data.get("rebirths", 0)), "in_run": data.get("run") != null,
	}


## Guides already shown on this computer (MC Round 22, user: once per account, not per profile): id -> true. Kept in
## account.json beside the slots, so deleting or making a profile does not show them again.
func guides_seen() -> Dictionary:
	if _account_dir != dir:
		_account_dir = dir
		_account = {}
		var p := dir + "account.json"
		if FileAccess.file_exists(p):
			var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
			if parsed is Dictionary:
				_account = parsed
		else:   # first start with account data: guides any existing profile has seen count as seen
			var g0 := {}
			for s in SLOTS:
				var hs: Variant = read_slot(s).get("hints_seen", {})
				if hs is Dictionary:
					for k: String in hs:
						if k.begins_with("guide_"):
							g0[k.trim_prefix("guide_")] = true
			_account["guides_seen"] = g0
	var g: Variant = _account.get("guides_seen", {})
	return g if g is Dictionary else {}


## Records a shown guide for every profile (only when saving is on: tests and the test profile write nothing).
func mark_guide(id: String) -> void:
	if not autosave:
		return
	var g := guides_seen()
	g[id] = true
	_account["guides_seen"] = g
	_write_account()


## Forgets every shown guide (Settings: Show guides again).
func reset_guides() -> void:
	guides_seen()
	_account["guides_seen"] = {}
	_write_account()


## Writes account.json (data shared by all profiles).
func _write_account() -> void:
	DirAccess.make_dir_recursive_absolute(dir)
	var f := FileAccess.open(dir + "account.json", FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(_account))
		f.close()


## Remembers the last active slot.
func _write_meta() -> void:
	DirAccess.make_dir_recursive_absolute(dir)
	var f := FileAccess.open(dir + "meta.json", FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"last_slot": slot}))
		f.close()


## Last active slot (0 when unknown).
func last_slot() -> int:
	var p := dir + "meta.json"
	if not FileAccess.file_exists(p):
		return 0
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
	if parsed is Dictionary:
		return clampi(int((parsed as Dictionary).get("last_slot", 0)), 0, SLOTS - 1)
	return 0
