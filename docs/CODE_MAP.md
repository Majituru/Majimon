# Majimon — Kod ve Belge Haritası

> **OTOMATİK ÜRETİLİR — elle düzenleme.** Üretici: `python3 tools/build_map.py` (Claude Code hook'u her Edit/Write sonrası otomatik çalıştırır). Satır aralıkları dosyaların şu anki hâlidir.
> Bir sembolü okumak için yalnızca o aralığı oku: `Read(dosya, offset=başlangıç, limit=son-başlangıç+1)`.
> Arama: bu dosyada `grep` ile ad/açıklama ara (ör. `grep -n "Node fiyat" docs/CODE_MAP.md`).

İçindekiler: 1. Eylem dizini · 2. Dosyalar · 3. tools/ sembolleri · 4. game/ (Godot) · 5. Belge bölümleri · 6. godot_data

## 1. Eylem dizini (docs/TECHNICAL.md §7'den çözülür)

| Eylem | Kod → satır aralığı |
|---|---|
| Global denge parametresi | `tools/content.py::PARAMS` 20–164 |
| Düşman rolleri ve dalga deseni | `tools/content.py::ENEMY_ROLES` 169–176 · `tools/content.py::WAVE_PATTERN` 179–179 · `tools/content.py::ROLE_UNLOCK_FLOOR` 181–181 |
| Sınıf statları (9 sınıf + Evolved) | `tools/content.py::CLASSES` 189–262 |
| Pasifler | `tools/content.py::PASSIVES` 268–277 |
| Realm Upgrade satırları | `tools/content.py::UPGRADE_LINES` 280–285 |
| Node ekle/değiştir (79 Node) | `tools/content.py::NODES` 303–484 · `tools/content.py::N` 295–299 |
| Node fiyat üretimi | `tools/content.py::NODE_TF` 502–516 · `tools/content.py::node_cost_from_tf` 533–534 · `tools/content.py::apply_level_costs` 546–577 · `tools/content.py::round_price` 488–496 |
| Node seviye hedef katlarını yeniden dağıt | `tools/calibrate.py::calibrate` 67–115 |
| Node ağacı ekran konumu | `tools/content.py::node_grid_pos` 584–599 |
| Rebirth ağacı | `tools/content.py::REBIRTH_NODES` 605–657 |
| Kart ekle/değiştir | `tools/content.py::CARDS` 676–725 · `tools/content.py::C` 671–673 |
| Kart nadirlik ağırlıkları | `tools/content.py::RARITY_BASE_WEIGHTS` 664–664 · `tools/content.py::CARD_LUCK_1_DELTA` 665–665 · `tools/content.py::CARD_LUCK_2_DELTA` 666–666 · `tools/content.py::MYTHIC_AWAKENING_MYTHIC_WEIGHT_MULT` 667–667 |
| Fusion tarifleri | `tools/content.py::FUSIONS` 731–760 |
| Bölge, canavar, Boss kiti | `tools/content.py::REGIONS` 766–827 · `tools/content.py::BOSS_ABILITIES` 830–841 |
| Yeni stat tanımı | `tools/content.py::STAT_DEFS` 868–950 |
| Pacing kabul hedefleri | `tools/content.py::TARGETS` 846–856 |
| Arayüz metni ekle/değiştir | `tools/content.py::UI_STRINGS` 1013–1183 |
| Hikâye metni | `tools/content.py::STORY_STRINGS` 1186–1205 |
| Metin anahtarlarının tam listesi | `tools/content.py::game_strings` 1261–1316 |
| Başarım ekle | `tools/content.py::ACHIEVEMENTS` 1209–1241 |
| İzinli ASCII dışı semboller | `tools/content.py::EN_ALLOWED_NON_ASCII` 961–961 |
| Tasarım terimi → İngilizce terim | `tools/content.py::GLOSSARY` 1244–1258 |
| Dil doğrulaması (export) | `tools/export_json.py::§1)` 43–158 |
| Dil denetimi (crosscheck) | `tools/crosscheck.py::§5)` 239–318 · `tools/crosscheck.py::bad_chars` 246–247 |
| Düşman HP/hasar eğrisi | `tools/sim.py::hp_base` 34–36 · `tools/sim.py::dmg_base` 38–43 · `tools/sim.py::enemy_floor` 28–32 |
| Boss HP ve coin çarpanı | `tools/sim.py::boss_hp` 67–70 · `tools/sim.py::boss_coin_mult` 72–74 |
| MonCoin/NodeCoin düşümü | `tools/sim.py::moncoin_base` 45–47 · `tools/sim.py::nodecoin_base` 49–52 · `tools/sim.py::floor_coin_units` 102–114 |
| Auto-Pick Cards Node'u ve Realm Auto şeridi | `tools/content.py::NODES` 303–484 · `tools/sim.py::pick_card_auto` 805–811 · `tools/sim.py::grant_card_pick` 814–827 · `tools/sim.py::do_run` 847–1043 |
| Kart hakkı (her 10 kat) ve Select Card | `tools/content.py::PARAMS` 20–164 · `tools/sim.py::do_run` 847–1043 · `tools/sim.py::grant_card_pick` 814–827 |
| Momentum Climb (Rekor Boss, Blitz, Cruise, Boss Pass) | `tools/sim.py::Profile.record_boss` 172–174 · `tools/sim.py::blitz_last_floor` 125–127 · `tools/sim.py::blitz_overrun` 502–505 · `tools/sim.py::army_total_dps` 497–499 · `tools/sim.py::trail_waves` 130–133 · `tools/sim.py::trail_coin_scale` 136–140 · `tools/sim.py::do_run` 847–1043 |
| Upgrade eğrisi, fiyatı ve tavanı | `tools/sim.py::upg_dmg_mult` 76–78 · `tools/sim.py::upg_hp_mult` 80–82 · `tools/sim.py::upg_passive_mult` 84–86 · `tools/sim.py::upgrade_cost` 88–90 · `tools/sim.py::upgrade_cap` 614–617 |
| Birim fiyatı, ordu tavanı, Evolve şartı | `tools/sim.py::unit_cost` 92–94 · `tools/sim.py::army_cap` 610–612 · `tools/sim.py::evolve_req` 619–621 |
| Stat birleştirme | `tools/sim.py::Stats` 241–272 · `tools/sim.py::is_pct` 236–238 · `tools/sim.py::build_stats` 307–341 |
| Ordu gücü ve kritik | `tools/sim.py::compute_power` 354–488 · `tools/sim.py::crit_factor` 348–351 |
| Dalga üretimi | `tools/sim.py::make_wave` 508–524 |
| Savaş adımı (dalga/Boss, öfke, ölüm) | `tools/sim.py::fight` 527–603 |
| Otomatik harcama (Auto-Upgrade) | `tools/sim.py::spend` 624–688 |
| Fusion yapma | `tools/sim.py::fuse_all` 691–723 |
| Kart teklifi | `tools/sim.py::rarity_weights` 730–739 · `tools/sim.py::card_eligible` 742–761 · `tools/sim.py::make_offer` 764–786 |
| Run akışı ve run sonu | `tools/sim.py::do_run` 847–1043 · `tools/sim.py::finish_run` 1046–1069 |
| Rebirth kapısı ve kat tavanı | `tools/sim.py::Profile.gate_floor` 186–188 · `tools/sim.py::Profile.max_floor` 180–184 · `tools/sim.py::do_rebirth` 1147–1169 |
| Node satın alınabilirlik (seviye, mühür, üst Node) | `tools/sim.py::node_available` 1084–1092 |
| Sınıf/Evolve/pasif kilidi | `tools/sim.py::class_unlocked` 288–292 · `tools/sim.py::evolve_unlocked` 295–299 · `tools/sim.py::passive_active` 302–304 |
| Tam oyun simülasyonu | `tools/sim.py::simulate` 1176–1188 · `tools/sim.py::summarize` 1191–1203 |
| Simülasyon raporu | `tools/sim_report.py::one` 20–28 · `tools/sim_report.py::endless_probe` 31–53 · `tools/sim_report.py::climb_stats` 59–76 |
| GDD'ye tablo yer tutucusu ekle | `tools/build_gdd.py::TABLES` 549–559 · `tools/build_gdd.py::fill` 671–692 |
| GDD bölümlerini birleştir | `tools/build_gdd.py::build_md` 695–706 |
| GDD sayı biçimi (oyunla aynı) | `tools/build_gdd.py::num` 34–57 |
| v1 metninde düzeltme | `tools/build_gdd.py::V1_REPLACE` 657–665 · `tools/build_gdd.py::v1_extract` 609–650 |
| Markdown → Word blokları | `tools/build_gdd.py::md_to_blocks` 743–799 · `tools/md2docx.js::makeTable` 56–80 |
| Excel sayfaları | `tools/build_excel.py::SHEETS_DOC` 160–176 · `tools/build_excel.py::sheet` 62–67 |
| Excel formül önbelleği | `tools/build_excel.py::inject_cached_values` 971–1035 |
| Excel oyun metinleri sayfası | `tools/build_excel.py::§15)` 924–1038 |
| JSON dosyası ekle | `tools/export_json.py::§2)` 159–230 · `tools/export_json.py::dump` 166–171 |
| Test vektörü ekle | `tools/export_json.py::§3)` 231–303 · `tools/export_json.py::tv` 237–240 |
| Çapraz kontrol ekle | `tools/crosscheck.py::ok` 33–34 |
| Kod haritası (tarayıcılar, referans çözümü) | `tools/build_map.py::scan_python` 109–161 · `tools/build_map.py::scan_gd` 217–248 · `tools/build_map.py::resolve_refs` 308–347 |

## 2. Dosyalar

| Dosya | Satır | Görev |
|---|---|---|
| `tools/analyze.py` | 70 | Simulasyon raporu: pacing hedeflerini kontrol eder. Kullanim: python analyze.py [seed ...] |
| `tools/build_excel.py` | 1038 | build_excel.py — content.py + sim_results.json → "GDD & Balance/Majimon_Balance_v2.0.xlsx" |
| `tools/build_gdd.py` | 811 | GDD v2.0 ureticisi. |
| `tools/build_map.py` | 525 | build_map.py — Proje haritasi ureticisi: docs/CODE_MAP.md (yalnizca Python standart kutuphanesi). |
| `tools/calibrate.py` | 122 | Node seviyelerinin hedef katlarini (tf) GUC KATKISINA gore otomatik dagitir. |
| `tools/content.py` | 1316 | MAJIMON — TEK VERI KAYNAGI (Single Source of Truth) |
| `tools/crosscheck.py` | 335 | crosscheck.py — GDD (md/docx) ↔ Balance Excel ↔ godot_data JSON çapraz denetimi + "oyun yalnızca İngilizce" kuralı. |
| `tools/export_json.py` | 345 | export_json.py — content.py → godot_data/*.json (+ test_vectors.json, achievements.json, i18n/strings.csv) |
| `tools/md2docx.js` | 219 | tools/md2docx.js — gdd_blocks.json → "GDD & Balance/Majimon_GDD_v2.0.docx" |
| `tools/sim.py` | 1215 | MAJIMON denge simulatoru (referans uygulama). |
| `tools/sim_report.py` | 102 | Dondurulmus dengenin simulasyon raporu -> tools/sim_results.json |

## 3. tools/ sembolleri

### tools/analyze.py (70 satır)

_Simulasyon raporu: pacing hedeflerini kontrol eder. Kullanim: python analyze.py [seed ...]_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 9–26 | `region_report(prof)` | def | Her (rebirth, boss katı) icin: bolgeye ilk giristen boss kesimine kadar kac run (o bolgede biten run sayisi). |
| 29–56 | `summary(prof, print_runs)` | def |  |

### tools/build_excel.py (1038 satır)

_build_excel.py — content.py + sim_results.json → "GDD & Balance/Majimon_Balance_v2.0.xlsx"_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 32–131 | **§ Stil** | bolum |  |
| 62–67 | `sheet(name, widths)` | def |  |
| 70–75 | `title(ws, text, note)` | def |  |
| 78–81 | `sub(ws, row, text, col)` | def |  |
| 84–91 | `hdr(ws, row, labels, col)` | def |  |
| 94–104 | `put(ws, row, col, value, kind, fmt, key, wrap)` | def |  |
| 107–108 | `name(nm, ws, ref)` | def |  |
| 111–112 | `q(title_)` | def |  |
| 115–116 | `absref(col, row)` | def |  |
| 119–121 | `roundp(x)` | def | content.round_price'ın Excel karşılığı: <100 tam sayı (en az 1), >=100 ilk 2 anlamlı basamak. |
| 124–129 | `fx_str(v)` | def |  |
| 132–156 | **§ PARAMS kaynak yorumlarini oku (grup + aciklama)** | bolum |  |
| 135–154 | `param_meta()` | def |  |
| 157–215 | **§ 1) Okuma** | bolum |  |
| 160–176 | `SHEETS_DOC` | sabit |  |
| 216–274 | **§ 2) Parametreler** | bolum |  |
| 275–346 | **§ 3) Dusmanlar** | bolum |  |
| 347–389 | **§ 4) Bolgeler (Kat_Tablosu bolge adlarini buradan okur)** | bolum |  |
| 390–453 | **§ 5) Kat_Tablosu** | bolum |  |
| 454–485 | **§ 6) Upgrade** | bolum |  |
| 486–500 | **§ 7) Birimler** | bolum |  |
| 501–539 | **§ 8) Siniflar** | bolum |  |
| 540–558 | **§ 9) Fusion** | bolum |  |
| 559–647 | **§ 10) Nodelar + Node_Seviyeleri** | bolum |  |
| 648–708 | **§ 11) Rebirth** | bolum |  |
| 709–749 | **§ 12) Kartlar** | bolum |  |
| 750–869 | **§ 13) Simulasyon** | bolum |  |
| 870–923 | **§ 14) Akis_Kontrol** | bolum |  |
| 924–1038 | **§ 15) Oyun_Metinleri — OYUN TAMAMEN INGILIZCE (GDD §0.2, §14.6, §21)** | bolum |  |
| 971–1035 | `inject_cached_values(path)` | def |  |

### tools/build_gdd.py (811 satır)

_GDD v2.0 ureticisi._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 28–85 | **§ Sayi bicimleri** | bolum |  |
| 34–57 | `num(x, sig)` | def | Oyunun sayi bicimi (§12.3): <1000 tam/ondalik, sonra K..Dc, sonra bilimsel. |
| 60–69 | `pval(v)` | def |  |
| 72–73 | `pct(v, d)` | def |  |
| 76–83 | `md_table(header, rows)` | def |  |
| 86–118 | **§ Yardimci veri** | bolum |  |
| 99–101 | `class_name(cid)` | def |  |
| 104–116 | `req_tr(req)` | def |  |
| 119–162 | **§ X: skalerler** | bolum |  |
| 122–126 | `endless_first(floor)` | def |  |
| 163–561 | **§ T: tablolar** | bolum |  |
| 166–182 | `T_identity()` | def | TABLES['identity'] girdisi |
| 185–192 | `T_climb()` | def | TABLES['climb'] girdisi |
| 195–202 | `T_climb_zones()` | def | TABLES['climb_zones'] girdisi |
| 205–213 | `T_enemy_roles()` | def | TABLES['enemy_roles'] girdisi |
| 216–222 | `T_wave_pattern()` | def | TABLES['wave_pattern'] girdisi |
| 225–233 | `T_floor_table()` | def | TABLES['floor_table'] girdisi |
| 236–240 | `T_boss_abilities()` | def | TABLES['boss_abilities'] girdisi |
| 243–247 | `T_stats()` | def | TABLES['stats'] girdisi |
| 250–279 | `T_classes()` | def | TABLES['classes'] girdisi |
| 282–288 | `T_passives()` | def | TABLES['passives'] girdisi |
| 291–297 | `T_fusions()` | def | TABLES['fusions'] girdisi |
| 300–305 | `T_upgrade_lines()` | def | TABLES['upgrade_lines'] girdisi |
| 308–313 | `T_upgrade_curve()` | def | TABLES['upgrade_curve'] girdisi |
| 316–320 | `T_unit_cost()` | def | TABLES['unit_cost'] girdisi |
| 323–334 | `T_node_summary()` | def | TABLES['node_summary'] girdisi |
| 337–340 | `eff_tr(n)` | def |  |
| 343–359 | `T_nodes(branches)` | def |  |
| 362–375 | `T_rebirth_gates()` | def | TABLES['rebirth_gates'] girdisi |
| 378–394 | `T_cycles()` | def | TABLES['cycles'] girdisi |
| 397–404 | `T_rebirth_nodes()` | def | TABLES['rebirth_nodes'] girdisi |
| 407–421 | `T_rarity()` | def | TABLES['rarity'] girdisi |
| 424–429 | `T_cards()` | def | TABLES['cards'] girdisi |
| 432–439 | `T_regions()` | def | TABLES['regions'] girdisi |
| 442–444 | `mm(k, f)` | def |  |
| 447–467 | `T_sim_summary()` | def | TABLES['sim_summary'] girdisi |
| 470–485 | `T_boss_runs()` | def | TABLES['boss_runs'] girdisi |
| 488–497 | `T_endless_progress()` | def | TABLES['endless_progress'] girdisi |
| 500–501 | `T_glossary()` | def | TABLES['glossary'] girdisi |
| 504–505 | `T_ui_strings()` | def | TABLES['ui_strings'] girdisi |
| 508–509 | `T_story_strings()` | def | TABLES['story_strings'] girdisi |
| 512–514 | `T_achievements()` | def | TABLES['achievements'] girdisi |
| 517–518 | `T_strings_nodes()` | def | TABLES['strings_nodes'] girdisi |
| 521–522 | `T_strings_rb()` | def | TABLES['strings_rb'] girdisi |
| 525–526 | `T_strings_cards()` | def | TABLES['strings_cards'] girdisi |
| 529–546 | `T_strings_misc()` | def | TABLES['strings_misc'] girdisi |
| 549–559 | `TABLES` | sabit |  |
| 562–667 | **§ V1: docx'ten metin cikarma** | bolum |  |
| 568–606 | `v1_blocks()` | def | v1 docx govdesini sirali [('p', style, text_md, plain) \| ('t', rows)] listesine cevirir. |
| 609–650 | `v1_extract(start, end)` | def |  |
| 657–665 | `V1_REPLACE` | sabit | v1 metninde v2 kararlariyla celisen ifadeler (kaynak docx degismez; GDD ciktisinda duzeltilir) |
| 668–708 | **§ Birlestirme** | bolum |  |
| 671–692 | `fill(text)` | def |  |
| 695–706 | `build_md()` | def |  |
| 709–811 | **§ Markdown -> blok JSON (md2docx.js girdisi)** | bolum |  |
| 712–730 | `inline(s)` | def | '**kalin**' ve '`kod`' -> [{t, b, c}] |
| 733–740 | `split_row(line)` | def |  |
| 743–799 | `md_to_blocks(md)` | def |  |

### tools/build_map.py (525 satır)

_build_map.py — Proje haritasi ureticisi: docs/CODE_MAP.md (yalnizca Python standart kutuphanesi)._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 32–36 | `DOCS` | sabit | (yol, gosterilecek baslik seviyeleri) |
| 45–46 | `rel(p)` | def |  |
| 49–51 | `read(p)` | def |  |
| 54–59 | `first_line(text, limit)` | def |  |
| 62–63 | `cell(t)` | def |  |
| 66–163 | **§ Python** | bolum |  |
| 69–79 | `py_args(fn)` | def |  |
| 82–95 | `comment_doc(lines, lineno)` | def | Docstring yoksa: def satirinin hemen ustundeki '#' yorumu ya da satir sonu yorumu. |
| 98–106 | `banner_sections(lines, comment)` | def |  |
| 109–161 | `scan_python(path)` | def |  |
| 164–210 | **§ JavaScript (basit: ust seviye function / const = function\|arrow)** | bolum |  |
| 171–186 | `js_block_end(lines, i)` | def |  |
| 189–208 | `scan_js(path)` | def |  |
| 211–260 | **§ GDScript (Godot 4) ve sahneler** | bolum |  |
| 217–248 | `scan_gd(path)` | def |  |
| 251–258 | `scan_tscn(path)` | def |  |
| 261–283 | **§ Markdown basliklari** | bolum |  |
| 264–281 | `md_headings(path, levels)` | def |  |
| 284–525 | **§ Toplama** | bolum |  |
| 287–305 | `collect()` | def |  |
| 308–347 | `resolve_refs(by_path)` | def | TECHNICAL.md icindeki `dosya::sembol` referanslari -> [(etiket, dosya, sembol, (bas, son) \| None, dizinde_mi)]. |
| 350–490 | `render()` | def |  |
| 493–521 | `main()` | def |  |

### tools/calibrate.py (122 satır)

_Node seviyelerinin hedef katlarini (tf) GUC KATKISINA gore otomatik dagitir._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 22–34 | `mc_unlocks(prof, n_mc)` | def | MC_PRIORITY sirasiyla, parent'i acik olanlari ac. |
| 37–49 | `surplus(prof, T, rebirths)` | def |  |
| 52–64 | `level_order(max_tf)` | def | Mevcut NODE_TF'e gore (seviye fiyati / sim_w) sirali seviye listesi. |
| 67–115 | `calibrate(verbose)` | def |  |

### tools/content.py (1316 satır)

_MAJIMON — TEK VERI KAYNAGI (Single Source of Truth)_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 15–15 | `VERSION` | sabit |  |
| 17–165 | **§ 1) GLOBAL PARAMETRELER** | bolum |  |
| 20–164 | `PARAMS` | sabit |  |
| 166–182 | **§ 2) DUSMAN ROLLERI (Ön Sıra, Tank, Arka Sıra, Sürü, Boss)** | bolum |  |
| 169–176 | `ENEMY_ROLES` | sabit |  |
| 179–179 | `WAVE_PATTERN` | sabit | Dalga deseni: wave w (0..9), slot i -> role = WAVE_PATTERN[(w + 3*i) % 10] |
| 181–181 | `ROLE_UNLOCK_FLOOR` | sabit | Rollerin ilk gorulmeye basladigi kat (oyunun cok basinda sadece Ön Sıra gelir) |
| 183–286 | **§ 3) MAJIMON SINIFLARI (9)** | bolum |  |
| 189–262 | `CLASSES` | sabit | dmg: vurus basi hasar, rate: vurus/sn, crit: TABAN kritik sansi (tavan degil!) |
| 263–263 | `CLASS_BY_ID` | sabit |  |
| 264–264 | `ELEMENTS` | sabit |  |
| 268–277 | `PASSIVES` | sabit | Pasifler: taban deger (Pasif Upgrade seviyesi L ile: deger = taban * (1 + 0.10*L)) |
| 280–285 | `UPGRADE_LINES` | sabit | Realm Upgrade menusu satirlari (MonCoin) — taban fiyat; fiyat(L) = taban * 1.25^L (L = mevcut seviye) |
| 287–601 | **§ 4) NORMAL NODE AGACI (79 Node)** | bolum |  |
| 295–299 | `N(id, branch, tier, d, l, parent, max_lv, cost, r, effects, name, desc_tr, desc_en, currency, sim_w, sealed_until_rebirth, unlocks)` | def | Konum: dal-yerel (derinlik d, serit l). Donusum: N:(l,-d) E:(d,l) W:(-d,l) S:(l,d) ; root (0,0); naji: diyagonal |
| 303–484 | `NODES` | sabit |  |
| 485–485 | `NODE_BY_ID` | sabit |  |
| 488–496 | `round_price(x)` | def | Fiyat yuvarlama (her seviye AYRI yuvarlanir): <100 tam sayi; >=100 ilk 2 anlamli basamak (1234 -> 1200). |
| 502–516 | `NODE_TF` | sabit | Hedef efektif kat (tf): Node'un 1. seviyesinin "tipik oyuncu" tarafindan alinmasi beklenen kat. |
| 519–530 | `node_cost_log10(tf)` | def |  |
| 533–534 | `node_cost_from_tf(tf)` | def |  |
| 537–543 | `apply_node_tf()` | def |  |
| 546–577 | `apply_level_costs()` | def | content_levels.json (calibrate.py ciktisi) varsa: her seviyenin hedef kati -> o seviyenin fiyati. |
| 584–599 | `node_grid_pos(n)` | def | Dal-yerel (d,l) -> Godot agac ekraninda izgara (x,y). 1 izgara = 96 px onerilir. |
| 602–658 | **§ 5) REBIRTH NODE AGACI (16 RC Node + Crown of Eternity + Eternal Power)** | bolum |  |
| 605–657 | `REBIRTH_NODES` | sabit |  |
| 659–727 | **§ 6) ROGUELITE KARTLARI (42)** | bolum |  |
| 663–663 | `RARITIES` | sabit | Nadirlik agirliklari (toplam 100). Card Luck I/II ve Mythic Awakening asagidaki delta'lari ekler. |
| 664–664 | `RARITY_BASE_WEIGHTS` | sabit |  |
| 665–665 | `CARD_LUCK_1_DELTA` | sabit |  |
| 666–666 | `CARD_LUCK_2_DELTA` | sabit |  |
| 667–667 | `MYTHIC_AWAKENING_MYTHIC_WEIGHT_MULT` | sabit |  |
| 668–668 | `RARITY_COLORS` | sabit |  |
| 671–673 | `C(id, rarity, name, req, max_stack, effects, desc_tr, desc_en, sim_value)` | def |  |
| 676–725 | `CARDS` | sabit | req: None \| "class:<id>" (temel/evolved/fusion herhangi bir formu sahnede) \| "classes:a+b" \| "elements>=3" \| "mythic_aw… |
| 726–726 | `CARD_BY_ID` | sabit |  |
| 728–761 | **§ 7) FUSION KATALOGU (28) — her tarif teknik olarak NovajiMon + 2 farkli Evolved** | bolum |  |
| 731–760 | `FUSIONS` | sabit |  |
| 762–842 | **§ 8) BOLGELER (20) ve CANAVARLAR (100)** | bolum |  |
| 766–827 | `REGIONS` | sabit | advantage: o bolgede +%20 hasar alan Majimon ailesi (temel+evolved+o elementi iceren fusion) |
| 830–841 | `BOSS_ABILITIES` | sabit | Boss yetenek sablonlari (Godot: BossAbility kaynaklari). Sayilar boss'un normal vurus hasarina gore. |
| 843–857 | **§ 9) PACING HEDEFLERI (simulasyon kabul kriterleri)** | bolum |  |
| 846–856 | `TARGETS` | sabit |  |
| 858–952 | **§ 10) STAT SOZLUGU (Godot StatSystem bunu okur)** | bolum |  |
| 868–950 | `STAT_DEFS` | sabit | kind: |
| 953–1316 | **§ 11) OYUN DILI ve OYUN ICI METINLER — OYUN TAMAMEN INGILIZCEDIR** | bolum |  |
| 959–959 | `GAME_LANGUAGE` | sabit | Kullanici karari (2026-12-07): oyuncunun gordugu HER metin Ingilizcedir (UI, hikaye, aciklamalar, basarimlar, |
| 961–961 | `EN_ALLOWED_NON_ASCII` | sabit | Ingilizce metinlerde ASCII disinda izin verilen semboller (pixel font bunlari da icermeli; GDD §13.1) |
| 963–972 | `PASSIVE_TEXT_EN` | sabit |  |
| 976–987 | `BOSS_ABILITY_EN` | sabit |  |
| 992–993 | `REGION_THEME_EN` | sabit |  |
| 997–997 | `ROLE_NAME_EN` | sabit |  |
| 1001–1003 | `CLASS_HIT_TYPE_EN` | sabit |  |
| 1007–1008 | `ELEMENT_NAME_EN` | sabit |  |
| 1009–1010 | `RARITY_NAME_EN` | sabit |  |
| 1013–1183 | `UI_STRINGS` | sabit | Oyuncuya gorunen arayuz metinleri. {ad} = calisma zamaninda doldurulan deger (Godot: tr(key).format({...})). |
| 1186–1205 | `STORY_STRINGS` | sabit | Hikaye metinleri (GDD §11). Ara sahne panelleri bu satirlari altyazi olarak kullanir. |
| 1209–1241 | `ACHIEVEMENTS` | sabit | Steam basarimlari (31). condition: GameData/AchievementSystem'in okudugu kosul (kayit alanlari §14.3). |
| 1244–1258 | `GLOSSARY` | sabit | Tasarim terimi (GDD, Turkce) -> oyundaki Ingilizce terim. Oyun metinleri bu terimleri kullanir. |
| 1261–1316 | `game_strings()` | def | Oyuncuya gorunen TUM metinler, Godot anahtar sirasiyla: [(anahtar, Ingilizce metin, kategori)]. |

### tools/crosscheck.py (335 satır)

_crosscheck.py — GDD (md/docx) ↔ Balance Excel ↔ godot_data JSON çapraz denetimi + "oyun yalnızca İngilizce" kuralı._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 33–34 | `ok(cond, label, detail)` | def |  |
| 37–42 | `close(a, b, rel)` | def |  |
| 45–46 | `J(name)` | def |  |
| 49–88 | **§ 1) JSON ↔ content.py** | bolum |  |
| 73–79 | `_asc(a, f, F)` | def |  |
| 89–188 | **§ 2) Excel ↔ JSON (önbellek değerleri; Excel açılışta aynı formülleri yeniden hesaplar)** | bolum |  |
| 189–222 | **§ 3) GDD ↔ JSON** | bolum |  |
| 223–238 | **§ 4) GDD docx ↔ md** | bolum |  |
| 239–318 | **§ 5) Dil: OYUN TAMAMEN İNGİLİZCE (GDD §0.2, §14.6, §15.6 test 11, §21)** | bolum |  |
| 246–247 | `bad_chars(t)` | def |  |
| 319–335 | **§ 6) Proje haritasi: docs/CODE_MAP.md guncel ve docs/TECHNICAL.md referanslari cozuluyor** | bolum |  |

### tools/export_json.py (345 satır)

_export_json.py — content.py → godot_data/*.json (+ test_vectors.json, achievements.json, i18n/strings.csv)_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 38–40 | `check(cond, msg)` | def |  |
| 43–158 | **§ 1) Butunluk kontrolleri** | bolum |  |
| 50–56 | `stat_ok(stat)` | def |  |
| 133–142 | `s(key, en)` | def |  |
| 159–230 | **§ 2) Dosyalar** | bolum |  |
| 166–171 | `dump(name, obj)` | def |  |
| 231–303 | **§ 3) Test vektorleri (Formulas.gd, GDD §15.2 / §15.6-A) — simulatorun KENDI fonksiyonlarindan** | bolum |  |
| 237–240 | `tv(fn, args, expect)` | def |  |
| 243–249 | `with_asc(asc, f, *a)` | def |  |
| 304–313 | **§ 4) i18n/strings.csv (keys,en) — OYUN YALNIZCA INGILIZCE (GDD §0.2, §14.6)** | bolum |  |
| 314–345 | **§ 5) README** | bolum |  |

### tools/md2docx.js (219 satır)

_tools/md2docx.js — gdd_blocks.json → "GDD & Balance/Majimon_GDD_v2.0.docx"_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 21–30 | `runsOf(runs, opt = {})` | fn |  |
| 32–34 | `textLen(cell)` | fn |  |
| 36–51 | `colWidths(rows)` | fn |  |
| 56–80 | `makeTable(rows)` | fn |  |
| 169–172 | `hstyle(size, color, before, after)` | fn |  |

### tools/sim.py (1215 satır)

_MAJIMON denge simulatoru (referans uygulama)._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 22–142 | **§ 1) TEMEL FORMULLER (Godot: Formulas.gd)** | bolum |  |
| 28–32 | `enemy_floor(F)` | def | Dusman statlarinin hesaplandigi kat. Endless'ta Eternal Ascension egriyi 4L kat geri ceker. |
| 34–36 | `hp_base(F)` | def | Normal dusman taban HP'si: hp_base * hp_growth^(enemy_floor-1). |
| 38–43 | `dmg_base(F)` | def | Normal dusman taban hasari; F200 ustunde endless_dmg_growth ile devam eder. |
| 45–47 | `moncoin_base(F)` | def | Gercek kattaki carpansiz On Sira MonCoin dusumu (MonCoinBase(F)). |
| 49–52 | `nodecoin_base(F, overflow)` | def | Kat basina carpansiz NodeCoin; overflow=True ise Node Overflow egimi kullanilir. |
| 54–56 | `is_boss_floor(F)` | def | Her 10. kat ve F999 Boss katidir. |
| 58–60 | `is_milestone_floor(F)` | def | Her 50. kat ve F999 Milestone Boss katidir. |
| 62–65 | `region_index(F)` | def | 1..20; Endless (F201+) bolgeleri 1'den itibaren dongusel tekrar eder. |
| 67–70 | `boss_hp(F)` | def | Boss HP'si = taban HP x boss_hp_mult (Milestone ise ek carpan). |
| 72–74 | `boss_coin_mult(F)` | def | Boss coin carpani (Milestone ise ek carpan). |
| 76–78 | `upg_dmg_mult(L)` | def | Upgrade hasar egrisi M(L) (Mouse Attack / Majimon Damage). |
| 80–82 | `upg_hp_mult(L)` | def | Hero Vitality egrisi V(L). |
| 84–86 | `upg_passive_mult(L)` | def | Pasif Upgrade egrisi P(L) = 1 + linear*L. |
| 88–90 | `upgrade_cost(line, L)` | def | Realm Upgrade satirinin L. seviye fiyati. |
| 92–94 | `unit_cost(k)` | def | Bir sinifin k. biriminin MonCoin fiyati. |
| 96–100 | `node_level_cost(node, L)` | def | L = satin alinacak seviye (1..max). Fiyat her seviye icin AYRI yuvarlanir (inceleme maddesi). |
| 102–114 | `floor_coin_units(density, F, waves)` | def | Bir kattaki ilk `waves` dalganin (varsayilan 10) toplam coin carpani (Front = 1.0). Temel yuva sayisi + Wave Density. |
| 116–122 | `blitz_cruise_len(blitz_level, swift_return)` | def | Blitz'in Rekor Boss'un kac kat altinda bittigi (Cruise uzunlugu); Blitz Path seviyesi 0..5 tabloya bakar. |
| 125–127 | `blitz_last_floor(record_boss, blitz_level, swift_return)` | def | Blitz bolgesinin son kati (0 = Blitz yok). Blitz F1..bu kat arasindadir. |
| 130–133 | `trail_waves(trail_thin)` | def | Trail Memory ile gecilmis bir katin dalga sayisi: round_half_up(10 x (1 - azaltma)), azaltma tavanli. |
| 136–140 | `trail_coin_scale(density, F, waves)` | def | Seyreltilmis katta oldurme basina coin carpani: katin toplam coin'i 10 dalgadaki ile ayni kalir. |
| 143–343 | **§ 2) PROFIL ve RUN DURUMU** | bolum |  |
| 146–188 | `class Profile` | class |  |
| 147–170 | `Profile.__init__()` | def |  |
| 172–174 | `Profile.record_boss()` | def | Rekor Boss: bu dongude kesilen en yuksek Boss kati (0 = yok). Boss Pass ve Blitz buna gore calisir. |
| 176–178 | `Profile.lv(nid)` | def | Node seviyesi (alinmamissa 0). |
| 180–184 | `Profile.max_floor()` | def | Bu dongude cikilabilecek en yuksek kat (Rebirth kapisi / F200 / F999). |
| 186–188 | `Profile.gate_floor()` | def | Bir sonraki Rebirth icin kesilmesi gereken Boss katı: 90 + 10*(n+1). |
| 191–222 | `class RunState` | class |  |
| 192–222 | `RunState.__init__(start_floor)` | def |  |
| 230–233 | `PCT_STATS_PREFIX` | sabit |  |
| 236–238 | `is_pct(stat)` | def | Stat carpimsal (pct) mi? Ayni kaynak toplanir, farkli kaynaklar carpilir. |
| 241–272 | `class Stats` | class |  |
| 242–244 | `Stats.__init__()` | def |  |
| 246–258 | `Stats.put(source, stat, value)` | def | Bir kaynaktan stat ekler; 'stat:a+b' iki ayri sinif statina bolunur. |
| 260–268 | `Stats.mult(stat)` | def | pct statin carpani: kaynak basina (1+toplam) degerlerinin carpimi. |
| 270–272 | `Stats.a(stat, default)` | def | Toplamsal statin degeri (add/count/flag). |
| 275–285 | `present_classes(run)` | def | Sahnede herhangi bir formu bulunan siniflar (kart havuzu filtresi icin). |
| 288–292 | `class_unlocked(profile, cid)` | def | Sinif acik mi (NajiMon: Awakening, digerleri: unlock_<sinif> Node'u). |
| 295–299 | `evolve_unlocked(profile, cid)` | def | Sinifin Evolve Node'u alinmis mi. |
| 302–304 | `passive_active(profile, e)` | def | Elementin pasif Node'u alinmis mi. |
| 307–341 | `build_stats(profile, run)` | def | Profil (Node, Rebirth, Eternal Power) + run (kart, pasif) kaynaklarindan Stats kurar. |
| 344–490 | **§ 4) SAVAS GUCU (Godot: ArmyPower.gd) — sim icin yaklasik ST/AoE ayrimi** | bolum |  |
| 348–351 | `crit_factor(chance, cdmg)` | def | Kritik beklenti carpani: 1 + sans x (kritik hasar - 1), sans tavanli. |
| 354–488 | `compute_power(profile, run, st, F, vs_boss)` | def | Doner: dict(mouse_st, mouse_aoe[list], maj_st, maj_aoe[list], mark, shred, execute, cc, hp, regen, dr) |
| 491–605 | **§ 5) DALGA ve BOSS SAVASI (zaman adimli, dt=0.1 sn)** | bolum |  |
| 497–499 | `army_total_dps(pw)` | def | Ordunun tum hedeflere toplam saniyelik hasari (tek hedef + AoE yuvalari). |
| 502–505 | `blitz_overrun(enemies, pw)` | def | Ezici guc: toplam DPS, Blitz katinin toplam canini blitz_overrun_s icinde eritiyor mu (kat aninda duser). |
| 508–524 | `make_wave(F, w, density, enemy_speed_mult, execute)` | def | Bir dalganin dusman listesini dalga deseninden uretir (rol acilis katlari uygulanir). |
| 527–603 | `fight(enemies, pw, run, profile, st, F, is_boss, rage, boss_regen, time_cap, harmless)` | def | Doner: ('win'\|'dead'\|'stall', sure, oldurulenler listesi). harmless=True: Blitz, dusmanlar hasar vermez. |
| 606–725 | **§ 6) RUN-ICI SATIN ALMA POLITIKASI (Auto-Upgrade ile ayni mantik: en ucuz once)** | bolum |  |
| 610–612 | `army_cap(st)` | def | Ordu birim tavani. |
| 614–617 | `upgrade_cap(st, profile)` | def | Upgrade seviye tavani (taban + Node + Rebirth basina). |
| 619–621 | `evolve_req(profile, st)` | def | Evolve icin gereken birim sayisi (alt sinirli). |
| 624–688 | `spend(profile, run, st, F)` | def | Otomatik harcama algoritmasi (GDD §5.4): Upgrade, birim, Evolve sirasiyla MonCoin harcar. |
| 691–723 | `fuse_all(profile, run, F)` | def | Uygun tum Fusion tariflerini ucretiyle yapar (ucret = 20 x MonCoinBase(F)). |
| 726–829 | **§ 7) KART TEKLIFI (Godot: CardOffer.gd)** | bolum |  |
| 730–739 | `rarity_weights(profile, st)` | def | Card Luck seviyeleri ve Mythic Awakening ile nadirlik agirliklari. |
| 742–761 | `card_eligible(card, profile, run)` | def | Kart teklif havuzuna girebilir mi (yigin tavani ve gereksinim). |
| 764–786 | `make_offer(profile, run, st, n_choices, rng)` | def | Agirlikli, kopyasiz kart teklifi uretir. |
| 792–802 | `pick_card(offer)` | def | Sim oyuncusunun kart secim politikasi (nadirlik + guc etkisi puani). |
| 805–811 | `pick_card_auto(offer)` | def | Auto-Pick Cards kurali (oyundaki CardOffer.auto_pick ile ayni): en yuksek nadirlik, esitlikte en soldaki. |
| 814–827 | `grant_card_pick(profile, run, st, rng, choose, auto)` | def | Kart teklifi uretip birini secer ve run'a ekler (auto=True: Auto-Pick Cards kurali). |
| 830–1071 | **§ 8) BIR RUN (Godot: RunManager.gd)** | bolum |  |
| 840–841 | `rebirth_mc_mult(profile)` | def |  |
| 843–844 | `rebirth_nc_mult(profile)` | def |  |
| 847–1043 | `do_run(profile, rng, start_floor, verbose)` | def | Tek bir run'i bastan sona oynatir (Prolog, Momentum Climb: Blitz / Cruise / yeni katlar, Boss, olum/kapi). |
| 1046–1069 | `finish_run(profile, run, verbose, rebirth)` | def | Run sonu: NC/Ascension/rekor guncellemesi ve istatistikler. |
| 1072–1171 | **§ 9) NODE / MC / RC SATIN ALMA POLITIKASI** | bolum |  |
| 1075–1077 | `MC_PRIORITY` | sabit |  |
| 1078–1081 | `RC_PRIORITY` | sabit |  |
| 1084–1092 | `node_available(profile, n)` | def | Node satin alinabilir mi (maks seviye, muhur, ust Node). |
| 1095–1144 | `buy_nodes(profile)` | def | Sim oyuncusunun Node alim politikasi (once MC, sonra NC). |
| 1147–1169 | `do_rebirth(profile)` | def | Rebirth: sayac, RC, sifirlamalar ve korunan degerler. |
| 1172–1215 | **§ 10) TAM OYUN SIMULASYONU** | bolum |  |
| 1176–1188 | `simulate(seed, max_hours, stop_after_crown, verbose)` | def | Tek tohumla tam oyun simulasyonu (Crown'a ya da sure sinirina kadar). |
| 1191–1203 | `summarize(prof)` | def | Simulasyon profilinden ozet metrikleri (saatler, Boss basina run, oranlar) cikarir. |

### tools/sim_report.py (102 satır)

_Dondurulmus dengenin simulasyon raporu -> tools/sim_results.json_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 20–28 | `one(seed)` | def |  |
| 31–53 | `endless_probe(seed)` | def | F200 sonrasi: Crown alindiktan sonra ENDLESS_EXTRA_H saat daha oyna; ulasilan kat ve RC. |
| 59–76 | `climb_stats(seeds)` | def | Momentum Climb: Rekor Boss bandina gore yeniden tirmanis (Rekor Boss'un ustune cikis) suresi ve Blitz payi. |

## 4. game/ (Godot projesi)

_Godot projesi henüz oluşturulmadı (`game/project.godot` yok). Oluşunca `.gd` fonksiyonları, sinyalleri, sabitleri ve `.tscn` sahneleri burada otomatik listelenir. Açıklama = fonksiyonun üstündeki `##` yorumu._

## 5. Belge bölümleri

### CLAUDE.md (42 satır)

| Satır | Başlık |
|---|---|
| 6–14 | Belge sistemi |
| 15–21 | Bir şey yapmadan ÖNCE |
| 22–29 | Bir şey yaptıktan SONRA |
| 30–38 | Kesin kurallar |
| 39–42 | Ortam |

### docs/TECHNICAL.md (523 satır)

| Satır | Başlık |
|---|---|
| 14–40 | 0. Hızlı bakış |
| 41–70 | 1. Depo düzeni |
| 71–127 | 2. Tek veri kaynağı ve üretim hattı |
| 76–92 | ↳ 2.1. Kim neyi üretir |
| 93–115 | ↳ 2.2. Komutlar |
| 116–127 | ↳ 2.3. Değişiklik türüne göre etki |
| 128–147 | 3. tools/ modülleri |
| 148–295 | 4. Godot mimarisi |
| 153–172 | ↳ 4.1. Proje yerleşimi (`game/` = `res://`) |
| 173–191 | ↳ 4.2. Autoload'lar ve statik sınıflar |
| 192–198 | ↳ 4.3. Savaş döngüsü (sabit 60 Hz) |
| 199–220 | ↳ 4.4. Run durum makinesi (`RunManager`) |
| 221–235 | ↳ 4.5. EventBus sinyalleri |
| 236–247 | ↳ 4.6. Sayılar |
| 248–255 | ↳ 4.7. Kayıt (GDD §14.3) |
| 256–262 | ↳ 4.8. Yerelleştirme (yalnızca İngilizce) |
| 263–274 | ↳ 4.9. Kodlama sırası (GDD §15.7) |
| 275–281 | ↳ 4.10. Görseller: önce yer tutucu, sanat sonra (GDD §13, §18) |
| 282–295 | ↳ 4.11. UI/UX referans tasarımları |
| 296–329 | 5. Formül referansı (Godot `Formulas` ↔ simülatör ↔ test vektörleri) |
| 330–354 | 6. Veri sözleşmeleri (`godot_data` → `res://`) |
| 355–438 | 7. Eylem dizini |
| 360–380 | ↳ 7.1. Veri ve denge (değişiklik her zaman `content.py`'de) |
| 381–393 | ↳ 7.2. Oyun metni (yalnızca İngilizce) |
| 394–418 | ↳ 7.3. Oyun mantığı (referans uygulama → Godot karşılığı) |
| 419–438 | ↳ 7.4. Üretim hattı ve belgeler |
| 439–465 | 8. Kodlama kuralları |
| 466–485 | 9. Test ve doğrulama |
| 468–476 | ↳ 9.1. Python tarafı (şimdi çalışıyor) |
| 477–485 | ↳ 9.2. Godot tarafı (proje kurulunca) |
| 486–513 | 10. Belge bakımı (zorunlu iş akışı) |
| 514–523 | 11. Açık işler |

### GDD & Balance/Majimon_GDD_v2.0.md (3015 satır)

| Satır | Başlık |
|---|---|
| 6–111 | 0. Bu Belge Nasıl Okunur |
| 8–19 | ↳ 0.1. Tek veri kaynağı kuralı |
| 20–87 | ↳ 0.2. Oyun Dili, Kimlikler ve Terimler |
| 88–93 | ↳ 0.3. Formül gösterimi |
| 94–111 | ↳ 0.4. v1.0 → v2.0 özeti |
| 112–161 | 1. Yönetici Özeti ve Oyun Vizyonu |
| 114–117 | ↳ 1.1. Tek Cümlelik Özet |
| 118–131 | ↳ 1.2. Oyun Kimlik Kartı |
| 132–136 | ↳ 1.3. Hedef Kitle ve Oyuncu Fantezisi |
| 137–154 | ↳ 1.4. Tasarım Sütunları |
| 155–161 | ↳ 1.5. Kapsam Dışı Kurallar (Non-Goals) |
| 162–256 | 2. Temel Oynanış Döngüsü ve Oyun Modları |
| 164–171 | ↳ 2.1. Üç Katmanlı Döngü |
| 172–175 | ↳ 2.2. Realm ve "Revive" Felsefesi |
| 176–201 | ↳ 2.3. Dalga, Kat ve Boss Akışı |
| 202–240 | ↳ 2.4. Momentum Climb: Revive, Rekor Boss, Boss Pass ve Blitz |
| 241–247 | ↳ 2.5. Ölüm, Özet Ekranı ve Retreat |
| 248–256 | ↳ 2.6. Oyun Modları |
| 257–531 | 3. Savaş Mekaniği ve Stat Mimarisi |
| 259–277 | ↳ 3.1. Kamera, Konumlandırma ve Hedefleme |
| 278–304 | ↳ 3.2. Düşman Rolleri |
| 305–348 | ↳ 3.3. Düşman Eğrileri |
| 349–379 | ↳ 3.4. Boss, Öfke ve Kontrol Kuralları |
| 380–391 | ↳ 3.5. Ana Karakter (Hayatta Kalma) |
| 392–481 | ↳ 3.6. Stat Birleştirme Kuralı (StatSystem) |
| 482–514 | ↳ 3.7. Hasar Hattı |
| 515–531 | ↳ 3.8. Durum Etkileri |
| 532–885 | 4. Majimon Sistemi: Sınıflar, Evolve ve Elemental Fusion |
| 534–632 | ↳ 4.1. Temel Sınıflar ve Taban Statlar |
| 633–647 | ↳ 4.2. Satın Alma, Öz Birikimi ve Ordu Limiti |
| 648–726 | ↳ 4.3. Evolve (Tier 2) |
| 727–749 | ↳ 4.4. Pasifler |
| 750–789 | ↳ 4.5. Elemental Fusion (Tier 3, Act 2) |
| 790–885 | ↳ 4.6. Fusion Kataloğu (28) |
| 886–990 | 5. Ekonomi, Para Birimleri ve Sayısal Denge Modeli |
| 888–901 | ↳ 5.1. Dört Para Birimi |
| 902–930 | ↳ 5.2. Realm Upgrade Menüsü (MonCoin, run içi) |
| 931–950 | ↳ 5.3. Birim, Evolve ve Fusion Fiyatları |
| 951–980 | ↳ 5.4. Harcama Önceliği ve Otomasyon |
| 981–990 | ↳ 5.5. Matematiksel Omurga (neden bu sayılar) |
| 991–1176 | 6. Normal Node Ağacı (79 Node) |
| 993–1017 | ↳ 6.1. Mimari, Satın Alma ve Respec |
| 1018–1028 | ↳ 6.2. Prolog ve Root |
| 1029–1053 | ↳ 6.3. Fiyat Üretimi (tek formül) |
| 1054–1062 | ↳ 6.4. MutateCoin Bütçesi |
| 1063–1176 | ↳ 6.5. Dal Tabloları |
| 1177–1254 | 7. Rebirth (Prestige) ve Act 2 |
| 1179–1206 | ↳ 7.1. Kapı, Kat Tavanı ve Çarpanlar |
| 1207–1217 | ↳ 7.2. Sıfırlanan ve Korunan |
| 1218–1247 | ↳ 7.3. Rebirth Ağacı (16 RC Node + Crown + Eternal Power) |
| 1248–1254 | ↳ 7.4. Crown of Eternity ve Eternal Power |
| 1255–1302 | 8. Endless Mode (F201–F999) |
| 1257–1282 | ↳ 8.1. Kurallar |
| 1283–1293 | ↳ 8.2. Eternal Ascension (kendi kendini dengeleyen ilerleme) |
| 1294–1302 | ↳ 8.3. Başlangıç Katı ve Sayı Hassasiyeti |
| 1303–1404 | 9. Roguelite Kart Sistemi (42 Kart) |
| 1305–1318 | ↳ 9.1. Ne Zaman Kart Gelir |
| 1319–1332 | ↳ 9.2. Nadirlik |
| 1333–1349 | ↳ 9.3. Teklif Algoritması (Godot: `CardOffer.gd`) |
| 1350–1357 | ↳ 9.4. Kart Etkisinin Hesaba Girişi |
| 1358–1404 | ↳ 9.5. Kart Havuzu |
| 1405–1704 | 10. Dünya, 20 Bölge ve Bestiary |
| 1407–1416 | ↳ 10.1. Element Avantaj Döngüsü |
| 1417–1443 | ↳ 10.2. Bölge ve Boss Verisi (oyun verisi: `regions.json`) |
| 1444–1494 | ↳ 10.3. Harita Yapısı |
| 1495–1598 | ↳ 10.4. Act 1 Yaratık Kataloğu (50 Monster) |
| 1599–1704 | ↳ 10.5. Act 2 Yaratık Kataloğu (50 Monster) |
| 1705–1750 | 11. Hikaye, Anlatım ve Karakterler |
| 1707–1714 | ↳ 11.1. Dünya ve Ana Çatışma |
| 1715–1719 | ↳ 11.2. Ana Karakter ve Yoldaş: LunaMon |
| 1720–1734 | ↳ 11.3. İki Perdelik Hikaye Akışı ve Sürprizler |
| 1735–1750 | ↳ 11.4. v2.0 Anlatım Eklemeleri |
| 1751–1859 | 12. UI / UX, Kontroller ve FTUE |
| 1755–1775 | ↳ 12.1. Ekran Akış Haritası |
| 1776–1796 | ↳ 12.2. Realm HUD ve Panel Yerleşimi |
| 1797–1809 | ↳ 12.2.1. Arayüz Stili (karar, 7 Aralık 2026) |
| 1810–1835 | ↳ 12.3. Kontroller, Kısayollar ve QoL |
| 1836–1854 | ↳ 12.4. İlk Kullanıcı Deneyimi (FTUE) |
| 1855–1859 | ↳ 12.5. Demo ve Test Kayıtları |
| 1860–1912 | 13. Görsel Sanat Yönü ve Ses Tasarımı |
| 1867–1893 | ↳ 13.1. 2D Pixel Art Standartları |
| 1894–1904 | ↳ 13.2. Animasyon ve VFX |
| 1905–1912 | ↳ 13.3. Müzik ve Ses |
| 1913–2035 | 14. Teknik Mimari, Kayıt ve Steam |
| 1915–1933 | ↳ 14.1. Motor ve Proje Yapısı |
| 1934–1946 | ↳ 14.2. Autoload'lar (Global Tekiller) ve Statik Sınıflar |
| 1947–1995 | ↳ 14.3. Kayıt Sistemi |
| 1996–2010 | ↳ 14.4. Sayı Hassasiyeti ve Biçim |
| 2011–2017 | ↳ 14.5. Performans |
| 2018–2035 | ↳ 14.6. Steam ve Yerelleştirme |
| 2036–2285 | 15. Godot Uygulama Rehberi |
| 2040–2063 | ↳ 15.1. Veri Dosyaları (`res://data/`) |
| 2064–2153 | ↳ 15.2. Çekirdek Formüller (`Formulas.gd`) |
| 2154–2204 | ↳ 15.3. StatSystem |
| 2205–2222 | ↳ 15.4. Savaş Döngüsü (sabit 60 Hz) |
| 2223–2247 | ↳ 15.5. Run Akışı (`RunManager` durum makinesi) |
| 2248–2273 | ↳ 15.6. Prototip Ölçümleri ve Kabul Testleri |
| 2274–2285 | ↳ 15.7. Önerilen Kodlama Sırası |
| 2286–2422 | 16. Simülasyon Doğrulaması |
| 2288–2301 | ↳ 16.1. Yöntem |
| 2302–2319 | ↳ 16.2. Kabul Ölçütleri |
| 2320–2369 | ↳ 16.3. Boss Başına Run Sayısı |
| 2370–2387 | ↳ 16.4. Rebirth Döngüleri |
| 2388–2404 | ↳ 16.5. Endless İlerlemesi (tohum 1) |
| 2405–2413 | ↳ 16.6. Zaman Düğmeleri (akışı değiştirmeden süre ayarı) |
| 2414–2422 | ↳ 16.7. Bilinen Yaklaşımlar |
| 2423–2463 | 17. v1.0 İncelemesinin Karşılanması |
| 2464–2510 | 18. Karar Kaydı |
| 2466–2483 | ↳ 18.1. Kullanıcı Kararları (7 Aralık 2026) |
| 2484–2510 | ↳ 18.2. Tasarım Varsayılanları (bu belgeyle karara bağlandı) |
| 2511–2547 | 19. Üretim Yol Haritası ve Sürüm Geçmişi |
| 2513–2530 | ↳ 19.1. Üretim Aşamaları |
| 2531–2538 | ↳ 19.2. Çıkış Sonrası Genişletme |
| 2539–2547 | ↳ 19.3. Belge Sürüm Geçmişi |
| 2548–2566 | 20. Kaynaklar |
| 2567–3015 | 21. Ek: Oyun İçi İngilizce Metin Kataloğu |
| 2571–2728 | ↳ 21.1. Arayüz Metinleri (`ui.*`, 153 anahtar) |
| 2729–2751 | ↳ 21.2. Hikâye Altyazıları (`story.*`, 18 anahtar) |
| 2752–2835 | ↳ 21.3. Node Açıklamaları (`node.<id>.desc`) |
| 2836–2858 | ↳ 21.4. Rebirth Node Açıklamaları (`rb.<id>.desc`) |
| 2859–2905 | ↳ 21.5. Kart Açıklamaları (`card.<id>.desc`) |
| 2906–2943 | ↳ 21.6. Steam Başarımları (31) |
| 2944–3015 | ↳ 21.7. Diğer Oyun Metinleri |

### tools/gdd_src (GDD v2 kaynakları → bölüm)

| Kaynak | Satır | İlk başlık |
|---|---|---|
| `tools/gdd_src/00_belge.md` | 58 | MAJIMON — Game Design Document v2.0 (Final) |
| `tools/gdd_src/01_vizyon.md` | 35 | 1. Yönetici Özeti ve Oyun Vizyonu |
| `tools/gdd_src/02_dongu.md` | 82 | 2. Temel Oynanış Döngüsü ve Oyun Modları |
| `tools/gdd_src/03_savas.md` | 139 | 3. Savaş Mekaniği ve Stat Mimarisi |
| `tools/gdd_src/04_majimon.md` | 82 | 4. Majimon Sistemi: Sınıflar, Evolve ve Elemental Fusion |
| `tools/gdd_src/05_ekonomi.md` | 76 | 5. Ekonomi, Para Birimleri ve Sayısal Denge Modeli |
| `tools/gdd_src/06_node.md` | 93 | 6. Normal Node Ağacı (79 Node) |
| `tools/gdd_src/07_rebirth.md` | 46 | 7. Rebirth (Prestige) ve Act 2 |
| `tools/gdd_src/08_endless.md` | 47 | 8. Endless Mode (F201–F999) |
| `tools/gdd_src/09_kartlar.md` | 51 | 9. Roguelite Kart Sistemi (42 Kart) |
| `tools/gdd_src/10_dunya.md` | 27 | 10. Dünya, 20 Bölge ve Bestiary |
| `tools/gdd_src/11_hikaye.md` | 29 | 11. Hikaye, Anlatım ve Karakterler |
| `tools/gdd_src/12_ui.md` | 89 | 12. UI / UX, Kontroller ve FTUE |
| `tools/gdd_src/13_sanat.md` | 39 | 13. Görsel Sanat Yönü ve Ses Tasarımı |
| `tools/gdd_src/14_teknik.md` | 118 | 14. Teknik Mimari, Kayıt ve Steam |
| `tools/gdd_src/15_godot.md` | 249 | 15. Godot Uygulama Rehberi |
| `tools/gdd_src/16_sim.md` | 53 | 16. Simülasyon Doğrulaması |
| `tools/gdd_src/17_inceleme.md` | 40 | 17. v1.0 İncelemesinin Karşılanması |
| `tools/gdd_src/18_kararlar.md` | 46 | 18. Karar Kaydı |
| `tools/gdd_src/19_yol.md` | 26 | 19. Üretim Yol Haritası ve Sürüm Geçmişi |
| `tools/gdd_src/20_kaynak.md` | 18 | 20. Kaynaklar |
| `tools/gdd_src/21_metinler.md` | 33 | 21. Ek: Oyun İçi İngilizce Metin Kataloğu |

## 6. godot_data (üretilir: `tools/export_json.py`)

| Dosya | Bayt | Yapı |
|---|---|---|
| `godot_data/README.md` | 1766 | açıklama |
| `godot_data/achievements.json` | 3287 | liste, 31 kayıt |
| `godot_data/boss_abilities.json` | 616 | nesne, 10 anahtar: heavy_strike, multi_strike, projectile_volley, armor_stance, regen, breath_cone, … |
| `godot_data/cards.json` | 9453 | nesne, 7 anahtar: rarities, rarity_weights, luck1_delta, luck2_delta, mythic_awakening_mult, rarity_colors, … |
| `godot_data/classes.json` | 6599 | liste, 9 kayıt |
| `godot_data/enemy_roles.json` | 986 | nesne, 3 anahtar: roles, wave_pattern, role_unlock_floor |
| `godot_data/fusions.json` | 3660 | liste, 28 kayıt |
| `godot_data/nodes.json` | 32357 | liste, 79 kayıt |
| `godot_data/params.json` | 3008 | nesne, 103 anahtar: version, language, waves_per_floor, boss_every, milestone_every, act1_last_floor, … |
| `godot_data/passives.json` | 454 | nesne, 8 anahtar: fire, water, earth, air, light, void, … |
| `godot_data/rebirth_nodes.json` | 3215 | liste, 18 kayıt |
| `godot_data/regions.json` | 10199 | liste, 20 kayıt |
| `godot_data/stats.json` | 4142 | nesne, 74 anahtar: mouse_dmg_pct, majimon_dmg_pct, class_dmg_pct, class_speed_pct, speed_all_pct, dmg_all_pct, … |
| `godot_data/test_vectors.json` | 77085 | nesne, 4 anahtar: version, tolerance_rel, note, vectors |
| `godot_data/upgrade_lines.json` | 238 | nesne, 4 anahtar: mouse_attack, hero_vitality, class_power, passive |
| `godot_data/i18n/strings.csv` | 38129 | CSV, 870 satır (başlık dahil) |

