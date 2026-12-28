# Majimon — Değişiklik Günlüğü

En yeni sürüm en üsttedir. Sürüm başına **bir girdi, en çok 5 satır**: ne değişti, neden, doğrulama. Yalnızca son 5 sürüm burada kalır; eskiler ve (1)–(42) ayrıntılı girdileri `docs/archive/CHANGELOG_old.md`'dedir.

## update-v0.99 – Round 58: parasız bölge başlangıcı yumuşar (28 Aralık 2026)
- **Sorun:** MC'nin v0.98 testinde F11'den 0 MonCoin ile ilk başlangıç 14 sn'de öldü, Node alınamadı. Gerçek motorda ölçüm (aynı profil, 100–200 tohum): F11'den parasız başlangıçların %89'u, F21'den %98'i 60 sn'den önce ölüyordu.
- **Düzeltme:** F21'e kadarki bölge başından 0 MonCoin ile (Head Start'sız) başlayan run'ın rampası derinleşir: ilk katta canavar canı / hasarı ×0,15 (`P.start_ramp_cut_empty` 0,85, `RunState.empty_start`, `RunManager.floor_ramp`; sim aynı). Head Start'lı başlangıç, F1 ve F31+ değişmez; başlangıç parası yine yalnızca Head Start'tan.
- **Araç:** `-- --only=start_probe` bir profilin bölge başlangıcını farklı tohumlarla oynar, erken biten run'ların payını yazar (`run_tests.gd::_start_probe`).
- **Doğrulama:** ölçüm F11 %0 (200 başlangıç; yavaş tıklayan %0, Resolve'suz %0,5), F21 %0; `r56` süitinde R58 kontrolü; tam süit 3224 geçti (1 bilinen perf); sim (6 tohum): Act 1 2,68 sa, F200 4,75 sa, Node'suz run %4,3 → %0, en uzun alımsız 99 sn; crosscheck 48/48.

## update-v0.98 – Round 57: v0.97 testinin küçük düzeltmeleri (28 Aralık 2026)
- **Boss canı:** MC'nin F1–F100 testinde F20, F30 ve F50 4 deneme istedi (kural: en çok 3); `boss_hp_act1` F20 0,85 → 0,72, F30 0,7 → 0,62, F50 1,0 → 0,92.
- **Arayüz:** Upgrade satırının ayrıntı yazısı kaydırma çubuğu varken kesilmez (`right_panel.gd::detail_size`: küçülür, sığmazsa yalnızca sayılar); yeni Fusion Power satırı "Lv 0 · power ×1" yazar (dev tavan sayısı yok); Boss savaşında ana karakterin "-N" sayısı Boss'un dışında, solda, daha büyük ve çerçeveli.
- **Eski kayıt (AG R56-D):** `node_paid` kaydı olmayan Node'un seviyesi alınıp Respec yapılınca önceki seviyeler de geri gelir (`profile.gd::buy_node`); eski şablonlar ağaç sırasını alır; Unlock'un NodeCoin ücreti günlüğe yazılır.
- **Doğrulama:** `r56` süitinde 5 yeni R57 kontrolü; tam süit 3223 geçti (1 bilinen perf); sim (6 tohum): Act 1 2,61 sa, F200 4,54 sa, ilk Boss 15,0 dk, en uzun alımsız 114 sn, Act 1 Boss başına deneme en çok 3 (bir tohumda F40 4); crosscheck 48/48.

## update-v0.97 – Round 56 E: Evolve ve Fusion tek alım, ★ yok (28 Aralık 2026)
- **Ne:** Evolve bir kez alınır (2 katlık gelir, güç ×2, ★ aşaması yok); sınıfın tek satırı yerinde "<Evolved> Power" olur ("Lv 0/40 · +30 base"), güç yalnızca toplam seviyeye bağlı (`Formulas.evolved_units`: ×1,05 / 10 seviye), tavan Upgrade Cap + 20. Fusion tarif başına tek alım (6 katlık gelir), parçalar harcanmaz; her tarifin tavansız Fusion Power satırı (`fp:<tarif>`).
- **Bağlı kurallar:** form ağırlığı Evolved 1 / Fusion 3 (Star Resonance ×2 / ×4, Decree +%35 / ağırlık), Twin Evolution +5 bedava seviye, yeni tarif harcama sırasında Evolve gibi tartılır ("Fusion en son" kalktı); ★ metinlerden, sahneden ve arayüzden kalktı; `stamina_late_fade_floors` 20 → 35.
- **Kayıt sürümü 3:** yıldızlı run kaydı çevrilir (`RunState.lift_stars`): yıldızlı sınıf Evolved, yıldızlı Fusion alınmış; satırlar güç düşmeyecek kadar yükselir.
- **Sim saati:** run arası süre 10–40 sn → 45–90 sn (gerçek oyunda ölçülen medyan 91 sn'nin yarısı); savaşlar ve fiyatlar aynı.
- **Doğrulama:** `r56` E 10 kontrol + `fusion` süiti; tam süit 3218 geçti (1 bilinen perf); sim (6 tohum): Act 1 2,62 sa, F200 4,57 sa, ilk Boss 15,0 dk, en uzun alımsız 119 sn; crosscheck 48/48.

## update-v0.96 – Round 56 D: Node ağacı (28 Aralık 2026)
- **Ne:** Evolve'un üst Node'u Unlock (Air / Void / Death, Fire / Earth / Light'ın Unlock'una bağlı); Unlock 1 MC + sıraya göre NodeCoin (0 … 120M), NovajiMon Evolve 20K NodeCoin; Passive / Affinity / Evolved Start fiyatı sınıfın açılış sırasına göre (`Formulas.class_slot`, `node_slot_cost`); Upgrade Cap I 5 × +20 (120), II 5 × +30 (270, üst Node'u I).
- **Profil:** `class_order` + `node_paid`; respec tam ödeneni geri verir ve sırayı siler, şablon sırasını yeniden oynar, Rebirth siler; kayıt sürümü 2 (`SaveManager._to_v2`: eski kayıt ağaç sırası, yeniden ücret yok, eski fiyat iadesi).
- **Ekran:** karo gerçek fiyatı (Unlock: MC + NodeCoin), kilitli sınıf sıradaki fiyatı gösterir; Unlock → Evolve çizgisi Passive karosunun çevresinden dolanır.
- **Neden:** kullanıcı: fiyatlar seçim sırasına göre dinamik olsun, F90'a 4 Evolve ile gelinsin, satırlar erken tavana vurmasın (MC planı Round 56 D).
- **Doğrulama:** `r56` D 13 kontrol + kayıt süiti; tam süit 3163 geçti (1 bilinen perf); sim (6 tohum): Act 1 2,31 sa, F200 4,2 sa, F90'da 6 MajiMon + 5 Evolved; crosscheck 47/48 (Act 1 < 2,5 sa ve alımsız süre 164 sn kırmızı, E'den sonra ayarlanacak).

## update-v0.95 – Round 56 C: normal floors count again (2026-12-28)
- No Overrun above the Record Boss; region-start ramp 0.5 -> 0.3 on monster HP / damage and none on Stamina drain; Back-row hit 0.3 -> 0.6 of a Front-row hit.
- Threat ramp on the floor stream only (`Formulas.threat_hp` / `threat_dmg`: 1 up to F5, linear to HP x2.1 / damage x1.3 at F25, constant after; inside `pack_hp_mult`); `attacker_cap` stays 4.
- Stamina drain x1.5^((F-50)/10) from F50 to F100 (x7.6 at F100), back to 1 at F120 (`Formulas.stamina_late_mult`); Act 1 boss HP by region `boss_hp_act1` (1, .85, .7, .85, 1, 1.3, 1.65, 1.7, 1.4, 1.7; `Formulas.boss_hp_region`).
- sim.py first, then vectors (`threat_hp`, `threat_dmg`, `stamina_late_mult`, `boss_hp_region`) and Godot; `r56` C checks, `overrun` suite updated; full suite 3079 pass, only the known perf timing.
