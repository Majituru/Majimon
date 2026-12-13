# Majimon — Değişiklik Günlüğü

En yeni sürüm en üsttedir. Sürüm başına **bir girdi, en çok 5 satır**: ne değişti, neden, doğrulama. Yalnızca son 5 sürüm burada kalır; eskiler ve (1)–(42) ayrıntılı girdileri `docs/archive/CHANGELOG_old.md`'dedir.

## update-v0.15 – Round 5 (armor floor) + AG Review 17 (2026-12-13)
- MC Round 5: Armor'un kestiği pay en az puanının `armor_floor_share` (0,5) katı (sim + Godot + vektör); geç katlarda %3–4'e düşüyordu.
- F35 duvarı incelendi: eğrilerde basamak yok, ordu grupların gelişine yetişemeyince gövdeler birikiyor (OUTBOX'ta açıklandı).
- AG Review 17: anlık hasar yetenekleri (Wave Blast) de `boss_ability_gap_s` arasını başlatır.
- Doğrulama: test / sim yok (MC kuralı); betikler derlendi. v0.10 girdisi arşive taşındı.

## update-v0.14 – AG Review 16 (boss ability gap, save buy mode) (2026-12-13)
- Boss hasar yetenekleri artık zincirlenmez: biri bitip hasarı indikten sonra `boss_ability_gap_s` (3 sn) başka hasar yeteneği başlamaz (`BossAI.gap_left`; ortalama DPS bütçeyle aynı, sim değişmez).
- x1 / x10 / Max seçimi anında kaydedilir (`SaveManager.request_save`).
- Doğrulama: test / sim yok (MC kuralı); betikler derlendi. v0.09 girdisi arşive taşındı.

## update-v0.13 – Round 4 (Kraken, Head Start I, over-cap price, saved buy mode) (2026-12-13)
- MC Round 4: Tidebreaker Kraken (F30) hasarı bölgenin yeni `boss_dmg` çarpanıyla ×0,7 (sim + Godot); Multi-Strike 0,8 sn uyarı halkası, vuruşlar 0,4 sn arayla.
- Head Start I L4 / L5 aynı cepheye (F34 / F42): 180K / 4,4M → 30K / 120K (başka Node değişmedi).
- Tavan üstü ek çarpan `upgrade_overcap_growth` 1.5 → 1.2 (seviye başına toplam ×1,9 → ×1,5); x1 / x10 / Max profile kaydedilir.
- Doğrulama: test / sim yok (MC kuralı); betikler derlendi. v0.08 girdisi arşive taşındı.

## update-v0.12 – Round 3b (price spikes only, visible mouse splash) (2026-12-13)
- MC Round 3b + AG Review 13: v0.11'in gelir eğrisi geri alındı; yerine Act 1 duvar bölgesinde (tf 30–100) aynı cephedeki seviye sıçraması en çok ×4 (`node_spike_*`): 8 Node değişti (Upgrade Cap I L3 5,7M → 230K).
- Mouse alanı görünür: taban yarıçap 18 → 28 px × harita ölçeği, alan vuruşu çemberini çizer; Blast Radius metni yalnızca Mouse'a işlediğini söyler.
- Revive durağı Auto Majimon yokken otomatik alım yapmaz (Auto-Upgrade keseyi ordudan önce harcıyordu).
- Doğrulama: test / sim yok (MC kuralı); betikler derlendi. GDD docx / Excel bu turda yeniden üretilmedi. v0.07 girdisi arşive taşındı.

## update-v0.11 – Round 3 (auto start, auto-strike aim, mouse area, boss stamina, price curve, UI) (2026-12-13)
- Auto Floor Start durakta Auto-distribute gibi harcar, bekleyen kartta başlamaz; Auto-Strike kendisi nişan alır; Mouse'a bölgeyle büyüyen yerleşik alan (`Formulas.mouse_floor_area`).
- Region Boss'ta Stamina ×0,5; Node fiyat eğrisi tf 30–100 arasında NodeCoin gelirini izler (73 Node ucuzladı, Act 2 aynı); tüccar geç katlarda ~1 katın geliri (`Formulas.shop_price_scale`).
- MajiMon sekmesinde x1 / x10 / Max; kılavuz karartması tıklamayı geçirir; test etiketi Realm dışında gizli; sandık coin sayısının log'u dolduran anahtar hatası düzeldi.
- Doğrulama: test / sim yok (MC kuralı); betikler derlendi, `build_map --check` temiz. v0.06.1 girdisi arşive taşındı.
