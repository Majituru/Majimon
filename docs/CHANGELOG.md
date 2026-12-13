# Majimon — Değişiklik Günlüğü

En yeni sürüm en üsttedir. Sürüm başına **bir girdi, en çok 5 satır**: ne değişti, neden, doğrulama. Yalnızca son 5 sürüm burada kalır; eskiler ve (1)–(42) ayrıntılı girdileri `docs/archive/CHANGELOG_old.md`'dedir.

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

## update-v0.47 – Round 25 (Auto Floor Start switch starts off) (2026-12-13)
- MC: Auto Floor Start Node'u alınınca Auto şeridindeki Start anahtarı kendiliğinden açılıyor, Revive durağı atlanıyordu; artık kapalı başlar (`Profile.DEFAULT_AUTOMATION`, `RunManager` varsayılanı), oyuncu açar. Kayıtlı anahtarlar değişmez.
- Auto-Upgrade'in bütün parayı harcaması (tüccar / birim alınamıyor): kullanıcı kararı, kullanıcıya soruldu; kod değişmedi.
- Doğrulama: test yok (Auto Floor Start testi anahtarı açacak biçimde düzeltildi); betikler yüklendi. v0.41 arşive.

## update-v0.45 – Round 24 (big bodies stand further apart) (2026-12-13)
- MC: bölge 4'ün iri koçları (Tank, 68 px) birlikte gelince ~%50 üst üste biniyordu; sıra aralığı gövde boyuyla büyür (`CombatSim._place`, `RANK_BODY_H`: × (boy / 48)^1,5, Tank 24 → ~40 px). Yalnızca görüntü.
- Açıklandı: yüklü saldırıyı Auto-Strike değil test tıklayıcısı keser (MC isteği, 13 Aralık); Boss kolaylığı ve Stamina'nın run'ı bitirmesi kullanıcı kararlarına bağlı.
- Doğrulama: test yok; 54 betik yüklendi. v0.40 arşive.
