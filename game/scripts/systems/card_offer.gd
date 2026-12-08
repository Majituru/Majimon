## Card offers (GDD 9.2-9.3): rarity weights with Card Luck, eligibility on the field, weighted offer without
## duplicates, Auto-Pick rule. Same algorithm as tools/sim.py make_offer; every draw uses RNG.card_rng.
class_name CardOffer
extends RefCounted


## Rarity ids in order, lowest first.
static func rarities() -> Array:
	return GameData.cards["rarities"]


## Rarity weights: base + Card Luck I/II deltas per level; Mythic Awakening multiplies Mythic; negatives count as 0.
static func rarity_weights() -> Dictionary:
	var c: Dictionary = GameData.cards
	var l1 := Profile.node_level("card_luck_1")
	var l2 := Profile.node_level("card_luck_2")
	var w := {}
	for r: String in rarities():
		var v := float(c["rarity_weights"][r]) + float(c["luck1_delta"][r]) * l1 + float(c["luck2_delta"][r]) * l2
		if r == "mythic" and Profile.has_rb("rb_mythic_awakening"):
			v *= float(c["mythic_awakening_mult"])
		w[r] = maxf(0.0, v)
	return w


## Fusion types on the field (Sovereign's Decree and Cataclysmic Convergence need them).
static func fusion_types(run: RunState) -> int:
	return run.fusion_types()


## The card may be offered: stack not full and its requirement met by forms on the field (GDD 9.3 step 1).
static func eligible(card: Dictionary, run: RunState) -> bool:
	if int(run.cards.get(card["id"], 0)) >= int(card["max_stack"]):
		return false
	if card["req"] == null:
		return true
	var req := str(card["req"])
	var pres := run.present_classes()
	if req.begins_with("class:"):
		return pres.has(req.substr(6))
	if req.begins_with("classes:"):
		var ab := req.substr(8).split("+")
		return pres.has(ab[0]) and pres.has(ab[1])
	if req == "elements>=3":
		var n := 0
		for cid in pres:
			if str(GameData.class_by_id[cid]["element"]) != "normal":
				n += 1
		return n >= 3
	if req.begins_with("mythic_awakening+fusions>="):
		return Profile.has_rb("rb_mythic_awakening") and fusion_types(run) >= int(req.get_slice(">=", 1))
	return false


## Offer size: card_choices_base + Card Choice.
static func choices() -> int:
	return int(GameData.P["card_choices_base"]) + int(StatSystem.add("card_choices"))


## A weighted offer of up to n card ids without duplicates: draw a rarity among those with a card left, then a card.
static func generate(run: RunState, n: int) -> Array[String]:
	var w := rarity_weights()
	var pool: Array[Dictionary] = []
	for c: Dictionary in GameData.cards["cards"]:
		if eligible(c, run):
			pool.append(c)
	var offer: Array[String] = []
	for slot in n:
		var avail := {}
		var tot := 0.0
		for r: String in rarities():
			if float(w[r]) <= 0.0:
				continue
			for c in pool:
				if c["rarity"] == r and not offer.has(str(c["id"])):
					avail[r] = float(w[r])
					tot += float(w[r])
					break
		if avail.is_empty():
			break
		var x := RNG.card_rng.randf() * tot
		var acc := 0.0
		var pick := str(avail.keys()[-1])
		for r: String in avail:
			acc += float(avail[r])
			if x <= acc:
				pick = r
				break
		var cands: Array[String] = []
		for c in pool:
			if c["rarity"] == pick and not offer.has(str(c["id"])):
				cands.append(str(c["id"]))
		offer.append(cands[RNG.card_rng.randi_range(0, cands.size() - 1)])
	return offer


## Stacks held of cards that carry a stat (Chilling Field area grows per stack).
static func stacks_with(run: RunState, stat: String) -> int:
	var k := 0
	for cid: String in run.cards:
		for e: Array in GameData.card_by_id[cid]["effects"]:
			if str(e[0]) == stat:
				k += int(run.cards[cid])
	return k


## Rate stat of stacking cards: 1 + sum over cards of stacks x (value - 1) (Tremor Echo, Abyssal Fracture).
static func stack_rate(run: RunState, stat: String) -> float:
	var r := 1.0
	for cid: String in run.cards:
		for e: Array in GameData.card_by_id[cid]["effects"]:
			if str(e[0]) == stat:
				r += int(run.cards[cid]) * (float(e[1]) - 1.0)
	return r


## Rank of a rarity (0 = Common).
static func rank(card_id: String) -> int:
	return rarities().find(str(GameData.card_by_id[card_id]["rarity"]))


## Auto-Pick Cards rule: highest rarity, leftmost on ties (tools/sim.py pick_card_auto).
static func auto_pick(offer: Array[String]) -> String:
	var best := offer[0]
	for id in offer:
		if rank(id) > rank(best):
			best = id
	return best
