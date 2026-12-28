# Majimon — Değişiklik Günlüğü

En yeni sürüm en üsttedir. Sürüm başına **bir girdi, en çok 5 satır**: ne değişti, neden, doğrulama. Yalnızca son 5 sürüm burada kalır; eskiler ve (1)–(42) ayrıntılı girdileri `docs/archive/CHANGELOG_old.md`'dedir.

## update-v0.97 – Round 56 E: Evolve ve Fusion tek alım, ★ yok (28 Aralık 2026)
- **Ne:** Evolve bir kez alınır (2 katlık gelir, güç ×2, ★ aşaması yok); sınıfın tek satırı yerinde "<Evolved> Power" olur ("Lv 0/40 · +30 base"), güç yalnızca toplam seviyeye bağlı (`Formulas.evolved_units`: ×1,05 / 10 seviye), tavan Upgrade Cap + 20. Fusion tarif başına tek alım (6 katlık gelir), parçalar harcanmaz; her tarifin tavansız Fusion Power satırı (`fp:<tarif>`).
- **Bağlı kurallar:** form ağırlığı Evolved 1 / Fusion 3 (Star Resonance ×2 / ×4, Decree +%35 / ağırlık), Twin Evolution +5 bedava seviye, yeni tarif harcama sırasında Evolve gibi tartılır ("Fusion en son" kalktı); ★ metinlerden, sahneden ve arayüzden kalktı; `stamina_late_fade_floors` 20 → 35.
- **Kayıt sürümü 3:** yıldızlı run kaydı çevrilir (`RunState.lift_stars`): yıldızlı sınıf Evolved, yıldızlı Fusion alınmış; satırlar güç düşmeyecek kadar yükselir.
- **Sim saati:** run arası süre 10–40 sn → 45–90 sn (gerçek oyunda ölçülen medyan 91 sn'nin yarısı); savaşlar ve fiyatlar aynı.
- **Doğrulama:** `r56` E 10 kontrol + `fusion` süiti; tam süit 3218 geçti (1 bilinen perf); sim (6 tohum): Act 1 2,62 sa, F200 4,57 sa, ilk Boss 15,0 dk, en uzun alımsız 119 sn; crosscheck 48/48.

## update-v0.96 – Round 56 D: Node ağacı (28 Aralık 2026)
- **Ne:** Evolve'un üst Node'u Unlock (Air / Void / Death, Fire / Earth / Light'ın Unlock'una bağlı); Unlock 1 MC + sıraya göre NodeCoin (0 … 120M), NovajiMon Evolve 20K NodeCoin; Passive / Affinity / Evolved Start fiyatı sınıfın açılış sırasına göre (`Formulas.class_slot`, `node_slot_cost`); Upgrade Cap I 5 × +20 (120), II 5 × +30 (270, üst Node'u I).
- **Profil:** `class_order` + `node_paid`; respec tam ödeneni geri verir ve sırayı siler, şablon sırasını yeniden oynar, Rebirth siler; kayıt sürümü 2 (`SaveManager._to_v2`: eski kayıt ağaç sırası, yeniden ücret yok, eski fiyat iadesi).
- **Ekran:** karo gerçek fiyatı (Unlock: MC + NodeCoin), kilitli sınıf sıradaki fiyatı gösterir; Unlock → Evolve çizgisi Passive karosunun çevresinden dolanır.
- **Neden:** kullanıcı: fiyatlar seçim sırasına göre dinamik olsun, F90'a 4 Evolve ile gelinsin, satırlar erken tavana vurmasın (MC planı Round 56 D).
- **Doğrulama:** `r56` D 13 kontrol + kayıt süiti; tam süit 3163 geçti (1 bilinen perf); sim (6 tohum): Act 1 2,31 sa, F200 4,2 sa, F90'da 6 MajiMon + 5 Evolved; crosscheck 47/48 (Act 1 < 2,5 sa ve alımsız süre 164 sn kırmızı, E'den sonra ayarlanacak).

## update-v0.95 – Round 56 C: normal floors count again (2026-12-28)
- No Overrun above the Record Boss; region-start ramp 0.5 -> 0.3 on monster HP / damage and none on Stamina drain; Back-row hit 0.3 -> 0.6 of a Front-row hit.
- Threat ramp on the floor stream only (`Formulas.threat_hp` / `threat_dmg`: 1 up to F5, linear to HP x2.1 / damage x1.3 at F25, constant after; inside `pack_hp_mult`); `attacker_cap` stays 4.
- Stamina drain x1.5^((F-50)/10) from F50 to F100 (x7.6 at F100), back to 1 at F120 (`Formulas.stamina_late_mult`); Act 1 boss HP by region `boss_hp_act1` (1, .85, .7, .85, 1, 1.3, 1.65, 1.7, 1.4, 1.7; `Formulas.boss_hp_region`).
- sim.py first, then vectors (`threat_hp`, `threat_dmg`, `stamina_late_mult`, `boss_hp_region`) and Godot; `r56` C checks, `overrun` suite updated; full suite 3079 pass, only the known perf timing.

## update-v0.94 – Round 56 B: boss calm opening, then Rage (2026-12-28)
- A Region Boss only swings for `Formulas.boss_calm_s(F)` seconds (25 s in regions 1-5, -2 s per region, 15 s from region 10; `boss_calm_*`); then it enters Rage: kit timers start, first charge `boss_charge_first_s` (6 s) later.
- Rage is shown at that moment (HUD "BOSS RAGE" badge + notice, red rings and aura on the Boss, roar); the 60 s damage growth is its second step on the same badge. `boss_dmg_mult` unchanged.
- sim.py: `boss_calm_s`, `boss_hands` (the charge's average effect only after calm + 6 + 4 s), kit timers after the calm; test vector `boss_calm_s`.
- Checks: `r56` B (calm lengths, swings only before Rage, start of kit and charge), probe `--only=boss_dps`: over 60 s a player who misses every charge takes 17-29% less, one who breaks every charge 14-21% more.

## update-v0.93 – Round 56 A: hit sync (2026-12-28)
- Back-row shots fly first: the HP drops when the bolt arrives (`CombatSim.shots`, `SHOT_S` 0.18 s; the bolt lands even if its monster died); `enemy_struck` is now always emitted in the step of the HP drop.
- Wave Blast rolls from the Boss to the hero (`BossAI.WAVE_S` 0.5 s) and hits on arrival; Laser Rain marks every beam, then strikes; ability hits carry their id (`res["ids"]`).
- Hero: red "-N" per hit (new `EventBus.hero_hit`, same-moment hits add up), hurt pose also while casting (holds 0.3 s against clicks), plain burst + tint at Minimal VFX, boss bursts x1.5.
- Checks: new `r56` suite (7 checks; 960 HP-drop steps over 10 sources x 2 VFX levels, 0 without tint + number + effect); full suite 3006 pass, only the known perf timing.
