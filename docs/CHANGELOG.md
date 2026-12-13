# Majimon — Değişiklik Günlüğü

En yeni sürüm en üsttedir. Sürüm başına **bir girdi, en çok 5 satır**: ne değişti, neden, doğrulama. Yalnızca son 5 sürüm burada kalır; eskiler ve (1)–(42) ayrıntılı girdileri `docs/archive/CHANGELOG_old.md`'dedir.

## update-v0.25 – Round 12 (later skill guides) (2026-12-13)
- MC Round 12: Rally ve Guard ilk kez hazır olunca birer kez bilgi kılavuzu (`Guide` "skill_rally" / "skill_guard"; adı, tuşu, ne yaptığı, düğmeyi gösterir).
- AG Review 24: `Guide.over_cap_line` run yokken boş döner ve MajiMon Power satırlarına da bakar.
- Resolve değişmedi (kullanıcının kararı bekleniyor). Doğrulama: test / sim yok (MC kuralı); betikler derlendi. v0.19 girdisi arşive taşındı.

## update-v0.24 – Round 11b (milestone boss HP change reverted) (2026-12-13)
- MC Round 11b: F50 Boss v0.22 ile ilk denemede kesildi (sorun Boss'a yorgun varmaktı); v0.23'ün `milestone_boss_hp_mult` 1.0'ı geri alındı (yine 1.3).
- Doğrulama: test / sim yok (MC kuralı). v0.18 girdisi arşive taşındı.

## update-v0.23 – Round 11 (milestone boss HP) (2026-12-13)
- MC Round 11: `milestone_boss_hp_mult` 1.3 → 1.0 (F50 Vulcan Wyrm 27,0M → 20,8M can; F40 → F50 adımı ×12,6 → ×9,7, diğer bölge adımları ×10–11).
- Boss canı eğrisinin oyuncunun tek hedef DPS'ine göre yeniden ayarı sim ister; OUTBOX'ta önerildi, yapılmadı.
- Doğrulama: test / sim yok (MC kuralı); betikler derlendi. v0.17 girdisi arşive taşındı.

## update-v0.22 – Round 10 (lighter boss-floor stream, rage ignores crowd pause) (2026-12-13)
- MC Round 10: Boss katında Boss'tan önceki akış yuvaların `boss_floor_stream` (0,6) katı (`Formulas.boss_floor_count`, sim + vektör); katın coin'i aynı (`coin_scale` artık her inceltilmiş katta).
- Kalabalık duraklamasının tuttuğu süre Kat Öfkesi saatine sayılmaz (`CombatSim.paused_t`, sim aynı): F48–F49 katları 45–54 sn sürüp öfkeyi tetikliyordu.
- Doğrulama: test / sim yok (MC kuralı); betikler derlendi. v0.16 girdisi arşive taşındı.

## update-v0.21 – Round 9b (Upgrade Cap hint) (2026-12-13)
- MC Round 9b: Mouse / Vitality satırı ilk kez tavanı aşınca bir kez bilgi kılavuzu (`Guide` "over_cap", `Guide.over_cap_line`): satırı gösterir, Node ağacındaki Upgrade Cap'i (Utility dalı, sol) anlatır.
- Tavan üstü fiyat ipucu (`ui.buy.overcap`) da dalı söyler. Resolve ve düşman hasarı büyümesi değişmedi (kullanıcıya soruluyor).
- Doğrulama: test / sim yok (MC kuralı); betikler derlendi. v0.20 yalnızca OUTBOX notuydu. v0.15 girdisi arşive taşındı.
