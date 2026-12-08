# Majimon — Kod ve Belge Haritası

> **OTOMATİK ÜRETİLİR — elle düzenleme.** Üretici: `python3 tools/build_map.py` (Claude Code hook'u her Edit/Write sonrası otomatik çalıştırır). Satır aralıkları dosyaların şu anki hâlidir.
> Bir sembolü okumak için yalnızca o aralığı oku: `Read(dosya, offset=başlangıç, limit=son-başlangıç+1)`.
> Arama: bu dosyada `grep` ile ad/açıklama ara (ör. `grep -n "Node fiyat" docs/CODE_MAP.md`).

İçindekiler: 1. Eylem dizini · 2. Dosyalar · 3. tools/ sembolleri · 4. game/ (Godot) · 5. Belge bölümleri · 6. godot_data

## 1. Eylem dizini (docs/TECHNICAL.md §7'den çözülür)

| Eylem | Kod → satır aralığı |
|---|---|
| Global denge parametresi | `tools/content.py::PARAMS` 20–224 |
| Düşman rolleri ve dalga deseni | `tools/content.py::ENEMY_ROLES` 229–236 · `tools/content.py::WAVE_PATTERN` 239–239 · `tools/content.py::ROLE_UNLOCK_FLOOR` 241–241 |
| Sınıf statları (9 sınıf + Evolved) | `tools/content.py::CLASSES` 249–322 |
| Pasifler | `tools/content.py::PASSIVES` 328–337 |
| Realm Upgrade satırları | `tools/content.py::UPGRADE_LINES` 340–345 |
| Node ekle/değiştir (79 Node) | `tools/content.py::NODES` 363–544 · `tools/content.py::N` 355–359 |
| Node fiyat üretimi | `tools/content.py::NODE_TF` 562–576 · `tools/content.py::node_cost_from_tf` 593–594 · `tools/content.py::apply_level_costs` 606–637 · `tools/content.py::round_price` 548–556 |
| Node seviye hedef katlarını yeniden dağıt | `tools/calibrate.py::calibrate` 67–115 |
| Node ağacı ekran konumu | `tools/content.py::node_grid_pos` 644–659 |
| Rebirth ağacı | `tools/content.py::REBIRTH_NODES` 665–717 |
| Kart ekle/değiştir | `tools/content.py::CARDS` 736–785 · `tools/content.py::C` 731–733 |
| Kart nadirlik ağırlıkları | `tools/content.py::RARITY_BASE_WEIGHTS` 724–724 · `tools/content.py::CARD_LUCK_1_DELTA` 725–725 · `tools/content.py::CARD_LUCK_2_DELTA` 726–726 · `tools/content.py::MYTHIC_AWAKENING_MYTHIC_WEIGHT_MULT` 727–727 |
| Fusion tarifleri | `tools/content.py::FUSIONS` 791–820 |
| Bölge, canavar, Boss kiti | `tools/content.py::REGIONS` 826–887 · `tools/content.py::BOSS_ABILITIES` 890–901 |
| Yeni stat tanımı | `tools/content.py::STAT_DEFS` 928–1010 |
| Pacing kabul hedefleri | `tools/content.py::TARGETS` 906–916 |
| Arayüz metni ekle/değiştir | `tools/content.py::UI_STRINGS` 1073–1353 |
| Hikâye metni | `tools/content.py::STORY_STRINGS` 1356–1375 |
| Metin anahtarlarının tam listesi | `tools/content.py::game_strings` 1431–1486 |
| Başarım ekle | `tools/content.py::ACHIEVEMENTS` 1379–1411 |
| İzinli ASCII dışı semboller | `tools/content.py::EN_ALLOWED_NON_ASCII` 1021–1021 |
| Tasarım terimi → İngilizce terim | `tools/content.py::GLOSSARY` 1414–1428 |
| Dil doğrulaması (export) | `tools/export_json.py::§1)` 43–158 |
| Dil denetimi (crosscheck) | `tools/crosscheck.py::§5)` 239–318 · `tools/crosscheck.py::bad_chars` 246–247 |
| Düşman HP/hasar eğrisi | `tools/sim.py::hp_base` 34–36 · `tools/sim.py::dmg_base` 38–43 · `tools/sim.py::enemy_floor` 28–32 |
| Mouse vuruşu, Hero canı, öfke (Godot) | `tools/sim.py::fight` 552–660 · `tools/sim.py::compute_power` 378–513 · `game/autoload/run_manager.gd::_mouse_tick` 206–238 · `game/autoload/run_manager.gd::_hero_tick` 373–387 · `game/autoload/run_manager.gd::rage_mult` 390–399 · `game/autoload/run_manager.gd::regen_per_s` 367–370 · `game/autoload/run_manager.gd::damage_reduction` 402–404 |
| Boss HP ve coin çarpanı | `tools/sim.py::boss_hp` 91–94 · `tools/sim.py::boss_coin_mult` 96–98 |
| MonCoin/NodeCoin düşümü | `tools/sim.py::moncoin_base` 45–47 · `tools/sim.py::nodecoin_base` 49–52 · `tools/sim.py::floor_coin_units` 126–138 |
| Auto-Pick Cards Node'u ve Realm Auto şeridi | `tools/content.py::NODES` 363–544 · `tools/sim.py::pick_card_auto` 858–864 · `tools/sim.py::grant_card_pick` 867–880 · `tools/sim.py::do_run` 906–1107 · `game/autoload/run_manager.gd::auto_pick_cards` 736–744 · `game/scripts/systems/card_offer.gd::auto_pick` 122–128 · `game/scenes/ui/right_panel.gd::_build_auto_strip` 506–537 |
| Kart hakkı (her 10 kat), Select Card, seçim, Double Card, Reroll | `tools/content.py::PARAMS` 20–224 · `tools/sim.py::do_run` 906–1107 · `tools/sim.py::grant_card_pick` 867–880 · `game/autoload/run_manager.gd::card_offer` 684–695 · `game/autoload/run_manager.gd::pick_card` 698–723 · `game/autoload/run_manager.gd::reroll_cards` 726–733 · `game/scenes/ui/card_picker.gd::_show` 105–137 · `game/scenes/ui/hud.gd::_build_select_card` 211–268 · `game/scenes/realm/realm.gd::open_cards` 54–68 |
| Kart mekanikleri (gerçek etki; sim simvalue) | `tools/content.py::CARDS` 736–785 · `tools/sim.py::build_stats` 331–365 · `game/scripts/combat/combat_sim.gd::cond_mult` 158–169 · `game/scripts/combat/combat_sim.gd::spread_burn` 265–282 · `game/scripts/combat/army.gd::card_fx` 140–156 · `game/autoload/run_manager.gd::_card_mods` 294–310 · `game/autoload/run_manager.gd::_chain_strike` 241–259 · `game/autoload/run_manager.gd::_card_tick` 262–273 |
| Region Boss kiti (yetenekler, hasar bütçesi, Phase 2, mermiler) | `tools/content.py::BOSS_ABILITIES` 890–901 · `tools/sim.py::fight` 552–660 · `game/scripts/combat/boss_ai.gd::tick` 58–82 · `game/scripts/combat/boss_ai.gd::_use` 101–130 · `game/scripts/combat/boss_ai.gd::budget` 90–98 · `game/scripts/combat/boss_ai.gd::mouse_hit` 173–185 · `game/autoload/run_manager.gd::_boss_kit_tick` 190–203 |
| Momentum Climb (Rekor Boss, Blitz, Cruise, Boss Pass) | `tools/sim.py::Profile.record_boss` 196–198 · `tools/sim.py::blitz_last_floor` 149–151 · `tools/sim.py::blitz_overrun` 527–530 · `tools/sim.py::army_total_dps` 522–524 · `tools/sim.py::trail_waves` 154–157 · `tools/sim.py::trail_coin_scale` 160–164 · `tools/sim.py::do_run` 906–1107 |
| Upgrade eğrisi, fiyatı ve tavanı | `tools/sim.py::upg_dmg_mult` 100–102 · `tools/sim.py::upg_hp_mult` 104–106 · `tools/sim.py::upg_passive_mult` 108–110 · `tools/sim.py::upgrade_cost` 112–114 · `tools/sim.py::upgrade_cap` 668–671 |
| Birim fiyatı (sınırsız ordu, k² freni, Recruiter indirimi), Evolve şartı | `tools/sim.py::unit_cost` 116–118 · `tools/sim.py::evolve_req` 673–675 · `tools/sim.py::spend` 678–741 · `game/scripts/systems/spending.gd::unit_price` 73–75 · `game/scripts/systems/spending.gd::can_recruit` 78–80 |
| Stat birleştirme ve pasifler | `tools/sim.py::Stats` 265–296 · `tools/sim.py::is_pct` 260–262 · `tools/sim.py::build_stats` 331–365 · `game/autoload/stat_system.gd::rebuild` 8–26 · `game/autoload/stat_system.gd::_add_passives` 29–45 |
| Ordu gücü ve kritik | `tools/sim.py::compute_power` 378–513 · `tools/sim.py::crit_factor` 372–375 · `game/scripts/combat/army.gd::form_list` 32–69 · `game/scripts/combat/army.gd::expected` 179–234 |
| Ordu saldırısı, hedefleme, element etkileri | `tools/sim.py::fight` 552–660 · `game/scripts/combat/army.gd::tick` 237–283 · `game/scripts/combat/army.gd::_attack` 324–379 · `game/scripts/combat/army.gd::volley_shares` 396–407 · `game/scripts/combat/army.gd::_on_hit` 410–414 · `game/scripts/combat/combat_sim.gd::control` 181–198 · `game/scripts/combat/combat_sim.gd::status_tick` 201–247 |
| Dalga üretimi | `tools/sim.py::make_wave` 533–549 |
| Savaş adımı (dalga/Boss, öfke, ölüm) | `tools/sim.py::fight` 552–660 |
| Otomatik harcama (Auto-Upgrade) | `tools/sim.py::spend` 678–741 · `game/scripts/systems/spending.gd::auto_spend` 140–154 · `game/scripts/systems/spending.gd::buy_unit` 83–95 · `game/scripts/systems/spending.gd::evolve` 113–131 |
| Fusion yapma, ücret, otomatik sıra | `tools/sim.py::fuse_all` 744–776 · `tools/sim.py::fusion_fee` 54–56 · `game/scripts/systems/fusion_table.gd::fuse` 45–72 · `game/scripts/systems/fusion_table.gd::auto_choice` 75–100 · `game/scripts/systems/fusion_table.gd::auto_fuse` 112–122 · `game/scripts/systems/formulas.gd::fusion_fee` 195–197 |
| Fusion gücü ve element vuruşları | `tools/sim.py::compute_power` 378–513 · `game/scripts/combat/army.gd::_fusion_form` 72–111 · `game/scripts/combat/army.gd::_element_hit` 417–464 · `game/scripts/combat/army.gd::_element_skill` 474–494 |
| Fusion Reserve kumbarası, Excluded Classes | `game/autoload/run_manager.gd::_pay` 346–364 · `game/scripts/systems/spending.gd::spendable` 134–137 · `game/scripts/systems/spending.gd::_buy_loop` 157–196 · `game/autoload/profile.gd::toggle_exclude` 414–421 |
| Fusion sekmesi (masa, koleksiyon, favoriler) | `game/scenes/ui/fusion_page.gd::refresh` 660–670 · `game/autoload/profile.gd::discover_fusion` 391–397 · `game/autoload/profile.gd::toggle_favorite` 400–406 |
| Rebirth (sıfırlama, Remembered Path, RC) ve RC ağacı | `tools/sim.py::do_rebirth` 1211–1233 · `tools/sim.py::remembered_path_floor` 58–60 · `tools/sim.py::boss_mutatecoin` 893–896 · `game/autoload/profile.gd::do_rebirth` 438–467 · `game/autoload/profile.gd::rebirth_ready` 431–435 · `game/autoload/profile.gd::can_buy_rb` 478–490 · `game/autoload/profile.gd::buy_rb` 493–511 · `game/autoload/profile.gd::take_relic` 514–520 · `game/scenes/ui/rebirth_screen.gd::_layout` 251–279 |
| Endless: Ascension yükü, Endless RC eşikleri, F999, esneyen tavanlar | `tools/sim.py::endless_rc_gain` 62–67 · `tools/sim.py::asc_charge` 69–72 · `tools/sim.py::endless_cap_bonus` 74–76 · `tools/sim.py::do_run` 906–1107 · `tools/sim.py::finish_run` 1110–1133 · `game/autoload/run_manager.gd::_on_boss_killed` 569–607 · `game/autoload/run_manager.gd::_boss_pass` 555–566 · `game/autoload/run_manager.gd::_end` 659–676 · `game/autoload/run_manager.gd::damage_reduction` 402–404 · `game/autoload/run_manager.gd::regen_per_s` 367–370 · `game/scripts/systems/spending.gd::level_cap` 9–11 · `game/scripts/systems/formulas.gd::enemy_floor` 11–17 |
| Ascension ekranı, Endless düğmesi, Eternal paleti | `game/scenes/ui/ascension_screen.gd::_build_progress` 129–182 · `game/scenes/ui/ascension_screen.gd::_build_thresholds` 185–203 · `game/scenes/main.gd::show_ascension` 273–275 · `game/scripts/systems/visuals.gd::region_color` 79–84 |
| Geç oyun test profilleri (R1, R5/F150, Crown/F201) | `game/scripts/systems/dev_saves.gd::apply` 10–38 · `game/scripts/systems/dev_saves.gd::climb_nodecoin` 41–50 |
| Başarımlar: koşullar, açılma, bildirim, Steam | `tools/content.py::ACHIEVEMENTS` 1379–1411 · `game/scripts/systems/achievement_system.gd::met` 26–36 · `game/scripts/systems/achievement_system.gd::counter` 39–78 · `game/scripts/systems/achievement_system.gd::unlock_new` 98–110 · `game/autoload/steam_bridge.gd::queue_check` 38–43 · `game/autoload/steam_bridge.gd::sync_all` 62–70 · `game/scenes/ui/achievement_toast.gd::_next` 61–80 |
| Geliştirici menüsü (F12) | `game/scenes/ui/dev_menu.gd::_ready` 12–38 · `game/scenes/main.gd::toggle_dev_menu` 229–238 |
| Kapı / Crown ekran akışı, ara sahneler | `game/scenes/main.gd::_on_run_ended` 241–259 · `game/scenes/main.gd::_play_cutscene` 262–270 · `game/scenes/main.gd::show_rebirth` 278–280 · `game/autoload/run_manager.gd::_on_boss_killed` 569–607 |
| Auto-Node Architect (şablonu doldurma) | `game/autoload/profile.gd::fill_template` 523–546 · `game/autoload/run_manager.gd::_end` 659–676 |
| Kart teklifi | `tools/sim.py::rarity_weights` 783–792 · `tools/sim.py::card_eligible` 795–814 · `tools/sim.py::make_offer` 817–839 · `game/scripts/systems/card_offer.gd::rarity_weights` 12–23 · `game/scripts/systems/card_offer.gd::eligible` 31–52 · `game/scripts/systems/card_offer.gd::generate` 60–94 |
| Run akışı ve run sonu | `tools/sim.py::do_run` 906–1107 · `tools/sim.py::finish_run` 1110–1133 |
| Rebirth kapısı ve kat tavanı | `tools/sim.py::Profile.gate_floor` 210–212 · `tools/sim.py::Profile.max_floor` 204–208 · `game/scripts/systems/formulas.gd::gate_floor` 234–237 · `game/scripts/systems/formulas.gd::max_floor` 240–245 |
| Node satın alınabilirlik (seviye, mühür, üst Node) | `tools/sim.py::node_available` 1148–1156 |
| Sınıf/Evolve/pasif kilidi | `tools/sim.py::class_unlocked` 312–316 · `tools/sim.py::evolve_unlocked` 319–323 · `tools/sim.py::passive_active` 326–328 · `game/autoload/profile.gd::class_unlocked` 272–274 · `game/autoload/profile.gd::evolve_unlocked` 277–279 · `game/autoload/profile.gd::passive_active` 282–284 |
| Sağ panel (Upgrade satırları, MajiMon sekmesi) | `game/scenes/ui/right_panel.gd::_sync_upgrade_rows` 190–217 · `game/scenes/ui/right_panel.gd::_make_card` 364–425 |
| Kayıt (atomik yazma, .bak, göç, profil yuvaları) | `game/autoload/save_manager.gd::write_slot` 56–72 · `game/autoload/save_manager.gd::read_slot` 75–87 · `game/autoload/save_manager.gd::migrate` 90–96 · `game/autoload/save_manager.gd::load_slot` 99–111 · `game/autoload/save_manager.gd::request_save` 27–32 · `game/autoload/profile.gd::to_dict` 132–152 · `game/autoload/profile.gd::from_dict` 155–236 |
| Kat başından devam, NC koruması, kart hakkı tekrarı | `game/autoload/run_manager.gd::resume` 81–98 · `game/autoload/run_manager.gd::save_dict` 101–109 · `game/autoload/run_manager.gd::_begin_floor` 434–461 · `game/autoload/run_manager.gd::_pay` 346–364 · `game/scripts/systems/run_state.gd::pack` 104–110 · `game/scripts/systems/run_state.gd::unpack` 113–144 |
| Node şablonları (5 yuva, respec + en ucuzdan yeniden alım) | `game/autoload/profile.gd::save_template` 239–242 · `game/autoload/profile.gd::apply_template` 245–251 · `game/scenes/ui/node_tree_screen.gd::_build_templates` 357–403 |
| FTUE ipuçları (ui.hint., profil başına bir kez) | `game/autoload/profile.gd::hint_once` 118–124 · `game/scenes/ui/hint_bubble.gd::show_once` 34–41 · `game/scenes/ui/hud.gd::_ftue` 377–399 |
| Ayarlar ekranı, tuş atama, ayarların uygulanması | `game/scenes/ui/settings_screen.gd::_build` 34–62 · `game/scenes/ui/settings_screen.gd::_input` 276–287 · `game/scripts/systems/game_settings.gd::apply_all` 17–22 · `game/scripts/systems/game_settings.gd::rebind` 88–100 · `game/scripts/systems/game_settings.gd::pressed` 110–112 · `game/scenes/main.gd::open_settings` 180–193 |
| Pause katmanı ve menüye dönüş | `game/scenes/ui/pause_menu.gd::_ready` 10–54 · `game/scenes/realm/realm.gd::_process` 71–86 · `game/scenes/main.gd::quit_to_menu` 204–210 · `game/autoload/run_manager.gd::suspend` 112–117 |
| Ana Menü: Continue, profil seçici, kahraman adı | `game/scenes/ui/main_menu.gd::_build_slots` 124–173 · `game/scenes/main.gd::revive` 160–169 · `game/scenes/main.gd::_select_profile` 172–177 |
| Tam oyun simülasyonu | `tools/sim.py::simulate` 1240–1252 · `tools/sim.py::summarize` 1255–1267 |
| Simülasyon raporu | `tools/sim_report.py::one` 20–28 · `tools/sim_report.py::endless_probe` 31–53 · `tools/sim_report.py::climb_stats` 59–76 |
| GDD'ye tablo yer tutucusu ekle | `tools/build_gdd.py::TABLES` 548–558 · `tools/build_gdd.py::fill` 564–582 |
| GDD bölümlerini birleştir | `tools/build_gdd.py::build_md` 585–593 |
| GDD sayı biçimi (oyunla aynı) | `tools/build_gdd.py::num` 32–55 |
| Markdown → Word blokları | `tools/build_gdd.py::md_to_blocks` 630–686 · `tools/md2docx.js::makeTable` 56–80 |
| Excel sayfaları | `tools/build_excel.py::SHEETS_DOC` 160–176 · `tools/build_excel.py::sheet` 62–67 |
| Excel formül önbelleği | `tools/build_excel.py::inject_cached_values` 971–1035 |
| Excel oyun metinleri sayfası | `tools/build_excel.py::§15)` 924–1038 |
| JSON dosyası ekle | `tools/export_json.py::§2)` 159–230 · `tools/export_json.py::dump` 166–171 |
| Test vektörü ekle | `tools/export_json.py::§3)` 231–443 · `tools/export_json.py::tv` 237–240 |
| Çapraz kontrol ekle | `tools/crosscheck.py::ok` 33–34 |
| Kod haritası (tarayıcılar, referans çözümü) | `tools/build_map.py::scan_python` 109–161 · `tools/build_map.py::scan_gd` 217–248 · `tools/build_map.py::resolve_refs` 308–347 |

## 2. Dosyalar

| Dosya | Satır | Görev |
|---|---|---|
| `tools/analyze.py` | 70 | Simulasyon raporu: pacing hedeflerini kontrol eder. Kullanim: python analyze.py [seed ...] |
| `tools/build_excel.py` | 1038 | build_excel.py — content.py + sim_results.json → "GDD & Balance/Majimon_Balance_v2.0.xlsx" |
| `tools/build_gdd.py` | 698 | GDD v2.0 ureticisi. |
| `tools/build_map.py` | 525 | build_map.py — Proje haritasi ureticisi: docs/CODE_MAP.md (yalnizca Python standart kutuphanesi). |
| `tools/calibrate.py` | 122 | Node seviyelerinin hedef katlarini (tf) GUC KATKISINA gore otomatik dagitir. |
| `tools/content.py` | 1486 | MAJIMON — TEK VERI KAYNAGI (Single Source of Truth) |
| `tools/crosscheck.py` | 335 | crosscheck.py — GDD (md/docx) ↔ Balance Excel ↔ godot_data JSON çapraz denetimi + "oyun yalnızca İngilizce" kuralı. |
| `tools/export_json.py` | 512 | export_json.py — content.py → godot_data/*.json (+ test_vectors.json, achievements.json, i18n/strings.csv) |
| `tools/md2docx.js` | 219 | tools/md2docx.js — gdd_blocks.json → "GDD & Balance/Majimon_GDD_v2.0.docx" |
| `tools/sim.py` | 1279 | MAJIMON denge simulatoru (referans uygulama). |
| `tools/sim_report.py` | 102 | Dondurulmus dengenin simulasyon raporu -> tools/sim_results.json |
| `game/autoload/event_bus.gd` | 60 | extends Node — Global signal hub: game logic emits, UI listens. Holds no state. |
| `game/autoload/game_data.gd` | 125 | extends Node — Read-only game data loaded once from res://data/*.json (generated by tools/export_json.py). |
| `game/autoload/profile.gd` | 554 | extends Node — Persistent player state (GDD 14.3); the single source of truth outside a run. SaveManager writes it. |
| `game/autoload/rng.gd` | 25 | extends Node — The only sources of randomness: combat, card offers and Twin Evolution. |
| `game/autoload/run_manager.gd` | 776 | extends Node — Run state machine and fixed-step combat loop (GDD 2.3, 15.4, 15.5). |
| `game/autoload/save_manager.gd` | 143 | extends Node — Save files (GDD 14.3): one JSON per profile slot, atomic write (.tmp -> .bak -> .json), .bak fallback, version migratio… |
| `game/autoload/stat_system.gd` | 85 | extends Node — Stat aggregation (GDD 3.6 / 15.3): pct stats add within a source and multiply across sources. |
| `game/autoload/steam_bridge.gd` | 70 | extends Node — Steamworks wrapper (GDD 14.6): uses GodotSteam when its "Steam" singleton exists and Steam starts; otherwise it is |
| `game/scenes/main.gd` | 330 | extends Control — Root scene: switches between Main Menu, Realm, Summary, cutscenes, Node Tree and Rebirth; Settings opens over any |
| `game/scenes/main.tscn` | 10 | kök: Main (Control) · 1 node · script: res://scenes/main.gd |
| `game/scenes/realm/realm.gd` | 102 | extends Control — Realm screen: the world fills the field (left 900 px) under a floating HUD; right purchase panel (380 px). |
| `game/scenes/realm/world_view.gd` | 269 | extends Node2D — Draws the world (fills the Realm field) with placeholder shapes and forwards mouse input to RunManager. |
| `game/scenes/ui/achievement_toast.gd` | 80 | extends CanvasLayer — Achievement toast (GDD 14.6): a card slides in at the top of any screen when an achievement unlocks; several |
| `game/scenes/ui/ascension_screen.gd` | 244 | extends Control — Eternal Ascension screen (GDD 8, 12.1; UI reference Ascension): Endless level, record, enemy shift, Endless RC |
| `game/scenes/ui/card_picker.gd` | 269 | extends Control — Card Pick layer (UI reference 07, GDD 9.1 / 12.1): opened from Select Card over the Realm; the game waits while open. |
| `game/scenes/ui/cutscene.gd` | 163 | extends Control — Panel cutscene (Prologue "Realm Collapse", GDD 6.2/11, UI reference): cards revealed one by one; click/Space next, Skip. |
| `game/scenes/ui/dev_menu.gd` | 75 | extends CanvasLayer — Developer menu (GDD 12.5, 14.6): F12 in debug builds only. Loads the late-game test profiles, adds currencies and |
| `game/scenes/ui/fusion_page.gd` | 670 | extends Control — Fusion tab of the right panel (GDD 4.5, 5.4, 12.2; UI reference RealmFusion): Fusion Table with Inventory and the |
| `game/scenes/ui/hint_bubble.gd` | 59 | class_name HintBubble · extends PanelContainer — One-time FTUE hint (GDD 12.4): a gold bubble with a short line that fades after a few seconds. |
| `game/scenes/ui/hud.gd` | 473 | extends Control — Realm HUD floating over the field (UI reference): floor and wave cards, icon buttons, coin pills, notices, HP card. |
| `game/scenes/ui/main_menu.gd` | 219 | extends Control — Main menu (UI reference): Majimon logo, Revive (no Start/Play, GDD 2.2) or Continue for a saved run (GDD 14.3), |
| `game/scenes/ui/node_tree_screen.gd` | 549 | extends Control — Node Tree screen (GDD 6.1, UI reference): pan/zoom tree from nodes.json grid, detail panel with Buy, free Respec, Reviv… |
| `game/scenes/ui/pause_menu.gd` | 104 | extends Control — Pause overlay (UI reference "Pause"): shown while the run is paused; Resume, Settings, Retreat, Quit to the menu. |
| `game/scenes/ui/rebirth_screen.gd` | 425 | extends Control — Rebirth screen (GDD 7, 12.1; UI reference Rebirth): left card offers the Rebirth after the gate boss (Rebirth / |
| `game/scenes/ui/right_panel.gd` | 661 | extends Panel — Right purchase panel (UI reference): diamond tabs, Upgrade rows (Mouse, Vitality, Majimon Power, Passives), |
| `game/scenes/ui/settings_screen.gd` | 287 | extends Control — Settings screen (GDD 12.3, UI reference "Settings"): Display, Audio and Controls columns; every change is saved at |
| `game/scenes/ui/summary.gd` | 138 | extends Control — Run Summary (GDD 2.5, UI reference): stat tiles, coins earned, hint chips; Upgrade (Node Tree) or Revive. |
| `game/scripts/combat/army.gd` | 494 | class_name Army · extends RefCounted — Majimon army in combat: one shooter per form (base / Evolved) with discrete attacks, skills and status effects (GDD 3.1… |
| `game/scripts/combat/boss_ai.gd` | 219 | class_name BossAI · extends RefCounted — Region Boss kit (GDD 3.4, 10.2): ability timers with the damage budget, Milestone Phase 2, projectiles, summons, regen. |
| `game/scripts/combat/combat_sim.gd` | 338 | class_name CombatSim · extends RefCounted — Logic-only battlefield: enemy records, spawning, movement, hits, status effects and enemy attacks (no nodes, no drawing… |
| `game/scripts/systems/achievement_system.gd` | 118 | class_name AchievementSystem · extends RefCounted — Achievement conditions (GDD 14.6, 21.6): each achievements.json condition is read from the profile and the live run. |
| `game/scripts/systems/card_offer.gd` | 128 | class_name CardOffer · extends RefCounted — Card offers (GDD 9.2-9.3): rarity weights with Card Luck, eligibility on the field, weighted offer without |
| `game/scripts/systems/dev_saves.gd` | 79 | class_name DevSaves · extends RefCounted — Late-game test profiles (GDD 12.5): R1 start, R5 at F150 and Crown at F201, built from the data so they follow |
| `game/scripts/systems/formulas.gd` | 245 | class_name Formulas · extends RefCounted — Core balance formulas; a 1:1 port of tools/sim.py checked by tests/test_vectors.json. |
| `game/scripts/systems/fusion_table.gd` | 122 | class_name FusionTable · extends RefCounted — Elemental Fusion (GDD 4.5, 5.4): recipes, fee, fusing stars and the auto-fusion order (same as sim.fuse_all). |
| `game/scripts/systems/game_settings.gd` | 134 | class_name GameSettings · extends RefCounted — Applies Profile.settings (GDD 12.3): window mode, audio buses, rebindable keys (InputMap actions), number format; |
| `game/scripts/systems/number_format.gd` | 71 | class_name NumberFormat · extends RefCounted — Player-facing number formatting (GDD 12.3 / 14.4): 999, 1.23K ... 1.00Dc, then 1.25e36. |
| `game/scripts/systems/run_state.gd` | 165 | class_name RunState · extends RefCounted — State of one run (lost on death except what Profile already holds). |
| `game/scripts/systems/spending.gd` | 196 | class_name Spending · extends RefCounted — Realm purchases and the single auto-spend algorithm (GDD 5.4): Upgrades, Majimon units and Evolve. |
| `game/scripts/systems/visuals.gd` | 169 | class_name Visuals · extends RefCounted — Placeholder visuals (GDD 13): sprite path from data if present, else a coloured shape; sizes do not affect gameplay. |
| `game/tests/run_tests.gd` | 1442 | extends Node — Headless test scene: Formulas vectors, NumberFormat, run loop, army and combat scenarios. Exit code 0 = all passed. |
| `game/tests/run_tests.tscn` | 6 | kök: RunTests (Node) · 1 node · script: res://tests/run_tests.gd |
| `game/ui/ui_icon.gd` | 146 | class_name UiIcon · extends Control — Small vector icon drawn in code (placeholder until icon art exists); kind picks the glyph. |
| `game/ui/theme/ui_theme.gd` | 207 | class_name UiTheme · extends RefCounted — Builds the single UI theme in code from the UI reference kit (TECHNICAL 4.11): colours, Fredoka/Nunito, rounded boxes. |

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

### tools/build_gdd.py (698 satır)

_GDD v2.0 ureticisi._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 26–83 | **§ Sayi bicimleri** | bolum |  |
| 32–55 | `num(x, sig)` | def | Oyunun sayi bicimi (§12.3): <1000 tam/ondalik, sonra K..Dc, sonra bilimsel. |
| 58–67 | `pval(v)` | def |  |
| 70–71 | `pct(v, d)` | def |  |
| 74–81 | `md_table(header, rows)` | def |  |
| 84–116 | **§ Yardimci veri** | bolum |  |
| 97–99 | `class_name(cid)` | def |  |
| 102–114 | `req_tr(req)` | def |  |
| 117–161 | **§ X: skalerler** | bolum |  |
| 120–124 | `endless_first(floor)` | def |  |
| 162–560 | **§ T: tablolar** | bolum |  |
| 165–181 | `T_identity()` | def | TABLES['identity'] girdisi |
| 184–191 | `T_climb()` | def | TABLES['climb'] girdisi |
| 194–201 | `T_climb_zones()` | def | TABLES['climb_zones'] girdisi |
| 204–212 | `T_enemy_roles()` | def | TABLES['enemy_roles'] girdisi |
| 215–221 | `T_wave_pattern()` | def | TABLES['wave_pattern'] girdisi |
| 224–232 | `T_floor_table()` | def | TABLES['floor_table'] girdisi |
| 235–239 | `T_boss_abilities()` | def | TABLES['boss_abilities'] girdisi |
| 242–246 | `T_stats()` | def | TABLES['stats'] girdisi |
| 249–278 | `T_classes()` | def | TABLES['classes'] girdisi |
| 281–287 | `T_passives()` | def | TABLES['passives'] girdisi |
| 290–296 | `T_fusions()` | def | TABLES['fusions'] girdisi |
| 299–304 | `T_upgrade_lines()` | def | TABLES['upgrade_lines'] girdisi |
| 307–312 | `T_upgrade_curve()` | def | TABLES['upgrade_curve'] girdisi |
| 315–319 | `T_unit_cost()` | def | TABLES['unit_cost'] girdisi |
| 322–333 | `T_node_summary()` | def | TABLES['node_summary'] girdisi |
| 336–339 | `eff_tr(n)` | def |  |
| 342–358 | `T_nodes(branches)` | def |  |
| 361–374 | `T_rebirth_gates()` | def | TABLES['rebirth_gates'] girdisi |
| 377–393 | `T_cycles()` | def | TABLES['cycles'] girdisi |
| 396–403 | `T_rebirth_nodes()` | def | TABLES['rebirth_nodes'] girdisi |
| 406–420 | `T_rarity()` | def | TABLES['rarity'] girdisi |
| 423–428 | `T_cards()` | def | TABLES['cards'] girdisi |
| 431–438 | `T_regions()` | def | TABLES['regions'] girdisi |
| 441–443 | `mm(k, f)` | def |  |
| 446–466 | `T_sim_summary()` | def | TABLES['sim_summary'] girdisi |
| 469–484 | `T_boss_runs()` | def | TABLES['boss_runs'] girdisi |
| 487–496 | `T_endless_progress()` | def | TABLES['endless_progress'] girdisi |
| 499–500 | `T_glossary()` | def | TABLES['glossary'] girdisi |
| 503–504 | `T_ui_strings()` | def | TABLES['ui_strings'] girdisi |
| 507–508 | `T_story_strings()` | def | TABLES['story_strings'] girdisi |
| 511–513 | `T_achievements()` | def | TABLES['achievements'] girdisi |
| 516–517 | `T_strings_nodes()` | def | TABLES['strings_nodes'] girdisi |
| 520–521 | `T_strings_rb()` | def | TABLES['strings_rb'] girdisi |
| 524–525 | `T_strings_cards()` | def | TABLES['strings_cards'] girdisi |
| 528–545 | `T_strings_misc()` | def | TABLES['strings_misc'] girdisi |
| 548–558 | `TABLES` | sabit |  |
| 561–595 | **§ Birlestirme** | bolum |  |
| 564–582 | `fill(text)` | def |  |
| 585–593 | `build_md()` | def |  |
| 596–698 | **§ Markdown -> blok JSON (md2docx.js girdisi)** | bolum |  |
| 599–617 | `inline(s)` | def | '**kalin**' ve '`kod`' -> [{t, b, c}] |
| 620–627 | `split_row(line)` | def |  |
| 630–686 | `md_to_blocks(md)` | def |  |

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

### tools/content.py (1486 satır)

_MAJIMON — TEK VERI KAYNAGI (Single Source of Truth)_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 15–15 | `VERSION` | sabit |  |
| 17–225 | **§ 1) GLOBAL PARAMETRELER** | bolum |  |
| 20–224 | `PARAMS` | sabit |  |
| 226–242 | **§ 2) DUSMAN ROLLERI (Ön Sıra, Tank, Arka Sıra, Sürü, Boss)** | bolum |  |
| 229–236 | `ENEMY_ROLES` | sabit |  |
| 239–239 | `WAVE_PATTERN` | sabit | Dalga deseni: wave w (0..9), slot i -> role = WAVE_PATTERN[(w + 3*i) % 10] |
| 241–241 | `ROLE_UNLOCK_FLOOR` | sabit | Rollerin ilk gorulmeye basladigi kat (oyunun cok basinda sadece Ön Sıra gelir) |
| 243–346 | **§ 3) MAJIMON SINIFLARI (9)** | bolum |  |
| 249–322 | `CLASSES` | sabit | dmg: vurus basi hasar, rate: vurus/sn, crit: TABAN kritik sansi (tavan degil!) |
| 323–323 | `CLASS_BY_ID` | sabit |  |
| 324–324 | `ELEMENTS` | sabit |  |
| 328–337 | `PASSIVES` | sabit | Pasifler: taban deger (Pasif Upgrade seviyesi L ile: deger = taban * (1 + 0.10*L)) |
| 340–345 | `UPGRADE_LINES` | sabit | Realm Upgrade menusu satirlari (MonCoin) — taban fiyat; fiyat(L) = taban * 1.25^L (L = mevcut seviye) |
| 347–661 | **§ 4) NORMAL NODE AGACI (79 Node)** | bolum |  |
| 355–359 | `N(id, branch, tier, d, l, parent, max_lv, cost, r, effects, name, desc_tr, desc_en, currency, sim_w, sealed_until_rebirth, unlocks)` | def | Konum: dal-yerel (derinlik d, serit l). Donusum: N:(l,-d) E:(d,l) W:(-d,l) S:(l,d) ; root (0,0); naji: diyagonal |
| 363–544 | `NODES` | sabit |  |
| 545–545 | `NODE_BY_ID` | sabit |  |
| 548–556 | `round_price(x)` | def | Fiyat yuvarlama (her seviye AYRI yuvarlanir): <100 tam sayi; >=100 ilk 2 anlamli basamak (1234 -> 1200). |
| 562–576 | `NODE_TF` | sabit | Hedef efektif kat (tf): Node'un 1. seviyesinin "tipik oyuncu" tarafindan alinmasi beklenen kat. |
| 579–590 | `node_cost_log10(tf)` | def |  |
| 593–594 | `node_cost_from_tf(tf)` | def |  |
| 597–603 | `apply_node_tf()` | def |  |
| 606–637 | `apply_level_costs()` | def | content_levels.json (calibrate.py ciktisi) varsa: her seviyenin hedef kati -> o seviyenin fiyati. |
| 644–659 | `node_grid_pos(n)` | def | Dal-yerel (d,l) -> Godot agac ekraninda izgara (x,y). 1 izgara = 96 px onerilir. |
| 662–718 | **§ 5) REBIRTH NODE AGACI (16 RC Node + Crown of Eternity + Eternal Power)** | bolum |  |
| 665–717 | `REBIRTH_NODES` | sabit |  |
| 719–787 | **§ 6) ROGUELITE KARTLARI (42)** | bolum |  |
| 723–723 | `RARITIES` | sabit | Nadirlik agirliklari (toplam 100). Card Luck I/II ve Mythic Awakening asagidaki delta'lari ekler. |
| 724–724 | `RARITY_BASE_WEIGHTS` | sabit |  |
| 725–725 | `CARD_LUCK_1_DELTA` | sabit |  |
| 726–726 | `CARD_LUCK_2_DELTA` | sabit |  |
| 727–727 | `MYTHIC_AWAKENING_MYTHIC_WEIGHT_MULT` | sabit |  |
| 728–728 | `RARITY_COLORS` | sabit |  |
| 731–733 | `C(id, rarity, name, req, max_stack, effects, desc_tr, desc_en, sim_value)` | def |  |
| 736–785 | `CARDS` | sabit | req: None \| "class:<id>" (temel/evolved/fusion herhangi bir formu sahnede) \| "classes:a+b" \| "elements>=3" \| "mythic_aw… |
| 786–786 | `CARD_BY_ID` | sabit |  |
| 788–821 | **§ 7) FUSION KATALOGU (28) — her tarif teknik olarak NovajiMon + 2 farkli Evolved** | bolum |  |
| 791–820 | `FUSIONS` | sabit |  |
| 822–902 | **§ 8) BOLGELER (20) ve CANAVARLAR (100)** | bolum |  |
| 826–887 | `REGIONS` | sabit | advantage: o bolgede +%20 hasar alan Majimon ailesi (temel+evolved+o elementi iceren fusion) |
| 890–901 | `BOSS_ABILITIES` | sabit | Boss yetenek sablonlari (Godot: BossAbility kaynaklari). Sayilar boss'un normal vurus hasarina gore. |
| 903–917 | **§ 9) PACING HEDEFLERI (simulasyon kabul kriterleri)** | bolum |  |
| 906–916 | `TARGETS` | sabit |  |
| 918–1012 | **§ 10) STAT SOZLUGU (Godot StatSystem bunu okur)** | bolum |  |
| 928–1010 | `STAT_DEFS` | sabit | kind: |
| 1013–1486 | **§ 11) OYUN DILI ve OYUN ICI METINLER — OYUN TAMAMEN INGILIZCEDIR** | bolum |  |
| 1019–1019 | `GAME_LANGUAGE` | sabit | Kullanici karari (2026-12-07): oyuncunun gordugu HER metin Ingilizcedir (UI, hikaye, aciklamalar, basarimlar, |
| 1021–1021 | `EN_ALLOWED_NON_ASCII` | sabit | Ingilizce metinlerde ASCII disinda izin verilen semboller (pixel font bunlari da icermeli; GDD §13.1) |
| 1023–1032 | `PASSIVE_TEXT_EN` | sabit |  |
| 1036–1047 | `BOSS_ABILITY_EN` | sabit |  |
| 1052–1053 | `REGION_THEME_EN` | sabit |  |
| 1057–1057 | `ROLE_NAME_EN` | sabit |  |
| 1061–1063 | `CLASS_HIT_TYPE_EN` | sabit |  |
| 1067–1068 | `ELEMENT_NAME_EN` | sabit |  |
| 1069–1070 | `RARITY_NAME_EN` | sabit |  |
| 1073–1353 | `UI_STRINGS` | sabit | Oyuncuya gorunen arayuz metinleri. {ad} = calisma zamaninda doldurulan deger (Godot: tr(key).format({...})). |
| 1356–1375 | `STORY_STRINGS` | sabit | Hikaye metinleri (GDD §11). Ara sahne panelleri bu satirlari altyazi olarak kullanir. |
| 1379–1411 | `ACHIEVEMENTS` | sabit | Steam basarimlari (31). condition: GameData/AchievementSystem'in okudugu kosul (kayit alanlari §14.3). |
| 1414–1428 | `GLOSSARY` | sabit | Tasarim terimi (GDD, Turkce) -> oyundaki Ingilizce terim. Oyun metinleri bu terimleri kullanir. |
| 1431–1486 | `game_strings()` | def | Oyuncuya gorunen TUM metinler, Godot anahtar sirasiyla: [(anahtar, Ingilizce metin, kategori)]. |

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

### tools/export_json.py (512 satır)

_export_json.py — content.py → godot_data/*.json (+ test_vectors.json, achievements.json, i18n/strings.csv)_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 38–40 | `check(cond, msg)` | def |  |
| 43–158 | **§ 1) Butunluk kontrolleri** | bolum |  |
| 50–56 | `stat_ok(stat)` | def |  |
| 133–142 | `s(key, en)` | def |  |
| 159–230 | **§ 2) Dosyalar** | bolum |  |
| 166–171 | `dump(name, obj)` | def |  |
| 231–443 | **§ 3) Test vektorleri (Formulas.gd, GDD §15.2 / §15.6-A) — simulatorun KENDI fonksiyonlarindan** | bolum |  |
| 237–240 | `tv(fn, args, expect)` | def |  |
| 243–249 | `with_asc(asc, f, *a)` | def |  |
| 294–300 | `class _St` | class | sim.Stats yerine gecen tek statli sahte nesne (yalnizca .a()). |
| 296–297 | `_St.__init__(**kw)` | def |  |
| 299–300 | `_St.a(k)` | def |  |
| 347–360 | `COMBAT_SCENARIOS` | sabit | Savas senaryolari (GDD §15.6-B test 7): sabit ordu, F30/F60/F100'de 20 normal dalga (w = k mod 10), her dalga tam canla. |
| 392–408 | `POWER_SCENARIOS` | sabit | Act 2 guc senaryolari (GDD §4.5, §7.3): Fusion formlari, Star Resonance, Fusion Overdrive, Passive Mastery, bolge |
| 444–453 | **§ 4) i18n/strings.csv (keys,en) — OYUN YALNIZCA INGILIZCE (GDD §0.2, §14.6)** | bolum |  |
| 454–486 | **§ 5) README** | bolum |  |
| 487–512 | **§ 6) game/ kopyasi (Godot projesi = res://; TECHNICAL §6). game/ yoksa atlanir.** | bolum |  |
| 493–509 | `sync_to_game()` | def | godot_data ciktisini game/data, game/i18n ve game/tests altina kopyalar. |

### tools/md2docx.js (219 satır)

_tools/md2docx.js — gdd_blocks.json → "GDD & Balance/Majimon_GDD_v2.0.docx"_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 21–30 | `runsOf(runs, opt = {})` | fn |  |
| 32–34 | `textLen(cell)` | fn |  |
| 36–51 | `colWidths(rows)` | fn |  |
| 56–80 | `makeTable(rows)` | fn |  |
| 169–172 | `hstyle(size, color, before, after)` | fn |  |

### tools/sim.py (1279 satır)

_MAJIMON denge simulatoru (referans uygulama)._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 22–166 | **§ 1) TEMEL FORMULLER (Godot: Formulas.gd)** | bolum |  |
| 28–32 | `enemy_floor(F)` | def | Dusman statlarinin hesaplandigi kat. Endless'ta Eternal Ascension egriyi 4L kat geri ceker. |
| 34–36 | `hp_base(F)` | def | Normal dusman taban HP'si: hp_base * hp_growth^(enemy_floor-1). |
| 38–43 | `dmg_base(F)` | def | Normal dusman taban hasari; F200 ustunde endless_dmg_growth ile devam eder. |
| 45–47 | `moncoin_base(F)` | def | Gercek kattaki carpansiz On Sira MonCoin dusumu (MonCoinBase(F)). |
| 49–52 | `nodecoin_base(F, overflow)` | def | Kat basina carpansiz NodeCoin; overflow=True ise Node Overflow egimi kullanilir. |
| 54–56 | `fusion_fee(F)` | def | Fusion ucreti: o katin carpansiz taban On Sira dusumunun fusion_fee_front_drops kati (Rebirth/Coin Gain yok). |
| 58–60 | `remembered_path_floor(rebirths)` | def | Remembered Path: Rebirth sonrasi (yeni R) kesilmis sayilan en yuksek Boss kati = az once kesilen kapi - 50. |
| 62–67 | `endless_rc_gain(F, rewarded)` | def | Endless RC (GDD §8.1): F200 ustu her yeni 10'luk Boss esiginin ilk kesimi endless_rc_per_threshold RC verir. |
| 69–72 | `asc_charge(F, record_at_start)` | def | Eternal Ascension yuku (GDD §8.2): run basindaki Endless rekorunun en fazla endless_asc_band kat altindaki |
| 74–76 | `endless_cap_bonus(F)` | def | Endless'ta Realm Upgrade tavaninin esnemesi: + endless_upgrade_cap_per_floor x (F - 200). |
| 78–80 | `is_boss_floor(F)` | def | Her 10. kat ve F999 Boss katidir. |
| 82–84 | `is_milestone_floor(F)` | def | Her 50. kat ve F999 Milestone Boss katidir. |
| 86–89 | `region_index(F)` | def | 1..20; Endless (F201+) bolgeleri 1'den itibaren dongusel tekrar eder. |
| 91–94 | `boss_hp(F)` | def | Boss HP'si = taban HP x boss_hp_mult (Milestone ise ek carpan). |
| 96–98 | `boss_coin_mult(F)` | def | Boss coin carpani (Milestone ise ek carpan). |
| 100–102 | `upg_dmg_mult(L)` | def | Upgrade hasar egrisi M(L) (Mouse Attack / Majimon Damage). |
| 104–106 | `upg_hp_mult(L)` | def | Hero Vitality egrisi V(L). |
| 108–110 | `upg_passive_mult(L)` | def | Pasif Upgrade egrisi P(L) = 1 + linear*L. |
| 112–114 | `upgrade_cost(line, L)` | def | Realm Upgrade satirinin L. seviye fiyati. |
| 116–118 | `unit_cost(k)` | def | Bir sinifin k. biriminin MonCoin fiyati. |
| 120–124 | `node_level_cost(node, L)` | def | L = satin alinacak seviye (1..max). Fiyat her seviye icin AYRI yuvarlanir (inceleme maddesi). |
| 126–138 | `floor_coin_units(density, F, waves)` | def | Bir kattaki ilk `waves` dalganin (varsayilan 10) toplam coin carpani (Front = 1.0). Temel yuva sayisi + Wave Density. |
| 140–146 | `blitz_cruise_len(blitz_level, swift_return)` | def | Blitz'in Rekor Boss'un kac kat altinda bittigi (Cruise uzunlugu); Blitz Path seviyesi 0..5 tabloya bakar. |
| 149–151 | `blitz_last_floor(record_boss, blitz_level, swift_return)` | def | Blitz bolgesinin son kati (0 = Blitz yok). Blitz F1..bu kat arasindadir. |
| 154–157 | `trail_waves(trail_thin)` | def | Trail Memory ile gecilmis bir katin dalga sayisi: round_half_up(10 x (1 - azaltma)), azaltma tavanli. |
| 160–164 | `trail_coin_scale(density, F, waves)` | def | Seyreltilmis katta oldurme basina coin carpani: katin toplam coin'i 10 dalgadaki ile ayni kalir. |
| 167–367 | **§ 2) PROFIL ve RUN DURUMU** | bolum |  |
| 170–212 | `class Profile` | class |  |
| 171–194 | `Profile.__init__()` | def |  |
| 196–198 | `Profile.record_boss()` | def | Rekor Boss: bu dongude kesilen en yuksek Boss kati (0 = yok). Boss Pass ve Blitz buna gore calisir. |
| 200–202 | `Profile.lv(nid)` | def | Node seviyesi (alinmamissa 0). |
| 204–208 | `Profile.max_floor()` | def | Bu dongude cikilabilecek en yuksek kat (Rebirth kapisi / F200 / F999). |
| 210–212 | `Profile.gate_floor()` | def | Bir sonraki Rebirth icin kesilmesi gereken Boss katı: 90 + 10*(n+1). |
| 215–246 | `class RunState` | class |  |
| 216–246 | `RunState.__init__(start_floor)` | def |  |
| 254–257 | `PCT_STATS_PREFIX` | sabit |  |
| 260–262 | `is_pct(stat)` | def | Stat carpimsal (pct) mi? Ayni kaynak toplanir, farkli kaynaklar carpilir. |
| 265–296 | `class Stats` | class |  |
| 266–268 | `Stats.__init__()` | def |  |
| 270–282 | `Stats.put(source, stat, value)` | def | Bir kaynaktan stat ekler; 'stat:a+b' iki ayri sinif statina bolunur. |
| 284–292 | `Stats.mult(stat)` | def | pct statin carpani: kaynak basina (1+toplam) degerlerinin carpimi. |
| 294–296 | `Stats.a(stat, default)` | def | Toplamsal statin degeri (add/count/flag). |
| 299–309 | `present_classes(run)` | def | Sahnede herhangi bir formu bulunan siniflar (kart havuzu filtresi icin). |
| 312–316 | `class_unlocked(profile, cid)` | def | Sinif acik mi (NajiMon: Awakening, digerleri: unlock_<sinif> Node'u). |
| 319–323 | `evolve_unlocked(profile, cid)` | def | Sinifin Evolve Node'u alinmis mi. |
| 326–328 | `passive_active(profile, e)` | def | Elementin pasif Node'u alinmis mi. |
| 331–365 | `build_stats(profile, run)` | def | Profil (Node, Rebirth, Eternal Power) + run (kart, pasif) kaynaklarindan Stats kurar. |
| 368–515 | **§ 4) SAVAS GUCU (Godot: ArmyPower.gd) — sim icin yaklasik ST/AoE ayrimi** | bolum |  |
| 372–375 | `crit_factor(chance, cdmg)` | def | Kritik beklenti carpani: 1 + sans x (kritik hasar - 1), sans tavanli. |
| 378–513 | `compute_power(profile, run, st, F, vs_boss)` | def | Doner: dict(mouse_st, mouse_aoe[list], maj_st, maj_aoe[list], mark, shred, execute, cc, hp, regen, dr) |
| 516–662 | **§ 5) DALGA ve BOSS SAVASI (zaman adimli, dt=0.1 sn)** | bolum |  |
| 522–524 | `army_total_dps(pw)` | def | Ordunun tum hedeflere toplam saniyelik hasari (tek hedef + AoE yuvalari). |
| 527–530 | `blitz_overrun(enemies, pw)` | def | Ezici guc: toplam DPS, Blitz katinin toplam canini blitz_overrun_s icinde eritiyor mu (kat aninda duser). |
| 533–549 | `make_wave(F, w, density, enemy_speed_mult, execute)` | def | Bir dalganin dusman listesini dalga deseninden uretir (rol acilis katlari uygulanir). |
| 552–660 | `fight(enemies, pw, run, profile, st, F, is_boss, rage, boss_regen, time_cap, harmless, kit)` | def | Doner: ('win'\|'dead'\|'stall', sure, oldurulenler listesi). harmless=True: Blitz, dusmanlar hasar vermez. |
| 663–778 | **§ 6) RUN-ICI SATIN ALMA POLITIKASI (Auto-Upgrade ile ayni mantik: en ucuz once)** | bolum |  |
| 668–671 | `upgrade_cap(st, profile)` | def | Upgrade seviye tavani (taban + Node + Rebirth basina). |
| 673–675 | `evolve_req(profile, st)` | def | Evolve icin gereken birim sayisi (alt sinirli). |
| 678–741 | `spend(profile, run, st, F)` | def | Otomatik harcama algoritmasi (GDD §5.4): Upgrade, birim, Evolve sirasiyla MonCoin harcar. |
| 744–776 | `fuse_all(profile, run, F)` | def | Uygun tum Fusion tariflerini ucretiyle yapar (ucret = 20 x MonCoinBase(F)). |
| 779–882 | **§ 7) KART TEKLIFI (Godot: CardOffer.gd)** | bolum |  |
| 783–792 | `rarity_weights(profile, st)` | def | Card Luck seviyeleri ve Mythic Awakening ile nadirlik agirliklari. |
| 795–814 | `card_eligible(card, profile, run)` | def | Kart teklif havuzuna girebilir mi (yigin tavani ve gereksinim). |
| 817–839 | `make_offer(profile, run, st, n_choices, rng)` | def | Agirlikli, kopyasiz kart teklifi uretir. |
| 845–855 | `pick_card(offer)` | def | Sim oyuncusunun kart secim politikasi (nadirlik + guc etkisi puani). |
| 858–864 | `pick_card_auto(offer)` | def | Auto-Pick Cards kurali (oyundaki CardOffer.auto_pick ile ayni): en yuksek nadirlik, esitlikte en soldaki. |
| 867–880 | `grant_card_pick(profile, run, st, rng, choose, auto)` | def | Kart teklifi uretip birini secer ve run'a ekler (auto=True: Auto-Pick Cards kurali). |
| 883–1135 | **§ 8) BIR RUN (Godot: RunManager.gd)** | bolum |  |
| 893–896 | `boss_mutatecoin(profile)` | def | Region Boss ilk kesiminde dusen MutateCoin: temel / Mutate Abundance I / Mutate Abundance II. |
| 899–900 | `rebirth_mc_mult(profile)` | def |  |
| 902–903 | `rebirth_nc_mult(profile)` | def |  |
| 906–1107 | `do_run(profile, rng, start_floor, verbose)` | def | Tek bir run'i bastan sona oynatir (Prolog, Momentum Climb: Blitz / Cruise / yeni katlar, Boss, olum/kapi). |
| 1110–1133 | `finish_run(profile, run, verbose, rebirth)` | def | Run sonu: NC/Ascension/rekor guncellemesi ve istatistikler. |
| 1136–1235 | **§ 9) NODE / MC / RC SATIN ALMA POLITIKASI** | bolum |  |
| 1139–1141 | `MC_PRIORITY` | sabit |  |
| 1142–1145 | `RC_PRIORITY` | sabit |  |
| 1148–1156 | `node_available(profile, n)` | def | Node satin alinabilir mi (maks seviye, muhur, ust Node). |
| 1159–1208 | `buy_nodes(profile)` | def | Sim oyuncusunun Node alim politikasi (once MC, sonra NC). |
| 1211–1233 | `do_rebirth(profile)` | def | Rebirth: sayac, RC, sifirlamalar ve korunan degerler. |
| 1236–1279 | **§ 10) TAM OYUN SIMULASYONU** | bolum |  |
| 1240–1252 | `simulate(seed, max_hours, stop_after_crown, verbose)` | def | Tek tohumla tam oyun simulasyonu (Crown'a ya da sure sinirina kadar). |
| 1255–1267 | `summarize(prof)` | def | Simulasyon profilinden ozet metrikleri (saatler, Boss basina run, oranlar) cikarir. |

### tools/sim_report.py (102 satır)

_Dondurulmus dengenin simulasyon raporu -> tools/sim_results.json_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 20–28 | `one(seed)` | def |  |
| 31–53 | `endless_probe(seed)` | def | F200 sonrasi: Crown alindiktan sonra ENDLESS_EXTRA_H saat daha oyna; ulasilan kat ve RC. |
| 59–76 | `climb_stats(seeds)` | def | Momentum Climb: Rekor Boss bandina gore yeniden tirmanis (Rekor Boss'un ustune cikis) suresi ve Blitz payi. |

## 4. game/ (Godot projesi)

### game/autoload/event_bus.gd (60 satır)

_extends Node — Global signal hub: game logic emits, UI listens. Holds no state._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `enemy_killed(role: StringName, coins: float, is_boss: bool)` | signal | An enemy died; coins already include all multipliers. |
| 6–7 | `wave_cleared(floor_num: int, wave: int)` | signal | Every enemy of a wave is dead. |
| 8–9 | `floor_cleared(floor_num: int)` | signal | The last wave (and boss, if any) of a floor is done. |
| 10–11 | `boss_killed(floor_num: int, first_in_cycle: bool)` | signal | A floor boss was killed in combat. |
| 12–13 | `boss_passed(floor_num: int)` | signal | A floor boss was skipped by Boss Pass (rewards still given). |
| 14–15 | `card_offered(card_ids: Array, rerolls_left: int)` | signal | A card offer was generated for the oldest pending card. |
| 16–17 | `currency_changed(currency: StringName, value: float)` | signal | A currency balance changed (moncoin, nodecoin, mutatecoin, rebirthcoin). |
| 18–19 | `run_state_changed(state: int)` | signal | The run state machine entered a new state. |
| 20–21 | `run_ended(reason: StringName, floor_num: int)` | signal | The run ended; reason is death, retreat, gate, crown or f999. |
| 22–23 | `rebirth_done(rebirths: int)` | signal | A rebirth finished. |
| 24–25 | `card_earned(pending: int)` | signal | A card right was earned (every card_every_floors floors). |
| 26–27 | `hero_hp_changed(hp: float, max_hp: float)` | signal | Hero health changed. |
| 28–29 | `nodes_changed()` | signal | A Normal Node level was bought or refunded. |
| 30–31 | `mouse_struck(pos: Vector2, radius: float)` | signal | A mouse strike landed (world position, radius) for the strike ring effect. |
| 32–33 | `damage_dealt(pos: Vector2, amount: float, crit: bool)` | signal | Damage was dealt to an enemy (world position) for floating numbers. |
| 34–35 | `blitz_ended(floor_num: int)` | signal | The Blitz guard fired on a floor: leftovers come as normal waves. |
| 36–37 | `majimon_attacked(cid: String, evolved: bool, target: Vector2, skill: bool, bolts: int)` | signal | A Majimon form attacked one target (skill = true for its skill; bolts = volley bolts flying to it); the world view draws the shot. |
| 38–39 | `boss_ability(id: String)` | signal | The Region Boss used a kit ability (boss_abilities.json id): HUD toast and world effects. |
| 40–41 | `projectile_destroyed(pos: Vector2)` | signal | A Mouse strike shot down a boss projectile (world position). |
| 42–43 | `boss_phase()` | signal | A Milestone Boss entered Phase 2 (GDD 3.4). |
| 44–46 | `card_effect(kind: StringName, pos: Vector2, radius: float)` | signal | A card mechanic fired (kind: chain, kinetic, echo, nova, astral, poison_wave, freeze, frenzy, vampiric) at a world |
| 47–48 | `card_picked(card_id: String, auto: bool)` | signal | A card was added to the run (auto = Auto-Pick). |
| 49–50 | `army_changed()` | signal | Units were bought or a class evolved; stats and the army rebuild. |
| 51–52 | `class_evolved(cid: String, stars: int)` | signal | A class evolved (stars gained this time). |
| 53–54 | `fusion_made(fid: String, stars: int, discovered: bool)` | signal | A Fusion was made (GDD 4.5): recipe id, its stars now, first time in the collection. |
| 55–56 | `rb_bought(id: String)` | signal | A Rebirth node was bought (or an Eternal Power level). |
| 57–58 | `achievement_unlocked(id: String)` | signal | An achievement was unlocked (GDD 14.6); SteamBridge reports it, the toast shows it. |
| 59–60 | `profile_loaded()` | signal | A profile slot was loaded (or started fresh). |

### game/autoload/game_data.gd (125 satır)

_extends Node — Read-only game data loaded once from res://data/*.json (generated by tools/export_json.py)._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `SCHEMA_VERSION` | const | Schema version this build expects in params.json. |
| 6–7 | `DATA_DIR` | const | Folder that holds the generated JSON files. |
| 8–16 | `INT_PARAMS` | const | params.json keys that are written as integers. |
| 44–46 | `_init()` | func | Loads data as early as possible so other autoloads can use it. |
| 49–105 | `load_all()` | func | Loads every data file and builds the lookup indexes; safe to call twice. |
| 108–110 | `stat_kind(stat: String)` | func | Returns the base stat kind ("pct", "add", "count", "flag") of a stat key such as "class_dmg_pct:fire". |
| 113–115 | `region_for_floor(floor_num: int)` | func | Returns the region record (1..20) for a floor. |
| 118–125 | `_read(file_name: String)` | func | Reads and parses one JSON file from DATA_DIR. |

### game/autoload/profile.gd (554 satır)

_extends Node — Persistent player state (GDD 14.3); the single source of truth outside a run. SaveManager writes it._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `TEMPLATE_SLOTS` | const | Node Template slots (GDD 6.1). |
| 6–8 | `STAT_KEYS` | const | Lifetime counters kept in the save (achievements read them). |
| 9–12 | `DEFAULT_AUTOMATION` | const | Automation choices kept in the profile (GDD 5.4): Realm Auto switches, Auto-Fusion Favorite, Fusion Reserve share, |
| 13–18 | `DEFAULT_SETTINGS` | const | Settings that do not change the game (GDD 12.3); the Settings screen edits them. |
| 56–93 | `reset()` | func | Clears everything (new profile). |
| 96–103 | `_ready()` | func | Makes the reset state valid before the first save is read; counts Evolves (and Evolved classes) for the lifetime |
| 106–110 | `new_seed()` | func | A fresh random profile seed (new profile). |
| 113–115 | `run_seed()` | func | Seed of the next run: derived from the profile seed and the run count. |
| 118–124 | `hint_once(id: String)` | func | First call for a hint id returns true and marks it seen (FTUE hints show once per profile, GDD 12.4). |
| 127–129 | `bump(stat: String, v: float = 1.0)` | func | Adds to a lifetime counter. |
| 132–152 | `to_dict()` | func | The profile as save JSON (GDD 14.3 schema); run is added by SaveManager. |
| 155–236 | `from_dict(d: Dictionary)` | func | Restores the profile from save JSON (JSON numbers come back as float: ints are converted). |
| 239–242 | `save_template(i: int)` | func | Stores the current tree in a template slot (GDD 6.1). |
| 245–251 | `apply_template(i: int)` | func | Applies a template: free respec, then the template's node levels bought cheapest first while the balance lasts. |
| 254–256 | `node_level(id: String)` | func | Current level of a Normal Node (0 if not bought). |
| 259–264 | `record_boss()` | func | Record Boss: highest boss floor killed in this rebirth cycle (0 = none). |
| 267–269 | `has_rb(id: String)` | func | True when a Rebirth node is owned. |
| 272–274 | `class_unlocked(cid: String)` | func | Class is unlocked: NajiMon by the Root, the others by their Unlock node (GDD 4.2). |
| 277–279 | `evolve_unlocked(cid: String)` | func | The class's Evolve node is owned (GDD 4.3). |
| 282–284 | `passive_active(cid: String)` | func | The element's passive node is owned (NajiMon has none; GDD 4.4). |
| 287–289 | `focus_on(cid: String)` | func | True when the class's volley hits one enemy (Focus); false when its bolts split across nearby enemies (Spread). |
| 292–295 | `toggle_focus(cid: String)` | func | Switches a class between Focus and Spread (kept across runs). |
| 298–310 | `backline_classes(count: int)` | func | Classes that may hit the back row directly: the player's picks, filled in class order up to the Backline Focus count. |
| 313–316 | `add_nodecoin(v: float)` | func | Adds NodeCoin earned in a run (written at once, GDD 2.5). |
| 319–322 | `add_mutatecoin(v: int)` | func | Adds MutateCoin. |
| 325–328 | `node_parent_ok(id: String)` | func | True when the parent of a node has at least one level (root has no parent). |
| 331–337 | `node_next_cost(id: String)` | func | Price of the next level of a node, or -1 when maxed. |
| 340–352 | `can_buy_node(id: String)` | func | True when the next level can be bought now. |
| 355–372 | `buy_node(id: String)` | func | Buys one level of a node; returns true on success. |
| 375–388 | `respec()` | func | Free respec: refunds every node except the root (GDD 6.1). |
| 391–397 | `discover_fusion(fid: String)` | func | Adds a recipe to the Fusion Collection; true when it is new (GDD 4.5). |
| 400–406 | `toggle_favorite(fid: String)` | func | Adds or removes a discovered recipe from the favourites (Auto-Fusion Favorite makes them). |
| 409–411 | `excluded(cid: String)` | func | The class is in Excluded Classes: auto-spend never buys or evolves it (manual buys stay free; GDD 5.4). |
| 414–421 | `toggle_exclude(cid: String)` | func | Adds or removes a class from Excluded Classes. |
| 424–428 | `mutate_tier()` | func | MutateCoin tier of Region Boss first kills: 0 base, 1 Mutate Abundance I, 2 Mutate Abundance II. |
| 431–435 | `rebirth_ready()` | func | The gate boss of this cycle is down and Rebirth waits (Later keeps it on the Node screen; GDD 7.1). |
| 438–467 | `do_rebirth()` | func | Rebirth (GDD 7.2, sim.do_rebirth): count and RC up; the Normal tree (Root kept; Merge Mastery with Keep Merge), |
| 470–475 | `rc_tree_complete()` | func | The 16 RC nodes (Crown and Eternal Power excluded) are all owned. |
| 478–490 | `can_buy_rb(id: String)` | func | A Rebirth node may be bought now: RC enough and parent owned; the Crown comes only with the Relic; Eternal Power |
| 493–511 | `buy_rb(id: String)` | func | Buys a Rebirth node (Eternal Power: one more level); returns success. |
| 514–520 | `take_relic()` | func | F200 boss (GDD 7.4): the Aurelia Sovereign Relic drops and opens the Crown of Eternity (Endless follows). |
| 523–546 | `fill_template(i: int)` | func | Auto-Node Architect (GDD 7.3): buys the selected template's missing levels cheapest first while the balance lasts |
| 549–554 | `_auto_toggle_on(stat: String)` | func | An automation switch starts on when its node is first bought (GDD 18.2). |

### game/autoload/rng.gd (25 satır)

_extends Node — The only sources of randomness: combat, card offers and Twin Evolution._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 9–13 | `seed_run(run_seed: int)` | func | Seeds all three generators from one run seed. |
| 16–18 | `get_states()` | func | Returns the generator states for saving. |
| 21–25 | `set_states(s: Dictionary)` | func | Restores generator states from a save. |

### game/autoload/run_manager.gd (776 satır)

_extends Node — Run state machine and fixed-step combat loop (GDD 2.3, 15.4, 15.5)._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `State` | enum | Run states; transitions only through _enter(). Boss Pass is instant (no state of its own). |
| 6–7 | `Zone` | enum | Momentum Climb zone of the current floor (GDD 2.4). |
| 9–10 | `DT` | const | Fixed simulation step (60 Hz physics). |
| 40–47 | `_physics_process(_delta: float)` | func | Runs combat steps at the fixed rate, speed times per frame. |
| 50–65 | `start_run()` | func | Starts a new run from floor 1 with 0 MonCoin (Revive, GDD 2.4). |
| 68–78 | `_reset_run_side()` | func | Clears the per-run helpers of RunManager (combat, army, card timers). |
| 81–98 | `resume(saved: Dictionary)` | func | Continues a saved run from the start of its floor (GDD 14.3): the floor snapshot, then the live card state and |
| 101–109 | `save_dict()` | func | The run part of the save: floor snapshot plus live card state; null between runs and in the Prologue. |
| 112–117 | `suspend()` | func | Leaves the Realm for the main menu mid-run: the run stops here (the save resumes it from the floor start). |
| 120–123 | `retreat()` | func | Ends the run safely (Retreat button). |
| 126–129 | `refresh_hero_max_hp()` | func | Recomputes hero max HP after a Vitality change. |
| 132–187 | `combat_step(dt: float)` | func | One fixed combat step in the GDD 15.4 order. |
| 190–203 | `_boss_kit_tick(dt: float)` | func | Boss kit step (GDD 3.4): ability hits in normal-hit multiples go through armor and rage like normal hits; |
| 206–238 | `_mouse_tick(dt: float)` | func | Mouse strike: manual click (cooldown) or Auto-Strike under the cursor. |
| 241–259 | `_chain_strike(at: Vector2, struck: Array[Dictionary])` | func | Chain Strike: every chain_strike_every-th strike also hits the nearest enemies outside the strike circle. |
| 262–273 | `_card_tick(dt: float)` | func | Card timers each step: Soul Siphon frenzy and Circle of Rebirth overheal set the all-damage multiplier. |
| 276–281 | `_heal(amount: float)` | func | Heals the hero; the part above max HP feeds Circle of Rebirth. |
| 284–291 | `_on_executes(n: int)` | func | Executes this step: Circle of Rebirth heal, Soul Siphon frenzy. |
| 294–310 | `_card_mods()` | func | Combat modifiers of the run's cards (CombatSim.mods); "all" is set every step by _card_tick. |
| 313–319 | `_mouse_damage(vs_boss: bool)` | func | Mouse hit damage before crit and resistance (GDD 3.7). |
| 322–343 | `_collect_dead()` | func | Removes dead enemies and pays coins (NodeCoin goes to the profile at once). |
| 346–364 | `_pay(units: float)` | func | Pays front-equivalent coin units of the current floor; returns the MonCoin paid. |
| 367–370 | `regen_per_s()` | func | Hero HP regenerated per second (capped share of max HP); also shown on the HUD. |
| 373–387 | `_hero_tick(dt: float, incoming: float)` | func | Regen then damage; Second Wind once per run; death ends the run. |
| 390–399 | `rage_mult()` | func | Wave or boss rage multiplier for the current segment (GDD 3.4). |
| 402–404 | `damage_reduction()` | func | Hero damage reduction from armor (capped); also shown on the HUD. |
| 407–409 | `_endless()` | func | The current floor is an Endless floor (above F200): the caps stretch (GDD 8.1). |
| 412–420 | `_wave_gap()` | func | Seconds between waves (Continuous Wave node shortens it). |
| 423–431 | `_transition_time()` | func | Floor transition time by zone (Blitz / Cruise / normal). |
| 434–461 | `_begin_floor()` | func | Sets up a new floor and picks its Momentum Climb zone (GDD 2.4). |
| 464–475 | `_start_blitz()` | func | Blitz: the floor's waves come together, fast and harmless; overrun if the army melts it at once. |
| 478–481 | `army_dps()` | func | Expected total damage per second of Mouse and army (sim.army_total_dps), used for Blitz overrun. |
| 484–498 | `_blitz_guard()` | func | Blitz guard fired: group the leftovers by wave and fight them as normal waves. |
| 501–516 | `_next_rest_group()` | func | Sends the next leftover Blitz group as a normal, harmful wave. |
| 519–525 | `_start_wave(w: int)` | func | Spawns wave w of the current floor. |
| 528–543 | `_on_segment_cleared()` | func | Called when every enemy of the current segment is dead. |
| 546–552 | `dev_boss(F: int)` | func | Developer: jump straight to the boss of floor F (manual tests and screenshots). |
| 555–566 | `_boss_pass()` | func | Boss Pass: a boss already killed this cycle steps aside; coins, full heal and the Endless Ascension charge, no |
| 569–607 | `_on_boss_killed()` | func | Boss reward order (GDD 15.5): coins (already paid) -> MC on first kill (Mutate Abundance tier) -> Endless RC and |
| 610–623 | `_floor_done()` | func | Floor finished: card right every card_every_floors floors, then the floor transition. |
| 626–643 | `_start_prologue()` | func | Prologue (GDD 6.2): a few harmless front-row enemies, then the Realm collapses. |
| 646–656 | `_prologue_check()` | func | Ends the prologue after enough kills or the time limit; grants at least the Root price. |
| 659–676 | `_end(reason: StringName)` | func | Ends the run and updates the profile. |
| 679–681 | `auto_pick_on()` | func | Auto-Pick Cards is bought and its Auto strip switch is on. |
| 684–695 | `card_offer()` | func | The offer of the oldest waiting card right, made on first look and kept until a pick (Later keeps it; GDD 9.1). |
| 698–723 | `pick_card(id: String, auto := false)` | func | Adds one stack of a card from the current offer. Double Card (GDD 9.4) may keep the rest of the offer for one more |
| 726–733 | `reroll_cards()` | func | Card Reroll Node: a fresh offer for the same right (not during a Double Card pick). |
| 736–744 | `auto_pick_cards()` | func | Auto-Pick Cards: picks every waiting right by the highest-rarity rule (Double Card included). |
| 747–751 | `_enter(s: State)` | func | The only place that changes state. |
| 754–765 | `_refresh_stats()` | func | Rebuilds stats when sources changed (once per step at most). |
| 768–771 | `_ready()` | func | Marks stats dirty when the Node tree or the army changes. |
| 774–776 | `mark_dirty()` | func | Stats, passives and army shooters rebuild before the next combat step. |

### game/autoload/save_manager.gd (143 satır)

_extends Node — Save files (GDD 14.3): one JSON per profile slot, atomic write (.tmp -> .bak -> .json), .bak fallback, version migratio…_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–6 | `SAVE_VERSION` | const | Current save format; migrate() lifts older files step by step. |
| 7–8 | `SLOTS` | const | Profile slots (0..SLOTS-1). |
| 16–19 | `_notification(what: int)` | func | Saves on quit (window close) so the floor's NodeCoin guard and card state are current. |
| 22–24 | `path(s: int, ext: String)` | func | Path of a slot file with an extension (json, bak, tmp). |
| 27–32 | `request_save()` | func | Asks for a save at the end of this frame (several triggers in one frame write once). |
| 35–38 | `_flush()` | func | Deferred write of a requested save. |
| 41–44 | `save_now()` | func | Writes the active slot now (no-op when autosave is off). |
| 47–53 | `build()` | func | The whole save document: profile plus the run in progress (null between runs). |
| 56–72 | `write_slot(s: int, data: Dictionary)` | func | Atomic write: .tmp is written and closed, the old .json becomes .bak, then .tmp becomes .json. |
| 75–87 | `read_slot(s: int)` | func | Reads a slot: the .json, or the .bak when the .json is missing or broken; {} when neither parses. |
| 90–96 | `migrate(data: Dictionary)` | func | Lifts an older save to SAVE_VERSION one version at a time (none yet: version 1 is the first). |
| 99–111 | `load_slot(s: int)` | func | Loads a slot into Profile (a fresh profile when the slot is empty) and makes it active; returns the saved run or null. |
| 114–123 | `slot_info(s: int)` | func | Short facts of a slot for the profile picker ({} when empty). |
| 126–132 | `_write_meta()` | func | Remembers the last active slot. |
| 135–143 | `last_slot()` | func | Last active slot (0 when unknown). |

### game/autoload/stat_system.gd (85 satır)

_extends Node — Stat aggregation (GDD 3.6 / 15.3): pct stats add within a source and multiply across sources._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 8–26 | `rebuild(run: RunState)` | func | Rebuilds all sources from the profile and the current run (run may be null). |
| 29–45 | `_add_passives(run: RunState)` | func | Element passives of classes on the field (GDD 4.4): base x P(L) x Evolved bonus x stacking x passive power. |
| 48–60 | `put(source: String, stat: String, v: float)` | func | Adds a value from one source; "stat:a+b" is split into two class stats. |
| 63–68 | `mult(stat: String)` | func | Product over sources of (1 + sum within source). |
| 71–75 | `add(stat: String)` | func | Plain sum, capped by stats.json (Endless caps are applied by callers). |
| 78–80 | `raw(stat: String)` | func | Plain sum without the stats.json cap (callers apply their own cap, as sim.py does). |
| 83–85 | `flag(stat: String)` | func | True when a flag stat is on. |

### game/autoload/steam_bridge.gd (70 satır)

_extends Node — Steamworks wrapper (GDD 14.6): uses GodotSteam when its "Steam" singleton exists and Steam starts; otherwise it is_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–8 | `CHECK_SIGNALS` | const | EventBus signals after which achievement conditions may have changed (kills are counted per wave). |
| 15–29 | `_ready()` | func | Starts Steam when GodotSteam is present and listens for events that can unlock achievements. |
| 32–35 | `_process(_delta: float)` | func | Steam callbacks every frame while Steam runs. |
| 38–43 | `queue_check()` | func | Checks the achievement conditions once at the end of this frame (several events in one frame check once). |
| 46–49 | `_check()` | func | Deferred achievement check. |
| 52–59 | `_report(id: String)` | func | Reports one unlocked achievement to Steam. |
| 62–70 | `sync_all()` | func | Re-sends every achievement of the loaded profile (Steam ignores ones already set), then checks for new ones. |

### game/scenes/main.gd (330 satır)

_extends Control — Root scene: switches between Main Menu, Realm, Summary, cutscenes, Node Tree and Rebirth; Settings opens over any_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 11–141 | `_ready()` | func | Sets locale and theme, loads the last profile slot (developer flags use a throwaway profile) and opens the menu. |
| 144–149 | `_dev_args(args: PackedStringArray)` | func | True when the command line asks for a developer run (it must not touch the player's save). |
| 152–157 | `show_menu()` | func | Opens the main menu (Continue when a saved run waits). |
| 160–169 | `revive()` | func | Revive: starts a run from F1 and opens the Realm; a saved run continues from the start of its floor instead. |
| 172–177 | `_select_profile(slot: int)` | func | Switches the active profile slot: the current one is saved, the chosen one loaded. |
| 180–193 | `open_settings()` | func | Opens Settings over the current screen; in a run the game pauses first (the Pause overlay waits under it). |
| 196–201 | `close_settings()` | func | Closes the Settings layer. |
| 204–210 | `quit_to_menu()` | func | Pause → Quit: saves, stops the run and opens the menu, where Continue resumes from the start of the floor. |
| 213–226 | `_unhandled_key_input(event: InputEvent)` | func | Esc always opens Settings (and closes it again); it cannot be rebound. F12 opens the developer menu (debug builds). |
| 229–238 | `toggle_dev_menu()` | func | Developer menu (F12, debug builds only; GDD 12.5): opens or closes it; a test profile rebuilds the main menu. |
| 241–259 | `_on_run_ended(reason: StringName, _floor_num: int)` | func | After a run ends: the Prologue plays its cutscene, then the Node Tree; the gate boss opens the Rebirth screen (the |
| 262–270 | `_play_cutscene(keys: Array, title_key: String, label_key: String, after: Callable)` | func | Plays a panel cutscene (empty keys = the Prologue's own), then `after` (Node Tree when not valid). |
| 273–275 | `show_ascension()` | func | Opens the Eternal Ascension screen (Endless; from the Node Tree or after the F999 Final Boss). |
| 278–280 | `show_rebirth()` | func | Opens the Rebirth screen (offer after the gate boss, or the Rebirth Tree from the Node Tree). |
| 283–290 | `_on_screen_finished()` | func | A screen's "finished": a cutscene goes where it was told, every other screen to the Node Tree. |
| 293–295 | `show_nodes()` | func | Opens the Node Tree. |
| 298–320 | `_set_screen(c: Control)` | func | Replaces the current screen. |
| 323–330 | `_shot_later(arg: String)` | func | Developer screenshot: waits (optional "path:seconds"), saves the viewport as PNG and quits. |

### game/scenes/main.tscn (10 satır)

_kök: Main (Control) · 1 node · script: res://scenes/main.gd_

### game/scenes/realm/realm.gd (102 satır)

_extends Control — Realm screen: the world fills the field (left 900 px) under a floating HUD; right purchase panel (380 px)._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `settings_requested` | signal | Settings was asked for from the Pause overlay. |
| 6–7 | `quit_requested` | signal | Quit to the main menu was asked for from the Pause overlay. |
| 16–51 | `_ready()` | func | Builds the screen tree in code. |
| 54–68 | `open_cards()` | func | Opens the Card Pick layer over the whole screen when a right waits (Select Card, K key). |
| 71–86 | `_process(_delta: float)` | func | The Pause overlay follows RunManager.paused (Pause key, HUD button, Esc); it closes when the run ends. |
| 89–102 | `_unhandled_key_input(event: InputEvent)` | func | Keyboard shortcuts (GDD 12.3, rebindable in Settings): Pause, Continuous Wave, Select Card; F5 cycles game speed |

### game/scenes/realm/world_view.gd (269 satır)

_extends Node2D — Draws the world (fills the Realm field) with placeholder shapes and forwards mouse input to RunManager._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `TILE` | const | Checker tile size of the placeholder ground in world px. |
| 6–7 | `NUMBER_LIFE` | const | Floating number lifetime in seconds. |
| 8–9 | `RING_LIFE` | const | Strike ring lifetime in seconds. |
| 10–11 | `SHOT_LIFE` | const | Majimon shot travel time in seconds. |
| 12–13 | `FORMATION_X` | const | Army formation slots left of the hero (world px, front column first; GDD 13.2: x 24-150). |
| 14–14 | `FORMATION_Y` | const |  |
| 22–23 | `BG_BASE` | const | Dark base mixed with the region colour for the ground. |
| 26–32 | `_ready()` | func | Subscribes to combat feedback signals. |
| 35–55 | `_process(delta: float)` | func | Updates cursor, effects and redraws every frame. |
| 58–63 | `_unhandled_input(event: InputEvent)` | func | A click inside the world queues one manual mouse strike. |
| 66–114 | `_draw()` | func | Draws ground, hero, army, enemies, shots, rings and numbers. |
| 117–143 | `_draw_boss_kit()` | func | Boss kit effects (GDD 3.4): Heavy Strike warning ring on the hero, Flame Breath cone, projectiles (shootable), |
| 146–171 | `_draw_army()` | func | One sprite per form on the field (xN counter or ★), at most visible_army_max, then a "+N" badge (GDD 13.2). |
| 174–179 | `_draw_tag(p: Vector2, tag: String, gold: bool)` | func | The xN / ★N counter under a form. |
| 182–202 | `_draw_bolt(sh: Dictionary, k: float, c: Color)` | func | Bolts in flight to one target; x3 volley = several bolts (Focus: all to one enemy, Spread: one per enemy), |
| 205–209 | `_slot_pos(i: int)` | func | Formation slot i: columns from the hero outward, rows centre / up / down. |
| 212–227 | `_draw_ground(col: Color)` | func | Checkered placeholder ground tinted by the region element (UI reference look), scrolling while walking. |
| 230–237 | `_on_damage(pos: Vector2, amount: float, crit: bool)` | func | Adds a floating damage number. |
| 240–255 | `_on_shot(cid: String, evolved: bool, target: Vector2, skill: bool, bolts: int)` | func | A Majimon form fired at one target: bolts from its formation slot (or a ring for skills). |
| 258–260 | `_on_strike(pos: Vector2, radius: float)` | func | Adds a strike ring. |
| 263–269 | `_on_card_effect(kind: StringName, pos: Vector2, radius: float)` | func | A card mechanic fired: a ring in the card's colour (radius 0 = the kind's default size). |

### game/scenes/ui/achievement_toast.gd (80 satır)

_extends CanvasLayer — Achievement toast (GDD 14.6): a card slides in at the top of any screen when an achievement unlocks; several_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–6 | `SHOW_S` | const | Seconds each toast stays fully visible. |
| 7–8 | `FADE_S` | const | Slide / fade time. |
| 17–51 | `_ready()` | func | Builds the hidden card and listens for unlocks. |
| 54–58 | `_on_unlocked(id: String)` | func | Queues an unlock and starts showing if idle. |
| 61–80 | `_next()` | func | Shows the next queued achievement: slide down, wait, fade out. |

### game/scenes/ui/ascension_screen.gd (244 satır)

_extends Control — Eternal Ascension screen (GDD 8, 12.1; UI reference Ascension): Endless level, record, enemy shift, Endless RC_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–6 | `revive_pressed` | signal | Player chose Revive. |
| 7–8 | `finished` | signal | Back to the Node Tree. |
| 10–11 | `PAD` | const | Screen padding and the width inside it. |
| 12–12 | `INNER_W` | const |  |
| 13–14 | `BAR_H` | const | Bar geometry inside the progress section. |
| 15–16 | `ROWS` | const | Rows of boss thresholds (two per row). |
| 19–24 | `_ready()` | func | Builds the screen from the profile. |
| 27–60 | `_build_header()` | func | Title "Eternal Ascension N", record pill, Eternity Complete badge, Back and Revive. |
| 63–83 | `_build_tiles()` | func | Three info tiles: enemy shift, Endless RC thresholds, Eternal Power. |
| 86–126 | `_tile(icon: String, sq: Color, glyph: Color, caption: String, value: String, gold: bool)` | func | One tile: coloured icon square, then caption + value (gold tile: title first, gold caption under it). |
| 129–182 | `_build_progress()` | func | Progress section: F201 -> F999 bar with record, next Milestone and Final Boss marks, the next boss thresholds and |
| 185–203 | `_build_thresholds(sec: Control, a2: int, last: int)` | func | Boss thresholds around the paid one: earned ones show "RC earned", the next one is gold with "Next". |
| 206–244 | `_threshold_row(F: int, earned: bool, is_next: bool, w: float)` | func | One threshold row: floor name (Boss / Milestone / Final Boss) and its state. |

### game/scenes/ui/card_picker.gd (269 satır)

_extends Control — Card Pick layer (UI reference 07, GDD 9.1 / 12.1): opened from Select Card over the Realm; the game waits while open._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–6 | `closed` | signal | The layer closed (Later, or no right left). |
| 8–8 | `CARD_GAP` | const |  |
| 9–9 | `ART_H` | const |  |
| 19–76 | `_ready()` | func | Builds the layer and shows the current offer. |
| 79–82 | `_centered(l: Label)` | func | Centers a label's text. |
| 85–102 | `_foot_button(text: String)` | func | Dark footer button (Reroll, Later). |
| 105–137 | `_show()` | func | Fills header, cards and footer from the current offer; closes when no right waits. |
| 140–207 | `_card(id: String, idx: int, w: float)` | func | One card button: rarity art with pill, name, description, stack text, key hint and stack bar. |
| 210–221 | `_req_classes(c: Dictionary)` | static func | Classes named by a card's requirement (class:x, classes:a+b). |
| 224–241 | `_draw_art(a: Control, c: Dictionary, rc: Color)` | func | Placeholder art (no card pictures yet): rarity-tinted panel with element orbs or a rarity gem. |
| 244–247 | `_pick(id: String)` | func | Picks a card; shows the next right (or the Double Card pick), closes when none is left. |
| 250–254 | `close()` | func | Later: closes the layer; waiting rights stay in Select Card. |
| 257–269 | `_unhandled_key_input(event: InputEvent)` | func | Keys 1-4 pick a card; the Select Card key or Esc closes (Later). |

### game/scenes/ui/cutscene.gd (163 satır)

_extends Control — Panel cutscene (Prologue "Realm Collapse", GDD 6.2/11, UI reference): cards revealed one by one; click/Space next, Skip._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `finished` | signal | The cutscene finished or was skipped. |
| 19–50 | `_ready()` | func | Builds the title, cards, progress dots and Skip. |
| 53–75 | `_make_card(i: int, pos: Vector2, sz: Vector2)` | func | One story card: placeholder picture, number badge and text. |
| 78–121 | `_draw_picture(c: Control, i: int)` | func | Placeholder story pictures drawn with simple shapes (art replaces them later). |
| 124–133 | `_draw_dots()` | func | Progress dots: done cards are long gold bars. |
| 136–140 | `_show()` | func | Reveals cards up to the current index; later ones stay dim. |
| 143–149 | `_advance()` | func | Next card, or finish after the last one. |
| 152–156 | `_gui_input(event: InputEvent)` | func | Click anywhere advances. |
| 159–163 | `_unhandled_key_input(event: InputEvent)` | func | Space advances. |

### game/scenes/ui/dev_menu.gd (75 satır)

_extends CanvasLayer — Developer menu (GDD 12.5, 14.6): F12 in debug builds only. Loads the late-game test profiles, adds currencies and_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 6–7 | `profile_changed` | signal | Main scene asks to rebuild the current screen after a profile change. |
| 12–38 | `_ready()` | func | Builds the panel. |
| 41–48 | `_add(text: String, cb: Callable)` | func | One menu button. |
| 51–56 | `_load(kind: String)` | func | Loads a test profile (no save file is touched unless the slot is saved later) and rebuilds the screen. |
| 59–65 | `_add_moncoin()` | func | Adds MonCoin to the running run (1000 Front-row drops of the current floor). |
| 68–75 | `_next_boss()` | func | Fights the boss of the current ten-floor block now. |

### game/scenes/ui/fusion_page.gd (670 satır)

_extends Control — Fusion tab of the right panel (GDD 4.5, 5.4, 12.2; UI reference RealmFusion): Fusion Table with Inventory and the_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 6–7 | `SUBTABS` | const | Sub-tab label keys. |
| 8–9 | `CHIPS_SHOWN` | const | Excluded Classes chips shown before the "+N" chip. |
| 10–11 | `RULES_H` | const | Height of the Reserve / Excluded box at the bottom. |
| 45–65 | `_ready()` | func | Builds the sub-tabs, the three pages and the rules box (size is set by the panel before it enters the tree). |
| 68–89 | `_build_subtabs()` | func | Segmented Fusion Table / Collection / Favorites switch. |
| 92–102 | `_select(i: int)` | func | Shows one sub-tab. |
| 107–181 | `_build_table(pg: Control)` | func | Inventory grid (NovajiMon and the unlocked elements with their ★) and the table card. |
| 184–204 | `_slot_tile(k: int)` | func | One round table slot: 0 = NovajiMon (faint silhouette until it has a star), 1-2 = the chosen elements. |
| 207–248 | `_sync_inventory()` | func | Rebuilds the Inventory tiles when the set of unlocked classes changes. |
| 251–263 | `_toggle_slot(cid: String)` | func | Puts an element on the table or takes it off (the second slot is replaced when both are full). |
| 266–270 | `_table_recipe()` | func | Recipe on the table, or "" when two different elements are not chosen. |
| 273–281 | `_on_fuse()` | func | Fuses the recipe on the table; an element whose last star went into it leaves its slot. |
| 284–291 | `_draw_result()` | func | Draws the result: the Fusion form, or a faint "?" body for an undiscovered recipe. |
| 294–340 | `_refresh_table(run: RunState)` | func | Inventory badges, slot drawings, result line, fee, status and the Fuse button. |
| 345–377 | `_build_collection(pg: Control)` | func | 28 recipe tiles in 4 columns; undiscovered ones show "???"; a discovered one toggles its favourite. |
| 380–390 | `_draw_coll_tile(b: Button, fid: String)` | func | A Collection tile: the Fusion body and its name (discovered), a ★ corner for favourites. |
| 393–414 | `_refresh_collection(run: RunState)` | func | Collection header and tile states. |
| 419–458 | `_build_favorites(pg: Control)` | func | Auto-Fusion Favorite switch and one row per favourite with a one-click Fuse. |
| 461–506 | `_sync_favorites()` | func | Rebuilds the favourite rows when the list changes. |
| 509–543 | `_refresh_favorites(run: RunState)` | func | Switch state and per-favourite status (stars, Ready / Missing) and Fuse price. |
| 548–588 | `_build_rules()` | func | Fusion Reserve slider (0..fusion_reserve_max) and Excluded Classes chips with a "+N" popup of every class. |
| 591–611 | `_chip(cid: String)` | func | A class chip: red with "×" when excluded; click toggles. |
| 614–626 | `_chip_order()` | func | Unlocked classes, excluded ones first. |
| 629–657 | `_refresh_rules()` | func | Rebuilds the chip row (and the popup) when exclusions or unlocked classes change. |
| 660–670 | `refresh()` | func | Refreshes the visible sub-tab and the rules box. |

### game/scenes/ui/hint_bubble.gd (59 satır)

_class_name HintBubble · extends PanelContainer — One-time FTUE hint (GDD 12.4): a gold bubble with a short line that fades after a few seconds._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–6 | `SHOW_SECONDS` | const | Seconds a hint stays on screen. |
| 12–31 | `make(pos: Vector2, width: float)` | static func | Builds a hidden bubble of the given width at a position. |
| 34–41 | `show_once(id: String)` | func | Shows the hint id once per profile (Profile.hint_once); returns true when it was shown. |
| 44–47 | `dismiss()` | func | Hides the bubble now. |
| 50–52 | `showing()` | func | True while the bubble is on screen. |
| 55–59 | `_process(delta: float)` | func | Counts down and hides. |

### game/scenes/ui/hud.gd (473 satır)

_extends Control — Realm HUD floating over the field (UI reference): floor and wave cards, icon buttons, coin pills, notices, HP card._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `cards_requested` | signal | Select Card was pressed (the Realm opens the Card Pick layer). |
| 42–65 | `_ready()` | func | Builds the HUD widgets. |
| 68–76 | `_card(pos: Vector2, sz: Vector2)` | func | A floating card at a rect. |
| 79–102 | `_build_floor_card()` | func | Region swatch, region name, floor number and zone badge. |
| 105–122 | `_build_wave_card()` | func | Wave label, rage badge and progress segments. |
| 125–150 | `_build_buttons()` | func | Continuous Wave, Retreat and Pause buttons (top right). |
| 153–183 | `_build_coins()` | func | MonCoin, NodeCoin, MutateCoin and (Act 2) Rebirth Coin pills. |
| 186–208 | `_build_notice()` | func | Toast card for Boss Pass and Blitz guard notices. |
| 211–268 | `_build_select_card()` | func | Select Card tile with its waiting badge (top right of the field, under the buttons), the Auto-pick notice in the |
| 271–275 | `_on_card_earned(_pending: int)` | func | A right arrived: the badge bounces once; the first right of the profile shows the hint (GDD 9.1). |
| 278–285 | `_on_card_picked(id: String, auto: bool)` | func | Auto-Pick notice for 2 s in the Select Card corner, tinted with the card's rarity. |
| 288–322 | `_build_hp_card()` | func | Bottom HP card: heart, HP text, regen, armor and the HP bar. |
| 325–374 | `_process(delta: float)` | func | Refreshes texts from the run each frame (UI only reads state). |
| 377–399 | `_ftue(run: RunState, st: int)` | func | FTUE hints that wait for a moment in play (GDD 12.4); each shows once per profile, one at a time. |
| 402–405 | `_blitz_to()` | func | Last Blitz floor of this run. |
| 408–424 | `_update_zone()` | func | Zone badge: BLITZ / CRUISE / New Ground, only once a Record Boss exists. |
| 427–445 | `_draw_segments()` | func | Wave (or Blitz floor) progress segments. |
| 448–455 | `_notify(text: String, warn := false)` | func | Shows a short notice toast; warn = boss threat style (red tile, bolt icon). |
| 458–461 | `_on_boss_passed(f: int)` | func | Boss Pass notice. |
| 464–466 | `_on_blitz_ended(_f: int)` | func | Blitz guard notice. |
| 469–473 | `_on_class_evolved(cid: String, _stars: int)` | func | Evolve notice with the class's total stars. |

### game/scenes/ui/main_menu.gd (219 satır)

_extends Control — Main menu (UI reference): Majimon logo, Revive (no Start/Play, GDD 2.2) or Continue for a saved run (GDD 14.3),_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–6 | `revive_pressed` | signal | Player pressed Revive (or Continue). |
| 7–8 | `profile_selected(slot: int)` | signal | Player chose another profile slot. |
| 9–10 | `settings_requested` | signal | Player opened Settings. |
| 18–54 | `_ready()` | func | Builds the menu. |
| 57–75 | `_menu_button(parent: Node, key: String, icon: String, h: float, gold: bool)` | func | One menu button with an icon on the left. |
| 78–111 | `_build_profile_card()` | func | Profile card: best floor, record boss, rebirths, NodeCoin. |
| 114–116 | `show_slots()` | func | Opens the profile slot picker. |
| 119–121 | `_display_name()` | func | Hero name, or "Profile N" while unnamed. |
| 124–173 | `_build_slots()` | func | Profile slot picker (hidden until Profile is pressed): three save slots and the active hero's name. |
| 176–198 | `_stat_row(parent: Node, key: String, value: String, col: Color, icon: String)` | func | One inset "label ... value" row; returns the value label. |
| 201–211 | `_draw_stage()` | func | Centre stage: spotlight with the hero and two placeholder Majimon (shapes until art arrives). |
| 214–219 | `_unhandled_key_input(event: InputEvent)` | func | Enter starts a run (GDD 12.3 shortcut). |

### game/scenes/ui/node_tree_screen.gd (549 satır)

_extends Control — Node Tree screen (GDD 6.1, UI reference): pan/zoom tree from nodes.json grid, detail panel with Buy, free Respec, Reviv…_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `revive_pressed` | signal | Player chose Revive. |
| 6–7 | `rebirth_pressed` | signal | Player opened the Rebirth screen (offer or Rebirth Tree; Act 2). |
| 8–9 | `ascension_pressed` | signal | Player opened the Eternal Ascension screen (Endless). |
| 11–12 | `CELL` | const | Grid cell size in pixels at zoom 1. |
| 13–14 | `TILE` | const | Node tile size at zoom 1. |
| 15–16 | `VIEW_RECT` | const | Tree canvas rect on screen. |
| 17–20 | `BRANCH` | const | Branch colour and placeholder icon. |
| 22–23 | `OWNED` | const | Tile border colours by state (legend). |
| 24–24 | `AFFORDABLE` | const |  |
| 25–25 | `LOCKED` | const |  |
| 43–83 | `_ready()` | func | Builds the top bar, tree canvas, detail panel and dialogs. |
| 86–130 | `_build_top_bar()` | func | Title, coin pills, Respec and Revive. |
| 133–150 | `_coin_pill(parent: Node, icon: String, col: Color)` | func | Inset pill with a coin icon; returns its value label. |
| 153–181 | `_make_tile(n: Dictionary)` | func | One node tile (button) with icon, level badge, name and requirement label. |
| 184–193 | `_state(id: String)` | func | Tile state: "owned", "affordable", "open", "locked" or "hidden". |
| 196–198 | `_sealed(id: String)` | func | True for a node sealed until the first Rebirth (no Act 1 spoilers). |
| 201–259 | `_refresh()` | func | Restyles every tile and the detail panel. |
| 262–269 | `_badge_box(col: Color)` | func | Badge style: dark pill with a coloured border. |
| 272–288 | `_draw_links()` | func | Links between visible nodes; owned links take the branch colour. |
| 291–354 | `_build_detail()` | func | Right-hand detail panel: icon, branch, name, level, description, next costs, Buy, legend. |
| 357–403 | `_build_templates(v: VBoxContainer)` | func | Node Template block (GDD 6.1): five slot chips, Save Template and Load Template (respec + cheapest-first rebuy). |
| 406–416 | `_refresh_templates()` | func | Highlights the selected template slot; Load works only on a saved slot. |
| 419–436 | `_cost_row(parent: Node)` | func | Inset row "Next: Lv N ... Cost: X"; returns {panel, a, b}. |
| 439–449 | `_legend(parent: Node, key: String, col: Color, dashed: bool)` | func | One legend entry: outlined square swatch and label. |
| 452–499 | `_update_detail()` | func | Fills the detail panel for the selected node. |
| 502–507 | `_on_tile(id: String)` | func | Selects a node on click (ignored after a drag). |
| 510–515 | `_first_affordable()` | func | First node the player can buy now (default selection), else the Root. |
| 518–527 | `_view_input(event: InputEvent)` | func | Zoom with the wheel around the cursor. |
| 530–543 | `_input(event: InputEvent)` | func | Left-drag pans the tree; tracked globally so presses on node tiles still start a pan. |
| 546–549 | `_process(_delta: float)` | func | Refreshes the coin pills. |

### game/scenes/ui/pause_menu.gd (104 satır)

_extends Control — Pause overlay (UI reference "Pause"): shown while the run is paused; Resume, Settings, Retreat, Quit to the menu._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `settings_requested` | signal | Settings was chosen. |
| 6–7 | `quit_requested` | signal | Quit to the main menu was chosen (the run resumes later from the start of the floor). |
| 10–54 | `_ready()` | func | Dims the screen and builds the centred card. |
| 57–97 | `_row(v: VBoxContainer, text: String, icon: String, hint: String, style: String)` | func | One wide button: icon, text and a dim hint on the right (style "gold", "red" or plain). |
| 100–104 | `_unhandled_key_input(event: InputEvent)` | func | The pause key resumes. |

### game/scenes/ui/rebirth_screen.gd (425 satır)

_extends Control — Rebirth screen (GDD 7, 12.1; UI reference Rebirth): left card offers the Rebirth after the gate boss (Rebirth /_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 6–7 | `finished` | signal | Back to the Node Tree (Later, Continue or Back). |
| 9–10 | `PINK` | const | Pink accents of the reference. |
| 11–11 | `PINK_TEXT` | const |  |
| 12–13 | `TREE_RECT` | const | Rebirth Tree panel rectangle and tile sizes. |
| 14–14 | `ROOT_TILE` | const |  |
| 15–15 | `TILE` | const |  |
| 16–17 | `PATH_X` | const | Column centre x (inside the tree panel) of each path, and tile row y. |
| 18–18 | `ROW_Y` | const |  |
| 19–20 | `PATH_ICON` | const | Placeholder glyph per path. |
| 34–46 | `_ready()` | func | Builds both halves. |
| 49–66 | `_backdrop()` | func | Purple radial backdrop of the reference. |
| 71–133 | `_build_left()` | func | The left card for the current mode (offer, done, or a look from the Node Tree). |
| 136–156 | `_gain_box(big: String, small: String)` | func | Pink box with the Rebirth Coin icon, a big line and the coin multipliers. |
| 159–177 | `_info_box(title_key: String, body_key: String, col: Color, title_col: Color)` | func | Tinted Resets / Keeps box. |
| 180–190 | `_button(parent: Control, key: String, pink: bool)` | func | A big bottom button: pink (Rebirth) or plain. |
| 193–207 | `_style_pink(b: Button, radius: int)` | func | Pink button style (Rebirth, RC buys). |
| 210–216 | `_on_rebirth()` | func | Rebirth: profile resets and +RC (Profile.do_rebirth); the card turns to Continue and the tree to spending. |
| 221–248 | `_build_tree()` | func | Tree panel: title, path labels, connector layer, tiles laid out from the parent links, and the detail box. |
| 251–279 | `_layout()` | func | Tile centres: Root on top; each path's first node in its column, its children left/right below, their children |
| 282–312 | `_make_tile(n: Dictionary)` | func | One RC node tile: icon by path, cost badge while not owned. |
| 315–329 | `_draw_links()` | func | Elbow connectors from each parent down to its children. |
| 332–360 | `_build_detail()` | func | Detail box at the bottom: name, effect, state and the Buy button. |
| 363–395 | `_refresh()` | func | Tile looks, subtitle, connectors and the detail box. |
| 398–425 | `_update_detail()` | func | Name, effect, state line and Buy for the selected node. |

### game/scenes/ui/right_panel.gd (661 satır)

_extends Panel — Right purchase panel (UI reference): diamond tabs, Upgrade rows (Mouse, Vitality, Majimon Power, Passives),_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–6 | `MODES` | const | Buy modes: 1, 10, -1 = Max. |
| 7–10 | `LINES` | const | Fixed upgrade lines: line id, icon, icon tile colour, icon colour, detail key, multiplier function. |
| 12–13 | `TABS` | const | Tabs: label key, icon. Tab 3 (Fusion) shows "???" and a lock until Elemental Fusion (Root) is bought. |
| 14–18 | `AUTO` | const | Auto strip: switch key, small label key, label key, tooltip key, node or rebirth node that unlocks it. |
| 20–21 | `ROW_BG` | const | Row background and the blue Evolve button colour. |
| 22–22 | `EVOLVE_BLUE` | const |  |
| 43–61 | `_ready()` | func | Builds the panel. |
| 64–74 | `_unhandled_key_input(event: InputEvent)` | func | Tab keys (default 1/2/3, rebindable) switch tabs (GDD 12.3); the Fusion tab stays locked in Act 1. |
| 77–105 | `_build_tabs()` | func | Diamond tabs with labels under them; each is a flat button over the diamond. |
| 108–111 | `_select_tab(i: int)` | func | Switches tab when it is open. |
| 114–121 | `_tab_open(i: int)` | func | A tab can be opened: Upgrade always, MajiMon with the first class, Fusion with Elemental Fusion (Root). |
| 124–129 | `_majimon_open()` | func | The MajiMon tab opens with the first unlocked class (NajiMon comes with the Root). |
| 132–161 | `_style_tabs()` | func | Restyles tabs after a switch or an unlock. |
| 164–178 | `_build_upgrade_page()` | func | Upgrade tab: x1/x10/Max and a scrolling list of rows. |
| 181–187 | `_scroll(pos: Vector2, sz: Vector2)` | func | A vertical scroll area without a visible horizontal bar. |
| 190–217 | `_sync_upgrade_rows()` | func | Rebuilds the Upgrade rows when the set of lines changes (classes join, passives open). |
| 220–225 | `_section(text: String)` | func | Small section heading inside a list. |
| 228–250 | `_build_modes()` | func | Segmented x1 / x10 / Max control. |
| 253–262 | `_icon_tile_shape(icon: String, tile_col: Color, icon_col: Color)` | func | Icon tile with a vector icon. |
| 265–275 | `_icon_tile_majimon(cid: String, sz := 42.0)` | func | Icon tile with the class's placeholder Majimon (Evolved look once it has stars). |
| 278–305 | `_make_row(line: String, tile: Control, title: String, detail_key: String, fn: String)` | func | One upgrade row: icon tile, name, level detail and the gold buy button. |
| 308–321 | `_gold_button(min_size: Vector2)` | func | Gold buy button with a MonCoin icon on its left. |
| 324–344 | `_build_majimon_page()` | func | MajiMon tab: army header and a card per unlocked class. |
| 347–361 | `_sync_cards()` | func | Rebuilds class cards when the unlocked set changes. |
| 364–425 | `_make_card(cid: String)` | func | One class card: icon, name, kit line, status, Evolve progress segments, Buy and Evolve buttons. |
| 428–440 | `_draw_segments(c: Control, cid: String)` | func | Evolve progress: one segment per required unit, filled by base units on the field. |
| 443–486 | `_refresh_card(cid: String)` | func | Refreshes one class card. |
| 489–503 | `_refresh_mode(b: Button, cid: String, has_volley: bool)` | func | Focus / Spread switch of a class card: Focus gold, Spread in the element colour; hidden before the first volley. |
| 506–537 | `_build_auto_strip()` | func | Realm Auto strip: three switch tiles at the bottom. |
| 540–547 | `_draw_switch(c: Control, key: String)` | func | Draws an on/off switch. |
| 550–555 | `_buy(line: String)` | func | Buys the current mode amount of a line. |
| 558–568 | `_style_modes()` | func | Restyles the x1/x10/Max buttons after a mode change. |
| 571–593 | `_process(_delta: float)` | func | Refreshes tabs, prices, levels, cards and switch states. |
| 596–623 | `_refresh_rows()` | func | Upgrade rows: level detail and the buy button for the current mode. |
| 626–649 | `_refresh_auto()` | func | Auto strip tiles: lock state, switch and tooltip. |
| 652–656 | `_unlocked(id: String)` | func | True when the node (or rebirth node) behind a switch is owned. |
| 659–661 | `_unlock_name_key(id: String)` | func | String key of the unlocking node's name. |

### game/scenes/ui/settings_screen.gd (287 satır)

_extends Control — Settings screen (GDD 12.3, UI reference "Settings"): Display, Audio and Controls columns; every change is saved at_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–6 | `closed` | signal | Player left the screen (Back button; Esc is handled by main.gd). |
| 8–13 | `DISPLAY` | const | Display segments: settings key, label key, [value, text key] choices. |
| 15–16 | `AUDIO` | const | Audio sliders: settings.audio key and label key. |
| 17–18 | `COLS` | const | Column x positions and widths (1.05 : 0.9 : 1.05 as in the reference). |
| 19–20 | `CAPTION` | const | Muted caption colour of the reference. |
| 26–31 | `_ready()` | func | Full-screen layer with the backdrop; the columns are built from the current settings. |
| 34–62 | `_build()` | func | Builds the header and the three columns. |
| 65–70 | `_rebuild()` | func | Rebuilds after a change (deferred: the pressed button is part of the old tree). |
| 73–86 | `_column(i: int, key: String, sep: int)` | func | One column card with its heading; returns the content box. |
| 89–111 | `_build_display(v: VBoxContainer)` | func | Display: four segmented choices and the Auto-skip Seen Cutscenes switch. |
| 114–144 | `_segment(v: VBoxContainer, key: String, label_key: String, opts: Array)` | func | Label and a row of choice buttons in an inset; the current value is gold. |
| 147–153 | `_set_value(key: String, val: Variant, redraw: bool)` | func | Stores a setting, applies it, saves and (for segments) redraws the choices. |
| 156–188 | `_build_audio(v: VBoxContainer)` | func | Audio: Master, Music and Sound Effects sliders (0–100) with their value. |
| 191–258 | `_build_controls(v: VBoxContainer)` | func | Controls: one row per action with its key (click, then press a key), the fixed Esc row, note and Reset to Default. |
| 261–273 | `_key_row(parent: Node, waiting: bool)` | func | Inset row for one key binding (gold-tinted while it waits for a key); returns the row with its HBox. |
| 276–287 | `_input(event: InputEvent)` | func | While a row waits, the next key press is bound to it (Esc cancels); nothing else sees that press. |

### game/scenes/ui/summary.gd (138 satır)

_extends Control — Run Summary (GDD 2.5, UI reference): stat tiles, coins earned, hint chips; Upgrade (Node Tree) or Revive._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `revive_pressed` | signal | Player chose Revive. |
| 6–7 | `upgrade_pressed` | signal | Player chose Upgrade (open the Node Tree). |
| 10–64 | `_ready()` | func | Builds the summary from RunManager.run. |
| 67–81 | `_tile(parent: Node, key: String, value: String, hot: bool)` | func | Big stat tile; the first one is highlighted. |
| 84–103 | `_coin_row(parent: Node, icon: String, key: String, value: String, col: Color)` | func | Inset row: coin icon, label, gain on the right. |
| 106–120 | `_button(parent: Node, key: String, icon: String, gold: bool)` | func | Wide action button with an icon. |
| 123–129 | `_affordable_nodes()` | func | Number of Nodes the player can buy right now (encourages the Upgrade path, GDD 2.5). |
| 132–138 | `_unhandled_key_input(event: InputEvent)` | func | The Revive key (default R) = quick Revive on the Summary (GDD 12.3 shortcut). |

### game/scripts/combat/army.gd (494 satır)

_class_name Army · extends RefCounted — Majimon army in combat: one shooter per form (base / Evolved) with discrete attacks, skills and status effects (GDD 3.1…_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 15–29 | `rebuild(run: RunState, F: int)` | func | Rebuilds the shooters for floor F, keeping attack and skill timers of forms that stay. |
| 32–69 | `form_list(run: RunState, F: int)` | static func | Every form on the field with its per-hit damage (boss bonus excluded), rate, crit and kit values (GDD 3.7); |
| 72–111 | `_fusion_form` | static func | A Fusion shooter (sim.compute_power): power of the spent stars' units x evolve_power_mult x transfer, class |
| 114–116 | `_class_mult_raw(run: RunState, cid: String)` | static func | Class damage multiplier without the region advantage: Node/card class bonus x Majimon Power level. |
| 119–121 | `has_elem(f: Dictionary, el: String)` | static func | True when a form carries an element (a Fusion carries both of its own). |
| 124–137 | `_form` | static func | One shooter record; evolved forms read the evo_* columns of classes.json. |
| 140–156 | `card_fx(run: RunState)` | static func | Card mechanics for attacks (GDD 9.5): values from StatSystem; "rate" stats grow 1 + stacks x (value - 1). |
| 159–164 | `haste_cap(run: RunState, F: int)` | static func | Skill Haste cap: Chrono Overdrive card or Endless raises it (GDD 3.7). |
| 167–171 | `decree_mult(run: RunState)` | static func | Sovereign's Decree card: damage x(1 + decree_per_star x weighted stars; a Fusion star counts fusion_star_weight). |
| 174–176 | `form_dps(f: Dictionary)` | static func | Expected damage per second of a form against one target (crit averaged; used for DoT and the sim mirror). |
| 179–234 | `expected(run: RunState, F: int, vs_boss: bool, force_auto := false)` | static func | Mirror of sim.compute_power (test 7 checks it to 1e-9; Blitz Overrun sums its DPS). force_auto: Auto-Strike assumed. |
| 237–283 | `tick(dt: float, cs: CombatSim, hero_max_hp: float)` | func | Advances attack and skill timers and resolves hits; returns the hero heal from Life skills this tick. |
| 286–302 | `_skill_cards(f: Dictionary, pool: Array[Dictionary], cs: CombatSim, base: float)` | func | Skill Echo (chance to recast at skill_echo_power) and Cataclysmic Convergence (every N-th skill: screen-wide nova). |
| 305–308 | `delay_front_skills(seconds: float)` | func | Wave Blast: the front formation column (first FRONT_SLOTS forms) waits longer for its skills (GDD 3.4). |
| 311–312 | `FRONT_SLOTS` | const | Forms in the front formation column (world_view draws three per column). |
| 315–321 | `_alive(list: Array[Dictionary])` | static func | Enemies of a list that are still alive. |
| 324–379 | `_attack(f: Dictionary, pool: Array[Dictionary], cs: CombatSim, skill: bool, power := 1.0)` | func | One attack or skill: primary takes full damage, extra targets (nearest to the primary) take sec (skills: full). |
| 382–393 | `_kinetic_burst(src: Dictionary, cs: CombatSim, raw: float)` | func | Kinetic Burst: a Naji crit sends a ripple around its target (damage share of the hit, small knockback). |
| 396–407 | `volley_shares(pool: Array[Dictionary], bolts: int, spread: bool)` | static func | Primary damage shares [enemy, weight]: Focus (or a single bolt) puts it all on the nearest enemy; Spread deals the |
| 410–414 | `_on_hit(f: Dictionary, e: Dictionary, cs: CombatSim, dps: float, primary: bool, share := 1.0)` | func | Hit effects of the form's elements (GDD 3.8; a Fusion applies both, GDD 4.5). dps: the form's hit DPS on this |
| 417–464 | `_element_hit(f: Dictionary, el: String, e: Dictionary, cs: CombatSim, dps: float, primary: bool, share: float)` | func | One element's hit effect. Control on hit (Knockback, Soak, Root) triggers with chance = the element's cc, its |
| 467–471 | `_on_skill(f: Dictionary, targets: Array[Dictionary], cs: CombatSim, base: float)` | func | Skill side effects: Earth stuns, Air pulls toward the primary target (Astral Storm: icicles on everyone in the vortex). |
| 474–494 | `_element_skill(f: Dictionary, el: String, targets: Array[Dictionary], cs: CombatSim, base: float)` | func | One element's skill side effect. |

### game/scripts/combat/boss_ai.gd (219 satır)

_class_name BossAI · extends RefCounted — Region Boss kit (GDD 3.4, 10.2): ability timers with the damage budget, Milestone Phase 2, projectiles, summons, regen._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 37–45 | `_init(e: Dictionary, F: int, ascension: int)` | func | Sets up the kit of the boss on floor F. |
| 48–50 | `ab(id: String)` | static func | Ability data row. |
| 53–55 | `busy()` | func | True while a damaging ability is still playing out (no overlap). |
| 58–82 | `tick(dt: float, cs: CombatSim)` | func | One step. Returns {"hits": Array of normal-damage multiples landing on the hero, "skill_delay": seconds}. |
| 85–87 | `_damaging(id: String)` | static func | Abilities that hit the hero (the damage budget applies to them). |
| 90–98 | `budget(id: String)` | static func | Total damage of an ability in normal-hit multiples (its budget). |
| 101–130 | `_use(id: String, cs: CombatSim, out: Dictionary)` | func | Starts an ability; damaging ones push the next normal hits back by their budget. |
| 133–155 | `_play(dt: float, out: Dictionary)` | func | Advances wind-ups, queued hits, breath pulses and projectile spawns. |
| 158–170 | `_move_projectiles(dt: float, out: Dictionary)` | func | Projectiles fly to the hero and hit on arrival. |
| 173–185 | `mouse_hit(center: Vector2, radius: float, dmg: float)` | func | A Mouse strike shoots down projectiles inside its circle (GDD 3.4); returns the positions of those destroyed. |
| 188–189 | `PROJECTILE_RADIUS` | const | Projectile body radius for Mouse hits and drawing. |
| 192–202 | `_phase_check()` | func | Milestone Phase 2 at phase_hp: faster attacks and shorter cooldowns (GDD 3.4). |
| 205–211 | `_regen(dt: float)` | func | Regeneration kit: heals regen_pct of Max HP per second unless Marked or Poisoned (GDD 3.4). |
| 214–219 | `poisoned(e: Dictionary)` | static func | True when an Earth form's Poison is on the enemy. |

### game/scripts/combat/combat_sim.gd (338 satır)

_class_name CombatSim · extends RefCounted — Logic-only battlefield: enemy records, spawning, movement, hits, status effects and enemy attacks (no nodes, no drawing…_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–6 | `HERO_POS` | const | Hero position in world pixels (GDD 13.1 scene layout; visual constant). |
| 7–8 | `LANE_SPREAD` | const | Vertical spread of enemy lanes around the hero line (world px). |
| 9–10 | `SWARM_OFFSET` | const | Swarm members are offset by this much inside their group (world px). |
| 11–15 | `STATUS` | const | Status fields every enemy record carries (GDD 3.8); timers count down in seconds. |
| 35–39 | `clear()` | func | Removes every enemy and resets the segment clock. |
| 42–64 | `add_wave(F: int, w: int, density: int, speed_mult: float, spawn_at: float, harmless: bool, asc: int = 0)` | func | Adds wave w of floor F (slot i spawns at spawn_at + i * slot_stagger_s). |
| 67–80 | `add_boss(F: int, speed_mult: float, asc: int = 0)` | func | Adds the floor boss and its region kit (BossAI). |
| 83–96 | `add_summons(boss: Dictionary, count: int, hp: float, role: String, F: int, asc: int)` | func | Royal Summons: role-r adds at the boss with hp each; they drop no coins and leave when the boss falls (GDD 3.4). |
| 99–101 | `dismiss_adds()` | func | Removes summoned adds (the boss fell) without coins. |
| 104–106 | `pos_of(e: Dictionary)` | static func | World position of an enemy record. |
| 109–126 | `advance(dt: float)` | func | Advances time: fast-spawn rule, then movement toward the stop distance (slow, root and stun apply). |
| 129–136 | `active()` | func | Spawned enemies sorted by distance to the hero (primary target first). |
| 139–149 | `hit(e: Dictionary, raw: float, primary: bool = true, majimon := false, crit := false)` | func | Applies already-multiplied damage to one enemy (GDD 3.7 order): resistance minus Shred, then Mark, then conditional |
| 152–155 | `effective_resist(e: Dictionary)` | static func | Resistance after Armor Shred (never below 0). |
| 158–169 | `cond_mult(e: Dictionary, majimon: bool)` | func | Conditional card multipliers on one enemy (GDD 3.7 step 4): low HP, slowed, armor broken, rooted; frenzy/overheal. |
| 172–178 | `in_radius(center: Vector2, radius: float)` | func | Active enemies whose body is inside a circle (mouse strike). |
| 181–198 | `control(e: Dictionary, kind: String, amount: float)` | func | Applies a crowd-control effect; bosses get the Stagger rule (short duration, then immunity; GDD 3.4). |
| 201–247 | `status_tick(dt: float)` | func | DoT ticks and status timers (GDD 15.4 step 6). Execute is checked on every living normal enemy. |
| 250–262 | `_poison_wave(src: Dictionary)` | func | Tremor Echo: copies an enemy's Poison stacks to enemies within poison_wave_radius_px. |
| 265–282 | `spread_burn(dead: Dictionary, n: int)` | func | Wildfire Spread: a burning enemy that died passes its Burn to the n nearest living enemies. |
| 285–295 | `take_dead()` | func | Removes and returns dead enemies. |
| 298–322 | `enemy_attacks(dt: float, rage: float, dr: float, ranged_mult: float)` | func | Total damage enemies deal to the hero this tick (attack timers fire once per interval; stun stops them). |
| 325–330 | `total_hp()` | func | Sum of current HP of every enemy (Blitz overrun check). |
| 333–338 | `_lane_y(i: int, n: int)` | func | Lane y for slot i of n, centred on the hero line. |

### game/scripts/systems/achievement_system.gd (118 satır)

_class_name AchievementSystem · extends RefCounted — Achievement conditions (GDD 14.6, 21.6): each achievements.json condition is read from the profile and the live run._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 6–9 | `COUNTERS` | const | Counters a comparison condition may name. |
| 10–11 | `FLAGS` | const | Flags a "flag:" condition may name. |
| 14–23 | `known(cond: String)` | static func | The condition is written in a known form with a known counter, flag, node or floor. |
| 26–36 | `met(cond: String)` | static func | The condition holds now. |
| 39–78 | `counter(name: String)` | static func | Value of a counter (lifetime profile values; run-only ones read the live run). |
| 81–95 | `flag(name: String)` | static func | A named profile flag. |
| 98–110 | `unlock_new()` | static func | Unlocks every achievement whose condition holds now; returns the new ids (each is announced once). |
| 113–118 | `steam_name(id: String)` | static func | Steam API name of an achievement ("" when unknown). |

### game/scripts/systems/card_offer.gd (128 satır)

_class_name CardOffer · extends RefCounted — Card offers (GDD 9.2-9.3): rarity weights with Card Luck, eligibility on the field, weighted offer without_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 7–9 | `rarities()` | static func | Rarity ids in order, lowest first. |
| 12–23 | `rarity_weights()` | static func | Rarity weights: base + Card Luck I/II deltas per level; Mythic Awakening multiplies Mythic; negatives count as 0. |
| 26–28 | `fusion_types(run: RunState)` | static func | Fusion types on the field (Sovereign's Decree and Cataclysmic Convergence need them). |
| 31–52 | `eligible(card: Dictionary, run: RunState)` | static func | The card may be offered: stack not full and its requirement met by forms on the field (GDD 9.3 step 1). |
| 55–57 | `choices()` | static func | Offer size: card_choices_base + Card Choice. |
| 60–94 | `generate(run: RunState, n: int)` | static func | A weighted offer of up to n card ids without duplicates: draw a rarity among those with a card left, then a card. |
| 97–104 | `stacks_with(run: RunState, stat: String)` | static func | Stacks held of cards that carry a stat (Chilling Field area grows per stack). |
| 107–114 | `stack_rate(run: RunState, stat: String)` | static func | Rate stat of stacking cards: 1 + sum over cards of stacks x (value - 1) (Tremor Echo, Abyssal Fracture). |
| 117–119 | `rank(card_id: String)` | static func | Rank of a rarity (0 = Common). |
| 122–128 | `auto_pick(offer: Array[String])` | static func | Auto-Pick Cards rule: highest rarity, leftmost on ties (tools/sim.py pick_card_auto). |

### game/scripts/systems/dev_saves.gd (79 satır)

_class_name DevSaves · extends RefCounted — Late-game test profiles (GDD 12.5): R1 start, R5 at F150 and Crown at F201, built from the data so they follow_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 6–7 | `KINDS` | const | Profile kinds and their Rebirth count / record boss floor. |
| 10–38 | `apply(kind: String)` | static func | Replaces the profile with a test profile; false for an unknown kind. |
| 41–50 | `climb_nodecoin(F: int, R: int)` | static func | NodeCoin of one climb from F1 to F (every floor's waves and boss, Rebirth multiplier): the test profile's budget. |
| 53–68 | `_buy_rb_tree(all: bool)` | static func | Spends the profile's RC on the Rebirth tree in data order, parents first; `all` owns the whole RC tree. |
| 71–79 | `_fill_nodes()` | static func | Buys Node levels cheapest first with the budget (template slot 5 = every Node at max level, then emptied). |

### game/scripts/systems/formulas.gd (245 satır)

_class_name Formulas · extends RefCounted — Core balance formulas; a 1:1 port of tools/sim.py checked by tests/test_vectors.json._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 6–8 | `_p()` | static func | Params dictionary from GameData (loads it if needed). |
| 11–17 | `enemy_floor(F: int, asc: int)` | static func | Enemy floor after Eternal Ascension shift (never below the first Endless floor). |
| 20–23 | `hp(F: int, asc: int = 0)` | static func | Front-row enemy HP on floor F. |
| 26–33 | `dmg(F: int, asc: int = 0)` | static func | Front-row enemy damage per hit on floor F. |
| 36–39 | `moncoin(F: int)` | static func | Unmultiplied front-row MonCoin drop on the real floor F. |
| 42–46 | `nodecoin(F: int, overflow: bool)` | static func | Unmultiplied front-row NodeCoin drop; overflow uses the Node Overflow growth. |
| 49–52 | `is_boss_floor(F: int)` | static func | True on boss floors (every boss_every floors and the final floor). |
| 55–58 | `is_milestone_floor(F: int)` | static func | True on milestone boss floors. |
| 61–66 | `region_index(F: int)` | static func | Region index 1..20; Endless floors cycle back to region 1. |
| 69–73 | `boss_hp(F: int, asc: int = 0)` | static func | Boss HP on floor F (milestone bosses get an extra multiplier). |
| 76–79 | `boss_coin_mult(F: int)` | static func | Boss coin multiplier on floor F. |
| 82–85 | `M(L: int)` | static func | Upgrade damage curve M(L) with a continuous exponent. |
| 88–91 | `V(L: int)` | static func | Hero Vitality curve V(L). |
| 94–96 | `passive_mult(L: int)` | static func | Passive upgrade curve P(L). |
| 99–101 | `upgrade_cost(base_cost: float, L: int)` | static func | Price of the next Realm Upgrade level (L = current level). |
| 104–107 | `upgrade_cost_bulk(base_cost: float, L: int, n: int)` | static func | Closed-form price of n consecutive Realm Upgrade levels starting at L. |
| 110–115 | `upgrade_max_affordable(base_cost: float, L: int, balance: float, max_n: int)` | static func | Largest n such that n levels from L are affordable (capped by max_n). |
| 118–122 | `unit_cost(k: int)` | static func | MonCoin price of the k-th unit of a class in this run (the k^2 term is the army's natural brake). |
| 125–136 | `floor_coin_units(density: int, F: int, waves: int = -1)` | static func | Front-equivalent coin units of the first `waves` waves of floor F (all waves when -1). |
| 139–145 | `wave_role(w: int, i: int, F: int)` | static func | Enemy role of slot i in wave w on floor F (locked roles fall back to front). |
| 148–155 | `blitz_last_floor(record_boss: int, blitz_level: int, swift_return: bool)` | static func | Last Blitz floor for record boss B (0 means no Blitz zone). |
| 158–162 | `trail_waves(trail_thin: float)` | static func | Wave count of a Cruise floor with Trail Memory (round half up). |
| 165–169 | `trail_coin_scale(density: int, F: int, waves: int)` | static func | Per-kill coin multiplier that keeps a thinned floor's total coin equal to a full floor. |
| 172–174 | `can_afford(balance: float, price: float)` | static func | Purchase check with a relative epsilon; never compare floats with ==. |
| 177–180 | `crit_factor(chance: float, cdmg: float)` | static func | Expected crit multiplier: 1 + chance * (crit damage - 1), chance capped. |
| 183–186 | `upgrade_cap(upgrade_cap_add: float, rebirths: int)` | static func | Realm Upgrade level cap from the upgrade_cap stat bonus and rebirth count. |
| 189–192 | `evolve_req(evolve_req_add: float)` | static func | Units needed for an Evolve (evolve_req stat is negative). |
| 195–197 | `fusion_fee(F: int)` | static func | Fusion fee (GDD 4.5): fusion_fee_front_drops x the floor's base Front-row MonCoin drop (no Rebirth or Coin Gain). |
| 200–204 | `remembered_path_floor(rebirths: int)` | static func | Remembered Path (GDD 7.3): highest boss floor counted as killed after Rebirth number `rebirths` |
| 207–209 | `boss_mutatecoin(tier: int)` | static func | MutateCoin of a Region Boss first kill: tier 0 base, 1 Mutate Abundance I, 2 Mutate Abundance II. |
| 212–218 | `endless_rc_gain(F: int, rewarded: int)` | static func | Endless RC (GDD 8.1): each new 10-floor boss threshold above F200 pays endless_rc_per_threshold on its first |
| 221–225 | `asc_charge(F: int, record_at_start: int)` | static func | Eternal Ascension charge (GDD 8.2): an Endless boss kill or Boss Pass no more than endless_asc_band floors below |
| 228–231 | `endless_cap_bonus(F: int)` | static func | Endless stretch of the Realm Upgrade level cap: + endless_upgrade_cap_per_floor x (F - 200). |
| 234–237 | `gate_floor(rebirths: int)` | static func | Floor whose boss opens the next Rebirth (gate). |
| 240–245 | `max_floor(rebirths: int, crown: bool)` | static func | Highest reachable floor in this cycle. |

### game/scripts/systems/fusion_table.gd (122 satır)

_class_name FusionTable · extends RefCounted — Elemental Fusion (GDD 4.5, 5.4): recipes, fee, fusing stars and the auto-fusion order (same as sim.fuse_all)._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 6–12 | `recipe_id(a: String, b: String)` | static func | Recipe id of two elements in data order ("fire+water"), or "" when the pair is not a recipe. |
| 15–17 | `elements(fid: String)` | static func | The two elements of a recipe. |
| 20–22 | `unlocked()` | static func | Fusion is open: the Elemental Fusion Root (rb_elemental_fusion) is owned. |
| 25–27 | `fee(run: RunState)` | static func | Fee on the run's current floor (Formulas.fusion_fee). |
| 30–36 | `missing(run: RunState, fid: String)` | static func | Classes of a recipe that have no Evolved star now (NajiMon first); empty when the stock is ready. |
| 39–42 | `can_fuse(run: RunState, fid: String)` | static func | A recipe can be fused now: Fusion open, NovajiMon and both Evolved elements have a star, the fee is affordable. |
| 45–72 | `fuse(run: RunState, fid: String)` | static func | Fuses a recipe (GDD 4.5): one star and its unit power from NovajiMon and both elements, plus the fee; the Fusion |
| 75–100 | `auto_choice(run: RunState, favorites_only := false)` | static func | The recipe the auto order makes next (sim.fuse_all): needs a NovajiMon star and two Evolved elements; recipes not |
| 103–109 | `_key_greater(a: Array, b: Array)` | static func | Tuple comparison of two auto-order keys (Python's reverse sort in sim.fuse_all). |
| 112–122 | `auto_fuse(run: RunState, favorites_only := false)` | static func | Fuses in the auto order while the fee lasts (GDD 5.4 step 3: Fusion last); returns the number of fusions. |

### game/scripts/systems/game_settings.gd (134 satır)

_class_name GameSettings · extends RefCounted — Applies Profile.settings (GDD 12.3): window mode, audio buses, rebindable keys (InputMap actions), number format;_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 6–7 | `ACTIONS` | const | Rebindable actions, in the order of the Controls column (labels: ui.key.<action>). Esc is fixed (Settings). |
| 8–9 | `BUSES` | const | Audio buses and their settings.audio keys. |
| 10–11 | `MODIFIERS` | const | Keys that cannot be bound alone. |
| 17–22 | `apply_all()` | static func | Applies every setting that has an engine side. |
| 25–31 | `apply(key: String)` | static func | Applies one Display setting after a change. |
| 34–39 | `apply_window()` | static func | Fullscreen or windowed (never on a headless display or in developer runs). |
| 42–49 | `apply_audio()` | static func | Bus volumes from settings.audio (0..1, linear); the Music and SFX buses are created when missing. |
| 52–60 | `_bus(bus_name: String)` | static func | Index of a bus, adding it (sent to Master) when it does not exist yet. |
| 63–73 | `apply_keys()` | static func | Rebuilds the InputMap actions from settings.keys (an empty key leaves the action unbound). |
| 76–79 | `key_code(act: String)` | static func | Keycode bound to an action (KEY_NONE when unbound). |
| 82–85 | `key_text(act: String)` | static func | Key name shown for an action ("—" when unbound). |
| 88–100 | `rebind(act: String, kc: Key)` | static func | Binds a key to an action; the same key is taken off any other action (GDD 12.3). Returns false for Esc/modifiers. |
| 103–107 | `reset_keys()` | static func | Restores the default keys. |
| 110–112 | `pressed(event: InputEvent, act: String)` | static func | True when the event presses the action (no echo; the action may be missing in tests). |
| 115–122 | `vfx_level()` | static func | VFX intensity: 2 = Full, 1 = Balanced, 0 = Minimal. |
| 125–127 | `dmg_numbers()` | static func | Damage number mode: "all", "crits" or "off". |
| 130–134 | `should_play_cutscene(id: String)` | static func | A cutscene plays unless Auto-skip Seen Cutscenes is on and it was seen before; marks it seen. |

### game/scripts/systems/number_format.gd (71 satır)

_class_name NumberFormat · extends RefCounted — Player-facing number formatting (GDD 12.3 / 14.4): 999, 1.23K ... 1.00Dc, then 1.25e36._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–6 | `SUFFIX` | const | Short-scale suffixes; index = power of 1000. |
| 12–34 | `fmt(x: float)` | static func | Formats a number with three significant digits and a suffix. |
| 37–44 | `_sig3(v: float)` | static func | Three significant digits keeping trailing zeros (1.00, 12.3, 456). |
| 47–54 | `_sci(x: float)` | static func | Scientific form such as 1.25e36. |
| 57–61 | `_trim(s: String)` | static func | Removes trailing zeros and a trailing dot. |
| 64–71 | `grouped(n: int)` | static func | Whole number with thousands separators (e.g. 1,482) for counters such as kills. |

### game/scripts/systems/run_state.gd (165 satır)

_class_name RunState · extends RefCounted — State of one run (lost on death except what Profile already holds)._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 41–48 | `_init()` | func | Starts every class counter at zero. |
| 51–59 | `present(cid: String)` | func | True when any form of a class is on the field (passives and Power rows need this); a Fusion holds NajiMon and |
| 62–64 | `fusion_stars(fid: String)` | func | Stars of a Fusion type (0 if never made this run). |
| 67–73 | `fusion_types(with_cid := "")` | func | Fusion types on the field (stars > 0); with_cid limits them to recipes holding that element. |
| 76–83 | `weighted_stars()` | func | Weighted stars (GDD 4.5): every Evolved star counts 1, every Fusion star fusion_star_weight. |
| 86–92 | `present_classes()` | func | Class ids with any form on the field, in data order. |
| 95–98 | `SNAPSHOT_KEYS` | const | Fields of the floor-start snapshot (GDD 14.3): everything a floor replays from. |
| 99–101 | `LIVE_KEYS` | const | Fields saved live (they change mid-floor and must not replay): cards and rights, MutateCoin count. |
| 104–110 | `pack(keys: Array)` | func | The listed fields as JSON-ready values. |
| 113–144 | `unpack(d: Dictionary)` | func | Restores listed fields from JSON (numbers come back as float: int fields and int maps are converted). |
| 147–149 | `pending_cards()` | func | Card rights waiting for a pick. |
| 152–160 | `army_size()` | func | Units on the field: base units plus units inside Evolved stars and Fusions. |
| 163–165 | `level(line: String)` | func | Level of an upgrade line. |

### game/scripts/systems/spending.gd (196 satır)

_class_name Spending · extends RefCounted — Realm purchases and the single auto-spend algorithm (GDD 5.4): Upgrades, Majimon units and Evolve._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–6 | `ALWAYS_LINES` | const | Upgrade lines that are always visible. |
| 9–11 | `level_cap(run: RunState)` | static func | Level cap of every Realm Upgrade line on the run's current floor (Endless stretches it, GDD 8.1). |
| 14–20 | `line_data(line: String)` | static func | upgrade_lines.json record of a line key ("cp:<class>" -> class_power, "pas:<class>" -> passive). |
| 23–25 | `base_cost(line: String)` | static func | Base price of an upgrade line. |
| 28–36 | `class_lines(run: RunState)` | static func | Class Power lines of classes on the field, then Passive lines of active passives (GDD 5.2). |
| 39–41 | `price(run: RunState, line: String, n: int)` | static func | Price of buying n levels of a line now (n <= 0 means none affordable). |
| 44–51 | `amount(run: RunState, line: String, mode: int)` | static func | How many levels a buy mode gives: 1, 10 or -1 (Max), clamped by cap and (for Max) by balance. |
| 54–70 | `buy_upgrade(run: RunState, line: String, n: int)` | static func | Buys n levels of a line if affordable; returns true on success. |
| 73–75 | `unit_price(run: RunState, cid: String)` | static func | Price of the next unit of a class (counts units spent on Evolve too; Recruiter discount). |
| 78–80 | `can_recruit(_run: RunState, cid: String)` | static func | The class is unlocked (the army has no cap; GDD 4.2, 18). |
| 83–95 | `buy_unit(run: RunState, cid: String)` | static func | Buys one unit of a class if possible; returns true on success. |
| 98–100 | `evolve_req()` | static func | Base units needed for Evolve. |
| 103–105 | `evolve_fee(run: RunState, cid: String)` | static func | Evolve fee: the next unit's price x evolve_fee_units (GDD 4.3). |
| 108–110 | `evolve_ready(run: RunState, cid: String)` | static func | Evolve node owned and enough base units (the fee is checked separately). |
| 113–131 | `evolve(run: RunState, cid: String)` | static func | Evolves a class: spends evolve_req base units and the fee; Twin Evolution may give 2 stars. Returns success. |
| 134–137 | `spendable(run: RunState)` | static func | MonCoin auto-buy may use: the balance minus the Fusion Reserve bank (the bank never exceeds the balance). |
| 140–154 | `auto_spend(run: RunState, force := false)` | static func | Auto-spend (GDD 5.4, same order as sim.spend): Evolve first, then the cheapest candidate, Fusion last. |
| 157–196 | `_buy_loop(run: RunState, force: bool, upgrades: bool, recruit: bool, evolving: bool)` | static func | Steps 1-2 of the auto-spend: Evolve when ready, else the cheapest open candidate, until nothing is affordable. |

### game/scripts/systems/visuals.gd (169 satır)

_class_name Visuals · extends RefCounted — Placeholder visuals (GDD 13): sprite path from data if present, else a coloured shape; sizes do not affect gameplay._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–9 | `ELEMENT_COLORS` | const | Element colours for placeholders (UI palette family, TECHNICAL 4.11). |
| 11–14 | `ROLE_SHAPES` | const | Placeholder shape and half-size per enemy role (front square, tank big square, back triangle, swarm small circle). |
| 16–17 | `HERO_COLOR` | const | Hero colour (UI gold). |
| 18–19 | `HP_COLOR` | const | HP bar colour. |
| 20–21 | `STRIKE_COLOR` | const | Mouse strike ring colour. |
| 22–23 | `CHILL_COLOR` | const | Chilling Field zone colour. |
| 24–28 | `CARD_FX` | const | Card mechanic rings (EventBus.card_effect kind -> [colour, default radius px]). |
| 30–31 | `SHIELD_COLOR` | const | Armor Stance shield ring. |
| 32–33 | `BREATH_COLOR` | const | Flame Breath cone. |
| 34–35 | `PROJECTILE_COLOR` | const | Boss projectiles (shoot them down with the Mouse). |
| 36–37 | `FIELD_SIZE` | const | Realm field on the 1280x720 UI: left of the 380 px right panel; the world fills all of it (UI reference). |
| 38–40 | `WORLD_SCALE` | const | World pixel scale in the field. One knob: 900/640 fills the field with a 640x512 world; 2.0 gives sharp |
| 41–42 | `COMBAT_BAND_H` | const | Height of the combat lane band in world px (CombatSim coordinates); centred vertically in the world view. |
| 45–47 | `world_view_size()` | static func | World SubViewport size in world pixels for the current scale. |
| 50–52 | `world_origin()` | static func | Offset from world-view pixels to CombatSim coordinates (combat band centred vertically). |
| 57–62 | `texture(kind: String, id: String)` | static func | Texture for res://art/<kind>/<id>.png, or null when no art exists yet. |
| 65–67 | `body_radius(role: String)` | static func | Placeholder body radius of a role (also used for mouse hit tolerance). |
| 70–72 | `element_color(el: String)` | static func | Colour of an element id. |
| 75–76 | `ETERNAL_TINT` | const | Tint the "Eternal" palette mixes into Endless regions (GDD 8.1). |
| 79–84 | `region_color(F: int)` | static func | Region colour of a floor: its element, shifted toward the Eternal palette on Endless floors (F201+). |
| 87–108 | `draw_shape(ci: CanvasItem, role: String, p: Vector2, col: Color)` | static func | Draws one role shape centred at p on a CanvasItem. |
| 111–115 | `stack_tier(n: int)` | static func | Stack tier of a base form with n units (GDD 4.2): 0 single bolt, 1 volley (x3), 2 big bolts with trail (x6). |
| 118–132 | `draw_majimon(ci: CanvasItem, cid: String, evo: bool, p: Vector2, scale := 1.0)` | static func | Draws a placeholder Majimon (GDD 13: colour = element): a rounded body with eyes; Evolved forms are larger with a gold rim. |
| 135–137 | `class_color(cid: String)` | static func | Colour of a class's element. |
| 140–169 | `draw_fusion(ci: CanvasItem, fid: String, p: Vector2, scale := 1.0)` | static func | Draws a placeholder Fusion (GDD 4.5: a big ★ form): a larger body split into its two element colours, gold rim, |

### game/tests/run_tests.gd (1442 satır)

_extends Node — Headless test scene: Formulas vectors, NumberFormat, run loop, army and combat scenarios. Exit code 0 = all passed._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `VECTORS` | const | Generated by tools/export_json.py from tools/sim.py. |
| 6–13 | `INT_ARG_FNS` | const | Arguments that are floors, levels or counts and must be passed as int. |
| 15–16 | `SCENARIO_SEEDS` | const | Seeds per combat scenario (test 7): the Godot average over all of them is compared with the sim. |
| 17–20 | `FORMAT_CASES` | const | Number format examples from GDD 14.4. |
| 27–58 | `_ready()` | func | Runs every suite, prints a summary and quits with the result code. |
| 61–87 | `_run_vectors()` | func | Calls every Formulas function listed in the vector file and compares with tolerance. |
| 90–97 | `_run_format()` | func | Checks NumberFormat against the documented examples. |
| 100–124 | `_run_loop()` | func | Plays one run from F1 with auto-strike and auto-spend until death (step 2 loop). |
| 127–136 | `_step_until(pred: Callable, max_steps: int)` | func | Steps the run until a predicate holds or the step budget runs out; returns true if the predicate held. |
| 139–161 | `_run_prologue()` | func | GDD 15.6-B #1: Prologue ends after the kills (2 NC), Root costs 1 NC and opens the 4 branches; 0 kills still ends. |
| 164–202 | `_run_climb()` | func | GDD 15.6-B #3: Record Boss F50, Blitz Path 0: F1-30 Blitz (harmless), F31-50 Cruise, 5 Boss Passes, 5 card rights. |
| 205–225 | `_run_blitz_guard()` | func | GDD 15.6-B #3 (guard): a Blitz floor not cleared in blitz_guard_s sends its leftovers as harmful waves. |
| 228–295 | `_run_army()` | func | GDD 4.2-4.4 / 5.4: unit prices and cap, Evolve rules, passives, auto-spend order and automation gating. |
| 298–328 | `_run_backline()` | func | GDD 3.1: Majimon skip the back row while a front enemy is up; Backline Focus classes aim at it first. |
| 331–380 | `_run_volley()` | func | Focus / Spread volley (GDD 4.2): shares always sum to 1; Focus hits one enemy, Spread splits over the nearest, |
| 383–459 | `_run_boss()` | func | Boss kit (GDD 3.4): the damage budget keeps the average boss DPS, Phase 2, regen, Armor Stance, summons, projectiles. |
| 462–567 | `_run_cards()` | func | GDD 15.6-B #8: 10 000 offers from one seed - first-slot rarity within 1% of its weight share, no duplicate and no |
| 570–579 | `_dummy(cs: CombatSim, dist: float, hp: float, y := 0.0)` | func | A plain test enemy (status fields included) at a distance from the hero and a lane offset. |
| 582–687 | `_run_card_fx()` | func | Card mechanics (GDD 9.5): conditional damage, Chilling Field, Permafrost, Tremor Echo, Wildfire, Magma Tempest, |
| 690–757 | `_run_scenarios()` | func | GDD 15.6-B #7: fixed armies at F30/F60/F100 - Army.expected equals sim.compute_power (1e-9); |
| 760–802 | `_run_power()` | func | Act 2 power vectors (GDD 4.5, 7.3): Fusion forms, Star Resonance, Fusion Overdrive, Passive Mastery, advantage once, |
| 805–925 | `_run_fusion()` | func | GDD 4.5 / 5.4: Fusion Table (stars, unit power, fee, Collection), weighted stars, auto order, Reserve, Excluded |
| 928–1023 | `_run_rebirth()` | func | GDD 7.1-7.4: gate and Rebirth resets, RC tree rules, Remembered Path, Mutate Abundance, Keep Merge, Eternal Power, |
| 1026–1031 | `_kill_boss(F: int)` | func | Kills the boss of floor F at once (dev jump, enemies cleared, reward order of a real kill). |
| 1034–1141 | `_run_endless()` | func | GDD 8 + test 6 (15.6-B): R10 gate -> F200 -> Crown; Endless RC thresholds paid once; Ascension charges, band and |
| 1144–1195 | `_run_achievements()` | func | GDD 14.6 / 21.6: every achievement condition is valid; each unlocks once when its condition holds; Steam is off |
| 1198–1232 | `_run_perf()` | func | GDD 14.1 / 19 (F200+ stress): one combat step with 100+ enemies, a full Endless army and every card hook stays well |
| 1235–1237 | `_disk(d: Dictionary)` | func | A save document after a trip through JSON text (as on disk). |
| 1240–1295 | `_run_save()` | func | GDD 14.3: profile round trip at full precision, atomic write with .bak fallback, migration, templates, hints. |
| 1298–1355 | `_run_resume()` | func | GDD 15.6-B test 9: leave with an offer open -> same offer and rights after loading; leave mid-floor -> the floor |
| 1358–1392 | `_fight_waves(r: RunState, count: int)` | func | Plays waves 0..count-1 (w = k mod 10) at full HP with the wave gap reload before each; returns [time sum, |
| 1395–1428 | `_run_settings()` | func | GDD 12.3 Settings: key rebinding (duplicate key moves, Esc refused, reset), scientific numbers, settings merge, |
| 1431–1436 | `_check(ok: bool, name: String)` | func | Counts one named assertion. |
| 1439–1442 | `_err(msg: String)` | func | Records and prints one failure. |

### game/tests/run_tests.tscn (6 satır)

_kök: RunTests (Node) · 1 node · script: res://tests/run_tests.gd_

### game/ui/ui_icon.gd (146 satır)

_class_name UiIcon · extends Control — Small vector icon drawn in code (placeholder until icon art exists); kind picks the glyph._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 11–19 | `make(k: String, col: Color, s: float = 20.0)` | static func | Creates an icon of a kind, colour and size. |
| 22–136 | `_draw()` | func | Draws the glyph inside the control rect. |
| 139–141 | `_poly(pts: Array, col: Color)` | func | Filled polygon in the icon colour. |
| 144–146 | `_line(pts: Array, w: float)` | func | Open polyline in the icon colour. |

### game/ui/theme/ui_theme.gd (207 satır)

_class_name UiTheme · extends RefCounted — Builds the single UI theme in code from the UI reference kit (TECHNICAL 4.11): colours, Fredoka/Nunito, rounded boxes._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–5 | `BG` | const |  |
| 6–6 | `BG_DEEP` | const |  |
| 7–7 | `PANEL_TOP` | const |  |
| 8–8 | `PANEL_BOTTOM` | const |  |
| 9–9 | `CARD` | const |  |
| 10–10 | `TILE` | const |  |
| 11–11 | `TILE_DARK` | const |  |
| 12–12 | `TILE_ACTIVE` | const |  |
| 13–13 | `INSET` | const |  |
| 14–14 | `GOLD` | const |  |
| 15–15 | `BUTTON_GOLD` | const |  |
| 16–16 | `BUTTON_GOLD_LIGHT` | const |  |
| 17–17 | `BUTTON_SHADOW` | const |  |
| 18–18 | `TEXT` | const |  |
| 19–19 | `TEXT_DIM` | const |  |
| 20–20 | `TEXT_ON_GOLD` | const |  |
| 21–21 | `PROGRESS` | const |  |
| 22–22 | `BLITZ` | const |  |
| 23–23 | `READY` | const |  |
| 24–24 | `HP` | const |  |
| 25–25 | `MONCOIN` | const |  |
| 26–26 | `NODECOIN` | const |  |
| 27–27 | `MUTATECOIN` | const |  |
| 28–28 | `REBIRTHCOIN` | const |  |
| 29–29 | `RETREAT` | const |  |
| 30–30 | `TEAL` | const |  |
| 31–31 | `TEAL_BORDER` | const |  |
| 33–38 | `FONTS` | const | Font roles: title (Fredoka 700), button (Fredoka 600), body (Nunito 700), body_heavy (Nunito 800). |
| 45–49 | `get_theme()` | static func | Returns the shared theme (built once). |
| 52–61 | `font(role: String)` | static func | Returns a weighted variation of a bundled variable font by role. |
| 64–81 | `backdrop(center: Vector2 = Vector2(0.5, 0.25)` | static func | Full-screen backdrop: soft radial glow over the deep background (menus, summary, cutscene, Node Tree). |
| 84–90 | `title_label(text: String, fs: int, col: Color = TEXT, shadow: Color = Color(0, 0, 0, 0.35)` | static func | Big Fredoka title with the gold drop shadow of the reference logo. |
| 93–105 | `box(col: Color, radius: int = 14, border: Color = Color(0, 0, 0, 0)` | static func | Rounded flat box helper. |
| 108–118 | `card(radius: int = 18, col: Color = CARD)` | static func | Floating card: rounded panel with a soft border and drop shadow (HUD cards, dialogs). |
| 121–129 | `label(text: String, fs: int, col: Color = TEXT, role: String = "body")` | static func | Creates a label with a font role, size and colour. |
| 132–145 | `pill(text: String, col: Color, fs: int = 14, solid: bool = false)` | static func | Small rounded pill (badge) with tinted background, border and text. |
| 148–169 | `make_gold(b: Button, radius: int = 14)` | static func | Gold primary button style set on one button. |
| 172–177 | `make_icon_button(b: Button, col: Color, border: Color)` | static func | Tinted square icon button (HUD: continuous wave, retreat, pause). |
| 180–207 | `_build()` | static func | Builds the theme: dark rounded tiles, light text, Fredoka buttons, Nunito body. |

## 5. Belge bölümleri

### CLAUDE.md (100 satır)

| Satır | Başlık |
|---|---|
| 10–39 | GDD özeti (oyun kuralları buradan izlenir) |
| 40–48 | Belge sistemi |
| 49–55 | Bir şey yapmadan ÖNCE |
| 56–63 | Bir şey yaptıktan SONRA |
| 64–86 | Komutlar (ayrıntı: TECHNICAL §2.2, §9) |
| 87–95 | Kesin kurallar |
| 96–100 | Ortam |

### docs/TECHNICAL.md (612 satır)

| Satır | Başlık |
|---|---|
| 14–40 | 0. Hızlı bakış |
| 41–70 | 1. Depo düzeni |
| 71–127 | 2. Tek veri kaynağı ve üretim hattı |
| 76–92 | ↳ 2.1. Kim neyi üretir |
| 93–115 | ↳ 2.2. Komutlar |
| 116–127 | ↳ 2.3. Değişiklik türüne göre etki |
| 128–147 | 3. tools/ modülleri |
| 148–352 | 4. Godot mimarisi |
| 153–173 | ↳ 4.1. Proje yerleşimi (`game/` = `res://`) |
| 174–192 | ↳ 4.2. Autoload'lar ve statik sınıflar |
| 193–214 | ↳ 4.3. Savaş döngüsü (sabit 60 Hz) |
| 215–242 | ↳ 4.4. Run durum makinesi (`RunManager`) |
| 243–270 | ↳ 4.5. EventBus sinyalleri |
| 271–282 | ↳ 4.6. Sayılar |
| 283–303 | ↳ 4.7. Kayıt (GDD §14.3) |
| 304–310 | ↳ 4.8. Yerelleştirme (yalnızca İngilizce) |
| 311–322 | ↳ 4.9. Kodlama sırası (GDD §15.7) |
| 323–331 | ↳ 4.10. Görseller: önce yer tutucu, sanat sonra (GDD §13, §18) |
| 332–352 | ↳ 4.11. UI/UX referans tasarımları |
| 353–390 | 5. Formül referansı (Godot `Formulas` ↔ simülatör ↔ test vektörleri) |
| 391–415 | 6. Veri sözleşmeleri (`godot_data` → `res://`) |
| 416–521 | 7. Eylem dizini |
| 421–441 | ↳ 7.1. Veri ve denge (değişiklik her zaman `content.py`'de) |
| 442–454 | ↳ 7.2. Oyun metni (yalnızca İngilizce) |
| 455–502 | ↳ 7.3. Oyun mantığı (referans uygulama → Godot karşılığı) |
| 503–521 | ↳ 7.4. Üretim hattı ve belgeler |
| 522–548 | 8. Kodlama kuralları |
| 549–568 | 9. Test ve doğrulama |
| 551–559 | ↳ 9.1. Python tarafı (şimdi çalışıyor) |
| 560–568 | ↳ 9.2. Godot tarafı (proje kurulunca) |
| 569–596 | 10. Belge bakımı (zorunlu iş akışı) |
| 597–612 | 11. Açık işler |

### GDD & Balance/Majimon_GDD_v2.0.md (3149 satır)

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
| 257–532 | 3. Savaş Mekaniği ve Stat Mimarisi |
| 259–278 | ↳ 3.1. Kamera, Konumlandırma ve Hedefleme |
| 279–305 | ↳ 3.2. Düşman Rolleri |
| 306–349 | ↳ 3.3. Düşman Eğrileri |
| 350–380 | ↳ 3.4. Boss, Öfke ve Kontrol Kuralları |
| 381–392 | ↳ 3.5. Ana Karakter (Hayatta Kalma) |
| 393–482 | ↳ 3.6. Stat Birleştirme Kuralı (StatSystem) |
| 483–515 | ↳ 3.7. Hasar Hattı |
| 516–532 | ↳ 3.8. Durum Etkileri |
| 533–888 | 4. Majimon Sistemi: Sınıflar, Evolve ve Elemental Fusion |
| 535–633 | ↳ 4.1. Temel Sınıflar ve Taban Statlar |
| 634–650 | ↳ 4.2. Satın Alma ve Öz Birikimi (sınırsız ordu) |
| 651–729 | ↳ 4.3. Evolve (Tier 2) |
| 730–752 | ↳ 4.4. Pasifler |
| 753–792 | ↳ 4.5. Elemental Fusion (Tier 3, Act 2) |
| 793–888 | ↳ 4.6. Fusion Kataloğu (28) |
| 889–993 | 5. Ekonomi, Para Birimleri ve Sayısal Denge Modeli |
| 891–904 | ↳ 5.1. Dört Para Birimi |
| 905–933 | ↳ 5.2. Realm Upgrade Menüsü (MonCoin, run içi) |
| 934–953 | ↳ 5.3. Birim, Evolve ve Fusion Fiyatları |
| 954–983 | ↳ 5.4. Harcama Önceliği ve Otomasyon |
| 984–993 | ↳ 5.5. Matematiksel Omurga (neden bu sayılar) |
| 994–1179 | 6. Normal Node Ağacı (79 Node) |
| 996–1020 | ↳ 6.1. Mimari, Satın Alma ve Respec |
| 1021–1031 | ↳ 6.2. Prolog ve Root |
| 1032–1056 | ↳ 6.3. Fiyat Üretimi (tek formül) |
| 1057–1065 | ↳ 6.4. MutateCoin Bütçesi |
| 1066–1179 | ↳ 6.5. Dal Tabloları |
| 1180–1257 | 7. Rebirth (Prestige) ve Act 2 |
| 1182–1209 | ↳ 7.1. Kapı, Kat Tavanı ve Çarpanlar |
| 1210–1220 | ↳ 7.2. Sıfırlanan ve Korunan |
| 1221–1250 | ↳ 7.3. Rebirth Ağacı (16 RC Node + Crown + Eternal Power) |
| 1251–1257 | ↳ 7.4. Crown of Eternity ve Eternal Power |
| 1258–1304 | 8. Endless Mode (F201–F999) |
| 1260–1284 | ↳ 8.1. Kurallar |
| 1285–1295 | ↳ 8.2. Eternal Ascension (kendi kendini dengeleyen ilerleme) |
| 1296–1304 | ↳ 8.3. Başlangıç Katı ve Sayı Hassasiyeti |
| 1305–1406 | 9. Roguelite Kart Sistemi (42 Kart) |
| 1307–1320 | ↳ 9.1. Ne Zaman Kart Gelir |
| 1321–1334 | ↳ 9.2. Nadirlik |
| 1335–1351 | ↳ 9.3. Teklif Algoritması (Godot: `CardOffer.gd`) |
| 1352–1359 | ↳ 9.4. Kart Etkisinin Hesaba Girişi |
| 1360–1406 | ↳ 9.5. Kart Havuzu |
| 1407–1706 | 10. Dünya, 20 Bölge ve Bestiary |
| 1409–1418 | ↳ 10.1. Element Avantaj Döngüsü |
| 1419–1445 | ↳ 10.2. Bölge ve Boss Verisi (oyun verisi: `regions.json`) |
| 1446–1496 | ↳ 10.3. Harita Yapısı |
| 1497–1600 | ↳ 10.4. Act 1 Yaratık Kataloğu (50 Monster) |
| 1601–1706 | ↳ 10.5. Act 2 Yaratık Kataloğu (50 Monster) |
| 1707–1752 | 11. Hikaye, Anlatım ve Karakterler |
| 1709–1716 | ↳ 11.1. Dünya ve Ana Çatışma |
| 1717–1721 | ↳ 11.2. Ana Karakter ve Yoldaş: LunaMon |
| 1722–1736 | ↳ 11.3. İki Perdelik Hikaye Akışı ve Sürprizler |
| 1737–1752 | ↳ 11.4. v2.0 Anlatım Eklemeleri |
| 1753–1870 | 12. UI / UX, Kontroller ve FTUE |
| 1757–1777 | ↳ 12.1. Ekran Akış Haritası |
| 1778–1798 | ↳ 12.2. Realm HUD ve Panel Yerleşimi |
| 1799–1811 | ↳ 12.2.1. Arayüz Stili (karar, 7 Aralık 2026) |
| 1812–1846 | ↳ 12.3. Kontroller, Kısayollar ve QoL |
| 1847–1865 | ↳ 12.4. İlk Kullanıcı Deneyimi (FTUE) |
| 1866–1870 | ↳ 12.5. Demo ve Test Kayıtları |
| 1871–1923 | 13. Görsel Sanat Yönü ve Ses Tasarımı |
| 1878–1904 | ↳ 13.1. 2D Pixel Art Standartları |
| 1905–1915 | ↳ 13.2. Animasyon ve VFX |
| 1916–1923 | ↳ 13.3. Müzik ve Ses |
| 1924–2047 | 14. Teknik Mimari, Kayıt ve Steam |
| 1926–1944 | ↳ 14.1. Motor ve Proje Yapısı |
| 1945–1957 | ↳ 14.2. Autoload'lar (Global Tekiller) ve Statik Sınıflar |
| 1958–2007 | ↳ 14.3. Kayıt Sistemi |
| 2008–2022 | ↳ 14.4. Sayı Hassasiyeti ve Biçim |
| 2023–2029 | ↳ 14.5. Performans |
| 2030–2047 | ↳ 14.6. Steam ve Yerelleştirme |
| 2048–2298 | 15. Godot Uygulama Rehberi |
| 2052–2075 | ↳ 15.1. Veri Dosyaları (`res://data/`) |
| 2076–2165 | ↳ 15.2. Çekirdek Formüller (`Formulas.gd`) |
| 2166–2216 | ↳ 15.3. StatSystem |
| 2217–2234 | ↳ 15.4. Savaş Döngüsü (sabit 60 Hz) |
| 2235–2260 | ↳ 15.5. Run Akışı (`RunManager` durum makinesi) |
| 2261–2286 | ↳ 15.6. Prototip Ölçümleri ve Kabul Testleri |
| 2287–2298 | ↳ 15.7. Önerilen Kodlama Sırası |
| 2299–2435 | 16. Simülasyon Doğrulaması |
| 2301–2314 | ↳ 16.1. Yöntem |
| 2315–2332 | ↳ 16.2. Kabul Ölçütleri |
| 2333–2382 | ↳ 16.3. Boss Başına Run Sayısı |
| 2383–2400 | ↳ 16.4. Rebirth Döngüleri |
| 2401–2417 | ↳ 16.5. Endless İlerlemesi (tohum 1) |
| 2418–2426 | ↳ 16.6. Zaman Düğmeleri (akışı değiştirmeden süre ayarı) |
| 2427–2435 | ↳ 16.7. Bilinen Yaklaşımlar |
| 2436–2476 | 17. v1.0 İncelemesinin Karşılanması |
| 2477–2535 | 18. Karar Kaydı |
| 2479–2498 | ↳ 18.1. Kullanıcı Kararları (7 Aralık 2026) |
| 2499–2535 | ↳ 18.2. Tasarım Varsayılanları (bu belgeyle karara bağlandı) |
| 2536–2572 | 19. Üretim Yol Haritası ve Sürüm Geçmişi |
| 2538–2555 | ↳ 19.1. Üretim Aşamaları |
| 2556–2563 | ↳ 19.2. Çıkış Sonrası Genişletme |
| 2564–2572 | ↳ 19.3. Belge Sürüm Geçmişi |
| 2573–2591 | 20. Kaynaklar |
| 2592–3149 | 21. Ek: Oyun İçi İngilizce Metin Kataloğu |
| 2596–2862 | ↳ 21.1. Arayüz Metinleri (`ui.*`, 262 anahtar) |
| 2863–2885 | ↳ 21.2. Hikâye Altyazıları (`story.*`, 18 anahtar) |
| 2886–2969 | ↳ 21.3. Node Açıklamaları (`node.<id>.desc`) |
| 2970–2992 | ↳ 21.4. Rebirth Node Açıklamaları (`rb.<id>.desc`) |
| 2993–3039 | ↳ 21.5. Kart Açıklamaları (`card.<id>.desc`) |
| 3040–3077 | ↳ 21.6. Steam Başarımları (31) |
| 3078–3149 | ↳ 21.7. Diğer Oyun Metinleri |

### tools/gdd_src (GDD v2 kaynakları → bölüm)

| Kaynak | Satır | İlk başlık |
|---|---|---|
| `tools/gdd_src/00_belge.md` | 58 | MAJIMON — Game Design Document v2.0 (Final) |
| `tools/gdd_src/01_vizyon.md` | 39 | 1. Yönetici Özeti ve Oyun Vizyonu |
| `tools/gdd_src/02_dongu.md` | 82 | 2. Temel Oynanış Döngüsü ve Oyun Modları |
| `tools/gdd_src/03_savas.md` | 146 | 3. Savaş Mekaniği ve Stat Mimarisi |
| `tools/gdd_src/04_majimon.md` | 293 | 4. Majimon Sistemi: Sınıflar, Evolve ve Elemental Fusion |
| `tools/gdd_src/05_ekonomi.md` | 76 | 5. Ekonomi, Para Birimleri ve Sayısal Denge Modeli |
| `tools/gdd_src/06_node.md` | 93 | 6. Normal Node Ağacı (79 Node) |
| `tools/gdd_src/07_rebirth.md` | 46 | 7. Rebirth (Prestige) ve Act 2 |
| `tools/gdd_src/08_endless.md` | 46 | 8. Endless Mode (F201–F999) |
| `tools/gdd_src/09_kartlar.md` | 51 | 9. Roguelite Kart Sistemi (42 Kart) |
| `tools/gdd_src/10_dunya.md` | 278 | 10. Dünya, 20 Bölge ve Bestiary |
| `tools/gdd_src/11_hikaye.md` | 45 | 11. Hikaye, Anlatım ve Karakterler |
| `tools/gdd_src/12_ui.md` | 117 | 12. UI / UX, Kontroller ve FTUE |
| `tools/gdd_src/13_sanat.md` | 52 | 13. Görsel Sanat Yönü ve Ses Tasarımı |
| `tools/gdd_src/14_teknik.md` | 123 | 14. Teknik Mimari, Kayıt ve Steam |
| `tools/gdd_src/15_godot.md` | 250 | 15. Godot Uygulama Rehberi |
| `tools/gdd_src/16_sim.md` | 53 | 16. Simülasyon Doğrulaması |
| `tools/gdd_src/17_inceleme.md` | 40 | 17. v1.0 İncelemesinin Karşılanması |
| `tools/gdd_src/18_kararlar.md` | 58 | 18. Karar Kaydı |
| `tools/gdd_src/19_yol.md` | 36 | 19. Üretim Yol Haritası ve Sürüm Geçmişi |
| `tools/gdd_src/20_kaynak.md` | 18 | 20. Kaynaklar |
| `tools/gdd_src/21_metinler.md` | 33 | 21. Ek: Oyun İçi İngilizce Metin Kataloğu |

## 6. godot_data (üretilir: `tools/export_json.py`)

| Dosya | Bayt | Yapı |
|---|---|---|
| `godot_data/README.md` | 1766 | açıklama |
| `godot_data/achievements.json` | 3287 | liste, 31 kayıt |
| `godot_data/boss_abilities.json` | 856 | nesne, 10 anahtar: heavy_strike, multi_strike, projectile_volley, armor_stance, regen, breath_cone, … |
| `godot_data/cards.json` | 9453 | nesne, 7 anahtar: rarities, rarity_weights, luck1_delta, luck2_delta, mythic_awakening_mult, rarity_colors, … |
| `godot_data/classes.json` | 6599 | liste, 9 kayıt |
| `godot_data/enemy_roles.json` | 986 | nesne, 3 anahtar: roles, wave_pattern, role_unlock_floor |
| `godot_data/fusions.json` | 3660 | liste, 28 kayıt |
| `godot_data/nodes.json` | 32386 | liste, 79 kayıt |
| `godot_data/params.json` | 4563 | nesne, 159 anahtar: version, language, waves_per_floor, boss_every, milestone_every, act1_last_floor, … |
| `godot_data/passives.json` | 454 | nesne, 8 anahtar: fire, water, earth, air, light, void, … |
| `godot_data/rebirth_nodes.json` | 3215 | liste, 18 kayıt |
| `godot_data/regions.json` | 10199 | liste, 20 kayıt |
| `godot_data/stats.json` | 4145 | nesne, 74 anahtar: mouse_dmg_pct, majimon_dmg_pct, class_dmg_pct, class_speed_pct, speed_all_pct, dmg_all_pct, … |
| `godot_data/test_vectors.json` | 91402 | nesne, 6 anahtar: version, tolerance_rel, note, vectors, combat, power |
| `godot_data/upgrade_lines.json` | 238 | nesne, 4 anahtar: mouse_attack, hero_vitality, class_power, passive |
| `godot_data/i18n/strings.csv` | 42635 | CSV, 979 satır (başlık dahil) |

