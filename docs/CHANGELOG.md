# Majimon — Değişiklik Günlüğü

En yeni sürüm en üsttedir. Sürüm başına **bir girdi, en çok 5 satır**: ne değişti, neden, doğrulama. Yalnızca son 5 sürüm burada kalır; eskiler ve (1)–(42) ayrıntılı girdileri `docs/archive/CHANGELOG_old.md`'dedir.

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

## update-v0.49 – Round 27 (backwards-walking monsters) (2026-12-14)
- MC: bazı canavarlar geri geri koşuyordu. Neden: PixelLab 9 canavarın yürüme klibini ters adımla çizmiş (ayaklar yürüyüş yönüne kayıyor; ash_juggernaut, verdant_stag, thorn_lasher, reef_ripper, ossuary_hulk, ironbark_colossus, star_beholder, basalt_shell, marrow_ripper).
- `art_anims.json` `walk_reverse` + `art_import.walk_reverse`: bu canavarların yürüme kareleri ters sırayla girer (hak harcamaz). Ölçüm: yürüme karelerinde ayak kayması yönü; ordu ve öteki canavarlar doğru yönde.
- WajiMon: 18 formun hepsi dosyada sağa bakıyor ve sağa yürüyor; yeri MC'ye soruldu.

## update-v0.48 – Round 26 (boss wall, stamina reach, army stretch) (2026-12-14)
- Kullanıcı kararları (MC aracılığıyla): Boss ilk denemede düşmez (`boss_hp_mult` 20 → 65, `boss_horde_share` 0,5 → 0,9, `nodecoin_base` 1,25 → 1,6, `horde_member_hp` 0,5 → 0,3: duvar normal katlar değil Boss); en iyi alınabilir build Boss'a varır (`floor_refund_share` 0,6 → 0,75); Auto-Upgrade aynı.
- Ordu esnetmesi ×2,5 (`content.ARMY_STRETCH`): birim 2,5 kat zayıf, fiyat eğrisi aynı kat esner; sınıf başına F50'de ~38, F100'de ~59 birim (önce 15 / 23). `export_json.COMBAT_SCENARIOS` orduları da ×2,5.
- Sim (her Node'u alan oyuncu, 3 tohum): Boss başına deneme çoğunlukla 2–3 (ölümle biter), seyrek 4–5 (F30/F40); Boss'a varamadan biten run bölge başına 0–2; katlar bölge 1–5'te 10–25 sn, 6–10'da 30–45 sn. Planlı oyuncu: Act 1 2,7–3,0 sa, F200 4,8–5,2 sa, alımsız en uzun 81–94 sn; playtest.py (2 tohum): Node alan 8 tipin hepsi Crown'a 4,8–10,8 sa.
- Doğrulama: Godot testi yok; 54 betik yüklendi, 1288 anahtar çevriliyor. v0.42 arşive.
