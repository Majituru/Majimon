# Majimon — Değişiklik Günlüğü

En yeni sürüm en üsttedir. Sürüm başına **bir girdi, en çok 5 satır**: ne değişti, neden, doğrulama. Yalnızca son 5 sürüm burada kalır; eskiler ve (1)–(42) ayrıntılı girdileri `docs/archive/CHANGELOG_old.md`'dedir.

## update-v0.55 – Round 29 (boss fails end by death, stronger late Resolve) (2026-12-14)
- Boss savaşında Stamina azalır ama 1'in altına inmez (`RunManager._stamina_tick`, sim aynı); 3. yükten sonra her Resolve yükü +%30 (`Formulas.resolve_bonus`, `resolve_late_*`); `nodecoin_base` 1.45 → 1.2 (Act 1 ≥ 2.5 sa).
- Kahraman ve LunaMon Boss'un önüne çizilir (`world_view.gd::_draw_hero`); Özet süresi Revive durağını saymaz (`RunState.prep_time`).
- Sim (3 tohum, iki politika): her Boss 1–4 deneme, Act 1 2.55–3.04 sa; ilk Boss ~8.6 dk (hedef 12–35, kullanıcıya soruldu).
- Godot tam paket 3100+ geçti; bilinen 4 eski başarısızlık (perf, 3 senaryo sapması). v0.49 arşive.

## update-v0.53 – tests (boss projectile, charge growth) (2026-12-14)
- İki eski test düzeldi, oyun kodu değişmedi: Boss mermisi testi tek uzun adımda mermiyi kahramana uçuruyordu (artık 60 Hz adım); yüklü saldırı büyümesi testi "yüklü saldırı öldürmez" sınırına takılıyordu (ikinci saldırıdan önce can dolar).
- Tam pakette kalan bilinen başarısızlıklar: perf (F420'de 210 düşman ~6 ms, hedef 4 ms) ve senaryo sapması (Godot katı sim'den ~%20 kısa; `horde_member_hp` 0,3'ten). v0.48 arşive.

## update-v0.52 – Round 27 (no baked-in effects in monster attack clips) (2026-12-14)
- 31 canavarın saldırı ve 10 Boss'un yetenek klibindeki gömülü efekt (ateş, su, ışın, kesik) yerelde temizlendi: siluetin dışına taşan ya da duran pozda olmayan renkteki kareler bir önceki temiz pozun kahramana hamlesiyle değişir (`art_import.py::scrub_effects`; 11 klipte `art_anims.json` `scrub_<klip>` aralığı).
- PixelLab'in "Clean" yeniden üretimleri de efekt çizdi; indirildi ama oyuna girmez (silinmedi). Vuruşu Godot çizer (v0.51).
- Doğrulama: 41 sayfa gözle denetlendi; Godot import, yükleme 54/0, anims / vfx / field 50 geçti. v0.47 arşive.

## update-v0.51 – Round 27 (skills are cast, enemy strikes drawn in Godot) (2026-12-14)
- Majimon yeteneği büyü gibi atılır: sınıf renginde bir büyü `skill_cast_s` sn'de hedefe uçar, hasar / alan / efekt varınca gelir (`Army.casting`, `_land_skills`, `world_view.gd::_draw_casts`); temel saldırıda ışın yok kuralı sürer.
- Canavar vuruşu Godot'ta çizilir (`EventBus.enemy_struck`, `world_view.gd::_draw_strikes`): Arka Sıra atışı kahramana uçar, yakın darbe önünde patlar, bölge renginde. Efektsiz saldırı klipleri PixelLab'te üretiliyor (Attack / Skill Clean).
- Testler: 6 eski beklenti düzeldi (duruş karesi v0.39, kalabalık duraklaması, Revive durağı, tüccar fiyat ölçeği); tam paket 3091 geçti, 4 bilinen eski başarısızlık (yük artışı, mermi, perf, senaryo sapması) son commit'te de var.
- Senaryo sapması (Godot katı sim'den yaklaşık yüzde 20 hızlı) `horde_member_hp` 0,3'ten (Round 26) gelir; Boss dengesini değiştirmez. v0.45 arşive.

## update-v0.50 – Round 28 (F30 wall) (2026-12-14)
- MC: F30 Boss'u her Node'u alan oyuncuya 6 deneme sürdü. Neden: Node fiyat kaldırması tf 10–20'de bir anda ~×4 yükseliyordu (F30'da run başına ~28K NC ile 20–50K'lik tek seviye).
- `node_cost_lift_span` 10 → 25 (kaldırma tf 10–35 boyunca yükselir), Resolve yük başına 0,07 → 0,15, Boss canı ×65 → ×72, NodeCoin tabanı 1,6 → 1,45.
- Sim (3 tohum): her Node'u alan oyuncuda her Boss 2–3 denemede (F30 3); planlı oyuncuda F30 3–4, Act 1 2,55–2,6 sa, ilk Boss 11,4 dk (hedef 12'nin biraz altı).
- Doğrulama: 54 betik yüklendi, 1288 metin anahtarı; Godot testi yok. v0.44 arşive.
