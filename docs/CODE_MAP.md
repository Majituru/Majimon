# Majimon — Kod ve Belge Haritası

> **OTOMATİK ÜRETİLİR — elle düzenleme.** Üretici: `python3 tools/build_map.py` (Claude Code hook'u her Edit/Write sonrası otomatik çalıştırır). Satır aralıkları dosyaların şu anki hâlidir.
> Bir sembolü okumak için yalnızca o aralığı oku: `Read(dosya, offset=başlangıç, limit=son-başlangıç+1)`.
> Arama: bu dosyada `grep` ile ad/açıklama ara (ör. `grep -n "Node fiyat" docs/CODE_MAP.md`).

İçindekiler: 1. Eylem dizini · 2. Dosyalar · 3. tools/ sembolleri · 4. game/ (Godot) · 5. Belge bölümleri · 6. godot_data

## 1. Eylem dizini (docs/TECHNICAL.md §7'den çözülür)

| Eylem | Kod → satır aralığı |
|---|---|
| Global denge parametresi | `tools/content.py::PARAMS` 20–251 |
| Düşman rolleri ve dalga deseni | `tools/content.py::ENEMY_ROLES` 256–263 · `tools/content.py::WAVE_PATTERN` 266–266 · `tools/content.py::ROLE_UNLOCK_FLOOR` 268–268 |
| Sınıf statları (9 sınıf + Evolved) | `tools/content.py::CLASSES` 276–349 |
| Pasifler | `tools/content.py::PASSIVES` 360–369 |
| Realm Upgrade satırları | `tools/content.py::UPGRADE_LINES` 372–377 |
| Node ekle/değiştir (92 Node) | `tools/content.py::NODES` 396–607 · `tools/content.py::N` 388–392 |
| Node fiyat üretimi | `tools/content.py::NODE_TF` 625–642 · `tools/content.py::node_cost_from_tf` 659–660 · `tools/content.py::apply_level_costs` 672–703 · `tools/content.py::round_price` 611–619 |
| Node seviye hedef katlarını yeniden dağıt | `tools/calibrate.py::calibrate` 119–191 |
| Node ağacı ekran konumu | `tools/content.py::node_grid_pos` 710–727 |
| Rebirth ağacı | `tools/content.py::REBIRTH_NODES` 733–785 |
| Kart ekle/değiştir | `tools/content.py::CARDS` 804–853 · `tools/content.py::C` 799–801 |
| Kart nadirlik ağırlıkları | `tools/content.py::RARITY_BASE_WEIGHTS` 792–792 · `tools/content.py::CARD_LUCK_1_DELTA` 793–793 · `tools/content.py::CARD_LUCK_2_DELTA` 794–794 · `tools/content.py::MYTHIC_AWAKENING_MYTHIC_WEIGHT_MULT` 795–795 |
| Fusion tarifleri | `tools/content.py::FUSIONS` 859–888 |
| Bölge, canavar, Boss kiti | `tools/content.py::REGIONS` 894–955 · `tools/content.py::BOSS_ABILITIES` 958–969 |
| Yeni stat tanımı | `tools/content.py::STAT_DEFS` 1001–1088 |
| Pacing kabul hedefleri | `tools/content.py::TARGETS` 974–989 |
| Arayüz metni ekle/değiştir | `tools/content.py::UI_STRINGS` 1151–1443 |
| Hikâye metni | `tools/content.py::STORY_STRINGS` 1446–1465 |
| Metin anahtarlarının tam listesi | `tools/content.py::game_strings` 1521–1576 |
| Başarım ekle | `tools/content.py::ACHIEVEMENTS` 1469–1501 |
| İzinli ASCII dışı semboller | `tools/content.py::EN_ALLOWED_NON_ASCII` 1099–1099 |
| Tasarım terimi → İngilizce terim | `tools/content.py::GLOSSARY` 1504–1518 |
| Dil doğrulaması (export) | `tools/export_json.py::§1)` 43–159 |
| Dil denetimi (crosscheck) | `tools/crosscheck.py::§5)` 244–323 · `tools/crosscheck.py::bad_chars` 251–252 |
| Düşman HP/hasar eğrisi | `tools/sim.py::hp_base` 36–38 · `tools/sim.py::dmg_base` 40–46 · `tools/sim.py::enemy_floor` 28–34 |
| Mouse vuruşu, Hero canı, öfke (Godot) | `tools/sim.py::fight` 630–738 · `tools/sim.py::compute_power` 454–591 · `game/autoload/run_manager.gd::_mouse_tick` 250–282 · `game/autoload/run_manager.gd::_hero_tick` 438–452 · `game/autoload/run_manager.gd::rage_mult` 455–464 · `game/autoload/run_manager.gd::regen_per_s` 432–435 · `game/autoload/run_manager.gd::damage_reduction` 467–469 |
| Boss HP ve coin çarpanı | `tools/sim.py::boss_hp` 152–155 · `tools/sim.py::boss_coin_mult` 157–159 |
| MonCoin/NodeCoin düşümü | `tools/sim.py::moncoin_base` 48–50 · `tools/sim.py::nodecoin_base` 52–55 · `tools/sim.py::floor_coin_units` 193–205 |
| Auto-Pick Cards Node'u ve Realm Auto şeridi | `tools/content.py::NODES` 396–607 · `tools/sim.py::pick_card_auto` 937–943 · `tools/sim.py::grant_card_pick` 946–959 · `tools/sim.py::do_run` 1006–1222 · `game/autoload/run_manager.gd::auto_pick_cards` 775–783 · `game/scripts/systems/card_offer.gd::auto_pick` 122–128 · `game/scenes/ui/right_panel.gd::_build_auto_strip` 506–537 |
| Kart hakkı (her 10 kat), Select Card, seçim, Double Card, Reroll | `tools/content.py::PARAMS` 20–251 · `tools/sim.py::do_run` 1006–1222 · `tools/sim.py::grant_card_pick` 946–959 · `game/autoload/run_manager.gd::card_offer` 723–734 · `game/autoload/run_manager.gd::pick_card` 737–762 · `game/autoload/run_manager.gd::reroll_cards` 765–772 · `game/scenes/ui/card_picker.gd::_show` 112–147 · `game/scenes/ui/hud.gd::_build_select_card` 217–274 · `game/scenes/realm/realm.gd::open_cards` 55–69 |
| Kart mekanikleri (gerçek etki; sim simvalue) | `tools/content.py::CARDS` 804–853 · `tools/sim.py::build_stats` 407–441 · `game/scripts/combat/combat_sim.gd::cond_mult` 181–192 · `game/scripts/combat/combat_sim.gd::spread_burn` 286–303 · `game/scripts/combat/army.gd::card_fx` 140–156 · `game/autoload/run_manager.gd::_card_mods` 357–373 · `game/autoload/run_manager.gd::_chain_strike` 299–317 · `game/autoload/run_manager.gd::_card_tick` 320–331 |
| Region Boss kiti (yetenekler, hasar bütçesi, Phase 2, mermiler) | `tools/content.py::BOSS_ABILITIES` 958–969 · `tools/sim.py::fight` 630–738 · `game/scripts/combat/boss_ai.gd::tick` 58–82 · `game/scripts/combat/boss_ai.gd::_use` 101–130 · `game/scripts/combat/boss_ai.gd::budget` 90–98 · `game/scripts/combat/boss_ai.gd::mouse_hit` 173–185 · `game/autoload/run_manager.gd::_boss_kit_tick` 234–247 |
| Momentum Climb (Rekor Boss, Blitz, Cruise, Boss Pass) | `tools/sim.py::Profile.record_boss` 267–269 · `tools/sim.py::blitz_last_floor` 216–218 · `tools/sim.py::blitz_overrun` 605–608 · `tools/sim.py::army_total_dps` 600–602 · `tools/sim.py::trail_waves` 221–224 · `tools/sim.py::trail_coin_scale` 227–231 · `tools/sim.py::do_run` 1006–1222 |
| Stamina (run saati, bölge tüketimi, dolum, Endurance Node'ları) | `tools/sim.py::stamina_drain` 81–86 · `tools/sim.py::max_stamina` 88–90 · `tools/sim.py::do_run` 1006–1222 · `tools/calibrate.py::stamina_need` 48–51 · `game/autoload/run_manager.gd::_stamina_tick` 159–168 · `game/autoload/run_manager.gd::_refill_stamina` 171–174 · `game/scenes/ui/hud.gd::_update_stamina` 404–421 |
| Tam Sayı Kuralı (vuruş, düşüm, havuz, fiyat) | `tools/sim.py::roll_int` 67–74 · `tools/sim.py::round_coin` 57–61 · `tools/sim.py::round_stat` 63–65 · `game/scripts/combat/combat_sim.gd::whole` 157–162 · `game/scripts/combat/combat_sim.gd::_dot_damage` 165–172 · `game/autoload/run_manager.gd::_heal` 334–344 |
| Node fiyat dayanakları ve hedef katlar (kalibrasyon) | `tools/calibrate.py::fit_anchors` 218–239 · `tools/calibrate.py::run_income` 89–101 |
| LunaMon (savaş dışı yoldaş, yer tutucu) | `game/scripts/systems/visuals.gd::draw_lunamon` 190–202 |
| Upgrade eğrisi, fiyatı ve tavanı | `tools/sim.py::upg_dmg_mult` 161–163 · `tools/sim.py::upg_hp_mult` 165–167 · `tools/sim.py::upg_passive_mult` 169–171 · `tools/sim.py::upgrade_cost` 173–177 · `tools/sim.py::upgrade_cap` 746–749 · `game/scripts/systems/spending.gd::level_cap` 9–11 · `game/scripts/systems/spending.gd::over_cap` 55–57 · `game/scripts/systems/spending.gd::amount` 48–52 |
| Birim fiyatı (sınırsız ordu, k² freni, Recruiter indirimi), Evolve şartı | `tools/sim.py::unit_cost` 179–181 · `tools/sim.py::evolve_req` 751–753 · `tools/sim.py::spend` 756–820 · `game/scripts/systems/spending.gd::unit_price` 79–81 · `game/scripts/systems/spending.gd::can_recruit` 84–86 |
| Stat birleştirme ve pasifler | `tools/sim.py::Stats` 341–372 · `tools/sim.py::is_pct` 336–338 · `tools/sim.py::build_stats` 407–441 · `game/autoload/stat_system.gd::rebuild` 8–26 · `game/autoload/stat_system.gd::_add_passives` 29–45 |
| Ordu gücü ve kritik | `tools/sim.py::compute_power` 454–591 · `tools/sim.py::crit_factor` 448–451 · `game/scripts/combat/army.gd::form_list` 32–69 · `game/scripts/combat/army.gd::expected` 179–234 |
| Ordu saldırısı, hedefleme, element etkileri | `tools/sim.py::fight` 630–738 · `game/scripts/combat/army.gd::tick` 237–283 · `game/scripts/combat/army.gd::_attack` 324–379 · `game/scripts/combat/army.gd::volley_shares` 396–407 · `game/scripts/combat/army.gd::_on_hit` 410–414 · `game/scripts/combat/combat_sim.gd::control` 204–221 · `game/scripts/combat/combat_sim.gd::status_tick` 224–268 |
| Dalga üretimi | `tools/sim.py::make_wave` 611–627 |
| Savaş adımı (dalga/Boss, öfke, ölüm) | `tools/sim.py::fight` 630–738 |
| Otomatik harcama (Auto-Upgrade) | `tools/sim.py::spend` 756–820 · `game/scripts/systems/spending.gd::auto_spend` 146–160 · `game/scripts/systems/spending.gd::buy_unit` 89–101 · `game/scripts/systems/spending.gd::evolve` 119–137 |
| Fusion yapma, ücret, otomatik sıra | `tools/sim.py::fuse_all` 823–855 · `tools/sim.py::fusion_fee` 115–117 · `game/scripts/systems/fusion_table.gd::fuse` 45–72 · `game/scripts/systems/fusion_table.gd::auto_choice` 75–100 · `game/scripts/systems/fusion_table.gd::auto_fuse` 112–122 · `game/scripts/systems/formulas.gd::fusion_fee` 282–284 |
| Fusion gücü ve element vuruşları | `tools/sim.py::compute_power` 454–591 · `game/scripts/combat/army.gd::_fusion_form` 72–111 · `game/scripts/combat/army.gd::_element_hit` 417–464 · `game/scripts/combat/army.gd::_element_skill` 474–494 |
| Fusion Reserve kumbarası, Excluded Classes | `game/autoload/run_manager.gd::_pay` 409–429 · `game/scripts/systems/spending.gd::spendable` 140–143 · `game/scripts/systems/spending.gd::_buy_loop` 163–200 · `game/autoload/profile.gd::toggle_exclude` 414–421 |
| Fusion sekmesi (masa, koleksiyon, favoriler) | `game/scenes/ui/fusion_page.gd::refresh` 660–670 · `game/autoload/profile.gd::discover_fusion` 391–397 · `game/autoload/profile.gd::toggle_favorite` 400–406 |
| Rebirth (sıfırlama, Remembered Path, RC) ve RC ağacı | `tools/sim.py::do_rebirth` 1395–1417 · `tools/sim.py::remembered_path_floor` 119–121 · `tools/sim.py::boss_mutatecoin` 974–977 · `game/autoload/profile.gd::do_rebirth` 438–467 · `game/autoload/profile.gd::rebirth_ready` 431–435 · `game/autoload/profile.gd::can_buy_rb` 478–490 · `game/autoload/profile.gd::buy_rb` 493–511 · `game/autoload/profile.gd::take_relic` 514–521 · `game/scenes/ui/rebirth_screen.gd::_layout` 251–279 |
| Endless: Ascension yükü, Endless RC eşikleri, F999, esneyen tavanlar | `tools/sim.py::endless_rc_gain` 123–128 · `tools/sim.py::asc_charge` 130–133 · `tools/sim.py::endless_cap_bonus` 135–137 · `tools/sim.py::do_run` 1006–1222 · `tools/sim.py::finish_run` 1225–1258 · `game/autoload/run_manager.gd::_on_boss_killed` 635–675 · `game/autoload/run_manager.gd::_boss_pass` 620–632 · `game/autoload/run_manager.gd::_end` 694–715 · `game/autoload/run_manager.gd::damage_reduction` 467–469 · `game/autoload/run_manager.gd::regen_per_s` 432–435 · `game/scripts/systems/spending.gd::level_cap` 9–11 · `game/scripts/systems/formulas.gd::enemy_floor` 11–17 |
| Ascension ekranı, Endless düğmesi, Eternal paleti | `game/scenes/ui/ascension_screen.gd::_build_progress` 129–182 · `game/scenes/ui/ascension_screen.gd::_build_thresholds` 185–203 · `game/scenes/main.gd::show_ascension` 295–297 · `game/scripts/systems/visuals.gd::region_color` 174–179 |
| Geç oyun test profilleri (R1, R5/F150, Crown/F201) | `game/scripts/systems/dev_saves.gd::apply` 10–38 · `game/scripts/systems/dev_saves.gd::climb_nodecoin` 41–50 |
| Başarımlar: koşullar, açılma, bildirim, Steam | `tools/content.py::ACHIEVEMENTS` 1469–1501 · `game/scripts/systems/achievement_system.gd::met` 26–36 · `game/scripts/systems/achievement_system.gd::counter` 39–78 · `game/scripts/systems/achievement_system.gd::unlock_new` 98–110 · `game/autoload/steam_bridge.gd::queue_check` 38–43 · `game/autoload/steam_bridge.gd::sync_all` 62–70 · `game/scenes/ui/achievement_toast.gd::_next` 61–80 |
| Geliştirici menüsü (F12) | `game/scenes/ui/dev_menu.gd::_ready` 12–38 · `game/scenes/ui/dev_menu.gd::_load` 51–58 · `game/scenes/main.gd::toggle_dev_menu` 253–262 |
| Kapı / Crown ekran akışı, ara sahneler | `game/scenes/main.gd::_on_run_ended` 265–281 · `game/scenes/main.gd::_play_cutscene` 284–292 · `game/scenes/main.gd::show_rebirth` 300–302 · `game/autoload/run_manager.gd::_on_boss_killed` 635–675 |
| Auto-Node Architect (şablonu doldurma) | `game/autoload/profile.gd::fill_template` 524–547 · `game/autoload/run_manager.gd::_end` 694–715 |
| Kart teklifi | `tools/sim.py::rarity_weights` 862–871 · `tools/sim.py::card_eligible` 874–893 · `tools/sim.py::make_offer` 896–918 · `game/scripts/systems/card_offer.gd::rarity_weights` 12–23 · `game/scripts/systems/card_offer.gd::eligible` 31–52 · `game/scripts/systems/card_offer.gd::generate` 60–94 |
| Run akışı ve run sonu | `tools/sim.py::do_run` 1006–1222 · `tools/sim.py::finish_run` 1225–1258 |
| Rebirth kapısı ve kat tavanı | `tools/sim.py::Profile.gate_floor` 281–283 · `tools/sim.py::Profile.max_floor` 275–279 · `game/scripts/systems/formulas.gd::gate_floor` 321–324 · `game/scripts/systems/formulas.gd::max_floor` 327–332 |
| Node satın alınabilirlik (seviye, mühür, üst Node) | `tools/sim.py::node_available` 1274–1282 |
| Sınıf/Evolve/pasif kilidi | `tools/sim.py::class_unlocked` 388–392 · `tools/sim.py::evolve_unlocked` 395–399 · `tools/sim.py::passive_active` 402–404 · `game/autoload/profile.gd::class_unlocked` 272–274 · `game/autoload/profile.gd::evolve_unlocked` 277–279 · `game/autoload/profile.gd::passive_active` 282–284 |
| Sağ panel (Upgrade satırları, MajiMon sekmesi) | `game/scenes/ui/right_panel.gd::_sync_upgrade_rows` 190–217 · `game/scenes/ui/right_panel.gd::_make_card` 364–425 |
| Kayıt (atomik yazma, .bak, göç, profil yuvaları) | `game/autoload/save_manager.gd::write_slot` 56–72 · `game/autoload/save_manager.gd::read_slot` 75–87 · `game/autoload/save_manager.gd::migrate` 90–96 · `game/autoload/save_manager.gd::load_slot` 99–111 · `game/autoload/save_manager.gd::request_save` 27–32 · `game/autoload/profile.gd::to_dict` 132–152 · `game/autoload/profile.gd::from_dict` 155–236 |
| Kat başından devam, NC koruması, kart hakkı tekrarı | `game/autoload/run_manager.gd::resume` 83–103 · `game/autoload/run_manager.gd::save_dict` 106–114 · `game/autoload/run_manager.gd::_begin_floor` 499–526 · `game/autoload/run_manager.gd::_pay` 409–429 · `game/scripts/systems/run_state.gd::pack` 106–112 · `game/scripts/systems/run_state.gd::unpack` 115–146 |
| Node şablonları (5 yuva, respec + en ucuzdan yeniden alım) | `game/autoload/profile.gd::save_template` 239–242 · `game/autoload/profile.gd::apply_template` 245–251 · `game/scenes/ui/node_tree_screen.gd::_build_templates` 358–404 |
| FTUE ipuçları (ui.hint., profil başına bir kez) | `game/autoload/profile.gd::hint_once` 118–124 · `game/scenes/ui/hint_bubble.gd::show_once` 34–41 · `game/scenes/ui/hud.gd::_ftue` 424–453 |
| Ayarlar ekranı, tuş atama, ayarların uygulanması | `game/scenes/ui/settings_screen.gd::_build` 34–62 · `game/scenes/ui/settings_screen.gd::_input` 276–287 · `game/scripts/systems/game_settings.gd::apply_all` 17–22 · `game/scripts/systems/game_settings.gd::rebind` 88–100 · `game/scripts/systems/game_settings.gd::pressed` 110–112 · `game/scenes/main.gd::open_settings` 204–217 |
| Pause katmanı ve menüye dönüş | `game/scenes/ui/pause_menu.gd::_ready` 10–54 · `game/scenes/realm/realm.gd::_process` 72–87 · `game/scenes/main.gd::quit_to_menu` 228–234 · `game/autoload/run_manager.gd::suspend` 117–122 |
| Ana Menü: Continue, profil seçici, kahraman adı | `game/scenes/ui/main_menu.gd::_build_slots` 124–173 · `game/scenes/main.gd::revive` 178–193 · `game/scenes/main.gd::_select_profile` 196–201 |
| Tam oyun simülasyonu | `tools/sim.py::simulate` 1424–1440 · `tools/sim.py::summarize` 1443–1455 |
| Simülasyon raporu | `tools/sim_report.py::one` 21–29 · `tools/sim_report.py::endless_probe` 32–56 · `tools/sim_report.py::climb_stats` 82–99 · `tools/sim_report.py::playtest_rows` 63–79 |
| Oyuncu tipi testi (Node alım alışkanlıkları, alımsız süre) | `tools/playtest.py::play` 22–64 · `tools/sim.py::pick_node` 1308–1337 · `tools/sim.py::buy_nodes` 1360–1392 · `tools/sim.py::buy_mc_nodes` 1340–1357 · `game/tests/run_tests.gd::_run_playtest` 274–401 |
| GDD'ye tablo yer tutucusu ekle | `tools/build_gdd.py::TABLES` 633–644 · `tools/build_gdd.py::fill` 650–668 |
| GDD bölümlerini birleştir | `tools/build_gdd.py::build_md` 671–679 |
| GDD sayı biçimi (oyunla aynı) | `tools/build_gdd.py::num` 32–55 |
| Markdown → Word blokları | `tools/build_gdd.py::md_to_blocks` 716–772 · `tools/md2docx.js::makeTable` 56–80 |
| Excel sayfaları | `tools/build_excel.py::SHEETS_DOC` 165–182 · `tools/build_excel.py::sheet` 62–67 |
| Excel formül önbelleği | `tools/build_excel.py::inject_cached_values` 1010–1074 |
| Excel oyun metinleri sayfası | `tools/build_excel.py::§15)` 963–1077 |
| JSON dosyası ekle | `tools/export_json.py::§2)` 160–231 · `tools/export_json.py::dump` 167–172 |
| Test vektörü ekle | `tools/export_json.py::§3)` 232–469 · `tools/export_json.py::tv` 238–241 |
| Çapraz kontrol ekle | `tools/crosscheck.py::ok` 33–34 |
| Yeni görsel ekle (sprite, kart) | `tools/art_import.py::plan` 58–105 · `tools/art_import.py::upload` 337–354 · `tools/art_import.py::unzoom` 167–184 · `tools/art_import.py::fetch` 377–397 · `tools/art_import.py::process` 444–489 · `tools/art_import.py::sheet` 492–517 |
| Sprite yönünü ya da kesimini düzelt | `tools/art_import.py::process` 444–489 · `tools/art_import.py::cutout` 400–441 |
| Bölge harita katmanları | `tools/art_maps.py::build` 153–190 · `tools/art_maps.py::seamless_x` 97–109 · `tools/art_maps.py::detect_bands` 136–150 · `game/scenes/realm/world_view.gd::_draw_back` 282–297 · `game/scenes/realm/world_view.gd::_draw_front` 300–307 · `game/scenes/realm/world_view.gd::_draw_strip` 273–279 |
| Kart görseli ve yazı kutuları | `tools/art_cards.py::finish` 81–104 · `game/scenes/ui/card_picker.gd::_picture_card` 150–239 · `game/scenes/ui/card_picker.gd::_pic_box` 242–246 |
| PixelLab kütüphanesine kaydet | `tools/art_import.py::library` 229–334 · `tools/art_import.py::display_name` 195–215 · `tools/art_import.py::mcp_call` 152–164 |
| Sprite boyutu, dünya çözünürlüğü | `game/scripts/systems/visuals.gd::SPRITE_H` 46–49 · `game/scripts/systems/visuals.gd::RENDER_SCALE` 43–45 · `game/scripts/systems/visuals.gd::draw_sprite` 146–157 · `game/scripts/systems/visuals.gd::draw_art` 136–143 |
| Kod haritası (tarayıcılar, referans çözümü) | `tools/build_map.py::scan_python` 109–161 · `tools/build_map.py::scan_gd` 217–248 · `tools/build_map.py::resolve_refs` 308–347 |

## 2. Dosyalar

| Dosya | Satır | Görev |
|---|---|---|
| `tools/analyze.py` | 85 | Simulasyon raporu: pacing hedeflerini kontrol eder. Kullanim: python analyze.py [seed ...] |
| `tools/art_cards.py` | 104 | Kart gorsellerinin son islemi (GDD 13.1): yazi kutularini bulur, cerceveye gomulu nadirlik yazisini siler. |
| `tools/art_import.py` | 549 | Gorsel hatti: referans gorseller (Majimon Character & Maps/) -> PixelLab -> game/art/. |
| `tools/art_maps.py` | 230 | Bolge konsept gorselini (gercek piksele indirilmis hali) oyunun uc harita katmanina boler (GDD 13.1). |
| `tools/build_excel.py` | 1077 | build_excel.py — content.py + sim_results.json → "GDD & Balance/Majimon_Balance_v2.0.xlsx" |
| `tools/build_gdd.py` | 784 | GDD v2.0 ureticisi. |
| `tools/build_map.py` | 525 | build_map.py — Proje haritasi ureticisi: docs/CODE_MAP.md (yalnizca Python standart kutuphanesi). |
| `tools/calibrate.py` | 248 | Node seviyelerinin hedef katlarini (tf) GUC KATKISINA gore otomatik dagitir. |
| `tools/content.py` | 1576 | MAJIMON — TEK VERI KAYNAGI (Single Source of Truth) |
| `tools/crosscheck.py` | 340 | crosscheck.py — GDD (md/docx) ↔ Balance Excel ↔ godot_data JSON çapraz denetimi + "oyun yalnızca İngilizce" kuralı. |
| `tools/export_json.py` | 538 | export_json.py — content.py → godot_data/*.json (+ test_vectors.json, achievements.json, i18n/strings.csv) |
| `tools/md2docx.js` | 219 | tools/md2docx.js — gdd_blocks.json → "GDD & Balance/Majimon_GDD_v2.0.docx" |
| `tools/playtest.py` | 112 | Oyuncu tipi testi ("tester" raporu): ayni oyunu farkli Node alim aliskanliklariyla oynatir ve nerede tikandigini olcer. |
| `tools/sim.py` | 1467 | MAJIMON denge simulatoru (referans uygulama). |
| `tools/sim_report.py` | 130 | Dondurulmus dengenin simulasyon raporu -> tools/sim_results.json |
| `game/autoload/event_bus.gd` | 62 | extends Node — Global signal hub: game logic emits, UI listens. Holds no state. |
| `game/autoload/game_data.gd` | 126 | extends Node — Read-only game data loaded once from res://data/*.json (generated by tools/export_json.py). |
| `game/autoload/profile.gd` | 555 | extends Node — Persistent player state (GDD 14.3); the single source of truth outside a run. SaveManager writes it. |
| `game/autoload/rng.gd` | 25 | extends Node — The only sources of randomness: combat, card offers and Twin Evolution. |
| `game/autoload/run_manager.gd` | 816 | extends Node — Run state machine and fixed-step combat loop (GDD 2.3, 15.4, 15.5). |
| `game/autoload/save_manager.gd` | 143 | extends Node — Save files (GDD 14.3): one JSON per profile slot, atomic write (.tmp -> .bak -> .json), .bak fallback, version migratio… |
| `game/autoload/stat_system.gd` | 85 | extends Node — Stat aggregation (GDD 3.6 / 15.3): pct stats add within a source and multiply across sources. |
| `game/autoload/steam_bridge.gd` | 70 | extends Node — Steamworks wrapper (GDD 14.6): uses GodotSteam when its "Steam" singleton exists and Steam starts; otherwise it is |
| `game/scenes/main.gd` | 352 | extends Control — Root scene: switches between Main Menu, Realm, Summary, cutscenes, Node Tree and Rebirth; Settings opens over any |
| `game/scenes/main.tscn` | 10 | kök: Main (Control) · 1 node · script: res://scenes/main.gd |
| `game/scenes/realm/realm.gd` | 103 | extends Control — Realm screen: the world fills the field (left 900 px) under a floating HUD; right purchase panel (380 px). |
| `game/scenes/realm/world_view.gd` | 368 | extends Node2D — Draws the world (fills the Realm field): region layers, sprites (or placeholder shapes) and effects; forwards mouse |
| `game/scenes/ui/achievement_toast.gd` | 80 | extends CanvasLayer — Achievement toast (GDD 14.6): a card slides in at the top of any screen when an achievement unlocks; several |
| `game/scenes/ui/ascension_screen.gd` | 244 | extends Control — Eternal Ascension screen (GDD 8, 12.1; UI reference Ascension): Endless level, record, enemy shift, Endless RC |
| `game/scenes/ui/card_picker.gd` | 384 | extends Control — Card Pick layer (UI reference 07, GDD 9.1 / 12.1): opened from Select Card over the Realm; the game waits while open. |
| `game/scenes/ui/cutscene.gd` | 179 | extends Control — Panel cutscene (Prologue "Realm Collapse", GDD 6.2/11, UI reference): cards revealed one by one; click/Space next, Skip. |
| `game/scenes/ui/dev_menu.gd` | 77 | extends CanvasLayer — Developer menu (GDD 12.5, 14.6): F12 in debug builds only. Loads the late-game test profiles, adds currencies and |
| `game/scenes/ui/fusion_page.gd` | 670 | extends Control — Fusion tab of the right panel (GDD 4.5, 5.4, 12.2; UI reference RealmFusion): Fusion Table with Inventory and the |
| `game/scenes/ui/hint_bubble.gd` | 59 | class_name HintBubble · extends PanelContainer — One-time FTUE hint (GDD 12.4): a gold bubble with a short line that fades after a few seconds. |
| `game/scenes/ui/hud.gd` | 527 | extends Control — Realm HUD floating over the field (UI reference): floor and wave cards, icon buttons, coin pills, notices, HP card. |
| `game/scenes/ui/main_menu.gd` | 223 | extends Control — Main menu (UI reference): Majimon logo, Revive (no Start/Play, GDD 2.2) or Continue for a saved run (GDD 14.3), |
| `game/scenes/ui/node_tree_screen.gd` | 550 | extends Control — Node Tree screen (GDD 6.1, UI reference): pan/zoom tree from nodes.json grid, detail panel with Buy, free Respec, Reviv… |
| `game/scenes/ui/pause_menu.gd` | 104 | extends Control — Pause overlay (UI reference "Pause"): shown while the run is paused; Resume, Settings, Retreat, Quit to the menu. |
| `game/scenes/ui/rebirth_screen.gd` | 425 | extends Control — Rebirth screen (GDD 7, 12.1; UI reference Rebirth): left card offers the Rebirth after the gate boss (Rebirth / |
| `game/scenes/ui/right_panel.gd` | 665 | extends Panel — Right purchase panel (UI reference): diamond tabs, Upgrade rows (Mouse, Vitality, Majimon Power, Passives), |
| `game/scenes/ui/settings_screen.gd` | 287 | extends Control — Settings screen (GDD 12.3, UI reference "Settings"): Display, Audio and Controls columns; every change is saved at |
| `game/scenes/ui/summary.gd` | 149 | extends Control — Run Summary (GDD 2.5, UI reference): stat tiles, coins earned, hint chips; Upgrade (Node Tree) or Revive. |
| `game/scripts/combat/army.gd` | 494 | class_name Army · extends RefCounted — Majimon army in combat: one shooter per form (base / Evolved) with discrete attacks, skills and status effects (GDD 3.1… |
| `game/scripts/combat/boss_ai.gd` | 222 | class_name BossAI · extends RefCounted — Region Boss kit (GDD 3.4, 10.2): ability timers with the damage budget, Milestone Phase 2, projectiles, summons, regen. |
| `game/scripts/combat/combat_sim.gd` | 359 | class_name CombatSim · extends RefCounted — Logic-only battlefield: enemy records, spawning, movement, hits, status effects and enemy attacks (no nodes, no drawing… |
| `game/scripts/systems/achievement_system.gd` | 118 | class_name AchievementSystem · extends RefCounted — Achievement conditions (GDD 14.6, 21.6): each achievements.json condition is read from the profile and the live run. |
| `game/scripts/systems/card_offer.gd` | 128 | class_name CardOffer · extends RefCounted — Card offers (GDD 9.2-9.3): rarity weights with Card Luck, eligibility on the field, weighted offer without |
| `game/scripts/systems/dev_saves.gd` | 79 | class_name DevSaves · extends RefCounted — Late-game test profiles (GDD 12.5): R1 start, R5 at F150 and Crown at F201, built from the data so they follow |
| `game/scripts/systems/formulas.gd` | 332 | class_name Formulas · extends RefCounted — Core balance formulas; a 1:1 port of tools/sim.py checked by tests/test_vectors.json. |
| `game/scripts/systems/fusion_table.gd` | 122 | class_name FusionTable · extends RefCounted — Elemental Fusion (GDD 4.5, 5.4): recipes, fee, fusing stars and the auto-fusion order (same as sim.fuse_all). |
| `game/scripts/systems/game_settings.gd` | 134 | class_name GameSettings · extends RefCounted — Applies Profile.settings (GDD 12.3): window mode, audio buses, rebindable keys (InputMap actions), number format; |
| `game/scripts/systems/number_format.gd` | 71 | class_name NumberFormat · extends RefCounted — Player-facing number formatting (GDD 12.3 / 14.4): 999, 1.23K ... 1.00Dc, then 1.25e36. |
| `game/scripts/systems/run_state.gd` | 167 | class_name RunState · extends RefCounted — State of one run (lost on death except what Profile already holds). |
| `game/scripts/systems/spending.gd` | 200 | class_name Spending · extends RefCounted — Realm purchases and the single auto-spend algorithm (GDD 5.4): Upgrades, Majimon units and Evolve. |
| `game/scripts/systems/visuals.gd` | 296 | class_name Visuals · extends RefCounted — World visuals (GDD 13): the sprite from res://art if the file exists, else a coloured placeholder shape; sizes do not a… |
| `game/tests/run_tests.gd` | 1875 | extends Node — Headless test scene: Formulas vectors, NumberFormat, run loop, army and combat scenarios. Exit code 0 = all passed. |
| `game/tests/run_tests.tscn` | 6 | kök: RunTests (Node) · 1 node · script: res://tests/run_tests.gd |
| `game/ui/ui_icon.gd` | 146 | class_name UiIcon · extends Control — Small vector icon drawn in code (placeholder until icon art exists); kind picks the glyph. |
| `game/ui/theme/ui_theme.gd` | 207 | class_name UiTheme · extends RefCounted — Builds the single UI theme in code from the UI reference kit (TECHNICAL 4.11): colours, Fredoka/Nunito, rounded boxes. |

## 3. tools/ sembolleri

### tools/analyze.py (85 satır)

_Simulasyon raporu: pacing hedeflerini kontrol eder. Kullanim: python analyze.py [seed ...]_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 9–26 | `region_report(prof)` | def | Her (rebirth, boss katı) icin: bolgeye ilk giristen boss kesimine kadar kac run (o bolgede biten run sayisi). |
| 29–71 | `summary(prof, print_runs)` | def |  |

### tools/art_cards.py (104 satır)

_Kart gorsellerinin son islemi (GDD 13.1): yazi kutularini bulur, cerceveye gomulu nadirlik yazisini siler._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 20–33 | `_flood(near, seen, sy, sx)` | def | near maskesinde (sy, sx)'ten baslayan 4-komsu bagli alan. |
| 36–73 | `_component(rgb, alpha, part)` | def | Arama bolgesindeki koyu renklerden birinin, kutu olcusune uyan ve ortalanmis en buyuk bagli alani: (maske, renk). |
| 76–78 | `_bbox(mask)` | def |  |
| 81–104 | `finish(im)` | def | Kesilmis kart gorselini temizler ve buyutur; (gorsel, yerlesim) dondurur. Yerlesim oranlari [x, y, w, h]. |

### tools/art_import.py (549 satır)

_Gorsel hatti: referans gorseller (Majimon Character & Maps/) -> PixelLab -> game/art/._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 43–45 | `slug(name)` | def | 'Timber Wolf' -> 'timber_wolf' (dosya adi). |
| 48–50 | `load()` | def | Manifest sozlugu (anahtar -> girdi). |
| 53–55 | `save(m)` | def | Manifesti yazar. |
| 58–105 | `plan()` | def | Referans dosyalarini oyun verisindeki kimliklerle esler; var olan girdilerin is bilgisini korur. |
| 112–149 | `_mcp_post(body, timeout)` | def | PixelLab MCP sunucusuna tek JSON-RPC istegi (anahtar ~/.claude.json'daki bu projenin ayarindan okunur). |
| 152–164 | `mcp_call(tool, args, timeout)` | def | Bir PixelLab aracini cagirir; donen metni verir. |
| 167–184 | `unzoom(group)` | def | Gruptaki yuklenmis ama isi baslatilmamis girdiler icin unzoom_image baslatir (0.1 hak / gorsel). |
| 187–189 | `FOLDERS` | sabit |  |
| 195–215 | `display_name(k, e)` | def | PixelLab kutuphanesinde gorunen ad (referans dosya adindan). |
| 218–226 | `_lib_upload(path, state)` | def | Bir dosyayi PixelLab'e yukler; upload:<id> dondurur (yukleme adresi 10 dakikada bir yenilenir). |
| 229–334 | `library(group)` | def | Islenmis gorselleri PixelLab hesabina kaydeder: sprite -> Objects (animate_object ile sonradan canlandirilir), |
| 337–354 | `upload(group, url)` | def | Gruptaki henuz yuklenmemis referanslari yukler. |
| 357–363 | `pending(group)` | def | Is baslatilmamis girdileri yazar. |
| 366–374 | `set_jobs(pairs)` | def | ANAHTAR=JOB ciftlerini kaydeder. |
| 377–397 | `fetch()` | def | Is kimligi olup ham dosyasi olmayanlari indirir. |
| 400–441 | `cutout(im, keep_pockets, tol, pocket_min)` | def | Kenardan baslayan beyaz zemini seffaf yapar; kapali beyaz cepleri (>= pocket_min piksel) de temizler. |
| 444–489 | `process(group)` | def | Ham ciktilari oyun dosyalarina cevirir (sprite: kesme + kirpma + ayna; kart: yalniz dis zemin). |
| 492–517 | `sheet(group, raw, out_dir)` | def | Grup icin etiketli inceleme tablosu (koyu damali zemin; ham ya da islenmis). |

### tools/art_maps.py (230 satır)

_Bolge konsept gorselini (gercek piksele indirilmis hali) oyunun uc harita katmanina boler (GDD 13.1)._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 37–40 | `_diff(a, b)` | def | Iki RGB dizisinin piksel basina renk farki (kare toplami). |
| 43–50 | `_smooth(cost)` | def | Dikis maliyeti: pikselin ve komsularinin farki (ince ayrintilarin ortasindan kesmeyi pahali yapar). |
| 53–78 | `_vseam(cost, step)` | def | Yukaridan asagi en ucuz yol; satir basina sutun indeksi dondurur. |
| 81–94 | `_hseam_periodic(cost)` | def | Soldan saga en ucuz yol, basladigi satirda biter (yatay periyodik); sutun basina satir indeksi. |
| 97–109 | `seamless_x(img, ox)` | def | Goruntuyu yatay periyodik yapar; genislik ox kadar kisalir. |
| 112–121 | `stack_y(a, b, oy)` | def | a'nin altina b'yi oy satir bindirerek diker (ikisi de yatay periyodik). |
| 124–133 | `periodic_y(m, oy)` | def | m'yi dikey periyodik yapar (yukseklik oy kisalir); ilk oy satir karisimdir. |
| 136–150 | `detect_bands(img)` | def | Zemin bandinin [y1, y2) satirlarini bulur: orta bandin paletine uyan piksel orani yuksek satirlar. |
| 153–190 | `build(key, debug_dir)` | def | Bir bolgenin uc katmanini uretir; olculeri dondurur. |
| 193–208 | `scene(key, view_w)` | def | Uc katmani oyundaki yerlesimle birlestirir (view_w x VIEW_H); PixelLab haritasi ve onizleme icin. |
| 211–230 | `preview(key, out_dir, view_w, shift)` | def | Oyundaki yerlesimle iki periyotluk onizleme uretir (dikisleri gozle denetlemek icin). |

### tools/build_excel.py (1077 satır)

_build_excel.py — content.py + sim_results.json → "GDD & Balance/Majimon_Balance_v2.0.xlsx"_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 32–136 | **§ Stil** | bolum |  |
| 62–67 | `sheet(name, widths)` | def |  |
| 70–75 | `title(ws, text, note)` | def |  |
| 78–81 | `sub(ws, row, text, col)` | def |  |
| 84–91 | `hdr(ws, row, labels, col)` | def |  |
| 94–104 | `put(ws, row, col, value, kind, fmt, key, wrap)` | def |  |
| 107–108 | `name(nm, ws, ref)` | def |  |
| 111–112 | `q(title_)` | def |  |
| 115–116 | `absref(col, row)` | def |  |
| 119–121 | `roundp(x)` | def | content.round_price'ın Excel karşılığı: <100 tam sayı (en az 1), >=100 ilk 2 anlamlı basamak. |
| 124–126 | `roundc(x)` | def | sim.round_coin'in Excel karşılığı: p_coin_round_below altında en yakın tam sayı (en az 1), üstünde değişmez. |
| 129–134 | `fx_str(v)` | def |  |
| 137–161 | **§ PARAMS kaynak yorumlarini oku (grup + aciklama)** | bolum |  |
| 140–159 | `param_meta()` | def |  |
| 162–221 | **§ 1) Okuma** | bolum |  |
| 165–182 | `SHEETS_DOC` | sabit |  |
| 222–280 | **§ 2) Parametreler** | bolum |  |
| 281–352 | **§ 3) Dusmanlar** | bolum |  |
| 353–395 | **§ 4) Bolgeler (Kat_Tablosu bolge adlarini buradan okur)** | bolum |  |
| 396–459 | **§ 5) Kat_Tablosu** | bolum |  |
| 460–491 | **§ 6) Upgrade** | bolum |  |
| 492–507 | **§ 7) Birimler** | bolum |  |
| 508–528 | **§ 7b) Stamina** | bolum |  |
| 529–567 | **§ 8) Siniflar** | bolum |  |
| 568–586 | **§ 9) Fusion** | bolum |  |
| 587–676 | **§ 10) Nodelar + Node_Seviyeleri** | bolum |  |
| 677–737 | **§ 11) Rebirth** | bolum |  |
| 738–778 | **§ 12) Kartlar** | bolum |  |
| 779–900 | **§ 13) Simulasyon** | bolum |  |
| 901–962 | **§ 14) Akis_Kontrol** | bolum |  |
| 963–1077 | **§ 15) Oyun_Metinleri — OYUN TAMAMEN INGILIZCE (GDD §0.2, §14.6, §21)** | bolum |  |
| 1010–1074 | `inject_cached_values(path)` | def |  |

### tools/build_gdd.py (784 satır)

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
| 117–186 | **§ X: skalerler** | bolum |  |
| 120–124 | `endless_first(floor)` | def |  |
| 187–646 | **§ T: tablolar** | bolum |  |
| 190–206 | `T_identity()` | def | TABLES['identity'] girdisi |
| 209–216 | `T_climb()` | def | TABLES['climb'] girdisi |
| 219–226 | `T_climb_zones()` | def | TABLES['climb_zones'] girdisi |
| 229–234 | `T_stamina()` | def | TABLES['stamina'] girdisi |
| 237–246 | `POLICY_TR` | sabit |  |
| 249–260 | `T_playtest()` | def | TABLES['playtest'] girdisi |
| 263–270 | `T_stamina_steps()` | def | TABLES['stamina_steps'] girdisi |
| 273–281 | `T_enemy_roles()` | def | TABLES['enemy_roles'] girdisi |
| 284–290 | `T_wave_pattern()` | def | TABLES['wave_pattern'] girdisi |
| 293–301 | `T_floor_table()` | def | TABLES['floor_table'] girdisi |
| 304–308 | `T_boss_abilities()` | def | TABLES['boss_abilities'] girdisi |
| 311–315 | `T_stats()` | def | TABLES['stats'] girdisi |
| 318–347 | `T_classes()` | def | TABLES['classes'] girdisi |
| 350–356 | `T_passives()` | def | TABLES['passives'] girdisi |
| 359–365 | `T_fusions()` | def | TABLES['fusions'] girdisi |
| 368–373 | `T_upgrade_lines()` | def | TABLES['upgrade_lines'] girdisi |
| 376–381 | `T_upgrade_curve()` | def | TABLES['upgrade_curve'] girdisi |
| 384–388 | `T_unit_cost()` | def | TABLES['unit_cost'] girdisi |
| 391–402 | `T_node_summary()` | def | TABLES['node_summary'] girdisi |
| 405–408 | `eff_tr(n)` | def |  |
| 411–427 | `T_nodes(branches)` | def |  |
| 430–443 | `T_rebirth_gates()` | def | TABLES['rebirth_gates'] girdisi |
| 446–462 | `T_cycles()` | def | TABLES['cycles'] girdisi |
| 465–472 | `T_rebirth_nodes()` | def | TABLES['rebirth_nodes'] girdisi |
| 475–489 | `T_rarity()` | def | TABLES['rarity'] girdisi |
| 492–497 | `T_cards()` | def | TABLES['cards'] girdisi |
| 500–507 | `T_regions()` | def | TABLES['regions'] girdisi |
| 510–512 | `mm(k, f)` | def |  |
| 515–551 | `T_sim_summary()` | def | TABLES['sim_summary'] girdisi |
| 554–569 | `T_boss_runs()` | def | TABLES['boss_runs'] girdisi |
| 572–581 | `T_endless_progress()` | def | TABLES['endless_progress'] girdisi |
| 584–585 | `T_glossary()` | def | TABLES['glossary'] girdisi |
| 588–589 | `T_ui_strings()` | def | TABLES['ui_strings'] girdisi |
| 592–593 | `T_story_strings()` | def | TABLES['story_strings'] girdisi |
| 596–598 | `T_achievements()` | def | TABLES['achievements'] girdisi |
| 601–602 | `T_strings_nodes()` | def | TABLES['strings_nodes'] girdisi |
| 605–606 | `T_strings_rb()` | def | TABLES['strings_rb'] girdisi |
| 609–610 | `T_strings_cards()` | def | TABLES['strings_cards'] girdisi |
| 613–630 | `T_strings_misc()` | def | TABLES['strings_misc'] girdisi |
| 633–644 | `TABLES` | sabit |  |
| 647–681 | **§ Birlestirme** | bolum |  |
| 650–668 | `fill(text)` | def |  |
| 671–679 | `build_md()` | def |  |
| 682–784 | **§ Markdown -> blok JSON (md2docx.js girdisi)** | bolum |  |
| 685–703 | `inline(s)` | def | '**kalin**' ve '`kod`' -> [{t, b, c}] |
| 706–713 | `split_row(line)` | def |  |
| 716–772 | `md_to_blocks(md)` | def |  |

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

### tools/calibrate.py (248 satır)

_Node seviyelerinin hedef katlarini (tf) GUC KATKISINA gore otomatik dagitir._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 36–39 | `stamina_levels()` | def | Stamina Node seviyeleri, alinma sirasiyla (NODE_TF, sonra seviye). |
| 42–45 | `stamina_seconds(prof)` | def | Profilin 1 Stamina/sn tuketimde dayandigi sure (Max Stamina / tuketim carpani). |
| 48–51 | `stamina_need(T)` | def | T katini bitirmek icin gereken Stamina (1/sn olcekli): bolge tuketimi x bolgedeki kat sirasi x T_FLOOR. |
| 54–66 | `mc_unlocks(prof, n_mc)` | def | MC_PRIORITY sirasiyla, parent'i acik olanlari ac. |
| 69–86 | `surplus(prof, T, rebirths)` | def |  |
| 89–101 | `run_income(prof, T)` | def | T katinda biten bir run'in beklenen NodeCoin geliri: onceki katlarin tamami + T katinin LAST_FLOOR_SHARE'i + |
| 104–116 | `level_order(max_tf)` | def | Mevcut NODE_TF'e gore (seviye fiyati / sim_w) sirali seviye listesi. |
| 119–191 | `calibrate(verbose)` | def |  |
| 197–204 | `write_levels(verbose)` | def | Seviye hedef katlarini yeniden dagitir, dosyaya yazar ve content fiyatlarini yeniler. |
| 207–215 | `act1(seed, max_hours)` | def | Act 1 simulasyonu (ilk Rebirth'e ya da sure sinirina kadar). |
| 218–239 | `fit_anchors(rounds, verbose)` | def | Fiyat dayanaklarini hesaplar: fiyat(tf) = COST_FRACTION x run_income(tf). Seviye sirasi fiyata bagli oldugu icin |

### tools/content.py (1576 satır)

_MAJIMON — TEK VERI KAYNAGI (Single Source of Truth)_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 15–15 | `VERSION` | sabit |  |
| 17–252 | **§ 1) GLOBAL PARAMETRELER** | bolum |  |
| 20–251 | `PARAMS` | sabit |  |
| 253–269 | **§ 2) DUSMAN ROLLERI (Ön Sıra, Tank, Arka Sıra, Sürü, Boss)** | bolum |  |
| 256–263 | `ENEMY_ROLES` | sabit |  |
| 266–266 | `WAVE_PATTERN` | sabit | Dalga deseni: wave w (0..9), slot i -> role = WAVE_PATTERN[(w + 3*i) % 10] |
| 268–268 | `ROLE_UNLOCK_FLOOR` | sabit | Rollerin ilk gorulmeye basladigi kat (oyunun cok basinda sadece Ön Sıra gelir) |
| 270–378 | **§ 3) MAJIMON SINIFLARI (9)** | bolum |  |
| 276–349 | `CLASSES` | sabit | dmg: vurus basi hasar, rate: vurus/sn, crit: TABAN kritik sansi (tavan degil!) |
| 352–352 | `UNIT_DMG_SCALE` | sabit | Dusuk sayili baslangic (kullanici karari 2026-12-08): sinif vurus hasarlari x0.25 olceklenir (NajiMon 2.5, FajiMon 4 ..… |
| 355–355 | `CLASS_BY_ID` | sabit |  |
| 356–356 | `ELEMENTS` | sabit |  |
| 360–369 | `PASSIVES` | sabit | Pasifler: taban deger (Pasif Upgrade seviyesi L ile: deger = taban * (1 + 0.10*L)) |
| 372–377 | `UPGRADE_LINES` | sabit | Realm Upgrade menusu satirlari (MonCoin) — taban fiyat; fiyat(L) = taban * 1.25^L (L = mevcut seviye) |
| 379–729 | **§ 4) NORMAL NODE AGACI (92 Node)** | bolum |  |
| 388–392 | `N(id, branch, tier, d, l, parent, max_lv, cost, r, effects, name, desc_tr, desc_en, currency, sim_w, sealed_until_rebirth, unlocks)` | def | Konum: dal-yerel (derinlik d, serit l). Donusum: N:(l,-d) E:(d,l) W:(-d,l) S:(l,d) ; root (0,0); naji: KD diyagonal; |
| 396–607 | `NODES` | sabit |  |
| 608–608 | `NODE_BY_ID` | sabit |  |
| 611–619 | `round_price(x)` | def | Fiyat yuvarlama (her seviye AYRI yuvarlanir): <100 tam sayi; >=100 ilk 2 anlamli basamak (1234 -> 1200). |
| 625–642 | `NODE_TF` | sabit | Hedef efektif kat (tf): Node'un 1. seviyesinin "tipik oyuncu" tarafindan alinmasi beklenen kat. |
| 645–656 | `node_cost_log10(tf)` | def |  |
| 659–660 | `node_cost_from_tf(tf)` | def |  |
| 663–669 | `apply_node_tf()` | def |  |
| 672–703 | `apply_level_costs()` | def | content_levels.json (calibrate.py ciktisi) varsa: her seviyenin hedef kati -> o seviyenin fiyati. |
| 710–727 | `node_grid_pos(n)` | def | Dal-yerel (d,l) -> Godot agac ekraninda izgara (x,y). 1 izgara = 96 px onerilir. |
| 730–786 | **§ 5) REBIRTH NODE AGACI (16 RC Node + Crown of Eternity + Eternal Power)** | bolum |  |
| 733–785 | `REBIRTH_NODES` | sabit |  |
| 787–855 | **§ 6) ROGUELITE KARTLARI (42)** | bolum |  |
| 791–791 | `RARITIES` | sabit | Nadirlik agirliklari (toplam 100). Card Luck I/II ve Mythic Awakening asagidaki delta'lari ekler. |
| 792–792 | `RARITY_BASE_WEIGHTS` | sabit |  |
| 793–793 | `CARD_LUCK_1_DELTA` | sabit |  |
| 794–794 | `CARD_LUCK_2_DELTA` | sabit |  |
| 795–795 | `MYTHIC_AWAKENING_MYTHIC_WEIGHT_MULT` | sabit |  |
| 796–796 | `RARITY_COLORS` | sabit |  |
| 799–801 | `C(id, rarity, name, req, max_stack, effects, desc_tr, desc_en, sim_value)` | def |  |
| 804–853 | `CARDS` | sabit | req: None \| "class:<id>" (temel/evolved/fusion herhangi bir formu sahnede) \| "classes:a+b" \| "elements>=3" \| "mythic_aw… |
| 854–854 | `CARD_BY_ID` | sabit |  |
| 856–889 | **§ 7) FUSION KATALOGU (28) — her tarif teknik olarak NovajiMon + 2 farkli Evolved** | bolum |  |
| 859–888 | `FUSIONS` | sabit |  |
| 890–970 | **§ 8) BOLGELER (20) ve CANAVARLAR (100)** | bolum |  |
| 894–955 | `REGIONS` | sabit | advantage: o bolgede +%20 hasar alan Majimon ailesi (temel+evolved+o elementi iceren fusion) |
| 958–969 | `BOSS_ABILITIES` | sabit | Boss yetenek sablonlari (Godot: BossAbility kaynaklari). Sayilar boss'un normal vurus hasarina gore. |
| 971–990 | **§ 9) PACING HEDEFLERI (simulasyon kabul kriterleri)** | bolum |  |
| 974–989 | `TARGETS` | sabit |  |
| 991–1090 | **§ 10) STAT SOZLUGU (Godot StatSystem bunu okur)** | bolum |  |
| 1001–1088 | `STAT_DEFS` | sabit | kind: |
| 1091–1576 | **§ 11) OYUN DILI ve OYUN ICI METINLER — OYUN TAMAMEN INGILIZCEDIR** | bolum |  |
| 1097–1097 | `GAME_LANGUAGE` | sabit | Kullanici karari (2026-12-07): oyuncunun gordugu HER metin Ingilizcedir (UI, hikaye, aciklamalar, basarimlar, |
| 1099–1099 | `EN_ALLOWED_NON_ASCII` | sabit | Ingilizce metinlerde ASCII disinda izin verilen semboller (pixel font bunlari da icermeli; GDD §13.1) |
| 1101–1110 | `PASSIVE_TEXT_EN` | sabit |  |
| 1114–1125 | `BOSS_ABILITY_EN` | sabit |  |
| 1130–1131 | `REGION_THEME_EN` | sabit |  |
| 1135–1135 | `ROLE_NAME_EN` | sabit |  |
| 1139–1141 | `CLASS_HIT_TYPE_EN` | sabit |  |
| 1145–1146 | `ELEMENT_NAME_EN` | sabit |  |
| 1147–1148 | `RARITY_NAME_EN` | sabit |  |
| 1151–1443 | `UI_STRINGS` | sabit | Oyuncuya gorunen arayuz metinleri. {ad} = calisma zamaninda doldurulan deger (Godot: tr(key).format({...})). |
| 1446–1465 | `STORY_STRINGS` | sabit | Hikaye metinleri (GDD §11). Ara sahne panelleri bu satirlari altyazi olarak kullanir. |
| 1469–1501 | `ACHIEVEMENTS` | sabit | Steam basarimlari (31). condition: GameData/AchievementSystem'in okudugu kosul (kayit alanlari §14.3). |
| 1504–1518 | `GLOSSARY` | sabit | Tasarim terimi (GDD, Turkce) -> oyundaki Ingilizce terim. Oyun metinleri bu terimleri kullanir. |
| 1521–1576 | `game_strings()` | def | Oyuncuya gorunen TUM metinler, Godot anahtar sirasiyla: [(anahtar, Ingilizce metin, kategori)]. |

### tools/crosscheck.py (340 satır)

_crosscheck.py — GDD (md/docx) ↔ Balance Excel ↔ godot_data JSON çapraz denetimi + "oyun yalnızca İngilizce" kuralı._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 33–34 | `ok(cond, label, detail)` | def |  |
| 37–42 | `close(a, b, rel)` | def |  |
| 45–46 | `J(name)` | def |  |
| 49–93 | **§ 1) JSON ↔ content.py** | bolum |  |
| 78–84 | `_asc(a, f, F)` | def |  |
| 94–193 | **§ 2) Excel ↔ JSON (önbellek değerleri; Excel açılışta aynı formülleri yeniden hesaplar)** | bolum |  |
| 194–227 | **§ 3) GDD ↔ JSON** | bolum |  |
| 228–243 | **§ 4) GDD docx ↔ md** | bolum |  |
| 244–323 | **§ 5) Dil: OYUN TAMAMEN İNGİLİZCE (GDD §0.2, §14.6, §15.6 test 11, §21)** | bolum |  |
| 251–252 | `bad_chars(t)` | def |  |
| 324–340 | **§ 6) Proje haritasi: docs/CODE_MAP.md guncel ve docs/TECHNICAL.md referanslari cozuluyor** | bolum |  |

### tools/export_json.py (538 satır)

_export_json.py — content.py → godot_data/*.json (+ test_vectors.json, achievements.json, i18n/strings.csv)_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 38–40 | `check(cond, msg)` | def |  |
| 43–159 | **§ 1) Butunluk kontrolleri** | bolum |  |
| 50–56 | `stat_ok(stat)` | def |  |
| 134–143 | `s(key, en)` | def |  |
| 160–231 | **§ 2) Dosyalar** | bolum |  |
| 167–172 | `dump(name, obj)` | def |  |
| 232–469 | **§ 3) Test vektorleri (Formulas.gd, GDD §15.2 / §15.6-A) — simulatorun KENDI fonksiyonlarindan** | bolum |  |
| 238–241 | `tv(fn, args, expect)` | def |  |
| 244–250 | `with_asc(asc, f, *a)` | def |  |
| 300–306 | `class _St` | class | sim.Stats yerine gecen tek statli sahte nesne (yalnizca .a()). |
| 302–303 | `_St.__init__(**kw)` | def |  |
| 305–306 | `_St.a(k)` | def |  |
| 373–386 | `COMBAT_SCENARIOS` | sabit | Savas senaryolari (GDD §15.6-B test 7): sabit ordu, F30/F60/F100'de 20 normal dalga (w = k mod 10), her dalga tam canla. |
| 418–434 | `POWER_SCENARIOS` | sabit | Act 2 guc senaryolari (GDD §4.5, §7.3): Fusion formlari, Star Resonance, Fusion Overdrive, Passive Mastery, bolge |
| 470–479 | **§ 4) i18n/strings.csv (keys,en) — OYUN YALNIZCA INGILIZCE (GDD §0.2, §14.6)** | bolum |  |
| 480–512 | **§ 5) README** | bolum |  |
| 513–538 | **§ 6) game/ kopyasi (Godot projesi = res://; TECHNICAL §6). game/ yoksa atlanir.** | bolum |  |
| 519–535 | `sync_to_game()` | def | godot_data ciktisini game/data, game/i18n ve game/tests altina kopyalar. |

### tools/md2docx.js (219 satır)

_tools/md2docx.js — gdd_blocks.json → "GDD & Balance/Majimon_GDD_v2.0.docx"_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 21–30 | `runsOf(runs, opt = {})` | fn |  |
| 32–34 | `textLen(cell)` | fn |  |
| 36–51 | `colWidths(rows)` | fn |  |
| 56–80 | `makeTable(rows)` | fn |  |
| 169–172 | `hstyle(size, color, before, after)` | fn |  |

### tools/playtest.py (112 satır)

_Oyuncu tipi testi ("tester" raporu): ayni oyunu farkli Node alim aliskanliklariyla oynatir ve nerede tikandigini olcer._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 22–64 | `play(args)` | def | Bir (politika, tohum) oyununu oynatir ve olcumleri dondurur. |
| 67–70 | `avg(rows, key)` | def | Ulasilan tohumlarin ortalamasi ve kac tohumun ulastigi. |
| 73–77 | `fmt(v, n, total, unit)` | def |  |

### tools/sim.py (1467 satır)

_MAJIMON denge simulatoru (referans uygulama)._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 22–233 | **§ 1) TEMEL FORMULLER (Godot: Formulas.gd)** | bolum |  |
| 28–34 | `enemy_floor(F)` | def | Dusman statlarinin hesaplandigi kat. Eternal Ascension egriyi 4L kat geri ceker, ama endless_enemy_floor_min'in |
| 36–38 | `hp_base(F)` | def | Normal dusman taban HP'si: hp_base * hp_growth^(enemy_floor-1). |
| 40–46 | `dmg_base(F)` | def | Normal dusman taban hasari (dusman katina gore); F200 ustunde endless_dmg_growth ile devam eder. |
| 48–50 | `moncoin_base(F)` | def | Gercek kattaki carpansiz On Sira MonCoin dusumu (MonCoinBase(F)). |
| 52–55 | `nodecoin_base(F, overflow)` | def | Kat basina carpansiz NodeCoin; overflow=True ise Node Overflow egimi kullanilir. |
| 57–61 | `round_coin(x)` | def | Fiyat yuvarlama (tam sayi kurali): coin_round_below altinda en yakin tam sayi (yarim yukari, en az 1); ustunde degismez. |
| 63–65 | `round_stat(x)` | def | Can / Stamina gibi havuzlar tam sayidir: en yakin tam sayi (yarim yukari, en az 1). |
| 67–74 | `roll_int(x, roll)` | def | Agirlikli yuvarlama (tam sayi vurus/coin): x'in tam kismi, kesir kismi olasiligiyla +1 (roll: [0,1) rastgele sayi). |
| 77–79 | `region_number(F)` | def | Dongusel olmayan bolge numarasi: 1..20 (F200 ustu 20'de kalir). Stamina tuketimi ve element avantaji bunu kullanir. |
| 81–86 | `stamina_drain(F)` | def | Saniyelik taban Stamina tuketimi: 1. bolge stamina_drain_base; r. bolge round(stamina_drain_r2 x growth^(r-2)). |
| 88–90 | `max_stamina(stamina_add, stamina_mult, steps)` | def | Max Stamina = round((stamina_base + duz ek) x yuzde carpani x stamina_step_mult^basamak). |
| 92–96 | `stamina_steps(record_boss)` | def | Max Stamina basamagi: Rekor Boss stamina_step_from_boss'tan itibaren her Region Boss icin 1 (en cok stamina_step_max). |
| 99–101 | `stamina_drain_mult(pct_mult)` | def | Stamina tuketim carpani (Node'lar): en az stamina_drain_min_mult. |
| 103–105 | `region_advantage(F)` | def | Bolge element avantaji: region_advantage_bonus + region_advantage_step x ((bolge-1) // region_advantage_tier). |
| 107–109 | `enemy_hp(F, role_mult)` | def | Bir dusmanin tam sayi cani: round(HP(F) x rol carpani), en az 1. |
| 111–113 | `hero_max_hp(hp_add, vitality_level, hp_mult)` | def | Hero Max HP = round((hero_base_hp + duz ek) x V(L) x yuzde carpani). |
| 115–117 | `fusion_fee(F)` | def | Fusion ucreti: o katin carpansiz taban On Sira dusumunun fusion_fee_front_drops kati (Rebirth/Coin Gain yok). |
| 119–121 | `remembered_path_floor(rebirths)` | def | Remembered Path: Rebirth sonrasi (yeni R) kesilmis sayilan en yuksek Boss kati = az once kesilen kapi - 50. |
| 123–128 | `endless_rc_gain(F, rewarded)` | def | Endless RC (GDD §8.1): F200 ustu her yeni 10'luk Boss esiginin ilk kesimi endless_rc_per_threshold RC verir. |
| 130–133 | `asc_charge(F, record_at_start)` | def | Eternal Ascension yuku (GDD §8.2): run basindaki Endless rekorunun en fazla endless_asc_band kat altindaki |
| 135–137 | `endless_cap_bonus(F)` | def | Endless'ta Realm Upgrade tavaninin esnemesi: + endless_upgrade_cap_per_floor x (F - 200). |
| 139–141 | `is_boss_floor(F)` | def | Her 10. kat ve F999 Boss katidir. |
| 143–145 | `is_milestone_floor(F)` | def | Her 50. kat ve F999 Milestone Boss katidir. |
| 147–150 | `region_index(F)` | def | 1..20; Endless (F201+) bolgeleri 1'den itibaren dongusel tekrar eder. |
| 152–155 | `boss_hp(F)` | def | Boss HP'si = taban HP x boss_hp_mult (Milestone ise ek carpan). |
| 157–159 | `boss_coin_mult(F)` | def | Boss coin carpani (Milestone ise ek carpan). |
| 161–163 | `upg_dmg_mult(L)` | def | Upgrade hasar egrisi M(L) (Mouse Attack / Majimon Damage). |
| 165–167 | `upg_hp_mult(L)` | def | Hero Vitality egrisi V(L). |
| 169–171 | `upg_passive_mult(L)` | def | Pasif Upgrade egrisi P(L) = 1 + linear*L. |
| 173–177 | `upgrade_cost(line, L, cap)` | def | Realm Upgrade satirinin (L+1). seviyesinin fiyati (L = mevcut seviye; round_coin ile tam sayi). |
| 179–181 | `unit_cost(k)` | def | Bir sinifin k. biriminin carpansiz MonCoin fiyati (yuvarlanmamis egri). |
| 183–185 | `unit_price(k, cost_mult)` | def | Odenen birim fiyati: round_coin(UnitCost(k) x Recruiter carpani). |
| 187–191 | `node_level_cost(node, L)` | def | L = satin alinacak seviye (1..max). Fiyat her seviye icin AYRI yuvarlanir (inceleme maddesi). |
| 193–205 | `floor_coin_units(density, F, waves)` | def | Bir kattaki ilk `waves` dalganin (varsayilan 10) toplam coin carpani (Front = 1.0). Temel yuva sayisi + Wave Density. |
| 207–213 | `blitz_cruise_len(blitz_level, swift_return)` | def | Blitz'in Rekor Boss'un kac kat altinda bittigi (Cruise uzunlugu); Blitz Path seviyesi 0..5 tabloya bakar. |
| 216–218 | `blitz_last_floor(record_boss, blitz_level, swift_return)` | def | Blitz bolgesinin son kati (0 = Blitz yok). Blitz F1..bu kat arasindadir. |
| 221–224 | `trail_waves(trail_thin)` | def | Trail Memory ile gecilmis bir katin dalga sayisi: round_half_up(10 x (1 - azaltma)), azaltma tavanli. |
| 227–231 | `trail_coin_scale(density, F, waves)` | def | Seyreltilmis katta oldurme basina coin carpani: katin toplam coin'i 10 dalgadaki ile ayni kalir. |
| 234–443 | **§ 2) PROFIL ve RUN DURUMU** | bolum |  |
| 237–283 | `class Profile` | class |  |
| 238–265 | `Profile.__init__()` | def |  |
| 267–269 | `Profile.record_boss()` | def | Rekor Boss: bu dongude kesilen en yuksek Boss kati (0 = yok). Boss Pass ve Blitz buna gore calisir. |
| 271–273 | `Profile.lv(nid)` | def | Node seviyesi (alinmamissa 0). |
| 275–279 | `Profile.max_floor()` | def | Bu dongude cikilabilecek en yuksek kat (Rebirth kapisi / F200 / F999). |
| 281–283 | `Profile.gate_floor()` | def | Bir sonraki Rebirth icin kesilmesi gereken Boss katı: 90 + 10*(n+1). |
| 286–322 | `class RunState` | class |  |
| 287–322 | `RunState.__init__(start_floor)` | def |  |
| 330–333 | `PCT_STATS_PREFIX` | sabit |  |
| 336–338 | `is_pct(stat)` | def | Stat carpimsal (pct) mi? Ayni kaynak toplanir, farkli kaynaklar carpilir. |
| 341–372 | `class Stats` | class |  |
| 342–344 | `Stats.__init__()` | def |  |
| 346–358 | `Stats.put(source, stat, value)` | def | Bir kaynaktan stat ekler; 'stat:a+b' iki ayri sinif statina bolunur. |
| 360–368 | `Stats.mult(stat)` | def | pct statin carpani: kaynak basina (1+toplam) degerlerinin carpimi. |
| 370–372 | `Stats.a(stat, default)` | def | Toplamsal statin degeri (add/count/flag). |
| 375–385 | `present_classes(run)` | def | Sahnede herhangi bir formu bulunan siniflar (kart havuzu filtresi icin). |
| 388–392 | `class_unlocked(profile, cid)` | def | Sinif acik mi (NajiMon: Awakening, digerleri: unlock_<sinif> Node'u). |
| 395–399 | `evolve_unlocked(profile, cid)` | def | Sinifin Evolve Node'u alinmis mi. |
| 402–404 | `passive_active(profile, e)` | def | Elementin pasif Node'u alinmis mi. |
| 407–441 | `build_stats(profile, run)` | def | Profil (Node, Rebirth, Eternal Power) + run (kart, pasif) kaynaklarindan Stats kurar. |
| 444–593 | **§ 4) SAVAS GUCU (Godot: ArmyPower.gd) — sim icin yaklasik ST/AoE ayrimi** | bolum |  |
| 448–451 | `crit_factor(chance, cdmg)` | def | Kritik beklenti carpani: 1 + sans x (kritik hasar - 1), sans tavanli. |
| 454–591 | `compute_power(profile, run, st, F, vs_boss)` | def | Doner: dict(mouse_st, mouse_aoe[list], maj_st, maj_aoe[list], mark, shred, execute, cc, hp, regen, dr) |
| 594–740 | **§ 5) DALGA ve BOSS SAVASI (zaman adimli, dt=0.1 sn)** | bolum |  |
| 600–602 | `army_total_dps(pw)` | def | Ordunun tum hedeflere toplam saniyelik hasari (tek hedef + AoE yuvalari). |
| 605–608 | `blitz_overrun(enemies, pw)` | def | Ezici guc: toplam DPS, Blitz katinin toplam canini blitz_overrun_s icinde eritiyor mu (kat aninda duser). |
| 611–627 | `make_wave(F, w, density, enemy_speed_mult, execute)` | def | Bir dalganin dusman listesini dalga deseninden uretir (rol acilis katlari uygulanir). |
| 630–738 | `fight(enemies, pw, run, profile, st, F, is_boss, rage, boss_regen, time_cap, harmless, kit)` | def | Doner: ('win'\|'dead'\|'stall', sure, oldurulenler listesi). harmless=True: Blitz, dusmanlar hasar vermez. |
| 741–857 | **§ 6) RUN-ICI SATIN ALMA POLITIKASI (Auto-Upgrade ile ayni mantik: en ucuz once)** | bolum |  |
| 746–749 | `upgrade_cap(st, profile)` | def | Upgrade seviye tavani (taban + Node + Rebirth basina). |
| 751–753 | `evolve_req(profile, st)` | def | Evolve icin gereken birim sayisi (alt sinirli). |
| 756–820 | `spend(profile, run, st, F)` | def | Otomatik harcama algoritmasi (GDD §5.4): Upgrade, birim, Evolve sirasiyla MonCoin harcar. |
| 823–855 | `fuse_all(profile, run, F)` | def | Uygun tum Fusion tariflerini ucretiyle yapar (ucret = 20 x MonCoinBase(F)). |
| 858–961 | **§ 7) KART TEKLIFI (Godot: CardOffer.gd)** | bolum |  |
| 862–871 | `rarity_weights(profile, st)` | def | Card Luck seviyeleri ve Mythic Awakening ile nadirlik agirliklari. |
| 874–893 | `card_eligible(card, profile, run)` | def | Kart teklif havuzuna girebilir mi (yigin tavani ve gereksinim). |
| 896–918 | `make_offer(profile, run, st, n_choices, rng)` | def | Agirlikli, kopyasiz kart teklifi uretir. |
| 924–934 | `pick_card(offer)` | def | Sim oyuncusunun kart secim politikasi (nadirlik + guc etkisi puani). |
| 937–943 | `pick_card_auto(offer)` | def | Auto-Pick Cards kurali (oyundaki CardOffer.auto_pick ile ayni): en yuksek nadirlik, esitlikte en soldaki. |
| 946–959 | `grant_card_pick(profile, run, st, rng, choose, auto)` | def | Kart teklifi uretip birini secer ve run'a ekler (auto=True: Auto-Pick Cards kurali). |
| 962–1260 | **§ 8) BIR RUN (Godot: RunManager.gd)** | bolum |  |
| 974–977 | `boss_mutatecoin(profile)` | def | Region Boss ilk kesiminde dusen MutateCoin: temel / Mutate Abundance I / Mutate Abundance II. |
| 980–981 | `rebirth_mc_mult(profile)` | def |  |
| 983–984 | `rebirth_nc_mult(profile)` | def |  |
| 987–1003 | `boss_fight(profile, run, st, F, espeed)` | def | F katinin Region Boss savasi (kit, yenilenme, ofke dahil). Doner: (sonuc, sure, oldurulenler, guc). |
| 1006–1222 | `do_run(profile, rng, start_floor, verbose)` | def | Tek bir run'i bastan sona oynatir (Momentum Climb: Blitz / Cruise / yeni katlar, Boss, olum / Stamina bitimi / kapi). |
| 1225–1258 | `finish_run(profile, run, verbose, rebirth)` | def | Run sonu: NC/Ascension/rekor guncellemesi ve istatistikler. |
| 1261–1419 | **§ 9) NODE / MC / RC SATIN ALMA POLITIKASI** | bolum |  |
| 1265–1267 | `MC_PRIORITY` | sabit |  |
| 1268–1271 | `RC_PRIORITY` | sabit |  |
| 1274–1282 | `node_available(profile, n)` | def | Node satin alinabilir mi (maks seviye, muhur, ust Node). |
| 1298–1305 | `nc_candidates(profile)` | def | Alinabilir NodeCoin seviyeleri: (fiyat, node) listesi. |
| 1308–1337 | `pick_node(profile, cands)` | def | Politikaya gore siradaki NodeCoin seviyesini secer; (fiyat, node) ya da None (alim yok). |
| 1340–1357 | `buy_mc_nodes(profile)` | def | MutateCoin Node'lari: oncelik sirasiyla, ust Node'u alinmis olanlar. Alinan sayiyi dondurur. |
| 1360–1392 | `buy_nodes(profile)` | def | Sim oyuncusunun Node alim politikasi; politika profile.policy (NODE_POLICIES). |
| 1395–1417 | `do_rebirth(profile)` | def | Rebirth: sayac, RC, sifirlamalar ve korunan degerler. |
| 1420–1467 | **§ 10) TAM OYUN SIMULASYONU** | bolum |  |
| 1424–1440 | `simulate(seed, max_hours, stop_after_crown, verbose, policy, max_runs)` | def | Tek tohumla tam oyun simulasyonu (Crown'a, sure sinirina ya da run sinirina kadar); policy: NODE_POLICIES. |
| 1443–1455 | `summarize(prof)` | def | Simulasyon profilinden ozet metrikleri (saatler, Boss basina run, oranlar) cikarir. |

### tools/sim_report.py (130 satır)

_Dondurulmus dengenin simulasyon raporu -> tools/sim_results.json_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 21–29 | `one(seed)` | def |  |
| 32–56 | `endless_probe(seed)` | def | F200 sonrasi: Crown alindiktan sonra ENDLESS_EXTRA_H saat daha oyna; ulasilan kat ve RC. |
| 63–79 | `playtest_rows(pool)` | def | Oyuncu tipi testi (playtest.py): her Node alim aliskanligi icin ozet satir. |
| 82–99 | `climb_stats(seeds)` | def | Momentum Climb: Rekor Boss bandina gore yeniden tirmanis (Rekor Boss'un ustune cikis) suresi ve Blitz payi. |

## 4. game/ (Godot projesi)

### game/autoload/event_bus.gd (62 satır)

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
| 28–29 | `stamina_changed(stamina: float, max_stamina: float)` | signal | Stamina changed (run clock, GDD 2.6). |
| 30–31 | `nodes_changed()` | signal | A Normal Node level was bought or refunded. |
| 32–33 | `mouse_struck(pos: Vector2, radius: float)` | signal | A mouse strike landed (world position, radius) for the strike ring effect. |
| 34–35 | `damage_dealt(pos: Vector2, amount: float, crit: bool)` | signal | Damage was dealt to an enemy (world position) for floating numbers. |
| 36–37 | `blitz_ended(floor_num: int)` | signal | The Blitz guard fired on a floor: leftovers come as normal waves. |
| 38–39 | `majimon_attacked(cid: String, evolved: bool, target: Vector2, skill: bool, bolts: int)` | signal | A Majimon form attacked one target (skill = true for its skill; bolts = volley bolts flying to it); the world view draws the shot. |
| 40–41 | `boss_ability(id: String)` | signal | The Region Boss used a kit ability (boss_abilities.json id): HUD toast and world effects. |
| 42–43 | `projectile_destroyed(pos: Vector2)` | signal | A Mouse strike shot down a boss projectile (world position). |
| 44–45 | `boss_phase()` | signal | A Milestone Boss entered Phase 2 (GDD 3.4). |
| 46–48 | `card_effect(kind: StringName, pos: Vector2, radius: float)` | signal | A card mechanic fired (kind: chain, kinetic, echo, nova, astral, poison_wave, freeze, frenzy, vampiric) at a world |
| 49–50 | `card_picked(card_id: String, auto: bool)` | signal | A card was added to the run (auto = Auto-Pick). |
| 51–52 | `army_changed()` | signal | Units were bought or a class evolved; stats and the army rebuild. |
| 53–54 | `class_evolved(cid: String, stars: int)` | signal | A class evolved (stars gained this time). |
| 55–56 | `fusion_made(fid: String, stars: int, discovered: bool)` | signal | A Fusion was made (GDD 4.5): recipe id, its stars now, first time in the collection. |
| 57–58 | `rb_bought(id: String)` | signal | A Rebirth node was bought (or an Eternal Power level). |
| 59–60 | `achievement_unlocked(id: String)` | signal | An achievement was unlocked (GDD 14.6); SteamBridge reports it, the toast shows it. |
| 61–62 | `profile_loaded()` | signal | A profile slot was loaded (or started fresh). |

### game/autoload/game_data.gd (126 satır)

_extends Node — Read-only game data loaded once from res://data/*.json (generated by tools/export_json.py)._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `SCHEMA_VERSION` | const | Schema version this build expects in params.json. |
| 6–7 | `DATA_DIR` | const | Folder that holds the generated JSON files. |
| 8–17 | `INT_PARAMS` | const | params.json keys that are written as integers. |
| 45–47 | `_init()` | func | Loads data as early as possible so other autoloads can use it. |
| 50–106 | `load_all()` | func | Loads every data file and builds the lookup indexes; safe to call twice. |
| 109–111 | `stat_kind(stat: String)` | func | Returns the base stat kind ("pct", "add", "count", "flag") of a stat key such as "class_dmg_pct:fire". |
| 114–116 | `region_for_floor(floor_num: int)` | func | Returns the region record (1..20) for a floor. |
| 119–126 | `_read(file_name: String)` | func | Reads and parses one JSON file from DATA_DIR. |

### game/autoload/profile.gd (555 satır)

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
| 514–521 | `take_relic()` | func | F200 boss (GDD 7.4): the Aurelia Sovereign Relic drops and opens the Crown of Eternity (Endless follows). |
| 524–547 | `fill_template(i: int)` | func | Auto-Node Architect (GDD 7.3): buys the selected template's missing levels cheapest first while the balance lasts |
| 550–555 | `_auto_toggle_on(stat: String)` | func | An automation switch starts on when its node is first bought (GDD 18.2). |

### game/autoload/rng.gd (25 satır)

_extends Node — The only sources of randomness: combat, card offers and Twin Evolution._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 9–13 | `seed_run(run_seed: int)` | func | Seeds all three generators from one run seed. |
| 16–18 | `get_states()` | func | Returns the generator states for saving. |
| 21–25 | `set_states(s: Dictionary)` | func | Restores generator states from a save. |

### game/autoload/run_manager.gd (816 satır)

_extends Node — Run state machine and fixed-step combat loop (GDD 2.3, 15.4, 15.5)._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `State` | enum | Run states; transitions only through _enter(). Boss Pass is instant (no state of its own). |
| 6–7 | `Zone` | enum | Momentum Climb zone of the current floor (GDD 2.4). |
| 9–10 | `DT` | const | Fixed simulation step (60 Hz physics). |
| 42–49 | `_physics_process(_delta: float)` | func | Runs combat steps at the fixed rate, speed times per frame. |
| 52–66 | `start_run()` | func | Starts a new run from floor 1 with 0 MonCoin (Revive, GDD 2.4). |
| 69–80 | `_reset_run_side()` | func | Clears the per-run helpers of RunManager (combat, army, card timers). |
| 83–103 | `resume(saved: Dictionary)` | func | Continues a saved run from the start of its floor (GDD 14.3): the floor snapshot, then the live card state and |
| 106–114 | `save_dict()` | func | The run part of the save: floor snapshot plus live card state; null between runs. |
| 117–122 | `suspend()` | func | Leaves the Realm for the main menu mid-run: the run stops here (the save resumes it from the floor start). |
| 125–128 | `retreat()` | func | Ends the run safely (Retreat button). |
| 131–133 | `refresh_hero_max_hp()` | func | Recomputes hero max HP after a Vitality change (a whole number, GDD 3.9). |
| 136–139 | `refresh_max_stamina()` | func | Recomputes Max Stamina from Endurance Nodes and the Record Boss steps of this cycle (GDD 2.6). |
| 142–151 | `stamina_draining()` | func | Stamina is draining now: waves, wave gaps and floor transitions cost Stamina; Blitz floors and Boss fights do not. |
| 154–156 | `stamina_drain_per_s()` | func | Stamina spent per second on the current floor (region rate x Node multiplier); also shown on the HUD. |
| 159–168 | `_stamina_tick(dt: float)` | func | Spends Stamina for this step; at 0 the run ends as "exhausted". Returns true when it ended. |
| 171–174 | `_refill_stamina()` | func | A Boss kill or Boss Pass refills Stamina (boss_kill_stamina_pct of the maximum). |
| 177–231 | `combat_step(dt: float)` | func | One fixed combat step in the GDD 15.4 order. |
| 234–247 | `_boss_kit_tick(dt: float)` | func | Boss kit step (GDD 3.4): ability hits in normal-hit multiples go through armor and rage like normal hits; |
| 250–282 | `_mouse_tick(dt: float)` | func | Mouse strike: manual click (cooldown) or Auto-Strike under the cursor. |
| 285–296 | `_sim_mouse_target(act: Array[Dictionary])` | func | Mouse target of the simulated player (sim.fight): the nearest Back Row enemy while a front row stands (Majimon |
| 299–317 | `_chain_strike(at: Vector2, struck: Array[Dictionary])` | func | Chain Strike: every chain_strike_every-th strike also hits the nearest enemies outside the strike circle. |
| 320–331 | `_card_tick(dt: float)` | func | Card timers each step: Soul Siphon frenzy and Circle of Rebirth overheal set the all-damage multiplier. |
| 334–344 | `_heal(amount: float)` | func | Heals the hero in whole points (the fraction waits in heal_acc); the part above max HP feeds Circle of Rebirth. |
| 347–354 | `_on_executes(n: int)` | func | Executes this step: Circle of Rebirth heal, Soul Siphon frenzy. |
| 357–373 | `_card_mods()` | func | Combat modifiers of the run's cards (CombatSim.mods); "all" is set every step by _card_tick. |
| 376–382 | `_mouse_damage(vs_boss: bool)` | func | Mouse hit damage before crit and resistance (GDD 3.7). |
| 385–406 | `_collect_dead()` | func | Removes dead enemies and pays coins (NodeCoin goes to the profile at once). |
| 409–429 | `_pay(units: float)` | func | Pays front-equivalent coin units of the current floor; returns the MonCoin paid. |
| 432–435 | `regen_per_s()` | func | Hero HP regenerated per second (capped share of max HP); also shown on the HUD. |
| 438–452 | `_hero_tick(dt: float, incoming: float)` | func | Regen then damage; Second Wind once per run; death ends the run. |
| 455–464 | `rage_mult()` | func | Wave or boss rage multiplier for the current segment (GDD 3.4). |
| 467–469 | `damage_reduction()` | func | Hero damage reduction from armor (capped); also shown on the HUD. |
| 472–474 | `_endless()` | func | The current floor is an Endless floor (above F200): the caps stretch (GDD 8.1). |
| 477–485 | `_wave_gap()` | func | Seconds between waves (Continuous Wave node shortens it). |
| 488–496 | `_transition_time()` | func | Floor transition time by zone (Blitz / Cruise / normal). |
| 499–526 | `_begin_floor()` | func | Sets up a new floor and picks its Momentum Climb zone (GDD 2.4). |
| 529–540 | `_start_blitz()` | func | Blitz: the floor's waves come together, fast and harmless; overrun if the army melts it at once. |
| 543–546 | `army_dps()` | func | Expected total damage per second of Mouse and army (sim.army_total_dps), used for Blitz overrun. |
| 549–563 | `_blitz_guard()` | func | Blitz guard fired: group the leftovers by wave and fight them as normal waves. |
| 566–581 | `_next_rest_group()` | func | Sends the next leftover Blitz group as a normal, harmful wave. |
| 584–590 | `_start_wave(w: int)` | func | Spawns wave w of the current floor. |
| 593–608 | `_on_segment_cleared()` | func | Called when every enemy of the current segment is dead. |
| 611–617 | `dev_boss(F: int)` | func | Developer: jump straight to the boss of floor F (manual tests and screenshots). |
| 620–632 | `_boss_pass()` | func | Boss Pass: a boss already killed this cycle steps aside; coins, full heal, full Stamina and the Endless Ascension charge, no |
| 635–675 | `_on_boss_killed()` | func | Boss reward order (GDD 15.5): coins (already paid) -> MC on first kill (Mutate Abundance tier) -> Endless RC and |
| 678–691 | `_floor_done()` | func | Floor finished: card right every card_every_floors floors, then the floor transition. |
| 694–715 | `_end(reason: StringName)` | func | Ends the run and updates the profile. The very first run always leaves at least the Root price (GDD 6.2). |
| 718–720 | `auto_pick_on()` | func | Auto-Pick Cards is bought and its Auto strip switch is on. |
| 723–734 | `card_offer()` | func | The offer of the oldest waiting card right, made on first look and kept until a pick (Later keeps it; GDD 9.1). |
| 737–762 | `pick_card(id: String, auto := false)` | func | Adds one stack of a card from the current offer. Double Card (GDD 9.4) may keep the rest of the offer for one more |
| 765–772 | `reroll_cards()` | func | Card Reroll Node: a fresh offer for the same right (not during a Double Card pick). |
| 775–783 | `auto_pick_cards()` | func | Auto-Pick Cards: picks every waiting right by the highest-rarity rule (Double Card included). |
| 786–790 | `_enter(s: State)` | func | The only place that changes state. |
| 793–805 | `_refresh_stats()` | func | Rebuilds stats when sources changed (once per step at most). |
| 808–811 | `_ready()` | func | Marks stats dirty when the Node tree or the army changes. |
| 814–816 | `mark_dirty()` | func | Stats, passives and army shooters rebuild before the next combat step. |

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

### game/scenes/main.gd (352 satır)

_extends Control — Root scene: switches between Main Menu, Realm, Summary, cutscenes, Node Tree and Rebirth; Settings opens over any_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 11–153 | `_ready()` | func | Sets locale and theme, loads the last profile slot (developer flags use a throwaway profile) and opens the menu. |
| 156–159 | `_dev_endurance(n: int)` | func | Developer profiles: the first n Endurance Nodes at full level, so the Stamina matches the profile's Record Boss. |
| 162–167 | `_dev_args(args: PackedStringArray)` | func | True when the command line asks for a developer run (it must not touch the player's save). |
| 170–175 | `show_menu()` | func | Opens the main menu (Continue when a saved run waits). |
| 178–193 | `revive()` | func | Revive: starts a run from F1 and opens the Realm; a saved run continues from the start of its floor instead. |
| 196–201 | `_select_profile(slot: int)` | func | Switches the active profile slot: the current one is saved, the chosen one loaded. |
| 204–217 | `open_settings()` | func | Opens Settings over the current screen; in a run the game pauses first (the Pause overlay waits under it). |
| 220–225 | `close_settings()` | func | Closes the Settings layer. |
| 228–234 | `quit_to_menu()` | func | Pause → Quit: saves, stops the run and opens the menu, where Continue resumes from the start of the floor. |
| 237–250 | `_unhandled_key_input(event: InputEvent)` | func | Esc always opens Settings (and closes it again); it cannot be rebound. F12 opens the developer menu (debug builds). |
| 253–262 | `toggle_dev_menu()` | func | Developer menu (F12, debug builds only; GDD 12.5): opens or closes it; a test profile rebuilds the main menu. |
| 265–281 | `_on_run_ended(reason: StringName, _floor_num: int)` | func | After a run ends: the gate boss opens the Rebirth screen (the first time after the Act 1 ending); the F200 boss |
| 284–292 | `_play_cutscene(keys: Array, title_key: String, label_key: String, after: Callable)` | func | Plays a panel cutscene (empty keys = the Prologue's own), then `after` (Node Tree when not valid). |
| 295–297 | `show_ascension()` | func | Opens the Eternal Ascension screen (Endless; from the Node Tree or after the F999 Final Boss). |
| 300–302 | `show_rebirth()` | func | Opens the Rebirth screen (offer after the gate boss, or the Rebirth Tree from the Node Tree). |
| 305–312 | `_on_screen_finished()` | func | A screen's "finished": a cutscene goes where it was told, every other screen to the Node Tree. |
| 315–317 | `show_nodes()` | func | Opens the Node Tree. |
| 320–342 | `_set_screen(c: Control)` | func | Replaces the current screen. |
| 345–352 | `_shot_later(arg: String)` | func | Developer screenshot: waits (optional "path:seconds"), saves the viewport as PNG and quits. |

### game/scenes/main.tscn (10 satır)

_kök: Main (Control) · 1 node · script: res://scenes/main.gd_

### game/scenes/realm/realm.gd (103 satır)

_extends Control — Realm screen: the world fills the field (left 900 px) under a floating HUD; right purchase panel (380 px)._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `settings_requested` | signal | Settings was asked for from the Pause overlay. |
| 6–7 | `quit_requested` | signal | Quit to the main menu was asked for from the Pause overlay. |
| 16–52 | `_ready()` | func | Builds the screen tree in code. |
| 55–69 | `open_cards()` | func | Opens the Card Pick layer over the whole screen when a right waits (Select Card, K key). |
| 72–87 | `_process(_delta: float)` | func | The Pause overlay follows RunManager.paused (Pause key, HUD button, Esc); it closes when the run ends. |
| 90–103 | `_unhandled_key_input(event: InputEvent)` | func | Keyboard shortcuts (GDD 12.3, rebindable in Settings): Pause, Continuous Wave, Select Card; F5 cycles game speed |

### game/scenes/realm/world_view.gd (368 satır)

_extends Node2D — Draws the world (fills the Realm field): region layers, sprites (or placeholder shapes) and effects; forwards mouse_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–6 | `TILE` | const | Checker tile size of the placeholder ground in world px. |
| 7–8 | `NUMBER_LIFE` | const | Floating number lifetime in seconds. |
| 9–10 | `RING_LIFE` | const | Strike ring lifetime in seconds. |
| 11–12 | `SHOT_LIFE` | const | Majimon shot travel time in seconds. |
| 13–14 | `FORMATION_X` | const | Army formation slots left of the hero (world px, front column first; GDD 13.2: x 24-150). |
| 15–15 | `FORMATION_Y` | const |  |
| 16–17 | `HERO_SPRITE_OFFSET` | const | The hero sprite stands a little left of the combat point so melee enemies meet it instead of covering it. |
| 18–19 | `SCROLL_IDLE` | const | Scroll speed of the region layers in world px per second: while fighting and while walking to the next floor. |
| 20–20 | `SCROLL_WALK` | const |  |
| 30–31 | `BG_BASE` | const | Dark base mixed with the region colour for the ground. |
| 34–50 | `_ready()` | func | Subscribes to combat feedback signals. |
| 53–75 | `_process(delta: float)` | func | Updates cursor, effects and redraws every frame. |
| 78–83 | `_unhandled_input(event: InputEvent)` | func | A click inside the world queues one manual mouse strike. |
| 86–152 | `_draw()` | func | Draws hero, army, enemies, shots, rings and numbers (the region layers are drawn by _draw_back / _draw_front). |
| 155–183 | `_draw_boss_kit()` | func | Boss kit effects (GDD 3.4): Heavy Strike warning ring on the hero, Flame Breath cone, projectiles (shootable), |
| 186–226 | `_draw_army()` | func | One sprite per form on the field (xN counter or ★), at most visible_army_max, then a "+N" badge (GDD 13.2). |
| 229–234 | `_draw_tag(p: Vector2, tag: String, gold: bool)` | func | The xN / ★N counter under a form. |
| 237–257 | `_draw_bolt(sh: Dictionary, k: float, c: Color)` | func | Bolts in flight to one target; x3 volley = several bolts (Focus: all to one enemy, Spread: one per enemy), |
| 260–264 | `_slot_pos(i: int)` | func | Formation slot i: columns from the hero outward, rows centre / up / down. |
| 267–270 | `_ground_tex()` | func | Ground layer of the current region, or null (no run, or the art does not exist yet). |
| 273–279 | `_draw_strip(ci: CanvasItem, tex: Texture2D, y: float, view_w: float)` | func | One horizontally repeating strip of a region layer at world y, scrolled left by the walk distance. |
| 282–297 | `_draw_back()` | func | Back layers (GDD 13.1): the scenery strip along the top, then the ground tile repeated below it (the tile's first |
| 300–307 | `_draw_front()` | func | Front layer (GDD 13.1): the foreground strip along the bottom edge, over the sprites (its ground part is transparent). |
| 310–326 | `_draw_ground(col: Color)` | func | Checkered placeholder ground tinted by the region element (UI reference look), scrolling while walking. |
| 329–336 | `_on_damage(pos: Vector2, amount: float, crit: bool)` | func | Adds a floating damage number. |
| 339–354 | `_on_shot(cid: String, evolved: bool, target: Vector2, skill: bool, bolts: int)` | func | A Majimon form fired at one target: bolts from its formation slot (or a ring for skills). |
| 357–359 | `_on_strike(pos: Vector2, radius: float)` | func | Adds a strike ring. |
| 362–368 | `_on_card_effect(kind: StringName, pos: Vector2, radius: float)` | func | A card mechanic fired: a ring in the card's colour (radius 0 = the kind's default size). |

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

### game/scenes/ui/card_picker.gd (384 satır)

_extends Control — Card Pick layer (UI reference 07, GDD 9.1 / 12.1): opened from Select Card over the Realm; the game waits while open._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–6 | `closed` | signal | The layer closed (Later, or no right left). |
| 8–8 | `CARD_GAP` | const |  |
| 9–9 | `ART_H` | const |  |
| 10–12 | `PIC_H` | const | Card pictures (res://art/cards/<id>.png): frame, art and rarity word are in the picture; the name and the |
| 13–13 | `PIC_H_WIDE` | const |  |
| 14–14 | `PIC_BOXES` | const |  |
| 15–15 | `PIC_DESC_SIZES` | const |  |
| 16–16 | `PIC_FOOT_H` | const |  |
| 26–83 | `_ready()` | func | Builds the layer and shows the current offer. |
| 86–89 | `_centered(l: Label)` | func | Centers a label's text. |
| 92–109 | `_foot_button(text: String)` | func | Dark footer button (Reroll, Later). |
| 112–147 | `_show()` | func | Fills header, cards and footer from the current offer; closes when no right waits. |
| 150–239 | `_picture_card(id: String, idx: int, h: float)` | func | One card button made of its picture: the name and the description are written into the picture's boxes; the class |
| 242–246 | `_pic_box(id: String, part: String, pad: float)` | func | A text box of a card picture as fractions of it, shrunk by pad on each side (from layout.json, else PIC_BOXES). |
| 249–252 | `_place(l: Label, box: Rect2, w: float, h: float)` | func | Puts a label on a card picture of size w x h at a fractional box. |
| 255–322 | `_card(id: String, idx: int, w: float)` | func | One card button without a picture: rarity art with pill, name, description, stack text, key hint and stack bar. |
| 325–336 | `_req_classes(c: Dictionary)` | static func | Classes named by a card's requirement (class:x, classes:a+b). |
| 339–356 | `_draw_art(a: Control, c: Dictionary, rc: Color)` | func | Placeholder art (no card pictures yet): rarity-tinted panel with element orbs or a rarity gem. |
| 359–362 | `_pick(id: String)` | func | Picks a card; shows the next right (or the Double Card pick), closes when none is left. |
| 365–369 | `close()` | func | Later: closes the layer; waiting rights stay in Select Card. |
| 372–384 | `_unhandled_key_input(event: InputEvent)` | func | Keys 1-4 pick a card; the Select Card key or Esc closes (Later). |

### game/scenes/ui/cutscene.gd (179 satır)

_extends Control — Panel cutscene (Prologue "Realm Collapse", GDD 6.2/11, UI reference): cards revealed one by one; click/Space next, Skip._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `finished` | signal | The cutscene finished or was skipped. |
| 19–50 | `_ready()` | func | Builds the title, cards, progress dots and Skip. |
| 53–75 | `_make_card(i: int, pos: Vector2, sz: Vector2)` | func | One story card: placeholder picture, number badge and text. |
| 78–123 | `_draw_picture(c: Control, i: int)` | func | Placeholder story pictures drawn with simple shapes (art replaces them later). |
| 126–129 | `_actor(c: CanvasItem, kind: String, id: String, role: String, p: Vector2, h: float, col: Color)` | func | Draws a sprite of the given height, or its placeholder shape when the art is missing. |
| 132–137 | `_monster(role: String, region: int)` | func | File name of the first region's monster that plays a role ("" when the data has none). |
| 140–149 | `_draw_dots()` | func | Progress dots: done cards are long gold bars. |
| 152–156 | `_show()` | func | Reveals cards up to the current index; later ones stay dim. |
| 159–165 | `_advance()` | func | Next card, or finish after the last one. |
| 168–172 | `_gui_input(event: InputEvent)` | func | Click anywhere advances. |
| 175–179 | `_unhandled_key_input(event: InputEvent)` | func | Space advances. |

### game/scenes/ui/dev_menu.gd (77 satır)

_extends CanvasLayer — Developer menu (GDD 12.5, 14.6): F12 in debug builds only. Loads the late-game test profiles, adds currencies and_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 6–7 | `profile_changed` | signal | Main scene asks to rebuild the current screen after a profile change. |
| 12–38 | `_ready()` | func | Builds the panel. |
| 41–48 | `_add(text: String, cb: Callable)` | func | One menu button. |
| 51–58 | `_load(kind: String)` | func | Loads a test profile and rebuilds the screen. Saving stops until the game restarts, so the test profile never |
| 61–67 | `_add_moncoin()` | func | Adds MonCoin to the running run (1000 Front-row drops of the current floor). |
| 70–77 | `_next_boss()` | func | Fights the boss of the current ten-floor block now. |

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

### game/scenes/ui/hud.gd (527 satır)

_extends Control — Realm HUD floating over the field (UI reference): floor and wave cards, icon buttons, coin pills, notices, HP card._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `cards_requested` | signal | Select Card was pressed (the Realm opens the Card Pick layer). |
| 47–71 | `_ready()` | func | Builds the HUD widgets. |
| 74–82 | `_card(pos: Vector2, sz: Vector2)` | func | A floating card at a rect. |
| 85–108 | `_build_floor_card()` | func | Region swatch, region name, floor number and zone badge. |
| 111–128 | `_build_wave_card()` | func | Wave label, rage badge and progress segments. |
| 131–156 | `_build_buttons()` | func | Continuous Wave, Retreat and Pause buttons (top right). |
| 159–189 | `_build_coins()` | func | MonCoin, NodeCoin, MutateCoin and (Act 2) Rebirth Coin pills. |
| 192–214 | `_build_notice()` | func | Toast card for Boss Pass and Blitz guard notices. |
| 217–274 | `_build_select_card()` | func | Select Card tile with its waiting badge (top right of the field, under the buttons), the Auto-pick notice in the |
| 277–281 | `_on_card_earned(_pending: int)` | func | A right arrived: the badge bounces once; the first right of the profile shows the hint (GDD 9.1). |
| 284–291 | `_on_card_picked(id: String, auto: bool)` | func | Auto-Pick notice for 2 s in the Select Card corner, tinted with the card's rarity. |
| 294–348 | `_build_hp_card()` | func | Bottom card: Stamina row (run clock, GDD 2.6) and HP row (heart, HP text, regen, armor), each with its bar. |
| 351–401 | `_process(delta: float)` | func | Refreshes texts from the run each frame (UI only reads state). |
| 404–421 | `_update_stamina(run: RunState)` | func | Stamina row: whole numbers, the drain rate while it drains ("No Stamina cost" in Blitz and Boss fights), the bar, |
| 424–453 | `_ftue(run: RunState, st: int)` | func | FTUE hints that wait for a moment in play (GDD 12.4); each shows once per profile, one at a time. |
| 456–459 | `_blitz_to()` | func | Last Blitz floor of this run. |
| 462–478 | `_update_zone()` | func | Zone badge: BLITZ / CRUISE / New Ground, only once a Record Boss exists. |
| 481–499 | `_draw_segments()` | func | Wave (or Blitz floor) progress segments. |
| 502–509 | `_notify(text: String, warn := false)` | func | Shows a short notice toast; warn = boss threat style (red tile, bolt icon). |
| 512–515 | `_on_boss_passed(f: int)` | func | Boss Pass notice. |
| 518–520 | `_on_blitz_ended(_f: int)` | func | Blitz guard notice. |
| 523–527 | `_on_class_evolved(cid: String, _stars: int)` | func | Evolve notice with the class's total stars. |

### game/scenes/ui/main_menu.gd (223 satır)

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
| 201–215 | `_draw_stage()` | func | Centre stage: spotlight with the hero, LunaMon and two Majimon (their sprites, or shapes when the art is missing). |
| 218–223 | `_unhandled_key_input(event: InputEvent)` | func | Enter starts a run (GDD 12.3 shortcut). |

### game/scenes/ui/node_tree_screen.gd (550 satır)

_extends Control — Node Tree screen (GDD 6.1, UI reference): pan/zoom tree from nodes.json grid, detail panel with Buy, free Respec, Reviv…_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `revive_pressed` | signal | Player chose Revive. |
| 6–7 | `rebirth_pressed` | signal | Player opened the Rebirth screen (offer or Rebirth Tree; Act 2). |
| 8–9 | `ascension_pressed` | signal | Player opened the Eternal Ascension screen (Endless). |
| 11–12 | `CELL` | const | Grid cell size in pixels at zoom 1. |
| 13–14 | `TILE` | const | Node tile size at zoom 1. |
| 15–16 | `VIEW_RECT` | const | Tree canvas rect on screen. |
| 17–21 | `BRANCH` | const | Branch colour and placeholder icon. |
| 23–24 | `OWNED` | const | Tile border colours by state (legend). |
| 25–25 | `AFFORDABLE` | const |  |
| 26–26 | `LOCKED` | const |  |
| 44–84 | `_ready()` | func | Builds the top bar, tree canvas, detail panel and dialogs. |
| 87–131 | `_build_top_bar()` | func | Title, coin pills, Respec and Revive. |
| 134–151 | `_coin_pill(parent: Node, icon: String, col: Color)` | func | Inset pill with a coin icon; returns its value label. |
| 154–182 | `_make_tile(n: Dictionary)` | func | One node tile (button) with icon, level badge, name and requirement label. |
| 185–194 | `_state(id: String)` | func | Tile state: "owned", "affordable", "open", "locked" or "hidden". |
| 197–199 | `_sealed(id: String)` | func | True for a node sealed until the first Rebirth (no Act 1 spoilers). |
| 202–260 | `_refresh()` | func | Restyles every tile and the detail panel. |
| 263–270 | `_badge_box(col: Color)` | func | Badge style: dark pill with a coloured border. |
| 273–289 | `_draw_links()` | func | Links between visible nodes; owned links take the branch colour. |
| 292–355 | `_build_detail()` | func | Right-hand detail panel: icon, branch, name, level, description, next costs, Buy, legend. |
| 358–404 | `_build_templates(v: VBoxContainer)` | func | Node Template block (GDD 6.1): five slot chips, Save Template and Load Template (respec + cheapest-first rebuy). |
| 407–417 | `_refresh_templates()` | func | Highlights the selected template slot; Load works only on a saved slot. |
| 420–437 | `_cost_row(parent: Node)` | func | Inset row "Next: Lv N ... Cost: X"; returns {panel, a, b}. |
| 440–450 | `_legend(parent: Node, key: String, col: Color, dashed: bool)` | func | One legend entry: outlined square swatch and label. |
| 453–500 | `_update_detail()` | func | Fills the detail panel for the selected node. |
| 503–508 | `_on_tile(id: String)` | func | Selects a node on click (ignored after a drag). |
| 511–516 | `_first_affordable()` | func | First node the player can buy now (default selection), else the Root. |
| 519–528 | `_view_input(event: InputEvent)` | func | Zoom with the wheel around the cursor. |
| 531–544 | `_input(event: InputEvent)` | func | Left-drag pans the tree; tracked globally so presses on node tiles still start a pan. |
| 547–550 | `_process(_delta: float)` | func | Refreshes the coin pills. |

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

### game/scenes/ui/right_panel.gd (665 satır)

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
| 596–627 | `_refresh_rows()` | func | Upgrade rows: level detail and the buy button for the current mode. |
| 630–653 | `_refresh_auto()` | func | Auto strip tiles: lock state, switch and tooltip. |
| 656–660 | `_unlocked(id: String)` | func | True when the node (or rebirth node) behind a switch is owned. |
| 663–665 | `_unlock_name_key(id: String)` | func | String key of the unlocking node's name. |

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

### game/scenes/ui/summary.gd (149 satır)

_extends Control — Run Summary (GDD 2.5, UI reference): stat tiles, coins earned, hint chips; Upgrade (Node Tree) or Revive._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `revive_pressed` | signal | Player chose Revive. |
| 6–7 | `upgrade_pressed` | signal | Player chose Upgrade (open the Node Tree). |
| 10–75 | `_ready()` | func | Builds the summary from RunManager.run. |
| 78–92 | `_tile(parent: Node, key: String, value: String, hot: bool)` | func | Big stat tile; the first one is highlighted. |
| 95–114 | `_coin_row(parent: Node, icon: String, key: String, value: String, col: Color)` | func | Inset row: coin icon, label, gain on the right. |
| 117–131 | `_button(parent: Node, key: String, icon: String, gold: bool)` | func | Wide action button with an icon. |
| 134–140 | `_affordable_nodes()` | func | Number of Nodes the player can buy right now (encourages the Upgrade path, GDD 2.5). |
| 143–149 | `_unhandled_key_input(event: InputEvent)` | func | The Revive key (default R) = quick Revive on the Summary (GDD 12.3 shortcut). |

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

### game/scripts/combat/boss_ai.gd (222 satır)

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
| 205–214 | `_regen(dt: float)` | func | Regeneration kit: heals regen_pct of Max HP per second unless Marked or Poisoned (GDD 3.4). |
| 217–222 | `poisoned(e: Dictionary)` | static func | True when an Earth form's Poison is on the enemy. |

### game/scripts/combat/combat_sim.gd (359 satır)

_class_name CombatSim · extends RefCounted — Logic-only battlefield: enemy records, spawning, movement, hits, status effects and enemy attacks (no nodes, no drawing…_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–6 | `HERO_POS` | const | Hero position in world pixels (GDD 13.1 scene layout; visual constant). |
| 7–8 | `LANE_SPREAD` | const | Vertical spread of enemy lanes around the hero line (world px). |
| 9–10 | `SWARM_OFFSET` | const | Swarm members are offset by this much inside their group (world px). |
| 11–16 | `STATUS` | const | Status fields every enemy record carries (GDD 3.8); timers count down in seconds. |
| 18–19 | `WHOLE_LIMIT` | const | Above this size a value is left as it is (the display shortens it; the integer rule matters for small numbers). |
| 38–42 | `clear()` | func | Removes every enemy and resets the segment clock. |
| 45–67 | `add_wave(F: int, w: int, density: int, speed_mult: float, spawn_at: float, harmless: bool, asc: int = 0)` | func | Adds wave w of floor F (slot i spawns at spawn_at + i * slot_stagger_s). |
| 70–83 | `add_boss(F: int, speed_mult: float, asc: int = 0)` | func | Adds the floor boss and its region kit (BossAI). |
| 86–100 | `add_summons(boss: Dictionary, count: int, hp: float, role: String, F: int, asc: int)` | func | Royal Summons: role-r adds at the boss with hp each; they drop no coins and leave when the boss falls (GDD 3.4). |
| 103–105 | `dismiss_adds()` | func | Removes summoned adds (the boss fell) without coins. |
| 108–110 | `pos_of(e: Dictionary)` | static func | World position of an enemy record. |
| 113–130 | `advance(dt: float)` | func | Advances time: fast-spawn rule, then movement toward the stop distance (slow, root and stun apply). |
| 133–140 | `active()` | func | Spawned enemies sorted by distance to the hero (primary target first). |
| 143–154 | `hit(e: Dictionary, raw: float, primary: bool = true, majimon := false, crit := false)` | func | Applies already-multiplied damage to one enemy (GDD 3.7 order): resistance minus Shred, then Mark, then conditional |
| 157–162 | `whole(x: float)` | static func | Whole-number hit or coin drop (integer rule, GDD 3.9): weighted rounding keeps the expected value, so 5.4 is |
| 165–172 | `_dot_damage(e: Dictionary, d: float)` | func | Takes whole points of damage-over-time from an enemy; the fraction waits in its accumulator. |
| 175–178 | `effective_resist(e: Dictionary)` | static func | Resistance after Armor Shred (never below 0). |
| 181–192 | `cond_mult(e: Dictionary, majimon: bool)` | func | Conditional card multipliers on one enemy (GDD 3.7 step 4): low HP, slowed, armor broken, rooted; frenzy/overheal. |
| 195–201 | `in_radius(center: Vector2, radius: float)` | func | Active enemies whose body is inside a circle (mouse strike). |
| 204–221 | `control(e: Dictionary, kind: String, amount: float)` | func | Applies a crowd-control effect; bosses get the Stagger rule (short duration, then immunity; GDD 3.4). |
| 224–268 | `status_tick(dt: float)` | func | DoT ticks and status timers (GDD 15.4 step 6). Execute is checked on every living normal enemy. |
| 271–283 | `_poison_wave(src: Dictionary)` | func | Tremor Echo: copies an enemy's Poison stacks to enemies within poison_wave_radius_px. |
| 286–303 | `spread_burn(dead: Dictionary, n: int)` | func | Wildfire Spread: a burning enemy that died passes its Burn to the n nearest living enemies. |
| 306–316 | `take_dead()` | func | Removes and returns dead enemies. |
| 319–343 | `enemy_attacks(dt: float, rage: float, dr: float, ranged_mult: float)` | func | Total damage enemies deal to the hero this tick (attack timers fire once per interval; stun stops them). |
| 346–351 | `total_hp()` | func | Sum of current HP of every enemy (Blitz overrun check). |
| 354–359 | `_lane_y(i: int, n: int)` | func | Lane y for slot i of n, centred on the hero line. |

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

### game/scripts/systems/formulas.gd (332 satır)

_class_name Formulas · extends RefCounted — Core balance formulas; a 1:1 port of tools/sim.py checked by tests/test_vectors.json._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 6–8 | `_p()` | static func | Params dictionary from GameData (loads it if needed). |
| 11–17 | `enemy_floor(F: int, asc: int)` | static func | Enemy floor after the Eternal Ascension shift: never pulled below endless_enemy_floor_min; lower floors are unchanged. |
| 20–23 | `hp(F: int, asc: int = 0)` | static func | Front-row enemy HP on floor F. |
| 26–30 | `round_coin(x: float)` | static func | Price rounding (integer rule): nearest whole number below coin_round_below (half up, at least 1). |
| 33–35 | `round_stat(x: float)` | static func | Pools such as HP and Stamina are whole numbers: nearest integer (half up, at least 1). |
| 38–44 | `roll_int(x: float, roll: float)` | static func | Weighted rounding for hits and coin drops: floor(x), plus 1 with the fractional part as chance (roll in [0,1)). |
| 47–49 | `enemy_hp(F: int, asc: int, role_mult: float)` | static func | Whole-number HP of one enemy: round(HP(F) x role multiplier). |
| 52–54 | `hero_max_hp(hp_add: float, vitality_level: int, hp_mult: float)` | static func | Hero Max HP = round((hero_base_hp + flat adds) x V(L) x percent multiplier). |
| 57–62 | `region_number(F: int)` | static func | Non-cycling region number 1..20 (Endless stays at 20); drives Stamina drain and the element advantage. |
| 65–71 | `stamina_drain(F: int)` | static func | Base Stamina drain per second on floor F (region 1: base; region r: round(r2 x growth^(r-2))). |
| 74–78 | `stamina_steps(record_boss: int)` | static func | Max Stamina steps: one per Region Boss from stamina_step_from_boss up to the Record Boss (0 in Act 1, capped). |
| 81–84 | `max_stamina(stamina_add: float, stamina_mult: float, steps: int)` | static func | Max Stamina = round((stamina_base + flat adds) x percent multiplier x stamina_step_mult^steps). |
| 87–89 | `stamina_drain_mult(pct_mult: float)` | static func | Stamina drain multiplier from Nodes, never below stamina_drain_min_mult. |
| 92–96 | `region_advantage(F: int)` | static func | Region element advantage: bonus + step x ((region - 1) / tier). |
| 99–106 | `dmg(F: int, asc: int = 0)` | static func | Front-row enemy damage per hit on floor F. |
| 109–112 | `moncoin(F: int)` | static func | Unmultiplied front-row MonCoin drop on the real floor F. |
| 115–119 | `nodecoin(F: int, overflow: bool)` | static func | Unmultiplied front-row NodeCoin drop; overflow uses the Node Overflow growth. |
| 122–125 | `is_boss_floor(F: int)` | static func | True on boss floors (every boss_every floors and the final floor). |
| 128–131 | `is_milestone_floor(F: int)` | static func | True on milestone boss floors. |
| 134–139 | `region_index(F: int)` | static func | Region index 1..20; Endless floors cycle back to region 1. |
| 142–146 | `boss_hp(F: int, asc: int = 0)` | static func | Boss HP on floor F (milestone bosses get an extra multiplier). |
| 149–152 | `boss_coin_mult(F: int)` | static func | Boss coin multiplier on floor F. |
| 155–158 | `M(L: int)` | static func | Upgrade damage curve M(L) with a continuous exponent. |
| 161–164 | `V(L: int)` | static func | Hero Vitality curve V(L). |
| 167–169 | `passive_mult(L: int)` | static func | Passive upgrade curve P(L). |
| 172–177 | `upgrade_cost(base_cost: float, L: int, cap: int = -1)` | static func | Price of the next Realm Upgrade level (L = current level). The cap is soft: with cap >= 0 every level above it |
| 180–185 | `upgrade_cost_bulk(base_cost: float, L: int, n: int, cap: int = -1)` | static func | Price of n consecutive Realm Upgrade levels starting at L (sum of the rounded level prices). |
| 188–197 | `upgrade_max_affordable(base_cost: float, L: int, balance: float, max_n: int, cap: int = -1)` | static func | Largest n such that n levels from L are affordable (capped by max_n). |
| 200–202 | `unit_price(k: int, cost_mult: float = 1.0)` | static func | Paid price of the k-th unit: round_coin(unit_cost(k) x Recruiter multiplier). |
| 205–209 | `unit_cost(k: int)` | static func | Unrounded MonCoin price curve of the k-th unit of a class in this run (the k^2 term is the army's natural brake). |
| 212–223 | `floor_coin_units(density: int, F: int, waves: int = -1)` | static func | Front-equivalent coin units of the first `waves` waves of floor F (all waves when -1). |
| 226–232 | `wave_role(w: int, i: int, F: int)` | static func | Enemy role of slot i in wave w on floor F (locked roles fall back to front). |
| 235–242 | `blitz_last_floor(record_boss: int, blitz_level: int, swift_return: bool)` | static func | Last Blitz floor for record boss B (0 means no Blitz zone). |
| 245–249 | `trail_waves(trail_thin: float)` | static func | Wave count of a Cruise floor with Trail Memory (round half up). |
| 252–256 | `trail_coin_scale(density: int, F: int, waves: int)` | static func | Per-kill coin multiplier that keeps a thinned floor's total coin equal to a full floor. |
| 259–261 | `can_afford(balance: float, price: float)` | static func | Purchase check with a relative epsilon; never compare floats with ==. |
| 264–267 | `crit_factor(chance: float, cdmg: float)` | static func | Expected crit multiplier: 1 + chance * (crit damage - 1), chance capped. |
| 270–273 | `upgrade_cap(upgrade_cap_add: float, rebirths: int)` | static func | Realm Upgrade soft cap (levels above it cost more) from the upgrade_cap stat bonus and rebirth count. |
| 276–279 | `evolve_req(evolve_req_add: float)` | static func | Units needed for an Evolve (evolve_req stat is negative). |
| 282–284 | `fusion_fee(F: int)` | static func | Fusion fee (GDD 4.5): fusion_fee_front_drops x the floor's base Front-row MonCoin drop (no Rebirth or Coin Gain). |
| 287–291 | `remembered_path_floor(rebirths: int)` | static func | Remembered Path (GDD 7.3): highest boss floor counted as killed after Rebirth number `rebirths` |
| 294–296 | `boss_mutatecoin(tier: int)` | static func | MutateCoin of a Region Boss first kill: tier 0 base, 1 Mutate Abundance I, 2 Mutate Abundance II. |
| 299–305 | `endless_rc_gain(F: int, rewarded: int)` | static func | Endless RC (GDD 8.1): each new 10-floor boss threshold above F200 pays endless_rc_per_threshold on its first |
| 308–312 | `asc_charge(F: int, record_at_start: int)` | static func | Eternal Ascension charge (GDD 8.2): an Endless boss kill or Boss Pass no more than endless_asc_band floors below |
| 315–318 | `endless_cap_bonus(F: int)` | static func | Endless stretch of the Realm Upgrade level cap: + endless_upgrade_cap_per_floor x (F - 200). |
| 321–324 | `gate_floor(rebirths: int)` | static func | Floor whose boss opens the next Rebirth (gate). |
| 327–332 | `max_floor(rebirths: int, crown: bool)` | static func | Highest reachable floor in this cycle. |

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

### game/scripts/systems/run_state.gd (167 satır)

_class_name RunState · extends RefCounted — State of one run (lost on death except what Profile already holds)._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 43–50 | `_init()` | func | Starts every class counter at zero. |
| 53–61 | `present(cid: String)` | func | True when any form of a class is on the field (passives and Power rows need this); a Fusion holds NajiMon and |
| 64–66 | `fusion_stars(fid: String)` | func | Stars of a Fusion type (0 if never made this run). |
| 69–75 | `fusion_types(with_cid := "")` | func | Fusion types on the field (stars > 0); with_cid limits them to recipes holding that element. |
| 78–85 | `weighted_stars()` | func | Weighted stars (GDD 4.5): every Evolved star counts 1, every Fusion star fusion_star_weight. |
| 88–94 | `present_classes()` | func | Class ids with any form on the field, in data order. |
| 97–100 | `SNAPSHOT_KEYS` | const | Fields of the floor-start snapshot (GDD 14.3): everything a floor replays from. |
| 101–103 | `LIVE_KEYS` | const | Fields saved live (they change mid-floor and must not replay): cards and rights, MutateCoin count. |
| 106–112 | `pack(keys: Array)` | func | The listed fields as JSON-ready values. |
| 115–146 | `unpack(d: Dictionary)` | func | Restores listed fields from JSON (numbers come back as float: int fields and int maps are converted). |
| 149–151 | `pending_cards()` | func | Card rights waiting for a pick. |
| 154–162 | `army_size()` | func | Units on the field: base units plus units inside Evolved stars and Fusions. |
| 165–167 | `level(line: String)` | func | Level of an upgrade line. |

### game/scripts/systems/spending.gd (200 satır)

_class_name Spending · extends RefCounted — Realm purchases and the single auto-spend algorithm (GDD 5.4): Upgrades, Majimon units and Evolve._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–6 | `ALWAYS_LINES` | const | Upgrade lines that are always visible. |
| 9–11 | `level_cap(run: RunState)` | static func | Soft cap of every Realm Upgrade line on the run's current floor (Endless stretches it, GDD 8.1); levels above it cost more. |
| 14–20 | `line_data(line: String)` | static func | upgrade_lines.json record of a line key ("cp:<class>" -> class_power, "pas:<class>" -> passive). |
| 23–25 | `base_cost(line: String)` | static func | Base price of an upgrade line. |
| 28–36 | `class_lines(run: RunState)` | static func | Class Power lines of classes on the field, then Passive lines of active passives (GDD 5.2). |
| 39–41 | `price(run: RunState, line: String, n: int)` | static func | Price of buying n levels of a line now (n <= 0 means none affordable). |
| 44–45 | `MAX_BULK` | const | Most levels one Max purchase may buy. |
| 48–52 | `amount(run: RunState, line: String, mode: int)` | static func | How many levels a buy mode gives: 1, 10 or -1 (Max = as many as the balance allows, at least 1). |
| 55–57 | `over_cap(run: RunState, line: String)` | static func | The next level of a line is above the soft cap (it costs upgrade_overcap_growth more per level above). |
| 60–76 | `buy_upgrade(run: RunState, line: String, n: int)` | static func | Buys n levels of a line if affordable; returns true on success. |
| 79–81 | `unit_price(run: RunState, cid: String)` | static func | Price of the next unit of a class (counts units spent on Evolve too; Recruiter discount). |
| 84–86 | `can_recruit(_run: RunState, cid: String)` | static func | The class is unlocked (the army has no cap; GDD 4.2, 18). |
| 89–101 | `buy_unit(run: RunState, cid: String)` | static func | Buys one unit of a class if possible; returns true on success. |
| 104–106 | `evolve_req()` | static func | Base units needed for Evolve. |
| 109–111 | `evolve_fee(run: RunState, cid: String)` | static func | Evolve fee: the next unit's price x evolve_fee_units (GDD 4.3). |
| 114–116 | `evolve_ready(run: RunState, cid: String)` | static func | Evolve node owned and enough base units (the fee is checked separately). |
| 119–137 | `evolve(run: RunState, cid: String)` | static func | Evolves a class: spends evolve_req base units and the fee; Twin Evolution may give 2 stars. Returns success. |
| 140–143 | `spendable(run: RunState)` | static func | MonCoin auto-buy may use: the balance minus the Fusion Reserve bank (the bank never exceeds the balance). |
| 146–160 | `auto_spend(run: RunState, force := false)` | static func | Auto-spend (GDD 5.4, same order as sim.spend): Evolve first, then the cheapest candidate, Fusion last. |
| 163–200 | `_buy_loop(run: RunState, force: bool, upgrades: bool, recruit: bool, evolving: bool)` | static func | Steps 1-2 of the auto-spend: Evolve when ready, else the cheapest open candidate, until nothing is affordable. |

### game/scripts/systems/visuals.gd (296 satır)

_class_name Visuals · extends RefCounted — World visuals (GDD 13): the sprite from res://art if the file exists, else a coloured placeholder shape; sizes do not a…_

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
| 43–45 | `RENDER_SCALE` | const | Supersampling of the world SubViewport: it renders RENDER_SCALE pixels per world px so the detailed sprites stay |
| 46–49 | `SPRITE_H` | const | Drawn height of a sprite in world px by kind (GDD 13.1); the art itself is larger and is scaled down. |
| 51–52 | `SPRITE_MAX_ASPECT` | const | A sprite may be this much wider than its height before it is scaled by width instead. |
| 53–54 | `MAP_SCALE` | const | World px per art px of the region layers (ground, top strip, front strip); with RENDER_SCALE it gives whole pixels. |
| 55–57 | `MAP_FRONT_TOP` | const | World-view y of the front strip's top row: just under the lowest army row, so the strip never covers a sprite |
| 60–62 | `world_view_size()` | static func | World SubViewport size in world pixels for the current scale. |
| 65–67 | `world_origin()` | static func | Offset from world-view pixels to CombatSim coordinates (combat band centred vertically). |
| 72–77 | `texture(kind: String, id: String)` | static func | Texture for res://art/<kind>/<id>.png, or null when no art exists yet. |
| 80–92 | `slug(display_name: String)` | static func | File name of a display name: "Timber Wolf" -> "timber_wolf" (tools/art_import.py uses the same rule). |
| 98–107 | `enemy_texture(F: int, role: String)` | static func | Sprite of the monster that plays a role in the region of floor F (regions.json monsters), or null. |
| 110–114 | `form_texture(cid: String, evo: bool, fusion := false)` | static func | Sprite of an army form: base class, Evolved form or Fusion recipe ("a+b"), or null. |
| 117–120 | `region_layer(F: int, layer: String)` | static func | The three layers of a region (GDD 13.1): "ground" (tiles both ways), "top" (scenery strip) and "front" (foreground |
| 126–133 | `card_layout(card_id: String)` | static func | Text boxes of a card picture as fractions of it: {"rarity", "name", "desc"} -> [x, y, w, h] (res://art/cards/ |
| 136–143 | `draw_art(ci: CanvasItem, kind: String, id: String, p: Vector2, h: float)` | static func | Draws the sprite res://art/<kind>/<id>.png centred at p with height h and returns true, or returns false when it |
| 146–157 | `draw_sprite(ci: CanvasItem, tex: Texture2D, p: Vector2, h: float, tint := Color.WHITE)` | static func | Draws a sprite centred at p with the given height in the caller's units (width capped by SPRITE_MAX_ASPECT); |
| 160–162 | `body_radius(role: String)` | static func | Placeholder body radius of a role (also used for mouse hit tolerance). |
| 165–167 | `element_color(el: String)` | static func | Colour of an element id. |
| 170–171 | `ETERNAL_TINT` | const | Tint the "Eternal" palette mixes into Endless regions (GDD 8.1). |
| 174–179 | `region_color(F: int)` | static func | Region colour of a floor: its element, shifted toward the Eternal palette on Endless floors (F201+). |
| 182–183 | `LUNAMON_COLOR` | const | LunaMon's warm light (GDD 13.2). |
| 184–185 | `LUNAMON_OFFSET` | const | LunaMon floats at the hero's shoulder (world px offset from the hero). |
| 186–187 | `LUNAMON_HEEL` | const | With its sprite LunaMon stands at the hero's heel instead (world px offset from the hero). |
| 190–202 | `draw_lunamon(ci: CanvasItem, hero: Vector2, clock: float)` | static func | Draws LunaMon, the hero's non-combat companion (GDD 3.1, 13.2): its sprite if the file exists, else a small |
| 205–226 | `draw_shape(ci: CanvasItem, role: String, p: Vector2, col: Color)` | static func | Draws one role shape centred at p on a CanvasItem. |
| 229–233 | `stack_tier(n: int)` | static func | Stack tier of a base form with n units (GDD 4.2): 0 single bolt, 1 volley (x3), 2 big bolts with trail (x6). |
| 236–255 | `draw_majimon(ci: CanvasItem, cid: String, evo: bool, p: Vector2, scale := 1.0)` | static func | Draws a Majimon icon centred at p: its sprite, or the placeholder (colour = element, a rounded body with eyes; |
| 258–260 | `class_color(cid: String)` | static func | Colour of a class's element. |
| 263–296 | `draw_fusion(ci: CanvasItem, fid: String, p: Vector2, scale := 1.0)` | static func | Draws a Fusion icon centred at p: its sprite, or the placeholder (GDD 4.5: a larger body split into its two |

### game/tests/run_tests.gd (1875 satır)

_extends Node — Headless test scene: Formulas vectors, NumberFormat, run loop, army and combat scenarios. Exit code 0 = all passed._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `VECTORS` | const | Generated by tools/export_json.py from tools/sim.py. |
| 6–15 | `INT_ARG_FNS` | const | Arguments that are floors, levels or counts and must be passed as int. |
| 17–18 | `SCENARIO_SEEDS` | const | Seeds per combat scenario (test 7): the Godot average over all of them is compared with the sim. |
| 19–21 | `SCENARIO_RELOAD_S` | const | Majimon reload time between scenario waves. sim.fight has no wave gap (its skills are an average flow), so the |
| 22–25 | `FORMAT_CASES` | const | Number format examples from GDD 14.4. |
| 32–53 | `_ready()` | func | Runs every suite, prints a summary and quits with the result code. |
| 56–83 | `_run_vectors()` | func | Calls every Formulas function listed in the vector file and compares with tolerance. |
| 86–93 | `_run_format()` | func | Checks NumberFormat against the documented examples. |
| 96–120 | `_run_loop()` | func | Plays one run from F1 with auto-strike and auto-spend until death (step 2 loop). |
| 123–132 | `_step_until(pred: Callable, max_steps: int)` | func | Steps the run until a predicate holds or the step budget runs out; returns true if the predicate held. |
| 135–172 | `_run_first_run()` | func | GDD 15.6-B #1 (Balance v3): the first run is a normal run with 20 Stamina; it ends "exhausted" after about 20 s, |
| 175–256 | `_run_stamina()` | func | GDD 2.6: Stamina drains by region rate in waves, gaps and transitions; not in Blitz or Boss fights; a Boss kill and |
| 259–261 | `_whole(x: float)` | func | True when x is a whole number. |
| 264–267 | `BOT_MC_ORDER` | const | Order in which the playtest bot spends MutateCoin and Rebirth Coin (the simulator's player uses the same order). |
| 268–271 | `BOT_RC_ORDER` | const |  |
| 274–401 | `_run_playtest()` | func | Bot playthrough in the real game loop (developer report, never part of the default run): |
| 404–411 | `_purchase_count(run: RunState)` | func | Purchases made in a run so far: Upgrade levels plus units bought (the playtest bot's activity counter). |
| 414–459 | `_playtest_buy_nodes(policy: String, rng: RandomNumberGenerator)` | func | Spends Rebirth Coin, MutateCoin and NodeCoin by the bot's policy (cheapest, random, no_stamina, no_build); returns |
| 462–507 | `_run_soft_cap()` | func | GDD 5.2 soft cap: Upgrade levels above the cap stay buyable at a surcharge, so MonCoin always has a use. |
| 510–562 | `_run_integers()` | func | GDD 3.9 integer rule: enemy HP, hero HP, Stamina maximum, hits, coins and prices are whole numbers. |
| 565–605 | `_run_climb()` | func | GDD 15.6-B #3: Record Boss F50, Blitz Path 0: F1-30 Blitz (harmless), F31-50 Cruise, 5 Boss Passes, 5 card rights. |
| 608–628 | `_run_blitz_guard()` | func | GDD 15.6-B #3 (guard): a Blitz floor not cleared in blitz_guard_s sends its leftovers as harmful waves. |
| 631–700 | `_run_army()` | func | GDD 4.2-4.4 / 5.4: unit prices and cap, Evolve rules, passives, auto-spend order and automation gating. |
| 703–733 | `_run_backline()` | func | GDD 3.1: Majimon skip the back row while a front enemy is up; Backline Focus classes aim at it first. |
| 736–786 | `_run_volley()` | func | Focus / Spread volley (GDD 4.2): shares always sum to 1; Focus hits one enemy, Spread splits over the nearest, |
| 789–865 | `_run_boss()` | func | Boss kit (GDD 3.4): the damage budget keeps the average boss DPS, Phase 2, regen, Armor Stance, summons, projectiles. |
| 868–973 | `_run_cards()` | func | GDD 15.6-B #8: 10 000 offers from one seed - first-slot rarity within 1% of its weight share, no duplicate and no |
| 976–985 | `_dummy(cs: CombatSim, dist: float, hp: float, y := 0.0)` | func | A plain test enemy (status fields included) at a distance from the hero and a lane offset. |
| 988–1098 | `_run_card_fx()` | func | Card mechanics (GDD 9.5): conditional damage, Chilling Field, Permafrost, Tremor Echo, Wildfire, Magma Tempest, |
| 1101–1169 | `_run_scenarios()` | func | GDD 15.6-B #7: fixed armies at F30/F60/F100 - Army.expected equals sim.compute_power (1e-9); |
| 1172–1214 | `_run_power()` | func | Act 2 power vectors (GDD 4.5, 7.3): Fusion forms, Star Resonance, Fusion Overdrive, Passive Mastery, advantage once, |
| 1217–1337 | `_run_fusion()` | func | GDD 4.5 / 5.4: Fusion Table (stars, unit power, fee, Collection), weighted stars, auto order, Reserve, Excluded |
| 1340–1435 | `_run_rebirth()` | func | GDD 7.1-7.4: gate and Rebirth resets, RC tree rules, Remembered Path, Mutate Abundance, Keep Merge, Eternal Power, |
| 1438–1443 | `_kill_boss(F: int)` | func | Kills the boss of floor F at once (dev jump, enemies cleared, reward order of a real kill). |
| 1446–1572 | `_run_endless()` | func | GDD 8 + test 6 (15.6-B): R10 gate -> F200 -> Crown; Endless RC thresholds paid once; Ascension charges, band and |
| 1575–1628 | `_run_achievements()` | func | GDD 14.6 / 21.6: every achievement condition is valid; each unlocks once when its condition holds; Steam is off |
| 1631–1665 | `_run_perf()` | func | GDD 14.1 / 19 (F200+ stress): one combat step with 100+ enemies, a full Endless army and every card hook stays well |
| 1668–1670 | `_disk(d: Dictionary)` | func | A save document after a trip through JSON text (as on disk). |
| 1673–1728 | `_run_save()` | func | GDD 14.3: profile round trip at full precision, atomic write with .bak fallback, migration, templates, hints. |
| 1731–1788 | `_run_resume()` | func | GDD 15.6-B test 9: leave with an offer open -> same offer and rights after loading; leave mid-floor -> the floor |
| 1791–1825 | `_fight_waves(r: RunState, count: int)` | func | Plays waves 0..count-1 (w = k mod 10) at full HP with the wave gap reload before each; returns [time sum, |
| 1828–1861 | `_run_settings()` | func | GDD 12.3 Settings: key rebinding (duplicate key moves, Esc refused, reset), scientific numbers, settings merge, |
| 1864–1869 | `_check(ok: bool, name: String)` | func | Counts one named assertion. |
| 1872–1875 | `_err(msg: String)` | func | Records and prints one failure. |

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

### CLAUDE.md (108 satır)

| Satır | Başlık |
|---|---|
| 10–41 | GDD özeti (oyun kuralları buradan izlenir) |
| 42–50 | Belge sistemi |
| 51–57 | Bir şey yapmadan ÖNCE |
| 58–65 | Bir şey yaptıktan SONRA |
| 66–93 | Komutlar (ayrıntı: TECHNICAL §2.2, §9) |
| 94–103 | Kesin kurallar |
| 104–108 | Ortam |

### docs/TECHNICAL.md (689 satır)

| Satır | Başlık |
|---|---|
| 14–40 | 0. Hızlı bakış |
| 41–77 | 1. Depo düzeni |
| 78–134 | 2. Tek veri kaynağı ve üretim hattı |
| 83–99 | ↳ 2.1. Kim neyi üretir |
| 100–122 | ↳ 2.2. Komutlar |
| 123–134 | ↳ 2.3. Değişiklik türüne göre etki |
| 135–158 | 3. tools/ modülleri |
| 159–405 | 4. Godot mimarisi |
| 164–184 | ↳ 4.1. Proje yerleşimi (`game/` = `res://`) |
| 185–203 | ↳ 4.2. Autoload'lar ve statik sınıflar |
| 204–226 | ↳ 4.3. Savaş döngüsü (sabit 60 Hz) |
| 227–255 | ↳ 4.4. Run durum makinesi (`RunManager`) |
| 256–283 | ↳ 4.5. EventBus sinyalleri |
| 284–295 | ↳ 4.6. Sayılar |
| 296–316 | ↳ 4.7. Kayıt (GDD §14.3) |
| 317–323 | ↳ 4.8. Yerelleştirme (yalnızca İngilizce) |
| 324–335 | ↳ 4.9. Kodlama sırası (GDD §15.7) |
| 336–357 | ↳ 4.10. Görseller: sprite varsa sprite, yoksa yer tutucu (GDD §13, §18) |
| 358–376 | ↳ 4.11. UI/UX referans tasarımları |
| 377–405 | ↳ 4.12. Görsel üretim hattı: konsept → PixelLab → oyun (GDD §13, §18) |
| 406–447 | 5. Formül referansı (Godot `Formulas` ↔ simülatör ↔ test vektörleri) |
| 448–472 | 6. Veri sözleşmeleri (`godot_data` → `res://`) |
| 473–589 | 7. Eylem dizini |
| 478–498 | ↳ 7.1. Veri ve denge (değişiklik her zaman `content.py`'de) |
| 499–511 | ↳ 7.2. Oyun metni (yalnızca İngilizce) |
| 512–563 | ↳ 7.3. Oyun mantığı (referans uygulama → Godot karşılığı) |
| 564–589 | ↳ 7.4. Üretim hattı ve belgeler |
| 590–616 | 8. Kodlama kuralları |
| 617–639 | 9. Test ve doğrulama |
| 619–628 | ↳ 9.1. Python tarafı (şimdi çalışıyor) |
| 629–639 | ↳ 9.2. Godot tarafı (proje kurulunca) |
| 640–667 | 10. Belge bakımı (zorunlu iş akışı) |
| 668–689 | 11. Açık işler |

### GDD & Balance/Majimon_GDD_v2.0.md (3374 satır)

| Satır | Başlık |
|---|---|
| 6–113 | 0. Bu Belge Nasıl Okunur |
| 8–19 | ↳ 0.1. Tek veri kaynağı kuralı |
| 20–87 | ↳ 0.2. Oyun Dili, Kimlikler ve Terimler |
| 88–93 | ↳ 0.3. Formül gösterimi |
| 94–113 | ↳ 0.4. v1.0 → v2.0 özeti |
| 114–164 | 1. Yönetici Özeti ve Oyun Vizyonu |
| 116–119 | ↳ 1.1. Tek Cümlelik Özet |
| 120–133 | ↳ 1.2. Oyun Kimlik Kartı |
| 134–138 | ↳ 1.3. Hedef Kitle ve Oyuncu Fantezisi |
| 139–157 | ↳ 1.4. Tasarım Sütunları |
| 158–164 | ↳ 1.5. Kapsam Dışı Kurallar (Non-Goals) |
| 165–312 | 2. Temel Oynanış Döngüsü ve Oyun Modları |
| 167–174 | ↳ 2.1. Üç Katmanlı Döngü |
| 175–178 | ↳ 2.2. Realm ve "Revive" Felsefesi |
| 179–204 | ↳ 2.3. Dalga, Kat ve Boss Akışı |
| 205–243 | ↳ 2.4. Momentum Climb: Revive, Rekor Boss, Boss Pass ve Blitz |
| 244–250 | ↳ 2.5. Ölüm, Özet Ekranı ve Retreat |
| 251–303 | ↳ 2.6. Stamina: Run Saati |
| 304–312 | ↳ 2.7. Oyun Modları |
| 313–606 | 3. Savaş Mekaniği ve Stat Mimarisi |
| 315–334 | ↳ 3.1. Kamera, Konumlandırma ve Hedefleme |
| 335–361 | ↳ 3.2. Düşman Rolleri |
| 362–406 | ↳ 3.3. Düşman Eğrileri |
| 407–437 | ↳ 3.4. Boss, Öfke ve Kontrol Kuralları |
| 438–450 | ↳ 3.5. Ana Karakter (Hayatta Kalma) |
| 451–545 | ↳ 3.6. Stat Birleştirme Kuralı (StatSystem) |
| 546–578 | ↳ 3.7. Hasar Hattı |
| 579–595 | ↳ 3.8. Durum Etkileri |
| 596–606 | ↳ 3.9. Tam Sayı Kuralı |
| 607–962 | 4. Majimon Sistemi: Sınıflar, Evolve ve Elemental Fusion |
| 609–707 | ↳ 4.1. Temel Sınıflar ve Taban Statlar |
| 708–724 | ↳ 4.2. Satın Alma ve Öz Birikimi (sınırsız ordu) |
| 725–803 | ↳ 4.3. Evolve (Tier 2) |
| 804–826 | ↳ 4.4. Pasifler |
| 827–866 | ↳ 4.5. Elemental Fusion (Tier 3, Act 2) |
| 867–962 | ↳ 4.6. Fusion Kataloğu (28) |
| 963–1072 | 5. Ekonomi, Para Birimleri ve Sayısal Denge Modeli |
| 965–979 | ↳ 5.1. Dört Para Birimi |
| 980–1010 | ↳ 5.2. Realm Upgrade Menüsü (MonCoin, run içi) |
| 1011–1030 | ↳ 5.3. Birim, Evolve ve Fusion Fiyatları |
| 1031–1060 | ↳ 5.4. Harcama Önceliği ve Otomasyon |
| 1061–1072 | ↳ 5.5. Matematiksel Omurga (neden bu sayılar) |
| 1073–1279 | 6. Normal Node Ağacı (92 Node) |
| 1075–1100 | ↳ 6.1. Mimari, Satın Alma ve Respec |
| 1101–1111 | ↳ 6.2. Prolog ve Root |
| 1112–1138 | ↳ 6.3. Fiyat Üretimi (tek formül) |
| 1139–1147 | ↳ 6.4. MutateCoin Bütçesi |
| 1148–1279 | ↳ 6.5. Dal Tabloları |
| 1280–1357 | 7. Rebirth (Prestige) ve Act 2 |
| 1282–1309 | ↳ 7.1. Kapı, Kat Tavanı ve Çarpanlar |
| 1310–1320 | ↳ 7.2. Sıfırlanan ve Korunan |
| 1321–1350 | ↳ 7.3. Rebirth Ağacı (16 RC Node + Crown + Eternal Power) |
| 1351–1357 | ↳ 7.4. Crown of Eternity ve Eternal Power |
| 1358–1405 | 8. Endless Mode (F201–F999) |
| 1360–1384 | ↳ 8.1. Kurallar |
| 1385–1396 | ↳ 8.2. Eternal Ascension (kendi kendini dengeleyen ilerleme) |
| 1397–1405 | ↳ 8.3. Başlangıç Katı ve Sayı Hassasiyeti |
| 1406–1507 | 9. Roguelite Kart Sistemi (42 Kart) |
| 1408–1421 | ↳ 9.1. Ne Zaman Kart Gelir |
| 1422–1435 | ↳ 9.2. Nadirlik |
| 1436–1452 | ↳ 9.3. Teklif Algoritması (Godot: `CardOffer.gd`) |
| 1453–1460 | ↳ 9.4. Kart Etkisinin Hesaba Girişi |
| 1461–1507 | ↳ 9.5. Kart Havuzu |
| 1508–1807 | 10. Dünya, 20 Bölge ve Bestiary |
| 1510–1519 | ↳ 10.1. Element Avantaj Döngüsü |
| 1520–1546 | ↳ 10.2. Bölge ve Boss Verisi (oyun verisi: `regions.json`) |
| 1547–1597 | ↳ 10.3. Harita Yapısı |
| 1598–1701 | ↳ 10.4. Act 1 Yaratık Kataloğu (50 Monster) |
| 1702–1807 | ↳ 10.5. Act 2 Yaratık Kataloğu (50 Monster) |
| 1808–1853 | 11. Hikaye, Anlatım ve Karakterler |
| 1810–1817 | ↳ 11.1. Dünya ve Ana Çatışma |
| 1818–1822 | ↳ 11.2. Ana Karakter ve Yoldaş: LunaMon |
| 1823–1837 | ↳ 11.3. İki Perdelik Hikaye Akışı ve Sürprizler |
| 1838–1853 | ↳ 11.4. v2.0 Anlatım Eklemeleri |
| 1854–1973 | 12. UI / UX, Kontroller ve FTUE |
| 1858–1879 | ↳ 12.1. Ekran Akış Haritası |
| 1880–1900 | ↳ 12.2. Realm HUD ve Panel Yerleşimi |
| 1901–1913 | ↳ 12.2.1. Arayüz Stili (karar, 7 Aralık 2026) |
| 1914–1948 | ↳ 12.3. Kontroller, Kısayollar ve QoL |
| 1949–1968 | ↳ 12.4. İlk Kullanıcı Deneyimi (FTUE) |
| 1969–1973 | ↳ 12.5. Demo ve Test Kayıtları |
| 1974–2036 | 13. Görsel Sanat Yönü ve Ses Tasarımı |
| 1985–2017 | ↳ 13.1. 2D Pixel Art Standartları |
| 2018–2028 | ↳ 13.2. Animasyon ve VFX |
| 2029–2036 | ↳ 13.3. Müzik ve Ses |
| 2037–2160 | 14. Teknik Mimari, Kayıt ve Steam |
| 2039–2057 | ↳ 14.1. Motor ve Proje Yapısı |
| 2058–2070 | ↳ 14.2. Autoload'lar (Global Tekiller) ve Statik Sınıflar |
| 2071–2120 | ↳ 14.3. Kayıt Sistemi |
| 2121–2135 | ↳ 14.4. Sayı Hassasiyeti ve Biçim |
| 2136–2142 | ↳ 14.5. Performans |
| 2143–2160 | ↳ 14.6. Steam ve Yerelleştirme |
| 2161–2415 | 15. Godot Uygulama Rehberi |
| 2165–2188 | ↳ 15.1. Veri Dosyaları (`res://data/`) |
| 2189–2278 | ↳ 15.2. Çekirdek Formüller (`Formulas.gd`) |
| 2279–2329 | ↳ 15.3. StatSystem |
| 2330–2347 | ↳ 15.4. Savaş Döngüsü (sabit 60 Hz) |
| 2348–2375 | ↳ 15.5. Run Akışı (`RunManager` durum makinesi) |
| 2376–2403 | ↳ 15.6. Prototip Ölçümleri ve Kabul Testleri |
| 2404–2415 | ↳ 15.7. Önerilen Kodlama Sırası |
| 2416–2588 | 16. Simülasyon Doğrulaması |
| 2418–2431 | ↳ 16.1. Yöntem |
| 2432–2456 | ↳ 16.2. Kabul Ölçütleri |
| 2457–2506 | ↳ 16.3. Boss Başına Run Sayısı |
| 2507–2524 | ↳ 16.4. Rebirth Döngüleri |
| 2525–2541 | ↳ 16.5. Endless İlerlemesi (tohum 1) |
| 2542–2553 | ↳ 16.6. Zaman Düğmeleri (akışı değiştirmeden süre ayarı) |
| 2554–2562 | ↳ 16.7. Bilinen Yaklaşımlar |
| 2563–2588 | ↳ 16.8. Oyuncu Tipi Testi (Denge v3.1) |
| 2589–2629 | 17. v1.0 İncelemesinin Karşılanması |
| 2630–2735 | 18. Karar Kaydı |
| 2632–2667 | ↳ 18.1. Kullanıcı Kararları (7 Aralık 2026) |
| 2668–2723 | ↳ 18.2. Tasarım Varsayılanları (bu belgeyle karara bağlandı) |
| 2724–2735 | ↳ 18.3. Denge v3'ün Araştırma Dayanağı (8 Aralık 2026) |
| 2736–2772 | 19. Üretim Yol Haritası ve Sürüm Geçmişi |
| 2738–2755 | ↳ 19.1. Üretim Aşamaları |
| 2756–2763 | ↳ 19.2. Çıkış Sonrası Genişletme |
| 2764–2772 | ↳ 19.3. Belge Sürüm Geçmişi |
| 2773–2791 | 20. Kaynaklar |
| 2792–3374 | 21. Ek: Oyun İçi İngilizce Metin Kataloğu |
| 2796–3074 | ↳ 21.1. Arayüz Metinleri (`ui.*`, 274 anahtar) |
| 3075–3097 | ↳ 21.2. Hikâye Altyazıları (`story.*`, 18 anahtar) |
| 3098–3194 | ↳ 21.3. Node Açıklamaları (`node.<id>.desc`) |
| 3195–3217 | ↳ 21.4. Rebirth Node Açıklamaları (`rb.<id>.desc`) |
| 3218–3264 | ↳ 21.5. Kart Açıklamaları (`card.<id>.desc`) |
| 3265–3302 | ↳ 21.6. Steam Başarımları (31) |
| 3303–3374 | ↳ 21.7. Diğer Oyun Metinleri |

### tools/gdd_src (GDD v2 kaynakları → bölüm)

| Kaynak | Satır | İlk başlık |
|---|---|---|
| `tools/gdd_src/00_belge.md` | 60 | MAJIMON — Game Design Document v2.0 (Final) |
| `tools/gdd_src/01_vizyon.md` | 40 | 1. Yönetici Özeti ve Oyun Vizyonu |
| `tools/gdd_src/02_dongu.md` | 102 | 2. Temel Oynanış Döngüsü ve Oyun Modları |
| `tools/gdd_src/03_savas.md` | 159 | 3. Savaş Mekaniği ve Stat Mimarisi |
| `tools/gdd_src/04_majimon.md` | 293 | 4. Majimon Sistemi: Sınıflar, Evolve ve Elemental Fusion |
| `tools/gdd_src/05_ekonomi.md` | 81 | 5. Ekonomi, Para Birimleri ve Sayısal Denge Modeli |
| `tools/gdd_src/06_node.md` | 99 | 6. Normal Node Ağacı ({{X:node_count}} Node) |
| `tools/gdd_src/07_rebirth.md` | 46 | 7. Rebirth (Prestige) ve Act 2 |
| `tools/gdd_src/08_endless.md` | 47 | 8. Endless Mode (F201–F999) |
| `tools/gdd_src/09_kartlar.md` | 51 | 9. Roguelite Kart Sistemi (42 Kart) |
| `tools/gdd_src/10_dunya.md` | 278 | 10. Dünya, 20 Bölge ve Bestiary |
| `tools/gdd_src/11_hikaye.md` | 45 | 11. Hikaye, Anlatım ve Karakterler |
| `tools/gdd_src/12_ui.md` | 119 | 12. UI / UX, Kontroller ve FTUE |
| `tools/gdd_src/13_sanat.md` | 62 | 13. Görsel Sanat Yönü ve Ses Tasarımı |
| `tools/gdd_src/14_teknik.md` | 123 | 14. Teknik Mimari, Kayıt ve Steam |
| `tools/gdd_src/15_godot.md` | 254 | 15. Godot Uygulama Rehberi |
| `tools/gdd_src/16_sim.md` | 73 | 16. Simülasyon Doğrulaması |
| `tools/gdd_src/17_inceleme.md` | 40 | 17. v1.0 İncelemesinin Karşılanması |
| `tools/gdd_src/18_kararlar.md` | 105 | 18. Karar Kaydı |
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
| `godot_data/classes.json` | 6613 | liste, 9 kayıt |
| `godot_data/enemy_roles.json` | 987 | nesne, 3 anahtar: roles, wave_pattern, role_unlock_floor |
| `godot_data/fusions.json` | 3660 | liste, 28 kayıt |
| `godot_data/nodes.json` | 37725 | liste, 92 kayıt |
| `godot_data/params.json` | 5249 | nesne, 172 anahtar: version, language, waves_per_floor, boss_every, milestone_every, act1_last_floor, … |
| `godot_data/passives.json` | 454 | nesne, 8 anahtar: fire, water, earth, air, light, void, … |
| `godot_data/rebirth_nodes.json` | 3215 | liste, 18 kayıt |
| `godot_data/regions.json` | 10199 | liste, 20 kayıt |
| `godot_data/stats.json` | 4418 | nesne, 79 anahtar: mouse_dmg_pct, mouse_dmg_add, majimon_dmg_pct, class_dmg_pct, class_speed_pct, speed_all_pct, … |
| `godot_data/test_vectors.json` | 129682 | nesne, 6 anahtar: version, tolerance_rel, note, vectors, combat, power |
| `godot_data/upgrade_lines.json` | 239 | nesne, 4 anahtar: mouse_attack, hero_vitality, class_power, passive |
| `godot_data/i18n/strings.csv` | 44587 | CSV, 1017 satır (başlık dahil) |

