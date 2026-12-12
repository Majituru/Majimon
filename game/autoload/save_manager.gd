## Save files (GDD 14.3): one JSON per profile slot, atomic write (.tmp -> .bak -> .json), .bak fallback, version migration.
## Writes are requested by game events and done once at the end of the frame.
extends Node

## Current save format; migrate() lifts older files step by step.
const SAVE_VERSION := 1
## Profile slots (0..SLOTS-1).
const SLOTS := 3

var dir := "user://"          # tests point this at a scratch folder
var slot := 0                  # active profile slot
var autosave := true           # off in tests and developer runs
var _pending := false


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


## Lifts an older save to SAVE_VERSION one version at a time (none yet: version 1 is the first).
func migrate(data: Dictionary) -> Dictionary:
	var v := int(data.get("save_version", 1))
	while v < SAVE_VERSION:
		v += 1
	data["save_version"] = v
	return data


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
