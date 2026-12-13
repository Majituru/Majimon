# Majimon — Değişiklik Günlüğü

En yeni sürüm en üsttedir. Sürüm başına **bir girdi, en çok 5 satır**: ne değişti, neden, doğrulama. Yalnızca son 5 sürüm burada kalır; eskiler ve (1)–(42) ayrıntılı girdileri `docs/archive/CHANGELOG_old.md`'dedir.

## update-v0.18 – Round 7 (F40 / F50 boss damage, volley warning) (2026-12-13)
- MC Round 7: Tempest Roc (F40) ve Vulcan Wyrm (F50 Milestone) `boss_dmg` ×0,6 (vuruş Max HP'nin ~%12'si → ~%7).
- Projectile Volley 0,8 sn uyarı halkası gösterir (Multi-Strike gibi); yetenekler arası 3 sn ara (v0.14) kalır.
- Volley testi uyarı süresini bekler. Doğrulama: test / sim yok (MC kuralı); betikler derlendi. v0.13 girdisi arşive taşındı.

## update-v0.17 – Round 6b (crowd pause, softer Swarm; burst cap removed) (2026-12-13)
- MC Round 6b + AG Review 19: v0.16'nın rol başına %Max HP tavanı kaldırıldı (Vitality / Armor / Kat Öfkesi'ni değersizleştiriyordu).
- Yerine kök neden: Sürü vuruşu 0,35 → 0,21; sahnede `crowd_pause_at` (8) gövde varken bekleyen grupların saati durur (`CombatSim.advance`, `sim.fight`).
- Stamina / run süresi değişmedi (kullanıcının cevabı bekleniyor).
- Doğrulama: test / sim yok (MC kuralı); betikler derlendi. v0.12 girdisi arşive taşındı.

## update-v0.16 – Round 6 (enemy burst cap) (2026-12-13)
- MC Round 6: bir canavar rolü 3 sn'de en çok Max HP'nin %25'ini vurur (`enemy_burst_cap_pct` / `enemy_burst_window_s`, rol başına kova, Boss hariç; sim `fight` + `CombatSim.enemy_attacks`).
- Run süresi (8–15 dk hedefi) için Stamina önerisi OUTBOX'ta; değiştirilmedi (kullanıcı kararı). Grup saati değişmedi.
- Armor örnek sayısı düzeltildi (+19 → %9,5). Doğrulama: test / sim yok (MC kuralı); betikler derlendi. v0.11 girdisi arşive taşındı.

## update-v0.15 – Round 5 (armor floor) + AG Review 17 (2026-12-13)
- MC Round 5: Armor'un kestiği pay en az puanının `armor_floor_share` (0,5) katı (sim + Godot + vektör); geç katlarda %3–4'e düşüyordu.
- F35 duvarı incelendi: eğrilerde basamak yok, ordu grupların gelişine yetişemeyince gövdeler birikiyor (OUTBOX'ta açıklandı).
- AG Review 17: anlık hasar yetenekleri (Wave Blast) de `boss_ability_gap_s` arasını başlatır.
- Doğrulama: test / sim yok (MC kuralı); betikler derlendi. v0.10 girdisi arşive taşındı.

## update-v0.14 – AG Review 16 (boss ability gap, save buy mode) (2026-12-13)
- Boss hasar yetenekleri artık zincirlenmez: biri bitip hasarı indikten sonra `boss_ability_gap_s` (3 sn) başka hasar yeteneği başlamaz (`BossAI.gap_left`; ortalama DPS bütçeyle aynı, sim değişmez).
- x1 / x10 / Max seçimi anında kaydedilir (`SaveManager.request_save`).
- Doğrulama: test / sim yok (MC kuralı); betikler derlendi. v0.09 girdisi arşive taşındı.
