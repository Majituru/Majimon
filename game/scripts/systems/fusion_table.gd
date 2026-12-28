## Elemental Fusion (GDD 4.5, 5.4; Round 56 E): recipes, the one-time price and the auto order (same as sim.next_fusion).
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


## Price of a new recipe (Round 56 E: one purchase per recipe; Formulas.fusion_cost at the run's start floor, so it
## stays the same all run).
static func fee(run: RunState) -> float:
	return Formulas.fusion_cost(maxi(1, run.start_floor), int(StatSystem.add("wave_density")), Spending.rebirth_mult())


## Classes of a recipe that are not Evolved now (NajiMon first); empty when the parts are ready.
static func missing(run: RunState, fid: String) -> Array[String]:
	var out: Array[String] = []
	for cid: String in ["naji"] + Array(elements(fid)):
		if not run.is_evolved(cid):
			out.append(cid)
	return out


## A recipe can be bought now: Fusion open, not owned yet, NovajiMon and both elements Evolved, the price affordable.
static func can_fuse(run: RunState, fid: String) -> bool:
	return unlocked() and GameData.fusion_by_id.has(fid) and not run.has_fusion(fid) and missing(run, fid).is_empty() \
		and Formulas.can_afford(run.moncoin, fee(run))


## Buys a recipe (GDD 4.5, Round 56 E): the Fusion joins the field for the rest of the run; its parts are NOT consumed
## and stay Evolved; its strength follows the parts' Power levels and its own Fusion Power row. A first fusion of the
## recipe joins the Collection. Returns success.
static func fuse(run: RunState, fid: String) -> bool:
	if not can_fuse(run, fid):
		return false
	var cost := fee(run)
	run.moncoin = maxf(0.0, run.moncoin - cost)
	run.fusion_bank = clampf(run.fusion_bank - cost, 0.0, run.moncoin)   # recipes use the Fusion Reserve first
	run.fusions[fid] = 1
	var discovered := Profile.discover_fusion(fid)
	Profile.bump("fusions_made")
	EventBus.fusion_made.emit(fid, discovered)
	EventBus.army_changed.emit()
	EventBus.currency_changed.emit(&"moncoin", run.moncoin)
	return true


## The recipe the auto order buys next (sim.next_fusion): NovajiMon and two Evolved elements, not owned yet; the pair
## with the highest Power levels first; ties go to the later element names. favorites_only limits it to the profile's
## favourites. "" when none.
static func auto_choice(run: RunState, favorites_only := false) -> String:
	if not unlocked() or not run.is_evolved("naji"):
		return ""
	var avail: Array[String] = []
	for c: Dictionary in GameData.classes:
		var cid := str(c["id"])
		if cid != "naji" and run.is_evolved(cid):
			avail.append(cid)
	var best := ""
	var best_key: Array = []
	for i in avail.size():
		for j in range(i + 1, avail.size()):
			var fid := recipe_id(avail[i], avail[j])
			if fid == "" or run.has_fusion(fid) or (favorites_only and not Profile.fusion_favorites.has(fid)):
				continue
			var ab := elements(fid)
			var key: Array = [run.level("cp:" + ab[0]) + run.level("cp:" + ab[1]), ab[0], ab[1]]
			if best == "" or _key_greater(key, best_key):
				best = fid
				best_key = key
	return best


## Tuple comparison of two auto-order keys (Python's max in sim.next_fusion).
static func _key_greater(a: Array, b: Array) -> bool:
	for i in a.size():
		if a[i] == b[i]:
			continue
		return a[i] > b[i]
	return false
