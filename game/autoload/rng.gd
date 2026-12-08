## The only sources of randomness: combat, card offers and Twin Evolution.
extends Node

var combat_rng := RandomNumberGenerator.new()
var card_rng := RandomNumberGenerator.new()
var twin_rng := RandomNumberGenerator.new()


## Seeds all three generators from one run seed.
func seed_run(run_seed: int) -> void:
	combat_rng.seed = hash([run_seed, "combat"])
	card_rng.seed = hash([run_seed, "card"])
	twin_rng.seed = hash([run_seed, "twin"])


## Returns the generator states for saving.
func get_states() -> Dictionary:
	return {"combat": combat_rng.state, "card": card_rng.state, "twin": twin_rng.state}


## Restores generator states from a save.
func set_states(s: Dictionary) -> void:
	combat_rng.state = int(s.get("combat", 0))
	card_rng.state = int(s.get("card", 0))
	twin_rng.state = int(s.get("twin", 0))
