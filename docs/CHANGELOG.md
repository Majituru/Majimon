# Majimon — Değişiklik Günlüğü

En yeni sürüm en üsttedir. Sürüm başına **bir girdi, en çok 5 satır**: ne değişti, neden, doğrulama. Yalnızca son 5 sürüm burada kalır; eskiler ve (1)–(42) ayrıntılı girdileri `docs/archive/CHANGELOG_old.md`'dedir.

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

## update-v0.19 – AG Review 22/23: one boss damage curve (2026-12-13)
- `boss_dmg_mult` 3.0 → 2.0 (sim + Godot aynı parametreyi okur); bölge bazlı `boss_dmg` istisnaları (Kraken ×0,7, Tempest Roc / Vulcan Wyrm ×0,6) kaldırıldı.
- Neden: istisnalar F50 → F60'ta ×6 uçurum bırakıyordu; Boss vuruşu bölge başına ×3,7, kahraman canı ~×2,5 büyür.
- Doğrulama: test / sim yok (MC kuralı); betikler derlendi. v0.14 girdisi arşive taşındı.

## update-v0.18 – Round 7 (F40 / F50 boss damage, volley warning) (2026-12-13)
- MC Round 7: Tempest Roc (F40) ve Vulcan Wyrm (F50 Milestone) `boss_dmg` ×0,6 (vuruş Max HP'nin ~%12'si → ~%7).
- Projectile Volley 0,8 sn uyarı halkası gösterir (Multi-Strike gibi); yetenekler arası 3 sn ara (v0.14) kalır.
- Volley testi uyarı süresini bekler. Doğrulama: test / sim yok (MC kuralı); betikler derlendi. v0.13 girdisi arşive taşındı.
