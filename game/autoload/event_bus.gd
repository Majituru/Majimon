## Global signal hub: game logic emits, UI listens. Holds no state.
extends Node

## An enemy died; coins already include all multipliers.
signal enemy_killed(role: StringName, coins: float, is_boss: bool)
## A dead enemy left the field at a world position (display: its death clip plays there).
signal enemy_fell(pos: Vector2, role: StringName, is_boss: bool)
## Every enemy of a wave is dead.
signal wave_cleared(floor_num: int, wave: int)
## The last wave (and boss, if any) of a floor is done.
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
## A Mouse spell left the hero's hand toward a world point (the hero's cast clip).
signal mouse_cast(target: Vector2)
## A fresh run waits `seconds` before its first wave while the hero's intro clip plays (kind: revive or get_up).
signal run_intro(kind: StringName, seconds: float)
## Damage was dealt to an enemy (world position) for floating numbers.
signal damage_dealt(pos: Vector2, amount: float, crit: bool)
## The Blitz guard fired on a floor: leftovers come as normal waves.
signal blitz_ended(floor_num: int)
## A Majimon form attacked one target (skill = true for its skill; bolts = volley bolts flying to it); the world view draws the shot.
signal majimon_attacked(cid: String, evolved: bool, target: Vector2, skill: bool, bolts: int)
## A Majimon attack or skill struck an enemy record (primary = its main target; the view plays the hit / skill effect).
signal majimon_hit(cid: String, evolved: bool, enemy: Dictionary, skill: bool, primary: bool)
## The Region Boss used a kit ability (boss_abilities.json id): HUD toast and world effects.
signal boss_ability(id: String)
## A Mouse strike shot down a boss projectile (world position).
signal projectile_destroyed(pos: Vector2)
## A Milestone Boss entered Phase 2 (GDD 3.4).
signal boss_phase()
## A card mechanic fired (kind: chain, kinetic, echo, nova, astral, poison_wave, freeze, frenzy, vampiric) at a world
## position with an optional radius; the world view draws a ring.
signal card_effect(kind: StringName, pos: Vector2, radius: float)
## A card was added to the run (auto = Auto-Pick).
signal card_picked(card_id: String, auto: bool)
## Units were bought or a class evolved; stats and the army rebuild.
signal army_changed()
## A class evolved (stars gained this time).
signal class_evolved(cid: String, stars: int)
## A Fusion was made (GDD 4.5): recipe id, its stars now, first time in the collection.
signal fusion_made(fid: String, stars: int, discovered: bool)
## A Rebirth node was bought (or an Eternal Power level).
signal rb_bought(id: String)
## An achievement was unlocked (GDD 14.6); SteamBridge reports it, the toast shows it.
signal achievement_unlocked(id: String)
## A profile slot was loaded (or started fresh).
signal profile_loaded()
