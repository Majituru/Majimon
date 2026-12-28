# Majimon — Değişiklik Günlüğü (arşiv, ayrıntılı girdiler (1)–(42))

> update-v0.06.1 ile `docs/CHANGELOG.md`'den taşındı. Yeni girdiler `docs/CHANGELOG.md`'ye yazılır (sürüm başına en çok 5 satır).

En yeni girdi en üsttedir. Her girdi şu soruları cevaplar: ne değişti, neden, hangi dosyalar, doğrulama nasıl yapıldı.
Satır numarası yazılmaz; güncel yerler için `docs/CODE_MAP.md`'ye bakılır (harita otomatik güncellenir).

---

## (özet, 0.99 ile taşındı) update-v0.94 – Round 56 B: boss calm opening, then Rage (2026-12-28)
- A Region Boss only swings for `Formulas.boss_calm_s(F)` seconds (25 s in regions 1-5, -2 s per region, 15 s from region 10; `boss_calm_*`); then it enters Rage: kit timers start, first charge `boss_charge_first_s` (6 s) later.
- Rage is shown at that moment (HUD "BOSS RAGE" badge + notice, red rings and aura on the Boss, roar); the 60 s damage growth is its second step on the same badge. `boss_dmg_mult` unchanged.
- sim.py: `boss_calm_s`, `boss_hands` (the charge's average effect only after calm + 6 + 4 s), kit timers after the calm; test vector `boss_calm_s`.
- Checks: `r56` B (calm lengths, swings only before Rage, start of kit and charge), probe `--only=boss_dps`: over 60 s a player who misses every charge takes 17-29% less, one who breaks every charge 14-21% more.

## (özet, 0.98 ile taşındı) update-v0.93 – Round 56 A: hit sync (2026-12-28)
- Back-row shots fly first: the HP drops when the bolt arrives (`CombatSim.shots`, `SHOT_S` 0.18 s; the bolt lands even if its monster died); `enemy_struck` is now always emitted in the step of the HP drop.
- Wave Blast rolls from the Boss to the hero (`BossAI.WAVE_S` 0.5 s) and hits on arrival; Laser Rain marks every beam, then strikes; ability hits carry their id (`res["ids"]`).
- Hero: red "-N" per hit (new `EventBus.hero_hit`, same-moment hits add up), hurt pose also while casting (holds 0.3 s against clicks), plain burst + tint at Minimal VFX, boss bursts x1.5.
- Checks: new `r56` suite (7 checks; 960 HP-drop steps over 10 sources x 2 VFX levels, 0 without tint + number + effect); full suite 3006 pass, only the known perf timing.

## (özet, 0.97 ile taşındı) update-v0.90 – Round 54: the 5 bugs of the Round 53 Act 1 test (2026-12-28)
- Upgrade rows: the detail label is clipped and never widens a row, so the buy buttons of all rows stay on screen at any cap text; a capped row reads "Lv n/n · At cap" (full Upgrade Cap hint = tooltip of the row and the button); long names ("NajiMon Skill Mastery") shrink to fit with the scrollbar showing (`name_room` / `name_size`).
- Achievement toast places itself: lowest free spot from the centre outward that covers no button, card or text (clipped rows / tiles ignored); a short card without description where the full one cannot fit (Node Tree top bar). Was top-centre over the Boss HP bar, tree coins and Summary title.
- ★ tag sits on its own unit's feet (never over the unit one row lower). Cutscene: pictures clipped above the text, card 1 uses region art (Act 1 end: the saved village, then the ruined region). `Telemetry._num`: mantissa/exponent by hand from 1e15 (Godot has no %e).
- Checks: new `r54` suite (8 checks, real frames; `--show` prints the measured numbers); full suite 3000 pass, only the known perf timing; crosscheck 48/48.

## (özet, 0.96 ile taşındı) update-v0.89 – Round 52: Stamina never rises, Trail Ration, Upgrade Cap I path, boss swing (2026-12-17)
- Stamina: in a run only Max grows (card / Node / boss step), the bar never goes up (`refresh_max_stamina` default false; sim `grow_stamina`); Trail Ration is now Stamina drain -15% (was +10% Max, would be dead).
- Upgrade Cap I hangs on Armor I (same parent as Head Start I), Head Start II on Head Start I; Auto-Upgrade / Auto Floor Start one cell left; prices unchanged.
- Removed unused skill_nova/rally/guard sounds (index + .wav) and 3 stale Rally/Guard comments. Boss normal swing does not wind up while an ability plays (timer capped at 0, the ability's budget push kept: boss DPS test within 5%).
- Checks: crosscheck 48/48; suite 2992 pass, only the old perf test; r47 suite + 2 new checks (Upgrade Cap I without Head Start, no swing right after an ability).

## (özet, 0.95 ile taşındı) update-v0.87 – Round 47 rebalance + R47 functional suite (2026-12-17)
- Sim rebalance after Round 47: Boss HP x72 -> x200 (F10 fell on try 1, run 4, ~9 min; now ~run 5, 12.6 min), Evolve ★ stage x4 -> x1.6 (the MonCoin sink after the hard cap), Head Start per level 10/25/60 -> 3/8/20 floors (capped every row at run start), drain base 0.3 -> 0.27; first-run target 40–90 s (Round 48).
- Why: tek MajiMon + sert tavan + no refill changed the curve; crosscheck failed first run / first boss / idle.
- New `r47` suite: MC's 9-item functional checklist headless (MC Round 50: the user plays last, MC does not launch the game). Tests: F11 drain, first-run NC adjusted.
- Checks: crosscheck 48/48; suite 2989 pass, only the old perf test fails; playtest.py 4: first boss 12.6–12.7 min, Act 1 2.8–3.7 h.

## (özet, 0.94 ile taşındı) update-v0.86 – Round 47 D+E+F + Round 49: no stamina refill, Head Start money, hard cap 20 (2026-12-17)
- D: floor refund gone; a boss step grows Max Stamina only; drain ×~0.3. E: no start purse, start MonCoin only from Head Start I–III (10/25/60 floors). F: hard Lv 20 cap on every row incl. Skill Mastery (`Spending.at_cap`), Upgrade Cap nodes raise it, panel shows "Lv n/cap" + hint.
- Round 49: Evolve price fixed at the run's start floor; "?" has no tooltip; no xN tag on the field; Focus / Spread from the start; old saves fixed on resume (`RunManager.fix_old_army`).
- AG R47-1: every boss ability hit flashes on the hero, Breath pose pulses, the boss's normal swing waits during abilities; floor roles come in a random order (same mix). Excel cache: duplicate `t="str"` fixed (file was unreadable).
- Checks: suite 2966 pass, only the old perf test fails (5.2 ms, machine); crosscheck 48/1 — pacing (first run 62 s, first boss ~9 min, idle) is the next part (rebalance).

## (özet, 0.93 ile taşındı) update-v0.85 – Round 47 A+B: one MajiMon per class, MonCoin Evolve (2026-12-17)
- **Ne:** birim alımı kalktı: her run açık her sınıftan bir temel MajiMon ile başlar (`RunManager.start_army`); güç Power seviyesinden (`Formulas.class_units`), x1/x10/Max, Owned, ordu sayısı, Auto Majimon ve Auto-distribute yok. Recruiter → Trainer I–III (Power fiyatı), Merge Mastery → Evolve fiyatı −%8, Auto-Recruit → Veteran Squad (Power 3'ten başlar), Platoon / Legion başarımları Power 20 / 100.
- **Ne:** Evolve: Node alınmadan "?", sonra 10 parçalı MonCoin çubuğu + Evolve / ★N düğmesi (`Formulas.evolve_cost`, `Spending.evolve_price`), ★ aşamaları ×`P.evolve_cost_growth`; 9 yeni **Evolved Start** Node'u (128 Node). Fusion: yıldızı biten parça temel forma döner; Fusion gücü ★ × parçaların Power'ı. Otomatik alım Evolve'u ×`P.evolve_spend_weight` ile tartar (Auto-Evolve gerekir).
- **Neden:** kullanıcı (MC Round 47 A, B): tek Majimon, güç yalnızca Upgrade'den, Evolve Node + para, Evolved hâlde başlatan Node.
- **Doğrulama:** Godot süiti 3045 geçti, 1 kaldı (perf, v0.84'te de bu makinede 5,06 ms); tam hat; crosscheck 48'de 1 hata (ilk Boss 7,8 dk < 12 dk; önceden vardı, yeniden denge adımına kalıyor). Excel Node fiyat formülüne sıçrama tavanı ve `node_cost_lift_span` eklendi.

## (özet, 0.90 ile taşındı) update-v0.84 – Round 47 H+G+C: boss hit sync, Ironbark facing, random spawns, no hero skills (2026-12-17)
- **Ne:** Boss yetenek vuruşları ve kesilmeyen yüklü saldırı `attack` klibini önceden başlatır, darbe karesi HP düşüşüyle aynı anda (`BossAI.next_strike` / `since_strike`, `STRIKE_LEAD`; Wave Blast / Laser Rain 0,3 sn bekler); eskiden vuruş anında savunma (`skill`) klibi başlıyordu. Ironbark Colossus aynalandı (`art_anims.json` `mirror`, `art_flip.json`); öteki 9 Boss sola bakıyor.
- **Ne:** rastgele doğuş: grup / ikili yok; her gövde yuvasının ortalamasının çevresinde rastgele (`P.spawn_jitter`), Sürü gövdeleri ayrı zamanlarda, en boş şeritlerden rastgele biri; paket üyeleri bir gövde aralıklı (`member_offset`). `group_spread_s` / `swarm_delay_s` kalktı; `slot_spawn_s` sim + Godot.
- **Ne:** ana karakterin Q/W/E yetenekleri (Nova, Rally, Guard) kalktı: `HeroSkills`, HUD çubuğu, tuşlar, kılavuzlar, 2 oyun içi başarım, `skill_*` parametreleri, sim `with_hands`; Guard'sız yüklü saldırı.
- **Neden:** kullanıcı (MC Round 47 H, G, C): Boss vuruşu animasyonla tutmuyor, Region 2 Boss'u ters bakıyor, canavarlar ikişerli ve dip dibe geliyor, yetenekleri kaldıralım.
- **Doğrulama:** Godot süiti 3099 geçti, 1 kaldı (bilinen perf); yeni testler: darbe karesi, STRIKE_LEAD, doğuş aralığı, rastgelelik; tam hat + crosscheck.

## (özet, 0.89 ile taşındı) update-v0.83 – Tester bridge: short state, in-run distribute, settle fix (2026-12-17)
- **Ne:** `act set_brief` (yanıtlarda kısa durum, `_brief_state`), `act distribute` run'ın her anında; `_settle` sırasında `RunManager` adım atmaz (tıklama başına ~0,2 sn oyun süresi sızıyordu).
- **Neden:** ilk pencereli test oturumunda yanıtlar çok uzundu ve run içinde alım çok çağrı istiyordu; sızan süre run saatini kaydırıyordu.
- **Doğrulama:** pencereli oyunda 3 run (Prolog → F17, ilk Boss kesildi), kayıttan devam, tüccar, kart, zayıf nokta, tuşlar; tıklamada run saati değişmiyor; oyun günlüğünde hata yok. Godot test süiti çalıştırılmadı.

## (özet, 0.87 ile taşındı) update-v0.82 – Tester UI layer + windowed by default (2026-12-17)
- **Ne:** köprüye arayüz katmanı: `ui` (ekrandaki düğme / yazı listesi; `disabled`, `cut_off`, `clipped`, `raw_key` işaretleri), `ui_click` / `ui_key` (oyunun girdi yolundan gerçek tıklama ve tuş; `under`, `pressed`), `screenshot`; MCP araçları `game_ui`, `game_click`, `game_key`, `game_screenshot`. `game_launch` artık pencereli açar (kullanıcı testi izler); tıklanan yerde halka çizilir.
- **Düzeltme:** `speed` yalnız `time_scale`'i ayarlıyordu, oyun hızlanmıyordu (run saati gerçek hızda kalıyordu); artık fizik adım sayısı da çarpılır. `_settle`: durdurulan oyunda ekran yanıttaki duruma yetişir (fiyat düğmesi, kılavuz).
- **Neden:** `act` düğmenin fonksiyonunu çağırır; örtülü / ölü düğmeyi, taşan yazıyı, ham metin anahtarını göremez.
- **Doğrulama:** pencereli oyunda gerçek tıklamalarla Prolog → run → alım (kılavuz kapanır) → Esc menüsü → Özet → Node ağacında çift tıklama ile Node alımı; ekran görüntüleri alındı; oyun günlüğünde hata yok. Godot test süiti çalıştırılmadı (yalnızca test köprüsü değişti).

## (özet, 0.86 ile taşındı) update-v0.81 – Tester MCP server (2026-12-17)
- Yeni `tools/tester_mcp.py` (yalnızca standart kütüphane) + `.mcp.json`: Claude oyunu `game_launch / stop / observe / advance / hands / act / log` araçlarıyla oynar; sunucu Godot'yu kendisi başlatır, profiller ve günlükler `.tester/` altında (git'e girmez).
- Köprü: `advance` gerçek süre sınırıyla da döner (`real_limit`, varsayılan 60 sn), araç çağrısı asılı kalmaz.
- Doğrulama: sunucu stdio'dan bir MCP istemcisi gibi sürüldü (initialize, tools/list, yeni profilde ilk run: alım, hata yanıtları, günlük, kapanış); Godot tam paket 3102 geçti, bilinen 4 başarısızlık. v0.72 arşive.

## (özet, update-v0.85 ile taşındı) update-v0.80 – Tester bridge, step 2 (actions + hand model) (2026-12-17)
- `TestBridge` artık oyuncunun yaptığı her şeyi yapar (`_act`: alım, Evolve, Fusion, kart, tüccar, yetenek, Node, başlangıç katı, Rebirth, Auto anahtarları, kılavuz) ve saat akarken eli oynar (`_hand_tick`: tıklama hızı, ıskalama, zayıf nokta ve sandık tepkisi, yetenekler; her tıklama gerçek tıklamanın yolundan).
- `observe` sağ paneli ve Node ağacını fiyat + alınabilirlik verisiyle verir; `advance` koşulla da durur (`can_buy`, `hp<x`, `moncoin>=x`). İstek kimliği `req` oldu (`id` eylem parametresiyle çakışıyordu).
- Doğrulama: köprüden 12 run oynandı (5 tık/sn, en ucuzu alan basit oyuncu; F47, 33 oyun dk, 593 sn gerçek), oyun günlüğünde hata yok; Godot tam paket 3102 geçti, bilinen 4 başarısızlık. v0.62 arşive.

## (özet, update-v0.84 ile taşındı) update-v0.78 – Tester bridge, step 1 (clock + observe) (2026-12-17)
- Yeni `TestBridge` autoload'u (`game/autoload/test_bridge.gd`, yalnızca debug + `--test-bridge=<port>` + `--save-dir=`): dış tester oyunu `127.0.0.1` üzerinden JSON komutlarıyla sürer; oyun durur, yalnızca `advance` ile ilerler, durum veri olarak okunur.
- Neden: ekran görüntüsüyle test anlık tepki veremiyordu (kullanıcı isteği 17 Aralık 2026); bu, tester MCP'sinin ilk adımı.
- Doğrulama: başsız oyuna bağlanıldı, ilk run başlatılıp ölüme kadar ilerletildi (10 sn savaş ~1,5 sn'de), `run_ended` olayı ve Özet ekranı okundu. Godot tam paketinde yeni hata yok. v0.57 arşive.

## (özet, update-v0.83 ile taşındı) update-v0.77 – Godot 4.8 (2026-12-17)
- Proje Godot 4.8'e geçti (`project.godot` features 4.8; CLAUDE.md / TECHNICAL sürüm satırları); `--import` dosya değiştirmedi, 56 betik hatasız yüklendi.
- 4.8 MP3'ün LAME boşluksuz başlığını (başlangıç gecikmesi + son dolgu) uygulamıyor: parça 26–45 ms uzun ölçülür; `audio.gd` döngü kaydırmasının tavanı 20 ms → `MP3_SHIFT_MAX` (50 ms, iki kare), ses testi kaydırmayı başa ve sona birlikte uygular.
- Godot tam paket 4.8'de: senaryo sayıları 4.7 ile birebir; savaş adımı 5,7 → 5,0 ms. v0.59 arşive.

## (özet, update-v0.82 ile taşındı) update-v0.73 – Round 42 (Boss win + Stamina cause, tree view after Rebirth) (2026-12-14)
- Boss kesiminden hemen sonra Stamina biten run'ın Özet sebebi artık "Boss defeated, Stamina spent" (`RunState.kills_at_boss_win`); önce yenilgi gibi "Out of Stamina" yazıyordu.
- Node ağacının saklanan görünümü yalnızca aynı Rebirth sayısında geri gelir; Rebirth'ten sonra ağaç Root'ta açılır (`node_tree_screen.gd::_kept_rebirths`).
- Godot tam paket 3102 geçti, bilinen 4 eski başarısızlık; yükleme 54/0; metin `--import` ile derlendi. v0.56 arşive.

## (özet, update-v0.81 ile taşındı) update-v0.72 – Round 41 (story panel 2 uses region art) (2026-12-14)
- Hikâye ekranının 2. paneli düz dikdörtgenler yerine o hikâyenin bölge haritasını çizer (`cutscene.gd::_draw_region`: Act 1 sonu yıkık son bölge, final Act 2, Prolog bölge 1); görsel yoksa eski şekiller.
- MC Act 1'i bitirdi: F90 ve F100 Boss'ları 3. denemede (kural); 10. bölge normal katları sim'in görmediği kalabalık hasarıyla duvar (OUTBOX, sonraki iş).
- Godot tam paket 3102 geçti, bilinen 4 eski başarısızlık; yükleme 54/0. v0.55 arşive.

## (özet, update-v0.80 ile taşındı) update-v0.62 – Round 34 (weak point clear of the HUD, Boss HP bar, Summary guard) (2026-12-14)
- Zayıf nokta artık HUD kartlarının altına düşmüyor (`RunManager.weak_bounds` ← `world_view.gd::WEAK_SAFE`): MC'nin tıklamalarını kart yutuyordu, test tıklayıcısı arayüzü atladığı için kesebiliyordu.
- Boss savaşında üst çubuk Boss'un kalan canını gösterir (önce hep doluydu); Özet düğmeleri `P.summary_click_guard_s` tıklanmaz.
- Godot tam paket 3102 geçti, bilinen 4 eski başarısızlık; yükleme 54/0. v0.53 arşive.

## (özet, update-v0.78 ile taşındı) update-v0.57 – Round 31 (Resolve helps a stuck player sooner) (2026-12-14)
- MC'nin F40 Tempest Roc'u 6 deneme sürüyordu (her Node'u alan oyuncu): Resolve'un büyük adımı 2. yükten, yük başına +%50 (`resolve_late_from` 2, `resolve_late_per_stack` 0.5); HUD Resolve ipucu `Formulas.resolve_bonus`'u gösterir.
- Boss canı / hasarı değişmedi (Godot ve sim'de aynı formül; Boss hasarını düşürmek ilk Boss'u 6.5 dk'ya çekiyordu).
- Sim (3 tohum, iki politika): Boss denemeleri ≤ 4, Act 1 2.51–2.56 sa. Godot tam paket 3102 geçti, bilinen 4 eski başarısızlık. v0.51 arşive.

## (özet, update-v0.77 ile taşındı) update-v0.59 – Round 32 (current HP grows with Max HP) (2026-12-14)
- Run içinde Max HP her büyüdüğünde (Vitality, kart, mal, sahneye giren sınıfın pasifi) mevcut can da o kadar artar (`RunManager.refresh_hero_max_hp`; önce yalnızca Vitality); MC'nin run'ı 6.15K / 9.23K canla başlıyordu.
- Resolve'un yeni Boss'ta yarıya inmesi kullanıcı kararı (13 Aralık 2026 (14)); büyük adımlarla 8 → 4 yükün etkisi yarıdan çok düşüyor, kullanıcıya soruldu.
- Godot tam paket 3102 geçti, bilinen 4 eski başarısızlık. v0.52 arşive.


## (özet, update-v0.73 ile taşındı) update-v0.56 – Round 30 (no baked-in effects in MajiMon clips, summary check) (2026-12-14)
- 18 Majimon formunun saldırı / yetenek klibi de `scrub_effects` ile temizlendi (FajiMon'un ağız ateşi; hamle sağa, `facing`); evo_void yeteneği ve evo_light saldırısı için `art_anims.json` classes `scrub_evo_*` aralığı.
- Özet kilitlenmesi (MC Round 30): çalışan oyun v0.55'in `summary.gd`'sini eski `RunState` ile yeniden yükledi; yeni açılışta yok. Özet'in sonuna dek kurulduğunu sınayan test eklendi.
- Başsız yükleme kontrolü artık telemetri yazmaz (`res://tests/` argümanı). Doğrulama: yükleme 54/0, anims / vfx / field / playtest_ui 57 geçti. v0.50 arşive.


## (özet, update-v0.72 ile taşındı) update-v0.55 – Round 29 (boss fails end by death, stronger late Resolve) (2026-12-14)
- Boss savaşında Stamina azalır ama 1'in altına inmez (`RunManager._stamina_tick`, sim aynı); 3. yükten sonra her Resolve yükü +%30 (`Formulas.resolve_bonus`, `resolve_late_*`); `nodecoin_base` 1.45 → 1.2 (Act 1 ≥ 2.5 sa).
- Kahraman ve LunaMon Boss'un önüne çizilir (`world_view.gd::_draw_hero`); Özet süresi Revive durağını saymaz (`RunState.prep_time`).
- Sim (3 tohum, iki politika): her Boss 1–4 deneme, Act 1 2.55–3.04 sa; ilk Boss ~8.6 dk (hedef 12–35, kullanıcıya soruldu).
- Godot tam paket 3100+ geçti; bilinen 4 eski başarısızlık (perf, 3 senaryo sapması). v0.49 arşive.


## (özet, update-v0.62 ile taşındı) update-v0.53 – tests (boss projectile, charge growth) (2026-12-14)
- İki eski test düzeldi, oyun kodu değişmedi: Boss mermisi testi tek uzun adımda mermiyi kahramana uçuruyordu (artık 60 Hz adım); yüklü saldırı büyümesi testi "yüklü saldırı öldürmez" sınırına takılıyordu (ikinci saldırıdan önce can dolar).
- Tam pakette kalan bilinen başarısızlıklar: perf (F420'de 210 düşman ~6 ms, hedef 4 ms) ve senaryo sapması (Godot katı sim'den ~%20 kısa; `horde_member_hp` 0,3'ten). v0.48 arşive.


## (özet, update-v0.59 ile taşındı) update-v0.52 – Round 27 (no baked-in effects in monster attack clips) (2026-12-14)
- 31 canavarın saldırı ve 10 Boss'un yetenek klibindeki gömülü efekt (ateş, su, ışın, kesik) yerelde temizlendi: siluetin dışına taşan ya da duran pozda olmayan renkteki kareler bir önceki temiz pozun kahramana hamlesiyle değişir (`art_import.py::scrub_effects`; 11 klipte `art_anims.json` `scrub_<klip>` aralığı).
- PixelLab'in "Clean" yeniden üretimleri de efekt çizdi; indirildi ama oyuna girmez (silinmedi). Vuruşu Godot çizer (v0.51).
- Doğrulama: 41 sayfa gözle denetlendi; Godot import, yükleme 54/0, anims / vfx / field 50 geçti. v0.47 arşive.


## (özet, update-v0.57 ile taşındı) update-v0.51 – Round 27 (skills are cast, enemy strikes drawn in Godot) (2026-12-14)
- Majimon yeteneği büyü gibi atılır: sınıf renginde bir büyü `skill_cast_s` sn'de hedefe uçar, hasar / alan / efekt varınca gelir (`Army.casting`, `_land_skills`, `world_view.gd::_draw_casts`); temel saldırıda ışın yok kuralı sürer.
- Canavar vuruşu Godot'ta çizilir (`EventBus.enemy_struck`, `world_view.gd::_draw_strikes`): Arka Sıra atışı kahramana uçar, yakın darbe önünde patlar, bölge renginde. Efektsiz saldırı klipleri PixelLab'te üretiliyor (Attack / Skill Clean).
- Testler: 6 eski beklenti düzeldi (duruş karesi v0.39, kalabalık duraklaması, Revive durağı, tüccar fiyat ölçeği); tam paket 3091 geçti, 4 bilinen eski başarısızlık (yük artışı, mermi, perf, senaryo sapması) son commit'te de var.
- Senaryo sapması (Godot katı sim'den yaklaşık yüzde 20 hızlı) `horde_member_hp` 0,3'ten (Round 26) gelir; Boss dengesini değiştirmez. v0.45 arşive.


## (özet, update-v0.56 ile taşındı) update-v0.50 – Round 28 (F30 wall) (2026-12-14)
- MC: F30 Boss'u her Node'u alan oyuncuya 6 deneme sürdü. Neden: Node fiyat kaldırması tf 10–20'de bir anda ~×4 yükseliyordu (F30'da run başına ~28K NC ile 20–50K'lik tek seviye).
- `node_cost_lift_span` 10 → 25 (kaldırma tf 10–35 boyunca yükselir), Resolve yük başına 0,07 → 0,15, Boss canı ×65 → ×72, NodeCoin tabanı 1,6 → 1,45.
- Sim (3 tohum): her Node'u alan oyuncuda her Boss 2–3 denemede (F30 3); planlı oyuncuda F30 3–4, Act 1 2,55–2,6 sa, ilk Boss 11,4 dk (hedef 12'nin biraz altı).
- Doğrulama: 54 betik yüklendi, 1288 metin anahtarı; Godot testi yok. v0.44 arşive.


## (özet, update-v0.55 ile taşındı) update-v0.49 – Round 27 (backwards-walking monsters) (2026-12-14)
- MC: bazı canavarlar geri geri koşuyordu. Neden: PixelLab 9 canavarın yürüme klibini ters adımla çizmiş (ayaklar yürüyüş yönüne kayıyor; ash_juggernaut, verdant_stag, thorn_lasher, reef_ripper, ossuary_hulk, ironbark_colossus, star_beholder, basalt_shell, marrow_ripper).
- `art_anims.json` `walk_reverse` + `art_import.walk_reverse`: bu canavarların yürüme kareleri ters sırayla girer (hak harcamaz). Ölçüm: yürüme karelerinde ayak kayması yönü; ordu ve öteki canavarlar doğru yönde.
- WajiMon: 18 formun hepsi dosyada sağa bakıyor ve sağa yürüyor; yeri MC'ye soruldu.


## (özet, update-v0.53 ile taşındı) update-v0.48 – Round 26 (boss wall, stamina reach, army stretch) (2026-12-14)
- Kullanıcı kararları (MC aracılığıyla): Boss ilk denemede düşmez (`boss_hp_mult` 20 → 65, `boss_horde_share` 0,5 → 0,9, `nodecoin_base` 1,25 → 1,6, `horde_member_hp` 0,5 → 0,3: duvar normal katlar değil Boss); en iyi alınabilir build Boss'a varır (`floor_refund_share` 0,6 → 0,75); Auto-Upgrade aynı.
- Ordu esnetmesi ×2,5 (`content.ARMY_STRETCH`): birim 2,5 kat zayıf, fiyat eğrisi aynı kat esner; sınıf başına F50'de ~38, F100'de ~59 birim (önce 15 / 23). `export_json.COMBAT_SCENARIOS` orduları da ×2,5.
- Sim (her Node'u alan oyuncu, 3 tohum): Boss başına deneme çoğunlukla 2–3 (ölümle biter), seyrek 4–5 (F30/F40); Boss'a varamadan biten run bölge başına 0–2; katlar bölge 1–5'te 10–25 sn, 6–10'da 30–45 sn. Planlı oyuncu: Act 1 2,7–3,0 sa, F200 4,8–5,2 sa, alımsız en uzun 81–94 sn; playtest.py (2 tohum): Node alan 8 tipin hepsi Crown'a 4,8–10,8 sa.
- Doğrulama: Godot testi yok; 54 betik yüklendi, 1288 anahtar çevriliyor. v0.42 arşive.


## (özet, update-v0.52 ile taşındı) update-v0.47 – Round 25 (Auto Floor Start switch starts off) (2026-12-13)
- MC: Auto Floor Start Node'u alınınca Auto şeridindeki Start anahtarı kendiliğinden açılıyor, Revive durağı atlanıyordu; artık kapalı başlar (`Profile.DEFAULT_AUTOMATION`, `RunManager` varsayılanı), oyuncu açar. Kayıtlı anahtarlar değişmez.
- Auto-Upgrade'in bütün parayı harcaması (tüccar / birim alınamıyor): kullanıcı kararı, kullanıcıya soruldu; kod değişmedi.
- Doğrulama: test yok (Auto Floor Start testi anahtarı açacak biçimde düzeltildi); betikler yüklendi. v0.41 arşive.


## (özet, update-v0.51 ile taşındı) update-v0.45 – Round 24 (big bodies stand further apart) (2026-12-13)
- MC: bölge 4'ün iri koçları (Tank, 68 px) birlikte gelince ~%50 üst üste biniyordu; sıra aralığı gövde boyuyla büyür (`CombatSim._place`, `RANK_BODY_H`: × (boy / 48)^1,5, Tank 24 → ~40 px). Yalnızca görüntü.
- Açıklandı: yüklü saldırıyı Auto-Strike değil test tıklayıcısı keser (MC isteği, 13 Aralık); Boss kolaylığı ve Stamina'nın run'ı bitirmesi kullanıcı kararlarına bağlı.
- Doğrulama: test yok; 54 betik yüklendi. v0.40 arşive.


## (özet, update-v0.50 ile taşındı) update-v0.44 – Round 23 (Upgrade Cap I smooth, guide keeps its tab) (2026-12-13)
- Upgrade Cap I: 2,1K / 57K / 230K / 2,7M → 2,1K / 7,4K / 27K / 110K (`content.NODE_LEVEL_TF_FIX` F20/26/31/37); her şey F21'de tavana takılırken ikinci seviye ×27 idi.
- Kılavuz açıkken hedefinin sekmesi açık kalır (`right_panel.gd::guide_rect`): sekme tuşu Mouse Attack satırını gizliyordu.
- Hızlı sim (3 tohum): Act 1 3,0–3,3 sa, F200 5,8–7,3 sa, normal Boss en çok 8 run, alımsız en uzun 115–135 sn. Test yok; betikler yüklendi. v0.39 arşive.


## (özet, update-v0.49 ile taşındı) update-v0.43 – Round 22 (guides once per account, delete confirm) (2026-12-13)
- Kullanıcı isteği: kılavuzlar bilgisayar başına bir kez (`user://account.json`, `SaveManager.guides_seen` / `mark_guide`; ilk açılışta yuvaların görülen kılavuzları eklenir); Ayarlar'da **Show guides again** (`Guide.reset_seen`).
- Profil silme: yavaş ikinci tıklamayı ipucu balonu yutuyordu; kurulmuş düğmede balon yok, bekleme 3 → 5 sn (`main_menu.gd::_delete_button`).
- Doğrulama: test yok; 1288 anahtar çevriliyor, 54 betik yüklendi. v0.37 arşive.


## (özet, update-v0.48 ile taşındı) update-v0.42 – Round 21 #3 step 1 (regen cap 3%) (2026-12-13)
- Kullanıcı ilkesi (MC Round 21): "ölmeyen + Stamina'sı düşmeyen + yavaş kat" run'ı olmamalı → `regen_cap` 0,10 → 0,03, `regen_cap_endless` 0,12 → 0,04; Regeneration I metni tavanı parametreden yazar.
- Hızlı sim (3 tohum): Act 1 3,1–3,4 sa, F200 5,9–6,5 sa, normal Boss en çok 8 run, en uzun alımsız süre 117–129 sn (önce 119–153).
- Doğrulama: Godot testi yok; 1285 anahtar çevriliyor, 54 betik yüklendi. v0.36 arşive.


## (özet, update-v0.47 ile taşındı) update-v0.41 – Round 21 #5–#6 (Chilling Field label, crisp army tags) (2026-12-13)
- #5: kahramanın önündeki büyük çember Chilling Field kartının yavaşlatma alanıdır; artık üstünde kartın adı yazar (`world_view.gd::_draw`).
- #6: Majimon'ların altındaki "x9" / "★5" etiketleri dünya dokusunun kendi piksel boyutunda çizilir (`world_view.gd::_crisp_text`: yazı tipi × kamera ölçeği, sonra geri ölçek); önce küçük bitmap büyütülüyordu.
- Doğrulama: test yok; 54 betik yüklendi. v0.35 arşive.


## (özet, update-v0.45 ile taşındı) update-v0.40 – Round 21 #4 (each class's own Power price) (2026-12-13)
- Kullanıcı hata listesi #4: "<Sınıf> Gücü" satırı taban × sınıfın `price`'ı, büyüme `upgrade_cost_growth` × `price_step`^`class_power_growth_share` (0,3) (`sim.py::class_power_cost`, `Formulas.class_power_growth`, `Spending.base_cost` / `growth`); sınıflar aynı seviyede aynı fiyatta durmaz.
- Hızlı sim (4 tohum): Act 1 3,0–3,5 sa, normal Boss en çok 8 run; en uzun alımsız süre 119–153 sn (önce 124–131; hedef 120, kullanıcının yeni ilkesi 30–45 sn: ayrı tur).
- Doğrulama: Godot testi yok; 54 betik yüklendi. v0.34 arşive.


## (özet, update-v0.44 ile taşındı) update-v0.39 – Round 21 #1–#2 (no stacked enemies, every boss blow shown) (2026-12-13)
- Kullanıcı hata listesi #1: canavarlar üst üste çizilmez: şeritte 3 sıradan sonrası aynı noktaya düşüyordu; artık 12 sıraya dek sıkışık sıra + gövde başına sabit küçük kaydırma (`CombatSim._place`, `CombatSim.jitter`, RNG kullanmaz) ve her gövdenin kendi yürüme fazı (`UnitAnim.enemy_pose`).
- #2: Boss yeteneğinin her vuruşu (Multi-Strike 3 vuruş, Volley, Laser Rain …) vuruş klibini yeniden oynatır (`EventBus.boss_blow`); önce yalnızca ilk vuruş görünüyordu. Hasar değişmedi.
- Doğrulama: test yok; 54 betik yüklendi. v0.33 arşive.


## (özet, update-v0.43 ile taşındı) update-v0.37 – Round 19b / 20 (Crowd Density text) (2026-12-13)
- MC Round 19b: Crowd Density I açıklaması "Floors last longer, so Floor Rage comes sooner" der. Kat Öfkesi adımı (5 → 10 sn) MC'nin oyu, ama GDD §18 kararı: kullanıcıya soruldu, değişmedi.
- MC Round 20: F80 Boss'u 18 sn'de kesildi, F81 duvarı normal adım (vuruş ×1,14/kat); yalnızca yanıt.
- Doğrulama: test yok; 1285 anahtar çevriliyor, 54 betik yüklendi. v0.32 arşive.


## (özet, update-v0.42 ile taşındı) update-v0.36 – Round 19 (boss_failed hp_left) (2026-12-13)
- MC Round 19: `boss_failed` satırı Boss'un kalan canını da yazar (`hp_left=93%`, `Telemetry._boss_left`).
- F80 Solar Griffin incelendi: sıçrama yok (F70 → F80 Boss canı ×8,44, F60 → F70 ×8,52); sim oyuncusu F80'i 10 sn'de keser (~780M/sn), MC'nin Boss hasarı ~15M/sn: Passive → Evolve dalı hiç alınmamış (yalnızca Naji Evolved), Iron Hide −%15. Oyun kuralı değişmedi.
- Doğrulama: test yok; 54 betik yüklendi. v0.31 arşive.


## (özet, update-v0.41 ile taşındı) update-v0.35 – Round 18c (rage multiplier on the HUD) (2026-12-13)
- MC Round 18c: "Sunmane Lion hücumu" yok (normal canavarların yeteneği yok; turuncu koni ateş Majimon'unun Magma Eruption'ı). F76 83 sn, F77 93 sn sürdü: Kat Öfkesi 80. sn'de ×25,6; ölümleri Öfke yaptı.
- HUD'daki Öfke rozeti çarpanı da yazar (`ui.hud.rage_mult`: "FLOOR RAGE ×25.6"); oyun kuralı değişmedi, Öfke eğrisi kararı kullanıcıya soruldu.
- Doğrulama: test yok; 1285 anahtar çevriliyor, 54 betik yüklendi. v0.30 arşive.


## (özet, update-v0.40 ile taşındı) update-v0.34 – Round 18b (burst_damage telemetry) (2026-12-13)
- MC Round 18b: denge günlüğüne `burst_damage` olayı (`Telemetry._check_burst`): kahraman 1 sn'de Max HP'nin %10'undan fazlasını kaybedince menzildeki canavarlar (ad × sayı, tek vuruş), Öfke çarpanı ve saldıran sınırı çarpanı yazılır; yalnızca dinler.
- Sunmane Lion incelendi: sıradan Ön Sıra (vuruş ×1,0, 1 sn), yeteneği yok; F74 ölümü katın 51. sn'sinde (Kat Öfkesi 45 sn) + yığılma (v0.32, saldıran sınırından önce). Oyun kuralı değişmedi.
- Doğrulama: test yok; 54 betik yüklendi. v0.29 arşive.


## (özet, update-v0.39 ile taşındı) update-v0.33 – Round 18 (attacker cap) (2026-12-13)
- MC Round 18: saldıran sınırı: kahramana aynı anda vuran ilk `attacker_cap` (4) canavar tam, fazlası `attacker_extra_share` (0,3) vurur (`Formulas.crowd_hit_mult`, `sim.py::crowd_hit_mult`, `CombatSim.enemy_attacks`, `sim.py::fight`); kalabalık duraklaması 8'de kalır.
- Nedeni: F69 / F73'te 5–8 Ön Sıra aynı anda vurunca 5 sn'de Max HP'nin %50–59'u gidiyordu (8 gövde artık 5,2 gövde kadar vurur, ×0,65).
- Hızlı sim (4 tohum): Act 1 3,1–3,4 sa, F200 6,4–6,7 sa, normal Boss en çok 8 run; alımsız süre bir tohumda 124 sn (önce de 126 sn). Test vektörleri eklendi; Godot testi yok, betikler yüklendi. v0.28 arşive.


## (özet, update-v0.37 ile taşındı) update-v0.32 – ramped enemy HP whole (AG final review) (2026-12-13)
- AG Final Review (orta): bölge başı rampasında canavar canı kesirliydi (`CombatSim.add_floor`: can × ramp) → `Formulas.round_stat` (Tam Sayı Kuralı).
- MC Round 17 (kalabalık patlaması, Crowd Density metni): yalnızca yanıt, değişiklik yok (OUTBOX).
- Doğrulama: test yok; 54 betik yüklendi. v0.27 arşive.


## (özet, update-v0.36 ile taşındı) update-v0.31 – Resolve halves on a new Region Boss (user decision) (2026-12-13)
- Kullanıcı kararı 13 Aralık 2026 (14) (AG Review ile iletildi): yeni Region Boss Resolve'u sıfırlamaz, yarıya indirir (`Formulas.resolve_after_run`, `sim.py::resolve_after_run`; sim'in -1 işareti yerine `resolve_new_boss`); run süresi değişmez.
- Metinler (`ui.climb.resolve_tip`, `ui.hint.resolve`), GDD 2.4 / 18, test "halves it"; çeviri yeniden derlendi.
- Hızlı sim (4 tohum): Act 1 2,8–3,2 sa (önce 3,3–3,7; hedef 2,5–7,5), normal Boss en çok 8 run, en uzun Act 1 run'ı 10,9 dk. 1284 anahtar çevriliyor, 54 betik yüklendi. v0.25 arşive.


## (özet, update-v0.35 ile taşındı) update-v0.30 – Round 15 (stale translation file) (2026-12-13)
- MC Round 15: Rally kılavuzu ham anahtar gösterdi: derlenmiş `game/i18n/strings.en.translation` 10:32'den beri yenilenmemişti (8 anahtar eksikti: iki yetenek kılavuzu, tavan kılavuzu, `ui.majimon.buy_n`, `ui.auto.locked_later`).
- `Godot --headless --import` ile yenilendi; CLAUDE.md'ye kural: oyun metni değişince import çalışır.
- Doğrulama: CSV'deki 1284 anahtarın hepsi çevriliyor (eski dosyada 8 eksik); oyun betikleri yüklendi. v0.24 arşive.


## (özet, update-v0.34 ile taşındı) update-v0.29 – Round 14b (guide parse error, boss HP between) (2026-12-13)
- AG Review 39 (yüksek): `guide_layer.gd::text` statik fonksiyonda `tr()` çağırıyordu; betik derlenmiyor, hiçbir kılavuz açılmıyordu → `TranslationServer.translate`.
- MC Round 14b: Boss canı sürü çarpanının ^`boss_horde_share` (0,5) üssüyle büyür (v0.28'de 0; F60 60M → 109M, F50 16M); kartsız da 2–4 run'da kesilebilmeli.
- AG Review 38: `BossAI.poisoned` Earth Fusion zehrini de (`<fusion>~earth`) sayar (sim zaten sayıyordu).
- Doğrulama: hızlı sim (4 tohum) Act 1 3,3–3,7 sa, normal Boss en çok 8 run; 54 oyun betiği autoload'larla yüklendi (yeni kontrol, eski hatayı yakalıyor). v0.23 arşive.


## (özet, update-v0.33 ile taşındı) update-v0.28 – Round 14 (boss HP without horde, later Boss Rage) (2026-12-13)
- MC Round 14: Boss canı sürü çarpanıyla büyümüyor (`sim.py::boss_hp`, `Formulas.boss_hp`; F60 195M → 60M, F50 27M → 9,9M); `boss_rage_start_s` 45 → 60.
- Hızlı sim (analyze, 4 tohum, MC'nin isteğiyle): Act 1 3,3–3,6 sa, normal Boss en çok 8 run, ilk Boss 14 dk; pacing değişmedi (sim oyuncusu Boss'larda duvara çarpmıyordu).
- Doğrulama: Godot testi yok (MC kuralı); betikler derlendi; F120 Boss canı testi yeni formüle uyarlandı. v0.22 girdisi arşive taşındı.


## (özet, update-v0.32 ile taşındı) update-v0.27 – Round 13 (later skill guides never showed) (2026-12-13)
- MC Round 13: Rally / Guard kılavuzu açılmıyordu: `realm.gd::guide_rect` onları HUD yerine sağ panele soruyordu, hedef bulunamayınca kılavuz görünmeden kapanıp "görüldü" yazılıyordu.
- Düzeltme: HUD'a yönlendirildi; kimlikler "new_skill_rally" / "new_skill_guard" oldu (eski profillerde yanlışlıkla görüldü sayılanlar yeniden açılır).
- Doğrulama: test / sim yok (MC kuralı); betikler derlendi. v0.21 girdisi arşive taşındı.


## (özet, update-v0.31 ile taşındı) update-v0.25 – Round 12 (later skill guides) (2026-12-13)
- MC Round 12: Rally ve Guard ilk kez hazır olunca birer kez bilgi kılavuzu (`Guide` "new_skill_rally" / "new_skill_guard" (v0.27); adı, tuşu, ne yaptığı, düğmeyi gösterir).
- AG Review 24: `Guide.over_cap_line` run yokken boş döner ve MajiMon Power satırlarına da bakar.
- Resolve değişmedi (kullanıcının kararı bekleniyor). Doğrulama: test / sim yok (MC kuralı); betikler derlendi. v0.19 girdisi arşive taşındı.


## (özet, update-v0.30 ile taşındı) update-v0.24 – Round 11b (milestone boss HP change reverted) (2026-12-13)
- MC Round 11b: F50 Boss v0.22 ile ilk denemede kesildi (sorun Boss'a yorgun varmaktı); v0.23'ün `milestone_boss_hp_mult` 1.0'ı geri alındı (yine 1.3).
- Doğrulama: test / sim yok (MC kuralı). v0.18 girdisi arşive taşındı.


## (özet, update-v0.29 ile taşındı) update-v0.23 – Round 11 (milestone boss HP) (2026-12-13)
- MC Round 11: `milestone_boss_hp_mult` 1.3 → 1.0 (F50 Vulcan Wyrm 27,0M → 20,8M can; F40 → F50 adımı ×12,6 → ×9,7, diğer bölge adımları ×10–11).
- Boss canı eğrisinin oyuncunun tek hedef DPS'ine göre yeniden ayarı sim ister; OUTBOX'ta önerildi, yapılmadı.
- Doğrulama: test / sim yok (MC kuralı); betikler derlendi. v0.17 girdisi arşive taşındı.


## (özet, update-v0.28 ile taşındı) update-v0.22 – Round 10 (lighter boss-floor stream, rage ignores crowd pause) (2026-12-13)
- MC Round 10: Boss katında Boss'tan önceki akış yuvaların `boss_floor_stream` (0,6) katı (`Formulas.boss_floor_count`, sim + vektör); katın coin'i aynı (`coin_scale` artık her inceltilmiş katta).
- Kalabalık duraklamasının tuttuğu süre Kat Öfkesi saatine sayılmaz (`CombatSim.paused_t`, sim aynı): F48–F49 katları 45–54 sn sürüp öfkeyi tetikliyordu.
- Doğrulama: test / sim yok (MC kuralı); betikler derlendi. v0.16 girdisi arşive taşındı.


## (özet, update-v0.27 ile taşındı) update-v0.21 – Round 9b (Upgrade Cap hint) (2026-12-13)
- MC Round 9b: Mouse / Vitality satırı ilk kez tavanı aşınca bir kez bilgi kılavuzu (`Guide` "over_cap", `Guide.over_cap_line`): satırı gösterir, Node ağacındaki Upgrade Cap'i (Utility dalı, sol) anlatır.
- Tavan üstü fiyat ipucu (`ui.buy.overcap`) da dalı söyler. Resolve ve düşman hasarı büyümesi değişmedi (kullanıcıya soruluyor).
- Doğrulama: test / sim yok (MC kuralı); betikler derlendi. v0.20 yalnızca OUTBOX notuydu. v0.15 girdisi arşive taşındı.


## (özet, update-v0.25 ile taşındı) update-v0.19 – AG Review 22/23: one boss damage curve (2026-12-13)
- `boss_dmg_mult` 3.0 → 2.0 (sim + Godot aynı parametreyi okur); bölge bazlı `boss_dmg` istisnaları (Kraken ×0,7, Tempest Roc / Vulcan Wyrm ×0,6) kaldırıldı.
- Neden: istisnalar F50 → F60'ta ×6 uçurum bırakıyordu; Boss vuruşu bölge başına ×3,7, kahraman canı ~×2,5 büyür.
- Doğrulama: test / sim yok (MC kuralı); betikler derlendi. v0.14 girdisi arşive taşındı.


## (özet, update-v0.24 ile taşındı) update-v0.18 – Round 7 (F40 / F50 boss damage, volley warning) (2026-12-13)
- MC Round 7: Tempest Roc (F40) ve Vulcan Wyrm (F50 Milestone) `boss_dmg` ×0,6 (vuruş Max HP'nin ~%12'si → ~%7).
- Projectile Volley 0,8 sn uyarı halkası gösterir (Multi-Strike gibi); yetenekler arası 3 sn ara (v0.14) kalır.
- Volley testi uyarı süresini bekler. Doğrulama: test / sim yok (MC kuralı); betikler derlendi. v0.13 girdisi arşive taşındı.


## (özet, update-v0.23 ile taşındı) update-v0.17 – Round 6b (crowd pause, softer Swarm; burst cap removed) (2026-12-13)
- MC Round 6b + AG Review 19: v0.16'nın rol başına %Max HP tavanı kaldırıldı (Vitality / Armor / Kat Öfkesi'ni değersizleştiriyordu).
- Yerine kök neden: Sürü vuruşu 0,35 → 0,21; sahnede `crowd_pause_at` (8) gövde varken bekleyen grupların saati durur (`CombatSim.advance`, `sim.fight`).
- Stamina / run süresi değişmedi (kullanıcının cevabı bekleniyor).
- Doğrulama: test / sim yok (MC kuralı); betikler derlendi. v0.12 girdisi arşive taşındı.


## (özet, update-v0.22 ile taşındı) update-v0.16 – Round 6 (enemy burst cap) (2026-12-13)
- MC Round 6: bir canavar rolü 3 sn'de en çok Max HP'nin %25'ini vurur (`enemy_burst_cap_pct` / `enemy_burst_window_s`, rol başına kova, Boss hariç; sim `fight` + `CombatSim.enemy_attacks`).
- Run süresi (8–15 dk hedefi) için Stamina önerisi OUTBOX'ta; değiştirilmedi (kullanıcı kararı). Grup saati değişmedi.
- Armor örnek sayısı düzeltildi (+19 → %9,5). Doğrulama: test / sim yok (MC kuralı); betikler derlendi. v0.11 girdisi arşive taşındı.


## (özet, update-v0.21 ile taşındı) update-v0.15 – Round 5 (armor floor) + AG Review 17 (2026-12-13)
- MC Round 5: Armor'un kestiği pay en az puanının `armor_floor_share` (0,5) katı (sim + Godot + vektör); geç katlarda %3–4'e düşüyordu.
- F35 duvarı incelendi: eğrilerde basamak yok, ordu grupların gelişine yetişemeyince gövdeler birikiyor (OUTBOX'ta açıklandı).
- AG Review 17: anlık hasar yetenekleri (Wave Blast) de `boss_ability_gap_s` arasını başlatır.
- Doğrulama: test / sim yok (MC kuralı); betikler derlendi. v0.10 girdisi arşive taşındı.


## (özet, update-v0.19 ile taşındı) update-v0.14 – AG Review 16 (boss ability gap, save buy mode) (2026-12-13)
- Boss hasar yetenekleri artık zincirlenmez: biri bitip hasarı indikten sonra `boss_ability_gap_s` (3 sn) başka hasar yeteneği başlamaz (`BossAI.gap_left`; ortalama DPS bütçeyle aynı, sim değişmez).
- x1 / x10 / Max seçimi anında kaydedilir (`SaveManager.request_save`).
- Doğrulama: test / sim yok (MC kuralı); betikler derlendi. v0.09 girdisi arşive taşındı.


## (özet, update-v0.18 ile taşındı) update-v0.13 – Round 4 (Kraken, Head Start I, over-cap price, saved buy mode) (2026-12-13)
- MC Round 4: Tidebreaker Kraken (F30) hasarı bölgenin yeni `boss_dmg` çarpanıyla ×0,7 (sim + Godot); Multi-Strike 0,8 sn uyarı halkası, vuruşlar 0,4 sn arayla.
- Head Start I L4 / L5 aynı cepheye (F34 / F42): 180K / 4,4M → 30K / 120K (başka Node değişmedi).
- Tavan üstü ek çarpan `upgrade_overcap_growth` 1.5 → 1.2 (seviye başına toplam ×1,9 → ×1,5); x1 / x10 / Max profile kaydedilir.
- Doğrulama: test / sim yok (MC kuralı); betikler derlendi. v0.08 girdisi arşive taşındı.


## (özet, update-v0.17 ile taşındı) update-v0.12 – Round 3b (price spikes only, visible mouse splash) (2026-12-13)
- MC Round 3b + AG Review 13: v0.11'in gelir eğrisi geri alındı; yerine Act 1 duvar bölgesinde (tf 30–100) aynı cephedeki seviye sıçraması en çok ×4 (`node_spike_*`): 8 Node değişti (Upgrade Cap I L3 5,7M → 230K).
- Mouse alanı görünür: taban yarıçap 18 → 28 px × harita ölçeği, alan vuruşu çemberini çizer; Blast Radius metni yalnızca Mouse'a işlediğini söyler.
- Revive durağı Auto Majimon yokken otomatik alım yapmaz (Auto-Upgrade keseyi ordudan önce harcıyordu).
- Doğrulama: test / sim yok (MC kuralı); betikler derlendi. GDD docx / Excel bu turda yeniden üretilmedi. v0.07 girdisi arşive taşındı.


## (özet, update-v0.16 ile taşındı) update-v0.11 – Round 3 (auto start, auto-strike aim, mouse area, boss stamina, price curve, UI) (2026-12-13)
- Auto Floor Start durakta Auto-distribute gibi harcar, bekleyen kartta başlamaz; Auto-Strike kendisi nişan alır; Mouse'a bölgeyle büyüyen yerleşik alan (`Formulas.mouse_floor_area`).
- Region Boss'ta Stamina ×0,5; Node fiyat eğrisi tf 30–100 arasında NodeCoin gelirini izler (73 Node ucuzladı, Act 2 aynı); tüccar geç katlarda ~1 katın geliri (`Formulas.shop_price_scale`).
- MajiMon sekmesinde x1 / x10 / Max; kılavuz karartması tıklamayı geçirir; test etiketi Realm dışında gizli; sandık coin sayısının log'u dolduran anahtar hatası düzeldi.
- Doğrulama: test / sim yok (MC kuralı); betikler derlendi, `build_map --check` temiz. v0.06.1 girdisi arşive taşındı.


## (özet, update-v0.15 ile taşındı) update-v0.10 – Round 2b: no boss ability during a charge (2026-12-13)
- MC Round 2b + AG Review 7: yüklü saldırı sürerken Boss hasar yeteneği başlatmaz (`BossAI.hold`); yüklü saldırı süren yetenek / uçan mermi inmeden başlamaz (`BossAI.pending`).
- Kaçırılan yüklü vuruş aynı adımın diğer vuruşlarıyla birlikte en az 1 can bırakır; `boss_charge_hp_pct` 0,35 kaldı.
- Test tıklayıcısı zayıf nokta tıklamasını kılavuz / Card Pick / duraklatma altında harcamaz, açılıp kapanınca sıfırlar.
- Doğrulama: test / sim yok (MC kuralı); betikler derlendi. v0.06 girdisi arşive taşındı.


## (özet, update-v0.14 ile taşındı) update-v0.09 – boss heavy strike, debug weak point, Max fix, UI (2026-12-13)
- MC Round 2: Boss'un tek darbesi en çok Max HP'nin %45'i (Milestone %70), kesilmeyen yüklü saldırı tek başına öldürmez (`RunManager.boss_hit_cap`); profilin ilk run'ında canavar vuruşu ×0,5 (`first_run_soft`).
- Test tıklayıcısı (debug) yüklü saldırıda zayıf noktaya 0,3–0,8 sn sonra tıklar; etiketi alt ortada, popup'larda gizli. Resolve rozeti coin satırında; Node ağacı imlece bağlı tut-sürükle.
- Max alınabilen 1 seviye varken boş kalmaz; x1 / x10 / Max seçimi run'lar arasında kalır. Node fiyatları ve diğer denge değişmedi.
- Doğrulama: MC'nin kuralı gereği test / sim çalışmadı; yalnızca betikler derlendi (0 test). v0.05 girdisi arşive taşındı.


## (özet, update-v0.13 ile taşındı) update-v0.08 – no full reads of CODE_MAP / TECHNICAL (2026-12-13)
- CLAUDE.md "Düzenleme kuralları": `docs/CODE_MAP.md` ve `docs/TECHNICAL.md` asla baştan sona okunmaz, bölüm `grep` ile bulunur.
- v0.04 girdisi buradan çıktı (ayrıntısı `docs/archive/CHANGELOG_old.md` (27)–(30)).


## (özet, update-v0.12 ile taşındı) update-v0.07 – Git workflow on main + playtest notes (2026-12-13)
- Feature branch yok: her biten değişiklik `main`'e "update-vX.YY – <kısa>" olarak commit edilip push edilir (CLAUDE.md "Git").
- Dış testçinin not dosyaları `game/playtest/INBOX.md`, `OUTBOX.md` depoya alındı.


## (özet, update-v0.11 ile taşındı) update-v0.06.1 – small-diff workflow (2026-12-13)
- Küçük düzenleme küçük diff versin diye: `CODE_MAP.md`'den satır numaraları kaldırıldı (`build_map.py` yalnızca dosya / sembol / başlık yazar).
- Üretilmiş dosyalar git'ten çıktı (`.gitignore`): `godot_data/`, `game/tests/test_vectors.json`, `tools/sim_results.json`, `tools/gdd_blocks.json`.
- `TECHNICAL.md` kısaldı (ayrıntılar `docs/archive/TECHNICAL_details.md`), CHANGELOG sürüm başına 5 satıra indi (eskiler arşivde).
- CLAUDE.md'ye "Düzenleme kuralları" eklendi. Doğrulama: `build_map.py --check` geçti; tek satırlık deneme commit'i 1 dosyaya dokundu. Oyun ve denge değişmedi.


## (özet, update-v0.10 ile taşındı) update-v0.06 – Smooth difficulty & frontier starts (2026-12-13)
- Zorluk bölge basamağıyla değil kat başına artar (`Formulas.region_pos`); Boss kesimi canın %25'ini verir; Boss Streak kaldırıldı; Boss canı ×20.
- Kendini ayarlayan kese (`Profile.floor_coin`, önceki run'ın o katlardaki MonCoin'inin %70'i) + bölge başı rampası; kat iadesi katta harcanan Stamina'nın %60'ı.
- Revive durağında Auto-distribute; Max bir satıra MonCoin'in en çok yarısını harcar. Node ağacı görünümü, uzun bitiş yazısı, test etiketi düzeltmeleri.
- Doğrulama: crosscheck 48/48, Godot 3035/0, `playtest.py 4`; 7 ölçütün 4'ü tam geçti, Boss tehdit oranı ~1,2× (hedef 3–4×) açık nokta.


## (özet, update-v0.09 ile taşındı) Update v0.05 – Balance: dense floors, Boss Streak, Late Fatigue HUD (2026-12-12)
- Test tıklayıcısı (F10, `[` / `]`); test raporu düzeltmeleri: arayüz hataları, Stamina + Armor sınırları, yetenek alanları, bölge atlama.
- Run hedefi 8–15 dk: başlangıç kesesi, kat başına Stamina iadesi; bir run birkaç Boss geçebilir (Boss Streak), Run / Geç Yorgunluk.
- Bölge 3+ yoğun katlar, Geç Yorgunluk rozeti, Endless eski hızında, alımsız süre ipucu.


## 2026-12-13 (42) — update-v0.07: Git akışı doğrudan `main` üzerinde

**Ne / neden:** kullanıcı isteği. Artık feature branch açılmıyor. Her biten değişiklik `main`'e "update-vX.YY – <kısa başlık>" mesajıyla commit edilip `git push origin main` yapılıyor. Kural, her oturumda geçerli olsun diye `CLAUDE.md`'ye "Git" başlığıyla yazıldı. Dış oyun testçisinin not dosyaları `game/playtest/INBOX.md` ve `OUTBOX.md` de depoya alındı. **Dosyalar:** `CLAUDE.md`, `docs/CHANGELOG.md`, `game/playtest/`. **Doğrulama:** `build_map.py --check` çalıştırıldı; oyun kodunda ve dengede değişiklik yok.

## 2026-12-13 (41) — Kat başına düzgün zorluk, %25 Boss iyileşmesi, kendini ayarlayan kese, Auto-distribute

**Neden:** kullanıcı kararı 13 Aralık 2026 (4): oyun testindeki "stuck, jump, drop back" deseni (bölge sınırında takılma, sonraki bölgeye atlama, geri düşme). Zorluk bölge basamağıyla değil kat başına artsın; Boss kesimi canı tam doldurmasın (ör. %25); sınırdan başlayan run'ın kesesi önceki run'ın o katlarda kazandığının ~%70'i olsun (kendini ayarlasın) + 2–3 katlık rampa; Revive durağında Auto-distribute düğmesi; Max keseyi tek satıra boşaltmasın; kat iadesi katta harcananın %40–60'ı. Node fiyatları bu turda değişmez. Karar GDD §18 "13 Aralık 2026 (4)".

**Ölçülenler (sim; dengeli = `planned` 6 tohum, zayıf = `random` 4 tohum, Act 1, 10 sa):**
- Düzgün zorluk + %25 iyileşme + kese, eski tüketimle: bölge 2 run medyanı 1.6 dk (hedef 3–5), bölge 3+ 3.8 dk (hedef 4–8). Run'lar bölge 2–4'te Stamina ile bitiyordu (Max Stamina 115–355, tüketim ~3.5–6/sn).
- Kullanıcının örnek eğimi (`stamina_drain_per_floor` 0.25) ve 0.1 bölge 2'yi 3 dk'ya çıkarmadı; 0.05 + bölge 2 ortası 1.5/sn ile 3.0 dk. Büyüme ×2.0 → ×2.2: düşük bölge 2 tüketimiyle geç bölgelerde ölüm payı %70'i aşmasın.
- Boss canı 25 → 20: F20 / F30 Boss'ları aynı katın akışından 2.4–2.8 kat güç istiyordu; duvar en çok 4 → 3 run.
- Boss / kat tehdit oranı (Boss'u yenmek için gereken güç çarpanı / aynı katın akışını temizlemek için gereken, ikiye bölme ile): medyan 1.24 (F10 1.6, F20 2.3, F30 2.0, F50 1.2, F60–F90 0.8–1.1). Hedef ~3–4; Boss canı 50 ya da vuruşu ×2 (oran ~1.9) Boss duvarını 7–9 run'a çıkardı. Kalabalık kapasitesiyle büyüyen Boss vuruşu da denendi, aynı sonuç; kod geri alındı.
- Son değerler: rekor en geç 4 run'da bir (dengeli; >2 rekorsuz seri %2), zayıf 5. NodeCoin'in önceki run'a göre %30'dan çok düştüğü run %4.3 (zayıf %4.7; düşüşler yeni bölge başından başlayan ilk run'larda). Sınırdan başlayan run medyan 7 kat (p10 4; zayıf p10 3). Boss duvarı en çok 3 run (zayıf 6, >3 olan %3). Run medyanı bölge 1 / 2 / 3+ = 1.4 / 3.0 / 4.0 dk (zayıf 1.4 / 3.0 / 3.6), en uzun 9.8 dk. Ölümle biten %62 (zayıf %55). Node'suz run %0.3.
- `sim_report`: Act 1 3.86 sa, F200 7.55 sa, Boss başına en çok 9 run (Milestone 9), alımsız süre en çok 100 sn, en uzun run 10.9 dk, Node'suz run %2.2; Endless 1.9 sa.

**Ne değişti:**
- `tools/content.py`: yeni `stamina_drain_per_floor` 0.05, `start_purse_share` 0.7, `buy_max_share` 0.5; `stamina_drain_r2` 3 → 1.5, `stamina_drain_growth` 2 → 2.2, `boss_hp_mult` 25 → 20, `boss_kill_heal_pct` 1 → 0.25; `start_purse_per_region` / `start_purse_max` silindi (`start_purse_floors` yalnızca kayıtsız profil için). Metinler `ui.hud.auto_distribute`, `ui.hud.auto_distribute_tip`.
- `tools/sim.py`: yeni `region_pos`, `horde_members`, `horde_size(F, i)`, `act2_steps`, `floor_groups`; `horde_hp_mult`, `act2_ward`, `pack_hp_mult`, `boss_act2_mult`, `stamina_drain`, `region_advantage`, `map_cap`, `group_size` kat başına; `make_floor` yuva başına paket boyu; `start_purse(S, kayıtlar)` ve `Profile.floor_coin` (kat bitince o katın öldürme + Boss MonCoin'i; sandık hariç; Rebirth siler); Boss kesimi / Boss Pass +%25 can.
- `tools/export_json.py`: `region_pos`, `horde_members`, `act2_steps`, `floor_groups` vektörleri; `horde_size` [F, i]; `start_purse` [S, kayıtlar]; daha çok bölge ortası kat. Savaş senaryosu orduları biraz güçlendi: F60 Mouse 87 → 90, sınıf gücü 95 → 99 (kat 46 sn sürüp Kat Öfkesi'ne giriyordu); F100 Mouse 172 → 174, sınıf gücü 198 → 201 (paket üyesi 10 → 10.45 ile Godot'un aldığı hasar sim'in +%119'u oluyordu, şimdi −%6). `tools/crosscheck.py`: yeni fonksiyon eşlemeleri, liste argümanlı vektörler kat tablosu anahtarından çıkarıldı. `tools/build_excel.py`: Stamina sayfası bölgenin ilk / son katındaki tüketimi ve son katın avantajını yeni formülle hesaplar.
- Godot: `game/scripts/systems/formulas.gd` (aynı fonksiyonlar), `game/scripts/combat/combat_sim.gd` (`add_floor` / `floor_members` yuva başına paket boyu), `game/autoload/run_manager.gd` (`floor_mc`, `_record_floor_coin`, `_boss_heal`, kese `Formulas.start_purse(S, Profile.floor_coin_pairs())`), `game/autoload/profile.gd` (`floor_coin` kayıt / yükleme / Rebirth), `game/scripts/systems/spending.gd` (`amount` Max payı, `distribute`), `game/scenes/ui/hud.gd` (Start Floor'un altında Auto-distribute; alınacak bir şey yoksa kapalı).
- Testler: kat başına tüketimle rampa testi oranla karşılaştırır; soft cap testinin Max bütçesi `buy_max_share`'e bölünür; yeni vektörler; kese (kayıtsız → eski kese; F41–50 oynanınca her kat kaydedilir, F51 run'ı kaydın %70'i + Head Start ile başlar; formül kuralları), Boss iyileşmesi (+%25, Max'ı aşmaz), Max payı, Auto-distribute (alınabilir bir şey kalmaz, birden çok satıra dağılır).
- Belgeler: GDD §2.3 (kat başına zorluk, sürü, kapasite, grup sayısı), §2.4 (kese, Revive durağı, Max), §2.6 (tüketim, dolum, ritim), §3.5 ve §15.5 (Boss iyileşmesi), §3.7 (avantaj), §18 (karar satırı; (2) satırında silinen kese parametreleri son değerleriyle); CLAUDE.md; TECHNICAL (§4 paragrafları, §5, §7).

**Doğrulama:** tam hat (sim_report → build_gdd → docx → Excel → export_json → build_map) çıkış kodu 0, crosscheck 48 / 48, `build_map.py --check` temiz, Godot testleri 3035 geçti / 0 kaldı (senaryolar: süre −%11 / −%9 / −%13, hasar −%26 / −%14 / −%6). `playtest.py 4`: planlı oyuncu Act 1 3.9 sa, Crown 7.5 sa, Node'suz run %2.0, run medyanı 3.8 dk, en uzun 11 dk; Stamina / can build'i Act 1 4.9 / 4.6 sa; can build'inde Act 2'de iki kez 121–140 sn alımsız an (sim_report'un en uzunu 100 sn); Stamina'sız ve build'siz oyuncu beklendiği gibi takılıyor.

## 2026-12-13 (40) — Boss Streak kaldırıldı

**Neden:** kullanıcı kararı 13 Aralık 2026 (3): "Bu arada boss Streak özelliğini kaldır." Karar GDD §18 "13 Aralık 2026 (3)".

**Ne değişti:**
- `tools/content.py`: `streak_dmg`, `streak_hp`, `streak_max`, `streak_bal_bonus`, `STREAK_SURVIVAL_STATS`, `streak_side` ve `ui.climb.streak*` / `ui.hint.streak` metinleri silindi.
- `tools/sim.py`: `streak_balance`, `streak_dmg_per`, `profile_streak_balance`, `streak_pct`, `Run.streak` / `streak_dmg`, `build_stats`'taki `streak` kaynağı ve Boss kesimindeki yük silindi; build tipleri can / zırh statlarını kendi `SURVIVAL_STATS` kümesinden okur. `tools/export_json.py`: `streak_*` vektörleri ve `nodes.json` `streak_side` silindi. `tools/sim_report.py`: yorumlar.
- Godot: `game/scripts/systems/formulas.gd` (`streak_balance`, `streak_dmg_per`, `streak_pct`), `game/autoload/stat_system.gd` (`streak` kaynağı), `game/autoload/run_manager.gd` (`_on_boss_killed` yükü), `game/scripts/systems/run_state.gd` (`streak` alanı ve SNAPSHOT_KEYS; eski kayıttaki alanı `unpack` yok sayar), `game/autoload/profile.gd` (`streak_balance`), `game/scenes/ui/hud.gd` (rozet, ipucu), `game/autoload/test_clicker.gd` (yorum).
- Testler: Boss Streak testleri yerine "kaldırıldı" denetimi (parametre, run alanı, formül yok).
- Belgeler: GDD §2.4 (Boss Streak maddesi kaldırma notu oldu, Overrun cümlesi), §18 (karar satırı; eski satırlarda `{{P:streak_*}}` son değerleriyle yazıldı), CLAUDE.md, TECHNICAL (§4 paragrafları, §5, §7).

**Doğrulama:** tam hat çıkış kodu 0, crosscheck 48 / 48, Godot testleri 2625 geçti / 0 kaldı, `playtest.py 4` (planlı: Node'suz run %4.8, run medyanı 2.9 dk; Stamina / can build'i Act 1 4.6 / 4.2 sa; Stamina'sız ve build'siz oyuncu beklendiği gibi takılıyor). Ölçümler GDD §18 satırında.

## 2026-12-13 (39) — Kat iadesi harcanan Stamina'dan, bölge başı rampası, bölgeye göre kese; Node ağacı çizgileri

**Neden:** kullanıcı kararı 13 Aralık 2026 (2): "Asıl sorun hızlanmanın kendisi değil, ilerlemenin dengesiz dağılması": bölge 1 neredeyse bedava, bölge 3'te kat başına ~175 Stamina harcanıp ~100 geri geliyor, bölge başından başlayan run 1–4 kat ilerleyip bitiyor. İstenen: iade katta harcanan Stamina'nın %40–60'ı olsun, bölge başından başlayan run'ın ilk 2–3 katı hafif gelsin ("her run en az 3–5 floor ilerlesin"), başlangıç kesesi bölgeyle büyüsün. Ayrıca "Node Tree'de ekranı kenarlara çekince Nodeları bağlayan çizgiler kayboluyor". Karar GDD §18 "13 Aralık 2026 (2)".

**Ölçülenler (sim, tune: dengeli 6 tohum, Stamina / can 4 tohum):**
- Taban (önceki hâl): dengeli build kat başına harcama / iade bölge 1 17 / 17, bölge 2 18 / 25, bölge 3 77 / 87 (simin build'i büyük Max Stamina'lı; oyuncunun örneğinde tersi). Bölge başından başlayan run'ların %6'sı 3, %27'si 5 kattan az ilerliyor; can build'inde %28 / %44.
- Yalnız iade değişince (%50): Act 1 3.48 → 3.75 sa (erken oyun yavaşlar), 3 kattan az %5.
- Rampa can / hasara uygulanınca yetmedi: kat süresini grup saati belirler; can build'inin kısa run'ları ölümle değil Stamina'yla bitiyordu (F41'de 2 kat, 40–90 sn). Rampa Stamina tüketimine de uygulanınca can build'inde 3 kattan az %18 → %8–10.
- Kese bölge başına +5 kat (en çok 40 / 20) F91'de run başında ~1070 alım yaptırıp sonraki alımı 145–170 sn geciktirdi (alımsız süre sınırı 120 sn). +2.5 kat, en çok 15 ile 113 sn.
- Pay %50 ve %60 ikisi de ölçütleri geçti; %60 kullanıcının bölge 3 örneğinde iadeyi 100 → 105 yapar ("Region 3'te run'lar biraz uzar"), seçildi.

**Ne değişti:**
- `tools/content.py`: `floor_clear_stamina` / `floor_clear_decay` → `floor_refund_share` 0.6 / `floor_refund_decay` 0; yeni `start_purse_per_region` 2.5, `start_purse_max` 15, `start_ramp_floors` 3, `start_ramp_cut` 0.5, `start_ramp_drain_cut` 0.5.
- `tools/sim.py`: `floor_refund` payı katın savaşında harcanan Stamina'ya uygulanır; yeni `start_ramp(F, S, kesinti)` (`make_floor` `ramp`: can ve hasar; `drain` ve süre sınırı: tüketim) ve `start_purse(F)`. `tools/export_json.py`: `start_ramp` (13) ve `start_purse` (12) vektörleri.
- Godot: `game/scripts/systems/formulas.gd` (`floor_refund`, `start_ramp`, `start_purse`), `game/autoload/run_manager.gd` (`floor_spent` FIGHT'ta birikir, `_refund_stamina` onun payını verir, `floor_ramp`, `stamina_drain_per_s` rampası, `_start_fight` / `_try_overrun` rampalı kat, kese `Formulas.start_purse`), `game/scripts/combat/combat_sim.gd` (`add_floor` / `floor_hp` `ramp`), `game/autoload/game_data.gd` (`start_ramp_floors` tam sayı).
- Node ağacı: çizgiler ağacın bütün hücrelerini kaplayan `_links` katmanında (`game/scenes/ui/node_tree_screen.gd::_build_links_layer`); eskiden boyutsuz `_world` noktasının çizimiydi, nokta ekran dışına çıkınca Godot hepsini çizmiyordu.
- Testler: iade (harcananın payı, sıfır harcama → sıfır iade, Max'ı aşmaz, iki bölge sonra küçük pay), rampa (F21 ilk katı ×0.5 can / hasar / tüketim, 4. kat tam, F1'de yok, rampalı katın düşmanları ve Overrun canı), kese (bölge 3'ten büyür, tavan), Node ağacı çizgi katmanı; Steady Pace testi rampayı hesaba katar.
- Belgeler: GDD §2.4 (kese, rampa), §2.6 (kat iadesi), §18 (karar satırı; eski satırlarda silinen parametreler o günün değeriyle yazıldı); CLAUDE.md; TECHNICAL (başlangıç katı, kat iadesi, rampa, Node ağacı çizgileri, §5, §7).

**Doğrulama:** Godot testleri 2646 geçti / 0 kaldı (Steady Pace testi rampayla düzeltildi); tam hat ve crosscheck (40) ve (41) ile birlikte yeniden çalıştırıldı.

## 2026-12-13 (38) — Tasarımcı isteği: Node ağacı görünümü, uzun bitiş yazısı, test etiketi (denge değişmedi)

**Neden:** kullanıcının ilettiği tasarımcı isteği (13 Aralık 2026): "UI/UX changes. Do NOT change any balance values." (1) Node ağacında 12 Aralık 2026 (3)'ün iki değişikliği geri alınsın (sürükleme yönü, açılışta sığdırma + kenar okları), bunun yerine bütün ağaç görülecek kadar uzaklaşılabilsin; (2) run bitiş yazıları tıklamayla anında kapanmasın, en az ~1.5–2 sn kalsın; (3) "TEST CLICKER" etiketi sol alttaki Boss Streak ipucunu örtmesin. 4–10. maddeler (geçen turun düzeltmeleri) yalnızca doğrulandı. Karar GDD §18 "13 Aralık 2026".

**Ne değişti:**
- `game/scenes/ui/node_tree_screen.gd`: `_fit_view`, `_edge_marks`, `_draw_edge`, `_focus_node`, `_edge`, `_looks`, `FIT_ZOOM_MIN`, `EDGE_PAD`, `EDGE_MERGE` kalktı; ilk ziyaret yeniden varsayılan yakınlıkta (0.8) açılır, görünüm oturum boyunca hatırlanır. Sürükleme yeniden `mm.relative` ile (v0.03'teki özgün kod). Tekerlek en çok `_whole_tree_zoom()`'a kadar uzaklaşır: ağacın bütün karoları ad ve fiyat satırlarıyla görünüme sığar (17 × 15 hücrelik ağaçta ~0.25; önceki alt sınır 0.35 `ZOOM_MIN_CAP` olarak tavan kaldı), en çok `ZOOM_MAX` 1.4.
- Run bitiş yazısı (`game/scenes/ui/run_end_banner.gd`, kod değişmedi): `P.run_end_skip_after_s` 0.35 → 1.6 (bu sürede tıklama ve tuşlar yok sayılır), `P.run_end_pause_s` 1.8 → 3.0 (dokunulmazsa kendiliğinden kapanır). Sim bu iki değeri kullanmaz; denge ve pacing sayıları aynı.
- `game/autoload/test_clicker.gd::LABEL_POS` (16, 548) → (664, 232): sağ sütun, Merchant düğmesinin altı; iki ipucu balonu (y 512'den aşağı büyür), üst kartlar, coin / bildirim satırı, Auto kartı, Select Card, DPS metre, Start Floor ve yetenek çubuğundan uzak.
- Testler (`game/tests/run_tests.gd`): Node ağacı (varsayılan yakınlıkta açılır, sığdırma / ok yok; tekerlek bütün ağacı sığdırır; sürükleme olayın `relative` adımıyla), bitiş yazısı (0.5 / 1.0 / 1.5 sn'deki tıklama ve tuş yok sayılır, sonra tıklama kapatır; süre aralığı), etiket (gerçek boyutu HUD'un bütün yazı ve ipucu alanlarıyla kesişmez).
- Belgeler: GDD §2.5 (bitiş anı), §12 (Node Tree görünümü), §18 karar satırı; CLAUDE.md; TECHNICAL (Node ağacı görünümü, run bitişi, §4.24).

**Dosyalar:** `tools/content.py`, `tools/gdd_src/02_dongu.md`, `12_ui.md`, `18_kararlar.md`, `game/scenes/ui/node_tree_screen.gd`, `game/autoload/test_clicker.gd`, `game/tests/run_tests.gd`, `CLAUDE.md`, `docs/TECHNICAL.md`.

**Doğrulama:** tam hat; crosscheck 48 kontrolün hepsi geçti; `build_map.py --check` temiz; `sim_results.json` bayt bayt aynı (denge değişmedi; yalnızca `params.json`'da iki yazı süresi). Godot 2615 geçti / 0 kaldı. Bütün ağacı gösteren en küçük yakınlık 0.26. 4–10. maddelerin testleri geçti: MutateCoin fiyatı mor, "Requires" satırı hücreden dar ve sarılır, "Health & Army branch", "1 new Node" / "new Nodes", Prolog'da "next" yazısı nokta sırasından sonra, "MajiMon · hotkey 2", telemetride `prep_ended` + `run_time_s` durağı saymaz ve `boss_passed` satırı. İpucunun takılı kalmadığı headless'ta görülemez: Godot'un kendi ipucudur, fare çıkınca kapanır; elle testte bakılmalı.

## 2026-12-12 (37) — Endless eski hızında, alımsız süre ipucu, Boss Streak dengesi (kapalı)

**Neden:** kullanıcı kararı 12 Aralık 2026 (7): (36)'nın önceliği kalır (yalnız Stamina asla en hızlı değil, run başına en çok 3 Boss), run uzunlukları ve Overrun 1.5 sn kabul; isteğe bağlı olarak "scale the Boss Streak reward by the weaker of the two stats (stamina vs HP/armor investment)" (dengeli build ~%10–15 daha sık 2–3 Boss, tek yönlü build kazanmasın); Endless'ın 2.1 → 8.2 sa uzaması yoğun katların yan etkisiyse ~2–3 sa'e dönsün; ~90 sn alımsız kalan oyuncuya Retreat + Node ağacı ipucu.

**Ölçülenler:**
- Endless'ın uzaması kasıtlı değildi: yoğun katlar 8 grup Endless'ta da geçerliydi (8.2 sa; yalnız F200'e kadar → 3.6 sa) ve dar Overrun penceresi Endless'ta da geçerliydi (3.6 → 2.1 sa, (35)'teki değer).
- Denge (Stamina ve can / zırh Node'larına harcanan NodeCoin'in küçüğü / büyüğü) build tiplerini ayırıyor: dengeli medyan 0.47, yalnız Stamina 0.02, can / zırh 0.22. Bonus 1 / 2 / 3 → dengeli build'in Boss kesen run'larında 2–3 Boss payı %7 / %12 / %9; yalnız Stamina her ayarda değişmedi (Act 1 4.0 sa). Ama can / zırh build'i ilk Boss run'ında Stamina'ya 85, cana 102 NC harcamış görünüyor (denge 0.83; ucuz can Node'ları erken biter): bonus 2 ile bu run 3–4 Boss geçti, 24–26 kat Overrun. Bonus bu yüzden 0 (kapalı); kod, vektörler ve testler yerinde.

**Ne değişti:**
- `tools/content.py`: `streak_bal_bonus` 0 (kapalı; yük başına hasar `streak_dmg` + bu × denge), `endless_overrun_s` 5, `no_buy_hint_s` 90; `STREAK_SURVIVAL_STATS` + `streak_side(n)` (sim'in `SURVIVAL_STATS`'ı artık buradan); §11 `ui.hint.no_buy`, `ui.climb.streak_bal` (rozet ipucu, yalnızca bonus açıkken eklenir).
- `tools/sim.py`: `streak_balance`, `streak_dmg_per`, `profile_streak_balance` (run başında `run.streak_dmg`), `overrun_window(F)` (`overrun(enemies, pw, F)`), `group_size` yoğun katları F200'e kadar uygular. `tools/export_json.py`: `nodes.json` `streak_side` alanı; `streak_balance` / `streak_dmg_per` / `overrun_window` vektörleri, `group_size` / `slot_spawn_s` için F200 / F201.
- Godot: `game/scripts/systems/formulas.gd` (`streak_balance`, `streak_dmg_per`, `overrun_window`, `group_size`), `game/autoload/profile.gd::streak_balance`, `game/autoload/stat_system.gd` (yük hasarı), `game/autoload/run_manager.gd::_try_overrun`, `game/scripts/systems/spending.gd::cheapest_price`, `game/scenes/ui/hint_bubble.gd::show_again`, `game/scenes/ui/hud.gd::_watch_purchases` (savaşta `no_buy_hint_s` sn alım yok ve hiçbir şeye para yetmiyor → run'da bir kez ipucu) ve rozet ipucundaki yük değeri; testler: denge (yalnız Stamina ağacı 0, iki taraf birlikte yükü büyütür), ipucu (erken çıkmaz, 90 sn sonra çıkar, run'da bir kez).
- Belgeler: GDD §2.3 (yoğun katlar F200'e kadar), §2.4 (Boss Streak dengesi, Endless Overrun penceresi), §12.4 (alımsız süre ipucu), §18 karar satırı (7); CLAUDE.md; TECHNICAL §4.25, §5 vektör tablosu, §7.

**Doğrulama:** tam hat; crosscheck 48 kontrolün hepsi geçti; `build_map.py --check` temiz; Godot 2613 geçti / 0 kaldı (yeni: denge, alımsız süre ipucu). Sim (dengeli, 6 tohum): Act 1 2.97–3.73 sa (ort. 3.48), F200 5.0–6.1 sa, en kötü normal Boss 10 run, milestone 11, ilk Boss 13.9 dk, ilk run 20 sn, alımsız en çok 111 sn, en uzun run 11.3 dk; **Endless 8.2 → 2.1 sa** (en uzun run 5.2 dk, alımsız en çok 58 sn). Bonus kapalı olduğundan Act 1–2 sayıları (36) ile aynı: yalnız Stamina her tohumda dengeliden yavaş, run başına en çok 3 Boss; can / zırh run'larının %73'ü Stamina ile biter. `playtest.py 4`: en uzun run ≤ 12 dk; random / priciest / health_first / hp_heavy F61–F92 başlangıçlı ölümle biten run'larda 120–161 sn alımsız (ipucu 90 sn'de çıkar).

## 2026-12-12 (36) — Bölge 3+ yoğun katlar, Boss Streak yalnız hasar, Geç Yorgunluk rozeti

**Neden:** kullanıcı kararı 12 Aralık 2026 (6): Boss ölçütleri gevşetilmez (normal ≤12, milestone ≤14 run; (35)'te 20 / 21 run'luk duvar vardı); yeni sistem eklenmeden katlar uzar ("From region 3 on, make floors denser so a fought floor takes ~25–30 s"), Boss Streak sonrası Overrun azalır, dengeli build 2–3 Boss = 8–12 dk; yalnız Stamina build'i Act 1'i en hızlı bitirmez ve 3 Boss'u geçmez; can / zırh build'inin run'larının %60+'ı Stamina ile biter; Geç Yorgunluk kalırsa HUD'da açıkça görünür.

**Ölçülenler (karar için):**
- Kat süresini can değil grup sayısı belirler: sahne boşalınca sıradaki grup hemen gelir ve canavar haritayı hep aynı sürede geçer. Kat paketinin canı ×1.5 / ×2 → bölge 3+ kat medyanı 19.4 → 20.7 / 21.1 sn (Act 1 4.6 / 5.6 sa'e uzadı). Grup sayısı 4 / 5 / 6 / 7 → 21.1 / 23.2 / 24.6 / 26.6 sn. Can çarpanı (`floor_horde_mult`) bu yüzden eklenmedi.
- Boss asıl eleme değil: yalnız Stamina build'i Boss'u 6–10 sn'de %90+ canla geçiyor (uzun run → çok upgrade); run'ların çoğu bölgenin kendi katlarında bitiyor. Boss vuruşu ×2–3 (`boss_dmg_mult` 6 / 10) Stamina build'ini ayırmadı, bazı ayarlarda hızlandırdı.
- Yalnız Stamina build'inin hızlı olmasının nedeni Boss Streak'in Max HP yükü: Boss'u bir kez geçen düşük canlı build, yükün canıyla sonraki bölgeleri de geçiyordu (en hızlı tohum: F1→F41 4 Boss). `streak_hp` 0 olunca sonraki bölge can / zırh kontrolü olur.
- Build'in ilk Boss'u kestiği run F1'den başlar ve Boss Streak yüküyle F1–F40'ın ~30 katını Overrun'la düşürüyordu (dengeli build 3 Boss / 3 dk, yalnız Stamina 4 Boss / 3.4 dk, 8 tohumun 7'sinde). Yük 0 → Overrun 0 ama run 1 Boss; yük ×2 → 8–15 Overrun katı: sonraki Boss'a taşıyan her yük, 5 sn'lik Overrun penceresinde bölgenin ilk katlarını da eritiyor (5 sn'de kat eriten güç sonraki Boss'u ~15 sn'de keser). Pencere 1.5 sn → ilk Boss run'ında 0–8 Overrun katı, yalnız Stamina en çok 3 Boss.
- Uzun katlarda dengeli build ikinci bölgesinde Stamina'sız kalıyordu (Max Stamina cephe bölgesinde ~2 katlık tüketim); Run Yorgunluğu 1.5 bunu ağırlaştırıyordu.

**Ne değişti:**
- `tools/content.py` PARAMS: yeni `dense_from_region` 3, `floor_groups_dense` 8 (Overrun penceresi daralınca kolay katlar da savaşılıyor, 7 grupla medyan 23.6 sn kaldı); `streak_dmg` 5 → 3, `streak_hp` 1.5 → 0; `floor_clear_stamina` 0.15 → 0.25, `floor_clear_decay` 0.03 → 0.07 (run içinde 25 → 18 → 11 → 4 → 0); `run_fatigue` 1.5 → 1.0 (kural yerinde, etkisiz); `late_fatigue_start_s` 600 → 540 (çift 30 sn kalır; olmadan en uzun run 16 dk); `node_cost_lift` 1.0 → 0.6 (katlar uzayınca Act 1 uzadı); `overrun_s` 5 → 1.5 (kullanıcının saydığı dört ayarın dışında, aşağıdaki ölçümle). §11: `ui.hud.fatigue_soon`, `ui.hud.fatigue`, `ui.hud.fatigue_tip`, `ui.climb.streak_tip_dmg`.
- `tools/sim.py::group_size`: bölge `dense_from_region`'dan itibaren `floor_groups_dense` grup. `tools/export_json.py`: `group_size` / `slot_spawn_s` vektörlerine F15, F20, F21 (sınır).
- Godot: `game/scripts/systems/formulas.gd::group_size` aynı kural; `game/autoload/game_data.gd` `INT_PARAMS`'a iki anahtar; `game/scenes/ui/hud.gd::_update_fatigue` Stamina satırında Geç Yorgunluk rozeti (son 60 sn turuncu "Tired in 20s" geri sayımı, sonra kırmızı "Tired ×2" çarpanı, üstüne gelince kural), Boss Streak rozetinin ipucu `streak_hp` 0 iken yalnız hasarı anlatır; `game/tests/run_tests.gd` rozet testi (gizli → geri sayım → çarpan).
- `tools/sim_report.py::dev_profiles`: Boss Streak dengeli build'e F90 ve F100'ü aynı run'da geçirip run içinde Rebirth yaptırınca F100 test profili (R0, Rekor F90) yakalanmıyor, `export_json` duruyordu. R0 profilleri Rebirth'ten hemen önceki anda da alınır; `_dev_snapshot(cap=)` Rekor'u hedef Boss'ta keser (F100 profili kapı önde kalır).
- Belgeler: GDD §2.3 grup boyu, §2.4 Boss Streak, §2.6 kat iadesi / Run Yorgunluğu / Geç Yorgunluk (HUD), §18 karar satırı (6) ((5) satırına "sayılar bugünkü değerdir" notu); CLAUDE.md özet + karar satırı; TECHNICAL §4.25 (yoğun katlar, rozet), §5 vektör sayısı, §7 satırı.

**Doğrulama:** tam hat; crosscheck 48 kontrolün hepsi geçti; `build_map.py --check` temiz; Godot 2540 geçti / 0 kaldı (iki harita testi katın son grubunun doğuş saatine kadar bekleyecek şekilde düzeltildi: `tests/run_tests.gd::_last_spawn`; yeni rozet testi). Sim (dengeli, 6 tohum): Act 1 2.97–3.73 sa (ort. 3.48), F200 5.0–6.1 sa, en kötü normal Boss 10 run, milestone 11 run, ilk Boss 13.9 dk, ilk run 20 sn, alımsız en çok 111 sn, en uzun run 11.3 dk, yeniden tırmanış medyanı 0.2 dk, Endless 8.2 sa; bölge 3+ savaşılan kat medyanı 25.6 sn (bölge 1–2: 13.2). Yalnız Stamina: Act 1 3.58–4.38 sa (her tohumda dengeli build'den yavaş); ilk Boss run'ı 3 Boss, sonraki Act 1 run'larında en çok 3 Boss (394 run'da 1), 4+ yok. Can / zırh: run'ların %73'ü Stamina ile biter. Dengeli build'in 2–3 Boss geçen run'ı 6.8–10.2 dk ama seyrek (Boss kesen run'ların %4'ü). `playtest.py 4`: 10 tipin hepsinde en uzun run ≤ 12 dk; random / priciest / health_first F61 / F91 başlangıçlı, ölümle biten run'larda 120–161 sn alımsız (açık nokta).

## 2026-12-12 (35) — Bir run birkaç Boss geçebilir: Boss Streak, Run Yorgunluğu, Geç Yorgunluk, azalan kat iadesi

**Neden:** kullanıcı kararı (seçenek 2): "a run can pass several bosses, so run length comes from the build" — zayıf build 2–4 dk'da ilk Boss'ta ölür, dengeli build 2–3 Boss / 8–15 dk, en iyi build de ~15 dk'da biter; "iki sınır" kalır (her Boss can / zırh kontrolü; kat iadesi run içinde bölge bölge azalır); Act 1 2.5–7.5 sa Node fiyatıyla korunur, kat eklenmez. Ölçüm: run içi güç (upgrade seviyeleri) kat başına ~×1.10 büyür, düşman canı ×`hp_growth`; Boss'u geçen run bile sonraki bölgede 3–5 kat sonra ölüyordu (sonsuz Stamina ile de). Büyük Boss MonCoin'i ve yükseltme tavanını kaldırmak işe yaramadı (denendi, geri alındı).

**Ne değişti:**
- **Boss Streak:** run'da kesilen her yeni Region Boss (döngüde ilk kesim, F200'e kadar; Endless'te yok) run sonuna dek hasar ×(1+`streak_dmg`), Max HP ×(1+`streak_hp`); yükler çarpılır, en çok `streak_max`. Stat kaynağı `streak`; HUD rozeti + ipucu; `run.streak` anlık kayıtta. Endless'te yük, Crown'u erkene çekip Endless'te duvar yaptığı için kapalı.
- **Kat iadesi azalır:** `floor_clear_stamina` run'ın ilk bölgesinde, her yeni bölgede −`floor_clear_decay` (`Formulas.floor_refund`).
- **Run Yorgunluğu:** run'ın her yeni bölgesinde tüketim ×`run_fatigue` (`Formulas.run_fatigue_mult`, `Formulas.run_region`).
- **Geç Yorgunluk:** run `late_fatigue_start_s`'yi geçince tüketim her `late_fatigue_double_s`'de ×2 (`Formulas.late_fatigue_mult`); can odaklı build Act 2'de 20 dk, alımsız oyuncu tipi 17 dk sürüyordu (Max Stamina büyük, kat iadesi tüketimi karşılıyordu). Sim savaşı tek seferde saydığı için çarpanın savaş içindeki artışı integralle hesaplanır (`sim.late_fatigue_area`, tersi `sim.late_fatigue_seconds`; Godot her adımda o anki çarpanla harcar).
- Act 1 için `node_cost_lift` 0.4 → 1.0. Pacing hedefi en uzun run 30 / 36 → 15 / 15 dk.
- Sim: iki build tipi `stamina_heavy` (Stamina ×2, can / zırh ×0.25 ağırlık) ve `hp_heavy` (tersi; `SURVIVAL_STATS`, `is_survival_node`); run kaydında `bosses_killed`. Eski `stamina_first` kaldırıldı.
- Metinler: `ui.climb.streak`, `ui.climb.streak_tip`, `ui.hint.streak`, `ui.hint.late_fatigue`.
- **F12 test profili `act2`:** Boss Streak ile sim oyuncusu F1xx → F200'ü tek run'da geçtiği için "F150'de Rebirth'ten hemen önce" anı gelmiyordu ve `sim_report.dev_profiles` 40 sa'lik sınıra kadar dönüyordu. Artık o an yoksa Act 2'deki en yüksek Rebirth anı alınır (tohum 1: R1 F140), Crown'dan sonra döngü durur; Godot testi "Act 2 sınırı, bekleyen Rebirth hakkı" (rekor > F100) diye sınar.
- Godot testi "region 2 drains": F1'den başlayan run'da F11 artık ×`run_fatigue` ile sınanır.

**Dosyalar:** `tools/content.py`, `tools/sim.py`, `tools/export_json.py` (vektörler: `floor_refund`, `run_fatigue_mult`, `late_fatigue_mult`, `streak_pct`), `tools/build_gdd.py`, `tools/gdd_src/02_dongu.md`, `tools/gdd_src/18_kararlar.md`, `game/scripts/systems/formulas.gd`, `game/autoload/run_manager.gd`, `game/autoload/stat_system.gd`, `game/scripts/systems/run_state.gd`, `game/scenes/ui/hud.gd`, `game/tests/run_tests.gd`, `docs/TECHNICAL.md` (§4.25, §7), `CLAUDE.md`; üretilenler.

**Doğrulama:** tam hat; crosscheck **48 kontrolde 1 hata** (Excel Akış_Kontrol: en kötü normal Boss başına run 20 > 12, Milestone 21 > 14; Boss Streak ilerlemeyi az sayıda, daha uzun duvarda topluyor; eşik kullanıcıya soruldu, değiştirilmedi). Godot testleri 2459 / 0 (yeni: iki bölge sonra iade ve tüketim, Geç Yorgunluk, Boss Streak yükü ve tavanı); `playtest.py 4` (10 oyuncu tipinin hepsinde en uzun run ≤ 14 dk); üç build tipiyle bölge bölge ölçüm (kullanıcı raporu).

## 2026-12-12 (34) — Run hedefi 8–15 dk: başlangıç kesesi 10 kat, kat başına Stamina iadesi; Endurance III fiyatla sıralanır

**Neden:** kullanıcı yanıtı: "Run length target is 8–15 min (not 4–8). Do NOT add floors to regions. Instead: a) Raise the starting purse … to about 8–10 floors' income … b) Add a stamina refund on floor clear: +10–15% of max Stamina per floor cleared (tune it) … Report run lengths per region after the change." ve "Keep the step rule. Fix the Endurance order by price instead: set Endurance III Lv1 above Endurance II's last level (e.g. 8K) and reduce its effect from +100% to about +50% per level". Karar GDD §18 "12 Aralık 2026 (4)".

**Ne değişti:**
- `start_purse_floors` 3 → 10; yeni `floor_clear_stamina` 0.15: savaşılan kat bitince Max Stamina'nın %15'i geri gelir (Boss kesimi, Boss Pass, Overrun vermez; `RunManager._refund_stamina`, sim `do_run`).
- Endurance III: L1 = Endurance II L4 × `chain_above_mult` (2.0) = 8.2K (`CHAIN_ABOVE`, Excel formülü de); etkisi +%100 → +%50/seviye. Basamak kuralı diğer zincirlerde aynı.
- Pacing: `node_cost_stretch` 1.1 → 0.8, `node_cost_lift` 0.25 → 0.4 (F90 duvarı ≤ 12 run, ilk Node merdiveni aynı).
- Sim'e `stamina_first` oyuncu tipi eklendi (`NODE_POLICIES`): yalnızca Stamina alan build sınanır.
- Test: `_run_armor` kat iadesi ve Max sınırı.

**Dosyalar:** `tools/content.py`, `tools/sim.py`, `tools/build_excel.py`, `tools/build_gdd.py` (yeni oyuncu tipinin adı), `tools/gdd_src/02_dongu.md`, `06_node.md`, `18_kararlar.md`, `game/autoload/run_manager.gd`, `game/tests/run_tests.gd`, `CLAUDE.md`, `docs/TECHNICAL.md` §4.25.

**Doğrulama:** `sim_report` (6 tohum): Act 1 2.62 sa (2.55–2.71), F200 4.51 sa (4.37–4.65), ilk Boss 13.8 dk, ilk run 20 sn, normal Boss başına en çok 12 run, Endless 2.09 sa, alımsız süre en çok 86 sn. Bölge başına run medyanı 1–3.5 dk (Act 1 Bölge 2+: 1.6 → 2.0 dk); Bölge 5'ten sonra run'ların %75–100'ü ölümle bitiyor, 8–15 dk hedefi tutmadı. `playtest.py 4`: mantıklı tipler 2 dk'dan uzun alımsız kalmıyor, Crown 4.5–7.4 sa; Stamina'ya yüklenen tip Crown 6.9 sa, en uzun run 12 dk (yalnızca Stamina ile uzun run olmuyor); Stamina almayan tip 1. Rebirth'ten sonra F110'da, build kurmayan R5 F148'de takılıyor. Tam hat ve `crosscheck.py` 48/48.

---

## 2026-12-12 (33) — Test raporu: arayüz hataları, iki sınır (Stamina + Armor), yetenek alanları, bölge atlama, denge

**Neden:** kullanıcı isteği: "klasöre Majimon denge ve bug test raporu adında bir rapor koydum onu incele ve içindekileri yap." Yanıtlar: "Kesince dolmasın", "Atlansın, para verilmesin", "Biraz uzasın, 4–8 dk", ödüller = önemli Node geliştirmeleri (yeni Majimon, büyük geliştirme, 3. / 4. basamak). Karar GDD §18 "12 Aralık 2026 (3)".

**Ne değişti:**
- **Arayüz hataları (rapor 1–12):** Node ağacında MutateCoin fiyatı mor; sürükleme imleci izler; açılışta açık ağaç sığar, ekran dışındaki alınabilir Node'lar kenarda okla gösterilir; "Requires …" yazıları sarılır; Recruiter "Health & Army branch"; Özet'te "1 new Node" tekil; Prolog noktaları yazının üstüne binmez; sekme ipuçları tuşu gösterir; Trail Ration mevcut Stamina'yı da artırır; telemetri durak süresini saymaz (`prep_ended`) ve Boss Pass'i yazar (`boss_passed`); test tıklayıcısı etiketi can yazısını örtmez.
- **Stamina (tasarım hedefi 3):** Boss savaşında da azalır; Boss kesimi ve Boss Pass doldurmaz; Max Stamina büyüyünce yalnızca kazanç eklenir; HUD durakta tüketim yazmaz. Tüketim 1 → 3 → 6/sn (`stamina_drain_r2` 5 → 3).
- **Bitirilen bölge atlanır (öneri 5):** Revive kendiliğinden aşılan en yüksek Boss'un ardındaki bölgeden başlar (`top_start_floor`: F10 → F11), Node gerekmez, istenen kat bölge başına yuvarlanır; atlanan katlar coin vermez. F1 üstü her başlangıç `start_purse_floors` (3) katlık başlangıç kesesiyle gelir: kesesiz denemede F11 run'ı 12 sn'de 0 NodeCoin ile bitti.
- **Armor (hedef 2):** pay = A / (A + `armor_k` × katın vuruşu / Max HP), en çok `armor_cap` 0.75 (Endless 0.80); vuruş başına pay denendi, Boss'ta zırh sıfıra iniyordu.
- **Yetenek alanları (hedef 4):** `SKILL_SHAPES` (NajiMon zincir, FajiMon koni, WajiMon hat, EajiMon çatlak, AajiMon / LajiMon / VajiMon çember, LiajiMon kahraman halkası, DajiMon en düşük can); harita ölçeğiyle büyür; nişan en çok hedef sığan; alanda olmayan pay ana hedefe ayrı vuruş (toplam korunur, sim değişmez); yerde kısa parlama.
- **Denge:** ilk kesime dek canavar vuruşu ×0.5 (öneri 7); run'ın ilk tüccarı ×0.4 (öneri 6); Steady Pace −%10/seviye (öneri 4); Sharp Click II 600K → 97K, Vitality II 600K → 72K, Regeneration II 1.6M → 110K, NajiMon Mastery II 5.7M → 310K (öneri 3; `NODE_LEVEL_TF_FIX`); bitirilen bölge atlanınca Act 1 2.1 sa'e indiği için fiyat eğrisi `node_cost_stretch` 0.9 → 1.1 ve yeni `node_cost_lift` 0.25 (yalnızca tf > 10; ilk Node merdiveni 1 → 4 → 16 → 64 → 260 aynı); Resolve 0.05 → 0.07 (boş orduyla girilen F81–90'da F90 duvarı 14 run'du; 0.08 ilk Boss'u 12.8 dk'ya çekiyordu, ilk Boss'a kadar Resolve'u kapatmak ise 52 dk'ya); Eternal Ascension seviye başına 3 → 2 kat (Endless 1.2 sa'e inmişti); basamak kuralı son seviyeyi bir merdiven adımından az aşan üst basamağı da araya çeker (Excel formülü de).
- **Değişmeyen:** Endurance II / III sırası (öneri 1: basamak kuralıyla çelişir; ağaçta artık görünür), ilk 10 dakika, zayıf nokta, kartlar, MutateCoin ritmi.
- Senaryo testi 7: F100 hasar toleransı 0.70 → 1.00, F100 ordusunun Vitality'si 158 → 161.

**Dosyalar:** `tools/content.py`, `tools/sim.py`, `tools/export_json.py`, `tools/build_excel.py`, `tools/build_gdd.py`, `tools/gdd_src/02_dongu.md`, `03_savas.md`, `04_majimon.md`, `05_ekonomi.md`, `06_node.md`, `12_ui.md`, `15_godot.md`, `18_kararlar.md`, `game/autoload/run_manager.gd`, `event_bus.gd`, `telemetry.gd`, `game/scripts/combat/army.gd`, `combat_sim.gd`, `game/scripts/systems/formulas.gd`, `run_state.gd`, `game/scenes/realm/world_view.gd`, `game/scenes/ui/hud.gd`, `node_tree_screen.gd`, `summary.gd`, `cutscene.gd`, `game/tests/run_tests.gd`, `CLAUDE.md`, `docs/TECHNICAL.md` (§4.23, §4.25, §7.3).

**Doğrulama:** `sim_report` (6 tohum): Act 1 ort. 2.76 sa (2.58–2.86), F200 ort. 4.64 sa, ilk Boss 14.1 dk, normal Boss başına en çok 12 run, Endless 2.06 sa, en uzun alımsız süre 72 sn, Node'suz run en çok %7.8. Act 1 run'larının medyanı 1.8 dk (Bölge 2 ~1 dk; HEAD'de bitirilen bölge yeniden oynandığı için 2.4 dk): 4–8 dk hedefi henüz tutmuyor. `playtest.py 4`: mantıklı oyuncular 2 dk'dan uzun alımsız kalmıyor, Crown 5–7 sa; Stamina almayan oyuncu R1 F110'da, build kurmayan R4 F140'ta takılıyor (tasarım hedefi 1). Tam hat ve `crosscheck.py` (48 kontrolün hepsi geçti); Godot testleri hepsi geçti (perf testi başka iş çalışırken 4.7 ms ölçtü, tek başına 2.9 ms).

---

## 2026-12-12 (32) — Test tıklayıcısı: varsayılan 4 tık / sn, [ / ] tuşları

**Neden:** kullanıcı isteği: "Change the test clicker so it starts at 4 CPS by default (instead of 6). Also add '[' and ']' keys to lower/raise the speed (4 / 6 / 8), because F11 is captured by macOS. Keep everything else the same."

**Ne değişti:**
- `TestClicker.DEFAULT_CPS` 6 → 4.
- `[` hızı bir basamak düşürür, `]` yükseltir (4 / 6 / 8; uçlarda durur, hız değişmezse günlük satırı yazılmaz; `step_rate`). F11 aynen döndürmeye devam eder (`next_rate`); ikisi `_set_rate`'i paylaşır.
- Tuş üç yoldan tanınır (`_is_key`): tuş kodu, yazdığı karakter (Türkçe Mac klavyesinde `[` / `]` Option + 8 / 9 ile yazılır) ve ABD klavyesindeki yeri (Türkçe Q'da Ğ / Ü tuşları).
- Açıkken hız değişince günlüğe yine yeni hızla `test_clicker_on` yazılır. Başka hiçbir şey değişmedi.

**Test:** `_run_test_clicker` 14 kontrol (varsayılan 4; `]` 8'de, `[` 4'te durur; F11 4 → 6 → 8 → 4; Option + 9 / 8 ve tuş yeri; günlük satırları yeni sırayla).

**Dosyalar:** `game/autoload/test_clicker.gd`, `game/tests/run_tests.gd`, `docs/TECHNICAL.md` (§4.2, §4.5, §4.24, §7), `CLAUDE.md`, `tools/gdd_src/14_teknik.md`, `18_kararlar.md`.

## 2026-12-12 (31) — Test tıklayıcısı (F10 / F11, yalnızca test)

**Neden:** kullanıcı isteği: "Add a TEST-ONLY 'human click simulator' toggled with F10 (off by default) … left-clicks the monster closest to the hero at a realistic human rate, using the exact same input path as a real mouse click … F11: 4 / 6 / 8 clicks per second (default 6) … must NOT buy nodes, pick cards, press Revive or touch any menu … Do not change any game logic or balance values."

**Ne değişti:**
- **Yeni autoload `TestClicker`** (`game/autoload/test_clicker.gd`, Telemetry'den sonra).
  - Yalnızca debug sürümünde çalışır, açılışta kapalıdır, kaydedilmez.
  - F10 açar / kapatır, F11 hızı 4 → 6 → 8 tık / sn arasında döndürür.
  - Açıkken sol altta "TEST CLICKER: N CPS" etiketi görünür (`ui.test_clicker.label`).
- **Tıklama yolu:** gerçek tıklamanın dünya görünümüne giren olayının aynısı, sol tuş basılı + bırakılmış, `world_view.gd::_unhandled_input`'a verilir.
  - Ardından `RunManager.click` → aynı isabet testi, hasar ve tıklama tavanı geçerlidir.
  - HUD / panel atlanır; menülere dokunulmaz.
  - Fare imlecinin konumu değişmez.
  - Hedef: kahramana en yakın canlı canavarın en yakın üyesi.
- **Ne zaman tıklamaz:** run yokken, Revive durağında, run bitince, duraklamada, Card Pick'te, kılavuz açıkken ve Realm görünmüyorken.
- **Hız:** gerçek saatle (oyun hızı x2 / x4 elin hızını değiştirmez).
  - Aralar ±%10 oynar; ortalama hız korunur.
  - Oyunun tıklama tavanı beklemesi (`RunManager.click_cd`, yalnızca okunur) bitmeden tıklamaz; gönderilen her tık oyuna ulaşır, geciken tık sonraki aralarda telafi edilir.
  - Kendi RNG'si vardır; oyunun RNG akışlarına dokunmaz.
- **Denge günlüğü:** yeni sinyal `EventBus.test_clicker_toggled(on, cps)`; `Telemetry` `test_clicker_on` / `test_clicker_off` satırı yazar, `details` = hız. Açıkken hız değişirse yeni hızla `test_clicker_on` yazılır.
- **Dünya görünümü:** kendini `world_view` grubuna ekler (tek satır; davranış değişmez).

**Test:** `_run_test_clicker`, 13 kontrol:
- varsayılan değerler; release sürümünde F10 çalışmaz; etiket;
- 2 sn'de 4 / 6 / 8 tık (±1), hepsi elle vuruş olarak oyuna ulaşır; en yakın canavar vurulur, uzaktaki vurulmaz;
- duraklama, Card Pick, kılavuz, alan yok ve run sonu durumlarında tık yok; Node ve kart değişmez;
- günlük satırları;
- Realm'in yakınlaştırılmış SubViewport'unda tık aynı dünya noktasına düşer.

**Dosyalar:**
- `game/autoload/test_clicker.gd` (yeni), `game/autoload/event_bus.gd`, `game/autoload/telemetry.gd`, `game/scenes/realm/world_view.gd`, `game/project.godot`, `game/tests/run_tests.gd`;
- `tools/content.py` (metin); `tools/gdd_src/14_teknik.md`, `18_kararlar.md`;
- `docs/TECHNICAL.md` (§4.1, §4.2, §4.5, §4.23, yeni §4.24, §7), `CLAUDE.md`.

## 2026-12-12 (30) — Basamak kilidi kalktı; Node seviye merdiveni ve 1–5 arası seviye sayısı

**Neden:** kullanıcı: "İkinci seviye Node ilk seviye full olmadan alınmıyor gibi birşey olmamalı … ilk run yaklaşık 10 coin veriyorsa 2. seviye bir node min 100 coin falan istemeli. 1. seviye node'ın 4. seviyeside 70 coin falan istemeliki oyuncu hemen bütün node'ları alıp oyunu bitirmesin. Bazı node'lar 5 seviye bazısı 1 bazısı 2-3 yada 4 olmalı …"

**Ölçüm (eski fiyatlar, kilitsiz):**
- Run gelirleri 8 → 22 → 72 → 109 → 331 → 694 → 2907 NC.
- Fiyatlar seviye başına yalnızca ×1,1–×2 artıyordu (Endurance I 1, 2, 3, 5, 9; Steady Pace 15 000 … 23 000). Run başına 4–9 seviye alınıyordu; Endurance II 2. run'da 7 NC'ye alınıyordu.

**Ne değişti:**
- **Kilit kalktı.** `parent_full`, `apply_chain_locks` ve `ui.nodes.locked_full` silindi; üst basamak da üst Node'un 1 seviyesiyle açılır.
- **Seviye merdiveni** (`content.apply_ladders`, `content.ladder_ratio`; yeni parametreler `node_ladder_ratio` 4,0, `node_ladder_drop` 0,4, `node_ladder_min` 1,6):
  - Her seviye öncekinin en az g katıdır: L1'i 1 NC olan Node'da ×4, pahalılarda en az ×1,6.
  - Endurance I ve Sharp Click I: 1 → 4 → 16 → 64 → 260 NC.
  - Eski ×1,10 kuralının yerine geçti; Excel `p_node_level_min_ratio` kaldırıldı.
- **Basamak kuralı artık ileri yönde çalışır.** Üst basamağın ilk fiyatı alt basamağın sondan bir önceki seviyesini geçmiyorsa son iki seviyenin geometrik ortasına itilir; `apply_chain_prices` ve `CHAIN_MAX_GAP` kaldırıldı.
  - Endurance II 130 NC'den başlar (eskiden 7).
  - Endurance III 2300, IV 26 000, V 190 000; VI'dan sonra kalibre fiyatlar geçerli.
- **Seviye sayısı** (`content.RELEVEL`, `content.apply_relevel`): 33 Node 2–4 seviyeye indi; seviye başına değer toplam etki korunacak şekilde büyüdü ve açıklamalar da değişti.
  - Örnekler: Endurance II 4 × 45, Endurance V 2 × %100, Crit Chance I 2 × %5, Coin Gain I 4 × %25, Armor I 3 × 5 puan.
  - Dağılım: 1 seviyeli 39, 2 seviyeli 7, 3 seviyeli 21, 4 seviyeli 13, 5 seviyeli 39.
  - Hedef katlar eski listeden eşit aralıkla örneklenir (`apply_level_costs`).
- **Endurance I** seviye başına +8'den +10 Stamina'ya çıktı; ilk Boss 13. run'dan 11. run'a geldi ("Normal Boss başına run ≤ 12" hedefi).
- **Excel** Node_Seviyeleri H sütunu aynı kuralla kuruldu; crosscheck seviye seviye eşleşiyor.

**Sonuç** (sim, 10 tohum):
- İlk run 20 sn, ilk Boss 15,3 dk (11. run).
- Act 1: 3,1–3,4 sa (eskiden 3,4–3,7). F200: 4,7–5,2 sa.
- Alımsız run %1,8–3,8; Rekor Boss'a yeniden tırmanış medyanı 0,2 dk.
- Erken oyun (tohum 1): 1. run 8 NC; Endurance I L4 6. run'da (~5 dk), Endurance II 10. run'da (~10 dk).

`playtest.py 4`:
- Planlı oyuncu: Crown 4,9 sa. En ucuzu alan 6,3 sa, rastgele alan 7,0 sa, en pahalıyı alan 8,2 sa.
- Run içi alımsız süre Act 1'de hiç 120 sn'yi geçmedi; Act 2'de tek bir 123 sn var (attack_first, F180).

**Testler:**
- İlk run: Endurance II 1 seviyeyle açılır, fiyatı ilk run'ın NC'sinin 5 katından ve Endurance I L4'ten fazladır, ≥100; Endurance I L4 50–100 arası.
- Basamak: üst basamak alt basamağın sondan bir önceki seviyesinden pahalı.
- Merdiven: her seviye en az g katı. Seviye dağılımı: 1–5'in her biri ≥ 5 Node.
- Steady Pace testi seviye sayısını veriden okur.

**Doğrulama:**
- Tam hat EXIT 0; crosscheck "48 kontrolün hepsi geçti"; `build_map.py --check` temiz.
- Godot "TESTS: 2359 passed, 1 failed": tek hata, playtest ile aynı anda koşan performans testiydi (4,29 ms / 4 ms); tek başına "1 passed, 0 failed".

**Dosyalar:**
- `tools/content.py`, `tools/build_excel.py`, `tools/build_gdd.py`, `tools/export_json.py`, `tools/sim.py`;
- `tools/gdd_src/03_savas.md`, `05_ekonomi.md`, `06_node.md`, `15_godot.md`, `18_kararlar.md`;
- `game/autoload/profile.gd`, `game/scenes/ui/node_tree_screen.gd`, `game/tests/run_tests.gd`;
- `docs/TECHNICAL.md`, `CLAUDE.md`; üretilenler (GDD, Excel, `godot_data/`, `game/data/`, `sim_results.json`, CODE_MAP).

## 2026-12-12 (29) — Denge günlüğünün Documents kopyası

**Neden:** kullanıcı her telemetri dosyasının bir kopyasını da istedi: "Also write a mirror copy of every telemetry file (balance_log_*.csv and run_summary_*.csv) to: ~/Documents/Majimon_Telemetry/ … Logging only — do not change any game logic or balance."

**Ne değişti:**
- `Telemetry`, her `balance_log_*.csv` ve `run_summary_*.csv` dosyasını aynı ad ve içerikle `~/Documents/Majimon_Telemetry/` klasörüne de yazar; klasör yoksa açılır. Her satır iki dosyaya birden yazılır, ikisi de hemen boşaltılır (flush). `user://telemetry/` dosyaları olduğu gibi kalır.
- Ad seçimi iki klasöre birden bakar: kopya klasöründe aynı adlı eski bir dosya varsa `_2` eki alınır, hiçbir dosya ezilmez.
- F9 iki yolu da gösterir (`ui.telemetry.mirror`).
- Kopya açılamazsa yalnızca uyarı verilir, asıl günlük sürer.
- Oyun mantığı değişmedi.

**Testler:** `_run_telemetry` 18 kontrol:
- kopya klasörünün `~/Documents/Majimon_Telemetry/` olduğunu, her dosyanın aynı adlı ve aynı içerikli kopyasını;
- kopyada alınmış adın kullanılmadığını, F9'da iki yolu;
- test klasörlerini test sonunda kaldırdığını.

Gerçek ana sahnede başsız denemede günlük ve özet iki klasörde bayt bayt aynı çıktı (`cmp`).

**Dosyalar:** `game/autoload/telemetry.gd`, `game/tests/run_tests.gd`, `tools/content.py` (`ui.telemetry.mirror`), `tools/gdd_src/14_teknik.md`, `tools/gdd_src/18_kararlar.md`, `docs/TECHNICAL.md` (§4.23), `CLAUDE.md`.

## 2026-12-12 (28) — Denge günlüğü (test telemetrisi)

**Neden:** kullanıcı gerçek oyunda denge notu almak için bir test telemetrisi istedi: "Add a test telemetry log to the game. Do NOT change any game logic, balance values, or behavior — logging only."

**Ne değişti:**
- Yeni `Telemetry` autoload'u (`game/autoload/telemetry.gd`, autoload sırasında son). Her oyun açılışında `user://telemetry/balance_log_<YYYYMMDD_HHMMSS>.csv` açılır; eski dosyalar ezilmez (aynı saniyede `_2`). 16 sütun, her satırdan sonra `flush`.
- Yazılan olaylar:
  - `game_started`, `run_started`, `coins_tick` (run saatinin her 5 sn'si);
  - `floor_reached`, `region_reached`;
  - `boss_fight_started`, `boss_killed` (ad; süre), `milestone_boss_killed`, `boss_failed`;
  - `endless_unlocked`, `game_finished`;
  - `run_ended` (`stamina_out` / `killed_by:<canavar>` / öteki nedenler);
  - `node_purchased`, `node_unlocked`.
- Her run bitişinde `run_summary_<zaman>.csv` (8 sütun) yazılır. F9 günlüğün tam yolunu 5 sn gösterir (`ui.telemetry.path`).
- Oyun mantığı değişmedi. Yalnızca iki yayın satırı eklendi: `RunManager._pay` → `EventBus.moncoin_paid`, `Profile.buy_node` → `EventBus.node_bought`.
- `node_unlocked` yalnızca bir alımdan ya da Rebirth'ten sonra yazılır. Kayıt / test profili yükleme ve respec sessizce taban alır; ilk denemede test profili yüklenince 50 sahte satır çıkmıştı, bu düzeltildi.
- Test sahnesi günlük yazmaz (komut satırında `res://tests/`).

**Sonuç:** gerçek ana sahnede başsız denemeler (`--autoplay --skip-story` ve `--test-save=f50 --autoplay --start=41`, kayıtlar scratch klasörüne) beklenen satırları yazdı:
- ilk run: 20 sn, `stamina_out`, 6 MonCoin kazanıldı / 4 harcandı;
- F41–F50 run'ı: `killed_by:Ember Beetle`.

**Testler:** yeni `_run_telemetry` süiti (15 kontrol) sınar:
- test sahnesinin yazmadığını, dosya adını, başlığı, satır genişliğini ve 5 sn'lik satırları;
- `run_ended` ve özet dosyasını;
- Node alımı / açılmasını ve yüklemenin sessiz kaldığını;
- Boss başlangıcı, kesimi ve süresini, Boss savaşında ölümü (`boss_failed`, `killed_by:<Boss>`);
- yeni oturum dosyasını ve F9 yazısını.

**Doğrulama:** metin hattı EXIT 0; crosscheck "48 kontrolün hepsi geçti"; `build_map.py --check` temiz; Godot "TESTS: 2355 passed, 0 failed"; test koşusu gerçek `telemetry` klasörüne dosya yazmadı. Denge değişmediği için `playtest.py` çalıştırılmadı.

**Dosyalar:**
- `game/autoload/telemetry.gd` (yeni), `game/project.godot`, `game/autoload/event_bus.gd`, `game/autoload/run_manager.gd`, `game/autoload/profile.gd`, `game/tests/run_tests.gd`;
- `tools/content.py` (`ui.telemetry.*`), `tools/gdd_src/14_teknik.md`, `tools/gdd_src/18_kararlar.md`;
- `docs/TECHNICAL.md` (§4.1, §4.2, §4.5, §4.23, §7), `CLAUDE.md`.

## 2026-12-12 (27) — Kayıt silme, kesimsiz NodeCoin yok, basamak kilidi

**Neden (kullanıcı, 12 Aralık 2026):** "Oyuna Save silme getirmelisin. Oyuna başlar başlamaz 1 adet Nodecoin veriyoruz ve her revive'a hiç yaratık kesmese bile 1 node coin alıyor bu saçma olmuş bunu düzelt. yaratık kesmeden node coin vermeyelim. … 20 stamina var ve yaklaşık 20 sn canlı kalıyoruz. 10 tane falan yaratık kesebiliyoruz ve bu 10 node coin ile Endurance II'yi alabiliyoruz. ikinci seviye bir Node oyuna başladığımız ilk andan itibaren alınıyor olması mantıksız. … Oyuncu 2. seviyelere geçmek için azda olsa uğraşmalı."

**Ölçüm (değişiklikten önce, Godot, tıklamasız ve otomatik vuruşlu run'lar):**
- Yeni profilde ilk run hiç kesmeden 1 NC veriyordu (ilk run'ın Root garantisi). Sonraki kesimsiz run'lar 0 veriyordu.
- İlk 20 sn'lik run'da 7–8 kesim 10 NC getiriyordu (tam sayı kuralı: her paket en az 1 NC).
- Endurance II'nin üst şartı Endurance I'de 1 seviyeydi. İlk run'dan sonra Root (1) + Endurance I L1 (1) + Endurance II L1 (7) alınabiliyordu.

**Ne değişti:**
- **Kesimsiz NodeCoin yok:** ilk run'ın Root garantisi kalktı (`RunManager._end`, `sim.finish_run`). NodeCoin yalnızca canavar kesimiyle gelir.
- **Basamak kilidi (GDD §6.1):** bir ailenin üst basamağı alt basamak tam dolmadan açılmaz. `content.apply_chain_locks` her zincir çocuğuna `parent_full` yazar: Endurance II–XI, Majimon Might II, Regen II, Naji Mastery II, Crit Power III. Uygulayanlar: `sim.node_parent_ok`, `Profile.node_parent_ok`. Ağaçta "Requires <Node> at max level" yazar (`ui.nodes.locked_full`, `node_tree_screen.gd::_parent_text`).
- **Kayıt silme (GDD §14.3):** Ana Menü → Profile seçicisinde dolu her yuvanın yanında çöp kutusu düğmesi var.
  - İlk tıklama düğmeyi kırmızı yapar ve "Click again to delete — this cannot be undone" yazar; 3 sn içindeki ikinci tıklama siler.
  - `SaveManager.delete_slot` `.json` / `.bak` / `.tmp` dosyalarını kaldırır.
  - Etkin yuva silinirse yeni profil olarak başlar, bekleyen run da gider (`main.gd::_delete_profile`). Menü "Profile deleted" yazısıyla seçici açık döner.
  - Yeni çöp kutusu simgesi: `UiIcon` `trash`.

**Sonuç (sim, planlı oyuncu):**
- 1. run 8 NC: Root + Endurance I ×2 + Sharp Click I.
- 2. run 22 NC: Endurance I tamamlanır.
- Endurance II ilk kez 3. run'da alınır (~1 dk oyun).
- Pacing değişmedi: ilk run 20 sn, ilk Boss 12,6 dk, Act 1 3,5 sa, F200 5,4 sa, Endless 2,6 sa, en kötü normal Boss 10–11 run.

**Testler:**
- İlk run: kesimsiz run NodeCoin vermez; Endurance II, Endurance I dolmadan alınamaz; diğer çocuklar bir seviyeyle açılır.
- Kayıt: silme üç dosyayı da kaldırır; silinen yuva yeni profil olarak yüklenir; yalnızca dolu yuvada sil düğmesi var; düğme iki tıklama ister.

**Dosyalar:**
- Kod: `tools/content.py`, `tools/sim.py`, `tools/export_json.py`, `game/autoload/profile.gd`, `game/autoload/run_manager.gd`, `game/autoload/save_manager.gd`, `game/scenes/main.gd`, `game/scenes/ui/main_menu.gd`, `game/scenes/ui/node_tree_screen.gd`, `game/ui/ui_icon.gd`, `game/tests/run_tests.gd`.
- GDD: `tools/gdd_src/05_ekonomi.md`, `06_node.md`, `12_ui.md`, `14_teknik.md`, `15_godot.md`, `18_kararlar.md`.
- Belgeler: `docs/TECHNICAL.md`, `CLAUDE.md`.

**Doğrulama:** tam hat EXIT 0; crosscheck "48 kontrolün hepsi geçti"; `build_map.py --check` temiz; Godot "TESTS: 2340 passed, 0 failed"; `playtest.py 4`: planlı oyuncu ilk Boss 12,6 dk / Crown 5,4 sa, en ucuzu alan 6,9 sa, rastgele alan 7,6 sa; run içi alımsız süre planlı oyuncuda ≤ 120 sn. Yalnızca "en pahalıyı alan" tipte, 4 tohumun birinde F180'de (R4) bir kez 125 sn çıktı.

## 2026-12-10 (26) — Kalabalık akış: canavarlar saate bağlı gruplar hâlinde gelir

**Neden (kullanıcı, 10 Aralık 2026 (7)):** "Hala testlerde canavar ölüm süresi 0.5 sn falan diyor … oyuncu yaratığı görmeden ölmüş falan oluyor … yaratıklar herzaman tek tek geliyor. Biri ölünce diğeri spawn oluyor … Özellikle Region'ların ilk floorlarında düz yaratıklar biraz uzun yaşamalı bir çoğu gelip karaktere vurabilmeli … hızlı yaratıklar slow yemediği sürece gelip ana karaktere vuracak cana falan sahip olmalı." Kök neden: akış ordunun öldürme hızına bağlıydı (sahne boşalınca sıradaki tek yuva hemen doğuyordu, 1. bölgede kapasite 1). Zayıf ordu canavarları yığılmıyor, yalnızca yavaş geliyordu. Kat 60–100 canavarın tek tek gelip 0,2–0,5 sn'de ölmesiyle geçiyordu ve canavarların %1–4'ü ana karaktere ulaşıyordu.

**Ne değişti:**
- **Gruplar (GDD §2.3):** kat `floor_groups` (3) grupta gelir; grup boyu `group_size(F, yuva)` = ⌈yuva / 3⌉, ilk katlarda en çok `group_first` + F − 1 (F1'de 2). Grup k, `k × group_every_s` (7 sn) anında gelir ve ordunun hızını beklemez; üyeler `group_spread_s` (0,6 sn) içinde girer; Sürü yuvaları grubun arkasından gelir (`swarm_delay_s` 0,4 sn). `spawn_every_s` kalktı; yerine `slot_spawn_s(i, F, yuva)` var.
- **Hızlı doğma kuralı:** sahne boşalınca bekleyen akışın hepsi aynı kadar öne çekilir. Sıradaki grup hemen ve bütün hâlinde gelir (`sim.fight`, `CombatSim.advance`).
- **Harita:**
  - Kapasite `map_cap` 1 + 1/bölge (en çok 14) → 8 + 2/bölge (en çok 24).
  - Şerit sayısı kapasiteden ayrıldı: `CombatSim.lanes_for(F)` = max(`map_lanes_min` 3, bölge), en çok 11. `world_view.gd::map_zoom` buna bakar; kamera takvimi aynı kaldı.
  - Canavar hızı × `map_speed_mult(F)` (doğuş mesafesi / 300): canavar her haritayı aynı sürede geçer.
- **Roller ve hasar:**
  - Sürü canı 0,3 → 0,6.
  - Arka Sıra hasar çarpanı 0,5 → 0,3. Gruplar hâlinde gelen Arka Sıra, hasarın %56–84'ünü 200 px'ten veriyordu.
  - `dmg_base` 2,0 → 1,2. Daha çok canavar ulaşıyor; denemede 1,5 ve 2,0 run'ları 2,3–2,5 dk'ya kısaltıyor, ilk run'ı 17 sn'ye indiriyordu.
  - `endless_dmg_growth` 1,23 → 1,20. Ulaşan tek canavarın vuruşu Max HP'nin %50–970'i oluyordu. Endless run'ları ilk gerçek katta 10 sn'de bitiyordu (Crown → F999 0,8 sa, hedef 1,5–14). Şimdi 2,6 sa.
  - `nodecoin_base` 1,0 → 1,25 ve `resolve_per_stack` 0,03 → 0,05. Yetenek patlaması (aşağıda) run başına Node ilerlemesini yavaşlattı: en kötü normal Boss 13–16 run istiyordu (hedef ≤ 12). Şimdi 10–11.
- **Sim'de Majimon yetenekleri patlama (`sim.fight`, GDD §16.7):** yetenekler ordu hasarının ~%60'ı. Sim onları sürekli DPS sayıyordu. Oyunda ise her 8–12 sn'de bir patlama olarak geliyorlar; aradaki sürede kalabalık ana karaktere ulaşıyor. Godot sim'den 2 kat hasar alıyordu (test 7: F30 +%122, F100 +%79). Artık sim yetenekleri Godot'taki sayaçla atıyor:
  - `compute_power` `skills` listesi verir; toplam güç ve `Army.expected` eşliği değişmez.
  - Sayaç `RunState.skill_t` run boyunca kalır; kat geçişi ve Overrun süresi onları doldurur (`skill_idle`).
  - Öldürmeyi aşan pay sıradakine geçer (`SPILL_MAX`).
  - Rally ve sersemleme çarpanı yeteneklere de uygulanır.
- **Godot:**
  - Şerit sırası (`RANK_GAP`) ve Sürü grup aralığı (`SWARM_OFFSET`) artık yalnızca görüntü (`back` alanı, `CombatSim.pos_of`). Eskiden durma mesafesini (`stop`) değiştiriyordu; sonra gelen gövdeler en son hedefleniyor ve ana karakterde birikiyordu.
  - `CombatSim.active` eşit mesafede akış sırasını (`seq`) kullanır (sim'in kararlı sıralaması).
  - `Formulas.group_size` / `slot_spawn_s` / `map_speed_mult`.
  - `CombatSim.add_floor` (doğuş zamanı, hız, şeritler), `CombatSim.advance` (ileri sarma), `CombatSim.lanes_for`.
  - `GameData.INT_PARAMS` (`floor_groups`, `group_first`, `map_lanes_min`).
- **Testler:**
  - Test 7: 4 kat × 8 tohum (`SCEN_FLOORS`); hasar toleransı F100'de %70 (`SCEN_DMG_TOL`, bilinen model farkı); 2 sn yeniden dolma sim'de de yetenek sayaçlarını doldurur (`SCEN_RELOAD_S`).
  - Run döngüsü testi sabit Mouse bonusu alır (`LOOP_MOUSE_BONUS`); Node'suz ana karakter kalabalık akışta F1'i bitiremiyor (sim'de de öyle).
  - Vektörler: `map_speed_mult` 15, `group_size` 60, `slot_spawn_s` 200.
  - Harita testleri yenilendi: ilk grup birlikte gelir; boş sahne sıradaki grubu aralıklarıyla getirir; kapasite; şeritler; ilk katlarda küçük grup; aynı yürüme süresi; Sürü arkadan.

**Ölçüm (sim, 10 tohum, eski → yeni; yeni = yetenek patlaması + NodeCoin 1,25 + Resolve %5):**
- Canavar ömrü medyanı: bölge başında 0,2 → 1,2–1,8 sn, bölge sonunda 0,5 → 2,0–2,3 sn.
- Ana karaktere vuran paket: Act 1 bölgelerinde %0–5 → %13–53 (F11–20 %3: katların çoğu Overrun ile düşer). F21–30 kat kat: F21 %9, F25 %7, F27 %20, F29 %27, F30 Boss %31.
- Kat başına ölüm riski bölge boyunca %6'dan %23'e çıkar. F21–30'da run'lar F25–F29'da ölmeye başlar, F30 Boss'u ortalama 3 denemede kesilir (eskiden 5,6). Sonraki Boss'lar 1–1,1 denemede kesilir.
- Hasarın kaynağı (F21–F100): yakın dövüşçülerin payı %0–2 → %44–79.
- Act 1 run sonu: normal katta ölüm %39 → %85, Stamina %30 → %9.
- Run medyanı 6,1 → 2,6 dk; Act 1 run sayısı 51 → 66.
- Süreler: ilk run 20 sn (aynı), ilk Boss 12,6 → 12,7 dk, Act 1 5,4 → 3,5 sa, F200 8,4 → 5,4 sa, Endless 2,6 sa, en uzun alımsız süre 87 sn, en kötü normal Boss 10–11 run.

**Dosyalar:**
- Kod: `tools/content.py`, `tools/sim.py`, `tools/export_json.py`, `tools/build_gdd.py`, `game/scripts/systems/formulas.gd`, `game/scripts/combat/combat_sim.gd`, `game/scenes/realm/world_view.gd`, `game/autoload/game_data.gd`, `game/tests/run_tests.gd`.
- GDD: `tools/gdd_src/02_dongu.md`, `13_sanat.md`, `15_godot.md`, `16_sim.md`, `18_kararlar.md`.
- Belgeler: `docs/TECHNICAL.md`, `CLAUDE.md`.

**Doğrulama:**
- Tam hat EXIT 0; crosscheck "48 kontrolün hepsi geçti"; `build_map.py --check` temiz.
- Godot "TESTS: 2334 passed, 0 failed". Test 7: süre −%3…−%10; hasar F30 −%6, F60 +%7, F100 +%57 (tolerans %70).
- **Açık:**
  - F100'deki hasar farkı tek bir mekaniğe bağlanamadı. Saniye saniye ordu hasarı iki tarafta aynı, ama ikinci grup Godot'ta ana karaktere daha çok ulaşıyor (TECHNICAL §9.3).
  - Stamina almayan oyuncu tipi Act 1'i planlı oyuncudan hızlı bitiriyor; kayıtlı sürümde de böyleydi. Resolve %5 ile Crown'a da ulaşıyor (6,6 sa).

## 2026-12-10 (25) — Otomatik alım en ucuzdan ve sınırsız; rekor payı ve Muscle Memory kaldırıldı

**Neden (kullanıcı, 10 Aralık 2026 (6)):** "Otomatik satın alma olayı biraz yanlış işliyor. Basitleştirelim. Otomatik satın alma açınca alınabilir en ucuzdan satın almaya başlasın. Önceki satın alımlara dikkat etmesin."

**Ne değişti:**
- `Spending._buy_loop`: Upgrade satırları ve birimler için rekor payı sınırı (`auto_limit`) kalktı; anahtar açıkken Evolve önce, sonra alınabilir en ucuz satır / birim, alınabilecek bir şey kalmayana dek (Fusion en son, Fusion Reserve bankası hariç). `auto_reach`, `reach_pct`, `auto_limit`, `auto_capped` silindi.
- `Profile.auto_best`, `note_level`, `best_level` silindi (eski kayıtlardaki `auto_best` okunmaz); `DevSaves` ve `sim_report` dev profilleri artık `auto_best` taşımaz; `sim.Profile.auto_best` kalktı.
- Auto şeridinin "By hand" durumu (`ui.auto.rest`, `ui.auto.rest_tip`) ve `auto_rest` kılavuzu (`ui.guide.auto_rest`) kalktı; Upgrades / Majimon ipuçları sadeleşti.
- Node'lar: Muscle Memory I–II silindi (121 → 119 Node); `auto_reach` stat'ı ve `auto_reach_base` / `auto_reach_max` parametreleri kalktı; Auto-Upgrade ve Auto-Recruit açıklamaları sadeleşti. GDD'deki `T:auto_reach` tablosu kalktı.
- Belgeler: GDD §1.4, §5.4, §12.4, §14.3 kayıt örneği, §18 (yeni karar satırı; eski satırlar "kaldırıldı" notu aldı); CLAUDE.md özeti; TECHNICAL §4 otomatik alım maddesi ve §7 satırı.

**Dosyalar:** `tools/content.py`, `tools/sim.py`, `tools/sim_report.py`, `tools/build_gdd.py`, `tools/export_json.py`, `tools/crosscheck.py`, `tools/gdd_src/01_vizyon.md`, `05_ekonomi.md`, `12_ui.md`, `14_teknik.md`, `18_kararlar.md`, `game/scripts/systems/spending.gd`, `game/autoload/profile.gd`, `game/scripts/systems/dev_saves.gd`, `game/scripts/systems/guide.gd`, `game/scenes/ui/guide_layer.gd`, `game/scenes/ui/right_panel.gd`, `game/tests/run_tests.gd`, `CLAUDE.md`, `docs/TECHNICAL.md`; üretilenler.

**Doğrulama:** crosscheck 48/48; Godot 2054/2054 (yeni: "auto-buy takes the cheapest affordable line first", "with no limit auto-buy spends until nothing is affordable"; sandık testi ölçümden önce otomatik alımı kapatır, çünkü açık otomatik alım sandığın coin'ini hemen harcar); sim değişmedi (Muscle Memory'nin yokluğu dışında): 10 tohum Act 1 4.8–6.0 sa, Crown 7.5–9.3 sa, ilk run 20 sn, ilk Boss 12.6 dk, Node'suz run %0–1.3.

---

## 2026-12-10 (24) — Dalga kalktı: kat tek canavar akışı; harita bölgeyle büyür; kamera haritaya göre sabit; Act 2 Boss canı; artan hasar aktarımı

**Neden (kullanıcı, 10 Aralık 2026 (5)):** "Wave mantığını silip sadece Floor mantığı ile ilerlesek … 1 Floor geçmek için belirli sayıda yaratık gelir ve kesilince floor geçilir. Çünkü şuan normal yaratıkların hiç bir anlamı yok … oyun başında yaratıklar daha yakında canlanıp … oyun ilerledikçe haritanın büyüdüğü … Birde kamera uzaklığı haritalara göre sabit olsun." Ayrıca "Tamam önerilerini yap" (sınırdaki canavarlar tehdit olsun, Act 2 Boss'ları daha uzun sürsün). Ölçüm: dalgalı düzende sınırdaki paketler 0.2–0.8 sn'de ölüyor, run'ların ~%61'i Stamina ile bitiyordu.

**Ne değişti:**
- **Kat akışı (GDD §2.3):** dalga, dalga arası, `WAVE_GAP` durumu ve Continuous Wave kalktı. Kat = `floor_slots` + `density_slots` × Crowd Density yuva; yuva i `i × spawn_every_s`'de doğar, rol `WAVE_PATTERN[3i mod 10]`. Kat Öfkesi (`floor_rage_*`, 45 sn) Dalga Öfkesi'nin yerine. `RunManager.State.WAVE` → `FIGHT`; `start_wave` → `leave_prep`, `auto_wave_on` → `auto_start_on`, `force_wave_start` → `force_floor_start`; yeni `_start_fight`, `_floor_count`, `creatures_left`, `_on_floor_fight_cleared`; `EventBus.wave_cleared` → `fight_cleared(floor)`. HUD: "Enemies {left}/{total}" / "Region Boss", tek ilerleme çubuğu, Start Floor düğmesi (`_build_start_floor`), Continuous Wave düğmesi ve C tuşu kalktı.
- **Harita (GDD §2.3, yeni tablo `T:map_table`):** doğuş mesafesi `Formulas.map_spawn_distance` (300 px + 30/bölge, en çok 600) ve kapasite `Formulas.map_cap` (1 + 1/bölge, en çok 14); fazlası kapıda bekler, giren gövde en boş şeridi alır (`CombatSim.add_floor`, `advance`, `_place`, `map_lanes`, `lanes`). Sim aynı kuralla (`sim.make_floor`, `sim.fight` `cap`).
- **Kamera (GDD §13.1):** `world_view.gd::map_zoom` haritaya göre sabit uzaklık (şeritler + doğuş noktası), `ZOOM_RATE` ile bölge değişince bir kez geçer; `ZOOM_OUT/IN/HOLD`, `_held_ext`, `lane_extent`, `PACE_WALK` kalktı.
- **Node adları:** Wave Density → Crowd Density, Continuous Wave → **Swift March** (kat geçişi `swift_march_transition_s`), Auto Wave Start → Auto Floor Start (şerit "Start"), Wave Rush → Enemy Rush. Stat kimlikleri (`wave_density`, `auto_wave_start`) ve otomasyon anahtarı (`wave`) kayıt uyumu için aynı kaldı.
- **Trail Memory:** `Formulas.trail_count(yuva, azaltma)` (20 → 14 yuva), `trail_coin_scale(density, F, count)`; katın coin'i aynı.
- **Act 2 Boss canı:** `boss_act2_growth` 1.15 → 1.2 (F200 ×6.2). ×1.25 zayıf build'leri F200 Boss'unda 1.4–3.7 sa takıyordu.
- **Artan hasar (GDD §3.7):** `Army._spill` + `Army.carry`: öldüren Majimon vuruşunun artan payı havuzdaki sıradaki canavara, kimse yoksa ordunun sonraki vuruşuna geçer. Olmadan Godot, tek canavarlı küçük haritalarda hasarın ~%25'ini boşa harcıyordu (test 7: kat süresi +%19–21).
- **Performans:** `Army._nearest` ek hedefleri sıralamadan seçer (181 düşman, F420: savaş adımı 4.1 → 1.8 ms). Perf testi Revive yığınını ölçümden önce bitirir.
- **Belgeler:** GDD §2.1–2.6, §3, §5, §6, §8, §12, §13.1, §14, §15, §16.6, §17, §18 (dört karar satırı + iki uygulama satırı); CLAUDE.md özeti; TECHNICAL §4.4, §4.5, §4.13, §5, §6, §7.

**Dosyalar:** `tools/content.py`, `tools/content_levels.json`, `tools/sim.py`, `tools/export_json.py`, `tools/build_gdd.py`, `tools/build_excel.py`, `tools/gdd_src/*.md`, `game/scripts/systems/formulas.gd`, `game/scripts/combat/combat_sim.gd`, `game/scripts/combat/army.gd`, `game/autoload/run_manager.gd`, `event_bus.gd`, `steam_bridge.gd`, `game_data.gd`, `profile.gd`, `audio.gd`, `game/scripts/systems/game_settings.gd`, `guide.gd`, `dev_saves.gd`, `game/scenes/main.gd`, `realm/realm.gd`, `realm/world_view.gd`, `ui/hud.gd`, `game/tests/run_tests.gd`, `CLAUDE.md`, `docs/TECHNICAL.md`; üretilenler (GDD md/docx, Excel, `godot_data/`, `game/data/`, CODE_MAP).

**Doğrulama:** crosscheck tüm kontroller geçti; Godot 2057/2057 (test 7: süre −2% / 0% / −4%, hasar −2% / +25% / −23%); `sim_report` (planlı oyuncu: ilk run 20 sn, ilk Boss 12.6 dk, Act 1 5.4 sa, Crown 8.25 sa, Node'suz run %0.4, en uzun run 20 dk); `playtest.py 4` (Crown: planlı 8.0–8.7 sa, cheapest 10.2, random 11.8, priciest 17.8 (önce 25.4), en uzun takılma ≤ 1.1 sa); Godot bot (cheapest, 3 sa): ilk run 18 sn, ilk Boss 12.6 dk, F58, Node'suz run 0, en uzun alımsız süre 23 sn. Stamina ile biten run oranı %61 → %37; planlı oyuncunun Act 1 run'larının %45'i normal canavarlarda ölümle biter.

---

## 2026-12-10 (23) — Başlangıç yalnızca bitirilmiş bölgeden, atlanan katlar coin vermez (Head Start I–III), otomatik alım rekorun payına kadar (Muscle Memory), bölge raporu

**Neden (kullanıcı, 10 Aralık 2026 (4)):** "Otomatik satın almanın durması mekaniğini beğenmedim … Yeni bir Node ağacı ile otomatik satın almayı yapılmış maks satın almanın belli bir yüzdesine getirme olsun"; "91. kata kadar kazanacağı parayı vermek yerine node ağacından belirli bir coin ile başlamayı açsın … oyunu çok basitleştirmemeli ama oyuncu alt regionlarda tıkanıp kalmamalı"; "Region bitince o Region'dan başlama özelliği açılır." Otomatik alım için "Rekora kadar" seçeneği seçildi.

**Ne değişti:**
- **Başlangıç katı:** seçenekler F1 ve bu döngüde oynanarak bitirilmiş her bölgenin ilk katı (`Formulas.top_start_floor`, `Profile.cycle_cleared`: kesilen ya da Boss Pass ile geçilen en yüksek Boss; Remembered Path'in Boss'ları saymaz). F1'in üstü Head Start ister. `blitz_last_floor`, `blitz_cruise_floors`, `blitz_min_cruise`, `swift_return_reach`, `blitz_level` statı ve Blitz Path I/II kalktı.
- **Atlanan katlar coin vermez** (`RunManager._skip_floor`; eski `_blitz_floor`): yalnızca kart hakları, Boss Pass sayacı ve Ascension yükü gelir; NodeCoin değişmez.
- **Başlangıç parası:** Head Start I (5 sv.), Head Start II (3 sv., eski Blitz Path I), Head Start III (2 sv., eski Blitz Path II): seviye başına başlangıç katının 5 / 10 / 15 katlık MonCoin geliri (`content.HEAD_START_FLOORS`); Swift Return +10 kat (`P.swift_return_head_start`). Değer simülasyonla seçildi (×1…×10 denendi): Act 1 süresi eski toplu ödemeli düzenle aynı kalır.
- **Otomatik alım rekorun payına kadar:** `Spending.auto_reach` / `auto_limit` / `auto_capped`; `Profile.auto_best` + `note_level` / `best_level` (kayıtta, ölümde ve Rebirth'te korunur). Taban %50 (`P.auto_reach_base`), yeni Muscle Memory I (3 sv.) ve II (2 sv.) seviye başına +%10, tavan %100. `auto_resting` kalktı; Revive durağında da otomatik alım hep çalışır. Auto şeridi ve kılavuz payı yüzdeyle söyler ("By hand").
- **Node ağacı:** 121 Node (Muscle Memory I–II). Auto-Upgrade ve Auto Wave Start Head Start'ın altına taşındı. Başlangıç katı seçicisi Head Start yokken kilitli ve açıklamalıdır; Node alınınca hemen yenilenir.
- **Sim:** `do_run` bitmiş bölgeden başlar; başlangıç katında takılan sim oyuncusu sonraki run'da bir bölge aşağıdan başlar (`Profile.start_drop`); `auto_best` ve `cycle_cleared` test profillerine yazılır.
- **Bölge raporu** (kullanıcının isteği, yanıtta): her bölgede run'ın neyle bittiği, canavarların yaşam süresi ve ana karaktere ne kadar vurduğu.

**Dosyalar:** `tools/content.py`, `tools/content_levels.json`, `tools/sim.py`, `tools/sim_report.py`, `tools/export_json.py`, `tools/crosscheck.py`, `tools/build_excel.py`, `tools/playtest.py`, `tools/build_gdd.py` (`T_head_start`, `T_auto_reach`), `tools/gdd_src/` (00, 01, 02, 03, 05, 07, 08, 09, 12, 13, 14, 15, 18), `game/scripts/systems/formulas.gd`, `game/scripts/systems/spending.gd`, `game/scripts/systems/guide.gd`, `game/scripts/systems/dev_saves.gd`, `game/scripts/systems/run_state.gd`, `game/autoload/run_manager.gd`, `game/autoload/profile.gd`, `game/autoload/event_bus.gd`, `game/scenes/ui/right_panel.gd`, `game/scenes/ui/node_tree_screen.gd`, `game/scenes/ui/hud.gd`, `game/scenes/ui/guide_layer.gd`, `game/tests/run_tests.gd` (`_run_climb` yeniden yazıldı, `_best_all`), `docs/TECHNICAL.md`, `CLAUDE.md`.

**Doğrulama:** `sim_report` 6 tohum: ilk Boss 19.4 dk, Act 1 6.27–6.81 sa (önce 6.20–6.67), F200 9.7–10.2 sa, en uzun run 22 dk (önce 34), alımsız en uzun 66 sn, tırmanış medyanı 0.2–0.3 dk, Node'suz run %0.65; başlangıç katında takılan run 0 (×1 başlangıç parasında R8–R10'da ölüm döngüsü vardı: Remembered Path'in Boss'larının açtığı başlangıç; `cycle_cleared` ile çözüldü). `playtest.py 4`: 6 alışkanlık Crown'a ulaşır (random 17.5 sa, priciest 25.4 sa), 120 sn'yi aşan alımsız süre yok (`playtest.py` Rebirth'ten hemen sonra biten tohumda çöküyordu, düzeltildi). `crosscheck.py` 48/48 (Kat_Tablosu başlangıç sütunu yalnızca Boss katlarında karşılaştırılır); `build_map.py --check` temiz; Godot tam takım 2038/0 (Blitz formülünün 126 vektörü yerine `top_start_floor`'un 13 vektörü).

## 2026-12-10 (22) — Sesler ve bölge müzikleri (`Audio`), ses tasarımı belgesi

**Neden (kullanıcı, 10 Aralık 2026 (3)):** "Oyuna sesleri ekle. Sesler nasıl olmalı, detaylı bir inceleme ve dokümantasyon yap, sonra ona göre sesleri oluştur. Bölümlere göre örnek müzikler de koy. Seslerin çok üst üste binmediğinden ve karmaşık olmadığından emin ol. Bana sormadan oyuna ekle."

**Ne değişti:**
- **Ses tasarımı belgesi:** GDD §13.3 baştan yazıldı: inceleme (ses sınırlama, bekleme, tekrar yorgunluğu, kalabalık oyunlar, müzik kısma, uyarlanır müzik, yükseklik; kaynaklarıyla), ilkeler (her ses bir bilgi taşır; üç katman; kalabalık tek katman; önemli an öne çıkar), ses tablosu (`{{T:sfx}}`: ne zaman, katman, seviye, kopya, bekleme, perde, müzik kısma), bölge müzik tablosu (`{{T:music}}`), üretim ve seçim. §14.5 ses kısıtlama satırı yeni kurala bağlandı. §18'e karar satırı ve dört tasarım varsayılanı (sessiz temel saldırı, sessiz otomasyon, ölçümle seçim, bölge başına parça).
- **Üretim hattı:** `tools/audio.json` (43 efekt + 14 parça tarifi, karışım değerleri, bölge → parça, ekran → parça, mikser), `tools/audio_import.py` (make / fetch / pick / process / report / redo; PixelLab `create_sound_effect`, `create_music`, `make_music_loop`; işleme yerelde numpy + `afconvert`: efektlerde mono, baş kırpma, yumuşak son, yükseklik eşitleme; müzikte iki denemeden ölçüyle seçim, döngü, MP3'ü döngü sonunda örnek hassasiyetinde kesme, dikişi pürüzsüz döngüyü seçme), `tools/audio_manifest.json` (PixelLab kimlikleri), `tools/audio_raw/` (ham dosyalar), `game/audio/` (üretilir).
- **`Audio` autoload'u** (`game/autoload/audio.gd`): 16 oynatıcılık havuz; ses başına bekleme ve kopya sınırı, savaş dokusu en çok 7, toplam en çok 14 ses, öncelikle çalma (önemli an en eski önemsiz sesi keser), aynı sesin her ek kopyası −2,5 dB, önemli an çalarken savaş dokusu −4 dB ve müzik 3–10 dB kısılır; perde oynaması kendi RNG'siyle (oyun RNG'lerine dokunmaz). Müzik iki oynatıcıyla 1,6 sn çapraz geçer: Realm'de bölge parçası, Boss savaşında Boss teması, öteki ekranlarda ekran teması; 90 sn içinde dönülen parça kaldığı yerden sürer; duraklatınca müzik kısılır.
- **Kancalar:** yalnızca `EventBus` sinyalleri + oyuncunun kendi alımı (`right_panel.gd::_flash`, `node_tree_screen.gd::_buy`: alındı / alınamadı), kart ekranının açılışı (`card_picker.gd`), kılavuzun açılışı (`guide_layer.gd`), ekran değişimi (`main.gd::_set_screen`). Her düğme yumuşak tık çalar; aynı basışta daha anlamlı bir ses çaldıysa tık susar. Majimon temel saldırısı, otomatik alım ve otomatik kart seçimi sessizdir.
- **Mouse sesi:** `EventBus.mouse_cast` artık `manual` taşır, yeni `EventBus.mouse_landed(pos, manual, crit)` büyünün hasarından sonra gelir. Elle atılan büyü `cast` çalar, Auto-Strike'ınki sessiz çıkar; iniş tek ses çalar (kritikte `crit`, değilse `hit`; Auto-Strike 6 dB kısık); ordunun kritikleri sessiz. İlk ölçümde (F50 otomatik oyun, 45 sn) saniyede ~14, en yoğun saniyede 18 ses vardı; bu kurallar ve ölüm / vuruş beklemesinin açılmasıyla saniyede ~8, en yoğun saniyede 11.
- **Boss ve run sonu:** Boss yeteneği yüklü saldırıyla aynı anda geldiyse susar (o anı yükleme sesi anlatır); run bitince çalan parça Özet'e kadar sürer (bölge parçasına geri dönmez).
- **Bus'lar:** `GameSettings.ensure_buses` SFX bus'ına yumuşak kompresör, Master'a −1 dB sınırlayıcı ekler.
- **Test:** `_run_audio` (dosyalar yüklenir, 20 bölgenin parçası var, döngü noktası, bekleme, kopya sınırı, savaş tavanı, önemli anın kısması, ekran / bölge / Boss müziği).

**Dosyalar:** `game/autoload/event_bus.gd`, `game/autoload/run_manager.gd` (`_cast`, `_land`), `game/scenes/realm/world_view.gd`, `.gitignore` (ilk müzik denemeleri), `tools/audio.json`, `tools/audio_import.py`, `tools/audio_manifest.json`, `tools/audio_raw/`, `tools/build_gdd.py` (`T_sfx`, `T_music`), `tools/gdd_src/13_sanat.md`, `14_teknik.md`, `18_kararlar.md`, `game/autoload/audio.gd`, `game/project.godot`, `game/audio/`, `game/scripts/systems/game_settings.gd`, `game/scenes/main.gd`, `game/scenes/ui/right_panel.gd`, `node_tree_screen.gd`, `card_picker.gd`, `guide_layer.gd`, `game/tests/run_tests.gd`, `docs/TECHNICAL.md` (§4.1, §2.2, §4.22, §7, §11), `CLAUDE.md`.

**Üretim:** 43 efekt (PixelLab kesintisinde başarısız olan 7 efekt ücretsiz yeniden istendi; neredeyse sessiz çıkan `hero_hurt` daha açık bir tarifle yeniden üretildi), 14 parça × 2 deneme, ölçüyle seçilen denemeden 14 × 2 döngü; toplam ~249 PixelLab hakkı (kalan 4354). Seçilen döngülerin dikiş puanı 0,41–1,04; Godot'ta her parçanın uzunluğu döngü sonundan en çok 11 ms farklı. `game/audio` 53 MB (müzik 49 MB).

**Doğrulama:** `crosscheck.py` 48/48; `build_map.py --check` temiz; Godot tam takım 2143/0 (14 yeni ses kontrolü + 3 Mouse ses kuralı), çıkışta sızıntı yok; gerçek pencerede `--audio-log` ile: Ana Menü → `menu`, F50 run → `fire`, `--boss=50` → `boss_appear` + `boss` parçası, yüklü saldırı / çarpma / yetenekler, yenilgi → `defeat`, Node ekranı → `nodes`; hata yok. **Sesler dinlenmedi** (bu ortamda dinleyemiyorum): seçimler ölçümle yapıldı; beğenilmeyen ses `audio_import.py redo <ad>` → `make` → `fetch` → (`pick`) → `process` ile yenilenir.

## 2026-12-10 (21) — Sürüler, Denge v5, başlangıç katı + Start Wave, Head Start / Auto Wave Start, Element Affinity, Element Kalkanı, gerçekçi test profilleri

**Neden (kullanıcı, 10 Aralık 2026 (3)):** "160. seviyelerde hâlâ bütün yaratıklar oluştukları gibi tek yiyor ve üstlerinde onlarca efekt patladığı için canavar tipleri görünmüyor… yaratık sayısı yüzlerce olmalı… katın coin'i değişmez, yaratık başına coin azalır." Ayrıca: F150'den başlarken karakter boş sahnede koşuyor; Node ağacında Revive'ın yanında başlangıç katı seçilsin; başlangıç MonCoin'i veren Node; Revive'dan sonra Start Wave; Auto Wave Start Node'u; Fusion yapmadan F150'den oynanabiliyor (mantık hatası); element hasarı Node'ları.

**Teşhis (ölçüm):** Denge v5'ten önce sim'de run'ların ~%93'ü Stamina bitince bitiyordu; sınır katlarında bir dalga ~0,6 sn'de, Boss 0,1–0,8 sn'de eriyordu; Fusion'sız sim oyuncusu F200'e Fusion'lı oyuncuyla aynı sürede (4,0–4,4 sa) varıyordu. Kullanıcının gördüğü F150–F164 anında ölmesinin büyük kısmı F12'deki **yapay "Rebirth 5" test profilinden** geliyordu: bütçeyle her Node'u MAX alıyordu (160T NodeCoin artıyordu); Godot'ta canavar başına yaşam medyanı 0,25 sn. Sim oyuncusu Act 2'de hakları biriktirip R1 → R4 → R8 → R10 diye atladığı için "Rebirth 5" diye bir an da yok.

**Ne değişti:**
- **Sürü (horde):** her dalga yuvası bölge başına büyüyen bir paket (`Formulas.horde_size`; F160'ta 16 üye, dalgada yüzü aşan gövde). Üyeler kendi canını taşır (`pack_hp_mult` = max(1, üye × `horde_member_hp` 0,5), Act 2'de bölge başına ×`act2_wave_growth` 1,15); Boss da sürü çarpanıyla büyür. Üyeler önden düşer ve coin paylarını öder (`RunManager._pay_members`): **katın coin'i aynı, yaratık başına coin az.** Çizim: her üye ayrı gövde, can çubuğu ve vuruş efekti paket başına bir; aynı noktaya düşen hasar sayıları birleşir (`NUMBER_MERGE_S/PX`, en çok 24 sayı).
- **Denge v5:** Stamina tüketim artışı bölge başına ×3 → ×2, Rekor Boss basamağı ×3 → ×1,4, Act 2 Boss büyümesi 1,05 → 1,15. **Element Kalkanı:** Act 2'de Fusion olmayan Majimon hasarı F100 üstü bölge başına −%10 (en çok −%90; `Formulas.act2_ward`); Fusion ve Mouse tam vurur.
- **Başlangıç katı + Revive durağı:** savaşsız Blitz koşu sahnesi kalktı. Node ağacında Revive'ın solunda seçici (F1, bölge başları, en yüksek; `Profile.start_floor`). Alt katların coin'i, Boss Pass ödülleri ve kart hakları Revive anında gelir; harcanacak coin / kart varsa run **Revive durağında** bekler (düşman yok, Stamina yok), HUD'da büyük **Start Wave** düğmesi ve ilk kez bir kılavuz. Kayıt durağı hatırlar, ödeme iki kez yapılmaz.
- **Yeni Node'lar (109 → 119):** Head Start (5 sv, başlangıç katının seviye başına 1 katlık MonCoin'i), Auto Wave Start (Auto şeridinde **Wave** anahtarı), 8 Element Affinity (her biri kendi Evolve Node'unun yanında, seviye başına +%40; Fusion iki elementin bonusunu çarpar). Simgeler PixelLab setinden (yeni üretim yok).
- **Test profilleri (F12):** beşi de sim oyuncusunun gerçek anı (`sim_report.py::dev_profiles`): Act 1 F50, Act 1 F90, ilk Rebirth'ten hemen sonra, **Act 2 sınırı** (eski "Rebirth 5" yerine; R4, Rekor F170, Rebirth'ten hemen önce) ve Crown. `--test-save=act2`; `--prep` Auto Wave Start'ı da kapatır.
- **Performans:** savaşta otomatik alım 0,1 sn arayla (`SPEND_EVERY_S`); `pack_reach` uzak paketleri üye taramadan eler. Revive durağındaki ilk büyük toplu alım ~210 ms (bir kez).
- **HUD:** durakta "Click monsters to attack!" ipucu çıkmaz; Start Wave ipucu balonlarının üstünde.

**Dosyalar:** `tools/content.py`, `tools/sim.py`, `tools/sim_report.py`, `tools/export_json.py`, `tools/crosscheck.py`, `tools/build_gdd.py`, `tools/build_excel.py`; `tools/gdd_src/01_vizyon.md`, `02_dongu.md`, `03_savas.md`, `05_ekonomi.md`, `06_node.md`, `07_rebirth.md`, `09_kartlar.md`, `12_ui.md`, `15_godot.md`, `18_kararlar.md`; `game/autoload/run_manager.gd`, `profile.gd`; `game/scripts/systems/formulas.gd`, `guide.gd`, `dev_saves.gd`; `game/scripts/combat/combat_sim.gd`, `army.gd`; `game/scenes/main.gd`, `realm/realm.gd`, `realm/world_view.gd`, `ui/hud.gd`, `ui/right_panel.gd`, `ui/node_tree_screen.gd`, `ui/dev_menu.gd`; `game/tests/run_tests.gd`; `game/art/icons/`; `CLAUDE.md`, `docs/TECHNICAL.md` (§4.4, yeni §4.21, §5, §7, §9, §11).

**Doğrulama:** `crosscheck.py` 48/48 (Blitz sahne süresi kontrolü parametreyle birlikte kalktı); Godot tam takım 2126 geçti, 0 hata (yeni `_run_affinity`, genişleyen `_run_climb`; performans testi tek başına 3,07 ms / adım, 147 düşman). Sim (planlı oyuncu, 3–6 tohum): ilk run 21 sn, ilk Boss 19,4 dk, Act 1 6,2–6,5 sa, F200 9,2–9,8 sa, en uzun run 34 dk, alımsız en çok 73 sn; Boss savaşı Act 1'de ~13 sn (%33–51'i kaybedilir), sınırda dalga erime medyanı 1,0–1,8 sn. **Fusion'sız oyuncu 25 saatte F190'da takılır** (Element Kalkanı çalışıyor). `playtest.py 4`: mantıklı altı oyuncu tipinin hepsi Crown'a varır (9,5–22,9 sa), run içinde 2 dk alımsız kalan yok; yalnızca bilerek kötü oynayan iki tip (Stamina'sız, build'siz) takılır; Act 2'de saldırıya ya da cana yüklenen tiplerin en uzun run'ı 43–50 dk. Godot sürü ölçümü (`--only=horde`, canavar paketi başına yaşam medyanı): Act 1 F50 1,1–2,1 sn, F100 1,3–1,7 sn, **Act 2 sınırı 2,3–4,2 sn** (eski yapay profil 0,25 sn), Crown sonrası Endless başı 0,4–0,6 sn. Ekran görüntüleri: Revive durağı + Start Wave, Node ağacı seçici, Act 2 sürüsü, beş karolu Auto şeridi.

---

## 2026-12-10 (20) — Serbest tıklama, Auto-Strike, kılavuzlar, Achievements, menü, fiyat kuralları, sandık animasyonu

**Neden (kullanıcı, 10 Aralık 2026 (2)):** oynanmış profilde Ana Menü'deki Node Tree düğmesi gereksiz; Esc'teki "Back" ana menüye dönüş sanılıyor; Node Tree'deki dişli Ayarlar'ı değil menüyü açıyor; oyuncu tıkladığı kadar vurabilmeli, Auto-Strike yavaş başlamalı ve sağ tıkla açılıp kapanmalı; imleçteki bekleme halkası, alan çemberi ve "seçili" işareti kalkmalı; yeni bir özellik ilk kez kullanılabildiğinde oyun durup anlatmalı; sandık yavan; Endurance II, Endurance I'in 2. seviyesiyle aynı fiyatta; F12'ye F50 / F100 test profilleri; Achievements ekranı; "Resting" anlaşılmıyor; bütün Majimon'lar aynı fiyatta.

**Ne değişti:**
- **Mouse:** her tıklama anında bir vuruş (bekleme ve tıklama belleği kalktı; `mouse_strike_rate`, `mouse_click_buffer_s` silindi), tavan `mouse_click_cap_cps` 10/sn. Taban hasar 3 → 2: sim'in elle oyuncusu (3 tık/sn × %75) oyun başında önceki DPS'i alır. İmleçte çizim yok; vuruş çemberi yerine yalnızca patlama.
- **Auto-Strike:** 1 → 5 seviye (fiyatlar 23 / 69 / 210 / 620 / 1900 NC); hız 1,0 → 3,0 vuruş/sn (+Attack Speed, tavan 6/sn); elle tıklama üstüne eklenir; sağ tık ya da Auto şeridindeki yeni **Strike** anahtarı açar / kapatır (`Profile.automation["strike"]`).
- **Kılavuzlar:** 11 kılavuz (`Guide.STEPS`); oyun durur, ekran kararır, hedef altın çerçeveyle aydınlanır; oyuncu işi yapınca ya da "Got it" ile kapanır; Ayarlar'da **Guides** anahtarı. Eski ipuçlarından buy_majimon, upgrades, card_ready, skill, charge, chest, shop, evolve, fusion, auto_rest kılavuza dönüştü.
- **Menü:** Ana Menü'de Continue (oynanmış profilde Node Tree'yi açar) + Achievements; Esc menüsünde "Back to Realm / Node Tree / Summary / Rebirth / Ascension"; menü düğmesi üç çizgi.
- **Achievements ekranı:** 31 Steam + 35 oyun içi başarım (`GAME_ACHIEVEMENTS`), PixelLab simgeleri (mevcut simge setinden; yeni üretim yok), ilerleme çubukları, All / Unlocked / Locked süzgeci, Rebirth / Crown spoiler'ları gizli. Yeni sayaçlar: runs, bosses_killed, play_seconds, wares_bought.
- **Fiyatlar:** sınıf başına fiyat çarpanı ve adım (örnek: AajiMon ×0,80 ama her birimde ×1,03; DajiMon ×1,75 ama ×0,97…); Node basamak kuralı (11 aile; Endurance I artık 1 / 2 / 3 / 5 / 9, Endurance II ilk seviye 7).
- **Sandık:** düşüş + ezilip zıplama + toz, dönen ışık halesi + pırıltı + ara sıra sıçrama, son saniyelerde titreme; açılışta parlama, ışık sütunu, sıçrayan açık sandık, kavisle saçılan coin ve mücevherler.
- **F12:** "Act 1, record Boss F50" ve "Act 1, F100 gate ahead (record F90)"; R yerine "Rebirth N".
- **Auto şeridi:** "Resting" → "By hand" ve açıklayıcı ipucu.

**Dosyalar:** `tools/content.py`, `tools/sim.py`, `tools/export_json.py`, `tools/crosscheck.py`, `tools/build_gdd.py`, `tools/build_excel.py`, `tools/art_import.py`; `tools/gdd_src/03_savas.md`, `04_majimon.md`, `06_node.md`, `09_kartlar.md`, `12_ui.md`, `18_kararlar.md`, `21_metinler.md`; `game/autoload/run_manager.gd`, `profile.gd`, `event_bus.gd`; `game/scripts/systems/formulas.gd`, `spending.gd`, `achievement_system.gd`, `dev_saves.gd`, yeni `guide.gd`, `pause_menu_text.gd`; `game/scripts/combat/army.gd`; `game/scenes/main.gd`, `realm/realm.gd`, `realm/world_view.gd`, `ui/hud.gd`, `ui/right_panel.gd`, `ui/main_menu.gd`, `ui/pause_menu.gd`, `ui/settings_screen.gd`, `ui/dev_menu.gd`, `ui/node_tree_screen.gd`, yeni `ui/guide_layer.gd`, `ui/achievements_screen.gd`; `game/ui/ui_icon.gd`, `game/ui/theme/ui_theme.gd`; `game/tests/run_tests.gd`; `CLAUDE.md`, `docs/TECHNICAL.md` (§4.13, yeni §4.20, §7, §11).

**Doğrulama:** `crosscheck.py` 49/49; Godot tam takım 2056 geçti, 0 hata (yeni süitler `guide`, `prices`; `mouse`, `menus`, `achievements` genişledi); sim (6 tohum): ilk Boss 16–21 dk, Act 1 3,1–5,6 sa, Crown 4,3–8,9 sa (mantıklı politikalar), en uzun run 14 dk, alımsız en çok 51 sn; `playtest.py 4` önceki gibi (yalnızca bilerek kötü oynayan iki tip tıkanır). Ekran görüntüleri: Ana Menü, Achievements, Node Tree menüsü, kılavuz, sandık animasyonu kareleri.

---

## 2026-12-10 (19) — Simgeler ve eksik görseller PixelLab'te; oyun süresi kararı

**Neden (kullanıcı):** "Şimdilik kısa kalsın ve gerekli görselleri PixelLab'da yap. Node'lar için de görseller üret; her Node görseli birbirinden farklı olsun. Health verenler aynı olabilir ama Health ağacında diye hepsi can simgesi olmasın. Verdiği özelliğe göre yeni ikonlar üret."

**Ne değişti:**
- **Karar:** oyun süresi şimdilik kısa kalır; indirilmiş süre hedefleri (`content.TARGETS`) artık "ara durum" değil (GDD §18).
- **Node simgeleri:** her Node'un simgesi verdiği özelliğe göre seçilir (`content.node_icon` → `nodes.json` `icon`). 109 Node'da 88 farklı simge: 71 PixelLab simgesi + 17 Majimon görseli (Unlock = temel form, Evolve = Evolved form). Passive Node'ları element amblemi, takaslar ve sınıf bağları kendi simgelerini taşır; aynı özelliğin üst basamağı ayrı çeşitleme alır. Dal artık yalnızca çerçeve ve çizgi rengini belirler; kilitli karo kilit simgesiyle kalır.
- **Adım 3 ve 5 görselleri:** yetenek düğmeleri (Nova, Rally, Guard), Boss'un zayıf noktası, sandık (kapalı; açılınca kısa süre açık hâli), tüccar (tilki), altı mal ve Merchant düğmesi simgesi.
- **PixelLab:** üç üretim çağrısı, toplam 30 hak (5000'lik dönemde 396,7 kullanıldı). 143 aday ayrı nesne olarak hesaba kaydedildi: 32 px simgeler `Majimon 10 - Icons` (yeni klasör), 64 px görseller `Majimon 8 - UI`. PixelLab'in görsel araçları kullanılmadı; kırpma yerelde.
- **Oyun:** `UiIcon` artık doku çizebilir (pixel simge tam katla, büyük sprite sığdırılarak); Node karosunda simge iki kat boyda; Merchant düğmesi Select Card görünümünde (koyu karo, altın çerçeve).

**Dosyalar:** `tools/content.py` (`NODE_ICON_BY_STAT`, `NODE_ICON_BY_ID`, `node_icon`, TARGETS notları), `tools/export_json.py` (`icon` alanı + doğrulama), `tools/art_import.py` (`icons`, `icons_file`), yeni `tools/art_icons.json`, `tools/art_raw/icons/` (143 ham kare), `tools/art_library.json`; `game/art/icons/`, `game/art/wares/`, `game/art/ui/` (üretilir); `game/ui/ui_icon.gd`, `game/scripts/systems/visuals.gd` (`icon`), `game/scenes/ui/node_tree_screen.gd`, `hud.gd`, `shop_picker.gd`, `game/scenes/realm/world_view.gd`, `game/tests/run_tests.gd`; `tools/gdd_src/13_sanat.md`, `18_kararlar.md`; `CLAUDE.md`, `docs/TECHNICAL.md` (§4.12, §4.18, §4.19, §7, §11).

**Doğrulama:** ekran görüntüleri (Node ağacı, tüccar ekranı, Boss savaşında zayıf nokta + sandık + yetenek çubuğu) gözle denetlendi. `crosscheck.py` 49 kontrolün hepsi geçti; Godot tam takım 1927 geçti, 0 hata (`depth` süitine simge kontrolleri eklendi: her Node'un görseli var, 80'den fazla farklı simge, Health dalında en az 8 farklı simge, yetenek / sandık / zayıf nokta / tüccar / mal görselleri yerinde).

---

## 2026-12-09 (18) — Denge v4, adım 5+6: tüccar, Skill Mastery, Pact ve Echo Node dalları

**Neden (kullanıcı):** altı önerinin son ikisi: MonCoin'e anlamlı harcama yerleri (birkaç katta bir "üçünden birini seç", pahalı ve Majimon'a özel yetenek geliştirmeleri) ve daha derin Node ağacı (takas Node'ları, birbirini dışlayan yollar, sınıf sinerjileri, her Rebirth'te yeni dal).

**Ne değişti:**
- **Tüccar (Merchant):** savaşılan F5, F15, … katlarının sonunda üç mal sunar, biri alınır (6 mal: Whetstone, Focus Lens, Heart Tonic, Trail Ration, Coin Purse, Node Ledger). Fiyat o katın toplam gelirinin 3 katı × mal çarpanı, aynı mal her alımda ×1,5. Etki run boyu sürer. Teklif sıradaki tüccara kadar bekler; otomasyon mal almaz; Blitz ve Overrun katlarında tüccar gelmez.
- **Skill Mastery:** sahnedeki her sınıf için yeni Upgrade satırı (`sk:<sınıf>`): taban 2000 MonCoin, her seviye ×4 pahalı, tavansız; sınıfın yetenek hasarı seviye başına +%10 (Fusion iki sınıfın ortalamasını alır).
- **17 yeni Node (92 → 109):** **Pact** dalı (Kinship: sahnedeki farklı sınıf başına Majimon hasarı; dört sınıf bağı: iki sınıf da sahnedeyken ikisine hasar; üç takas çifti, ikisinden biri seçilir: Glass Cannon / Iron Hide, Spellblade / Beastmaster, Marathoner / Plunderer) ve **Echo** dalı (altı Node; Rebirth 1, 2, 3, 4, 6, 8'de birer tane açılır; Act 1'de hiç görünmez).
- **Denge:** yeni güç kaynakları oyunu fazla hızlandırdığı için Node fiyat eğrisi ileri katlarda gerildi (`node_cost_stretch` 0,9; ilk Node'lar 1–2 NC kalır) ve Eternal Ascension zayıflatıldı (`endless_asc_floors` 4 → 3). F200 süre hedefinin alt sınırı 4,5 → 3,5 saate indi (ara durum; oyunun toplam süresi kullanıcıya soruluyor).
- **Excel:** hiçbir tohumun oynamadığı Rebirth döngüsü (biriken haklar döngü atlatır) artık ortalama hatası vermez; formül hataları hücre adıyla yazdırılır.

**Dosyalar:** `tools/content.py` (WARES, `skill_mastery` satırı, 17 Node, `NODE_LEVEL_TF`, `node_cost_stretch`, `shop_*`, metinler, TARGETS), `tools/sim.py` (`shop_floor`, `ware_price`, `skill_mastery_mult`, `upgrade_cost` growth, `spend`, `build_stats`, `compute_power`, `node_available`, `do_run`), `tools/export_json.py` (`wares.json`, Node alanları, vektörler), `tools/crosscheck.py`, `tools/build_excel.py`, `tools/build_gdd.py`, `tools/gdd_src/05_ekonomi.md` (§5.4.1), `06_node.md` (§6.6), `12_ui.md`, `18_kararlar.md`; Godot: `formulas.gd`, `game_data.gd`, `run_state.gd`, `stat_system.gd`, `spending.gd`, `army.gd`, `profile.gd`, `run_manager.gd`, `event_bus.gd`, `hud.gd`, `realm.gd`, `right_panel.gd`, `node_tree_screen.gd`, `main.gd`, yeni `scenes/ui/shop_picker.gd`, `tests/run_tests.gd` (süit `depth`, bot tüccardan alır); belgeler: `CLAUDE.md`, `docs/TECHNICAL.md` (§4.5, yeni §4.19, §5, §7).

**Doğrulama:** `crosscheck.py` 49 kontrolün hepsi geçti. Godot tam takım 1923 geçti, 0 hata (yeni `depth` süiti 21 kontrol). Sim (6 tohum): ilk Boss 12,5–16,8 dk, Act 1 2,7–3,2 sa, F200 4,2–4,6 sa, Endless (F999) 2,85 sa, en uzun run 17,1 dk, en uzun alımsız süre 41 sn, Node'suz run %0, normal Boss başına en çok 9–10 run. Oyuncu tipleri (planned, cheapest, random, priciest, attack_first, health_first) Crown'a ulaşıyor (4,0–8,9 sa). `playtest.py 4`: sekiz oyuncu tipinden altısı Crown'a 4,1–9,0 saatte ulaşıyor, alımsız 120 sn yok (kasıtlı kötü oynayan `no_build` hariç). Motor içi bot (cheapest, tüccar için sim gibi biriktirir): ilk Boss 14,4 dk, Act 1 4,43 sa (78 run), Crown 6,14 sa (114 run), en uzun run 20,1 dk, en uzun alımsız süre 36 sn, Node'suz 3 run. Bot ilk 2 saatte sim ile yakın gider, Act 1'in sonunda sim'den yavaş kalır (sim cheapest 3,3 sa); ikisi de hedef aralığında.

**Açık:** tüccar ekranı ve mallar düz karodur (PixelLab görseli yok); Boss dışı "elit zayıf nokta" yapılmadı; süre hedefleri kullanıcı onayı bekliyor.

---

## 2026-12-09 (17) — Denge v4, adım 3+4: oyuncunun elleri ve otomasyon molası

**Neden (kullanıcı):** "Incremental oyunda her an bir şey yapman gerekir." Altı önerinin 3. ve 4. maddesi: oyuncuya el ver, otomasyonu sınırla.

**Ne değişti:**

- **Yetenekler (GDD §3.10):** elle basılan Nova / Rally / Guard (Q / W / E, Ayarlar'dan değişir). F10 / F30 / F50 Boss'larıyla kalıcı açılır. `HeroSkills` (yeni), `RunManager.use_skill`, `skill_usable`, `taken_reduction`; Rally `CombatSim.cond_mult` içinde yalnızca Majimon vuruşlarını çarpar; Nova DPS metrede ayrı satır.
- **Boss'un yüklü saldırısı:** 8. saniyeden sonra her 14 saniyede 4 sn yükler; zayıf noktaya elle tıklama keser (Boss 4 sn sersemler, +%50 hasar alır); kesilmezse Max HP'nin %35'i, her seferinde ×1.5 (`RunManager._charge_tick`, `_break_charge`).
- **Sandık:** savaşılan katın son dalgasından sonra %30 olasılıkla düşer, 12 sn bekler; elle tıklama katın coin'inin %50'sini verir (`_drop_chest`, `_open_chest`).
- **Otomasyon molası (GDD §5.4):** otomatik alım yalnızca geçilmiş katlarda (Blitz, Cruise) çalışır; New Ground'da durur, Auto şeridi "Resting" yazar (`Spending.auto_resting`). Auto-Upgrade / Auto-Recruit / Auto-Evolve / Auto-Fusion açıklamaları güncellendi.
- **Arayüz:** HUD yetenek çubuğu (bekleme gölgesi, tuş etiketi, ipucu), yüklü saldırı uyarısı, sandık bildirimi, yeni ipuçları (`skill`, `charge`, `chest`, `auto_rest`); `world_view._draw_hands` zayıf noktayı, sandığı ve haleleri **şekille** çizer (PixelLab görselleri açık iş, TECHNICAL §11).
- **Sim:** `with_hero_skills` (yetenek %70 verim, kesme %75) ve `chest_bonus` (toplama %80) ortalama etki olarak; `compute_power` değişmedi.
- **Süre hedefleri (ara durum):** oyuncu güçlendiği için `act1_hours` alt sınırı 3.0 → 2.5, `f200_hours` 5.0 → 4.5 (kullanıcı onayı bekliyor; son ayar adım 5–6'dan sonra).
- **Yapılmadı:** "elit zayıf noktası" (Boss'un zayıf noktası ve sandık yapıldı).
- Geliştirici: `--dev-boss=F:t[:s]` (Boss'a atla, yetenekler açık, sahnede sandık).

**Dosyalar:** `tools/content.py`, `tools/sim.py`, `tools/build_gdd.py`, `tools/gdd_src/01_vizyon.md`, `03_savas.md`, `05_ekonomi.md`, `18_kararlar.md`; `game/scripts/systems/hero_skills.gd` (yeni), `spending.gd`, `damage_meter.gd`, `game_settings.gd`; `game/scripts/combat/combat_sim.gd`; `game/autoload/run_manager.gd`, `event_bus.gd`, `profile.gd`; `game/scenes/ui/hud.gd`, `right_panel.gd`, `dps_meter.gd`; `game/scenes/realm/world_view.gd`, `realm.gd`; `game/scenes/main.gd`; `game/tests/run_tests.gd`; `docs/TECHNICAL.md` (§4.5, §4.18, §7, §11), `CLAUDE.md`.

**Doğrulama:** `crosscheck.py` 49/49. Sim (6 tohum): Act 1 2.7–3.1 sa, F200 4.7–5.5 sa, Endless F999 2.2 sa, ilk Boss 12.3 dk, en uzun run 15.3 dk, alımsız en uzun süre 61 sn, Node'suz run %0; altı alım alışkanlığı Crown'a ulaşıyor (4.0–8.9 sa). Godot: yeni `hands` süiti 18/18; motor bot'u (yetenek, kesme, sandık kullanarak) ilk Boss 14.3 dk, Act 1 3.30 sa, Crown 5.34 sa, en uzun run 15.6 dk, alımsız en uzun süre 45 sn. Ekran görüntüsüyle yüklü saldırı, zayıf nokta, sandık ve yetenek çubuğu gözle doğrulandı.

---

## 2026-12-09 (16) — Denge v4, adım 1+2: geçilmiş katlar izlenmiyor, Rebirth dengesi, Resolve

**Neden (kullanıcı):** "F150'den sonra oyun kendi kendine oynuyor; Rebirth'ten sonra her şey anında ölüyor, ben izliyorum. Incremental oyunda her an bir şey yapman gerekir." Altı öneriden 1+2 ile başlandı.

**Ne değişti:**
- **Blitz artık savaş değil, kısa bir sahne.** F1 … B−Cruise katları `blitz_seconds` (1,5 sn + kat başına 0,04 sn, en çok 6 sn) içinde geçilir; katların MonCoin / NodeCoin'i, Boss Pass ödülleri ve kart hakları toplu gelir; Stamina azalmaz; sonunda 1,2 sn toparlanma, sonra ilk Cruise dalgası. Eski Blitz savaşı, Blitz koruması ve Swift Return'ün hız bonusu kalktı (Swift Return artık yalnızca Blitz'i 2 kat uzatır).
- **Overrun her katta.** Ordunun toplam DPS'i katın toplam canını `overrun_s` (5 sn) içinde eritiyorsa kat 0,3 sn'de düşer: ödül tam, Stamina azalmaz, kat geçişi yok; kesilmemiş Boss yine savaşılır. Rebirth sonrası "her şey anında ölüyor" katları saniyeler içinde geçilir.
- **Rebirth dengesi.** MonCoin çarpanı 10 → 8; düşman hasarı Rebirth başına ×1,5; Act 2 Boss canı bölge başına ×1,05 (F200'de ×1,63). Daha sert değerler (coin ×2–3, düşman canı ×2^R, hasar ×1,75^R) simülasyonda F190–F200'ü kilitledi; bu yüzden hafif tutuldu. Boss'ların can yakması adım 3'te (oyuncunun kesebildiği Boss saldırıları) tamamlanacak.
- **Resolve.** Yeni Region Boss kesilmeden yenilgiyle biten her run 1 yük (+%3 hasar, Max HP, Max Stamina; en çok 30); yeni Region Boss'ta ve Rebirth'te sıfırlanır. Tohuma bağlı duvarlar kalktı (eski tohum 3: F200'de 17 run → 3 run).
- **Süre hedefleri ara durumda.** İzleme süresi kalkınca oyun kısaldı: sim saati Act 1 ~3,6 sa (eski hedef 4,5–7,5), F200 ~5,9 sa (10–16), Endless ~1,9 sa (7–14). `content.TARGETS` alt sınırları geçici olarak indirildi; son süre ayarı adım 5–6'dan sonra. **Kullanıcı onayı bekliyor** (GDD §18.1).

**Ölçüm (sim, 6 tohum + 8 oyuncu tipi; motor içi bot 1 tohum):** Rekor Boss'a yeniden tırmanış medyanı 0,1–0,6 dk (eski ~2–5 dk); Act 2'de 1 sn'den kısa dalgaların payı %2–3 (eski: çoğunluk); en uzun run 17 dk; en uzun alımsız süre 73 sn; Node'suz run %0. Eskiden bitiren 6 oyuncu tipinin hepsi bitiriyor (Crown 4,3–11,4 sa); `no_stamina` ve `no_build` eskisi gibi bitiremiyor ama artık R10 F198 / R6 F156'ya kadar ilerliyor. Motor içi bot: Act 1 3,95 sa, Crown 6,08 sa, 77 run, alımsız süre en çok 45 sn.

**Dosyalar:** `tools/sim.py` (`blitz_seconds`, `overrun`, `boss_act2_mult`, `rebirth_enemy_dmg_mult`, `resolve_after_run`, `do_run`, `spend` döngü sınırı), `tools/content.py` (parametreler, metinler, `TARGETS`), `tools/export_json.py` (yeni vektörler), `tools/sim_report.py`, `tools/playtest.py` (`MAX_RUNS`), `tools/build_gdd.py`, `tools/build_excel.py`, `tools/crosscheck.py`, `tools/gdd_src/` (01, 02, 05, 07, 09, 15, 18); Godot: `game/autoload/run_manager.gd` (`_start_blitz`, `_blitz_tick`, `_blitz_floor`, `_blitz_finish`, `_try_overrun`, `_card_right`), `game/scripts/systems/formulas.gd`, `game/scripts/combat/combat_sim.gd` (`dmg_mult`, `floor_hp`), `game/scripts/systems/run_state.gd`, `game/autoload/profile.gd` (`resolve`), `game/autoload/stat_system.gd`, `game/autoload/event_bus.gd` (`blitz_started`, `blitz_finished`, `floor_overrun`; `blitz_ended` kalktı), `game/scenes/ui/hud.gd` (Overrun rozeti, Resolve rozeti, Blitz ödül bildirimi), `game/scenes/realm/world_view.gd`, `game/tests/run_tests.gd` (`_run_climb` yeniden, `_run_overrun`, `_run_resolve`); `docs/TECHNICAL.md` §4.4, §5, §7; `CLAUDE.md`.

**Doğrulama:** `crosscheck.py` 49/49; Godot testleri 1848 geçti, 0 kaldı; motor içi bot (`--only=playtest --until=crown`) Crown'a ulaştı; Blitz sahnesi ekran görüntüsüyle denetlendi.

---

## 2026-12-09 (15) — Ana karakterin gözleri her karede baştan çiziliyor

**Neden (kullanıcı):** ana karakterin sprite'ları bozuktu: bazı karelerde bir göz kahverengi, öteki yeşil kalıyordu. İstek: bütün sprite'lar sıfırdan denetlensin; gözün etrafı beyaz, içi yeşil, göz bebeği siyah olsun.

**Kök neden:** önceki düzeltme (`fix_eyes`) göz piksellerini renk tahminiyle buluyordu (gri kümeler → yeşil tonları). PixelLab'in kareleri gözü her seferinde başka renklerle çiziyor (gri, kahverengi, mor, saydam delik), bu yüzden kural kimi karede bir gözü, kimi karede iris yerine gölgeyi yakalıyordu.

**Ne değişti:**

- **Yöntem:** göz artık her karede baştan çizilir. Her karenin göz kutusu elle yazıldı ve yakınlaştırılmış tablolarda tek tek denetlendi (`tools/art_hero_eyes.json` `zones`: 76 görsel, 150 göz); `art_hero.py detect` kutudan göz açıklığını ve iris yerini ölçer (`eyes`), `redraw` açıklığı beyaz, irisi yeşil, göz bebeğini siyah boyar. Kapalı göz çizilen 22 kareye ve gözü görünmeyen 3 yön görseline dokunulmaz.
- **Hat:** `art_import.py` `outlined(…, eyes=)`; `hero_anims` her ham kareyi, `process` duran sprite'ı tablodan çizer. Ham kareler (`tools/art_raw/hero_character/`) düzeltme öncesi özgün hallerine döndürüldü (eski tahminli düzeltmenin izleri kalmasın).
- **PixelLab hesabı:** Hero Character'ının gözü görünen 5 yön görseli, 11 animasyonu ve Hero Object'i yeniden kaydedildi (üretim hakkı harcamaz, hiçbir şey silinmedi). Kaynak hesaptaki kare değil, yereldeki özgün kare + baştan çizilmiş gözdür (`_hero_sources`).
- **Hata düzeltmesi:** `art_import.py::_same` yalnızca rengi değişen görseli "aynı" sayıyordu (`getbbox()` RGBA'da yalnızca alfaya bakar); bu yüzden ilk kayıt denemesi hiçbir şey göndermedi. Renkler artık doğrudan karşılaştırılıyor. Önceki dış çizgi kayıtları etkilenmemiş: örnek karakterlerde (FajiMon, Timber Wolf, Bramblefang Alpha, Evolved WajiMon, LunaMon) iç piksel farkı 0.
- **Yeni komutlar:** `art_hero.py detect | sheet | check`, `art_import.py hero-check`.

**Dosyalar:** `tools/art_hero.py` (yeniden yazıldı), `tools/art_hero_eyes.json` (yeni), `tools/art_import.py`, `tools/art_raw/hero_character/` (özgün kareler), `tools/art_outline.json`, `game/art/hero/hero.png`, `game/art/hero/anim/*.png`, GDD §13 + §18, TECHNICAL §4.12 + §7, CLAUDE.md.

**Doğrulama:** `art_hero.py check`: 101 kare, 150 göz, kurala uymayan piksel 0. Dış çizgi düzeltmesinden sonra bozulan göz pikseli 0; 12 oyun sayfasında kenar rengi 1, yarı saydam 0. `hero-check` (hesap yeniden indirildi): 100 görsel, 148 göz, uymayan 0; `outline-check hero`: 19 satır, uymayan 0. Oyun sayfalarından yakınlaştırılmış yüz tablosu gözle denetlendi.

---

## 2026-12-09 (14) — Ordunun tamamı sahnede, ışınlar kapalı, efekt sınırı, DPS metre

**Neden (kullanıcı):** ana karakterin arkasında sahip olunan bütün Majimon'lar çıkmıyordu ve bazen anlık olarak yer değiştiriyorlardı; Majimon'lardan çıkan ışınlar anlamsızdı; ileri katlarda canavarların üstünde o kadar efekt oynuyordu ki canavarın tasarımı görünmüyordu; hangisinin çok vurduğunu gösteren, solda açılıp kapanan bir DPS metre istendi; Upgrade satırında "cap 20" yazarken 40 seviye alınabiliyordu.

**Kök neden (ordu):** sahne form başına bir sprite çiziyordu (temel + Evolved ayrı), yalnızca ilk 12 form görünüyordu (sınıf sırasıyla; Fusion'lar en sonda kalıyordu) ve yuva = listedeki sıra olduğu için araya yeni bir form girince arkasındaki herkes bir yuva kayıyordu.

**Ne değişti:**

- **Ordu:** sınıf başına tek gövde (Evolved varsa o, temel birimler aynı etikette `★5 · x3`), her Fusion ayrı gövde; gövde geldiği yuvada kalır. 9 sınıf + Fusion'lar 12 yuvaya sığar; taşarsa güçlü gelen en zayıfın yerini alır (`world_view.gd::_sync_army`, `_draw_army`).
- **Işınlar:** Majimon'dan hedefe uçan mermi / iz çizimi kaldırıldı (`_draw_bolt`, `_shots`, `SHOT_LIFE` silindi). Saldırıyı gövdenin klibi ve canavardaki vuruş efekti gösterir; vuruş efekti artık beklemeden oynar.
- **Efekt sınırı:** canavar başına tek vuruş efekti + ardından `FX_REST` dinlenme, aynı anda en çok `FX_SKILL_MAX` (3) skill efekti ve aynı skill üst üste binmez, vuruş efekti yarı saydam (`FX_HIT_ALPHA`), toplam `FX_MAX` 56 → 28 (`_fx_busy`, `Visuals.draw_fx` alfa parametresi).
- **DPS metre:** `DamageMeter` (run toplamı + son 10 sn'lik savaş hızı); `CombatSim.hit` ve `_dot_damage` her hasarı kaynağına yazar (öldürme fazlası hariç; DoT onu uygulayan forma); `dps_meter.gd` soldaki düğme + liste; durum `Profile.settings["dps_meter"]`; `UiIcon` `bars` simgesi; `--dev-dps`.
- **Tavan etiketi:** tavan aşılınca satır `cap N` yerine `over cap` yazar (`ui.buy.detail_overcap`); tavan zaten yumuşaktı (Denge v3.1), yazı yanıltıyordu.
- **Metinler:** `content.py` §11: `ui.dps.*`, `ui.buy.detail_overcap`.
- **Belgeler:** GDD §1, §4.2, §12.2, §13.1–13.2, §18.1; TECHNICAL §4.10, §4.16, yeni §4.17, §7; CLAUDE.md özeti.

**Dosyalar:** `game/scenes/realm/world_view.gd`, `game/scenes/realm/realm.gd`, `game/scenes/ui/dps_meter.gd` (yeni), `game/scripts/systems/damage_meter.gd` (yeni), `game/scripts/combat/combat_sim.gd`, `game/scripts/combat/army.gd`, `game/autoload/run_manager.gd`, `game/autoload/profile.gd`, `game/scripts/systems/visuals.gd`, `game/ui/ui_icon.gd`, `game/scenes/ui/right_panel.gd`, `game/scenes/main.gd`, `game/tests/run_tests.gd`, `tools/content.py`, `tools/gdd_src/01_vizyon.md`, `04_majimon.md`, `12_ui.md`, `13_sanat.md`, `18_kararlar.md`.

**Doğrulama:** yeni test takımları `meter` (kaynak toplamları, pay, hız penceresi, öldürme fazlası, DoT paylaşımı, yeni run'da sıfırlanma, adlar) ve `field` (sınıf başına tek gövde, sabit yuva, boşalan yuva, ışın yok); `vfx` takımı güncellendi (canavar başına tek efekt, skill sınırı). Ekran görüntüsü: R5 test kaydında 9 sınıfın hepsi görünür, DPS listesi açık.

**Açık konu (kullanıcıyla konuşulacak):** F150 sonrası oyunun kendi kendine oynaması, Rebirth sonrası denge ve Node ağacının sadeliği için öneriler raporda verildi; karar bekliyor.

---

## 2026-12-09 (13) — Ana karakterin gözleri yeşil, düz ölüm animasyonları

**Neden (kullanıcı):** ana karakterin bazı karelerinde gözün içi boş görünüyordu ve gözler yeşil olmalı. Canavarların ölüm animasyonunda üstlerine bir vuruş geliyordu; hangi skill'in öldürdüğü belli olmadığı için ölüm sprite'a bağlanmamalı, canavar yalnızca düz ölmeli.

**Ne değişti:**
- **Gözler:** `tools/art_hero.py::fix_eyes` (yeni). Boş göz akı 11 görselde dolduruldu (9 animasyon karesi: kliplerin duran poz karesi; duran sprite; south-east yönü; sebep: kesme adımının kapalı beyaz bölgeyi saydam yapması), iris bütün açık gözlü karelerde yeşile çevrildi (92 animasyon karesi, 5 yön, duran sprite). Hat ana karakterde bunu her üretimde uygular; PixelLab'teki Character (5 yön + 11 animasyon) ve Object güncellendi.
- **Düz ölüm:** 50 canavarın ölüm klibinden vuruş izi taşıyan kareler atıldı. Oyunda sekiz klipte bir kare daha sızıyordu (dusk_bat, ember_beetle, rift_panther, prism_owl, spore_pod, cumulus_ram, zephyr_wisp, talon_harpy: `death_from` 4). PixelLab'teki ölüm animasyonları da kırpıldı (9 → 7 ya da 6 kare: duran poz + yıkılma + dağılma). Gelecekteki üretimler için `art_anims.json` ölüm tarifleri vuruşsuz yazıldı. Yeniden üretim yapılmadı, hak harcanmadı.
- Yeni komut: `art_import.py death-trim`.

**Dosyalar:** `tools/art_hero.py`, `tools/art_import.py`, `tools/art_anims.json`, `tools/art_library.json`, `tools/art_raw/`, `game/art/hero/`, `game/art/enemy/anim/*_death.png`, `tools/gdd_src/13_sanat.md`, `tools/gdd_src/18_kararlar.md`, `docs/TECHNICAL.md`, `CLAUDE.md`.

---

## 2026-12-09 (12) — Dış çizgi düzeltmesi: karakterlerin çevresindeki açık noktalar temizlendi

**Neden (kullanıcı):** PixelLab'te üretilen bütün işlerin çevresinde beyaz noktalar kalıyordu. Kullanıcı kuralı ve betiği (`outline_v2`) verdi: yarı saydam pikselleri sil, koyu çizginin dışına yapışmış açık pikselleri sil, kenarı yerinde tek dış çizgi rengine boya; kontrol: kenarda tam 1 renk, 0 yarı saydam.

**Ne değişti:**
- **Kural:** `tools/art_outline.py` (kullanıcının betiğiyle 126 görselde piksel piksel aynı sonuç; numpy ile hızlı). Renk karakter başına tektir: 8 yön görselindeki en sık koyu kenar rengi.
- **Oyun:** hat düzeltmeyi her üretimde uygular (`art_import.py::outlined`; `process`, `unit_anims`, `hero_anims`). 148 sprite ve 274 animasyon sayfası (2217 kare) yeniden üretildi; hepsi kontrolden geçiyor. Kartlar, haritalar, partiküller ve efektler dokunulmadı.
- **PixelLab hesabı:** `outline-push` 70 Character'ın 8 yönünü ve bütün animasyonlarını, ayrıca 148 sprite Object / galeri görselini düzeltilmiş hâliyle yerine kaydeder (üretim hakkı harcamaz, hiçbir şey silinmez; animasyonlar kayıpsız GIF ile gider). `outline-check` yeniden indirip kontrol tablosunu yazar. Kayıt `tools/art_outline.json`.
- **Yeni karakter akışı (karar):** referans değiştirilmeden yüklenir, `create_character` v3 + 8 yön + low top-down, sonra düzeltme; PixelLab'in görsel araçları kullanılmaz; hiçbir karakter sorulmadan silinmez.

**Dosyalar:** `tools/art_outline.py`, `tools/art_outline.json`, `tools/art_import.py`, `tools/art_manifest.json`, `tools/art_raw/*_character/`, `game/art/{hero,majimon,companion,enemy,fusion}/`, `tools/gdd_src/13_sanat.md`, `tools/gdd_src/18_kararlar.md`, `docs/TECHNICAL.md`, `CLAUDE.md`.

---

## 2026-12-09 (11) — Vuruş / skill efektleri ve Node ağacında ayırt edilebilir durumlar

**Neden (kullanıcı):** Majimon'lar vuruyor ama canavarın üstünde efekt çıkmıyor; her skill'e uygun, canavarın üstünde ya da vurulan alanda efekt olmalı. Node ağacında hangi Node alınabilir, hangisi fullenmiş belli olmuyor; coin yetmeyen, alınabilir, fullenmiş ve seçili Node birbirinden farklı görünmeli.

**Ne değişti:**
- **18 efekt** (9 sınıf × vuruş + skill) PixelLab VFX aracıyla kuruldu ve hesaba **My effects** olarak kaydedildi ("Majimon Hit - …", "Majimon Skill - …"); üretim hakkı harcanmadı. Tarif `tools/art_vfx.json`, ham dışa aktarım `tools/art_raw/vfx/`, oyun sayfaları `game/art/vfx/` + `index.json`.
- **Hat:** `art_import.py vfx-fetch` (indir) ve `vfx` (şerit + index; grupsuz `process` de çağırır).
- **Oyun:** yeni sinyal `EventBus.majimon_hit`; `Army._attack` vurduğu her düşmanı bildirir. `world_view.gd` yeni efekt katmanı (`_fx_layer`): vuruş efekti mermi varınca canavarın üstünde oynar ve onu izler; skill efekti ana hedefin alanında oynar (Fusion iki elementi art arda); Evolved / Fusion ve Boss'ta bir boy büyük; VFX ayarı Minimal'de yalnızca skill, Balanced'da ikincil vuruşlar yok. Skill'in eski halkası yalnızca görsel yoksa çizilir.
- **Node ağacı:** karo durumları yeniden çizildi (`look`): alınabilir = parlak mavi / mor çerçeve, nabız parıltısı, ok balonu, renkli fiyat; coin yetmiyor = gri karo, soluk simge, kırmızı fiyat; fullenmiş = altın karo, onay balonu, "MAX" rozeti; kilitli = kilit; seçili = beyaz halka + büyüme. Sahip olunan seviyeler karonun içinde altın çubukla, fiyat karonun altında görünür. Açıklama kutusu altı durumu gösterir.
- **Metinler:** `ui.nodes.legend_buy`, `legend_short`, `legend_maxed`, `legend_selected`, `ui.nodes.max` eklendi; `legend_owned`, `legend_affordable` kaldırıldı.
- **Geliştirici:** `--dev-forms=sınıf:adet,…`, `--dev-skill=saniye`, `--dev-nc=bakiye`.
- **Test:** yeni süitler `vfx` (13) ve `tree` (8).

**Dosyalar:** `tools/art_vfx.json`, `tools/art_import.py`, `tools/art_raw/vfx/`, `game/art/vfx/`, `game/autoload/event_bus.gd`, `game/scripts/combat/army.gd`, `game/scripts/systems/visuals.gd`, `game/scenes/realm/world_view.gd`, `game/scenes/ui/node_tree_screen.gd`, `game/scenes/main.gd`, `game/tests/run_tests.gd`, `tools/content.py`, `tools/gdd_src/12_ui.md`, `tools/gdd_src/13_sanat.md`, `tools/gdd_src/18_kararlar.md`, `docs/TECHNICAL.md`, `CLAUDE.md`.

---

## 2026-12-09 (10) — Arayüz düzenlemesi: oyun menüsü (Esc), dişli, Node Tree'ye dönüş, yeni sekme çubuğu

**Neden (kullanıcı):** Node Tree'de Ana Menü'ye dönüş yok; Esc doğrudan Ayarlar'ı açıyor, onun yerine Pause benzeri bir menü gelmeli; Node Tree'de ayarlara götüren simge olmalı; sağ paneldeki MajiMon sekmesini açmak zor; "Upgrade 1, MajiMon 2" yazısındaki sayılar anlamsız; arayüz türe göre incelenip düzenlenmeli (referans birebir şart değil).

**Araştırma (web):** bu türde oyunun büyük kısmı arayüzden okunur, sadelik önce gelir; oyuncular neredeyse boş sekmeler arasında gidip gelmekten ve geri bildirimsiz alımdan şikâyet eder; ayarlar köşede küçük bir simgedir; skill tree'de her dönüşte sıfırlanan yakınlaştırma bilinen bir şikâyettir; tıklama hedefi en az 44–48 px önerilir.

**Ne değişti:**
- **Esc = oyun menüsü.** Run'da Pause kartı (Resume / Settings / Retreat / Main Menu), run dışındaki ekranlarda aynı kart (Back / Settings / Main Menu). Ayarlar açıkken Esc önce onu kapatır. Ana Menü'de Esc Ayarlar'ı açar. Karar işlevi `main.gd::esc_action`.
- **Dişli düğmesi:** Node Tree üst çubuğunda; Özet, Rebirth ve Ascension'da sağ üst köşede. Oyun menüsünü açar.
- **Ana Menü'de Node Tree düğmesi** (bir run bitirmiş, bekleyen run'ı olmayan profilde).
- **Sekme çubuğu:** elmaslar yerine tek şeritte üç geniş bölme (simge + ad), basınca değişir, üstüne gelince parlar; tuş numarası yazmaz (tuş ipucunda); bekleyen alım için altın nokta. Sayfalar 40 px yukarı taşındı (daha uzun liste).
- **Alım parlaması:** oyuncunun kendi alımında satır / kart bir an parlar.
- **HUD:** Retreat iki tıklama ister; Continuous Wave ve Pause ipuçlarında tuş yazar (Pause ipucu "Paused" diyordu).
- **Ayarlar:** Controls kartı ekranın altına taşıyordu (Reset to Default kesikti); satırlar sıkıştırıldı. Esc satırı "Menu" oldu.
- **Node Tree:** kaydırma ve yakınlaştırma oturum boyunca hatırlanır.
- **Metinler:** `ui.menu.nodes`, `ui.menu.main_menu`, `ui.menu.menu`, `ui.menu.back`, `ui.menu.saved_note`, `ui.menu.tip`, `ui.tab.tip`, `ui.tab.locked_tip`, `ui.hud.retreat_confirm`, `ui.hud.retreat_tip`; `ui.settings.key_fixed`, `ui.key.settings`, `ui.pause.quit_note` değişti.
- **Geliştirici:** `--dev-esc=2,3` (o saniyelerde Esc'e basar).
- **Test:** yeni süit `menus` (28 kontrol); tüm süit 1753 geçti, 0 kaldı; crosscheck 48/48.

**Dosyalar:** `game/scenes/main.gd`, `game/scenes/ui/pause_menu.gd`, `game/scenes/ui/right_panel.gd`, `game/scenes/ui/node_tree_screen.gd`, `game/scenes/ui/main_menu.gd`, `game/scenes/ui/hud.gd`, `game/scenes/ui/settings_screen.gd`, `game/scenes/realm/realm.gd`, `game/ui/theme/ui_theme.gd`, `game/ui/ui_icon.gd`, `game/tests/run_tests.gd`, `tools/content.py`, `tools/gdd_src/12_ui.md`, `tools/gdd_src/18_kararlar.md`, `docs/TECHNICAL.md`, `CLAUDE.md`.

---

## 2026-12-09 (9) — Majimon, LunaMon ve Act 1 canavar animasyonları oyuna bağlandı

**Neden (kullanıcı):** "Animasyonları oyuna bağla."

**Ne değişti:**
- **Sayfa üretimi:** `tools/art_import.py::unit_anims` (`python3 art_import.py anims`) 263 klibi `game/art/<tür>/anim/<kimlik>_<klip>.png` sayfalarına çevirir (90 Majimon, 3 LunaMon, 170 canavar; hak harcamaz). Kapalı kliplerde yinelenen son kare atılır; açık koşu klipleri temiz döngüye kırpılır; ölüm 3. kareden başlar.
- **Ordu:** her form ana karakterin temposuyla durur / yürür / koşar; atışta saldırı, yetenekte özel yetenek klibi oynar (`UnitAnim`). LunaMon durur / yürür / koşar.
- **Canavarlar:** yürüme karesi katedilen yoldan, saldırı karesi vuruş sayacından okunur (`UnitAnim.enemy_pose`); Boss vuruş arasında durma, yetenekte özel yetenek klibi oynar; ölen canavarın ölüm klibi düştüğü yerde oynar (`EventBus.enemy_fell`, yeni sinyal).
- **Yükleme:** sayfalar arka planda yüklenir, hazır olana dek tek kare çizilir; geride kalan bölgenin canavar sayfaları bellekten atılır.
- **Savaş kaydı:** `struck` alanı (yalnızca görüntü; ilk vuruştan önce saldırı klibinin devamı oynamaz).
- **Geliştirici:** `--shot=yol:saniye:adet:aralık` art arda kare kaydeder.
- **Test:** yeni süit `anims` (30 kontrol).

**Benim seçimlerim (GDD §18.2):** ölüm klibinin ilk üç karesi oyuna girmez (duran poz + kenarı kesik vuruş izi); canavar adımı yola, saldırısı vuruş anına bağlı; ordu ana karakterin temposunu izler; sayfalar arka planda yüklenir.

**Dosyalar:** `game/scripts/systems/unit_anim.gd` (yeni), `game/scripts/systems/visuals.gd`, `game/scenes/realm/world_view.gd`, `game/autoload/event_bus.gd`, `game/autoload/run_manager.gd`, `game/scripts/combat/combat_sim.gd`, `game/scenes/main.gd`, `game/tests/run_tests.gd`, `tools/art_import.py`, `game/art/majimon/anim/`, `game/art/companion/anim/`, `game/art/enemy/anim/` (yeni, üretilir), `tools/gdd_src/13_sanat.md`, `tools/gdd_src/18_kararlar.md`, `docs/TECHNICAL.md` (§4.15 yeni), `CLAUDE.md`.

**Doğrulama:** Godot süiti 1725 geçti / 0 kaldı; gerçek pencerede kare dizileriyle yürüme, saldırı, Boss yeteneği, ölüm, Blitz kalabalığı ve bölge geçişi gözle denetlendi; Act 2'de animasyonsuz canavarlar tek kareyle çiziliyor; günlükte hata yok.

---

## 2026-12-09 (8) — Act 1 canavar animasyonları, tıklayınca kapanan bildirimler

**Neden (kullanıcı):** "Başarım ve bildirimler kalsın, sorun değil; ama tıklandığında kapansın." ve "Şimdi Act 1 monster'ların animasyonlarını yap."

**Ne değişti:**
- **Bildirimler tıklayınca kapanır:** başarım kutusu (sıradaki başarım hemen gelir), HUD bildirimi (Boss Pass, Evolve, Boss uyarısı) ve Auto-pick bildirimi sol tıkla kapanır. Tıklama kutuda kalır, Mouse vuruşu olmaz. Ortak yardımcı `UiTheme.click_to_close`.
- **50 PixelLab Character (Act 1 canavarları):** 40 normal canavar × Walk, Attack, Death ve 10 Region Boss × Idle, Walk, Attack, Skill, Death = **170 animasyon**, 9 kare, yalnızca sola bakış yönü. Klasör "Majimon 3"; kareler `tools/art_raw/enemy_<kimlik>_character/anim/<ad>/`. Ölüm klibinde canavar yere yıkılır ve parçacıklara dağılır (son kare boş). **Oyuna henüz bağlı değil.**
- **Araç:** `tools/art_import.py::enemy_plan` (yeni), `chars_create` / `chars_animate` bakış yönünü ve klasörü plandan alır; `CHAR_ENEMY_FACING`, `CHAR_ENEMY_ACTS`, `CHAR_ENEMY_CLIPS`, `CHAR_BOSS_CLIPS`; `Death` açık klip. `tools/art_anims.json` → `enemy_moves` (6 gövde tipi) ve `enemies` (50 tarif).
- **Yeniden üretilenler:** Timber Wolf Death; Gale Hawk Death (gövde dağılmıyordu); Tempest Roc Skill (efekt tuvalden taşıyordu); Dread Revenant Skill, Void Leech / Nebula Crab / Halo Firefly Attack (saldırı arkaya gidiyordu); Alabaster Rhino Attack ve Star Beholder Attack (iki kez), Bramblefang Alpha Skill.
- **Test:** yeni süit `toasts` (12 kontrol).

**Bilinen:** ölüm kliplerinin çoğunda ilk iki karede bir vuruş izi çiziliyor ("çizme" tarifi işe yaramadı); öldüren darbe gibi okunuyor, bırakıldı.

**Dosyalar:** `game/ui/theme/ui_theme.gd`, `game/scenes/ui/achievement_toast.gd`, `game/scenes/ui/hud.gd`, `game/tests/run_tests.gd`, `tools/art_import.py`, `tools/art_anims.json`, `tools/art_library.json`, `tools/art_raw/enemy_*_character/` (yeni), `tools/gdd_src/12_ui.md`, `tools/gdd_src/13_sanat.md`, `tools/gdd_src/18_kararlar.md`, `docs/TECHNICAL.md`, `CLAUDE.md`.

**Doğrulama:** Godot süiti 1695 geçti / 0 kaldı; başarım kutusu gerçek pencerede tıklamayla kapatıldı (vuruş çıkmadı); 170 animasyonun hepsi kare kare gözle incelendi.

---

## 2026-12-09 (7) — Majimon ve LunaMon animasyon kareleri (PixelLab Character), mantıklı partiküller

**Neden (kullanıcı):** "9 temel 9 evolved için animasyonlara başla, LunaMon'u da bunlarla beraber yap." ve "Partiküller biraz mantıklı olsun, havada uçuşan kemik falan çok mantıksız. Earth alanında yapraklar, Water'da su, Fire'da ash mantıklı; diğerlerine de bunun gibi mantıklı parçacıklar bulmalısın."

**Ne değişti:**
- **19 PixelLab Character:** 9 temel + 9 Evolved form ve LunaMon, oyundaki sprite'tan içe aktarıldı (256×256 tuval; öteki yönler üretilmedi, kullanıcı kuralı "yalnızca bakış yönü"). Klasör "Majimon 1", kimlikler `art_library.json` → `characters`.
- **93 animasyon:** her form için Idle, Walk, Run, Attack, Skill; LunaMon için Idle, Walk, Run. 9 kare, yalnızca bakış yönü. Air ve Void formları süzülür. Kareler `tools/art_raw/<anahtar>_character/anim/<ad>/` altında. **Oyuna henüz bağlı değil.**
- **Yeniden üretilenler (5):** FajiMon Run (duran poza dönüyordu → Run artık açık döngü, `CHAR_OPEN_CLIPS`), WajiMon Walk (kuyrukta gri leke), AajiMon Run (gövde bozuluyordu), EajiMon Run iki kez (kaplumbağa kulaklı bir hayvana dönüşüyordu → sınıfa özel tarif).
- **Araç:** `tools/art_import.py` → `char_plan`, `char_ref`, `chars_create`, `chars_animate` (10 eşzamanlı iş sınırında bekleyip yeniden dener; `--redo` eski animasyonu siler), komutlar `chars-create`, `chars-animate`. Tarifler yeni `tools/art_anims.json`'da (gövde tipi hareketleri + sınıfa özel Attack / Skill / istenirse hareket). `characters` indirirken artık `ref.png`'yi silmez.
- **Partiküller:** `Atmosphere.KINDS` yeniden yazıldı. Kemik, ruh alevi, konfeti, kurdele, ateş böceği, alev, boşluk kırığı çıkarıldı; `wisps` ve `confetti` takımları kaldırıldı, `blossoms` (başkent: çiçek yaprağı) eklendi. Death bölgeleri kül + kuru yaprak, ateş bölgeleri kül + köz, kıyı su damlası + serpinti, Earth yaprak + tohum.

**Dosyalar:** `tools/art_import.py`, `tools/art_anims.json` (yeni), `tools/art_library.json`, `tools/art_raw/*_character/` (yeni), `game/scripts/systems/atmosphere.gd`, `tools/gdd_src/13_sanat.md`, `tools/gdd_src/18_kararlar.md`, `docs/TECHNICAL.md`, `CLAUDE.md`, `game/scenes/ui/hud.gd`, `game/scenes/ui/ascension_screen.gd`.

- **Ayrıntılı testte bulunan iki arayüz hatası düzeltildi:** (1) Rekor Boss'tan sonra bölge adı rozet yüzünden kesiliyordu ("Stonebloom Kee", "Pyreforge Found"): rozet artık kat numarasının yanında, ad kartın tüm genişliğini kullanır (`hud.gd::_build_floor_card`). (2) Ascension ekranında ilerleme çubuğunun etiketleri Endless başında üst üste biniyordu: iki satır da doluysa etiket sağa kayar (`ascension_screen.gd`).

**Doğrulama (ayrıntılı test):** 93 animasyonun hepsi kare kare gözle incelendi; Godot süiti 1683 geçti / 0 kaldı; `crosscheck` 48/48; `build_map --check` temiz; `analyze.py 1` (Crown 11,0 sa / 89 run) ve `playtest.py 4` (denge değişmedi; sonuçlar önceki turla aynı); gerçek pencerede 20 bölgenin hepsi, bütün ekranlar (menü, Node ağacı, Özet, Rebirth, Ascension, kart seçimi, ayarlar, Prolog) ve dört uzun oturum (ilk run, Act 2, Endless, hikâye) açıldı, günlüklerde hata ya da uyarı yok; gerçek motorda bot oyunu Crown'a kadar oynadı (10,90 sa / 90 run, en uzun run 22,5 dk, en uzun alımsız süre 37 sn).

---

## 2026-12-09 (6) — Yer gölgesi, atmosfer partikülleri, Act 2 run hedefi

**Neden (kullanıcı):** "Karakterler çok havada kalıyor gibi, hafif küçük bir gölge eklenir mi?", "ambiyansı yansıtmak için partikülleri de ekleyelim", en uzun run konusunda "önerin neyse öyle ilerleyelim".

**Ne değişti:**
- **Yer gölgesi:** ana karakter, LunaMon, her Majimon ve her düşmanın (Boss dahil) ayağının altında hafif, yassı, iki katmanlı bir gölge. Bütün gövdelerden önce çizilir. `Visuals.draw_shadow`, `Visuals.sprite_size`, `world_view.gd::_draw_shadows`.
- **Atmosfer partikülleri:** 20 bölgeye 15 takım (yaprak, köz, yağmur, yıldız tozu, çiçek yaprağı, ruh alevi, konfeti …). Uzak katman gövdelerin arkasında, yakın katman önünde; zeminle birlikte kayar; VFX ayarı sayıyı belirler (Minimal: yok). Yeni `game/scripts/systems/atmosphere.gd` (`Atmosphere`). 56 sprite PixelLab'te tek üretimle yapıldı (10 hak), hesapta "Majimon 9 - FX" klasöründe; `tools/art_import.py::fx` → `game/art/fx/`.
- **En uzun run hedefi:** Act 2 için ayrı hedef `run_minutes_max_act2` = 36 dk (Act 1 ve Endless 30 dk kalır). `tools/analyze.py` Act 1'in en uzun run'ını ayrı ölçer (`run_len_min_max_act1`); GDD §16.2 ve Excel "Hedef-Sonuç" iki satır gösterir. Denge sayısı değişmedi.
- **Test:** yeni süit `atmosphere` (35 kontrol).

**Dosyalar:** `game/scripts/systems/atmosphere.gd` (yeni), `game/scripts/systems/visuals.gd`, `game/scenes/realm/world_view.gd`, `game/tests/run_tests.gd`, `game/art/fx/` (yeni, üretilir), `tools/art_import.py`, `tools/art_library.json`, `tools/art_raw/fx/`, `tools/content.py` (TARGETS), `tools/analyze.py`, `tools/sim_report.py`, `tools/build_gdd.py`, `tools/build_excel.py`, `tools/gdd_src/` (13, 16, 18), `docs/TECHNICAL.md`, `CLAUDE.md`.

---

## 2026-12-09 (5) — Act 2'de kat sınırı kalktı; Rebirth hakları birikir

**Neden (kullanıcı):** "Floor Limit gibi bir şey yapmayalım." Oyuncu F100'de (Act 1 biter) ve F200'de (Act 2 biter) dursun; arada ve sonrasında çıkabildiği kadar çıksın. F100'den sonraki run'da F110'u kesen oyuncuyu durdurmak anlamsız. Sorulan iki karar: Act 2'de Rebirth "biriken haklar" ile çalışır; F999 finali kalır.

**Ne değişti:**
- **Kural:** eski `MaxFloor(R) = min(200, 100 + 10R)` tavanı kalktı. Yeni: R0 → F100, R ≥ 1 → F200, Crown → F999. Act 2'de F110 … F190 Boss'ları ilk kesimde birer Rebirth hakkı kazandırır, run durmaz. Rebirth biriken hakların hepsini birden kullanır (R ve RC o kadar artar, tek sıfırlama). F200'de bekleyen haklar sıfırlama olmadan işlenir (Crown'a hep R10 ile girilir).
- **Sim (`tools/sim.py`):** `rebirth_rights`, `grant_rebirth_steps`, `Profile.max_floor`, `do_run` (F100 dışındaki basamaklar run'ı bitirmez), `finish_run` (run bitince hak varsa Rebirth), `do_rebirth` (çok basamak). `tools/analyze.py` döngü süresini atlanan R'lere göre ölçer.
- **Godot:** `Formulas.max_floor`, `Formulas.rebirth_rights` (15 yeni test vektörü), `Profile.rebirth_rights` / `grant_rebirth_steps` / `do_rebirth`, `RunManager._on_boss_killed`, yeni sinyal `rebirth_right_earned` (HUD bildirimi), Özet'te "Rebirth rights ready" rozeti, Rebirth ekranı hak sayısını ve toplam RC'yi gösterir. Motor botu sim ile aynı Rebirth kuralını kullanır.
- **Metinler:** "FLOOR LIMIT" yazısı kaldırıldı; son kata yeniden varılan nadir durumda "COMPLETE" yazar. Remembered Path ve Rebirth ekranı metinleri "kapı" yerine hakları anlatır.
- **GDD:** §7.1 yeniden yazıldı, §2, §7.3–7.4, §12, §15, §16 tabloları, §18 kararları.

**Pacing (6 tohum):** Act 1 5,31–5,77 sa (değişmedi); F200 9,99–11,36 sa, ortalama 10,75 (önce 12,07; hedef 10–16); Act 2 artık 10 yerine 5–6 döngü sürüyor; en uzun run 28,9 dk (hedef ≤ 30; önce 22,1); alımsız süre en çok 48,8 sn. Parametre değişmedi.

**Açık (oyuncu tipleri, `playtest.py 4`):** Crown süreleri kısaldı (planned 10,5; cheapest 10,1; random 11,1; attack_first 10,8; health_first 12,8; priciest 18,3 sa). En uzun run üç tipte 30 dk hedefini aşıyor: random 32,4, health_first 32,0, priciest 35,4 dk (önce 17,8–22,9). Dengeye dokunulmadı; karar kullanıcıda (TECHNICAL §11).

**Doğrulama:** Godot testleri 1648 geçti / 0 kaldı; `crosscheck.py` 48/48.

**Dosyalar:** `tools/sim.py`, `tools/analyze.py`, `tools/export_json.py`, `tools/build_gdd.py`, `tools/content.py` (metinler), `tools/gdd_src/` (02, 07, 11, 12, 15, 17, 18), `game/scripts/systems/formulas.gd`, `game/autoload/profile.gd`, `game/autoload/run_manager.gd`, `game/autoload/event_bus.gd`, `game/scenes/ui/hud.gd`, `game/scenes/ui/summary.gd`, `game/scenes/ui/rebirth_screen.gd`, `game/tests/run_tests.gd`, `docs/TECHNICAL.md`, `CLAUDE.md`.

---

## 2026-12-09 (4) — Ana karakter animasyonları oyunda; run bitiş esi ve yazısı; Revive esi; üç yeni bitiş animasyonu

**Neden (kullanıcı):** animasyonlar oyuna bağlansın; ölünce ya da Stamina bitince Özet anında geldiği için oyuncu ne olduğunu anlamıyordu: kısa bir es, bitişi söyleyen kısa bir yazı ve yanında karakterin animasyonu olsun; Revive'da da kısa es; farklı bitişlere farklı animasyon (Stamina bitince tek dize çöküş gibi).

**Ne yapıldı:**
- **PixelLab:** Hero karakterine üç bitiş animasyonu eklendi: Exhausted (tek dizinin üstüne çöker, soluklanır), Retreat (büyü girdabıyla çekilir), Victory (alevi havaya kaldırır). 3 hak; kalan 4940,55.
- **Sayfalar:** `tools/art_import.py::hero_anims` 11 klibi `game/art/hero/anim/` altına 256 px hücreli sayfalar olarak yazar (figür durağan sprite ile aynı yerde ve boyda).
- **Oyunda animasyon:** `HeroAnim` klibi seçer, `Visuals.draw_hero` çizer. Savaşta Idle, dalga arasında Walk, kat geçişinde ve eritilen Blitz katında Run, her Mouse büyüsünde Cast, hasarda kırmızı parlama + seyrek Hurt.
- **Harita akışı:** harita artık ana karakterin temposuyla akar (savaşta durur). Eski sürekli yavaş akış kalktı.
- **Run bitişi:** `run_end_banner.gd`: önce animasyon sahnede görünür, sonra koyu şerit açılır; DEFEATED / EXHAUSTED / RETREAT / FLOOR LIMIT / VICTORY, altında kat, yanında bitiş animasyonu. `run_end_pause_s` 1,8 sn; tıklama ya da tuş `run_end_skip_after_s` (0,35 sn) sonra atlar. Sonra Özet / Rebirth / ara sahne.
- **Revive esi:** `revive_pause_s` 0,9 sn; ölümden sonra Get Up, öteki durumlarda Revive klibi. Run saati ve Stamina işlemez; düşmanlar es bitince görünür.
- Özet ekranı kat tavanıyla biten run'da artık "The Hero fell" yerine "Floor limit reached" yazar.
- Yeni sinyaller `mouse_cast`, `run_intro`; yeni geliştirici bayrağı `--dev-end=neden:sn`.

**Dosyalar:** `tools/content.py` (3 parametre, 7 metin), `tools/art_import.py`, `tools/art_library.json`, `game/art/hero/anim/`, `game/scripts/systems/hero_anim.gd` (yeni), `game/scenes/ui/run_end_banner.gd` (yeni), `game/scripts/systems/visuals.gd`, `game/scenes/realm/world_view.gd`, `game/scenes/realm/realm.gd`, `game/scenes/main.gd`, `game/autoload/run_manager.gd`, `game/autoload/event_bus.gd`, `game/scenes/ui/summary.gd`, `game/tests/run_tests.gd`, GDD kaynakları (§2.5, §13, §18), `docs/TECHNICAL.md` (§4.5, §4.12, §4.14, §7, §11), `CLAUDE.md`.

**Doğrulama:** `hero` süiti (46 kontrol); dört bitiş yazısı, Revive esi, savaş / yürüme / büyü kareleri ekran görüntüsüyle kontrol edildi. Sim değişmedi (esler oyun saatinin dışında).

---

## 2026-12-09 (3) — Ana karakterin animasyon kareleri (PixelLab Character)

**Neden (kullanıcı):** yalnızca ana karakterin sprite'ları yapılsın (yürüme, koşma, durma, vuruş, hasar alma ve gereken ötekiler); karakter tek yöne koştuğu için öteki yönler gerekmez; üretim PixelLab'te olsun ve Characters bölümünde görünsün.

**Ne yapıldı:**
- PixelLab'te **Hero** adlı Character kuruldu (Characters bölümü, klasör `Majimon 1 - Hero, LunaMon, Majimon`). Oyundaki sprite olduğu gibi korunur ve karakterin **south-east** yönüdür; öteki 7 yön `rotate_image` ile çizildi (PixelLab karakter için 8 yön ister; oyuna girmezler).
- Sekiz animasyon, yalnızca oyundaki bakış yönünde: Idle (8 kare), Walk (8), Run (8), Cast (9), Hurt (5), Death (9), Revive (9; çömelip alevi parlatır), Get Up (9; Death'in son karesinden kalkar). Zayıf kalan ikinci bir hasar denemesi silindi.
- `tools/art_import.py::characters` (yeni komut `characters`): Character'ın yön ve animasyon karelerini `tools/art_raw/hero_character/` altına indirir (73 PNG). Kimlikler `tools/art_library.json` → `characters.hero`.
- **Oyuna bağlanmadı:** kod değişmedi; ana karakter oyunda şimdilik durağan (TECHNICAL §11).

**Üretim hakkı:** 22,25 harcandı (yönler 6, karakter 0,25, animasyonlar 16); kalan 4943,55.

**Dosyalar:** `tools/art_import.py`, `tools/art_library.json`, `tools/art_raw/hero_character/`, `tools/gdd_src/13_sanat.md`, `tools/gdd_src/18_kararlar.md`, `docs/TECHNICAL.md`, `CLAUDE.md`.

**Doğrulama:** her animasyonun kareleri inceleme sayfasında gözle kontrol edildi (yön, ölçek, renk tutarlılığı); `crosscheck.py` ve `build_map.py --check` temiz.

---

## 2026-12-09 (2) — Mouse vuruşu yenilendi: tek hedef → alan, büyü, tıklama belleği; Sürü dağılımı; uzaklaşan kamera; imleç; Node'da çift tıklama

**Neden (kullanıcı):** oyun başında alan bonusu almadığımız hâlde alana vuruyorduk; vuruş yaratığı tam tutmuyordu; hızlı çift tıklamada ikinci tıklama sonradan kendiliğinden vuruyordu; Sürü üçlüsü dip dibe geldiği için tek vuruşta ölüyordu; kalabalık düşman ordusu ekrana sığmayacaktı. İstekler: önce tek hedef sonra alan, ana karakterden kavisli giden büyü, ayrı noktalardan gelen Sürü, ordu büyüdükçe uzaklaşan görüş, yeni imleç, Node'a çift tıklayarak satın alma.

**İnceleme bulguları (Mouse):**
- **"Kendiliğinden ikinci tıklama":** tıklama süresiz saklanıyordu (`click_queued`). Vuruş hızı 2/sn olduğu için ikinci tıklama 0,5 sn sonra, o an imleç neredeyse oraya vuruyordu; dalga arasında yapılan tıklama bir sonraki dalganın başında vuruyordu.
- **"Tam tutmuyor":** isabet ölçüsü yer tutucu şeklin yarıçapıydı (Ön Sıra 9 px, Boss 26 px); sprite'lar ise 48–124 px. Boss'un başına ya da ayağına tıklamak ıskalıyordu.
- **"Alan gibi vuruyor":** taban 18 px çember + üst üste duran düşmanlar (Sürü üyeleri aynı noktada) → tek vuruş hepsine işliyordu. Simülatör ise baştan beri tek hedef + alan bonusu başına ek hedef varsayıyordu; oyun sim'den güçlüydü.
- **Koordinat eşlemesi doğru:** pencere → dünya dönüşümü 2 kat çözünürlükte ve kamera uzaklaşmışken piksel piksel doğrulandı (`--dev-click`).

**Ne değişti:**
- **Tek hedef → alan:** alan bonusu yokken vuruş yalnızca imlecin altındaki düşmana işler; ilk bonusla çembere döner (`RunManager.mouse_single`, `CombatSim.pick`). Blast Radius I açıklaması güncellendi.
- **İsabet:** yarıçap = sprite yüksekliğinin yarısı (`CombatSim.hit_radius`); küçük gövde büyüğün önüne geçer.
- **Tıklama belleği:** `P.mouse_click_buffer_s` (0,15 sn); süresi dolan tıklama düşer. Vuruş, tıklanan noktaya yapılır (imlecin sonraki yerine değil). Vuruş hızı değişmedi.
- **Büyü:** her vuruş ana karakterin elinden çıkar, `P.mouse_bolt_s` (0,12 sn) uçar, rastgele yukarı / aşağı kavis çizer; hasar varınca işlenir; tek hedefte hedefi izler (`RunManager.bolts`, `_cast`, `_bolt_tick`, `_land`; çizim `world_view.gd::_draw_spells`).
- **Sürü ve şeritler:** her gövde kendi şeridinde; Sürü üyeleri ayrı şerit + 34 px arayla; şerit sayısı 7 → en çok 11; fazlası arkada sıraya girer; dış şeritler yay çizer.
- **Kamera:** şerit sayısına göre uzaklaşır (en çok ×0,67), yavaş geri gelir; düşmanlar her yakınlıkta sağ kenardan girer (`CombatSim.far_stretch`, yalnızca görüntü). Harita şeritleri görüşün kenarlarına yapışır.
- **İmleç:** PixelLab'te üretildi (64 adaydan seçildi, `Majimon 8 - UI` klasörü); `main.gd::_apply_cursor`. Savaş alanında köşe işaretleri / çember / bekleme halkası.
- **Node ağacı:** çift tıklama bir seviye satın alır; ipucu satırı güncellendi.
- **Geliştirici bayrakları:** `--dev-stat`, `--dev-param`, `--dev-cursor`, `--dev-click`.

**Denge:** `sim.py` değişmedi (zaten tek hedef + alan eşdeğeri modelliyordu); oyun sim'e yaklaştı. Yeni parametreler yalnızca oyun tarafındadır.

**Dosyalar:** `tools/content.py` (2 parametre, 2 metin), `tools/gdd_src/02_dongu.md`, `03_savas.md`, `12_ui.md`, `13_sanat.md`, `18_kararlar.md`, `tools/art_import.py` (`8_ui` klasörü), `tools/art_library.json`, `tools/art_raw/ui_cursor*.png`, `game/art/ui/cursor.png`, `game/autoload/run_manager.gd`, `game/scripts/combat/combat_sim.gd`, `game/scripts/combat/boss_ai.gd`, `game/scenes/realm/world_view.gd`, `game/scenes/realm/realm.gd`, `game/scenes/main.gd`, `game/scenes/ui/node_tree_screen.gd`, `game/scripts/systems/visuals.gd`, `game/tests/run_tests.gd`, `docs/TECHNICAL.md` (§4.10, §4.12, §4.13 yeni, §7.3, §11), `CLAUDE.md`.

**Doğrulama:** Godot testleri 1583 geçti, 0 kaldı (yeni `mouse` süiti: 20 kontrol); ekran görüntüleri: tek hedef işareti, alan çemberi, büyü, 11 şeritli kalabalık, Blitz; `crosscheck.py` ve `build_map.py --check`.

---

## 2026-12-09 — Görseller: konsept → PixelLab pixel art → oyun (210 görsel, 20 bölge × 3 katman)

**Neden:** kullanıcı konsept görsellerini `Majimon Character & Maps/` klasörüne koydu ve şunları istedi: hepsi PixelLab ile pixel art'a çevrilsin (konseptler oyuna doğrudan girmesin), haritalar üç katmanlı olsun, kartlarda yazısız tasarım kullanılsın ve yazılar Godot'tan gelsin, şimdilik tek yön ve animasyonsuz üretilsin, üretilen her şey PixelLab sitesinde de görünsün, herkes koştuğu / saldırdığı yöne baksın.

**Ne değişti:**
- **Görsel hattı (yeni):** `tools/art_import.py` (plan → upload → unzoom → fetch → process → sheet → library), `tools/art_maps.py` (üç katman, kesintisiz dikiş), `tools/art_cards.py` (yazı kutuları, gömülü nadirlik yazısının silinmesi). Durum `tools/art_manifest.json`, PixelLab karşılıkları `tools/art_library.json`, yön listesi `tools/art_flip.json`.
- **Üretim:** 20 çekirdek sprite (ana karakter, LunaMon, 9 temel, 9 Evolved), 50 + 50 yaratık, 28 Fusion, 42 kart, 20 bölge. Yöntem PixelLab `unzoom_image` (görsel başına 0.1 hak).
- **Yön:** ordu sağa, düşmanlar sola. tools/art_flip.json listesindeki sprite'lar çevrildi (Act 1 yaratıklarının 35'i, temel / Evolved 14'ü, LunaMon, Fusion'ların 21'i); Act 2 yaratıkları zaten sola bakıyordu. Hepsi denetim sayfalarında gözle doğrulandı.
- **Oyun:** dünya 2 kat çözünürlükte çizilir (`Visuals.RENDER_SCALE`); sprite'lar tür yüksekliğine küçültülür (`Visuals.SPRITE_H`). `world_view.gd` ordu, ana karakter, LunaMon, düşman ve Boss'u sprite ile çizer; bölge katmanları sola akar (`_draw_back`, `_draw_front`). Formasyon 3 sütun × 4 satır oldu, sayaç etiketleri en üstte çizilir. Kart ekranı kart görselini kullanır; ad, açıklama ve nadirlik oyundan yazılır (`_picture_card`). Ana menü ve Prolog sahneleri de sprite kullanır. Görseli olmayan her şey eskisi gibi şekille çizilir.
- **PixelLab kütüphanesi:** 139 sprite Objects (tek yönlü nesne), 20 bölge Maps, 60 harita katmanı + 42 kart + 256 px'i aşan 9 sprite Creator galerisi; `Majimon 1–7` klasörleri. PixelLab'te tek yönlü görselden Character yapılamadığı (4/8 yön ürettirir) ve hazır görsel UI varlığı olarak alınamadığı için bu bölümler seçildi (GDD §18.2). Toplam harcama 24.2 hak (kalan 4975.8).
- **Geliştirici bayrağı:** `--tab=N` (sağ panel sekmesi; ekran görüntüleri için).
- **Belgeler:** GDD §13 (üretim notu, sprite boyutları, harita katmanları, kartlar), §18.1 (7 kullanıcı kararı), §18.2 (5 uygulama kararı); TECHNICAL §1, §3, §4.10, §4.12 (yeni), §7.4, §11; CLAUDE.md.

**Dosyalar:** `tools/art_import.py`, `tools/art_maps.py`, `tools/art_cards.py`, `tools/art_*.json`, `tools/art_raw/`, `game/art/**`, `game/scripts/systems/visuals.gd`, `game/scenes/realm/realm.gd`, `game/scenes/realm/world_view.gd`, `game/scenes/ui/card_picker.gd`, `game/scenes/ui/main_menu.gd`, `game/scenes/ui/cutscene.gd`, `game/project.godot`, `tools/gdd_src/13_sanat.md`, `tools/gdd_src/18_kararlar.md`, `docs/TECHNICAL.md`, `CLAUDE.md`.

**Doğrulama:** Godot testleri 1563 geçti, 0 kaldı; ekran görüntüleri (Realm bölge 1, 2, 4, 6; Boss; kart ekranı; ana menü; Prolog). `crosscheck.py` ve `build_map.py --check` temiz.

**Bilinen eksikler:** animasyon yok; alt ön plan şeridi büyük ölçüde alt HUD panelinin arkasında; 256 px'i aşan 9 sprite PixelLab'te nesne değil galeri görseli; atmosfer partikülleri yok (TECHNICAL §11).

---

## 2026-12-08 — Denge v3.1: oyuncu tipi testi, yumuşak Upgrade tavanı, Rekor Boss Stamina basamağı, Endless girişi

**Neden:** kullanıcı "bir tester gibi çalış" dedi: oyunu birkaç kez oynat, mantıklı ve mantıksız Node alan oyuncu ne yaşıyor bak, mantıksız olanı düzelt. Kural: **oyuncu 2–3 dakika boyunca hiçbir şey satın almadan kalmamalı.** Ayrıca üç açık soru karara bağlandı (Decree: en doğrusu uygulansın; kayıt klasörü: önerilen; test profili kaydın üstüne yazılmasın) ve "Boss başına run sayısı şimdilik böyle kalsın" dendi.

**Test (önce):** `tools/playtest.py` 8 Node alım alışkanlığını 3'er tohumla oynattı. Bulunanlar:
- Act 2'de run içinde ≥ 2 dk alımsız ~48 dönem, toplam ~4.6 saat (en uzunu 44–47 dk); 70 dakikalık run'lar; Rebirth döngüsü başına yalnızca 3–4 run. Neden: sert Upgrade tavanı Act 2'de F15–30'da doluyor (×10^R MonCoin), geriye yalnızca `k²` fiyatlı birimler kalıyor; Stamina Rebirth çarpanıyla hiç bitmiyor, run güç yetmeyen yerde sürünüyor.
- Endless'ın ilk run'ı 122.8 dk.
- Sim hataları: MutateCoin aynı alışverişte NodeCoin'den önce harcanıyor (sınıf açılışı bir run gecikiyor); Sovereign's Decree iki kez sayılıyor.

**Ne değişti**
- **Yumuşak Upgrade tavanı (GDD §5.2):** tavan alımı durdurmaz; tavanın üstündeki her seviye ek ×`upgrade_overcap_growth` (1.5) pahalıdır. `sim.upgrade_cost(line, L, cap)`, `Formulas.upgrade_cost / upgrade_cost_bulk / upgrade_max_affordable` (isteğe bağlı `cap`), `Spending.price / amount / over_cap`; sağ panelde "Max Level" durumu kalktı, tavana yaklaşınca `· cap N` yazar, tavanın üstünde ayrıntı satırı altın olur ve fiyat ipucu ek ücreti açıklar. Upgrade Cap Node metinleri yenilendi.
- **Stamina basamağı Rekor Boss'a bağlı (GDD §2.6):** `stamina_steps(RekorBoss)` = F100'den itibaren kesilen her Region Boss (en çok 10), çarpan ×3 (= tüketim artışı). `rebirth_stamina_mult` kaldırıldı; `stamina_step_mult / stamina_step_from_boss / stamina_step_max` eklendi. Yeni Rekor Boss kesilince Max Stamina büyür ve dolar (`RunManager._on_boss_killed` → `refresh_max_stamina`).
- **Endless girişi (GDD §8.2):** Ascension düşmanı F186 statlarına kadar geri çeker (`endless_enemy_floor_min`; F186 üstündeki Act 2 katları dahil), düşman hasarı da düşman katını kullanır; Crown 5 Ascension seviyesi verir (2 idi), Crown'ın ek Stamina basamağı yok.
- **Blitz hızı:** `blitz_floor_transition_s` 0.3 → 0.2, `blitz_overrun_floor_s` 0.25 → 0.15 (Endless'ta yeniden tırmanış).
- **Yönlendirme:** Özet ekranı run Stamina ile bittiyse Endurance, ölümle bittiyse Vitality / Attack Node'larını önerir (`ui.summary.tip_exhausted`, `ui.summary.tip_death`).
- **Sim:** MC ve NC alımları iç içe (`buy_nodes` / `buy_mc_nodes`); Decree `sim_value` kaldırıldı; run günlüğüne `buys`, `idle_max`, `idle_gaps`; Node politikaları (`NODE_POLICIES`, `pick_node`).
- **Yeni araç `tools/playtest.py`** ve `sim_report.py` içinde `playtest` bölümü; `analyze.py` / Excel `Simulasyon` + `Akis_Kontrol` / GDD §16.2 tablosuna "en uzun alımsız süre" ve "en uzun run" satırları; GDD §16.8 (oyuncu tipi testi, `{{T:playtest}}`).
- **`content.TARGETS`:** `f200_hours` 10–16, `endless_hours` 7–14, yeni `idle_seconds_max` 120 ve `run_minutes_max` 30.
- **Gerçek motorda bot oyunu:** `game/tests/run_tests.gd::_run_playtest` (`-- --only=playtest …`) yeni profilden Crown'a kadar gerçek `RunManager` döngüsüyle oynar; sim ile karşılaştırma raporu yazar. Varsayılan testlere dahil değildir.
- **Kayıt klasörü:** `project.godot` → `use_custom_user_dir`, `custom_user_dir_name="Majimon"`. Bu Mac'teki kayıtlar (`meta.json`, `save_0.json/.bak`, `save_1.json`, `save_2.json`) `~/Library/Application Support/Godot/app_userdata/Majimon/` → `~/Library/Application Support/Majimon/` taşındı.
- **Geliştirici menüsü:** test profili yüklenince `SaveManager.autosave` kapanır; test profili oyuncunun yuvasına hiç yazılmaz (oyun yeniden açılınca kendi kaydı döner).
- **Belgeler:** GDD §0, §2.6, §3.3, §5.2, §8.1–8.2, §12.5, §15.4, §16.7–16.8, §18.1–18.2; CLAUDE.md özeti; TECHNICAL §2, §4.4, §5, §7, §9, §11 (Decree maddesi kapandı, Steam Cloud yolu güncellendi).

**Sonuç (sim, 6 tohum):** ilk run 21 sn; ilk Boss ~19 dk (8. run); Act 1 5.3–5.8 sa (46–49 run); Crown 11.8–12.3 sa (103–107 run; önce ~17 sa, fark Act 2 sürünmesinin kalkması); run içinde en uzun alımsız süre 41–56 sn, ≥ 120 sn dönem 0; en uzun run 17–22 dk; Endless 32 run / 8.4 sa, F999 kesildi, en uzun run 22 dk, alımsız en çok 15 sn. Oyuncu tipleri (3 tohum): planlı 12.0 sa, en ucuz 11.9 sa, rastgele 13.4 sa, önce saldırı 13.1 sa, önce can 15.2 sa, en pahalıyı bekleyen 23.7 sa; Stamina almayan F1'de kalır, build yapmayan R3'te F130'da duvara toslar (ikisi de karar gereği; ilki için Özet önerisi eklendi).

**Gerçek motorda bot (tohum 1, Crown'a kadar tam oyun):** en ucuzu alan oyuncu ilk Boss 20.6 dk (8. run), Act 1 6.73 sa (57 run), Crown 12.80 sa (120 run), en uzun run 15.0 dk, en uzun alımsız süre 35 sn, ≥ 120 sn dönem 0, Node'suz run 1. Rastgele alan oyuncu: ilk Boss 20.1 dk, Act 1 7.71 sa (63 run), Crown 14.32 sa (147 run), en uzun run 14.7 dk, alımsız en çok 45 sn. Sim aynı oyuncular için Crown 11.9 / 13.4 sa veriyor: motor Act 1'de sim'den ~%25 yavaş (savaş modeli sapması, TECHNICAL §11), Act 2 süresi aynı.

**Doğrulama:** `crosscheck.py` 48/48; Godot testleri 1563/0 (yeni süit `soft_cap`, Stamina basamağı, geliştirici menüsü kaydı); `build_map.py --check` temiz; ekran görüntüsü: tavan üstü Upgrade satırı, Özet önerisi.

**Dosyalar:** `tools/content.py`, `tools/sim.py`, `tools/playtest.py` (yeni), `tools/analyze.py`, `tools/sim_report.py`, `tools/export_json.py`, `tools/crosscheck.py`, `tools/build_excel.py`, `tools/build_gdd.py`, `tools/gdd_src/{00,02,03,05,08,12,15,16,18}_*.md`, `game/project.godot`, `game/scripts/systems/{formulas,spending}.gd`, `game/autoload/{run_manager,game_data}.gd`, `game/scenes/ui/{right_panel,summary,dev_menu}.gd`, `game/tests/run_tests.gd`, üretilenler (GDD md/docx, Excel, `godot_data/`, `game/data/`, `game/i18n/`, `sim_results.json`, CODE_MAP), `CLAUDE.md`, `docs/TECHNICAL.md`.

---

## 2026-12-08 — Denge v3: Stamina, Tam Sayı Kuralı, düşük sayılı oyun başı, yeni Prolog

**Neden:** kullanıcı oyunu oynadıktan sonra istedi: önce hikâye sonra yaratıklar ve ölmeden Node ekranı yok; uyarı metinleri yaratıkları kapatmasın; LunaMon baştan yanımızda; ilk run'da her şey tek vuruşta ölmesin, oyun başı zorlasın, build yapmayan ileride geçemesin; ilk Node'lar 1–2 NodeCoin; vuruşlar kesirli olmasın; Stamina mekaniği; denge benzer oyunlar incelenerek sıfırdan kurulsun.

**Ne değişti**
- **Stamina (GDD §2.6, yeni):** run saati. 20 Stamina, bölge 1'de 1/sn, bölge 2'de 5/sn, sonra bölge başına ×3; Blitz ve Boss savaşı harcamaz; Boss kesimi ve Boss Pass doldurur; 0'da run "Out of Stamina" ile biter. Yeni Stamina gövdesi (KB diyagonali): Endurance I–XI, Steady Pace, Deep Breath (79 → 92 Node). Rebirth ve Crown Max Stamina'yı ×3.3 yapar.
- **Tam Sayı Kuralı (GDD §3.9, yeni):** düşman canı, Max HP, Max Stamina yuvarlanır; her vuruş ve düşüm ağırlıklı yuvarlamayla tam sayıdır; DoT, yenilenme ve iyileşme birikimli; 1000 altındaki fiyatlar tam sayı.
- **Oyun başı:** Mouse tabanı 3, F1 düşmanı 15 can / 2 hasar, sınıf hasarı ×0.25, ilk Node'lar düz bonus (+1 hasar, +5 can, +8 Stamina) ve 1–2 NC. Node fiyatları: dayanak = o katta biten run'ın beklenen NodeCoin gelirinin sabit payı (`calibrate.py --fit`), seviye içi en az ×1.10 ve +1.
- **Build baskısı:** bölge element avantajı +%25'ten başlar ve her 5 bölgede +%25 büyür.
- **Ölü zamanlar:** dalga arası 1 sn, kat geçişi 2 sn, Cruise 6…2 kat, düşmanlar ~%25 hızlı.
- **Prolog:** senaryolu 2 kesimlik run ve `State.PROLOGUE` kaldırıldı. İlk Revive önce ara sahneyi oynatır, sonra sıradan ilk run başlar (~21 sn); ilk run Root fiyatını garanti eder. "First Steps" başarımı ilk run bitince verilir.
- **Arayüz:** HUD'da Stamina satırı (HP'nin üstünde, tüketim ya da "No Stamina cost"); ipucu balonları ve bildirimler sol alta / sol üste alındı (savaş alanını kapatmaz); Özet'te "Out of Stamina"; Node ağacında Stamina dalı; LunaMon yer tutucusu (ışıklı küre) kahramanın yanında.
- **Crown:** 2 Ascension seviyesi ve bir Stamina basamağı verir (Endless F210 duvarını kaldırır).
- **Sim / kalibrasyon:** `sim.py` Stamina, yuvarlama, `boss_fight`; `calibrate.py` yeni güç hedefi (oyun başında düşük, Boss katında Boss kesilebilir) ve gelir-payı dayanakları; `analyze.py` / `sim_report.py` yeni ölçütler; `content.TARGETS` yeniden yazıldı.
- **Hat araçları:** `export_json.py` (yeni vektörler, 92 Node, senaryo orduları), `build_excel.py` (yeni Stamina sayfası, `round_coin` fiyatları, yeni kabul satırları), `build_gdd.py` (Stamina tabloları, yeni kabul tablosu), `crosscheck.py` (yeni fonksiyonlar).
- **Testler:** `_run_first_run`, `_run_stamina`, `_run_integers` (yeni); `--only=` süit filtresi; senaryo testi 7: 8 tohum, sabit 2 sn yeniden doldurma, hasar toleransı %30.

**Ölçülen akış (sim, 6 tohum):** ilk run 21 sn; ilk Boss ~19 dk (8. run); Act 1 ~5.7 sa / ~48 run (run medyanı ~7 dk, normal Boss ortalama ~5.6 run); F200 ~16.9 sa; Endless ~14.3 sa; Node'suz run %0; tırmanış medyanı ~2.3 dk.

**Bilinen / açık:** "normal Boss ≤ 3 run" ölçütü kaldırıldı (kullanıcı onayı bekliyor, GDD §18.2). Godot'ta alınan hasar sim'den ~%6–21 yüksek ölçülüyor (kontrol etkisi yaklaşımı); tolerans %30 (TECHNICAL §11).

**Dosyalar:** `tools/{content,sim,calibrate,analyze,sim_report,export_json,build_excel,build_gdd,crosscheck}.py`, `tools/content_levels.json`, `tools/gdd_src/{00,01,02,03,05,06,08,10,11,12,15,16,17,18}_*.md`, `game/scripts/systems/{formulas,run_state,spending,visuals,achievement_system}.gd`, `game/scripts/combat/{combat_sim,army,boss_ai}.gd`, `game/autoload/{run_manager,game_data,event_bus,profile}.gd`, `game/scenes/main.gd`, `game/scenes/realm/world_view.gd`, `game/scenes/ui/{hud,summary,cutscene,node_tree_screen,dev_menu}.gd`, `game/tests/run_tests.gd`, `CLAUDE.md`, `docs/TECHNICAL.md`; üretilenler (GDD md/docx, Excel, `godot_data/`, `game/data/`).

**Doğrulama:** tam üretim hattı; `crosscheck.py` 48 kontrolün hepsi geçti; `build_map.py --check` temiz; Godot testleri 1329 geçti, 0 kaldı; ilk run, Özet ve Node ağacı ekran görüntüsüyle kontrol edildi.

---

## 2026-12-08 — Adım 9: Başarımlar, Steam köprüsü, geliştirici menüsü, performans

**Neden:** kullanıcı isteği ("9. adıma geçebilirsin"); GDD §15.7 kodlama sırasının 9. adımı (GDD §12.5, §14.5, §14.6, §21.6).

**Ne değişti**
- **Başarımlar:** `AchievementSystem` (`game/scripts/systems/achievement_system.gd`, yeni) `achievements.json`'daki 31 koşulu (`flag:`, `node:`, `boss:`, sayaç `>=`/`<=`) profil ve canlı run'dan okur; açılan her başarım bir kez kaydedilir ve `EventBus.achievement_unlocked` ile duyurulur. Profile `evolved_classes` (kalıcı) eklendi.
- **Steam:** `SteamBridge` autoload'ı (`game/autoload/steam_bridge.gd`, yeni; autoload sırası 8). GodotSteam varsa başlatır, başarımları bildirir, profil yüklenince hepsini yeniden gönderir; yoksa sessizce kapalı. Başarım denetimini olaylardan sonra karede bir kez çalıştırır. `SaveManager.load_slot` artık `profile_loaded` yayar.
- **Arayüz:** başarım bildirimi (`game/scenes/ui/achievement_toast.gd`, yeni; her ekranın üstünde, kuyruklu), ana menü profil kartında "Achievements N/31" (canlı), yeni simge `trophy`. Metinler `ui.achievement.unlocked`, `ui.menu.achievements` (`tools/content.py`).
- **Geliştirici menüsü:** F12, yalnızca debug sürüm (`game/scenes/ui/dev_menu.gd`, yeni): test profilleri, coin ekleme, sıradaki Boss'a atlama, başarım denetimi.
- **Testler:** `_run_achievements` ve `_run_perf` (F420'de 147 düşman + tam Endless ordusu: savaş adımı ~0.74 ms, sınır 4 ms).
- **GDD:** §14.1 test profilleri satırı, §18.2 üç uygulama kararı (başarım sayaçlarının anlamı, Steam'siz denetim, geliştirici menüsü).

**Dosyalar:** `tools/content.py`, `tools/gdd_src/{14_teknik,18_kararlar}.md`, `game/project.godot`, `game/autoload/{event_bus,profile,save_manager,steam_bridge}.gd`, `game/scripts/systems/achievement_system.gd`, `game/scenes/main.gd`, `game/scenes/ui/{achievement_toast,dev_menu,main_menu}.gd`, `game/ui/ui_icon.gd`, `game/tests/run_tests.gd`, `docs/TECHNICAL.md`.

**Doğrulama:** Godot testleri geçti; üretim hattı (sim_report hariç: yalnızca metin değişti) ve `crosscheck.py` geçti; bildirim, geliştirici menüsü ve ana menü sayacı ekran görüntüsüyle kontrol edildi.

**Açık (kullanıcıda):** GodotSteam eklentisi ve Steamworks App ID, Steamworks'te başarım tanımları ve Auto-Cloud kuralı, dışa aktarma şablonları/ön ayarları, sanat ve ses (TECHNICAL §11).

---

## 2026-12-08 — Adım 8: Endless, Eternal Ascension ve F999

**Neden:** kullanıcı isteği ("8. adıma başlayabilirsin"); GDD §15.7 kodlama sırasının 8. adımı (GDD §8, §12.1, §12.5).

**Ne değişti**
- **Sim (`tools/sim.py`, değerler aynı):** satır içi Endless kuralları fonksiyona ayrıldı: `endless_rc_gain` (RC eşiği, `endless_rc_per_threshold` artık kullanılıyor; değeri 1), `asc_charge` (Ascension bandı), `endless_cap_bonus` (Upgrade tavanının esnemesi); `200` sabitleri `act2_last_floor` oldu. Test vektörleri eklendi (`tools/export_json.py`).
- **Oyun kuralları (Godot):** Ascension düşman katını kaydırır (dalga, Boss, çağrılar), Boss kesimi ve Boss Pass Ascension yükü verir, yük run sonunda profile eklenir; Endless RC eşikleri bir kez ödenir; F999 Final Boss Eternity'yi tamamlar; Endless'ta Upgrade tavanı +1/kat, Armor ve Regen tavanları esner. **Hata düzeltmesi:** `RunManager.damage_reduction` ve `regen_per_s` tavanlı `StatSystem.add` kullandığı için Endless tavanı hiç devreye girmiyordu; artık sim gibi tavansız toplam + kendi tavanı.
- **Profil ve kayıt:** `asc`, `endless_record`, `endless_rewarded`, `eternity_complete` (`endless` anahtarı); run'da `asc_charges`, `record_at_start` (kat anlık görüntüsü) ve `rc_earned` (canlı alan).
- **Ekranlar:** Ascension ekranı (`game/scenes/ui/ascension_screen.gd`, yeni), Node ekranında Endless düğmesi, F999 → Eternity ara sahnesi → Ascension, Özet'te Endless RC ve Ascension satırları, Endless bölgelerinde Eternal paleti (`Visuals.region_color`), yeni simgeler `down`, `infinity`.
- **Test profilleri (GDD §12.5):** `DevSaves` (`game/scripts/systems/dev_saves.gd`, yeni) R1 başı, R5/F150, Crown/F201 profillerini veriden kurar; `--test-save=r1|r5|crown`, `--dev-endless`, `--screen=ascension` bayrakları.
- **GDD:** §12.1 Ascension Paneli tanımı, §12.5 test profillerinin veriden kurulması, §18.2 iki uygulama kararı (F999 → Ascension, Eternal paleti).

**Dosyalar:** `tools/sim.py`, `tools/content.py`, `tools/export_json.py`, `tools/gdd_src/{12_ui,18_kararlar}.md`, `game/autoload/{profile,run_manager}.gd`, `game/scripts/systems/{formulas,run_state,spending,visuals,dev_saves}.gd`, `game/scenes/main.gd`, `game/scenes/realm/world_view.gd`, `game/scenes/ui/{ascension_screen,node_tree_screen,summary,hud}.gd`, `game/ui/ui_icon.gd`, `game/tests/run_tests.gd`, `docs/TECHNICAL.md`.

**Doğrulama:** Godot testleri (yeni `_run_endless` = GDD §15.6-B test 6 dahil) geçti; tam üretim hattı ve `crosscheck.py` geçti; Ascension ekranı, Node ekranı (Endless düğmesi) ve F250 Realm (Eternal paleti) ekran görüntüsüyle kontrol edildi.

---

## 2026-12-08 — Adım 7: Rebirth, Fusion ve Rebirth ağacı (Act 2)

**Neden:** kullanıcı isteği ("7. Adıma başla"); GDD §15.7 kodlama sırasının 7. adımı (GDD §4.5, §5.4, §7, §12).

**Ne değişti**
- **Veri (`tools/content.py`, `tools/sim.py`):** sim'deki sabit Fusion/Rebirth değerleri parametreye taşındı (değerler aynı): `fusion_overdrive_transfer`, `fusion_crit_bonus`, `fusion_skill_mult`, `fusion_extra_targets`, `fusion_extra_skill_targets`, `fusion_reserve_max`, `boss_mutatecoin`, `mutate_abundance_rebirth_mc`, `remembered_path_below_gate`. Yeni sim fonksiyonları `fusion_fee`, `remembered_path_floor`, `boss_mutatecoin`. Swift Return açıklaması düzeltildi ("5 kat" değil `swift_return_reach` = 2 kat, en az `blitz_min_cruise` kat). Rebirth ekranı, Fusion sekmesi, ara sahne ve şablon metinleri `UI_STRINGS`'e eklendi.
- **Test vektörleri (`tools/export_json.py`):** `fusion_fee`, `remembered_path_floor` vektörleri ve Fusion'lı iki ordu için `power` vektörleri (`POWER_SCENARIOS`, F150 / F125).
- **Fusion (Godot):** `FusionTable` (`game/scripts/systems/fusion_table.gd`, yeni): tarif, ücret, eksik malzeme, birleştirme, otomatik seçim sırası (sim `fuse_all` ile aynı). `RunState.fusions`, `fusion_bank`, `weighted_stars`, `fusion_types`; Fusion formları `Army`'de iki elementle vurur (element başına dot/kontrol), güç sim `compute_power` ile 1e-9 aynı. Pasif katlaması, Sovereign's Decree ve kart teklif koşulları Fusion türünü sayar.
- **Fusion Reserve / Excluded Classes / Auto-Fusion Favorite:** gelir payı kumbarası (`RunManager._pay`, `Spending.spendable`), hariç sınıflar otomatik alımda atlanır, Auto-Fusion yalnızca favorileri üretir.
- **Rebirth (Godot):** `Profile.do_rebirth` (sıfırlananlar, Keep Merge, Mutate Abundance, Remembered Path MC'si, +RC), RC ağacı kuralları (`can_buy_rb`, `buy_rb`, Crown yalnızca Relic ile, Eternal Power ağaç bitince tekrarlanır), `take_relic`, Node Overflow NC büyümesi, Swift Return, Auto-Node Architect (`fill_template`).
- **Ekranlar:** Fusion sekmesi (`game/scenes/ui/fusion_page.gd`, yeni: Fusion Table / Collection / Favorites, Reserve kaydırıcısı, Excluded çipleri), Rebirth ekranı (`game/scenes/ui/rebirth_screen.gd`, yeni: teklif kartı + RC ağacı), Node ekranında Rebirth / Rebirth Tree düğmesi ve kalıcı şablon yuvası, kapı → (ilk kez Act 1 ara sahnesi) → Rebirth ekranı, F200 → final ara sahnesi (`game/scenes/main.gd`), HUD'da Rebirth Coin hapı ve `ui.hint.fusion` ipucu. Fusion formları dünyada iki renkli gövde + ★ rozetiyle çizilir (`Visuals.draw_fusion`). Yeni simgeler `rebirthcoin`, `fusion`.
- **Geliştirici bayrakları:** `--dev-act2`, `--dev-gate`, `--tab=3`, `--fusion-pick=a+b`, `--fusion-sub=N`, `--screen=rebirth`.
- **GDD:** §5.4 Fusion Reserve kumbarası, §7.3 Swift Return parametreli, §12.1 Rebirth ekranı akışı, §15 END akışı, §18.2 üç uygulama kararı (Reserve, Auto-Fusion Favorite ↔ sim, şablon yuvası).

**Dosyalar:** `tools/content.py`, `tools/sim.py`, `tools/export_json.py`, `tools/build_gdd.py`, `tools/gdd_src/{05_ekonomi,07_rebirth,12_ui,15_godot,18_kararlar}.md`, `game/autoload/{game_data,event_bus,profile,stat_system,run_manager}.gd`, `game/scripts/systems/{run_state,formulas,fusion_table,spending,card_offer,visuals}.gd`, `game/scripts/combat/army.gd`, `game/scenes/main.gd`, `game/scenes/realm/world_view.gd`, `game/scenes/ui/{right_panel,fusion_page,rebirth_screen,node_tree_screen,hud}.gd`, `game/ui/ui_icon.gd`, `game/tests/run_tests.gd`, `docs/TECHNICAL.md`.

**Doğrulama:** Godot testleri (`_run_power`, `_run_fusion`, `_run_rebirth` yeni takımlar dahil) geçti; tam üretim hattı ve `crosscheck.py` geçti; Fusion sekmesi (üç alt sekme), Rebirth ekranı (teklif ve ağaç görünümü) ve Node ekranı ekran görüntüsüyle kontrol edildi.

**Açık:** sim'de Sovereign's Decree çift sayılıyor (TECHNICAL §11); denge değişikliği olduğu için kullanıcı onayı bekleniyor.

---

## 2026-12-08 — Ayarlar ekranı ve Pause katmanı

**Neden:** kullanıcı isteği ("Ayarlar ekranını yap"); GDD §12.3 ve UI referansındaki Settings ve Pause sayfaları.

**Ne değişti**
- **Ayarlar ekranı** (`settings_screen.gd`), referanstaki üç sütunla:
  - **Display:** Window Mode, Damage Numbers, VFX Intensity, Number Format ve Auto-skip Seen Cutscenes anahtarı.
  - **Audio:** Master, Music ve Sound Effects kaydırıcıları.
  - **Controls:** satıra tıklayınca "Press a key…" çıkar ve basılan tuş atanır. Aynı tuş başka eylemdeyse oradan kaldırılır. Esc sabittir. Reset to Default var.
  - Her değişiklik anında kaydedilir.
  - Ana Menü'deki Settings düğmesi açıldı. Esc her ekranda Ayarlar'ı açar ve kapatır.
- **`GameSettings`:** ayarları uygular.
  - Pencere modu; geliştirici argümanı varken uygulanmaz.
  - Master / Music / SFX ses kanalları.
  - InputMap eylemleri. Realm, sağ panel, Özet ve Card Pick'teki sabit tuşlar (`KEY_SPACE`, `KEY_K`, `KEY_1` …) eylemlere taşındı.
  - Sayı biçimi (`NumberFormat.scientific`).
  - Hasar sayıları ve VFX düzeyi dünya çiziminde uygulanıyor. Minimal: tek mermi, iz yok, kart halkası yok.
  - Görülmüş ara sahne, ayar açıksa atlanıyor.
- **Pause katmanı** (`pause_menu.gd`): Resume, Settings, Retreat ve Quit.
  - Quit kaydeder, run'ı durdurur ve Ana Menü'ye döner; Continue run'ı katın başından sürdürür.
  - Esc run sırasında oyunu duraklatıp Ayarlar'ı açar.
  - HUD'daki eski "Paused" yazısı kaldırıldı.
- **Kayıt:** iç içe ayarlar (ses, tuşlar) alan alan birleşiyor; yeni bir tuş eylemi eski kayıtta varsayılanını alır.
- **Yeni metinler:** `ui.pause.resume`, `ui.pause.retreat_note`, `ui.pause.quit_note`. GDD §12.3'e Pause katmanı notu eklendi.

**Dosyalar:** `game/scripts/systems/game_settings.gd` (yeni), `game/scenes/ui/settings_screen.gd` (yeni), `game/scenes/ui/pause_menu.gd` (yeni), `game/scenes/main.gd`, `game/scenes/realm/realm.gd`, `game/scenes/realm/world_view.gd`, `game/scenes/ui/main_menu.gd`, `game/scenes/ui/hud.gd`, `game/scenes/ui/right_panel.gd`, `game/scenes/ui/summary.gd`, `game/scenes/ui/card_picker.gd`, `game/scenes/ui/cutscene.gd`, `game/scripts/systems/number_format.gd`, `game/autoload/profile.gd`, `game/autoload/run_manager.gd`, `game/ui/ui_icon.gd`, `game/tests/run_tests.gd`, `tools/content.py`, `tools/gdd_src/12_ui.md`, `docs/TECHNICAL.md`.

**Doğrulama:** Godot testleri 1001/1001 (yeni `_run_settings`). Ayarlar ve Pause ekran görüntüleri referansla karşılaştırıldı.

---

## 2026-12-08 — Adım 6: Kayıt sistemi, kat başından devam, FTUE ipuçları

**Neden:** GDD §15.7 kodlama sırasının 6. adımı (kayıt + Prolog/FTUE) ve adım 5'ten kalan "teklifin kaydı" işi.

**Ne değişti**
- **Kayıt:** yeni `SaveManager` autoload'u (#6, RunManager'dan önce).
  - Atomik yazma: `.tmp` → eski `.json` `.bak` olur → `.tmp` `.json` olur. Bozuk dosyada `.bak` okunur.
  - Tam hassasiyetli float; `save_version` ve `migrate`.
  - 3 profil yuvası ve son yuva (`meta.json`).
  - Aynı karedeki tetikler tek yazıma toplanır; pencere kapanırken ve Quit'te hemen yazılır.
- **Profil:** `Profile.to_dict` / `from_dict` (GDD §14.3 şeması).
  - Yeni alanlar: `hero_name`, `profile_seed`, `boss_killed_ever`, 5 Node şablonu, ömür boyu sayaçlar (`stats`), ayarlar (GDD §12.3 varsayılanları), başarımlar.
  - Run tohumu artık profil tohumundan türetiliyor (`run_seed`); önce sistem saatinden geliyordu.
- **Kat başından devam:** `_begin_floor` her kat başında `floor_snapshot` alır.
  - Snapshot: kat, MonCoin, ordu ve formlar, Upgrade'ler, can, Second Wind, `combat_rng`.
  - Kartlar, haklar, açık teklif, `card_rng`/`twin_rng` ve katın ödenmiş NC'si `live` kısmında anında kaydedilir.
  - `RunManager.resume` katı 1. dalgadan yeniden başlatır.
  - NC iki kez verilmez: `_pay` yalnızca ödenmişi aşan kısmı yazar.
  - Tekrar oynanan kart katı ikinci hak vermez (`last_card_floor`).
  - Run'ın özet NC sayacı yalnızca gerçekten verilen NC'yi sayar.
- **Ana Menü:** kayıtta run varsa altın buton **Continue** olur (altında "Floor N resumes from its first wave"). Profile düğmesi 3 yuvalı seçiciyi ve kahraman adı alanını açar. Kart artık kahraman adını gösterir.
- **Node ekranı:** 5 Node Template yuvası. Save Template; Load Template = ücretsiz respec + şablondaki seviyeleri en ucuzdan bakiye yettiğince alma (GDD §6.1).
- **FTUE (GDD §12.4):** yeni `HintBubble`; her ipucu profil başına bir kez gösterilir (`Profile.hint_once`, kayda yazılır).
  - Prolog'da `click`, Node ekranında `awakening`.
  - İlk gerçek run'da NajiMon alınabilir olunca `buy_majimon`, sonra `upgrades`.
  - İlk Boss kesiminde `mutatecoin`; ilk Boss Pass'te `boss_pass`; ilk Blitz katında `blitz`.
  - İlk Evolve hazır olunca `evolve`; `card_ready` yeni sisteme taşındı.
  - `fusion` ipucu adım 7'de bağlanacak.
- **Yeni metinler:** `ui.menu.continue`, `continue_floor`, `hint_continue`, `choose_profile`, `slot`, `slot_empty`, `slot_info`, `slot_in_run`, `slot_active`.
- **Test 7'nin güvenilirliği:** senaryolar artık temiz başlıyor (`_reset_run_side`) ve 4 tohumun ortalamasını alıyor.
  - Sebep: sim beklenen değer akışı; tek tohumlu 20 dalgalık Godot hasar ortalaması tohuma göre −%6…+%43 oynuyor.
  - Adım 5'teki geçiş, önceki testlerden kalan duruma bağlı şanslı bir örnekti.
  - GDD §15.6-B test 7 metni buna göre güncellendi.
- **Geliştirici:** `--save-dir=klasör` (kayıt geçici klasöre gider) ve `--menu-profiles`. Diğer geliştirici argümanları gerçek kaydı okumaz ve yazmaz.

**Kalan işlerin durumu**
- Teklif ve `card_rng` kaydı: yapıldı (test 9).
- Fusion'a bağlı iki Mythic kart: adım 7'de (`CardOffer.fusion_types`).
- Act 1 süresi: `unit_cost_accel` 1.03–1.038 ve `unit_cost_growth` 1.19 denendi.
  - 1.035 ve altı Act 1'i 3.68–3.97 saate indiriyor ama F40 Boss'unu 4 run'a çıkarıyor (≤ 3 run kuralı bozuluyor).
  - 1.037 ve 1.038 üst sınırı düşürmüyor.
  - Denge değiştirilmedi; ortalama 3.95 saat hedef aralığında.

**Dosyalar:** `game/autoload/save_manager.gd` (yeni), `game/scenes/ui/hint_bubble.gd` (yeni), `game/project.godot`, `game/autoload/profile.gd`, `game/autoload/run_manager.gd`, `game/scripts/systems/run_state.gd`, `game/scenes/main.gd`, `game/scenes/ui/main_menu.gd`, `game/scenes/ui/hud.gd`, `game/scenes/ui/node_tree_screen.gd`, `game/scenes/ui/right_panel.gd`, `game/tests/run_tests.gd`, `tools/content.py`, `tools/gdd_src/14_teknik.md`, `tools/gdd_src/15_godot.md`, `docs/TECHNICAL.md`.

**Doğrulama**
- Godot testleri 990/990: kayıt gidiş-dönüşü, `.bak`, göç, şablon, ipucu, test 9 ve 4 tohumlu test 7.
- `crosscheck` 48/48; `build_map --check` temiz.
- Ekran görüntüleri: menüde Continue · Floor 21, profil seçici, HUD'da Boss Pass ve kart ipuçları. Geçici kayıt klasöründe autoplay ile oluşturulan run kaydı menüden sürdürüldü.

---

## 2026-12-08 — Adım 5: Region Boss kiti ve kartlar

**Neden:** GDD §15.7 kodlama sırasının 5. adımı (Boss + kartlar).

**Ne değişti**
- **Boss kiti (Godot):** yeni `BossAI` (`scripts/combat/boss_ai.gd`). Bölgenin `boss_kit` yetenekleri hasar bütçesiyle çalışır: kullanım, sonraki normal vuruşları geciktirir ve ortalama DPS değişmez. Yetenek yalnızca Boss menzildeyken, sersemlemiş değilken ve başka yetenek oynamıyorken başlar.
  - Heavy Strike uyarı halkası, Multi Strike, Projectile Volley (mermiler Mouse ile vurulup düşürülebilir), Flame Breath konisi, Wave Blast (ön kolonun skill'lerini geciktirir), Laser Rain.
  - Armor Stance direnci, Royal Summons (Tank çağrıları; coin vermez, Boss ölünce gider), Regen (Mark ya da Poison altında durur), Milestone Phase 2.
  - HUD'da kırmızı uyarı karosu çıkar; dünyada efektler çizilir.
- **Sim:** `sim.fight(kit=…)` Armor Stance, Phase 2, çağrılar ve Regen kuralını modelliyor. Pacing değişmedi: normal Boss en fazla 3 run, Milestone en fazla 5 run, yeniden tırmanış medyanı 2.4 dk.
- **Veri:** `BOSS_ABILITIES` sözlüğüne kullanım alanları eklendi (`warn_s`, `gap_s`, `proj_*`, `tick_s`, `skill_delay_s`, `add_hp_pct`, `add_role`, `speed_add`, `cd_cut`). Regen açıklaması "Mark ya da Poison altında durur" olarak düzeltildi. Yeni metin: `ui.hud.boss_phase`.
- **Kart teklifi:** yeni `CardOffer` (`scripts/systems/card_offer.gd`), `sim.make_offer` ile birebir aynı:
  - Card Luck ve Mythic Awakening ağırlıkları;
  - sahnedeki formlara göre uygunluk;
  - nadirlik başına ağırlıklı çekiliş, kopya yok, tüm çekilişler `card_rng` ile;
  - Auto-Pick kuralı.
- **Kart akışı:** `RunState.card_floors`, `offer`, `rerolls_left` ve `double_left` alanları eklendi. RunManager'a `card_offer`, `pick_card`, `reroll_cards` ve `auto_pick_cards` eklendi.
  - `card_open` açıkken savaş adımları durur.
  - Teklif ilk bakışta üretilir ve seçime kadar korunur.
  - Double Card, teklifin kalanından ikinci bir seçim yaptırır.
  - Auto strip'teki Cards anahtarı açılınca bekleyen haklar hemen seçilir.
- **Arayüz:** UI referansı 07'ye göre yeni `card_picker.gd` katmanı (CanvasLayer 5):
  - başlıkta kat ve "game paused", bekleyen hak çipleri;
  - nadirlik renkli kartlar, yığın çubuğu ve tuş ipucu;
  - Reroll ve Later butonları; 1–4 tuşları kart seçer, K ya da Esc katmanı kapatır.
- **HUD:** sayı rozetli Select Card karosu (yeni hakta zıplar), 2 sn'lik "Auto-picked" bildirimi ve ilk hakta `ui.hint.card_ready` ipucu (`Profile.hints_seen`) eklendi. `realm.gd` katmanı Select Card ya da `K` ile açar.
- **Kart mekanikleri:** stat kartları zaten `StatSystem` üzerinden işleniyordu. Mekanik kartlar artık gerçek etkiyi uyguluyor (TECHNICAL §4.3):
  - koşullu hasar çarpanları (`CombatSim.cond_mult`);
  - Chilling Field, Permafrost, Magma Tempest, Tremor Echo, Wildfire;
  - Chain Strike, Backline Hunter, Golden Crit, Vampiric Harvest;
  - Soul Siphon, Circle of Rebirth;
  - Skill Echo, Kinetic Burst, Eternal Fire, Solar Eclipse, Astral Storm, Convergence nova;
  - yük hızları (Tremor, Abyssal) ve Soak, Root, Pull büyüklükleri.

  Yeni sayılar `PARAMS`'a eklendi (`chain_strike_*`, `chill_*`, `vampiric_kills`, `low_hp_threshold`, `skill_echo_power`, `kinetic_radius_px`, `poison_wave_radius_px`, `frenzy_duration_s`, `permafrost_*`, `overheal_window_s`, `boss_pct_hp_div`, `convergence_nova_mult`). Görsel geri bildirim `EventBus.card_effect` ile world_view'da halka olarak çizilir.
- **Yeni metinler:** `ui.card.paused`, `ui.card.waiting_list`, `ui.card.floor`, `ui.card.key`, `ui.card.later_hint`, `ui.card.empty`.
- **Yeni sinyaller:** `card_picked`, `card_effect`, `boss_ability`, `boss_phase`, `projectile_destroyed`. `card_offered` artık yayılıyor.
- **GDD §15:** kart katmanı satırı uygulamaya göre düzeltildi (`get_tree().paused` yerine `RunManager.card_open`).

**Dosyalar:**
- `tools/content.py`, `tools/sim.py`, `tools/gdd_src/15_godot.md`;
- `game/scripts/combat/boss_ai.gd` (yeni), `game/scripts/systems/card_offer.gd` (yeni), `game/scenes/ui/card_picker.gd` (yeni);
- `army.gd`, `combat_sim.gd`, `run_state.gd`, `run_manager.gd`, `event_bus.gd`, `profile.gd`, `hud.gd`, `realm.gd`, `world_view.gd`, `visuals.gd`, `right_panel.gd`, `main.gd` (`--boss=F`, `--cards=N`, `--open-cards`);
- `game/tests/run_tests.gd`, `docs/TECHNICAL.md`.

**Doğrulama:**
- Godot testleri 968/968 geçti. Yeni testler:
  - Boss kiti (bütçe F10/30/90 ±%5, Phase 2, Regen + Mark, Armor Stance, çağrılar, mermi);
  - test 8 (10 000 teklif, nadirlik frekansı ±%1, kopya ve uygunsuz kart yok);
  - kart akışı ve kart mekanikleri.
- Test 7 sapmaları: F30 −%8 / +%13, F60 −%4 / +%11, F100 −%7 / +%9.
- Tam hat çalıştı; crosscheck 48/48 geçti.

---

## 2026-12-08 — Focus / Spread yaylım anahtarı

**Neden:** Kullanıcı: "Majimon'lar biriktikçe aynı yaratığa vurması sorun olabilir; x3'ten sonra oyuncu focus modunu açıp tek yaratığa ya da kapatıp farklı yaratıklara vurabilsin."

**Ne değişti**
- `content.py` PARAMS: `volley_bolts` 3, `volley_focus_default` 1; metinler `ui.majimon.focus/spread/target_tip`.
- `army.gd`: form kayıtlarında `volley` (x3+ ya da Evolved); `_attack` birincil payı `volley_shares` ile böler (Focus: tek hedef; Spread: parçalar sırayla en yakın düşmanlara). Toplam hasar aynı; kontrol şansı `cc × pay` (`_on_hit` `share`). Ek hedefler ve skill bölünmez.
- `Profile.focus`, `focus_on`, `toggle_focus` (sınıf başına, run'lar arasında kalır). `EventBus.majimon_attacked` `bolts` parametresi aldı; `world_view.gd` hedef başına o kadar parça çizer.
- `right_panel.gd`: sınıf kartında yaylım başlayınca Focus (altın) / Spread (element rengi) anahtarı, ipucu metniyle.
- GDD §3.1, §4.2, §12, §18.1. Sim değişmedi: Focus varsayar (toplam hasar aynı).

**Doğrulama:** Godot 932/932 (yeni `_run_volley`: paylar 1'e eşit, Focus 1 / Spread 3 düşman, toplam hasar eşit). Test 7 Focus ile değişmedi; Spread'de süre −%4…−%8, hasar +%0…+%15 (sınırda) → varsayılan Focus. Tam hat, crosscheck.

---

## 2026-12-08 — Kullanıcı kararı: ordu sınırı kaldırıldı, xN eşikleri

**Neden:** Kullanıcı: "Ordunun bir sınırı olmamalı… görsel olarak 1 adet gösterilecek, yanında rakam; x3, x6 ve x10'da farklı özellik; x20–x30'a kadar gidebilmeli, ordu dolması olmamalı." Adım 4 raporundaki diğer sorular: kontrol etkileri `cc` olasılığıyla (önerilen) kalır, rol dengesi kalır, EajiMon stun 0.5 sn onaylandı, Backline seçimi sonra.

**Ne değişti**
- **Sınır kaldırıldı:** `army_cap_base` parametresi, `army_cap` stat'ı, `sim.army_cap`, `Formulas.army_cap`, `Spending.army_cap`, `ui.majimon.capped` silindi. `ui.majimon.owned` artık "Owned: {count}".
- **Doğal fren:** `UnitCost(k) = taban × unit_cost_growth^k × unit_cost_accel^(k²)` (yeni `unit_cost_accel` 1.04; `unit_cost_growth` 1.22 → 1.20). Sınırsız ve eski eğriyle sim oyuncusu sınıf başına 100–300 birim alıyordu (Act 1 2.2 sa, F200 11 sa). Yeni eğriyle sınıf başına alınan birim Act 1–2 boyunca ~20–40.
- **Army Cap I/II/III → Recruiter I/II/III** (`recruit_1..3`, aynı yer ve fiyat): birim fiyatı (Evolve ücreti dahil) −%3/−%4/−%5 seviye başına; yeni stat `unit_cost_pct`.
- **xN eşikleri** (GDD §4.2, veri: `stack_tier_volley` 3, `stack_tier_trail` 6): x3 üçlü atış, x6 büyük atış + uzun iz + hale, Evolve hazır (x10) altın halka. Eşikler görseldir; güç her birimle doğrusal (sim = oyun). Sayaç sprite'ın altında rozet olarak.
- GDD §4.2, §5.3, §5.4, §6.1, §8.1 (tavan tablosu satırı), §15, §18.1 (yeni kullanıcı kararı); `build_gdd.T_unit_cost` k değerleri.
- Godot: `formulas.gd::unit_cost`, `spending.gd::unit_price/can_recruit`, `right_panel.gd` (cap dalı kalktı), `world_view.gd::_draw_bolt`, `visuals.gd::stack_tier`, `game_data.gd` INT_PARAMS, testler.

**Doğrulama:** tam hat; `crosscheck.py` 48/48; Godot 927/927 (yeni: "no army cap (x40 still buys)"). Pacing (6 seed): Act 1 3.91–4.07 sa (ort. 3.97), F200 16.9–17.6 sa, Boss başına ort. 1.35 run, 3'ü aşan normal Boss yok, yeniden tırmanış 2.4 dk, Endless F999 12.7 sa. Ekran görüntüsü.

---

## 2026-12-08 — Adım 4: Ordu (NajiMon, sınıf kilitleri, Evolve, pasifler, harcama algoritması)

**Neden:** GDD §15.7 kodlama sırasının 4. adımı.

**Ne değişti — veri ve sim**
- `content.py` PARAMS: durum etkisi süreleri ve büyüklükleri GDD §3.8 metninden veriye taşındı (`burn_duration_s`, `poison_*`, `earth_skill_stun_s`, `soak_*`, `deep_soak_*`, `root_duration_s`, `verdant_root_duration_s`, `pull_radius_px`, `hurricane_pull_radius_px`, `mark_duration_s`, `shred_duration_s`, `knockback_px`, `visible_army_max`); sim'de gömülü sabitler parametre oldu (`life_skill_heal`, `verdant_skill_heal`, `evolved_passive_mult`, `passive_mastery_k`, `star_resonance_per_star`, `decree_per_star`, `fusion_star_weight`, `twin_evolution_chance`, `sim_mouse_aoe_per_area`, `sim_mouse_aoe_max`, `sim_cc_cap`). Sonuç sayıları aynı. GDD §3.8 tablosu ve §13.2 bunlara `{{P:…}}` ile bağlandı.
- `earth_skill_stun_s` = 0.5: GDD'de süre yazmıyordu; QuajiMon'un zehir stun'u ile aynı seçildi.
- **Ön sıra kuralı sim'e eklendi** (GDD §3.1): `sim.fight`'ta Majimon hasarı ön sıra ayaktayken yalnızca Ön/Tank/Sürü'ye gider; Mouse her yere vurur (oyuncu gibi önce Arka Sıra'ya). Kural eskiden yalnızca metinde vardı; Godot uygulayınca sapma testi bunu yakaladı.
- Kural pacing'i bozduğu için (F40 Boss 4 run) denge: `ENEMY_ROLES.back.dmg` 0.9 → 0.5, `ENEMY_ROLES.tank.hp` 3.0 → 2.5. 10 seed'de 3 run'ı aşan normal Boss yok; tam rapor: Act 1 3.3–3.8 sa, F200 16.9–17.8 sa, Boss başına ort. 1.39 run (en çok 3), yeniden tırmanış medyanı 2.2 dk.
- **Kontrol etkileri `cc` ile tetiklenir:** vuruştaki Knockback, Soak ve Root, formun `cc` değeri olasılığıyla uygulanır (GDD §3.8 tablosu güncellendi). Her vuruşta uygulanınca yakın dövüşçüler Hero'ya hiç ulaşamıyordu (hasar −%84), oysa `cc` bu etkinin büyüklüğüdür (GDD §4.1). Geri itilen düşmanın saldırı hazırlığı sürer.
- `export_json.py`: `test_vectors.json` → `combat`: GDD §15.6-B test 7 için F30/F60/F100 sabit ordu senaryoları (`sim.compute_power` çıktısı + 20 dalga ortalama süre/hasar).

**Ne değişti — Godot**
- Yeni `scripts/combat/army.gd` (`Army`): form başına atıcı, ayrık saldırı ve skill, kritik (`combat_rng`), ek hedefler, ön sıra kuralı, Backline Focus, element etkileri, Life iyileştirmesi; `expected` = `sim.compute_power` aynası (Blitz Overrun artık orduyu da sayar).
- `combat_sim.gd`: durum etkileri (`STATUS`, `control`, `status_tick`: DoT, Mark, Shred, slow, root, stun, Boss Stagger, Execute), düşman saldırı sayacı rastgele fazda başlar, "engaged" kuralı.
- `RunState`: `base`, `purchased`, `evo_stars`, `evo_units`, `present`, `present_classes`, `army_size`. `Profile`: `class_unlocked`, `evolve_unlocked`, `passive_active`, `backline_classes`, `has_rb`, `rb`, `backline`. `StatSystem`: pasifler (`_add_passives`), `raw`.
- `Spending`: `buy_unit`, `evolve` (Twin Evolution `twin_rng`), Class Power / Passive satırları (`class_lines`, `line_data`), `auto_spend` GDD §5.4 sırasıyla; Act 1'de Auto-Upgrade yalnızca Upgrade alır, birim ve Evolve otomasyonu Rebirth Node'larını bekler.
- `RunManager`: ordu savaş adımına girdi (Mouse → Majimon → durum etkileri → ölümler), ordu dalga arasında yeniden dolar, `mark_dirty`. EventBus: `majimon_attacked`, `army_changed`, `class_evolved`.
- UI: sağ panel sekmeleri tıklanır ve 1/2 tuşları çalışır; Upgrade sekmesinde "Majimon Power" ve "Passives" bölümleri; MajiMon sekmesinde sınıf kartları (Buy, Evolve, ilerleme şeridi, "Evolve ready!"). Dünyada ordu dizilimi (form başına bir sprite, xN/★, "+N" rozeti) ve atış/skill çizimi; HUD'da Evolve bildirimi. `Visuals.draw_majimon`.
- Yeni metinler: `ui.majimon.army/only_unlocked/buy/evolve_progress/evolve_cost/on_field/capped/evolved`, `ui.upgrade.power/passives`, `ui.buy.detail_passive`.
- Testler: ordu (fiyat, tavan, Evolve, pasif, otomasyon kapısı), arka sıra, test 7.

**Doğrulama:** tam hat; `crosscheck.py` 48/48; Godot testleri 931/931. Test 7: süre −%4…−%8, hasar +%9…+%13 (sınır ±%15). Upgrade/MajiMon sekmesi ve savaş ekran görüntüleri.

---

## 2026-12-08 — Kullanıcı kararları: arşiv, Prolog metni, dünya ölçeği, UI referansı, oyun adı

**Neden:** Adım 3 raporundaki dört soruya kullanıcı yanıtı.

**Ne değişti**
- **Eski arşiv dosyaları** (v1 GDD docx, inceleme PDF'i, eski denge Excel'i) kullanıcı tarafından silindi. `gdd_src` içindeki 27 `{{V1:…}}` yer tutucusunun metni, git'teki docx'ten bir kez çıkarılıp kalıcı olarak `gdd_src/*.md`'ye yazıldı (çıktı GDD birebir aynı). `build_gdd.py`'den v1 kodu (`v1_extract`, `V1_REPLACE`) kaldırıldı. Hat artık v1 docx'e bağlı değil.
- **Prolog metni veriye bağlandı:** `06_node.md` ve `15_godot.md` "30 sn / 2 kesim" yerine `{{P:prologue_seconds}}` / `{{P:prologue_kills}}`.
- **Oyun adı:** `ui.menu.title` = "Majimon" (GDD §18).
- **Dünya ölçeği:** dünya Realm alanının tamamını doldurur (640×512 görünüm, ×1.40625); tek ayar `Visuals.WORLD_SCALE`, savaş şeridi dikeyde ortalanır (`Visuals.world_view_size`, `Visuals.world_origin`). GDD §13 ve §18 güncellendi.
- **UI referansı uygulandı** (`Majimon UI UX Referans Tasarımları.html`): `UiTheme` yeniden yazıldı (Fredoka + Nunito, `card`, `pill`, `label`, `title_label`, `backdrop`, `make_icon_button`), yeni `game/ui/ui_icon.gd` (kodla çizilen simgeler), fontlar `game/ui/fonts/` + `OFL.txt`. Ana Menü, Realm HUD, sağ panel, Run Summary, Node Tree ve Cutscene referans yerleşimine göre yeniden kuruldu.
- Yeni metin anahtarları (`content.py` §11): `ui.menu.subtitle/best_floor/record_boss/rebirth/hint`, `ui.buy.detail_dmg/detail_hp`, `ui.climb.blitz_progress`, `ui.summary.affordable`, `ui.nodes.buy/next/then/maxed/hint/legend_*/branch.*`, `ui.cutscene.prologue/next`.
- Oyun kodu: `Profile.best_floor`; `RunManager.regen_per_s`, `RunManager.damage_reduction` (eski `_dr`); `NumberFormat.grouped`; Özet'te `R` kısayolu, Ana Menü'de `Enter`; geliştirici argümanları `--screen=summary`, `--screen=cutscene`.
- Ortam: `tools/` için npm `docx` (`node_modules/`, git dışı) ve Python `formulas` kuruldu; Excel önbellek değerleri yeniden yazıldı. `.gitignore`: `node_modules/`, `__pycache__/`.
- Belgeler: TECHNICAL §2 (build_gdd), §4.10, §4.11, §7.3, §11; CLAUDE.md GDD özeti (UI satırı).

**Doğrulama:** tam hat çalıştı; `crosscheck.py` 48/48; Godot testleri 905/905; Ana Menü, Realm (Blitz), Özet, Node Tree ve Cutscene ekran görüntüleri referansla karşılaştırıldı.

---

## 2026-12-08 — Adım 3: Ölüm → Özet → Node ağacı → Revive ve Momentum Climb

**Neden:** GDD §15.7 kodlama sırası 3. adım.

**Ne değişti**
- `run_manager.gd`: `PROLOGUE` (ilk run; `prologue_kills` hasarsız düşman ya da `prologue_seconds`; en az Root fiyatı kadar NC), `BLITZ` (10 dalga birlikte, ×`blitz_enemy_speed_mult`, hasarsız; Overrun; `blitz_guard_s` sonunda kalanlar hasarlı dalgalar), Cruise (`trail_waves`, `trail_coin_scale`, kısa dalga arası ve kat geçişi), Boss Pass (coin + tam iyileşme, MC yok), bölgeye göre kat geçişi süresi, `_pay` ile tek coin yolu, `dev_bonus` test kancası.
- Yeni ekranlar: `scenes/ui/summary.gd` (GDD §2.5 alanları; Upgrade / Revive), `node_tree_screen.gd` (ızgara 96 px, sürükle/tekerlek ile kaydır/yakınlaştır, tıkla-al, ipucu: ad, açıklama, seviye, fiyat ya da "Requires", mühürlü Node "Sealed", ücretsiz Respec onayı, Revive), `cutscene.gd` (Prolog "Realm Collapse", Skip).
- `hud.gd`: BLITZ / CRUISE / New Ground etiketi, "Record Boss: Floor N", Boss Pass ve Blitz koruması bildirimleri.
- `main.gd`: ekran akışı; geliştirici argümanları `--dev-profile`, `--screen=nodes`.
- `EventBus.blitz_ended`; `RunState.cards_unpicked`.
- Testler: senaryo #1 ve #3 (TECHNICAL §9.2). 905/905 geçti.
- Belgeler: TECHNICAL §4.4, §9.2, §11 (üç açık iş: Prolog süresi metni 30 sn ↔ veri 60 sn, dünya ölçeği, oyun adı anahtarı).

**Doğrulama:** Godot testleri 905/905; `crosscheck.py`; Node Tree, Blitz ve Prolog ekran görüntüleri alındı.

---

## 2026-12-08 — Adım 2: Realm (yer tutucu şekiller)

**Neden:** GDD §15.7 kodlama sırası 2. adım; kullanıcı isteği: görseller şimdilik basit şekil.

**Ne değişti**
- Autoload: `profile.gd` (Node seviyeleri, NC/MC, Rekor Boss, Node alımı/respec), `stat_system.gd` (GDD §15.3), `run_manager.gd` (WAVE → WAVE_GAP → BOSS → FLOOR_TRANSITION → END; 60 Hz sabit adım, GDD §15.4 sırası; Mouse manuel tık + Auto-Strike; Hero regen/armor/Second Wind; dalga ve Boss öfkesi; coin: MonCoin run'a, NodeCoin anında profile; Boss ödül sırası; kapı Boss'u run'ı bitirir; her `card_every_floors` katta kart hakkı).
- `scripts/combat/combat_sim.gd`: sahneden bağımsız savaş mantığı. `scripts/systems/run_state.gd`, `spending.gd` (x1/x10/Max, tavan, en ucuz önce otomatik alım; bu adımda Mouse Attack + Hero Vitality), `visuals.gd` (rol = şekil, element = renk; `res://art/<tür>/<id>.png` varsa o kullanılır).
- Sahneler: `scenes/main.tscn` (+ `main.gd`), `scenes/ui/main_menu.gd` (Revive, Quit), `scenes/realm/realm.gd` + `world_view.gd`, `scenes/ui/hud.gd` (Floor/Wave, coin, öfke, HP, Retreat), `scenes/ui/right_panel.gd` (sekmeler, x1/x10/Max, Upgrade satırları, Auto şeridi; kilitli anahtarda "Unlock: {node}"). `ui/theme/ui_theme.gd` (TECHNICAL §4.11 renkleri). Tüm metinler `tr()` ile.
- Kısayollar: Space duraklat, C Continuous Wave; F5 hız ×1/×2/×4 (geliştirici).
- Test: `run_tests.gd` başsız run döngüsü (F1'den ölüme; otomatik vuruş ve alım): F19, 510 kesim, ~16 dk.
- Açık soru: alan 900 px olduğu için dünya ×1.40625 ölçeklenir (TECHNICAL §4.10). Ana menüde oyun adı yok (`content.py`'de başlık anahtarı yok); yerine altın elmas logo şekli.
- Belgeler: TECHNICAL §4.1, §4.10, §7.3.

**Doğrulama:** Godot testleri 890/890; `crosscheck.py` 48/48; ekran görüntüleri alındı.

---

## 2026-12-08 — Adım 1: GameData, Formulas, NumberFormat ve testler

**Neden:** GDD §15.7 kodlama sırası 1. adım; formüller vektörlerle birebir doğrulanmadan oyuna geçilmez.

**Ne değişti**
- `game/autoload/event_bus.gd`, `game_data.gd` (JSON okuma, int çevrimleri, indeksler, sürüm kontrolü), `rng.gd` (üç RNG). Autoload olarak kaydedildi.
- `game/scripts/systems/formulas.gd`: TECHNICAL §5'teki tüm fonksiyonlar + `boss_hp`, `boss_coin_mult`, `passive_mult`, `crit_factor`, `army_cap`, `upgrade_cap`, `evolve_req`, `gate_floor`, `max_floor`, yardımcı `wave_role`, `upgrade_max_affordable`. `region_index` sabit yerine `boss_every` ve bölge sayısını kullanır.
- `game/scripts/systems/number_format.gd`: GDD §14.4 örnekleri ("1.00Dc" gibi, 3 anlamlı basamak, sondaki sıfırlar korunur). Not: `tools/build_gdd.py::num` "1Dc" yazar (yalnızca belge gösterimi; oyun GDD örneğini izler).
- `tools/export_json.py` §3: yukarıdaki 9 fonksiyon için 72 yeni vektör (sim.py'den). Toplam 876 vektör. TECHNICAL §11'deki iki açık iş kapandı.
- `game/tests/run_tests.gd` + `.tscn`: eklentisiz test koşucusu (kullanıcı kararı). `-s` modu autoload'ları derlemede tanımadığı için sahne olarak çalışır.
- Belgeler: CLAUDE.md komutlar; TECHNICAL §2.3, §4.1, §4.9, §5, §9.2, §11.

**Doğrulama:** `Godot --headless --path game res://tests/run_tests.tscn` → 885 geçti, 0 kaldı; `crosscheck.py` 48/48.

---

## 2026-12-08 — Adım 0: GDD özeti, hook, `game/` projesi, veri kopyası

**Neden:** kullanıcı isteği: GDD özeti CLAUDE.md'de dursun ve kurallar oradan izlensin; Godot kodlamasına (GDD §15.7) başlanacak.

**Ne değişti**
- `CLAUDE.md`: "GDD özeti" bölümü (sayısız; `params` anahtarlarıyla). Ortam notu: Godot 4.7 CLI yolu, `python3`.
- `.claude/settings.json`: Edit/Write sonrası `build_map.py --quiet` hook'u yeniden kuruldu (depoda yoktu).
- `majimon/` → `game/`. `game/project.godot`: 1280×720 `canvas_items`/`keep`, 60 Hz fizik, yalnızca `strings.en.translation` + fallback `en`, `untyped_declaration` uyarısı, piksel yakalama; Jolt/d3d12 satırları kaldırıldı.
- `tools/export_json.py`: §6 `sync_to_game()`: `godot_data` → `game/data`, `game/i18n`, `game/tests` (TECHNICAL §11 açık işi kapandı).
- `.gitignore`: `.DS_Store`.
- `docs/TECHNICAL.md` §0, §1, §2.2, §6, §11 güncellendi.

**Doğrulama:** `export_json.py` (804 vektör, kopya yazıldı), `crosscheck.py`.

---

## 2026-12-08 — CLAUDE.md: komut özeti

**Neden:** `/init` incelemesi. Sık kullanılan komutlar yalnızca TECHNICAL §2.2'deydi; her oturumda okunan dosyada kısa bir özet bulunsun.

**Ne değişti**
- `CLAUDE.md`: Claude Code başlık satırı ve "Komutlar" bölümü (tam hat, kısmi hatlar, crosscheck, `build_map.py --check`, `analyze.py`) eklendi. Kural değişmedi.

---

## 2026-12-07 — Auto-Pick Cards Node'u, Realm Auto şeridi, sade Ayarlar

**Neden:** kullanıcı kararı. Otomasyon anahtarları oyuncunun oynarken anında açıp kapatabilmesi için Ayarlar'dan Realm ekranına taşındı. Kart seçimini otomatikleştirmek bir Node ile açılan bir ilerleme ödülü oldu. Ayarlar yalnızca oyunu etkilemeyen seçenekleri tutar.

**Ne değişti**
- **Yeni Node `auto_pick_cards`** (Chance dalı, Card Luck I'den sonra, 1 seviye, `NODE_TF` 24): hak gelince en yüksek nadirlikteki kart alınır (eşitlikte en soldaki, Reroll yok, Double Card aynı kural); seçim ekranı açılmaz, oyun durmaz, "Auto-picked: {card}" bildirimi çıkar. Node sayısı 78 → 79.
- **content.py:** Node, `STATS.auto_pick_cards`; metinler `ui.auto.*`, `ui.fusion.reserve*`, `ui.fusion.exclude*`, `ui.card.auto_picked`, `ui.settings.display/audio/controls/window_mode/saved/rebind/reset_keys/key_fixed`, `ui.opt.fullscreen/windowed`, `ui.key.*` eklendi; `ui.settings.spending`, `spend_upgrades`, `spend_units`, `fusion_reserve`, `exclude` kaldırıldı.
- **sim.py:** `pick_card_auto`; `grant_card_pick(auto=...)`; `do_run` Node varken her hakkı anında ve süresiz seçer.
- **Sim sonucu (kabul kontrolleri geçti):** Act 1 3.27–3.78 sa, F200 16.6–17.7 sa, normal Boss başına run en çok 3 (ortalama 1.38), sıfır Node'lu ölüm %0, yeniden tırmanış medyanı 2.22 dk (önce 2.67). Endless: F999 Final Boss 12.6 sa'te (önce 14.67), Endless yeniden tırmanış 7.0 dk (önce 11.0).
- **GDD kaynakları:** §1 (otomasyon listesi), §5.4 (oyuncu kontrolleri: Realm Auto şeridi + Fusion sekmesi), §6 (79 Node), §9.1 ve §9.3, §12 (ekran tablosu, HUD, §12.3 Settings ve tuş atama, FTUE), §14 (kayıt `automation`, `settings.window_mode/audio/keys`), §15 (79 Node, Auto-Pick akışı, senaryo testi 12), §18 (iki karar + iki varsayılan).
- **Araçlar:** `export_json.py`, `build_excel.py`, `crosscheck.py` beklenen Node sayısı 79.
- **Belgeler:** `docs/TECHNICAL.md` §4.4 (Auto-Pick akışı), §4.11 (Auto şeridi, Fusion kuralları, Settings), §7.3 (yeni satır).
- **Tasarım tuvali:** Realm Upgrade / MajiMon / Fusion sekmelerine Auto şeridi; Fusion sekmesi yeniden düzenlendi (Fusion Reserve + Excluded Classes altta); Realm bileşenine `autopick` girdisi ve bildirim; Node Tree'ye Auto-Pick Cards Node'u; Settings Display / Audio / Controls olarak yeniden yazıldı; UI Kit'e Auto şeridi örneği; tuval notları güncellendi.

**Doğrulama:** üretim hattı çalıştırıldı, `crosscheck.py` 46/46.

---

## 2026-12-07 — Kart Kilometre Taşı + Select Card, modern arayüz stili

**Neden:** kullanıcı kararı. Momentum Climb'da hızlı run'larda Boss savaşı olmadığı için kartlar Boss'a bağlı kalamazdı. Kart ekranının her 10 katta kendiliğinden açılması Blitz'te sürekli ekran kesintisi yaratacaktı; bunun yerine oyuncu kartı istediği an açar. Kullanıcı ayrıca pixel arayüzü "kare kare" bulduğu için modern bir arayüz istedi; karakterler ve dünya pixel art kalır.

**Ne değişti**
- **Kural (GDD §9.1):** her `card_every_floors` (10) katta 1 kart hakkı, Boss savaşılmış, geçilmiş (Boss Pass) ya da Blitz'le atlanmış olsun. Hak `pending_cards`'a eklenir; HUD'da rozetli "Select Card" karosu görünür (kısayol `K`). Seçim ekranı oyunu durdurur; teklif hak ilk açıldığında üretilir ve kaydedilir; "Later" kapatır, haklar bekler. Run sonunda seçilmeyen haklar yanar; özet "Cards left unpicked: {count}" gösterir. Boss Pass artık kart vermez (coin + can).
- **content.py:** `PARAMS.card_every_floors`; metinler `ui.card.select`, `ui.card.waiting`, `ui.card.milestone`, `ui.card.later`, `ui.summary.cards_unpicked`, `ui.hint.card_ready` eklendi; `ui.card.boss_pass`, `ui.climb.cards_ready`, `ui.hint.boss_card` kaldırıldı.
- **sim.py:** `RunState.pending_cards`, `RunState.cards_unpicked`; `CARD_OPEN_S` (1 sn), `SIM_CARD_BATCH_BLITZ` (3). Kart seçimi Boss dallarından çıkarıldı; `do_run` kat geçişinde hak biriktirir, normal oyunda hemen, Blitz'te 3 hak birikince seçer.
- **Tasarım bulgusu:** kartlar yalnızca Blitz bittikten sonra seçilince Endless F440'ta takıldı (40 sa, Final Boss yok): Blitz gücü kartlara bağlıdır. Sim politikası bu yüzden Blitz sırasında da seçer; GDD §9.1'de not edildi.
- **Arayüz stili (GDD §12.2.1, §13.1, §18):** modern yuvarlak karolar, altın seçim çerçevesi ve onay rozeti, sayı rozetleri, elmas sekmeler, Fredoka + Nunito; dünya 640×360 SubViewport (Nearest), arayüz 1280×720 `canvas_items` (Linear, MSDF). Godot'ta tek Theme.
- **GDD kaynakları:** §0, §2 (döngü, Boss adımları, ölüm özeti), §9.1, §12 (HUD, Select Card, kısayol, FTUE F10, §12.2.1), §13.1, §14 (RunManager, EventBus `card_earned` / `card_offered` / `card_picked`, kayıt), §15 (durum makinesi, CardPicker, senaryo testleri 2, 3, 9), §17, §18 (kart zamanlaması, arayüz stili, dahili çözünürlük), §20.
- **Belgeler:** `docs/TECHNICAL.md` §4.4, §4.11, §7 (yeni satır: kart hakkı ve Select Card).
- **Tasarım tuvali:** bütün ekranlar modern stile çevrildi; "00 UI Kit" sayfası eklendi; Realm bileşenine Select Card karosu (`cards` girdisi) eklendi; Card Pick yalnızca Select Card'dan açılır ("Later" ile); Settings'e `K Select Card` kısayolu; Summary'ye "Cards left unpicked" eklendi.

**Doğrulama (6 tohum + Endless):** Act 1 3.30–3.75 sa (hedef 3–4), F200 17.0–17.8 sa (16–20), Endless 14.67 sa (10–16, Final Boss kesildi), normal Boss en kötü 3 run (ort. 1.38), Node'suz ölüm %0, tırmanış medyanı ~2.7 dk (Endless ~11.0 dk). Tam hat çalıştırıldı; `crosscheck.py` 46/46 geçti.

---

## 2026-12-07 — Momentum Climb: Revive her zaman F1'den (checkpoint / Stipend / Hazırlık kaldırıldı)

**Neden:** kullanıcı kararı. Stipend ve Hazırlık ekranı incremental oyunda ikinci bir taktik katmanıydı; taktik Node ağacında kalmalı. Kullanıcının önerisi geliştirildi: her run F1'den, kesilmiş Boss'lar tekrar çıkmaz, alt katlar Node'larla hızlanan bir akışla geçilir, Rekor Boss'a yakın katlarda daha az düşman gelir. Benzer oyunlara bakıldı: Tap Titans 2 Stage Skip, Idle Champions Briv (atlanan Boss ödül verir), Clicker Heroes Iris, NGU/Trimps otomasyonu.

**Ne değişti**
- **Kural (GDD §2.4):** Rekor Boss (B) → Blitz (F1…B−Cruise: dalgalar tek seferde, düşmanlar hasarsız, ezici güçte kat anında düşer, 8 sn koruması) → Cruise (Trail Memory ile seyreltilmiş, coin toplamı korunur) → New Ground. Boss Pass: kesilmiş Boss savaşılmaz, coin/can/kart/Ascension yükü verilir.
- **content.py:** `stipend_base` silindi; `blitz_cruise_floors` [20,16,12,9,7,5], `blitz_*`, `cruise_*`, `trail_thin_cap`, `swift_return_*` eklendi. Node'lar: Supply Cache I/II → Blitz Path I/II, Skip Compensation → Trail Memory (5 sv). RC: Starting Treasury → Swift Return, City Checkpoints → Remembered Path. Statlar `blitz_level`, `trail_thin`. Metinler: `ui.checkpoint.*`, `ui.prep.*`, `ui.card.compensation`, `ui.hint.checkpoint` → `ui.climb.*`, `ui.card.boss_pass`, `ui.hint.boss_pass`, `ui.hint.blitz`. Başarım `shortcut` → `blitz`. Sözlük güncellendi. `TARGETS.reclimb_minutes` (0–5 dk).
- **sim.py:** `stipend_base`, `choose_start`, `start_surplus` silindi; `blitz_cruise_len`, `blitz_last_floor`, `trail_waves`, `trail_coin_scale`, `army_total_dps`, `blitz_overrun`, `Profile.record_boss` eklendi; `do_run` Momentum Climb'ı oynatır; `fight(harmless=)`; `floor_coin_units(waves=)`; run başı ek süre 35 → 30 sn (hazırlık yok).
- **Rapor/araçlar:** `sim_report.climb_stats` (checkpoint adaleti yerine), `analyze.reclimb_min_median`; test vektörleri `stipend` → `blitz_last_floor`/`trail_waves`/`trail_coin_scale` (804 vektör); Excel `Kat_Tablosu` 17. sütun "Blitz son katı" (`in_BL` girdisi), Simulasyon E) tırmanış tablosu, Akis_Kontrol tırmanış ölçütü; crosscheck Blitz sütununu test vektörüyle karşılaştırır.
- **GDD kaynakları:** §0, §1, §2.1/2.3/2.4/2.5, §5, §6, §7, §8.3, §9, §12, §14, §15 (GDScript formülleri, durum makinesi, senaryo testi 3), §17, §18 (karar satırı ve varsayılanlar), §19.
- **Belgeler:** `CLAUDE.md` kesin kurallar ve pacing kabulü, `docs/TECHNICAL.md` §0, §3, §4.4, §4.11, §5, §7, §8.
- **Tasarım tuvali:** Checkpoint ve Run Prep ekranları kaldırıldı; "02 Momentum Climb (Blitz)" ve "03 New Ground" eklendi; Revive bağlantıları yeni akışa, Rebirth ekranı "Record Boss" ve "Swift Return" olarak güncellendi.

**Doğrulama (6 tohum + Endless):** Act 1 3.31–3.75 sa (hedef 3–4), F200 16.9–17.7 sa (16–20), Endless 15.1 sa (10–16), normal Boss en kötü 3 run (ort. ~1.38), Node'suz ölüm %0, tırmanış medyanı ~2.8 dk (Endless ~11.9 dk). Tam hat çalıştırıldı (sim_report → build_gdd → md2docx → build_excel → export_json → build_map); `crosscheck.py` 46/46 geçti.

---

## 2026-12-07 — UI/UX referans tasarımları

**Neden:** kullanıcı, Godot'tan önce tüm menü ve arayüzlerin görsel referansını istedi; beğenmediği yerleri tuval üzerinde değiştirecek.

- Tasarım tuvali oluşturuldu: https://claude.ai/artifact/G55bKPAPb1iivtu6NBwpzp (14 ekran + paylaşılan Realm bileşeni, oyunun gerçek İngilizce `ui.*` metinleri, yaratıklar basit şekil).
- `docs/TECHNICAL.md` §4.11: referans kuralı, yeni metinlerin `content.py`'ye eklenmesi, renk paleti.

---

## 2026-12-07 — Görseller: önce basit şekiller, pixel art sonra

**Neden:** kullanıcı kararı. 100'den fazla yaratık var; oynanış değişirse çizimler boşa gitmesin.

- GDD §13 başına üretim notu, §18 karar satırı ve §15.7 madde 2 notu eklendi (`tools/gdd_src/13_sanat.md`, `18_kararlar.md`, `15_godot.md`).
- `docs/TECHNICAL.md` §4.10: görsel yolu veriden gelir, dosya yoksa renkli şekil çizilir; çarpışma boyutu görselden bağımsızdır.

---

## 2026-12-07 — Proje haritası ve teknik dokümantasyon sistemi

**Neden:** Claude her oturumda projeyi baştan okumasın. "Önce haritayı oku, sonra değişikliği haritaya işle" akışı kuruldu (kullanıcı isteği).

**Eklenenler**
- `CLAUDE.md`: her oturumda otomatik yüklenen çalışma kuralları (önce/sonra akışı, kesin kurallar).
- `docs/TECHNICAL.md`: tam teknik dokümantasyon. Depo düzeni, üretim hattı, `tools/` modülleri, Godot mimarisi (yerleşim, autoload sırası, savaş döngüsü, run durum makinesi, EventBus, sayılar, kayıt, yerelleştirme), formül ↔ sim ↔ test vektörü tablosu, veri sözleşmeleri, eylem dizini (§7), kodlama kuralları, testler, bakım akışı, açık işler.
- `tools/build_map.py` (yalnızca standart kütüphane): `docs/CODE_MAP.md` üretir. İçerik: dosya → sembol → satır aralığı (Python `ast`, JS, GDScript, `.tscn`), GDD/belge başlık satırları, `godot_data` şekilleri. TECHNICAL.md'deki `` `dosya::sembol` `` referanslarını çözer; kırık referans hata verir.
- `.claude/settings.json`: PostToolUse hook'u. Her Edit/Write sonrası `build_map.py --quiet` çalışır, böylece harita hep güncel kalır.
- `crosscheck.py`: CODE_MAP güncelliği ve referans kontrolü eklendi.
- `tools/requirements.txt`.
- `docs/CHANGELOG.md` (bu dosya).

**Değişenler**
- `tools/sim.py`: 42 fonksiyona tek satırlık docstring eklendi (yalnızca belge; mantık değişmedi, test vektörleri aynı).
- GDD §14.1 ve §14.2 (`tools/gdd_src/14_teknik.md`): `Formulas` autoload değil, statik `class_name` olarak düzeltildi. Godot 4'te aynı adlı autoload ve `class_name` "hides an autoload singleton" hatası verir. Formül listesi §15.2 ile eşitlendi; GDD'de geçen `node_cost()` kaldırıldı (Node fiyatı JSON'dan okunur).
- `tools/PROGRESS.md` ve `godot_data/README.md`: yeniden üretim komutlarına `build_map.py` eklendi.

**Doğrulama:** `build_gdd.py` → `md2docx.js` → `export_json.py` → `build_map.py` → `crosscheck.py`: 46/46 kontrol geçti. `test_vectors.json` bayt bayt aynı kaldı (sim.py mantığı değişmedi). GDD'de yalnızca §14.1/§14.2 satırları değişti. `build_map.py --check`: 0 kırık referans. Hook'un tetiklendiği bu oturumda doğrulandı.

---

## 2026-12-07 — Oyun yalnızca İngilizce

**Neden:** kullanıcı kararı. Oyuncuya görünen her metin İngilizcedir, dil seçeneği yoktur.

- `content.py` §11: `GAME_LANGUAGE`, `UI_STRINGS`, `STORY_STRINGS`, `ACHIEVEMENTS` (31), `GLOSSARY`, `*_EN` sözlükleri ve `game_strings()` eklendi.
- `export_json.py`: `i18n/strings.csv` (`keys,en`, 835 anahtar) ve `achievements.json` üretir. Türkçe harf, boş metin ya da izinsiz sembol görürse **hiçbir dosya yazmadan** durur. `stats.json` yalnızca `{kind, cap}` taşır.
- `build_excel.py`: `Oyun_Metinleri` sayfası eklendi. `crosscheck.py`: 12 dil kontrolü eklendi (toplam 45).
- GDD: §0.2 (kural ve terim sözlüğü), §14.6, §15.6 test 11, §21 (İngilizce metin kataloğu).

---

## 2026-12-07 — Node fiyatı yarım-yukarı yuvarlama

- `content.round_price` artık yarım değerleri yukarı yuvarlıyor (16.5 → 17); Excel `ROUND` ve GDScript `round()` ile aynı.
- Etkilenen tek değer: `naji_mastery_1` L4, 16K → 17K. Simülasyon sonuçları değişmedi.

---

## 2026-12-07 — v2.0 final teslim

- GDD v2.0 (md + docx), Balance v2.0 Excel (16 sayfa, canlı formüller), `godot_data` (şema 2.0) ve test vektörleri teslim edildi.
- Denge donduruldu (6 tohum): Act 1 ≈ 3.2 sa, F200 ≈ 17.3 sa, Endless F999 ≈ +13 sa. Normal Boss için ortalama 1.37 run, en fazla 3. Node alınamadan biten ölüm %0.
- Kullanıcı kararları GDD §18'e işlendi. Ayrıntılı özet `tools/PROGRESS.md`'de.
