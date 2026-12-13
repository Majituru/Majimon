# Majimon — Değişiklik Günlüğü

En yeni sürüm en üsttedir. Sürüm başına **bir girdi, en çok 5 satır**: ne değişti, neden, doğrulama. Yalnızca son 5 sürüm burada kalır; eskiler ve (1)–(42) ayrıntılı girdileri `docs/archive/CHANGELOG_old.md`'dedir.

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

## update-v0.44 – Round 23 (Upgrade Cap I smooth, guide keeps its tab) (2026-12-13)
- Upgrade Cap I: 2,1K / 57K / 230K / 2,7M → 2,1K / 7,4K / 27K / 110K (`content.NODE_LEVEL_TF_FIX` F20/26/31/37); her şey F21'de tavana takılırken ikinci seviye ×27 idi.
- Kılavuz açıkken hedefinin sekmesi açık kalır (`right_panel.gd::guide_rect`): sekme tuşu Mouse Attack satırını gizliyordu.
- Hızlı sim (3 tohum): Act 1 3,0–3,3 sa, F200 5,8–7,3 sa, normal Boss en çok 8 run, alımsız en uzun 115–135 sn. Test yok; betikler yüklendi. v0.39 arşive.
