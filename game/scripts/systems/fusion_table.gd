## Elemental Fusion (GDD 4.5, 5.4): recipes, fee, fusing stars and the auto-fusion order (same as sim.fuse_all).
class_name FusionTable
extends RefCounted


## Recipe id of two elements in data order ("fire+water"), or "" when the pair is not a recipe.
static func recipe_id(a: String, b: String) -> String:
	if GameData.fusion_by_id.has(a + "+" + b):
		return a + "+" + b
	if GameData.fusion_by_id.has(b + "+" + a):
		return b + "+" + a
	return ""


## The two elements of a recipe.
static func elements(fid: String) -> PackedStringArray:
	return fid.split("+")


## Fusion is open: the Elemental Fusion Root (rb_elemental_fusion) is owned.
static func unlocked() -> bool:
	return Profile.has_rb("rb_elemental_fusion")


## Fee on the run's current floor (Formulas.fusion_fee).
static func fee(run: RunState) -> float:
	return Formulas.fusion_fee(run.floor_num)


## Classes of a recipe that have no Evolved star now (NajiMon first); empty when the stock is ready.
static func missing(run: RunState, fid: String) -> Array[String]:
	var out: Array[String] = []
	for cid: String in ["naji"] + Array(elements(fid)):
		if int(run.evo_stars[cid]) <= 0:
			out.append(cid)
	return out


## A recipe can be fused now: Fusion open, NovajiMon and both Evolved elements have a star, the fee is affordable.
static func can_fuse(run: RunState, fid: String) -> bool:
	return unlocked() and GameData.fusion_by_id.has(fid) and missing(run, fid).is_empty() \
		and Formulas.can_afford(run.moncoin, fee(run))


## Fuses a recipe (GDD 4.5): one star and its unit power from NovajiMon and both elements, plus the fee; the Fusion
## gains a star and that power. A first fusion of the recipe joins the Collection. Returns success.
static func fuse(run: RunState, fid: String) -> bool:
	if not can_fuse(run, fid):
		return false
	var cost := fee(run)
	run.moncoin = maxf(0.0, run.moncoin - cost)
	run.fusion_bank = clampf(run.fusion_bank - cost, 0.0, run.moncoin)   # fees use the Fusion Reserve first
	var ab := elements(fid)
	var spent := {}
	for cid: String in ["naji", ab[0], ab[1]]:
		var u := float(run.evo_units[cid]) / int(run.evo_stars[cid])   # power of one star
		run.evo_stars[cid] = int(run.evo_stars[cid]) - 1
		run.evo_units[cid] = float(run.evo_units[cid]) - u
		spent[cid] = u
	if not run.fusions.has(fid):
		run.fusions[fid] = {"stars": 0, "units_naji": 0.0, "units_a": 0.0, "units_b": 0.0}
	var f: Dictionary = run.fusions[fid]
	f["stars"] = int(f["stars"]) + 1
	f["units_naji"] = float(f["units_naji"]) + float(spent["naji"])
	f["units_a"] = float(f["units_a"]) + float(spent[ab[0]])
	f["units_b"] = float(f["units_b"]) + float(spent[ab[1]])
	var discovered := Profile.discover_fusion(fid)
	Profile.bump("fusions_made")
	EventBus.fusion_made.emit(fid, int(f["stars"]), discovered)
	EventBus.army_changed.emit()
	EventBus.currency_changed.emit(&"moncoin", run.moncoin)
	return true


## The recipe the auto order makes next (sim.fuse_all): needs a NovajiMon star and two Evolved elements; recipes not
## yet made this run come first (passive stacking), then the pair with the most unit power per star; ties go to the
## later element names. favorites_only limits it to the profile's favourites. "" when none.
static func auto_choice(run: RunState, favorites_only := false) -> String:
	if int(run.evo_stars["naji"]) <= 0:
		return ""
	var avail: Array[String] = []
	for c: Dictionary in GameData.classes:
		var cid := str(c["id"])
		if cid != "naji" and int(run.evo_stars[cid]) > 0:
			avail.append(cid)
	var best := ""
	var best_key: Array = []
	for i in avail.size():
		for j in range(i + 1, avail.size()):
			var fid := recipe_id(avail[i], avail[j])
			if fid == "" or (favorites_only and not Profile.fusion_favorites.has(fid)):
				continue
			var ab := elements(fid)
			var power := float(run.evo_units[ab[0]]) / int(run.evo_stars[ab[0]]) \
				+ float(run.evo_units[ab[1]]) / int(run.evo_stars[ab[1]])
			var key: Array = [0 if run.fusions.has(fid) else 1, power, ab[0], ab[1]]
			if best == "" or _key_greater(key, best_key):
				best = fid
				best_key = key
	return best


## Tuple comparison of two auto-order keys (Python's reverse sort in sim.fuse_all).
static func _key_greater(a: Array, b: Array) -> bool:
	for i in a.size():
		if a[i] == b[i]:
			continue
		return a[i] > b[i]
	return false


## Fuses in the auto order while the fee lasts (GDD 5.4 step 3: Fusion last); returns the number of fusions.
static func auto_fuse(run: RunState, favorites_only := false) -> int:
	if not unlocked():
		return 0
	var made := 0
	while made < 50:
		var fid := auto_choice(run, favorites_only)
		if fid == "" or not fuse(run, fid):
			break
		made += 1
	return made
