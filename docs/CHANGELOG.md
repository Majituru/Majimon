# Majimon — Değişiklik Günlüğü

En yeni sürüm en üsttedir. Sürüm başına **bir girdi, en çok 5 satır**: ne değişti, neden, doğrulama. Yalnızca son 5 sürüm burada kalır; eskiler ve (1)–(42) ayrıntılı girdileri `docs/archive/CHANGELOG_old.md`'dedir.

## update-v0.40 – Round 21 #4 (each class's own Power price) (2026-12-13)
- Kullanıcı hata listesi #4: "<Sınıf> Gücü" satırı taban × sınıfın `price`'ı, büyüme `upgrade_cost_growth` × `price_step`^`class_power_growth_share` (0,3) (`sim.py::class_power_cost`, `Formulas.class_power_growth`, `Spending.base_cost` / `growth`); sınıflar aynı seviyede aynı fiyatta durmaz.
- Hızlı sim (4 tohum): Act 1 3,0–3,5 sa, normal Boss en çok 8 run; en uzun alımsız süre 119–153 sn (önce 124–131; hedef 120, kullanıcının yeni ilkesi 30–45 sn: ayrı tur).
- Doğrulama: Godot testi yok; 54 betik yüklendi. v0.34 arşive.

## update-v0.39 – Round 21 #1–#2 (no stacked enemies, every boss blow shown) (2026-12-13)
- Kullanıcı hata listesi #1: canavarlar üst üste çizilmez: şeritte 3 sıradan sonrası aynı noktaya düşüyordu; artık 12 sıraya dek sıkışık sıra + gövde başına sabit küçük kaydırma (`CombatSim._place`, `CombatSim.jitter`, RNG kullanmaz) ve her gövdenin kendi yürüme fazı (`UnitAnim.enemy_pose`).
- #2: Boss yeteneğinin her vuruşu (Multi-Strike 3 vuruş, Volley, Laser Rain …) vuruş klibini yeniden oynatır (`EventBus.boss_blow`); önce yalnızca ilk vuruş görünüyordu. Hasar değişmedi.
- Doğrulama: test yok; 54 betik yüklendi. v0.33 arşive.

## update-v0.37 – Round 19b / 20 (Crowd Density text) (2026-12-13)
- MC Round 19b: Crowd Density I açıklaması "Floors last longer, so Floor Rage comes sooner" der. Kat Öfkesi adımı (5 → 10 sn) MC'nin oyu, ama GDD §18 kararı: kullanıcıya soruldu, değişmedi.
- MC Round 20: F80 Boss'u 18 sn'de kesildi, F81 duvarı normal adım (vuruş ×1,14/kat); yalnızca yanıt.
- Doğrulama: test yok; 1285 anahtar çevriliyor, 54 betik yüklendi. v0.32 arşive.

## update-v0.36 – Round 19 (boss_failed hp_left) (2026-12-13)
- MC Round 19: `boss_failed` satırı Boss'un kalan canını da yazar (`hp_left=93%`, `Telemetry._boss_left`).
- F80 Solar Griffin incelendi: sıçrama yok (F70 → F80 Boss canı ×8,44, F60 → F70 ×8,52); sim oyuncusu F80'i 10 sn'de keser (~780M/sn), MC'nin Boss hasarı ~15M/sn: Passive → Evolve dalı hiç alınmamış (yalnızca Naji Evolved), Iron Hide −%15. Oyun kuralı değişmedi.
- Doğrulama: test yok; 54 betik yüklendi. v0.31 arşive.

## update-v0.35 – Round 18c (rage multiplier on the HUD) (2026-12-13)
- MC Round 18c: "Sunmane Lion hücumu" yok (normal canavarların yeteneği yok; turuncu koni ateş Majimon'unun Magma Eruption'ı). F76 83 sn, F77 93 sn sürdü: Kat Öfkesi 80. sn'de ×25,6; ölümleri Öfke yaptı.
- HUD'daki Öfke rozeti çarpanı da yazar (`ui.hud.rage_mult`: "FLOOR RAGE ×25.6"); oyun kuralı değişmedi, Öfke eğrisi kararı kullanıcıya soruldu.
- Doğrulama: test yok; 1285 anahtar çevriliyor, 54 betik yüklendi. v0.30 arşive.
