# Majimon — Değişiklik Günlüğü

En yeni sürüm en üsttedir. Sürüm başına **bir girdi, en çok 5 satır**: ne değişti, neden, doğrulama. Yalnızca son 5 sürüm burada kalır; eskiler ve (1)–(42) ayrıntılı girdileri `docs/archive/CHANGELOG_old.md`'dedir.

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

## update-v0.43 – Round 22 (guides once per account, delete confirm) (2026-12-13)
- Kullanıcı isteği: kılavuzlar bilgisayar başına bir kez (`user://account.json`, `SaveManager.guides_seen` / `mark_guide`; ilk açılışta yuvaların görülen kılavuzları eklenir); Ayarlar'da **Show guides again** (`Guide.reset_seen`).
- Profil silme: yavaş ikinci tıklamayı ipucu balonu yutuyordu; kurulmuş düğmede balon yok, bekleme 3 → 5 sn (`main_menu.gd::_delete_button`).
- Doğrulama: test yok; 1288 anahtar çevriliyor, 54 betik yüklendi. v0.37 arşive.

## update-v0.42 – Round 21 #3 step 1 (regen cap 3%) (2026-12-13)
- Kullanıcı ilkesi (MC Round 21): "ölmeyen + Stamina'sı düşmeyen + yavaş kat" run'ı olmamalı → `regen_cap` 0,10 → 0,03, `regen_cap_endless` 0,12 → 0,04; Regeneration I metni tavanı parametreden yazar.
- Hızlı sim (3 tohum): Act 1 3,1–3,4 sa, F200 5,9–6,5 sa, normal Boss en çok 8 run, en uzun alımsız süre 117–129 sn (önce 119–153).
- Doğrulama: Godot testi yok; 1285 anahtar çevriliyor, 54 betik yüklendi. v0.36 arşive.
