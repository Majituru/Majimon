# Majimon — Değişiklik Günlüğü

En yeni sürüm en üsttedir. Sürüm başına **bir girdi, en çok 5 satır**: ne değişti, neden, doğrulama. Yalnızca son 5 sürüm burada kalır; eskiler ve (1)–(42) ayrıntılı girdileri `docs/archive/CHANGELOG_old.md`'dedir.

## update-v0.43 – Round 22 (guides once per account, delete confirm) (2026-12-13)
- Kullanıcı isteği: kılavuzlar bilgisayar başına bir kez (`user://account.json`, `SaveManager.guides_seen` / `mark_guide`; ilk açılışta yuvaların görülen kılavuzları eklenir); Ayarlar'da **Show guides again** (`Guide.reset_seen`).
- Profil silme: yavaş ikinci tıklamayı ipucu balonu yutuyordu; kurulmuş düğmede balon yok, bekleme 3 → 5 sn (`main_menu.gd::_delete_button`).
- Doğrulama: test yok; 1288 anahtar çevriliyor, 54 betik yüklendi. v0.37 arşive.

## update-v0.42 – Round 21 #3 step 1 (regen cap 3%) (2026-12-13)
- Kullanıcı ilkesi (MC Round 21): "ölmeyen + Stamina'sı düşmeyen + yavaş kat" run'ı olmamalı → `regen_cap` 0,10 → 0,03, `regen_cap_endless` 0,12 → 0,04; Regeneration I metni tavanı parametreden yazar.
- Hızlı sim (3 tohum): Act 1 3,1–3,4 sa, F200 5,9–6,5 sa, normal Boss en çok 8 run, en uzun alımsız süre 117–129 sn (önce 119–153).
- Doğrulama: Godot testi yok; 1285 anahtar çevriliyor, 54 betik yüklendi. v0.36 arşive.

## update-v0.41 – Round 21 #5–#6 (Chilling Field label, crisp army tags) (2026-12-13)
- #5: kahramanın önündeki büyük çember Chilling Field kartının yavaşlatma alanıdır; artık üstünde kartın adı yazar (`world_view.gd::_draw`).
- #6: Majimon'ların altındaki "x9" / "★5" etiketleri dünya dokusunun kendi piksel boyutunda çizilir (`world_view.gd::_crisp_text`: yazı tipi × kamera ölçeği, sonra geri ölçek); önce küçük bitmap büyütülüyordu.
- Doğrulama: test yok; 54 betik yüklendi. v0.35 arşive.

## update-v0.40 – Round 21 #4 (each class's own Power price) (2026-12-13)
- Kullanıcı hata listesi #4: "<Sınıf> Gücü" satırı taban × sınıfın `price`'ı, büyüme `upgrade_cost_growth` × `price_step`^`class_power_growth_share` (0,3) (`sim.py::class_power_cost`, `Formulas.class_power_growth`, `Spending.base_cost` / `growth`); sınıflar aynı seviyede aynı fiyatta durmaz.
- Hızlı sim (4 tohum): Act 1 3,0–3,5 sa, normal Boss en çok 8 run; en uzun alımsız süre 119–153 sn (önce 124–131; hedef 120, kullanıcının yeni ilkesi 30–45 sn: ayrı tur).
- Doğrulama: Godot testi yok; 54 betik yüklendi. v0.34 arşive.

## update-v0.39 – Round 21 #1–#2 (no stacked enemies, every boss blow shown) (2026-12-13)
- Kullanıcı hata listesi #1: canavarlar üst üste çizilmez: şeritte 3 sıradan sonrası aynı noktaya düşüyordu; artık 12 sıraya dek sıkışık sıra + gövde başına sabit küçük kaydırma (`CombatSim._place`, `CombatSim.jitter`, RNG kullanmaz) ve her gövdenin kendi yürüme fazı (`UnitAnim.enemy_pose`).
- #2: Boss yeteneğinin her vuruşu (Multi-Strike 3 vuruş, Volley, Laser Rain …) vuruş klibini yeniden oynatır (`EventBus.boss_blow`); önce yalnızca ilk vuruş görünüyordu. Hasar değişmedi.
- Doğrulama: test yok; 54 betik yüklendi. v0.33 arşive.
