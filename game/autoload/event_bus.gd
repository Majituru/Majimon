## Global signal hub: game logic emits, UI listens. Holds no state.
extends Node

## An enemy died; coins already include all multipliers.
signal enemy_killed(role: StringName, coins: float, is_boss: bool)
## A dead enemy left the field at a world position (display: its death clip plays there).
signal enemy_fell(pos: Vector2, role: StringName, is_boss: bool)
## Every enemy of a floor's stream is dead (before its boss, if any).
signal fight_cleared(floor_num: int)
## A floor is done: its stream and its boss (or Boss Pass), if any.
signal floor_cleared(floor_num: int)
## A floor boss was killed in combat.
signal boss_killed(floor_num: int, first_in_cycle: bool)
## A floor boss was skipped by Boss Pass (rewards still given).
signal boss_passed(floor_num: int)
## A card offer was generated for the oldest pending card.
signal card_offered(card_ids: Array, rerolls_left: int)
## A currency balance changed (moncoin, nodecoin, mutatecoin, rebirthcoin).
signal currency_changed(currency: StringName, value: float)
## The run state machine entered a new state.
signal run_state_changed(state: int)
## The run ended; reason is death, exhausted, retreat, cap, gate, crown or f999.
signal run_ended(reason: StringName, floor_num: int)
## An Act 2 Rebirth step boss fell: a Rebirth right was banked and the run goes on (rights = waiting now).
signal rebirth_right_earned(rights: int)
## A rebirth finished.
signal rebirth_done(rebirths: int)
## A card right was earned (every card_every_floors floors).
signal card_earned(pending: int)
## Hero health changed.
signal hero_hp_changed(hp: float, max_hp: float)
## Stamina changed (run clock, GDD 2.6).
signal stamina_changed(stamina: float, max_stamina: float)
## A Normal Node level was bought or refunded.
signal nodes_changed()
## A mouse strike landed (world position, radius) for the strike ring effect.
signal mouse_struck(pos: Vector2, radius: float)
## A Mouse spell left the hero's hand toward a world point (the hero's cast clip); manual = a click, not Auto-Strike.
signal mouse_cast(target: Vector2, manual: bool)
## A Mouse spell's damage was dealt (after mouse_struck): manual = a click, crit = it struck at least one critical hit.
signal mouse_landed(pos: Vector2, manual: bool, crit: bool)
## A fresh run waits `seconds` before its first wave while the hero's intro clip plays (kind: revive or get_up).
signal run_intro(kind: StringName, seconds: float)
## Damage was dealt to an enemy (world position) for floating numbers.
signal damage_dealt(pos: Vector2, amount: float, crit: bool)
## The Blitz scene started: floors from_floor..to_floor are crossed without a fight in `seconds` (GDD 2.4).
signal blitz_started(from_floor: int, to_floor: int, seconds: float)
## Revive skipped floors from_floor..to_floor (finished regions, GDD 2.4): they pay no coins; moncoin is the Head
## Start the run begins with (nodecoin stays 0).
signal blitz_finished(from_floor: int, to_floor: int, moncoin: float, nodecoin: float)
## Boss charged attack (GDD 3.4): what = start (weak point at pos, seconds to break it), broken, hit (damage dealt).
signal boss_charge(what: StringName, pos: Vector2, value: float)
## The Merchant arrived with an offer of wares (GDD 5.4.1).
## The Auto-Strike switch was turned on or off.
signal auto_strike_toggled(on: bool)
signal shop_offered(ware_ids: Array)
## A ware was bought from the Merchant.
signal ware_bought(ware_id: String)
## A chest dropped on the field at pos; it waits `seconds` for a click.
signal chest_dropped(pos: Vector2, seconds: float)
## A chest was opened by a click: the coins it paid.
signal chest_opened(pos: Vector2, moncoin: float, nodecoin: float)
## The army overruns this floor: it falls at once (no Stamina cost, no transition).
signal floor_overrun(floor_num: int)
## A Majimon form attacked one target (skill = true for its skill; bolts = volley bolts flying to it); the world view draws the shot.
signal majimon_attacked(cid: String, evolved: bool, target: Vector2, skill: bool, bolts: int)
## An enemy's attack landed on the hero, in the step its HP drops (display only, MC Round 27: monster sprites carry no
## baked-in fire or water; world_view draws the strike in the region's element colour). `enemy` is the monster, an
## arrived shot (CombatSim.shots) or a copy of the boss with "ability" = the ability id.
signal enemy_struck(enemy: Dictionary)
## The hero lost `amount` HP in this step (every source summed; display: number, tint and hurt pose).
signal hero_hit(amount: float)
## A Majimon form cast its skill (MC Round 27): the spell flies from the form to `enemy` for `seconds`; the damage and
## the area flash come when it lands (majimon_attacked / majimon_skill_area).
signal majimon_skill_cast(cid: String, evolved: bool, enemy: Dictionary, seconds: float)
## A Majimon attack or skill struck an enemy record (primary = its main target; the view plays the hit / skill effect).
signal majimon_hit(cid: String, evolved: bool, enemy: Dictionary, skill: bool, primary: bool)
## A Majimon skill struck its area (GDD 4.1): areas [[shape, size px], ...] (content.SKILL_SHAPES), points = world
## positions of the struck enemies, the main target first (world_view flashes the area on the ground).
signal majimon_skill_area(cid: String, evolved: bool, areas: Array, points: Array[Vector2])
## The Region Boss used a kit ability (boss_abilities.json id): HUD toast and world effects.
signal boss_ability(id: String)
## A Mouse strike shot down a boss projectile (world position).
signal projectile_destroyed(pos: Vector2)
## A Milestone Boss entered Phase 2 (GDD 3.4).
signal boss_phase()
## The Boss's calm opening ended (Round 56 B): it enters Rage, its abilities and the charged attack start now.
signal boss_rage()
## A card mechanic fired (kind: chain, kinetic, echo, nova, astral, poison_wave, freeze, frenzy, vampiric) at a world
## position with an optional radius; the world view draws a ring.
signal card_effect(kind: StringName, pos: Vector2, radius: float)
## A card was added to the run (auto = Auto-Pick).
signal card_picked(card_id: String, auto: bool)
## Units were bought or a class evolved; stats and the army rebuild.
signal army_changed()
## A class evolved (Round 56 E: one purchase); bonus = free Power levels from Twin Evolution (0 without it).
signal class_evolved(cid: String, bonus: int)
## A Fusion recipe was bought (GDD 4.5): recipe id, first time in the collection.
signal fusion_made(fid: String, discovered: bool)
## A Rebirth node was bought (or an Eternal Power level).
signal rb_bought(id: String)
## An achievement was unlocked (GDD 14.6); SteamBridge reports it, the toast shows it.
signal achievement_unlocked(id: String)
## A profile slot was loaded (or started fresh).
signal profile_loaded()
## MonCoin was paid into the run (kills, Boss reward, Boss Pass, chest); the balance log counts income from it.
signal moncoin_paid(amount: float)
## One node level was bought (cost in its own currency); the balance log writes it.
signal node_bought(id: String, level: int, cost: float, fee: float)
## The TEST-ONLY click simulator was turned on (or changed its rate) or off; the balance log writes it.
signal test_clicker_toggled(on: bool, cps: int)
