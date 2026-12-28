# Majimon — Kod ve Belge Haritası

> **OTOMATİK ÜRETİLİR — elle düzenleme.** Üretici: `python3 tools/build_map.py` (Claude Code hook'u her Edit/Write sonrası otomatik çalıştırır). **Satır numarası yazılmaz**: harita yalnızca dosya / sembol eklenince, adı değişince ya da silinince değişir.
> Bir sembolü okumak için önce yerini bul: `grep -n "func ad\|def ad" dosya`, sonra yalnızca o bölümü oku (`Read(dosya, offset, limit)`).
> Arama: bu dosyada `grep` ile ad/açıklama ara (ör. `grep -n "Node fiyat" docs/CODE_MAP.md`).

İçindekiler: 1. Eylem dizini · 2. Dosyalar · 3. tools/ sembolleri · 4. game/ (Godot) · 5. Belge bölümleri · 6. godot_data

## 1. Eylem dizini (docs/TECHNICAL.md §7'den çözülür)

| Eylem | Kod |
|---|---|
| Global denge parametresi | `tools/content.py::PARAMS` |
| Düşman rolleri ve kat deseni | `tools/content.py::ENEMY_ROLES` · `tools/content.py::WAVE_PATTERN` · `tools/content.py::ROLE_UNLOCK_FLOOR` |
| Sınıf statları (9 sınıf + Evolved) | `tools/content.py::CLASSES` |
| Pasifler | `tools/content.py::PASSIVES` |
| Realm Upgrade satırları | `tools/content.py::UPGRADE_LINES` |
| Node ekle/değiştir (109 Node) | `tools/content.py::NODES` · `tools/content.py::N` |
| Node fiyat üretimi | `tools/content.py::NODE_TF` · `tools/content.py::node_cost_from_tf` · `tools/content.py::apply_level_costs` · `tools/content.py::round_price` |
| Node seviye hedef katlarını yeniden dağıt | `tools/calibrate.py::calibrate` |
| Node ağacı ekran konumu | `tools/content.py::node_grid_pos` |
| Rebirth ağacı | `tools/content.py::REBIRTH_NODES` |
| Kart ekle/değiştir | `tools/content.py::CARDS` · `tools/content.py::C` |
| Kart nadirlik ağırlıkları | `tools/content.py::RARITY_BASE_WEIGHTS` · `tools/content.py::CARD_LUCK_1_DELTA` · `tools/content.py::CARD_LUCK_2_DELTA` · `tools/content.py::MYTHIC_AWAKENING_MYTHIC_WEIGHT_MULT` |
| Fusion tarifleri | `tools/content.py::FUSIONS` |
| Bölge, canavar, Boss kiti | `tools/content.py::REGIONS` · `tools/content.py::BOSS_ABILITIES` |
| Yeni stat tanımı | `tools/content.py::STAT_DEFS` |
| Pacing kabul hedefleri | `tools/content.py::TARGETS` |
| Arayüz metni ekle/değiştir | `tools/content.py::UI_STRINGS` |
| Hikâye metni | `tools/content.py::STORY_STRINGS` |
| Metin anahtarlarının tam listesi | `tools/content.py::game_strings` |
| Başarım ekle (Steam: ACHIEVEMENTS; yalnızca oyun içi: GAMEACHIEVEMENTS; simge ACHICON, gizleme ACHREVEAL) | `tools/content.py::ACHIEVEMENTS` |
| İzinli ASCII dışı semboller | `tools/content.py::EN_ALLOWED_NON_ASCII` |
| Tasarım terimi → İngilizce terim | `tools/content.py::GLOSSARY` |
| Dil doğrulaması (export) | `tools/export_json.py::§1)` |
| Dil denetimi (crosscheck) | `tools/crosscheck.py::§5)` · `tools/crosscheck.py::bad_chars` |
| Düşman HP/hasar eğrisi | `tools/sim.py::hp_base` · `tools/sim.py::dmg_base` · `tools/sim.py::enemy_floor` |
| Mouse tıklaması, büyü, tek hedef / alan | `tools/sim.py::compute_power` · `game/scenes/realm/world_view.gd::_unhandled_input` · `game/autoload/run_manager.gd::click` · `game/autoload/run_manager.gd::_mouse_tick` · `game/autoload/run_manager.gd::_cast` · `game/autoload/run_manager.gd::_bolt_tick` · `game/autoload/run_manager.gd::_land` · `game/autoload/run_manager.gd::mouse_single` · `game/scripts/combat/combat_sim.gd::pick` · `game/scripts/combat/combat_sim.gd::hit_radius` · `game/scripts/combat/combat_sim.gd::in_radius` |
| Şeritler, Sürü dağılımı, kalabalık sırası | `game/scripts/combat/combat_sim.gd::add_floor` · `game/scripts/combat/combat_sim.gd::advance` · `game/scripts/combat/combat_sim.gd::_place` · `game/scripts/combat/combat_sim.gd::map_lanes` · `game/scripts/combat/combat_sim.gd::lanes_for` · `game/scripts/combat/combat_sim.gd::lane_count` · `game/scripts/combat/combat_sim.gd::lane_y` · `game/scripts/combat/combat_sim.gd::pos_of` |
| Kamera (uzaklaşan görüş) | `game/scenes/realm/world_view.gd::_update_camera` · `game/scenes/realm/world_view.gd::zoom_for` · `game/scenes/realm/world_view.gd::view_rect` · `game/scripts/combat/combat_sim.gd::pos_of` |
| Büyü ve vuruş patlaması (çizim; imleçte işaret yok) | `game/scenes/realm/world_view.gd::_draw_spells` · `game/scenes/realm/world_view.gd::_on_strike` |
| Elle vuruş (serbest tıklama), Auto-Strike hızı, sağ tık anahtarı | `tools/sim.py::mouse_rate` · `tools/sim.py::auto_strike_rate` · `game/autoload/run_manager.gd::click` · `game/autoload/run_manager.gd::_mouse_tick` · `game/autoload/run_manager.gd::toggle_auto_strike` · `game/scripts/systems/formulas.gd::auto_strike_rate` · `game/scenes/realm/world_view.gd::_unhandled_input` |
| Majimon / LunaMon / canavar animasyon üretimi (PixelLab Character) | `tools/art_import.py::char_plan` · `tools/art_import.py::enemy_plan` · `tools/art_import.py::char_ref` · `tools/art_import.py::chars_create` · `tools/art_import.py::chars_animate` · `tools/art_import.py::characters` |
| Tıklayınca kapanan bildirimler | `game/ui/theme/ui_theme.gd::click_to_close` · `game/scenes/ui/achievement_toast.gd::_dismiss` · `game/scenes/ui/hud.gd::_build_notice` |
| Başarım bildiriminin yeri (hiçbir düğme, kart ya da yazıyı örtmez; alttan yukarı, ortadan dışa ilk boş yer; sığmazsa açıklamasız kısa kart) | `game/scenes/ui/achievement_toast.gd::fit` · `game/scenes/ui/achievement_toast.gd::spot` · `game/scenes/ui/achievement_toast.gd::taken` |
| Vuruş ve skill efektleri (üretim, sinyal, çizim) | `tools/art_import.py::vfx_fetch` · `tools/art_import.py::vfx` · `game/scripts/combat/army.gd::_attack` · `game/scenes/realm/world_view.gd::_on_hit_fx` · `game/scenes/realm/world_view.gd::_fx_busy` · `game/scenes/realm/world_view.gd::_tick_fx` · `game/scenes/realm/world_view.gd::_draw_fx` · `game/scripts/systems/visuals.gd::fx_spec` · `game/scripts/systems/visuals.gd::fx_scale` · `game/scripts/systems/visuals.gd::draw_fx` |
| Ordunun sahnedeki dizilişi (sınıf başına tek gövde, sabit yuva) | `game/scenes/realm/world_view.gd::_sync_army` · `game/scenes/realm/world_view.gd::_draw_army` · `game/scenes/realm/world_view.gd::_slot_pos` · `game/scenes/realm/world_view.gd::_on_shot` |
| DPS metre (kim ne kadar hasar veriyor) | `game/scripts/systems/damage_meter.gd::add` · `game/scripts/systems/damage_meter.gd::rows` · `game/scripts/combat/combat_sim.gd::hit` · `game/scripts/combat/combat_sim.gd::_dot_damage` · `game/scenes/ui/dps_meter.gd::toggle` · `game/scenes/ui/dps_meter.gd::_draw` |
| Node karosu durumları (alınabilir / coin yetmiyor / fullenmiş / kilitli / seçili) | `game/scenes/ui/node_tree_screen.gd::look` · `game/scenes/ui/node_tree_screen.gd::_refresh` · `game/scenes/ui/node_tree_screen.gd::_make_tile` · `game/scenes/ui/node_tree_screen.gd::_draw_level_bar` · `game/scenes/ui/node_tree_screen.gd::_legend` · `game/scenes/ui/node_tree_screen.gd::_build_links_layer` · `game/scenes/ui/node_tree_screen.gd::_draw_links` · `game/scenes/ui/node_tree_screen.gd::_whole_tree_zoom` |
| Atmosfer partikülü, yer gölgesi | `game/scripts/systems/atmosphere.gd::set_region` · `game/scripts/systems/atmosphere.gd::tick` · `game/scripts/systems/atmosphere.gd::draw` · `game/scripts/systems/visuals.gd::draw_shadow` · `game/scenes/realm/world_view.gd::_draw_shadows` · `tools/art_import.py::fx` |
| Majimon / LunaMon / canavar animasyonu (sayfa, klip seçimi, çizim, ölüm) | `tools/art_import.py::unit_anims` · `game/scripts/systems/unit_anim.gd::tick` · `game/scripts/systems/unit_anim.gd::play` · `game/scripts/systems/unit_anim.gd::enemy_pose` · `game/scripts/systems/visuals.gd::unit_sheet` · `game/scripts/systems/visuals.gd::draw_unit` · `game/scripts/systems/visuals.gd::drop_unit_sheets` · `game/scenes/realm/world_view.gd::_tick_units` · `game/scenes/realm/world_view.gd::_on_enemy_fell` · `game/scenes/realm/world_view.gd::_on_shot` |
| Majimon yeteneğinin uçuşu ve canavar vuruş efekti (MC Round 27) | `game/scripts/combat/army.gd::_land_skills` · `game/scripts/combat/army.gd::_resolve_skill` · `game/scenes/realm/world_view.gd::_on_skill_cast` · `game/scenes/realm/world_view.gd::_draw_casts` · `game/scenes/realm/world_view.gd::_on_enemy_struck` · `game/scenes/realm/world_view.gd::_draw_strikes` · `tools/art_import.py::walk_reverse` · `tools/art_import.py::scrub_effects` |
| Ana karakterin aldığı vuruşun görünmesi (Round 56 A: Arka Sıra atışı varınca vurur, "-N", dalga / ışın) | `game/scripts/combat/combat_sim.gd::enemy_attacks` · `game/scripts/combat/combat_sim.gd::_land_shots` · `game/scripts/combat/boss_ai.gd::_hit` · `game/autoload/run_manager.gd::_hero_tick` · `game/scenes/realm/world_view.gd::_on_hero_hit` · `game/scenes/realm/world_view.gd::_on_enemy_struck` · `game/scenes/realm/world_view.gd::_draw_boss_kit` · `game/scripts/systems/hero_anim.gd::hurt` |
| Boss'un sakin açılışı ve Öfke'ye girişi (Round 56 B) | `tools/sim.py::boss_calm_s` · `tools/sim.py::boss_hands` · `game/scripts/systems/formulas.gd::boss_calm_s` · `game/scripts/combat/boss_ai.gd::tick` · `game/autoload/run_manager.gd::_charge_tick` · `game/autoload/run_manager.gd::boss_enraged` · `game/scenes/realm/world_view.gd::_on_boss_rage` |
| Normal katların tehdidi (Round 56 C: tehdit rampası, geç Act 1 Stamina çarpanı, Act 1 Boss can çarpanı, Overrun yalnızca Rekor Boss'a kadar) | `tools/sim.py::threat` · `tools/sim.py::stamina_late_mult` · `tools/sim.py::boss_hp_region` · `game/scripts/systems/formulas.gd::threat` · `game/scripts/systems/formulas.gd::stamina_late_mult` · `game/scripts/systems/formulas.gd::boss_hp_region` · `game/scripts/combat/combat_sim.gd::add_floor` · `game/autoload/run_manager.gd::_try_overrun` |
| Alım sırasına göre Node fiyatı (Round 56 D: Unlock NodeCoin ücreti, Passive / Affinity / Evolved Start yuva fiyatı, ödenenin iadesi, eski kayıt) | `tools/content.py::apply_slots` · `tools/content.py::node_slot` · `tools/sim.py::class_slot` · `tools/sim.py::node_slot_cost` · `tools/sim.py::node_level_cost` · `tools/sim.py::node_nc_fee` · `tools/sim.py::buy_mc_nodes` · `game/scripts/systems/formulas.gd::class_slot` · `game/scripts/systems/formulas.gd::node_slot_cost` · `game/autoload/profile.gd::node_level_cost` · `game/autoload/profile.gd::node_next_fee` · `game/autoload/profile.gd::node_refund` · `game/autoload/profile.gd::respec` · `game/autoload/profile.gd::fill_template` · `game/autoload/save_manager.gd::_to_v2` · `game/scenes/ui/node_tree_screen.gd::link_points` · `game/scenes/ui/node_tree_screen.gd::_cost_text` |
| Ana karakter animasyonu (klip seçimi, çizim) | `game/scripts/systems/hero_anim.gd::tick` · `game/scripts/systems/hero_anim.gd::end_clip` · `game/scripts/systems/visuals.gd::draw_hero` · `game/scripts/systems/visuals.gd::hero_frame` · `game/scenes/realm/world_view.gd::pace_target` · `game/scenes/realm/world_view.gd::_on_hero_hp` · `tools/art_import.py::hero_anims` |
| Run bitiş yazısı ve esi | `tools/content.py::PARAMS` · `game/scenes/ui/run_end_banner.gd::_draw` · `game/scenes/ui/run_end_banner.gd::skip` · `game/scenes/realm/realm.gd::show_run_end` · `game/scenes/main.gd::_on_run_ended` · `game/scenes/main.gd::_after_run_end` |
| Revive esi | `tools/content.py::PARAMS` · `game/autoload/run_manager.gd::begin_intro` · `game/scenes/main.gd::revive` |
| Oyun imleci | `game/scenes/main.gd::_apply_cursor` · `game/scripts/systems/visuals.gd::CURSOR_TIP` |
| Node'da çift tıklama | `game/scenes/ui/node_tree_screen.gd::_on_tile_input` · `game/autoload/profile.gd::buy_node` |
| Hero canı, öfke (Godot) | `tools/sim.py::fight` · `tools/sim.py::compute_power` · `game/autoload/run_manager.gd::_hero_tick` · `game/autoload/run_manager.gd::_hero_tick` · `game/autoload/run_manager.gd::rage_mult` · `game/autoload/run_manager.gd::regen_per_s` · `game/autoload/run_manager.gd::damage_reduction` |
| Boss HP ve coin çarpanı | `tools/sim.py::boss_hp` · `tools/sim.py::boss_coin_mult` |
| MonCoin/NodeCoin düşümü | `tools/sim.py::moncoin_base` · `tools/sim.py::nodecoin_base` · `tools/sim.py::floor_coin_units` |
| Auto-Pick Cards Node'u ve Realm Auto şeridi | `tools/content.py::NODES` · `tools/sim.py::pick_card_auto` · `tools/sim.py::grant_card_pick` · `tools/sim.py::do_run` · `game/autoload/run_manager.gd::auto_pick_cards` · `game/scripts/systems/card_offer.gd::auto_pick` · `game/scenes/ui/right_panel.gd::_build_auto_strip` |
| Kart hakkı (her 10 kat), Select Card, seçim, Double Card, Reroll | `tools/content.py::PARAMS` · `tools/sim.py::do_run` · `tools/sim.py::grant_card_pick` · `game/autoload/run_manager.gd::card_offer` · `game/autoload/run_manager.gd::pick_card` · `game/autoload/run_manager.gd::reroll_cards` · `game/scenes/ui/card_picker.gd::_show` · `game/scenes/ui/hud.gd::_build_select_card` · `game/scenes/realm/realm.gd::open_cards` |
| Kart mekanikleri (gerçek etki; sim simvalue) | `tools/content.py::CARDS` · `tools/sim.py::build_stats` · `game/scripts/combat/combat_sim.gd::cond_mult` · `game/scripts/combat/combat_sim.gd::spread_burn` · `game/scripts/combat/army.gd::card_fx` · `game/autoload/run_manager.gd::_card_mods` · `game/autoload/run_manager.gd::_chain_strike` · `game/autoload/run_manager.gd::_card_tick` |
| Region Boss kiti (yetenekler, hasar bütçesi, Phase 2, mermiler) | `tools/content.py::BOSS_ABILITIES` · `tools/sim.py::fight` · `game/scripts/combat/boss_ai.gd::tick` · `game/scripts/combat/boss_ai.gd::_use` · `game/scripts/combat/boss_ai.gd::budget` · `game/scripts/combat/boss_ai.gd::mouse_hit` · `game/autoload/run_manager.gd::_boss_kit_tick` |
| Momentum Climb (Rekor Boss, başlangıç katı, Cruise, Boss Pass) | `tools/sim.py::Profile.record_boss` · `tools/sim.py::top_start_floor` · `tools/sim.py::overrun` · `tools/sim.py::head_start_moncoin` · `tools/sim.py::resolve_after_run` · `tools/sim.py::army_total_dps` · `tools/sim.py::trail_count` · `tools/sim.py::trail_coin_scale` · `tools/sim.py::do_run` |
| Boss'un yüklü saldırısı ve zayıf nokta | `tools/sim.py::with_hands` · `game/autoload/run_manager.gd::_charge_tick` · `game/autoload/run_manager.gd::_break_charge` · `game/scenes/realm/world_view.gd::_draw_hands` |
| Tüccar (Merchant) ve malları | `tools/content.py::WARES` · `tools/sim.py::shop_floor` · `tools/sim.py::ware_price` · `game/autoload/run_manager.gd::_merchant_visit` · `game/autoload/run_manager.gd::_open_offer` · `game/scripts/systems/spending.gd::buy_ware` · `game/scenes/ui/hud.gd::_build_shop_button` |
| Skill Mastery satırı | `tools/sim.py::skill_mastery_mult` · `tools/sim.py::upgrade_cost` · `game/scripts/systems/spending.gd::level_cap` · `game/scripts/systems/spending.gd::growth` · `game/scripts/combat/army.gd::form_list` |
| Node kuralları: dışlama, sınıf bağı, sınıf sayısı, Rebirth mührü | `tools/content.py::N` · `tools/sim.py::node_available` · `tools/sim.py::node_parent_ok` · `tools/sim.py::build_stats` · `game/autoload/profile.gd::node_parent_ok` · `game/scenes/ui/node_tree_screen.gd::_parent_text` · `game/autoload/profile.gd::node_barred_by` · `game/autoload/profile.gd::can_buy_node` · `game/autoload/stat_system.gd::rebuild` · `game/scenes/ui/node_tree_screen.gd::_block_text` |
| Node fiyat eğrisini ileri katlarda germek | `tools/content.py::node_cost_log10` |
| Node simgesi seç / değiştir, yeni simge ekle | `tools/content.py::node_icon` · `tools/art_import.py::icons` · `game/scripts/systems/visuals.gd::icon` · `game/ui/ui_icon.gd::_draw_art` |
| Sandık animasyonu (düşüş, bekleme, açılış, coin saçılması) | `game/scenes/realm/world_view.gd::_draw_chest` · `game/scenes/realm/world_view.gd::_draw_chest_open` · `game/scenes/realm/world_view.gd::_on_chest_opened` |
| Sınıfa göre Power fiyatı (price × pricestep) | `tools/sim.py::class_power_cost` · `tools/content.py::CLASSES` · `game/scripts/systems/spending.gd::base_cost` |
| Node seviye merdiveni, basamak fiyatı (üst basamak alt basamağın son iki seviyesi arasında), seviye sayısı | `tools/content.py::apply_ladders` · `tools/content.py::ladder_ratio` · `tools/content.py::chain_parent` · `tools/content.py::apply_relevel` |
| Sandık | `tools/sim.py::chest_bonus` · `game/autoload/run_manager.gd::_drop_chest` · `game/autoload/run_manager.gd::_open_chest` · `game/scenes/realm/world_view.gd::_draw_chest` |
| Otomatik alım en ucuzdan, sınırsız | `tools/sim.py::spend` · `game/scripts/systems/spending.gd::auto_spend` · `game/scripts/systems/spending.gd::_buy_loop` · `game/scenes/ui/right_panel.gd::_refresh_auto` |
| Stamina (run saati, bölge tüketimi, dolum, Endurance Node'ları) | `tools/sim.py::stamina_drain` · `tools/sim.py::max_stamina` · `tools/sim.py::do_run` · `tools/calibrate.py::stamina_need` · `game/autoload/run_manager.gd::_stamina_tick` · `game/autoload/run_manager.gd::refresh_max_stamina` · `game/scenes/ui/hud.gd::_update_stamina` |
| Tam Sayı Kuralı (vuruş, düşüm, havuz, fiyat) | `tools/sim.py::roll_int` · `tools/sim.py::round_coin` · `tools/sim.py::round_stat` · `game/scripts/combat/combat_sim.gd::whole` · `game/scripts/combat/combat_sim.gd::_dot_damage` · `game/autoload/run_manager.gd::_heal` |
| Node fiyat dayanakları ve hedef katlar (kalibrasyon) | `tools/calibrate.py::fit_anchors` · `tools/calibrate.py::run_income` |
| LunaMon (savaş dışı yoldaş, yer tutucu) | `game/scripts/systems/visuals.gd::draw_lunamon` |
| Upgrade eğrisi, fiyatı ve tavanı | `tools/sim.py::upg_dmg_mult` · `tools/sim.py::upg_hp_mult` · `tools/sim.py::upg_passive_mult` · `tools/sim.py::upgrade_cost` · `tools/sim.py::upgrade_cap` · `game/scripts/systems/spending.gd::level_cap` · `game/scripts/systems/spending.gd::at_cap` · `game/scripts/systems/spending.gd::amount` |
| Tek MajiMon (birim eşdeğeri), Evolve (tek alım, Evolved satır, tavan + 20), Evolved Start | `tools/sim.py::class_units` · `tools/sim.py::evolved_units` · `tools/sim.py::evolve_row_mult` · `tools/sim.py::evolve_cost` · `tools/sim.py::start_army` · `tools/sim.py::spend` · `game/autoload/run_manager.gd::start_army` · `game/scripts/systems/formulas.gd::evolved_units` · `game/scripts/systems/spending.gd::evolve_price` · `game/scripts/systems/spending.gd::evolve` · `game/scripts/systems/spending.gd::line_cap` · `game/scenes/ui/right_panel.gd::_refresh_card` · `game/scenes/ui/right_panel.gd::_refresh_rows` |
| Stat birleştirme ve pasifler | `tools/sim.py::Stats` · `tools/sim.py::is_pct` · `tools/sim.py::build_stats` · `game/autoload/stat_system.gd::rebuild` · `game/autoload/stat_system.gd::_add_passives` |
| Ordu gücü ve kritik | `tools/sim.py::compute_power` · `tools/sim.py::crit_factor` · `game/scripts/combat/army.gd::form_list` · `game/scripts/combat/army.gd::expected` |
| Ordu saldırısı, hedefleme, element etkileri, yetenek patlamaları | `tools/sim.py::fight` · `tools/sim.py::compute_power` · `tools/sim.py::with_hands` · `game/scripts/combat/combat_sim.gd::active` · `game/scripts/combat/combat_sim.gd::pos_of` · `game/scripts/combat/army.gd::tick` · `game/scripts/combat/army.gd::_attack` · `game/scripts/combat/army.gd::volley_shares` · `game/scripts/combat/army.gd::_on_hit` · `game/scripts/combat/combat_sim.gd::control` · `game/scripts/combat/combat_sim.gd::status_tick` |
| Kat akışı (yuvalar, kalabalık gruplar, harita kapasitesi, doğuş mesafesi, harita hızı; dalga yok) | `tools/sim.py::make_floor` · `tools/sim.py::floor_slots` · `tools/sim.py::group_size` · `tools/sim.py::slot_spawn_s` · `tools/sim.py::map_speed_mult` · `tools/sim.py::map_cap` · `tools/sim.py::map_spawn_distance` · `tools/sim.py::fight` · `game/scripts/combat/combat_sim.gd::add_floor` · `game/scripts/combat/combat_sim.gd::advance` · `game/scripts/systems/formulas.gd::group_size` · `game/scripts/systems/formulas.gd::slot_spawn_s` · `game/scripts/systems/formulas.gd::map_speed_mult` · `game/autoload/run_manager.gd::_start_fight` · `game/autoload/run_manager.gd::_on_floor_fight_cleared` · `game/autoload/run_manager.gd::creatures_left` |
| Haritaya göre sabit kamera | `game/scenes/realm/world_view.gd::map_zoom` · `game/scenes/realm/world_view.gd::lowest_zoom` · `game/scenes/realm/world_view.gd::_update_camera` |
| Savaş adımı (kat/Boss, öfke, ölüm) | `tools/sim.py::fight` |
| Otomatik harcama (Auto-Upgrade) | `tools/sim.py::spend` · `game/scripts/systems/spending.gd::auto_spend` · `game/scripts/systems/spending.gd::_buy_loop` · `game/scripts/systems/spending.gd::evolve` |
| Fusion tarifi (tek alım), Fusion Power satırı, otomatik sıra, form ağırlığı | `tools/sim.py::next_fusion` · `tools/sim.py::fusion_cost` · `tools/sim.py::fusion_power_cost` · `tools/sim.py::fusion_units` · `tools/sim.py::form_weight` · `game/scripts/systems/fusion_table.gd::fuse` · `game/scripts/systems/fusion_table.gd::fee` · `game/scripts/systems/fusion_table.gd::auto_choice` · `game/scripts/systems/spending.gd::fusion_lines` · `game/scripts/systems/formulas.gd::fusion_cost` · `game/scripts/systems/formulas.gd::fusion_power_cost` · `game/scripts/systems/run_state.gd::form_weight` |
| Fusion gücü ve element vuruşları | `tools/sim.py::compute_power` · `game/scripts/combat/army.gd::_fusion_form` · `game/scripts/combat/army.gd::_element_hit` · `game/scripts/combat/army.gd::_element_skill` |
| Fusion Reserve kumbarası, Excluded Classes | `game/autoload/run_manager.gd::_pay` · `game/scripts/systems/spending.gd::spendable` · `game/scripts/systems/spending.gd::_buy_loop` · `game/autoload/profile.gd::toggle_exclude` |
| Fusion sekmesi (masa, koleksiyon, favoriler) | `game/scenes/ui/fusion_page.gd::refresh` · `game/autoload/profile.gd::discover_fusion` · `game/autoload/profile.gd::toggle_favorite` |
| Rebirth (sıfırlama, Remembered Path, RC) ve RC ağacı | `tools/sim.py::do_rebirth` · `tools/sim.py::remembered_path_floor` · `tools/sim.py::boss_mutatecoin` · `game/autoload/profile.gd::do_rebirth` · `game/autoload/profile.gd::rebirth_ready` · `game/autoload/profile.gd::can_buy_rb` · `game/autoload/profile.gd::buy_rb` · `game/autoload/profile.gd::take_relic` · `game/scenes/ui/rebirth_screen.gd::_layout` |
| Endless: Ascension yükü, Endless RC eşikleri, F999, esneyen tavanlar | `tools/sim.py::endless_rc_gain` · `tools/sim.py::asc_charge` · `tools/sim.py::endless_cap_bonus` · `tools/sim.py::do_run` · `tools/sim.py::finish_run` · `game/autoload/run_manager.gd::_on_boss_killed` · `game/autoload/run_manager.gd::_boss_pass` · `game/autoload/run_manager.gd::_end` · `game/autoload/run_manager.gd::damage_reduction` · `game/autoload/run_manager.gd::regen_per_s` · `game/scripts/systems/spending.gd::level_cap` · `game/scripts/systems/formulas.gd::enemy_floor` |
| Ascension ekranı, Endless düğmesi, Eternal paleti | `game/scenes/ui/ascension_screen.gd::_build_progress` · `game/scenes/ui/ascension_screen.gd::_build_thresholds` · `game/scenes/main.gd::show_ascension` · `game/scripts/systems/visuals.gd::region_color` |
| Test profilleri (sim oyuncusundan: Act 1 F50, Act 1 F90 / F100 kapısı, Rebirth 1 başı, Act 2 sınırı (Rekor ≥ F150, Rebirth'ten önce; o an yoksa Act 2'deki en yüksek Rebirth anı, 12 Aralık 2026 (5)), Crown / F201; R0 profilleri Rebirth aynı run'da olursa Rebirth'ten hemen önceki anda alınır ve Rekor hedef Boss'ta kesilir (tools/simreport.py::devsnapshot cap, 12 Aralık 2026 (6)); tools/simreport.py::devprofiles) | `tools/sim_report.py::_dev_snapshot` · `tools/sim_report.py::dev_profiles` · `game/scripts/systems/dev_saves.gd::apply` · `game/scripts/systems/dev_saves.gd::climb_nodecoin` |
| Başarımlar: koşullar, açılma, bildirim, Steam, Achievements ekranı | `tools/content.py::ACHIEVEMENTS` · `tools/content.py::GAME_ACHIEVEMENTS` · `game/scripts/systems/achievement_system.gd::met` · `game/scripts/systems/achievement_system.gd::counter` · `game/scripts/systems/achievement_system.gd::unlock_new` · `game/autoload/steam_bridge.gd::queue_check` · `game/autoload/steam_bridge.gd::sync_all` · `game/scenes/ui/achievement_toast.gd::_next` · `game/scenes/ui/achievements_screen.gd::_fill` · `game/scripts/systems/achievement_system.gd::revealed` · `game/scripts/systems/achievement_system.gd::progress` |
| Geliştirici menüsü (F12) | `game/scenes/ui/dev_menu.gd::_ready` · `game/scenes/ui/dev_menu.gd::_load` · `game/scenes/main.gd::toggle_dev_menu` |
| Kapı / Crown ekran akışı, ara sahneler | `game/scenes/main.gd::_on_run_ended` · `game/scenes/main.gd::_play_cutscene` · `game/scenes/main.gd::show_rebirth` · `game/autoload/run_manager.gd::_on_boss_killed` |
| Auto-Node Architect (şablonu doldurma) | `game/autoload/profile.gd::fill_template` · `game/autoload/run_manager.gd::_end` |
| Kart teklifi | `tools/sim.py::rarity_weights` · `tools/sim.py::card_eligible` · `tools/sim.py::make_offer` · `game/scripts/systems/card_offer.gd::rarity_weights` · `game/scripts/systems/card_offer.gd::eligible` · `game/scripts/systems/card_offer.gd::generate` |
| Run akışı ve run sonu | `tools/sim.py::do_run` · `tools/sim.py::finish_run` |
| Rebirth basamağı, biriken haklar, son kat | `tools/sim.py::Profile.gate_floor` · `tools/sim.py::Profile.max_floor` · `tools/sim.py::rebirth_rights` · `tools/sim.py::grant_rebirth_steps` · `tools/sim.py::do_rebirth` · `game/scripts/systems/formulas.gd::gate_floor` · `game/scripts/systems/formulas.gd::max_floor` · `game/scripts/systems/formulas.gd::rebirth_rights` · `game/autoload/profile.gd::rebirth_rights` · `game/autoload/profile.gd::grant_rebirth_steps` · `game/autoload/profile.gd::do_rebirth` |
| Node satın alınabilirlik (seviye, mühür, üst Node) | `tools/sim.py::node_available` |
| Sınıf/Evolve/pasif kilidi | `tools/sim.py::class_unlocked` · `tools/sim.py::evolve_unlocked` · `tools/sim.py::passive_active` · `game/autoload/profile.gd::class_unlocked` · `game/autoload/profile.gd::evolve_unlocked` · `game/autoload/profile.gd::passive_active` |
| Sağ panel (Upgrade satırları, MajiMon sekmesi) | `game/scenes/ui/right_panel.gd::_sync_upgrade_rows` · `game/scenes/ui/right_panel.gd::_make_card` |
| Upgrade satırının genişliği (ayrıntı metni satırı genişletmez; uzun ad küçük yazıyla sığar) | `game/scenes/ui/right_panel.gd::_make_row` · `game/scenes/ui/right_panel.gd::name_room` · `game/scenes/ui/right_panel.gd::name_size` |
| Kayıt (atomik yazma, .bak, göç, profil yuvaları, kayıt silme) | `game/autoload/save_manager.gd::write_slot` · `game/autoload/save_manager.gd::delete_slot` · `game/scenes/main.gd::_delete_profile` · `game/scenes/ui/main_menu.gd::_delete_button` · `game/autoload/save_manager.gd::read_slot` · `game/autoload/save_manager.gd::migrate` · `game/autoload/save_manager.gd::load_slot` · `game/autoload/save_manager.gd::request_save` · `game/autoload/profile.gd::to_dict` · `game/autoload/profile.gd::from_dict` |
| Test tıklayıcısı (F10, [ / ], F11, insan hızında tıklama, yalnızca debug) | `game/autoload/test_clicker.gd::tick` · `game/autoload/test_clicker.gd::target` · `game/autoload/test_clicker.gd::_send` · `game/autoload/test_clicker.gd::set_on` · `game/autoload/test_clicker.gd::step_rate` · `game/autoload/test_clicker.gd::next_rate` · `game/autoload/telemetry.gd::_on_test_clicker` · `game/scenes/realm/world_view.gd::_unhandled_input` |
| Tester köprüsü (dış tester: saat tutma, advance, observe, olaylar, el modeli, eylemler, arayüz katmanı; yalnızca debug) | `game/autoload/test_bridge.gd::_run` · `game/autoload/test_bridge.gd::_start_advance` · `game/autoload/test_bridge.gd::_finish_advance` · `game/autoload/test_bridge.gd::_blocked` · `game/autoload/test_bridge.gd::observe` · `game/autoload/test_bridge.gd::_event` · `game/autoload/test_bridge.gd::_act` · `game/autoload/test_bridge.gd::_hold` · `game/autoload/test_bridge.gd::_hand_tick` · `game/autoload/test_bridge.gd::_set_hands` · `game/autoload/test_bridge.gd::_condition` · `game/autoload/test_bridge.gd::_panel` · `game/autoload/test_bridge.gd::_node_tree` · `game/autoload/test_bridge.gd::_clickable` · `game/autoload/test_bridge.gd::_ui` · `game/autoload/test_bridge.gd::_ui_click` · `game/autoload/test_bridge.gd::_ui_key` · `game/autoload/test_bridge.gd::_screenshot` · `game/autoload/test_bridge.gd::_settle` · `game/autoload/test_bridge.gd::_brief_state` · `tools/tester_mcp.py::handle` · `tools/tester_mcp.py::call` · `tools/tester_mcp.py::launch` · `tools/tester_mcp.py::send` |
| Denge günlüğü (oturum CSV'si, run özeti, F9 yolu) | `game/autoload/telemetry.gd::_start` · `game/autoload/telemetry.gd::_log` · `game/autoload/telemetry.gd::_write_summary` · `game/autoload/telemetry.gd::_killer` · `game/autoload/telemetry.gd::_show_path` · `game/autoload/run_manager.gd::_pay` · `game/autoload/profile.gd::buy_node` |
| Kat başından devam, NC koruması, kart hakkı tekrarı, eski kayıttaki orduyu tek MajiMon kuralına uydurma (Round 49) | `game/autoload/run_manager.gd::resume` · `game/autoload/run_manager.gd::fix_old_army` · `game/autoload/run_manager.gd::save_dict` · `game/autoload/run_manager.gd::_begin_floor` · `game/autoload/run_manager.gd::_pay` · `game/scripts/systems/run_state.gd::pack` · `game/scripts/systems/run_state.gd::unpack` |
| Node şablonları (5 yuva, respec + en ucuzdan yeniden alım) | `game/autoload/profile.gd::save_template` · `game/autoload/profile.gd::apply_template` · `game/scenes/ui/node_tree_screen.gd::_build_templates` |
| Kılavuzlar (oyunu durdurur, yeri gösterir; ui.guide.) | `game/scripts/systems/guide.gd::due` · `game/scripts/systems/guide.gd::done` · `game/scenes/ui/guide_layer.gd::_layout` · `game/scenes/realm/realm.gd::_guide_tick` · `game/scenes/realm/realm.gd::guide_rect` · `game/scenes/ui/right_panel.gd::guide_rect` · `game/scenes/ui/hud.gd::guide_rect` |
| FTUE ipuçları (ui.hint., profil başına bir kez, oyunu durdurmaz) | `game/autoload/profile.gd::hint_once` · `game/scenes/ui/hint_bubble.gd::show_once` · `game/scenes/ui/hud.gd::_ftue` |
| Ayarlar ekranı, tuş atama, ayarların uygulanması | `game/scenes/ui/settings_screen.gd::_build` · `game/scenes/ui/settings_screen.gd::_input` · `game/scripts/systems/game_settings.gd::apply_all` · `game/scripts/systems/game_settings.gd::rebind` · `game/scripts/systems/game_settings.gd::pressed` · `game/scenes/main.gd::open_settings` |
| Oyun menüsü (Esc), menü düğmesi, "Back to <ekran>", Ana Menü Continue | `game/scenes/main.gd::esc_action` · `game/scenes/main.gd::open_menu` · `game/scenes/main.gd::close_menu` · `game/scenes/main.gd::_set_screen` · `game/ui/theme/ui_theme.gd::menu_button` · `game/scripts/systems/pause_menu_text.gd::back` · `game/scenes/ui/pause_menu.gd::_ready` · `game/scenes/ui/node_tree_screen.gd::_build_top_bar` · `game/scenes/ui/main_menu.gd::_ready` |
| Sağ panel sekme çubuğu, bekleyen alım noktası, alım parlaması | `game/scenes/ui/right_panel.gd::_build_tabs` · `game/scenes/ui/right_panel.gd::_style_tabs` · `game/scenes/ui/right_panel.gd::tab_waiting` · `game/scenes/ui/right_panel.gd::_flash` |
| HUD Retreat (iki tıklama) | `game/scenes/ui/hud.gd::_on_retreat_pressed` |
| Pause katmanı ve menüye dönüş | `game/scenes/ui/pause_menu.gd::_ready` · `game/scenes/realm/realm.gd::_process` · `game/scenes/main.gd::quit_to_menu` · `game/autoload/run_manager.gd::suspend` |
| Ana Menü: Continue, profil seçici, kahraman adı | `game/scenes/ui/main_menu.gd::_build_slots` · `game/scenes/main.gd::revive` · `game/scenes/main.gd::_select_profile` |
| Armor payı (katın vuruşuna göre) | `tools/sim.py::armor_reduction` · `tools/sim.py::floor_hit` · `tools/sim.py::compute_power` · `game/scripts/systems/formulas.gd::armor_reduction` · `game/autoload/run_manager.gd::floor_hit` · `game/autoload/run_manager.gd::damage_reduction` · `game/autoload/run_manager.gd::taken_reduction` |
| Majimon yetenek alanı (şekil, nişan, ayrı vuruşlar, çizim) | `tools/sim.py::compute_power` · `game/scripts/combat/army.gd::_attack` · `game/scripts/combat/army.gd::_aim` · `game/scripts/combat/army.gd::area_targets` · `game/scripts/combat/army.gd::in_area` · `game/scripts/combat/combat_sim.gd::area_scale` · `game/scenes/realm/world_view.gd::_draw_skill_areas` |
| İlk kesime dek yumuşak vuruş; run'ın ilk tüccarı | `tools/sim.py::fight` · `tools/sim.py::do_run` · `game/autoload/run_manager.gd::first_kill_soft` · `game/autoload/run_manager.gd::_merchant_visit` |
| Run Yorgunluğu, bölge başı rampası, Geç Yorgunluk rozeti, yoğun katlar (kat iadesi ve kese Round 47'de kalktı) | `tools/sim.py::run_fatigue_mult` · `tools/sim.py::group_size` · `tools/sim.py::do_run` · `tools/sim.py::start_ramp` · `game/scripts/systems/formulas.gd::run_fatigue_mult` · `game/scripts/systems/formulas.gd::late_fatigue_mult` · `game/scripts/systems/formulas.gd::group_size` · `game/autoload/run_manager.gd::_on_boss_killed` · `game/autoload/run_manager.gd::stamina_drain_per_s` · `game/autoload/stat_system.gd::rebuild` · `game/scenes/ui/hud.gd::_update_zone` · `game/scenes/ui/hud.gd::_update_fatigue` · `game/scripts/systems/formulas.gd::overrun_window` · `game/scenes/ui/hud.gd::_watch_purchases` · `game/scripts/systems/formulas.gd::start_ramp` · `game/autoload/run_manager.gd::floor_ramp` |
| Kat başına düzgün zorluk (bölge sayacı, sürü, Act 2 basamağı, grup sayısı, tüketim) | `tools/sim.py::region_pos` · `tools/sim.py::horde_members` · `tools/sim.py::horde_size` · `tools/sim.py::act2_steps` · `tools/sim.py::floor_groups` · `tools/sim.py::stamina_drain` · `game/scripts/systems/formulas.gd::region_pos` · `game/scripts/systems/formulas.gd::horde_members` · `game/scripts/systems/formulas.gd::horde_size` · `game/scripts/systems/formulas.gd::act2_steps` · `game/scripts/systems/formulas.gd::floor_groups` · `game/scripts/systems/formulas.gd::stamina_drain` · `game/scripts/combat/combat_sim.gd::add_floor` · `game/scripts/combat/combat_sim.gd::floor_members` |
| Boss iyileşmesi (%25), Max payı (Auto-distribute 17 Aralık 2026'da kalktı) | `tools/sim.py::do_run` · `game/autoload/run_manager.gd::_boss_heal` · `game/scripts/systems/spending.gd::amount` |
| Başlangıç katı (aşılan Boss'un ardındaki bölge; para yalnızca Head Start'tan), atlanan katlar, Revive durağı, Start Floor, Head Start I–III, Auto Floor Start | `tools/sim.py::do_run` · `tools/sim.py::head_start_moncoin` · `tools/sim.py::top_start_floor` · `game/autoload/run_manager.gd::start_run` · `game/autoload/run_manager.gd::max_start_floor` · `game/autoload/run_manager.gd::start_floors` · `game/autoload/run_manager.gd::_skip_floor` · `game/scenes/ui/node_tree_screen.gd::_fill_start_pick` · `game/autoload/run_manager.gd::_enter_prep` · `game/autoload/run_manager.gd::leave_prep` · `game/autoload/run_manager.gd::auto_start_on` · `game/scenes/ui/hud.gd::_build_start_floor` · `game/scenes/ui/node_tree_screen.gd::_build_top_bar` |
| Sürü paketleri (üye canı, üye üye coin, çizim) | `tools/sim.py::horde_size` · `tools/sim.py::horde_hp_mult` · `tools/sim.py::pack_hp_mult` · `game/scripts/combat/combat_sim.gd::add_floor` · `game/scripts/combat/combat_sim.gd::alive_members` · `game/scripts/combat/combat_sim.gd::member_points` · `game/scripts/combat/combat_sim.gd::pack_reach` · `game/autoload/run_manager.gd::_collect_dead` · `game/autoload/run_manager.gd::_pay_members` |
| Element Affinity, Element Kalkanı (Fusion duvarı) | `tools/sim.py::compute_power` · `tools/sim.py::act2_ward` · `game/scripts/combat/army.gd::elem_mult` · `game/scripts/systems/formulas.gd::act2_ward` |
| Ses efekti çalma, kopya sınırı, öncelik, müzik geçişi ve kısma | `game/autoload/audio.gd::play` · `game/autoload/audio.gd::_steal` · `game/autoload/audio.gd::duck` · `game/autoload/audio.gd::wanted_music` · `game/autoload/audio.gd::play_music` · `game/autoload/audio.gd::_connect_events` · `game/scripts/systems/game_settings.gd::ensure_buses` |
| Ses üretimi ve işleme (PixelLab → game/audio) | `tools/audio_import.py::make` · `tools/audio_import.py::fetch` · `tools/audio_import.py::pick` · `tools/audio_import.py::process` · `tools/audio_import.py::trim_mp3_loop` |
| Tam oyun simülasyonu | `tools/sim.py::simulate` · `tools/sim.py::summarize` |
| Simülasyon raporu | `tools/sim_report.py::one` · `tools/sim_report.py::endless_probe` · `tools/sim_report.py::climb_stats` · `tools/sim_report.py::playtest_rows` |
| Oyuncu tipi testi (Node alım alışkanlıkları, alımsız süre) | `tools/playtest.py::play` · `tools/sim.py::pick_node` · `tools/sim.py::buy_nodes` · `tools/sim.py::buy_mc_nodes` · `game/tests/run_tests.gd::_run_playtest` |
| GDD'ye tablo yer tutucusu ekle | `tools/build_gdd.py::TABLES` · `tools/build_gdd.py::fill` |
| GDD bölümlerini birleştir | `tools/build_gdd.py::build_md` |
| GDD sayı biçimi (oyunla aynı) | `tools/build_gdd.py::num` |
| Markdown → Word blokları | `tools/build_gdd.py::md_to_blocks` · `tools/md2docx.js::makeTable` |
| Excel sayfaları | `tools/build_excel.py::SHEETS_DOC` · `tools/build_excel.py::sheet` |
| Excel formül önbelleği | `tools/build_excel.py::inject_cached_values` |
| Excel oyun metinleri sayfası | `tools/build_excel.py::§15)` |
| JSON dosyası ekle | `tools/export_json.py::§2)` · `tools/export_json.py::dump` |
| Test vektörü ekle | `tools/export_json.py::§3)` · `tools/export_json.py::tv` |
| Çapraz kontrol ekle | `tools/crosscheck.py::ok` |
| Yeni görsel ekle (sprite, kart) | `tools/art_import.py::plan` · `tools/art_import.py::upload` · `tools/art_import.py::unzoom` · `tools/art_import.py::fetch` · `tools/art_import.py::process` · `tools/art_import.py::sheet` |
| Dış çizgi düzeltmesi (açık noktaları temizle; oyun + PixelLab hesabı) | `tools/art_outline.py::fix` · `tools/art_outline.py::pick` · `tools/art_outline.py::check` · `tools/art_import.py::outlined` · `tools/art_import.py::outline_color` · `tools/art_import.py::outline_push` · `tools/art_import.py::outline_check` |
| Ana karakterin gözleri (beyaz göz akı, yeşil iris, siyah göz bebeği; tablodan çizim) | `tools/art_hero.py::detect` · `tools/art_hero.py::opening` · `tools/art_hero.py::geometry` · `tools/art_hero.py::redraw` · `tools/art_hero.py::check` · `tools/art_import.py::outlined` · `tools/art_import.py::hero_anims` · `tools/art_import.py::_hero_sources` · `tools/art_import.py::hero_check` |
| Düz ölüm: ölüm klibinden vuruş karelerini at | `tools/art_import.py::death_start` · `tools/art_import.py::death_trim` · `tools/art_import.py::unit_anims` |
| Sprite yönünü ya da kesimini düzelt | `tools/art_import.py::process` · `tools/art_import.py::cutout` |
| Bölge harita katmanları | `tools/art_maps.py::build` · `tools/art_maps.py::seamless_x` · `tools/art_maps.py::detect_bands` · `game/scenes/realm/world_view.gd::_draw_back` · `game/scenes/realm/world_view.gd::_draw_front` · `game/scenes/realm/world_view.gd::_draw_strip` |
| Kart görseli ve yazı kutuları | `tools/art_cards.py::finish` · `game/scenes/ui/card_picker.gd::_picture_card` · `game/scenes/ui/card_picker.gd::_pic_box` |
| Ana karakter animasyon karelerini indir | `tools/art_import.py::characters` |
| PixelLab kütüphanesine kaydet | `tools/art_import.py::library` · `tools/art_import.py::display_name` · `tools/art_import.py::mcp_call` |
| Sprite boyutu, dünya çözünürlüğü | `game/scripts/systems/visuals.gd::SPRITE_H` · `game/scripts/systems/visuals.gd::RENDER_SCALE` · `game/scripts/systems/visuals.gd::draw_sprite` · `game/scripts/systems/visuals.gd::draw_art` |
| Kod haritası (tarayıcılar, referans çözümü) | `tools/build_map.py::scan_python` · `tools/build_map.py::scan_gd` · `tools/build_map.py::resolve_refs` |

## 2. Dosyalar

| Dosya | Görev |
|---|---|
| `tools/analyze.py` | Simulasyon raporu: pacing hedeflerini kontrol eder. Kullanim: python analyze.py [seed ...] |
| `tools/art_cards.py` | Kart gorsellerinin son islemi (GDD 13.1): yazi kutularini bulur, cerceveye gomulu nadirlik yazisini siler. |
| `tools/art_hero.py` | Ana karakterin gozleri (kullanici karari, GDD 13.1 / 18): goz aki BEYAZ, iris YESIL, goz bebegi SIYAH. |
| `tools/art_import.py` | Gorsel hatti: referans gorseller (Majimon Character & Maps/) -> PixelLab -> game/art/. |
| `tools/art_maps.py` | Bolge konsept gorselini (gercek piksele indirilmis hali) oyunun uc harita katmanina boler (GDD 13.1). |
| `tools/art_outline.py` | Dis cizgi duzeltmesi (GDD §13, karar 9 Aralik 2026): PixelLab ciktilarinin cevresinde kalan acik renkli noktalari temiz… |
| `tools/audio_import.py` | Ses hatti (GDD 13.3, TECHNICAL 4.22): tools/audio.json tarifleri -> PixelLab -> tools/audio_raw/ -> game/audio/. |
| `tools/build_excel.py` | build_excel.py — content.py + sim_results.json → "GDD & Balance/Majimon_Balance_v2.0.xlsx" |
| `tools/build_gdd.py` | GDD v2.0 ureticisi. |
| `tools/build_map.py` | build_map.py — Proje haritasi ureticisi: docs/CODE_MAP.md (yalnizca Python standart kutuphanesi). |
| `tools/calibrate.py` | Node seviyelerinin hedef katlarini (tf) GUC KATKISINA gore otomatik dagitir. |
| `tools/content.py` | MAJIMON — TEK VERI KAYNAGI (Single Source of Truth) |
| `tools/crosscheck.py` | crosscheck.py — GDD (md/docx) ↔ Balance Excel ↔ godot_data JSON çapraz denetimi + "oyun yalnızca İngilizce" kuralı. |
| `tools/export_json.py` | export_json.py — content.py → godot_data/*.json (+ test_vectors.json, achievements.json, i18n/strings.csv) |
| `tools/md2docx.js` | tools/md2docx.js — gdd_blocks.json → "GDD & Balance/Majimon_GDD_v2.0.docx" |
| `tools/playtest.py` | Oyuncu tipi testi ("tester" raporu): ayni oyunu farkli Node alim aliskanliklariyla oynatir ve nerede tikandigini olcer. |
| `tools/sim.py` | MAJIMON denge simulatoru (referans uygulama). |
| `tools/sim_report.py` | Dondurulmus dengenin simulasyon raporu -> tools/sim_results.json |
| `tools/tester_mcp.py` | Tester MCP sunucusu: oyunu TestBridge (game/autoload/test_bridge.gd) uzerinden bir MCP istemcisine (Claude) arac olarak… |
| `game/autoload/audio.gd` | extends Node — Sound and music (GDD 13.3, TECHNICAL 4.22). Data: res://audio/index.json (tools/audio_import.py). Sound effects come |
| `game/autoload/event_bus.gd` | extends Node — Global signal hub: game logic emits, UI listens. Holds no state. |
| `game/autoload/game_data.gd` | extends Node — Read-only game data loaded once from res://data/*.json (generated by tools/export_json.py). |
| `game/autoload/profile.gd` | extends Node — Persistent player state (GDD 14.3); the single source of truth outside a run. SaveManager writes it. |
| `game/autoload/rng.gd` | extends Node — The only sources of randomness: combat, card offers and Twin Evolution. |
| `game/autoload/run_manager.gd` | extends Node — Run state machine and fixed-step combat loop (GDD 2.3, 15.4, 15.5). |
| `game/autoload/save_manager.gd` | extends Node — Save files (GDD 14.3): one JSON per profile slot, atomic write (.tmp -> .bak -> .json), .bak fallback, version migratio… |
| `game/autoload/stat_system.gd` | extends Node — Stat aggregation (GDD 3.6 / 15.3): pct stats add within a source and multiply across sources. |
| `game/autoload/steam_bridge.gd` | extends Node — Steamworks wrapper (GDD 14.6): uses GodotSteam when its "Steam" singleton exists and Steam starts; otherwise it is |
| `game/autoload/telemetry.gd` | extends Node — Balance log (test telemetry): one CSV per game session and one summary CSV per run under user://telemetry, each with a |
| `game/autoload/test_bridge.gd` | extends Node — TEST-ONLY bridge for an outside tester (debug builds only; user request 17 Dec 2026): with --test-bridge=<port> and |
| `game/autoload/test_clicker.gd` | extends Node — TEST-ONLY human click simulator (balance testing, debug builds only; user request 12 Dec 2026): F10 turns it on / off, |
| `game/scenes/main.gd` | extends Control — Root scene: switches between Main Menu, Realm, Summary, cutscenes, Node Tree and Rebirth. Esc opens the game menu |
| `game/scenes/main.tscn` | kök: Main (Control) · 1 node · script: res://scenes/main.gd |
| `game/scenes/realm/realm.gd` | extends Control — Realm screen: the world fills the field (left 900 px) under a floating HUD; right purchase panel (380 px). |
| `game/scenes/realm/world_view.gd` | extends Node2D — Draws the world (fills the Realm field): region layers, sprites (or placeholder shapes) and effects; forwards mouse |
| `game/scenes/ui/achievement_toast.gd` | extends CanvasLayer — Achievement toast (GDD 14.6): a card slides in on any screen when an achievement unlocks, at the lowest free spot |
| `game/scenes/ui/achievements_screen.gd` | extends Control — Achievements screen (main menu; GDD 12.1, 21.6): every achievement of the game with its icon, text and progress. |
| `game/scenes/ui/ascension_screen.gd` | extends Control — Eternal Ascension screen (GDD 8, 12.1; UI reference Ascension): Endless level, record, enemy shift, Endless RC |
| `game/scenes/ui/card_picker.gd` | extends Control — Card Pick layer (UI reference 07, GDD 9.1 / 12.1): opened from Select Card over the Realm; the game waits while open. |
| `game/scenes/ui/cutscene.gd` | extends Control — Panel cutscene (Prologue "Realm Collapse", GDD 6.2/11, UI reference): cards revealed one by one; click/Space next, Skip. |
| `game/scenes/ui/dev_menu.gd` | extends CanvasLayer — Developer menu (GDD 12.5, 14.6): F12 in debug builds only. Loads the late-game test profiles, adds currencies and |
| `game/scenes/ui/dps_meter.gd` | extends Control — DPS meter (GDD 12.2): a button on the left edge of the field opens a small list of who deals the damage in this run |
| `game/scenes/ui/fusion_page.gd` | extends Control — Fusion tab of the right panel (GDD 4.5, 5.4, 12.2; UI reference RealmFusion): Fusion Table with Inventory and the |
| `game/scenes/ui/guide_layer.gd` | extends Control — Guide overlay (GDD 12.4): dims the screen except the place the guide points at, shows a bubble with what to do and |
| `game/scenes/ui/hint_bubble.gd` | class_name HintBubble · extends PanelContainer — One-time FTUE hint (GDD 12.4): a gold bubble with a short line that fades after a few seconds. |
| `game/scenes/ui/hud.gd` | extends Control — Realm HUD floating over the field (UI reference): floor and wave cards, icon buttons, coin pills, notices, HP card. |
| `game/scenes/ui/main_menu.gd` | extends Control — Main menu (UI reference): Majimon logo, Revive (no Start/Play, GDD 2.2) or Continue for a saved run (GDD 14.3), |
| `game/scenes/ui/node_tree_screen.gd` | extends Control — Node Tree screen (GDD 6.1, UI reference): pan/zoom tree from nodes.json grid, detail panel with Buy, free Respec, Reviv… |
| `game/scenes/ui/pause_menu.gd` | extends Control — The game menu (Esc; GDD 12.1). In a run it is the Pause overlay: Resume, Settings, Retreat, Main Menu. On the screens |
| `game/scenes/ui/rebirth_screen.gd` | extends Control — Rebirth screen (GDD 7, 12.1; UI reference Rebirth): left card offers the Rebirth after the gate boss (Rebirth / |
| `game/scenes/ui/right_panel.gd` | extends Panel — Right purchase panel (GDD 12.2): the tab bar, Upgrade rows (Mouse, Vitality, Majimon Power, Passives), |
| `game/scenes/ui/run_end_banner.gd` | extends Control — Run end banner (GDD 2.5): a short beat between the end of a run and what follows (Summary or a cutscene). A dark |
| `game/scenes/ui/settings_screen.gd` | extends Control — Settings screen (GDD 12.3, UI reference "Settings"): Display, Audio and Controls columns; every change is saved at |
| `game/scenes/ui/shop_picker.gd` | extends Control — Merchant layer (GDD 5.4.1): opened from the HUD's Merchant button over the Realm; the game waits while it is open. |
| `game/scenes/ui/summary.gd` | extends Control — Run Summary (GDD 2.5, UI reference): stat tiles, coins earned, hint chips; Upgrade (Node Tree) or Revive. |
| `game/scripts/combat/army.gd` | class_name Army · extends RefCounted — Majimon army in combat: one shooter per form (base / Evolved) with discrete attacks, skills and status effects (GDD 3.1… |
| `game/scripts/combat/boss_ai.gd` | class_name BossAI · extends RefCounted — Region Boss kit (GDD 3.4, 10.2): ability timers with the damage budget, Milestone Phase 2, projectiles, summons, regen. |
| `game/scripts/combat/combat_sim.gd` | class_name CombatSim · extends RefCounted — Logic-only battlefield: enemy records, spawning, movement, hits, status effects and enemy attacks (no nodes, no drawing… |
| `game/scripts/systems/achievement_system.gd` | class_name AchievementSystem · extends RefCounted — Achievement conditions (GDD 14.6, 21.6): each achievements.json condition is read from the profile and the live run. |
| `game/scripts/systems/atmosphere.gd` | class_name Atmosphere · extends RefCounted — Atmosphere particles of a region (display only, GDD 13.1): small sprites from res://art/fx that drift across the |
| `game/scripts/systems/card_offer.gd` | class_name CardOffer · extends RefCounted — Card offers (GDD 9.2-9.3): rarity weights with Card Luck, eligibility on the field, weighted offer without |
| `game/scripts/systems/damage_meter.gd` | class_name DamageMeter · extends RefCounted — Damage dealt per source in one run (DPS meter, GDD 12.2): run totals and the rate over the last seconds of fighting. |
| `game/scripts/systems/dev_saves.gd` | class_name DevSaves · extends RefCounted — Test profiles (GDD 12.5), taken from the sim player so they have a real player's strength: Act 1 with record |
| `game/scripts/systems/formulas.gd` | class_name Formulas · extends RefCounted — Core balance formulas; a 1:1 port of tools/sim.py checked by tests/test_vectors.json. |
| `game/scripts/systems/fusion_table.gd` | class_name FusionTable · extends RefCounted — Elemental Fusion (GDD 4.5, 5.4; Round 56 E): recipes, the one-time price and the auto order (same as sim.next_fusion). |
| `game/scripts/systems/game_settings.gd` | class_name GameSettings · extends RefCounted — Applies Profile.settings (GDD 12.3): window mode, audio buses, rebindable keys (InputMap actions), number format; |
| `game/scripts/systems/guide.gd` | class_name Guide · extends RefCounted — Guides (GDD 12.4): the first time the player can use a feature the game stops, lights the place up and says how. |
| `game/scripts/systems/hero_anim.gd` | class_name HeroAnim · extends RefCounted — Picks the hero's animation clip (display only, GDD 13): a looping base clip chosen by the walking pace, short |
| `game/scripts/systems/number_format.gd` | class_name NumberFormat · extends RefCounted — Player-facing number formatting (GDD 12.3 / 14.4): 999, 1.23K ... 1.00Dc, then 1.25e36. |
| `game/scripts/systems/pause_menu_text.gd` | class_name PauseMenuText · extends RefCounted — Text of the first row of the game menu and of Back buttons (GDD 12.1): "Back to <screen name>". |
| `game/scripts/systems/run_state.gd` | class_name RunState · extends RefCounted — State of one run (lost on death except what Profile already holds). |
| `game/scripts/systems/spending.gd` | class_name Spending · extends RefCounted — Realm purchases and the single auto-spend algorithm (GDD 5.4): Upgrades, Evolve and Fusion (one MajiMon per class, |
| `game/scripts/systems/unit_anim.gd` | class_name UnitAnim · extends RefCounted — Animation clips of army forms, LunaMon and monsters (display only, GDD 13.2). An army form keeps a small state: a |
| `game/scripts/systems/visuals.gd` | class_name Visuals · extends RefCounted — World visuals (GDD 13): the sprite from res://art if the file exists, else a coloured placeholder shape; sizes do not a… |
| `game/tests/run_tests.gd` | extends Node — Headless test scene: Formulas vectors, NumberFormat, run loop, army and combat scenarios. Exit code 0 = all passed. |
| `game/tests/run_tests.tscn` | kök: RunTests (Node) · 1 node · script: res://tests/run_tests.gd |
| `game/ui/ui_icon.gd` | class_name UiIcon · extends Control — Small vector icon drawn in code (placeholder until icon art exists); kind picks the glyph. |
| `game/ui/theme/ui_theme.gd` | class_name UiTheme · extends RefCounted — Builds the single UI theme in code from the UI reference kit (TECHNICAL 4.11): colours, Fredoka/Nunito, rounded boxes. |

## 3. tools/ sembolleri

### tools/analyze.py

_Simulasyon raporu: pacing hedeflerini kontrol eder. Kullanim: python analyze.py [seed ...]_

| Sembol | Tür | Açıklama |
|---|---|---|
| `region_report(prof)` | def | Her (rebirth, boss katı) icin: bolgeye ilk giristen boss kesimine kadar kac run (o bolgede biten run sayisi). |
| `summary(prof, print_runs)` | def |  |

### tools/art_cards.py

_Kart gorsellerinin son islemi (GDD 13.1): yazi kutularini bulur, cerceveye gomulu nadirlik yazisini siler._

| Sembol | Tür | Açıklama |
|---|---|---|
| `_flood(near, seen, sy, sx)` | def | near maskesinde (sy, sx)'ten baslayan 4-komsu bagli alan. |
| `_component(rgb, alpha, part)` | def | Arama bolgesindeki koyu renklerden birinin, kutu olcusune uyan ve ortalanmis en buyuk bagli alani: (maske, renk). |
| `_bbox(mask)` | def |  |
| `finish(im)` | def | Kesilmis kart gorselini temizler ve buyutur; (gorsel, yerlesim) dondurur. Yerlesim oranlari [x, y, w, h]. |

### tools/art_hero.py

_Ana karakterin gozleri (kullanici karari, GDD 13.1 / 18): goz aki BEYAZ, iris YESIL, goz bebegi SIYAH._

| Sembol | Tür | Açıklama |
|---|---|---|
| `table()` | def | art_hero_eyes.json: {"zones": {anahtar: [kutu, ...]}, "eyes": {anahtar: {"size": [w, h], "eyes": [...]}}}. |
| `raw_path(key)` | def | Bir anahtarin tools/art_raw altindaki dosyasi (depo kokune gore). |
| `original(key)` | def | Duzeltme oncesi ozgun kare (EYE_REV surumunden). |
| `_hsv(a)` | def | RGBA dizisinden (h derece, s, v). |
| `holes(a)` | def | Figurun icinde kalan seffaf pikseller (kenardan ulasilamayan bosluk). |
| `seeds(a)` | def | Bir goz kutusunun icinde goz sayilan pikseller: gri, mor / pembe / camgobegi, beyaz ve seffaf delik |
| `box_rows(zone)` | def | Kutu modunda aciklik: kutunun kendisi, koseleri yuvarlatilmis. |
| `opening(a, zone)` | def | Goz acikligi: kutudaki goz piksellerinin disbukey zarfi, satir araliklari olarak [[y, x0, x1], ...]. |
| `iris_d(w)` | def | Iris capi, acikligin genisliginden: yakin goz 8, uzak goz 4, cok dar goz 3 / 2 piksel. |
| `pupil_d(d)` | def | Goz bebegi capi, iris capindan. |
| `geometry(rows, d)` | def | Aciklik -> iris [cx, cy, rx, ry] (piksel kenari koordinati): yatayda acikligin agirlik merkezi, dusey ortasi; |
| `paint(a, eyes)` | def | Gozleri bir RGBA dizisine cizer (yerinde): aciklik beyaz, iris yesil, goz bebegi siyah. |
| `redraw(im, key)` | def | Bir kareyi gozleri bastan cizilmis olarak dondurur. Tabloda yoksa (goz kapali) ya da kare boyu tabloyla |
| `detect()` | def | "zones" -> "eyes": her anahtarin ozgun karesinde aciklik ve iris olculur. Kutu: [x0, y0, x1, y1] ve istege |
| `keys_on_disk()` | def | tools/art_raw'daki butun ana karakter kareleri: [(anahtar, dosya yolu)]. |
| `sheet(out_dir, zoom, cw, ch)` | def | Denetim tablolari (grup basina bir PNG): ustte ozgun kare ve kutulari, altta yeni goz. |
| `audit(im, key)` | def | Bir karede kurala uymayan goz pikseli sayisi: tablodaki aciklikta, cizilmesi gereken renkten (beyaz / yesil / |
| `check()` | def | tools/art_raw'daki ana karakter karelerini tablodan gecirir ve kurala uymayan goz pikseli kalmadigini dogrular. |

### tools/art_import.py

_Gorsel hatti: referans gorseller (Majimon Character & Maps/) -> PixelLab -> game/art/._

| Sembol | Tür | Açıklama |
|---|---|---|
| `slug(name)` | def | 'Timber Wolf' -> 'timber_wolf' (dosya adi). |
| `load()` | def | Manifest sozlugu (anahtar -> girdi). |
| `save(m)` | def | Manifesti yazar. |
| `plan()` | def | Referans dosyalarini oyun verisindeki kimliklerle esler; var olan girdilerin is bilgisini korur. |
| `_mcp_post(body, timeout)` | def | PixelLab MCP sunucusuna tek JSON-RPC istegi (anahtar ~/.claude.json'daki bu projenin ayarindan okunur). |
| `mcp_call(tool, args, timeout)` | def | Bir PixelLab aracini cagirir; donen metni verir. |
| `unzoom(group)` | def | Gruptaki yuklenmis ama isi baslatilmamis girdiler icin unzoom_image baslatir (0.1 hak / gorsel). |
| `FOLDERS` | sabit |  |
| `display_name(k, e)` | def | PixelLab kutuphanesinde gorunen ad (referans dosya adindan). |
| `_lib_upload(path, state)` | def | Bir dosyayi (PNG ya da GIF) PixelLab'e yukler; upload:<id> dondurur (yukleme adresi 10 dakikada bir yenilenir). |
| `library(group)` | def | Islenmis gorselleri PixelLab hesabina kaydeder: sprite -> Objects (animate_object ile sonradan canlandirilir), |
| `upload(group, url)` | def | Gruptaki henuz yuklenmemis referanslari yukler. |
| `pending(group)` | def | Is baslatilmamis girdileri yazar. |
| `set_jobs(pairs)` | def | ANAHTAR=JOB ciftlerini kaydeder. |
| `fetch()` | def | Is kimligi olup ham dosyasi olmayanlari indirir. |
| `characters(key)` | def | PixelLab Character'larinin (art_library.json "characters") yon ve animasyon karelerini |
| `_char_zip(cid, tmp)` | def | Bir Character'in ZIP'ini indirir ve acar: (rotations {yon: Image}, anims {klasor adi: {yon: [Image, ...]}}). |
| `_same(a, b)` | def | Iki gorselin gorunen pikselleri ayni mi (saydam piksellerin altindaki renk sayilmaz). Renkler dogrudan |
| `_gif(frames)` | def | Kareleri kayipsiz bir GIF'e cevirir (save_to_asset bir animasyonu boyle alir): her kare kendi renk tablosuyla, |
| `_hero_sources(rot, anims, facing)` | def | Ana karakterin hesaba kaydedilecek kaynak kareleri: hesaptan inen (rot, anims) ile ayni bicimde, ama 8 yon |
| `hero_check()` | def | Ana karakter kontrolu: hesaptaki Character yeniden indirilir; her yon gorseli ve bakis yonundeki her animasyon |
| `outline_push(keys)` | def | Dis cizgi duzeltmesini (art_outline.py) PixelLab hesabina kaydeder; uretim hakki harcamaz, hicbir sey silmez: |
| `outline_check(keys, table)` | def | Kontrol: hesaptaki Character'lari yeniden indirir; her yon ve her animasyon icin kenardaki farkli renk sayisini |
| `char_plan()` | def | Canlandirilacak formlar: anahtar -> {name, sprite (game/art yolu), subject, body, anims: {ad: hareket}}. |
| `enemy_plan(spec)` | def | Canlandirilacak dusmanlar (CHAR_ENEMY_ACTS): "enemy_<kimlik>" -> char_plan ile ayni bicim + facing, folder. |
| `char_ref(k, p)` | def | Formun sprite'ini CHAR_CANVAS tuvale oturtur (gerekirse CHAR_FIT'e kucultur) ve tools/art_raw/<k>_character/ |
| `chars_create(keys)` | def | Oyundaki sprite'tan PixelLab Character kurar (uretim yok: butun yonler bizden, 0,25 hak). Sprite CHAR_CANVAS |
| `chars_animate(keys, only, redo)` | def | Formlarin animasyonlarini siraya koyar (pixminimax, 8 kare, yalnizca bakis yonu: animasyon basina 1 hak). |
| `outline_color(key, images)` | def | Bir anahtarin dis cizgi rengi (art_outline.pick): Character'i varsa 8 yon gorselinden, yoksa verilen gorsellerden |
| `outlined(key, im, eyes)` | def | Dis cizgi duzeltmesi uygulanmis gorsel (renk secilemediyse gorselin kendisi). eyes: ana karakterin goz tablosu |
| `hero_anims()` | def | Ana karakterin animasyon karelerini oyun sayfalarina cevirir: tools/art_raw/hero_character/anim/<ad>/NN.png -> |
| `_frame_diff(a, b)` | def | Iki karenin ortalama piksel farki (0 = ayni). |
| `unit_anims(keys)` | def | Majimon, LunaMon ve canavar Character karelerini oyun sayfalarina cevirir (hak harcamaz): |
| `needs_scrub(key, clip)` | def | art_anims.json'da "Attack Clean" / "Skill Clean" tarifi olan canavarin saldiri / yetenek klibinde gomulu efekt |
| `_q(c)` | def | Renk kovasi (kanal basina 32'lik adim): scrub_effects'in "duran pozda bu renk var mi" sorusu icin. |
| `scrub_span(key, clip)` | def | art_anims.json "scrub_<klip>" (canavar) / classes.<sinif> "scrub_<base\|evo>_<klip>" (Majimon): [ilk, son] ham |
| `scrub_effects(frames, span, facing)` | def | Saldiri / yetenek klibindeki gomulu efekti yerelde temizler (MC Round 27; PixelLab'in yeniden urettigi klipler de |
| `anim_mirror(key)` | def | art_anims.json "mirror": PixelLab drew the monster facing right; every animation frame is mirrored (Round 47). |
| `walk_reverse(key)` | def | art_anims.json "walk_reverse": PixelLab'in geri geri yurur cizdigi canavar; yurume kareleri ters sirayla girer. |
| `death_start(key, count)` | def | Olum klibinin oyuna giren ilk karesi. Uretilmis klipte (DEATH_FULL kare) ilk kareler duran poz ve vurus izidir: |
| `death_trim(keys)` | def | PixelLab'teki olum animasyonlarindan vurus izi tasiyan kareleri atar (karar 9 Aralik 2026: duz olum; uretim hakki |
| `fx()` | def | Atmosfer partikulleri (GDD 13.1): tools/art_raw/fx/*.png (PixelLab'te uretilen 32 px nesneler, klasor |
| `icon_name(key, size)` | def | PixelLab'teki ad: 32 px simgeler "Icon - ...", 64 px arayuz gorselleri "UI - ...". |
| `icons_file()` | def | Simge nesnelerini PixelLab hesabinda adlandirir ve klasorune koyar (32 px -> "Majimon 10 - Icons", 64 px -> |
| `icons()` | def | Simgeler (GDD 13): tools/art_raw/icons/<anahtar>.png -> game/art. Node simgeleri game/data/nodes.json "icon" |
| `vfx_fetch()` | def | Vurus ve skill efektleri (GDD 13.1): PixelLab VFX aracinda kurulup "My effects"e kaydedilen efektlerin |
| `vfx()` | def | Efekt sayfalari -> game/art/vfx/<anahtar>.png (kareler tek sirada) ve index.json (kare sayisi, hucre |
| `cutout(im, keep_pockets, tol, pocket_min)` | def | Kenardan baslayan beyaz zemini seffaf yapar; kapali beyaz cepleri (>= pocket_min piksel) de temizler. |
| `process(group)` | def | Ham ciktilari oyun dosyalarina cevirir (sprite: kesme + dis cizgi duzeltmesi + kirpma + ayna; kart: yalniz dis zemin). |
| `sheet(group, raw, out_dir)` | def | Grup icin etiketli inceleme tablosu (koyu damali zemin; ham ya da islenmis). |

### tools/art_maps.py

_Bolge konsept gorselini (gercek piksele indirilmis hali) oyunun uc harita katmanina boler (GDD 13.1)._

| Sembol | Tür | Açıklama |
|---|---|---|
| `_diff(a, b)` | def | Iki RGB dizisinin piksel basina renk farki (kare toplami). |
| `_smooth(cost)` | def | Dikis maliyeti: pikselin ve komsularinin farki (ince ayrintilarin ortasindan kesmeyi pahali yapar). |
| `_vseam(cost, step)` | def | Yukaridan asagi en ucuz yol; satir basina sutun indeksi dondurur. |
| `_hseam_periodic(cost)` | def | Soldan saga en ucuz yol, basladigi satirda biter (yatay periyodik); sutun basina satir indeksi. |
| `seamless_x(img, ox)` | def | Goruntuyu yatay periyodik yapar; genislik ox kadar kisalir. |
| `stack_y(a, b, oy)` | def | a'nin altina b'yi oy satir bindirerek diker (ikisi de yatay periyodik). |
| `periodic_y(m, oy)` | def | m'yi dikey periyodik yapar (yukseklik oy kisalir); ilk oy satir karisimdir. |
| `detect_bands(img)` | def | Zemin bandinin [y1, y2) satirlarini bulur: orta bandin paletine uyan piksel orani yuksek satirlar. |
| `build(key, debug_dir)` | def | Bir bolgenin uc katmanini uretir; olculeri dondurur. |
| `scene(key, view_w)` | def | Uc katmani oyundaki yerlesimle birlestirir (view_w x VIEW_H); PixelLab haritasi ve onizleme icin. |
| `preview(key, out_dir, view_w, shift)` | def | Oyundaki yerlesimle iki periyotluk onizleme uretir (dikisleri gozle denetlemek icin). |

### tools/art_outline.py

_Dis cizgi duzeltmesi (GDD §13, karar 9 Aralik 2026): PixelLab ciktilarinin cevresinde kalan acik renkli noktalari temiz…_

| Sembol | Tür | Açıklama |
|---|---|---|
| `_visible(a)` | def |  |
| `_open_side(vis)` | def | Her piksel icin: dort komsusundan en az biri saydam mi (tuvalin disi saydam sayilir). |
| `edge(a)` | def | Kenar pikseli maskesi. |
| `dark(a)` | def | Koyu piksel maskesi (parlaklik < LUM_DARK). |
| `clear_soft(a)` | def | Adim a: yari saydam pikselleri siler. Silinen piksel sayisini dondurur. |
| `_count4(mask)` | def | Her piksel icin: dort komsusundan kaci maskede. |
| `strip_stuck(a)` | def | Adim b (tek tur): koyu cizginin disina yapismis acik kenar piksellerini siler. Silinen piksel sayisini dondurur. |
| `edge_colors(a, only_dark)` | def | Kenar piksellerinin renk sayimi. |
| `pick(images)` | def | Dis cizgi rengi: gorsellerdeki (yari saydamlar silindikten sonra) koyu kenar pikselleri arasinda en sik gorulen |
| `fix(im, color)` | def | Uc adimi uygular. (yeni gorsel, {soft, erased, painted}) dondurur. color = (r, g, b). |
| `check(im)` | def | Kontrol: (kenardaki farkli renk sayisi, yari saydam piksel sayisi). Duzeltilmis gorselde (1, 0) olmalidir; |
| `to_hex(c)` | def |  |
| `from_hex(s)` | def |  |

### tools/audio_import.py

_Ses hatti (GDD 13.3, TECHNICAL 4.22): tools/audio.json tarifleri -> PixelLab -> tools/audio_raw/ -> game/audio/._

| Sembol | Tür | Açıklama |
|---|---|---|
| `load_recipe()` | def |  |
| `load_manifest()` | def |  |
| `save_manifest(m)` | def |  |
| `field(text, name)` | def | 'name: value' satirinin degeri (yoksa None). |
| **§ make / pick: PixelLab uretimleri** | bolum |  |
| `_create(tool, args, tries)` | def | Uretim baslatir; ayni anda calisan is siniri doluysa bir is bitene dek bekleyip yeniden dener. |
| `make(kind, keys)` | def |  |
| `pick(keys)` | def | Muzik: indirilmis iki denemeden olcuyle birini secer ve onun dongu uretimini baslatir. |
| **§ fetch: indirilecek baglantilar (CDN) ve ham dosyalar** | bolum |  |
| `_download(url, path)` | def |  |
| `fetch()` | def |  |
| `_loop_points(text)` | def | get_music metninden dongu baslangici ve sonu (sn). |
| **§ Olcum ve isleme (yerel)** | bolum |  |
| `read_wav(path)` | def |  |
| `decode(path)` | def | WAV ya da MP3 -> (ornekler [n, kanal], ornekleme hizi). MP3 macOS afconvert ile gecici WAV'a cozulur. |
| `db(x)` | def |  |
| `analyze(path)` | def |  |
| `write_wav(path, mono, sr)` | def |  |
| `process_sfx(src, dst, max_s)` | def |  |
| `_frames(buf)` | def | MP3 (Layer III) cercevelerinin [(konum, uzunluk)] listesi ve ornekleme hizi. |
| `trim_mp3_loop(src, dst, loop_end)` | def | MP3'u loop_end'de keser: o ornegi iceren cerceveye kadar tutar, fazlasini LAME basligindaki son dolguya yazar |
| `process()` | def |  |
| `seam_score(path, ls, le)` | def | Dongu dikisinin purussuzlugu: loop_end oncesi ve loop_start sonrasi 0,3 sn'nin RMS farki (dB) + spektrum farki. |
| `report()` | def |  |
| `redo(keys)` | def |  |

### tools/build_excel.py

_build_excel.py — content.py + sim_results.json → "GDD & Balance/Majimon_Balance_v2.0.xlsx"_

| Sembol | Tür | Açıklama |
|---|---|---|
| **§ Stil** | bolum |  |
| `sheet(name, widths)` | def |  |
| `title(ws, text, note)` | def |  |
| `sub(ws, row, text, col)` | def |  |
| `hdr(ws, row, labels, col)` | def |  |
| `put(ws, row, col, value, kind, fmt, key, wrap)` | def |  |
| `name(nm, ws, ref)` | def |  |
| `q(title_)` | def |  |
| `absref(col, row)` | def |  |
| `roundp(x)` | def | content.round_price'ın Excel karşılığı: <100 tam sayı (en az 1), >=100 ilk 2 anlamlı basamak. |
| `roundc(x)` | def | sim.round_coin'in Excel karşılığı: p_coin_round_below altında en yakın tam sayı (en az 1), üstünde değişmez. |
| `fx_str(v)` | def |  |
| **§ PARAMS kaynak yorumlarini oku (grup + aciklama)** | bolum |  |
| `param_meta()` | def |  |
| **§ 1) Okuma** | bolum |  |
| `SHEETS_DOC` | sabit |  |
| **§ 2) Parametreler** | bolum |  |
| **§ 3) Dusmanlar** | bolum |  |
| **§ 4) Bolgeler (Kat_Tablosu bolge adlarini buradan okur)** | bolum |  |
| **§ 5) Kat_Tablosu** | bolum |  |
| **§ 6) Upgrade** | bolum |  |
| **§ 7) Birimler** | bolum |  |
| **§ 7b) Stamina** | bolum |  |
| `_rpos(f)` | def | Bolge sayaci (sim.region_pos) Excel formulu: f kat ifadesi. |
| `_drain(f)` | def | sim.stamina_drain Excel formulu. |
| **§ 8) Siniflar** | bolum |  |
| **§ 9) Fusion** | bolum |  |
| **§ 10) Nodelar + Node_Seviyeleri** | bolum |  |
| `chain_parent(n)` | def | Basamak kurali (content.apply_ladders) bu Node'un L1'ini alt basamaga gore itiyorsa alt basamak, yoksa None. |
| **§ 11) Rebirth** | bolum |  |
| **§ 12) Kartlar** | bolum |  |
| **§ 13) Simulasyon** | bolum |  |
| **§ 14) Akis_Kontrol** | bolum |  |
| **§ 15) Oyun_Metinleri — OYUN TAMAMEN INGILIZCE (GDD §0.2, §14.6, §21)** | bolum |  |
| `inject_cached_values(path)` | def |  |

### tools/build_gdd.py

_GDD v2.0 ureticisi._

| Sembol | Tür | Açıklama |
|---|---|---|
| **§ Sayi bicimleri** | bolum |  |
| `num(x, sig)` | def | Oyunun sayi bicimi (§12.3): <1000 tam/ondalik, sonra K..Dc, sonra bilimsel. |
| `pval(v)` | def |  |
| `pct(v, d)` | def |  |
| `md_table(header, rows)` | def |  |
| **§ Yardimci veri** | bolum |  |
| `class_name(cid)` | def |  |
| `req_tr(req)` | def |  |
| **§ X: skalerler** | bolum |  |
| `endless_first(floor)` | def |  |
| **§ T: tablolar** | bolum |  |
| `T_identity()` | def | TABLES['identity'] girdisi |
| `T_climb()` | def | TABLES['climb'] girdisi |
| `T_head_start()` | def | Head Start zinciri (GDD 2.4, karar 10 Aralik 2026 (4)): seviye basina kac katlik MonCoin, toplam ve fiyatlar. |
| `T_stamina()` | def | TABLES['stamina'] girdisi |
| `POLICY_TR` | sabit |  |
| `T_playtest()` | def | TABLES['playtest'] girdisi |
| `T_stamina_steps()` | def | TABLES['stamina_steps'] girdisi |
| `T_enemy_roles()` | def | TABLES['enemy_roles'] girdisi |
| `T_wave_pattern()` | def | TABLES['wave_pattern'] girdisi |
| `T_map_table()` | def | Harita buyuklugu (GDD 2.3, karar 10 Aralik 2026 (5)): bolge basina dogus mesafesi, kapasite, serit ve paket. |
| `T_floor_table()` | def | TABLES['floor_table'] girdisi |
| `T_boss_abilities()` | def | TABLES['boss_abilities'] girdisi |
| `T_stats()` | def | TABLES['stats'] girdisi |
| `T_classes()` | def | TABLES['classes'] girdisi |
| `T_passives()` | def | TABLES['passives'] girdisi |
| `T_fusions()` | def | TABLES['fusions'] girdisi |
| `T_upgrade_lines()` | def | TABLES['upgrade_lines'] girdisi |
| `T_upgrade_curve()` | def | TABLES['upgrade_curve'] girdisi |
| `T_unit_cost()` | def | Round 47 A: MajiMon Power seviyesinin birim esdegeri (eski ordunun birim sayisi) ve Evolve fiyati (NajiMon, Wave |
| `T_wares()` | def | TABLES['wares'] girdisi |
| `T_node_summary()` | def | TABLES['node_summary'] girdisi |
| `eff_tr(n)` | def |  |
| `T_nodes(branches)` | def |  |
| `T_rebirth_gates()` | def | TABLES['rebirth_gates'] girdisi |
| `T_cycles()` | def | TABLES['cycles'] girdisi |
| `T_rebirth_nodes()` | def | TABLES['rebirth_nodes'] girdisi |
| `T_rarity()` | def | TABLES['rarity'] girdisi |
| `T_cards()` | def | TABLES['cards'] girdisi |
| `T_regions()` | def | TABLES['regions'] girdisi |
| `mm(k, f)` | def |  |
| `T_sim_summary()` | def | TABLES['sim_summary'] girdisi |
| `T_boss_runs()` | def | TABLES['boss_runs'] girdisi |
| `T_endless_progress()` | def | TABLES['endless_progress'] girdisi |
| `T_glossary()` | def | TABLES['glossary'] girdisi |
| `T_ui_strings()` | def | TABLES['ui_strings'] girdisi |
| `T_story_strings()` | def | TABLES['story_strings'] girdisi |
| `T_achievements()` | def | TABLES['achievements'] girdisi |
| `T_class_prices()` | def | TABLES['class_prices'] girdisi |
| `T_game_achievements()` | def | TABLES['game_achievements'] girdisi |
| `T_strings_nodes()` | def | TABLES['strings_nodes'] girdisi |
| `T_strings_rb()` | def | TABLES['strings_rb'] girdisi |
| `T_strings_cards()` | def | TABLES['strings_cards'] girdisi |
| `T_strings_misc()` | def | TABLES['strings_misc'] girdisi |
| `SFX_WHEN` | sabit | Sesin ne zaman caldigi (game/autoload/audio.gd::_connect_events ile ayni; belge metni) |
| `T_sfx()` | def | TABLES['sfx'] girdisi |
| `T_music()` | def | TABLES['music'] girdisi |
| `TABLES` | sabit |  |
| **§ Birlestirme** | bolum |  |
| `fill(text)` | def |  |
| `build_md()` | def |  |
| **§ Markdown -> blok JSON (md2docx.js girdisi)** | bolum |  |
| `inline(s)` | def | '**kalin**' ve '`kod`' -> [{t, b, c}] |
| `split_row(line)` | def |  |
| `md_to_blocks(md)` | def |  |

### tools/build_map.py

_build_map.py — Proje haritasi ureticisi: docs/CODE_MAP.md (yalnizca Python standart kutuphanesi)._

| Sembol | Tür | Açıklama |
|---|---|---|
| `DOCS` | sabit | (yol, gosterilecek baslik seviyeleri) |
| `rel(p)` | def |  |
| `read(p)` | def |  |
| `first_line(text, limit)` | def |  |
| `cell(t)` | def |  |
| **§ Python** | bolum |  |
| `py_args(fn)` | def |  |
| `comment_doc(lines, lineno)` | def | Docstring yoksa: def satirinin hemen ustundeki '#' yorumu ya da satir sonu yorumu. |
| `banner_sections(lines, comment)` | def |  |
| `scan_python(path)` | def |  |
| **§ JavaScript (basit: ust seviye function / const = function\|arrow)** | bolum |  |
| `js_block_end(lines, i)` | def |  |
| `scan_js(path)` | def |  |
| **§ GDScript (Godot 4) ve sahneler** | bolum |  |
| `scan_gd(path)` | def |  |
| `scan_tscn(path)` | def |  |
| **§ Markdown basliklari** | bolum |  |
| `md_headings(path, levels)` | def |  |
| **§ Toplama** | bolum |  |
| `collect()` | def |  |
| `resolve_refs(by_path)` | def | TECHNICAL.md icindeki `dosya::sembol` referanslari -> [(etiket, dosya, sembol, (bas, son) \| None, dizinde_mi)]. |
| `render()` | def |  |
| `main()` | def |  |

### tools/calibrate.py

_Node seviyelerinin hedef katlarini (tf) GUC KATKISINA gore otomatik dagitir._

| Sembol | Tür | Açıklama |
|---|---|---|
| `stamina_levels()` | def | Stamina Node seviyeleri, alinma sirasiyla (NODE_TF, sonra seviye). |
| `stamina_seconds(prof)` | def | Profilin 1 Stamina/sn tuketimde dayandigi sure (Max Stamina / tuketim carpani). |
| `stamina_need(T)` | def | T katini bitirmek icin gereken Stamina (1/sn olcekli): bolge tuketimi x bolgedeki kat sirasi x T_FLOOR. |
| `mc_unlocks(prof, n_mc)` | def | MC_PRIORITY sirasiyla, parent'i acik olanlari ac. |
| `surplus(prof, T, rebirths)` | def |  |
| `run_income(prof, T)` | def | T katinda biten bir run'in beklenen NodeCoin geliri: onceki katlarin tamami + T katinin LAST_FLOOR_SHARE'i + |
| `level_order(max_tf)` | def | Mevcut NODE_TF'e gore (seviye fiyati / sim_w) sirali seviye listesi. |
| `calibrate(verbose)` | def |  |
| `write_levels(verbose)` | def | Seviye hedef katlarini yeniden dagitir, dosyaya yazar ve content fiyatlarini yeniler. |
| `act1(seed, max_hours)` | def | Act 1 simulasyonu (ilk Rebirth'e ya da sure sinirina kadar). |
| `fit_anchors(rounds, verbose)` | def | Fiyat dayanaklarini hesaplar: fiyat(tf) = COST_FRACTION x run_income(tf). Seviye sirasi fiyata bagli oldugu icin |

### tools/content.py

_MAJIMON — TEK VERI KAYNAGI (Single Source of Truth)_

| Sembol | Tür | Açıklama |
|---|---|---|
| `VERSION` | sabit |  |
| **§ 1) GLOBAL PARAMETRELER** | bolum |  |
| `PARAMS` | sabit |  |
| **§ 2) DUSMAN ROLLERI (Ön Sıra, Tank, Arka Sıra, Sürü, Boss)** | bolum |  |
| `ENEMY_ROLES` | sabit |  |
| `WAVE_PATTERN` | sabit | Kat deseni: yuva i -> role = WAVE_PATTERN[(3*i) % 10] (her 10 yuvada desenin hepsi bir kez gelir) |
| `ROLE_UNLOCK_FLOOR` | sabit | Rollerin ilk gorulmeye basladigi kat (oyunun cok basinda sadece Ön Sıra gelir) |
| **§ 3) MAJIMON SINIFLARI (9)** | bolum |  |
| `CLASSES` | sabit | dmg: vurus basi hasar, rate: vurus/sn, crit: TABAN kritik sansi (tavan degil!) |
| `UNIT_DMG_SCALE` | sabit | Dusuk sayili baslangic (kullanici karari 2026-12-08): sinif vurus hasarlari x0.25 olceklenir (NajiMon 2.5, FajiMon 4 ..… |
| `ARMY_STRETCH` | sabit | Ordu esnetmesi (kullanici karari 14 Aralik 2026 (1), MC Round 26: "10 units hitting 3 instead of 3 units hitting 10"; |
| `SKILL_SHAPES` | sabit | Yetenek alanlari (GDD 4.1, karar 12 Aralik 2026 (3)): her sinifin yetenegi kendi alanina vurur; birincil hedef hep vuru… |
| `CLASS_BY_ID` | sabit |  |
| `ELEMENTS` | sabit |  |
| `PASSIVES` | sabit | Pasifler: taban deger (Pasif Upgrade seviyesi L ile: deger = taban * (1 + 0.10*L)) |
| `UPGRADE_LINES` | sabit | Realm Upgrade menusu satirlari (MonCoin) — taban fiyat; fiyat(L) = taban * 1.25^L (L = mevcut seviye) |
| `WARES` | sabit | Tuccarin mallari (Denge v4 adim 5): run boyu suren bonuslar; ayni mal ust uste alinirsa bonus TOPLANIR (tek kaynak "sho… |
| `WARE_BY_ID` | sabit |  |
| **§ 4) NORMAL NODE AGACI (92 Node)** | bolum |  |
| `N(id, branch, tier, d, l, parent, max_lv, cost, r, effects, name, desc_tr, desc_en, currency, sim_w, sealed_until_rebirth, unlocks, excludes, needs, per_class, req_rebirth, grid)` | def | Konum: dal-yerel (derinlik d, serit l). Donusum: N:(l,-d) E:(d,l) W:(-d,l) S:(l,d) ; root (0,0); naji: KD diyagonal; |
| `HEAD_START_FLOORS` | sabit | Head Start I / II / III (karar 10 Aralik 2026 (4)): seviye basina, run'in baslangic katinin kac katlik MonCoin geliri. |
| `fmt_tr(x)` | def | Node aciklamasindaki sayi (Turkce: ondalik virgul). |
| `fmt_en(x)` | def | Node aciklamasindaki sayi (Ingilizce). |
| `NODES` | sabit |  |
| `RELEVEL` | sabit | Seviye sayisi cesitliligi (kullanici karari 12 Aralik 2026 (2)): "Bazi node'lar 5 seviye bazisi 1 bazisi 2-3 yada 4 |
| `apply_relevel()` | def | RELEVEL tablosunu uygular: seviye sayisi, seviye basina deger ve aciklama; toplam etki (seviye x deger) korunur. |
| `NODE_BY_ID` | sabit |  |
| `NODE_ICON_BY_STAT` | sabit | Node simgeleri (GDD 13, karar 10 Aralik 2026): simge Node'un DALINA gore degil VERDIGI OZELLIGE gore secilir. |
| `NODE_ICON_BY_ID` | sabit | ozel simgeler: takaslar, baglar ve ayni ozelligin ust basamaklari |
| `node_icon(n)` | def | Node'un simge anahtari: ozel kayit -> sinif Node'lari (Unlock = temel sprite, Evolve = Evolved sprite, |
| `round_price(x)` | def | Fiyat yuvarlama (her seviye AYRI yuvarlanir): <100 tam sayi; >=100 ilk 2 anlamli basamak (1234 -> 1200). |
| `NODE_TF` | sabit | Hedef efektif kat (tf): Node'un 1. seviyesinin "tipik oyuncu" tarafindan alinmasi beklenen kat. |
| `NODE_LEVEL_TF` | sabit | Yeni Node'larin (Denge v4 adim 6) seviye hedef katlari: content_levels.json'da (calibrate.py) kaydi olmayan Node'lar ic… |
| `NODE_LEVEL_TF_FIX` | sabit | Rapor onerisi 3 (karar 12 Aralik 2026 (3)): 2. kademe duvarlari x10-20 (onceden x100+) — bu Node'larin seviye hedef kat… |
| `node_cost_log10(tf)` | def |  |
| `node_cost_from_tf(tf)` | def |  |
| `NODE_COST_FIX` | sabit | Round 56 D (28 Aralik 2026): hedef kat yerine dogrudan fiyat verilen Node'lar (merdiven kurali islemez: tek seviye) |
| `SLOT_UNLOCK_NC` | sabit | Round 56 D: ALIM SIRASINA GORE FIYAT. Bir element sinifinin Node'lari, o sinifin kacinci acildigina (yuva, 0..7) gore |
| `SLOT_PASSIVE_TF` | sabit |  |
| `SLOT_AFFINITY_ADD` | sabit |  |
| `SLOT_EVO_START_TF` | sabit |  |
| `SLOT_TREE_ORDER` | sabit | Eski kayitlarin yuva sirasi (alim sirasi kaydedilmemis profil): siniflar agactaki sirayla sayilir |
| `LEGACY_NODE_COSTS` | sabit | Kayit gocu (save_version 1 -> 2): Round 56 D'de fiyati / seviye sayisi degisen Node'larin ESKI fiyatlari. Eski kayitta |
| `LEGACY_NODE_LEVELS` | sabit | Eski seviye -> yeni seviye (etki dusmesin): Upgrade Cap II 3 x +50 idi, simdi 5 x +30 |
| `node_slot(n)` | def | Node bir element sinifinin yuva fiyatli Node'u ise (tur, sinif), degilse None. |
| `apply_slots()` | def | Yuva fiyat tablolarini PARAMS'a yazar; yuva Node'larinin statik `costs` alani ILK yuvanin fiyatidir (belgeler icin), |
| `apply_node_tf()` | def |  |
| `apply_level_costs()` | def | content_levels.json (calibrate.py ciktisi) varsa: her seviyenin hedef kati -> o seviyenin ham fiyati (her biri AYRI |
| `node_chain_child(n)` | def | Ayni ailenin bir ust basamagi (endurance_1 -> endurance_2), yalnizca dogrudan cocugu ise; yoksa None. |
| `chain_parent(n)` | def | Basamak zincirinde bu Node'un alt basamagi (endurance_2 -> endurance_1), yoksa None. |
| `ladder_ratio(c1)` | def | Seviye merdiveni orani (kullanici karari 12 Aralik 2026 (2)): L1 fiyati 1 NC iken node_ladder_ratio, L1'in her 10 |
| `apply_ladders()` | def | Seviye merdiveni ve basamak kurali (kullanici kararlari 10 Aralik 2026 (2) ve 12 Aralik 2026 (2)). |
| `NODE_BY_ID_EARLY` | sabit |  |
| `CHAIN_ABOVE` | sabit | Basamak kuralinin istisnasi (kullanici karari 12 Aralik 2026 (4): "Fix the Endurance order by price instead"): bu Node'… |
| `node_grid_pos(n)` | def | Dal-yerel (d,l) -> Godot agac ekraninda izgara (x,y). 1 izgara = 96 px onerilir. |
| **§ 5) REBIRTH NODE AGACI (16 RC Node + Crown of Eternity + Eternal Power)** | bolum |  |
| `REBIRTH_NODES` | sabit |  |
| **§ 6) ROGUELITE KARTLARI (42)** | bolum |  |
| `RARITIES` | sabit | Nadirlik agirliklari (toplam 100). Card Luck I/II ve Mythic Awakening asagidaki delta'lari ekler. |
| `RARITY_BASE_WEIGHTS` | sabit |  |
| `CARD_LUCK_1_DELTA` | sabit |  |
| `CARD_LUCK_2_DELTA` | sabit |  |
| `MYTHIC_AWAKENING_MYTHIC_WEIGHT_MULT` | sabit |  |
| `RARITY_COLORS` | sabit |  |
| `C(id, rarity, name, req, max_stack, effects, desc_tr, desc_en, sim_value)` | def |  |
| `CARDS` | sabit | req: None \| "class:<id>" (temel/evolved/fusion herhangi bir formu sahnede) \| "classes:a+b" \| "elements>=3" \| "mythic_aw… |
| `CARD_BY_ID` | sabit |  |
| **§ 7) FUSION KATALOGU (28) — her tarif teknik olarak NovajiMon + 2 farkli Evolved** | bolum |  |
| `FUSIONS` | sabit |  |
| **§ 8) BOLGELER (20) ve CANAVARLAR (100)** | bolum |  |
| `REGIONS` | sabit | advantage: o bolgede +%20 hasar alan Majimon ailesi (temel+evolved+o elementi iceren fusion) |
| `BOSS_ABILITIES` | sabit | Boss yetenek sablonlari (Godot: BossAbility kaynaklari). Sayilar boss'un normal vurus hasarina gore. |
| **§ 9) PACING HEDEFLERI (simulasyon kabul kriterleri)** | bolum |  |
| `TARGETS` | sabit |  |
| **§ 10) STAT SOZLUGU (Godot StatSystem bunu okur)** | bolum |  |
| `STAT_DEFS` | sabit | kind: |
| **§ 11) OYUN DILI ve OYUN ICI METINLER — OYUN TAMAMEN INGILIZCEDIR** | bolum |  |
| `GAME_LANGUAGE` | sabit | Kullanici karari (2026-12-07): oyuncunun gordugu HER metin Ingilizcedir (UI, hikaye, aciklamalar, basarimlar, |
| `EN_ALLOWED_NON_ASCII` | sabit | Ingilizce metinlerde ASCII disinda izin verilen semboller (pixel font bunlari da icermeli; GDD §13.1) |
| `PASSIVE_TEXT_EN` | sabit |  |
| `BOSS_ABILITY_EN` | sabit |  |
| `REGION_THEME_EN` | sabit |  |
| `ROLE_NAME_EN` | sabit |  |
| `CLASS_HIT_TYPE_EN` | sabit |  |
| `ELEMENT_NAME_EN` | sabit |  |
| `RARITY_NAME_EN` | sabit |  |
| `UI_STRINGS` | sabit | Oyuncuya gorunen arayuz metinleri. {ad} = calisma zamaninda doldurulan deger (Godot: tr(key).format({...})). |
| `STORY_STRINGS` | sabit | Hikaye metinleri (GDD §11). Ara sahne panelleri bu satirlari altyazi olarak kullanir. |
| `ACHIEVEMENTS` | sabit | Steam basarimlari (31). condition: GameData/AchievementSystem'in okudugu kosul (kayit alanlari §14.3). |
| `GAME_ACHIEVEMENTS` | sabit | Yalnizca oyun ici basarimlar (kullanici karari 10 Aralik 2026 (2)): Steam'e gitmez, Ana Menu > Achievements ekraninda |
| `ACH_ICON` | sabit | Basarim simgesi (tools/art_icons.json anahtari) ve ne zaman gorunur oldugu. reveal: "" her zaman; "rebirth" ilk |
| `ACH_REVEAL` | sabit |  |
| `GLOSSARY` | sabit | Tasarim terimi (GDD, Turkce) -> oyundaki Ingilizce terim. Oyun metinleri bu terimleri kullanir. |
| `game_strings()` | def | Oyuncuya gorunen TUM metinler, Godot anahtar sirasiyla: [(anahtar, Ingilizce metin, kategori)]. |

### tools/crosscheck.py

_crosscheck.py — GDD (md/docx) ↔ Balance Excel ↔ godot_data JSON çapraz denetimi + "oyun yalnızca İngilizce" kuralı._

| Sembol | Tür | Açıklama |
|---|---|---|
| `ok(cond, label, detail)` | def |  |
| `close(a, b, rel)` | def |  |
| `J(name)` | def |  |
| **§ 1) JSON ↔ content.py** | bolum |  |
| `_asc(a, f, F)` | def |  |
| **§ 2) Excel ↔ JSON (önbellek değerleri; Excel açılışta aynı formülleri yeniden hesaplar)** | bolum |  |
| **§ 3) GDD ↔ JSON** | bolum |  |
| **§ 4) GDD docx ↔ md** | bolum |  |
| **§ 5) Dil: OYUN TAMAMEN İNGİLİZCE (GDD §0.2, §14.6, §15.6 test 11, §21)** | bolum |  |
| `bad_chars(t)` | def |  |
| **§ 6) Proje haritasi: docs/CODE_MAP.md guncel ve docs/TECHNICAL.md referanslari cozuluyor** | bolum |  |

### tools/export_json.py

_export_json.py — content.py → godot_data/*.json (+ test_vectors.json, achievements.json, i18n/strings.csv)_

| Sembol | Tür | Açıklama |
|---|---|---|
| `check(cond, msg)` | def |  |
| **§ 1) Butunluk kontrolleri** | bolum |  |
| `stat_ok(stat)` | def |  |
| `s(key, en)` | def |  |
| **§ 2) Dosyalar** | bolum |  |
| `dump(name, obj)` | def |  |
| **§ 3) Test vektorleri (Formulas.gd, GDD §15.2 / §15.6-A) — simulatorun KENDI fonksiyonlarindan** | bolum |  |
| `tv(fn, args, expect)` | def |  |
| `with_asc(asc, f, *a)` | def |  |
| `class _St` | class | sim.Stats yerine gecen tek statli sahte nesne (yalnizca .a()). |
| `_St.__init__(**kw)` | def |  |
| `_St.a(k)` | def |  |
| `COMBAT_SCENARIOS` | sabit | Savas senaryolari (GDD §15.6-B test 7): sabit ordu, F30/F60/F100'de SCEN_FLOORS tam kat (tek canavar akisi), her kat |
| `POWER_SCENARIOS` | sabit | Act 2 guc senaryolari (GDD §4.5, §7.3): Fusion formlari, Star Resonance, Fusion Overdrive, Passive Mastery, bolge |
| **§ 4) i18n/strings.csv (keys,en) — OYUN YALNIZCA INGILIZCE (GDD §0.2, §14.6)** | bolum |  |
| **§ 5) README** | bolum |  |
| **§ 6) game/ kopyasi (Godot projesi = res://; TECHNICAL §6). game/ yoksa atlanir.** | bolum |  |
| `sync_to_game()` | def | godot_data ciktisini game/data, game/i18n ve game/tests altina kopyalar. |

### tools/md2docx.js

_tools/md2docx.js — gdd_blocks.json → "GDD & Balance/Majimon_GDD_v2.0.docx"_

| Sembol | Tür | Açıklama |
|---|---|---|
| `runsOf(runs, opt = {})` | fn |  |
| `textLen(cell)` | fn |  |
| `colWidths(rows)` | fn |  |
| `makeTable(rows)` | fn |  |
| `hstyle(size, color, before, after)` | fn |  |

### tools/playtest.py

_Oyuncu tipi testi ("tester" raporu): ayni oyunu farkli Node alim aliskanliklariyla oynatir ve nerede tikandigini olcer._

| Sembol | Tür | Açıklama |
|---|---|---|
| `play(args)` | def | Bir (politika, tohum) oyununu oynatir ve olcumleri dondurur. |
| `avg(rows, key)` | def | Ulasilan tohumlarin ortalamasi ve kac tohumun ulastigi. |
| `fmt(v, n, total, unit)` | def |  |

### tools/sim.py

_MAJIMON denge simulatoru (referans uygulama)._

| Sembol | Tür | Açıklama |
|---|---|---|
| **§ 1) TEMEL FORMULLER (Godot: Formulas.gd)** | bolum |  |
| `enemy_floor(F)` | def | Dusman statlarinin hesaplandigi kat. Eternal Ascension egriyi 4L kat geri ceker, ama endless_enemy_floor_min'in |
| `hp_base(F)` | def | Normal dusman taban HP'si: hp_base * hp_growth^(enemy_floor-1). |
| `dmg_base(F)` | def | Normal dusman taban hasari (dusman katina gore); F200 ustunde endless_dmg_growth ile devam eder. |
| `moncoin_base(F)` | def | Gercek kattaki carpansiz On Sira MonCoin dusumu (MonCoinBase(F)). |
| `nodecoin_base(F, overflow)` | def | Kat basina carpansiz NodeCoin; overflow=True ise Node Overflow egimi kullanilir. |
| `round_coin(x)` | def | Fiyat yuvarlama (tam sayi kurali): coin_round_below altinda en yakin tam sayi (yarim yukari, en az 1); ustunde degismez. |
| `round_stat(x)` | def | Can / Stamina gibi havuzlar tam sayidir: en yakin tam sayi (yarim yukari, en az 1). |
| `roll_int(x, roll)` | def | Agirlikli yuvarlama (tam sayi vurus/coin): x'in tam kismi, kesir kismi olasiligiyla +1 (roll: [0,1) rastgele sayi). |
| `region_number(F)` | def | Dongusel olmayan bolge numarasi: 1..20 (F200 ustu 20'de kalir). Stamina tuketimi ve element avantaji bunu kullanir. |
| `region_pos(F)` | def | Kat basina duzgun zorluk (karar 13 Aralik 2026 (4), "difficulty must grow per floor, not in steps at region |
| `horde_members(F)` | def | Kat yuvasi basina ortalama suru uyesi (surekli): 1 + horde_per_region x region_pos, en az 1, en cok horde_max. |
| `horde_size(F, i)` | def | Suru (GDD 2.3): kat yuvasi i'nin paket boyu (tam sayi). Ortalama horde_members(F); kesir payi yuvalara dagilir |
| `horde_hp_mult(F)` | def | Suru can carpani (Denge v5, GDD 2.3): max(1, ortalama uye x horde_member_hp), kat basina surekli. Boss bunun |
| `act2_steps(F)` | def | Act 2 basamagi (surekli, karar 13 Aralik 2026 (4)): F100'e dek 0, sonra kat basina 0.1 (F110 = 1, F200 = 10; |
| `mouse_floor_area(F)` | def | Mouse'un yerlesik alani (karar 13 Aralik 2026 (6), MC Round 3): region_pos(F) mouse_area_from_pos'u gecince bolge |
| `act2_ward(F)` | def | Elemental Ward (Denge v5, GDD 3.1): Act 2 canavarlari Fusion olmayan Majimon'un hasarini act2_steps(F) x |
| `threat(F, top)` | def | Normal canavarlarin tehdit rampasi (Round 56 C): threat_from_floor'a kadar 1, threat_span_floors kat boyunca |
| `threat_hp(F)` | def | Kat akisindaki canavarlarin can carpani (tehdit rampasi; Boss'ta yok). |
| `threat_dmg(F)` | def | Kat akisindaki canavarlarin hasar carpani (tehdit rampasi; Boss'ta yok). |
| `pack_hp_mult(F)` | def | Kat paketinin can carpani: suru carpani x act2_wave_growth^act2_steps(F) x threat_hp(F) (Boss'larda |
| `stamina_drain(F)` | def | Saniyelik taban Stamina tuketimi (kat basina, karar 13 Aralik 2026 (4)): dogrusal kisim stamina_drain_base + |
| `stamina_late_mult(F)` | def | Gec Act 1'in ek Stamina tuketimi (Round 56 C): F stamina_late_from'dan act1_last_floor'a kadar |
| `max_stamina(stamina_add, stamina_mult, steps)` | def | Max Stamina = round((stamina_base + duz ek) x yuzde carpani x stamina_step_mult^basamak). |
| `stamina_steps(record_boss)` | def | Max Stamina basamagi: Rekor Boss stamina_step_from_boss'tan itibaren her Region Boss icin 1 (en cok stamina_step_max). |
| `crowd_hit_mult(n)` | def | Saldiran sinir (13 Aralik 2026 (15), MC Round 18): kahramana ayni anda n canavar vuruyorsa ilk attacker_cap tam, |
| `armor_reduction(pts, max_hp, hit, cap)` | def | Armor (GDD 3.5, karar 12 Aralik 2026 (3)): vuruslarin kesilen payi = A / (A + armor_k x hit / Max HP), en cok cap |
| `floor_hit(F, rebirths)` | def | Katin olagan vurusu (Armor'un olcusu): On Sira taban hasari x Rebirth dusman carpani (Godot RunManager.floor_hit). |
| `start_ramp(floor, start_floor, cut)` | def | Bolge basindan baslayan run'in rampasi (karar 13 Aralik 2026): F1 ustundeki bir bolge basindan baslayan run'in |
| `run_fatigue_mult(floor, start_floor)` | def | Run Yorgunlugu (karar 12 Aralik 2026 (5): "even the best build should end by ~15 min"): run icinde girilen her |
| `late_fatigue_mult(run_seconds)` | def | Gec Yorgunluk (karar 12 Aralik 2026 (5): "Hard cap: even the best build should end by ~15 min"): run |
| `late_fatigue_area(t0, seconds)` | def | Run saati t0'dan seconds boyunca Gec Yorgunluk carpaninin integrali (sn): bu aralikta harcanan Stamina = |
| `late_fatigue_seconds(t0, budget)` | def | late_fatigue_area'nin tersi: run saati t0'dan baslayip Gec Yorgunlukla 'budget' sn'lik taban tuketimi |
| `overrun_window(F)` | def | Overrun penceresi (sn): Act 1-2'de overrun_s, Endless'ta (F200 ustu) endless_overrun_s (karar 12 Aralik 2026 (7)). |
| `stamina_drain_mult(pct_mult)` | def | Stamina tuketim carpani (Node'lar): en az stamina_drain_min_mult. |
| `region_advantage(F)` | def | Bolge element avantaji (kat basina surekli, karar 13 Aralik 2026 (4)): region_advantage_bonus + |
| `enemy_hp(F, role_mult)` | def | Bir dusmanin tam sayi cani: round(HP(F) x rol carpani), en az 1. |
| `hero_max_hp(hp_add, vitality_level, hp_mult)` | def | Hero Max HP = round((hero_base_hp + duz ek) x V(L) x yuzde carpani). |
| `rebirth_rights(rebirths, record_boss)` | def | Biriken Rebirth hakki (GDD 7.1): bu dongude kesilen Rebirth basamagi Boss'lari (F100, F110 ... F190) eksi |
| `remembered_path_floor(rebirths)` | def | Remembered Path: Rebirth sonrasi (yeni R) kesilmis sayilan en yuksek Boss kati = az once kesilen kapi - 50. |
| `endless_rc_gain(F, rewarded)` | def | Endless RC (GDD §8.1): F200 ustu her yeni 10'luk Boss esiginin ilk kesimi endless_rc_per_threshold RC verir. |
| `asc_charge(F, record_at_start)` | def | Eternal Ascension yuku (GDD §8.2): run basindaki Endless rekorunun en fazla endless_asc_band kat altindaki |
| `endless_cap_bonus(F)` | def | Endless'ta Realm Upgrade tavaninin esnemesi: + endless_upgrade_cap_per_floor x (F - 200). |
| `is_boss_floor(F)` | def | Her 10. kat ve F999 Boss katidir. |
| `is_milestone_floor(F)` | def | Her 50. kat ve F999 Milestone Boss katidir. |
| `region_index(F)` | def | 1..20; Endless (F201+) bolgeleri 1'den itibaren dongusel tekrar eder. |
| `boss_act2_mult(F)` | def | Act 2 Boss dayanikliligi: x boss_act2_growth^act2_steps(F) (F110 = 1 basamak ... F200 = 10; Endless'ta F200 |
| `boss_calm_s(F)` | def | Boss'un sakin acilis evresi (Round 56 B, karar 28 Aralik 2026): savasin ilk bu kadar saniyesinde Boss yalnizca |
| `boss_hp(F)` | def | Boss HP'si = taban HP x boss_hp_mult (Milestone ise ek carpan) x Act 2 carpani x suru carpani^boss_horde_share |
| `boss_hp_region(F)` | def | Act 1 Region Boss'unun bolge can carpani (Round 56 C): boss_hp_act1[bolge - 1], F act1_last_floor'a kadar; |
| `boss_coin_mult(F)` | def | Boss coin carpani (Milestone ise ek carpan). |
| `upg_dmg_mult(L)` | def | Upgrade hasar egrisi M(L) (Mouse Attack / Majimon Damage). |
| `upg_hp_mult(L)` | def | Hero Vitality egrisi V(L). |
| `upg_passive_mult(L)` | def | Pasif Upgrade egrisi P(L) = 1 + linear*L. |
| `upgrade_cost(line, L)` | def | Realm Upgrade satirinin (L+1). seviyesinin fiyati (L = mevcut seviye; round_coin ile tam sayi). Tavan serttir |
| `skill_mastery_mult(L)` | def | Skill Mastery (sk:<sinif>) egrisi: o sinifin skill hasari x(1 + bonus x L). |
| `shop_floor(F)` | def | Bu katin sonunda Tuccar gelir mi (savasilan katlarda; F5, F15, ...). |
| `shop_price_scale(F)` | def | Tuccar fiyatinin kat olcegi (karar 13 Aralik 2026 (6)): shop_price_floors kat sayisi bolge sayaci basina |
| `ware_price(unit, price, count)` | def | Tuccar malinin fiyati: unit = teklifin geldigi katin toplam MonCoin geliri; count = bu run'da ayni maldan alinan. |
| `class_power_cost(cid, L, mult)` | def | MajiMon Power satiri (cp:<sinif>) fiyati (kullanici hata listesi #4, 13 Aralik 2026 (16)): taban x sinifin price'i, |
| `class_power_growth(step)` | def | MajiMon Power satirinin kendi fiyat buyumesi: upgrade_cost_growth x price_step^class_power_growth_share. |
| `auto_strike_rate(level, speed_all)` | def | Auto-Strike vurus/sn: adim x (1 + seviye) x Attack Speed, tavan normal oyuncu hizinin auto_strike_max_mult kati. |
| `mouse_rate(level, speed_all)` | def | Beklenen Mouse vurus/sn: oyuncu elle tiklar (normal hiz x isabet); Auto-Strike bunu gecince o sayilir. |
| `class_units(L)` | def | Round 47 A (karar 17 Aralik 2026): sinif basina tek MajiMon, alim yok. Eski ordunun birim sayisinin yerini MajiMon |
| `evolve_row_mult(L)` | def | Evolved satirin carpani (Round 56 E): TOPLAM MajiMon Power seviyesinin her 10'unda x evolve_row_growth. |
| `evolved_units(L)` | def | Evolved formun birim esdegeri (Round 56 E, karar 28 Aralik 2026): Evolve tek alimdir, yildiz yok. Guc yalnizca |
| `fusion_units(L)` | def | Fusion Power satirinin (fp:<tarif>) carpani (Round 56 E): 1 + fp_unit_coef x L^fp_unit_exp (L0'da 1). Fusion'in gucu = |
| `evolve_cost(F, density, price, cost_mult)` | def | Evolve'un MonCoin fiyati (Round 56 E: tek alim, yildiz asamasi yok): o katin evolve_cost_floors katlik MonCoin |
| `fusion_power_cost(F, density, L, cost_mult)` | def | Fusion Power satirinin (fp:<tarif>) (L+1). seviyesinin fiyati (Round 56 E): baslangic katinin fp_cost_floors katlik |
| `fusion_cost(F, density, cost_mult)` | def | Bir Fusion tarifinin MonCoin fiyati (Round 56 E: tarif basina tek alim): o katin fusion_cost_floors katlik geliri. |
| `class_slot(order, cid)` | def | Bir element sinifinin fiyat yuvasi (Round 56 D): kacinci acildigi (0 = ilk); acilmamissa siradaki yuva. |
| `node_slot_cost(kind, slot, L)` | def | Yuva fiyatli Node'un NodeCoin fiyati (Round 56 D): kind = unlock (NodeCoin ucreti; 1 MutateCoin ayrica) / passive / |
| `node_level_cost(node, L, order)` | def | L = satin alinacak seviye (1..max). Fiyat her seviye icin AYRI yuvarlanir (inceleme maddesi). |
| `node_nc_fee(node, order)` | def | Unlock Node'unun MutateCoin'e EK NodeCoin ucreti (Round 56 D): k. acilan sinif slot_unlock_nc[k]; baska Node'da 0. |
| `floor_slots(density)` | def | Katin canavar yuvasi (karar 10 Aralik 2026 (5): dalga yok, kat tek akistir): floor_slots + density_slots x Crowd Densit… |
| `floor_coin_units(density, F, count)` | def | Katin ilk `count` yuvasinin (varsayilan hepsi) toplam coin carpani (Front = 1.0). Yuva i'nin rolu |
| `map_spawn_distance(F)` | def | Haritanin dogus mesafesi (GDD 2.3): ilk haritalar kucuk, canavar yakindan gelir; bolge basina buyur, tavanli. |
| `map_cap(F)` | def | Haritanin kapasitesi (GDD 2.3): sahnede ayni anda en cok bu kadar paket; fazlasi kapida bekler (Boss'ta sinir yok). |
| `map_speed_mult(F)` | def | Haritanin hiz carpani (GDD 2.3, karar 10 Aralik 2026 (7)): canavar her haritayi ayni surede gecer; buyuyen haritada |
| `slot_role(i, F)` | def | Yuva i'nin rolu: WAVE_PATTERN[(3i) mod 10]; rol acilis katindan once Ön Sıra. |
| `group_size(F, n_slots)` | def | Kalabalik akis (GDD 2.3, karar 10 Aralik 2026 (7)): bir grubun yuva sayisi = ceil(yuva / floor_groups(F)) (grup |
| `floor_groups(F)` | def | Katin grup sayisi (karar 13 Aralik 2026 (4)): F1'de floor_groups, kat basina esit artarak bolge dense_from_region'in |
| `slot_spawn_s(i, F, n_slots)` | def | Yuva i'nin kat basindan ortalama doğuş zamani (GDD 2.3, Round 47: rastgele dogus, grup yok): grup k = i // grup |
| `top_start_floor(record_boss)` | def | En yuksek baslangic kati (GDD 2.4, karar 12 Aralik 2026 (3): "bitirilen region'lar tekrar oynatilmasin"): |
| `head_start_moncoin(F, density, floors)` | def | Head Start (GDD 6): run'in baslangic katinin `floors` katlik MonCoin geliri (carpanlardan once). |
| `rebirth_enemy_dmg_mult(rebirths)` | def | Rebirth basina dusman hasari: x rebirth_enemy_dmg_mult^R (R0'da 1). Rebirth'in MonCoin carpani ana karakterin |
| `with_hands(pw, profile, boss)` | def | Savas gucune oyuncunun ELLE yaptigi seylerin ortalama etkisini ekler (sim oyuncusu: sim_interrupt kesme orani). |
| `boss_hands(pw, F)` | def | Boss'un yuklu saldirisinin ortalama etkisi (sim oyuncusu sim_interrupt kadarini keser): (baslangic sn, Boss'un |
| `chest_bonus()` | def | Savasilan bir katin sandiktan gelen ortalama ek coin payi (sim oyuncusu sim_chest_collect kadarini toplar). |
| `resolve_bonus(stacks)` | def | Resolve yukunun hasar / Max HP / Max Stamina payi (GDD 2.4): ilk resolve_late_from yuk resolve_per_stack, sonraki |
| `resolve_after_run(resolve, new_boss, lost)` | def | Run bitince Resolve yuku (GDD 2.4): bu run'da yeni bir Region Boss kesildiyse yariya iner (asagi yuvarlanir; |
| `trail_count(slots, trail_thin)` | def | Trail Memory ile gecilmis bir katin canavar yuvasi: round_half_up(yuva x (1 - azaltma)), azaltma tavanli. |
| `boss_floor_count(F, count)` | def | Boss katinda Boss'tan onceki akis (karar 13 Aralik 2026 (11)): yuvalarin boss_floor_stream'i (en az 1); diger katlar ay… |
| `trail_coin_scale(density, F, count)` | def | Seyreltilmis katta oldurme basina coin carpani: katin toplam coin'i butun yuvalardaki ile ayni kalir. |
| **§ 2) PROFIL ve RUN DURUMU** | bolum |  |
| `class Profile` | class |  |
| `Profile.__init__()` | def |  |
| `Profile.record_boss()` | def | Rekor Boss: bu dongude kesilen en yuksek Boss kati (0 = yok). Boss Pass ve Blitz buna gore calisir. |
| `Profile.lv(nid)` | def | Node seviyesi (alinmamissa 0). |
| `Profile.max_floor()` | def | Cikilabilecek en yuksek kat: ilk Rebirth'e kadar Act 1 sonu (F100), sonra Act 2 sonu (F200), Crown ile F999. |
| `Profile.gate_floor()` | def | Siradaki Rebirth basamagi: Boss'u kesilince 1 Rebirth hakki veren kat (100 + 10*R). Yalniz R0'da (F100, |
| `Profile.rebirth_rights()` | def | Bu dongude biriken, henuz kullanilmamis Rebirth hakki. |
| `class RunState` | class |  |
| `RunState.__init__(start_floor)` | def |  |
| `PCT_STATS_PREFIX` | sabit |  |
| `is_pct(stat)` | def | Stat carpimsal (pct) mi? Ayni kaynak toplanir, farkli kaynaklar carpilir. |
| `class Stats` | class |  |
| `Stats.__init__()` | def |  |
| `Stats.put(source, stat, value)` | def | Bir kaynaktan stat ekler; 'stat:a+b' iki ayri sinif statina bolunur. |
| `Stats.mult(stat)` | def | pct statin carpani: kaynak basina (1+toplam) degerlerinin carpimi. |
| `Stats.a(stat, default)` | def | Toplamsal statin degeri (add/count/flag). |
| `present_classes(run)` | def | Sahnede herhangi bir formu bulunan siniflar (kart havuzu filtresi icin). |
| `class_unlocked(profile, cid)` | def | Sinif acik mi (NajiMon: Awakening, digerleri: unlock_<sinif> Node'u). |
| `evolve_unlocked(profile, cid)` | def | Sinifin Evolve Node'u alinmis mi. |
| `passive_active(profile, e)` | def | Elementin pasif Node'u alinmis mi. |
| `build_stats(profile, run)` | def | Profil (Node, Rebirth, Eternal Power) + run (kart, pasif) kaynaklarindan Stats kurar. |
| **§ 4) SAVAS GUCU (Godot: ArmyPower.gd) — sim icin yaklasik ST/AoE ayrimi** | bolum |  |
| `crit_factor(chance, cdmg)` | def | Kritik beklenti carpani: 1 + sans x (kritik hasar - 1), sans tavanli. |
| `compute_power(profile, run, st, F, vs_boss)` | def | Doner: dict(mouse_st, mouse_aoe[list], maj_st, maj_aoe[list], mark, shred, execute, cc, hp, regen, dr) |
| **§ 5) KAT ve BOSS SAVASI (zaman adimli, dt=0.1 sn)** | bolum |  |
| `army_total_dps(pw)` | def | Ordunun tum hedeflere toplam saniyelik hasari (tek hedef + AoE yuvalari). |
| `overrun(enemies, pw, F)` | def | Ezici guc (Overrun): toplam DPS, katin toplam canini overrun_window(F) icinde eritiyor mu (kat aninda duser). |
| `make_floor(F, density, enemy_speed_mult, execute, rebirths, count, ramp)` | def | Bir katin canavar akisi (GDD 2.3, karar 10 Aralik 2026 (7)): yuvalar gruplar halinde slot_spawn_s'de haritanin |
| `fight(enemies, pw, run, profile, st, F, is_boss, rage, boss_regen, time_cap, harmless, kit, hands)` | def | Doner: ('win'\|'dead'\|'stall', sure, oldurulenler listesi). harmless=True: dusmanlar hasar vermez. |
| **§ 6) RUN-ICI SATIN ALMA POLITIKASI (Auto-Upgrade ile ayni mantik: en ucuz once)** | bolum |  |
| `form_weight(run)` | def | Sahnedeki formlarin agirligi (Round 56 E; Sovereign's Decree): Evolved form 1, Fusion fusion_weight. |
| `upgrade_cap(st, profile)` | def | Upgrade seviye tavani (taban + Node + Rebirth basina). |
| `spend(profile, run, st, F)` | def | Otomatik harcama algoritmasi (GDD §5.4): en ucuz aday (Upgrade satirlari, Evolve asamalari), Fusion en son. |
| `next_fusion(run)` | def | Siradaki alinabilir Fusion tarifi (Round 56 E): NovajiMon + iki farkli Evolved element, henuz alinmamis; en guclu |
| **§ 7) KART TEKLIFI (Godot: CardOffer.gd)** | bolum |  |
| `rarity_weights(profile, st)` | def | Card Luck seviyeleri ve Mythic Awakening ile nadirlik agirliklari. |
| `card_eligible(card, profile, run)` | def | Kart teklif havuzuna girebilir mi (yigin tavani ve gereksinim). |
| `make_offer(profile, run, st, n_choices, rng)` | def | Agirlikli, kopyasiz kart teklifi uretir. |
| `pick_card(offer)` | def | Sim oyuncusunun kart secim politikasi (nadirlik + guc etkisi puani). |
| `pick_card_auto(offer)` | def | Auto-Pick Cards kurali (oyundaki CardOffer.auto_pick ile ayni): en yuksek nadirlik, esitlikte en soldaki. |
| `grant_card_pick(profile, run, st, rng, choose, auto)` | def | Kart teklifi uretip birini secer ve run'a ekler (auto=True: Auto-Pick Cards kurali). |
| **§ 8) BIR RUN (Godot: RunManager.gd)** | bolum |  |
| `boss_mutatecoin(profile)` | def | Region Boss ilk kesiminde dusen MutateCoin: temel / Mutate Abundance I / Mutate Abundance II. |
| `rebirth_mc_mult(profile)` | def |  |
| `rebirth_nc_mult(profile)` | def |  |
| `boss_fight(profile, run, st, F, espeed, time_cap)` | def | F katinin Region Boss savasi (kit, yenilenme, ofke dahil). Doner: (sonuc, sure, oldurulenler, guc). |
| `start_army(profile, run)` | def | Round 47 A (karar 17 Aralik 2026): her run acik her siniftan tek MajiMon ile, temel formda baslar; Evolved Start |
| `do_run(profile, rng, start_floor, verbose)` | def | Tek bir run'i bastan sona oynatir (Momentum Climb: atlanan katlar / Cruise / yeni katlar, Boss, olum / Stamina |
| `finish_run(profile, run, verbose, rebirth)` | def | Run sonu: NC/Ascension/rekor guncellemesi ve istatistikler. |
| **§ 9) NODE / MC / RC SATIN ALMA POLITIKASI** | bolum |  |
| `MC_PRIORITY` | sabit | Round 56 D: Evolve'un ust Node'u Unlock (Passive degil), NovajiMon Evolve NodeCoin ile alinir (listede yok) |
| `RC_PRIORITY` | sabit |  |
| `node_parent_ok(profile, n)` | def | Ust Node sarti (GDD 6.2): ust Node en az 1 seviye. Basamak zincirinin ust basamagi icin daha siki kural yoktur |
| `node_available(profile, n)` | def | Node satin alinabilir mi (maks seviye, muhur, ust Node). |
| `is_survival_node(n)` | def | Can / zirh / yenilenme veren Node (etkisi olumlu bir SURVIVAL_STATS stati). |
| `nc_candidates(profile)` | def | Alinabilir NodeCoin seviyeleri: (fiyat, node) listesi. |
| `pick_node(profile, cands)` | def | Politikaya gore siradaki NodeCoin seviyesini secer; (fiyat, node) ya da None (alim yok). |
| `buy_mc_nodes(profile)` | def | MutateCoin Node'lari: oncelik sirasiyla, ust Node'u alinmis olanlar. Alinan sayiyi dondurur. |
| `buy_nodes(profile)` | def | Sim oyuncusunun Node alim politikasi; politika profile.policy (NODE_POLICIES). |
| `grant_rebirth_steps(profile, steps)` | def | Rebirth basamaklarini isler: sayac ve basamak basina RC (sifirlama yapmaz). |
| `do_rebirth(profile)` | def | Rebirth: biriken haklarin hepsi birden kullanilir (sayac, RC), sonra sifirlamalar ve korunan degerler. |
| **§ 10) TAM OYUN SIMULASYONU** | bolum |  |
| `simulate(seed, max_hours, stop_after_crown, verbose, policy, max_runs)` | def | Tek tohumla tam oyun simulasyonu (Crown'a, sure sinirina ya da run sinirina kadar); policy: NODE_POLICIES. |
| `summarize(prof)` | def | Simulasyon profilinden ozet metrikleri (saatler, Boss basina run, oranlar) cikarir. |

### tools/sim_report.py

_Dondurulmus dengenin simulasyon raporu -> tools/sim_results.json_

| Sembol | Tür | Açıklama |
|---|---|---|
| `one(seed)` | def |  |
| `endless_probe(seed)` | def | F200 sonrasi: Crown alindiktan sonra ENDLESS_EXTRA_H saat daha oyna; ulasilan kat ve RC. |
| `_dev_snapshot(prof, cap)` | def | Sim oyuncusunun profili, Godot DevSaves'in yukleyecegi bicimde. cap: R0 profillerinde Rekor bu Boss'ta kesilir |
| `dev_profiles(seed)` | def | F12 test profilleri (GDD §12.5): sim oyuncusunun Rekor Boss'u F50 / F90'a ilk ulastigi, ilk Rebirth'i yaptigi, |
| `playtest_rows(pool)` | def | Oyuncu tipi testi (playtest.py): her Node alim aliskanligi icin ozet satir. |
| `climb_stats(seeds)` | def | Momentum Climb: Rekor Boss bandina gore yeniden tirmanis (Rekor Boss'un ustune cikis) suresi ve Blitz payi. |

### tools/tester_mcp.py

_Tester MCP sunucusu: oyunu TestBridge (game/autoload/test_bridge.gd) uzerinden bir MCP istemcisine (Claude) arac olarak…_

| Sembol | Tür | Açıklama |
|---|---|---|
| `TOOLS` | sabit |  |
| `running()` | def | Oyun sureci ayakta mi. |
| `stop()` | def | Oyunu kapatir: once kopruden 'quit', sonra gerekirse sureci sonlandirir. |
| `send(cmd, timeout, **args)` | def | Kopruye bir komut yollar ve yanitini bekler (advance uzun surebilir; kopru real_limit ile kendisi doner). |
| `free_port()` | def | Bos bir yerel port. |
| `launch(profile, fresh, headless)` | def | Oyunu baslatir, kopruye baglanir ve ilk durumu dondurur. |
| `tidy(out)` | def | Yaniti kisaltir: olaylar cok ise gurultulu olanlar sayilir, kalanlarin sonu gosterilir. |
| `game_log(errors_only, lines)` | def | Oyun gunlugunun sonu; errors_only ise yalnizca hata / uyari satirlari ve ardindaki satir. |
| `call(name, a)` | def | Bir araci calistirir; sonuc JSON'a cevrilecek bir sozluktur. |
| `handle(msg)` | def | Bir JSON-RPC mesajini isler; bildirimler icin None doner. |
| `main()` | def | stdio dongusu: satir basina bir JSON-RPC mesaji. |

## 4. game/ (Godot projesi)

### game/autoload/audio.gd

_extends Node — Sound and music (GDD 13.3, TECHNICAL 4.22). Data: res://audio/index.json (tools/audio_import.py). Sound effects come_

| Sembol | Tür | Açıklama |
|---|---|---|
| `INDEX` | const | Generated sound table (see tools/audio.json for what each field means). |
| `POOL` | const | Players in the sound pool (the mixer's max_voices caps how many sound at once). |
| `DENSITY_DB` | const | Same-sound density: every copy already playing lowers a new one by this much (dB), so a crowd stays one layer. |
| `AUTO_DB` | const | Auto-Strike's landing is this much softer than a click's (automation stays in the background). |
| `UI_CLICK_WINDOW` | const | A sound effect started within this many seconds of a UI button press replaces the plain click. |
| `MP3_SHIFT_MAX` | const | Largest clock shift between the MP3 decoder and tools/audio_import.py (two 1152-sample frames at 48 kHz). |
| `SCREEN_KEYS` | const | Script file name of a screen -> screen_music key. |
| `_ready()` | func | Builds the sound pool and the two music players, loads the index and connects the game events. |
| `_exit_tree()` | func | On quit: stops every player and lets the streams go (nothing plays or stays loaded past the tree). |
| `stop_all(mute := false)` | func | Silences every sound and the music at once; mute also keeps anything new from starting (quit, tests). |
| `_load_index()` | func | Reads index.json and loads every stream that exists (music loops from loop_start to the file's end). |
| `_now()` | func | Seconds since start, also while paused. |
| `play(id: StringName, db_add := 0.0)` | func | Plays sound `id` unless its cooldown or voice limit says no; true when it started. |
| `_steal(prio: int)` | func | Oldest playing voice with a lower priority than prio (-1 when every voice matters as much). |
| `duck(amount_db: float, hold_s: float)` | func | Lowers the music by amount_db for at least hold_s (key moments; the largest duck wins). |
| `set_screen(c: Node)` | func | The current screen changed (main.gd::_set_screen); its music follows on the next frame. |
| `wanted_music()` | func | Track the game wants now: Boss fight, the run's region, or the screen's theme ("" keeps what plays). |
| `play_music(id: String)` | func | Crossfades to track id (the old one fades out; a track heard again soon resumes where it stopped). |
| `_process(delta: float)` | func | Every frame: follows the wanted track, runs the crossfade and the music duck (pause lowers it too). |
| `_old_id()` | func | Id of the track the old player still holds (for its gain while it fades out). |
| `_connect_events()` | func | Connects every EventBus signal that makes a sound. |
| `_on_boss_charge(what: StringName, _p: Vector2, _v: float)` | func | The Boss's charged attack: it starts, lands (not broken) or is broken by the player. |
| `_boss_skill()` | func | A Boss ability (decided at the frame's end: when the charged attack started in the same moment, it speaks alone). |
| `_on_hero_hp(hp: float, max_hp: float)` | func | The hero lost health: a dull thud (small regen ticks and full heals are silent). |
| `_on_mouse_landed(_p: Vector2, manual: bool, crit: bool)` | func | A Mouse spell landed: the crit sound replaces the hit; Auto-Strike's hits sound softer than the player's clicks. |
| `_on_majimon_hit(cid: String, _evolved: bool, _enemy: Dictionary, skill: bool, primary: bool)` | func | A Majimon skill landed on its main target: the element's sound (basic attacks are silent; GDD 13.3). |
| `_on_state(state: int)` | func | Run state changes: the Boss appears, or Start Floor ends the Revive stop. |
| `_on_run_ended(reason: StringName, _f: int)` | func | End of a run: victory at the F100 gate or the Crown, silence on Retreat, otherwise defeat. |
| `_on_node_added(n: Node)` | func | Every button clicks softly, unless a more telling sound (buy, Node, card...) started with the same press. |
| `_on_button_pressed()` | func | A button was pressed: the plain click, unless a more telling sound just started. |

### game/autoload/event_bus.gd

_extends Node — Global signal hub: game logic emits, UI listens. Holds no state._

| Sembol | Tür | Açıklama |
|---|---|---|
| `enemy_killed(role: StringName, coins: float, is_boss: bool)` | signal | An enemy died; coins already include all multipliers. |
| `enemy_fell(pos: Vector2, role: StringName, is_boss: bool)` | signal | A dead enemy left the field at a world position (display: its death clip plays there). |
| `fight_cleared(floor_num: int)` | signal | Every enemy of a floor's stream is dead (before its boss, if any). |
| `floor_cleared(floor_num: int)` | signal | A floor is done: its stream and its boss (or Boss Pass), if any. |
| `boss_killed(floor_num: int, first_in_cycle: bool)` | signal | A floor boss was killed in combat. |
| `boss_passed(floor_num: int)` | signal | A floor boss was skipped by Boss Pass (rewards still given). |
| `card_offered(card_ids: Array, rerolls_left: int)` | signal | A card offer was generated for the oldest pending card. |
| `currency_changed(currency: StringName, value: float)` | signal | A currency balance changed (moncoin, nodecoin, mutatecoin, rebirthcoin). |
| `run_state_changed(state: int)` | signal | The run state machine entered a new state. |
| `run_ended(reason: StringName, floor_num: int)` | signal | The run ended; reason is death, exhausted, retreat, cap, gate, crown or f999. |
| `rebirth_right_earned(rights: int)` | signal | An Act 2 Rebirth step boss fell: a Rebirth right was banked and the run goes on (rights = waiting now). |
| `rebirth_done(rebirths: int)` | signal | A rebirth finished. |
| `card_earned(pending: int)` | signal | A card right was earned (every card_every_floors floors). |
| `hero_hp_changed(hp: float, max_hp: float)` | signal | Hero health changed. |
| `stamina_changed(stamina: float, max_stamina: float)` | signal | Stamina changed (run clock, GDD 2.6). |
| `nodes_changed()` | signal | A Normal Node level was bought or refunded. |
| `mouse_struck(pos: Vector2, radius: float)` | signal | A mouse strike landed (world position, radius) for the strike ring effect. |
| `mouse_cast(target: Vector2, manual: bool)` | signal | A Mouse spell left the hero's hand toward a world point (the hero's cast clip); manual = a click, not Auto-Strike. |
| `mouse_landed(pos: Vector2, manual: bool, crit: bool)` | signal | A Mouse spell's damage was dealt (after mouse_struck): manual = a click, crit = it struck at least one critical hit. |
| `run_intro(kind: StringName, seconds: float)` | signal | A fresh run waits `seconds` before its first wave while the hero's intro clip plays (kind: revive or get_up). |
| `damage_dealt(pos: Vector2, amount: float, crit: bool)` | signal | Damage was dealt to an enemy (world position) for floating numbers. |
| `blitz_started(from_floor: int, to_floor: int, seconds: float)` | signal | The Blitz scene started: floors from_floor..to_floor are crossed without a fight in `seconds` (GDD 2.4). |
| `blitz_finished(from_floor: int, to_floor: int, moncoin: float, nodecoin: float)` | signal | Revive skipped floors from_floor..to_floor (finished regions, GDD 2.4): they pay no coins; moncoin is the Head |
| `boss_charge(what: StringName, pos: Vector2, value: float)` | signal | Boss charged attack (GDD 3.4): what = start (weak point at pos, seconds to break it), broken, hit (damage dealt). |
| `auto_strike_toggled(on: bool)` | signal | The Merchant arrived with an offer of wares (GDD 5.4.1). |
| `shop_offered(ware_ids: Array)` | signal |  |
| `ware_bought(ware_id: String)` | signal | A ware was bought from the Merchant. |
| `chest_dropped(pos: Vector2, seconds: float)` | signal | A chest dropped on the field at pos; it waits `seconds` for a click. |
| `chest_opened(pos: Vector2, moncoin: float, nodecoin: float)` | signal | A chest was opened by a click: the coins it paid. |
| `floor_overrun(floor_num: int)` | signal | The army overruns this floor: it falls at once (no Stamina cost, no transition). |
| `majimon_attacked(cid: String, evolved: bool, target: Vector2, skill: bool, bolts: int)` | signal | A Majimon form attacked one target (skill = true for its skill; bolts = volley bolts flying to it); the world view draws the shot. |
| `enemy_struck(enemy: Dictionary)` | signal | An enemy's attack landed on the hero, in the step its HP drops (display only, MC Round 27: monster sprites carry no |
| `hero_hit(amount: float)` | signal | The hero lost `amount` HP in this step (every source summed; display: number, tint and hurt pose). |
| `majimon_skill_cast(cid: String, evolved: bool, enemy: Dictionary, seconds: float)` | signal | A Majimon form cast its skill (MC Round 27): the spell flies from the form to `enemy` for `seconds`; the damage and |
| `majimon_hit(cid: String, evolved: bool, enemy: Dictionary, skill: bool, primary: bool)` | signal | A Majimon attack or skill struck an enemy record (primary = its main target; the view plays the hit / skill effect). |
| `majimon_skill_area(cid: String, evolved: bool, areas: Array, points: Array[Vector2])` | signal | A Majimon skill struck its area (GDD 4.1): areas [[shape, size px], ...] (content.SKILL_SHAPES), points = world |
| `boss_ability(id: String)` | signal | The Region Boss used a kit ability (boss_abilities.json id): HUD toast and world effects. |
| `projectile_destroyed(pos: Vector2)` | signal | A Mouse strike shot down a boss projectile (world position). |
| `boss_phase()` | signal | A Milestone Boss entered Phase 2 (GDD 3.4). |
| `boss_rage()` | signal | The Boss's calm opening ended (Round 56 B): it enters Rage, its abilities and the charged attack start now. |
| `card_effect(kind: StringName, pos: Vector2, radius: float)` | signal | A card mechanic fired (kind: chain, kinetic, echo, nova, astral, poison_wave, freeze, frenzy, vampiric) at a world |
| `card_picked(card_id: String, auto: bool)` | signal | A card was added to the run (auto = Auto-Pick). |
| `army_changed()` | signal | Units were bought or a class evolved; stats and the army rebuild. |
| `class_evolved(cid: String, bonus: int)` | signal | A class evolved (Round 56 E: one purchase); bonus = free Power levels from Twin Evolution (0 without it). |
| `fusion_made(fid: String, discovered: bool)` | signal | A Fusion recipe was bought (GDD 4.5): recipe id, first time in the collection. |
| `rb_bought(id: String)` | signal | A Rebirth node was bought (or an Eternal Power level). |
| `achievement_unlocked(id: String)` | signal | An achievement was unlocked (GDD 14.6); SteamBridge reports it, the toast shows it. |
| `profile_loaded()` | signal | A profile slot was loaded (or started fresh). |
| `moncoin_paid(amount: float)` | signal | MonCoin was paid into the run (kills, Boss reward, Boss Pass, chest); the balance log counts income from it. |
| `node_bought(id: String, level: int, cost: float, fee: float)` | signal | One node level was bought (cost in its own currency); the balance log writes it. |
| `test_clicker_toggled(on: bool, cps: int)` | signal | The TEST-ONLY click simulator was turned on (or changed its rate) or off; the balance log writes it. |

### game/autoload/game_data.gd

_extends Node — Read-only game data loaded once from res://data/*.json (generated by tools/export_json.py)._

| Sembol | Tür | Açıklama |
|---|---|---|
| `SCHEMA_VERSION` | const | Schema version this build expects in params.json. |
| `DATA_DIR` | const | Folder that holds the generated JSON files. |
| `INT_PARAMS` | const | params.json keys that are written as integers. |
| `_init()` | func | Loads data as early as possible so other autoloads can use it. |
| `load_all()` | func | Loads every data file and builds the lookup indexes; safe to call twice. |
| `stat_kind(stat: String)` | func | Returns the base stat kind ("pct", "add", "count", "flag") of a stat key such as "class_dmg_pct:fire". |
| `region_for_floor(floor_num: int)` | func | Returns the region record (1..20) for a floor. |
| `_read(file_name: String)` | func | Reads and parses one JSON file from DATA_DIR. |

### game/autoload/profile.gd

_extends Node — Persistent player state (GDD 14.3); the single source of truth outside a run. SaveManager writes it._

| Sembol | Tür | Açıklama |
|---|---|---|
| `TEMPLATE_SLOTS` | const | Node Template slots (GDD 6.1). |
| `STAT_KEYS` | const | Lifetime counters kept in the save (achievements read them). |
| `DEFAULT_AUTOMATION` | const | Automation choices kept in the profile (GDD 5.4): Realm Auto switches, Auto-Fusion Favorite, Fusion Reserve share, |
| `DEFAULT_SETTINGS` | const | Settings that do not change the game (GDD 12.3); the Settings screen edits them. |
| `reset()` | func | Clears everything (new profile). |
| `_ready()` | func | Makes the reset state valid before the first save is read; counts Evolves (and Evolved classes) for the lifetime |
| `new_seed()` | func | A fresh random profile seed (new profile). |
| `run_seed()` | func | Seed of the next run: derived from the profile seed and the run count. |
| `hint_once(id: String)` | func | First call for a hint id returns true and marks it seen (FTUE hints show once per profile, GDD 12.4). |
| `bump(stat: String, v: float = 1.0)` | func | Adds to a lifetime counter. |
| `to_dict()` | func | The profile as save JSON (GDD 14.3 schema); run is added by SaveManager. |
| `from_dict(d: Dictionary)` | func | Restores the profile from save JSON (JSON numbers come back as float: ints are converted). |
| `save_template(i: int)` | func | Stores the current tree in a template slot (GDD 6.1). |
| `apply_template(i: int)` | func | Applies a template: free respec, then the template's node levels bought cheapest first while the balance lasts. |
| `node_stat(stat: String)` | func | Sum of an "add" or "count" stat over the owned Nodes alone (no run, no cards), capped like StatSystem.add. |
| `node_level(id: String)` | func | Current level of a Normal Node (0 if not bought). |
| `record_boss()` | func | Record Boss: highest boss floor killed in this rebirth cycle (0 = none). |
| `has_rb(id: String)` | func | True when a Rebirth node is owned. |
| `class_unlocked(cid: String)` | func | Class is unlocked: NajiMon by the Root, the others by their Unlock node (GDD 4.2). |
| `evolve_unlocked(cid: String)` | func | The class's Evolve node is owned (GDD 4.3). |
| `evolved_start(cid: String)` | func | The class's Evolved Start node is owned (Round 47 B): its MajiMon starts every run Evolved. |
| `passive_active(cid: String)` | func | The element's passive node is owned (NajiMon has none; GDD 4.4). |
| `focus_on(cid: String)` | func | True when the class's volley hits one enemy (Focus); false when its bolts split across nearby enemies (Spread). |
| `toggle_focus(cid: String)` | func | Switches a class between Focus and Spread (kept across runs). |
| `backline_classes(count: int)` | func | Classes that may hit the back row directly: the player's picks, filled in class order up to the Backline Focus count. |
| `add_nodecoin(v: float)` | func | Adds NodeCoin earned in a run (written at once, GDD 2.5). |
| `add_mutatecoin(v: int)` | func | Adds MutateCoin. |
| `node_parent_ok(id: String)` | func | True when the parent of a node has at least one level (root has no parent; GDD 6.2). A chain step (Endurance II) has |
| `node_barred_by(id: String)` | func | Id of an owned node that excludes this one (mutually exclusive paths, GDD 6.6), or "" when none does. |
| `node_level_cost(id: String, L: int)` | func | Price of level L of a node in its own currency (GDD 6.6, Round 56 D): the Passive, Affinity and Evolved Start of an |
| `node_next_cost(id: String)` | func | Price of the next level of a node, or -1 when maxed. |
| `node_next_fee(id: String)` | func | NodeCoin fee an Unlock node costs next to its MutateCoin (GDD 6.6, Round 56 D): by the number of classes unlocked |
| `can_buy_node(id: String)` | func | True when the next level can be bought now. |
| `buy_node(id: String)` | func | Buys one level of a node; returns true on success. |
| `node_refund(id: String)` | func | What the owned levels of a node cost: the recorded payment (node_paid), else its list prices (a save from before |
| `respec()` | func | Free respec: refunds every node except the root (GDD 6.1) with exactly what was paid for it, and clears the class |
| `discover_fusion(fid: String)` | func | Adds a recipe to the Fusion Collection; true when it is new (GDD 4.5). |
| `toggle_favorite(fid: String)` | func | Adds or removes a discovered recipe from the favourites (Auto-Fusion Favorite makes them). |
| `excluded(cid: String)` | func | The class is in Excluded Classes: auto-spend never buys or evolves it (manual buys stay free; GDD 5.4). |
| `toggle_exclude(cid: String)` | func | Adds or removes a class from Excluded Classes. |
| `mutate_tier()` | func | MutateCoin tier of Region Boss first kills: 0 base, 1 Mutate Abundance I, 2 Mutate Abundance II. |
| `rebirth_rights()` | func | Rebirth rights waiting in this cycle (GDD 7.1): one per Rebirth step boss killed (F100, F110 ... F190). |
| `rebirth_ready()` | func | A Rebirth right waits (the Rebirth button stays on the Node screen until it is used; GDD 7.1). |
| `grant_rebirth_steps(steps: int)` | func | Applies Rebirth steps without any reset: the count and the Rebirth Coin of each step (the Crown uses it for rights |
| `do_rebirth()` | func | Rebirth (GDD 7.2, sim.do_rebirth): every waiting right is used at once (count and RC up by that many steps, at |
| `rc_tree_complete()` | func | The 16 RC nodes (Crown and Eternal Power excluded) are all owned. |
| `can_buy_rb(id: String)` | func | A Rebirth node may be bought now: RC enough and parent owned; the Crown comes only with the Relic; Eternal Power |
| `buy_rb(id: String)` | func | Buys a Rebirth node (Eternal Power: one more level); returns success. |
| `take_relic()` | func | F200 boss (GDD 7.4): the Aurelia Sovereign Relic drops and opens the Crown of Eternity (Endless follows). |
| `fill_template(i: int)` | func | Auto-Node Architect (GDD 7.3): buys the selected template's missing levels cheapest first while the balance lasts |
| `_auto_toggle_on(stat: String)` | func | An automation switch starts on when its node is first bought (GDD 18.2). |

### game/autoload/rng.gd

_extends Node — The only sources of randomness: combat, card offers and Twin Evolution._

| Sembol | Tür | Açıklama |
|---|---|---|
| `seed_run(run_seed: int)` | func | Seeds all three generators from one run seed. |
| `get_states()` | func | Returns the generator states for saving. |
| `set_states(s: Dictionary)` | func | Restores generator states from a save. |

### game/autoload/run_manager.gd

_extends Node — Run state machine and fixed-step combat loop (GDD 2.3, 15.4, 15.5)._

| Sembol | Tür | Açıklama |
|---|---|---|
| `State` | enum | Run states; transitions only through _enter(). Boss Pass is instant (no state of its own). PREP is the Revive stop |
| `Zone` | enum | Momentum Climb zone of the current floor (GDD 2.4); the skipped floors below the start floor are never played. |
| `DT` | const | Fixed simulation step (60 Hz physics). |
| `SPEND_EVERY_S` | const | Auto-buy looks at the shop at most this often in a fight (seconds; a step-by-step check costs too much with hordes). |
| `_physics_process(_delta: float)` | func | Runs combat steps at the fixed rate, speed times per frame. |
| `start_run(start := 0)` | func | Starts a new run (Revive, GDD 2.4) with one MajiMon per unlocked class on the chosen start floor (0 = the highest): the finished regions |
| `first_kill_soft()` | func | Enemy hit multiplier until the run's first kill (GDD 3.5, decision 12 Dec 2026 (3)): a slow clicker still gets a first NodeCoin. |
| `first_run_soft()` | func | The profile's very first run is forgiving (decision 13 Dec 2026 (5)): monster hits x first_run_dmg_mult all run long. |
| `boss_hit_cap()` | func | Most one Boss blow may take (decision 13 Dec 2026 (5)): boss_hit_cap_pct of Max HP, boss_hit_cap_milestone_pct on |
| `max_start_floor()` | func | Highest floor a run may start on (GDD 2.4, decision 12 Dec 2026 (3): finished regions are not played again): the first |
| `start_floors()` | func | Floors the Node Tree offers as the start (GDD 2.4): F1 and the first floor of every region up to the first unfinished one. |
| `_enter_prep(snap: Dictionary = {})` | func | Revive stop (GDD 2.4): the run waits on its start floor, nothing spawns and no Stamina is spent, until Start Floor |
| `leave_prep()` | func | Start Floor (HUD button, Auto Floor Start): the Revive stop ends; the hero enters at full health and Stamina |
| `auto_start_on()` | func | Auto Floor Start (Node + Auto strip switch, GDD 6): the Revive stop ends by itself (Auto-Upgrade spends first when on); |
| `begin_intro(kind: StringName)` | func | Revive: holds the fresh run for revive_pause_s while the hero's intro clip plays (real time, display only; the |
| `_reset_run_side()` | func | Clears the per-run helpers of RunManager (combat, army, card timers). |
| `start_army()` | func | Round 47 A (decision 17 Dec 2026): one MajiMon of every unlocked class in base form; an Evolved Start node starts it |
| `fix_old_army(r: RunState)` | static func | A run saved before Round 47 (units bought one by one) fits the one-MajiMon rule (Round 49): an unlocked class with |
| `resume(saved: Dictionary)` | func | Continues a saved run from the start of its floor (GDD 14.3): the floor snapshot, then the live card state and |
| `save_dict()` | func | The run part of the save: floor snapshot plus live card state; null between runs. |
| `suspend()` | func | Leaves the Realm for the main menu mid-run: the run stops here (the save resumes it from the floor start). |
| `retreat()` | func | Ends the run safely (Retreat button). |
| `refresh_hero_max_hp()` | func | Recomputes hero max HP (a whole number, GDD 3.9). When it grows in a run (Vitality, a card, a ware, a class whose |
| `refresh_max_stamina(grow_current: bool = false)` | func | Recomputes Max Stamina from Endurance Nodes and the Record Boss steps of this cycle (GDD 2.6). In a run only the |
| `stamina_draining()` | func | Stamina is draining now: floor fights, Boss fights (decision 12 Dec 2026 (3)) and floor transitions cost Stamina; |
| `stamina_drain_per_s()` | func | Stamina spent per second on the current floor (region rate x Node multiplier x Run Fatigue x region-start ramp x |
| `floor_ramp()` | func | Region-start ramp of the current floor on enemy HP and damage (Formulas.start_ramp, decision 13 Dec 2026). A start |
| `_stamina_tick(dt: float)` | func | Spends Stamina for this step; at 0 the run ends as "exhausted". Returns true when it ended. In a Region Boss fight |
| `combat_step(dt: float)` | func | One fixed combat step in the GDD 15.4 order. |
| `_boss_kit_tick(dt: float)` | func | Boss kit step (GDD 3.4): ability hits in normal-hit multiples go through armor and rage like normal hits; |
| `click(at: Vector2)` | func | A manual click at a world point: one Mouse strike, at once (GDD 3.7). The player strikes as often as they click; |
| `_mouse_tick(dt: float, fighting := true)` | func | Mouse strikes (GDD 3.7): every manual click casts a spell; Auto-Strike adds its own spells under the cursor at |
| `auto_strike_rate()` | func | Auto-Strike strikes per second right now (0 without the Node). |
| `auto_strike_on()` | func | Auto-Strike is owned and its switch is on (Realm Auto strip; right click in the field toggles it). |
| `toggle_auto_strike()` | func | Turns the Auto-Strike switch on or off (right click, Auto strip); false when the Node is not owned. |
| `mouse_single()` | func | True while the Mouse strike hits one target only: no Mouse area bonus yet (GDD 3.7). |
| `mouse_area()` | func | Mouse area multiplier: the mouse_area_pct bonuses x the floor's built-in area (Formulas.mouse_floor_area). |
| `_cast(target: Vector2, manual := false)` | func | Casts one Mouse strike at a world point: the spell leaves the hero and lands after mouse_bolt_s. A single-target |
| `_bolt_tick(dt: float)` | func | Moves the spells in flight (a single-target spell follows its enemy) and lands those that arrive. |
| `_land(b: Dictionary)` | func | A Mouse spell lands: damage to its target (single) or to every enemy in its circle (area), Chain Strike, and boss |
| `_sim_mouse_target(act: Array[Dictionary])` | func | Mouse target of the simulated player (sim.fight): the nearest Back Row enemy while a front row stands (Majimon |
| `_chain_strike(at: Vector2, struck: Array[Dictionary])` | func | Chain Strike: every chain_strike_every-th strike also hits the nearest enemies outside the strike circle. |
| `_card_tick(dt: float)` | func | Card timers each step: Soul Siphon frenzy and Circle of Rebirth overheal set the all-damage multiplier. |
| `_heal(amount: float)` | func | Heals the hero in whole points (the fraction waits in heal_acc); the part above max HP feeds Circle of Rebirth. |
| `_on_executes(n: int)` | func | Executes this step: Circle of Rebirth heal, Soul Siphon frenzy. |
| `_card_mods()` | func | Combat modifiers of the run's cards (CombatSim.mods); "all" is set every step by _card_tick. |
| `_mouse_damage(vs_boss: bool)` | func | Mouse hit damage before crit and resistance (GDD 3.7). |
| `_collect_dead()` | func | Pays the members of packs that fell this step and removes dead enemies (NodeCoin goes to the profile at once). |
| `_pay_members(e: Dictionary, n: int, last: bool)` | func | n members of enemy e fell: their share of its coin is paid, they count as kills and each leaves a body. |
| `_pay(units: float, of_floor := 0, acc: Dictionary = {}, last := true)` | func | Pays front-equivalent coin units of the current floor (or of floor `of_floor`, for a chest opened later); returns |
| `regen_per_s()` | func | Hero HP regenerated per second (capped share of max HP); also shown on the HUD. |
| `_hero_tick(dt: float, incoming: float)` | func | Regen then damage; Second Wind once per run; death ends the run. |
| `boss_enraged()` | func | True once the Boss on the field has left its calm opening (GDD 3.4, Round 56 B): the HUD shows the Rage badge. |
| `rage_mult()` | func | Floor or boss rage multiplier for the current fight (GDD 3.4). |
| `floor_hit(F: int)` | static func | The floor's typical hit (GDD 3.5): a front-row monster's base damage times the Rebirth enemy multiplier; armor |
| `damage_reduction()` | func | Share of every hit armor cuts on this floor (GDD 3.5, decision 12 Dec 2026 (3)): A / (A + armor_k x floor hit / Max HP), |
| `taken_reduction()` | func | Share of a normal hit the hero does not take (armor). |
| `_charge_tick(dt: float, other := 0.0)` | func | Boss charged attack (GDD 3.4): from boss_charge_first_s on, every boss_charge_every_s the Boss charges for |
| `_break_charge()` | func | The player clicked the weak point in time: the charge is broken and the Boss is staggered (it does not attack and |
| `dev_chest(open := false)` | func | Developer: drops a chest now, or opens the first waiting one (screenshots of the chest animations). |
| `_drop_chest(force := false)` | func | Chest (GDD 3.10): a fought floor may drop one when its last enemy falls; it waits chest_life_s for a manual click. |
| `_merchant_visit()` | func | Merchant (GDD 5.4.1): at the end of a fought floor F5, F15, ... three wares are offered; one may be bought. The |
| `_open_offer()` | func | Rolls the Merchant's offer for the current floor and announces it. |
| `dev_shop()` | func | Developer: the Merchant comes now, with enough MonCoin for one ware (screenshots). |
| `_chest_tick(dt: float)` | func | Chests fade when their time is up. |
| `_open_chest(i: int)` | func | Opens chest i: pays its share of the coins of the floor it dropped on. |
| `_endless()` | func | The current floor is an Endless floor (above F200): the caps stretch (GDD 8.1). |
| `_transition_time()` | func | Floor transition time by zone (Cruise / normal), shortened by the Swift March node; an Overrun floor has none. |
| `creatures_left()` | func | Creatures of the current stream still standing or waiting at the gate (HUD; the boss and its adds do not count). |
| `_floor_count(F: int)` | func | Enemy slots of floor F: every slot on new ground, Trail Memory's thinned count on a Cruise floor (GDD 2.4). |
| `_begin_floor()` | func | Sets up a new floor and picks its Momentum Climb zone (GDD 2.4). |
| `_skip_floor(F: int)` | func | Skips one floor of a finished region at Revive (GDD 2.4): it pays no coins; a boss floor counts as a Boss Pass |
| `_try_overrun()` | func | Overrun (GDD 2.4): on floors up to the Record Boss (Round 56 C: New Ground is always fought), when the army's total |
| `army_dps()` | func | Expected total damage per second of Mouse and army (sim.army_total_dps), used for Overrun. |
| `_start_fight()` | func | Starts the current floor's enemy stream (GDD 2.3). |
| `_on_floor_fight_cleared()` | func | Called when every enemy of the floor's stream is dead (or the Overrun floor fell): chest and Merchant on a fought |
| `dev_boss(F: int)` | func | Developer: jump straight to the boss of floor F (manual tests and screenshots). |
| `_boss_heal()` | func | Boss kill and Boss Pass heal (decision 13 Dec 2026 (4), no full refill): + boss_kill_heal_pct of Max HP, at most Max HP. |
| `_boss_pass()` | func | Boss Pass: a boss already killed this cycle steps aside; coins, a heal and the Endless Ascension charge, no |
| `_on_boss_killed()` | func | Boss reward order (GDD 15.5): coins (already paid) -> MC on first kill (Mutate Abundance tier) -> Endless RC and |
| `_floor_done()` | func | Floor finished: card right every card_every_floors floors, then the floor transition (an Overrun floor has none: |
| `_card_right(F: int, pick_now: bool)` | func | Card Milestone (GDD 9.1): floor F banks a card right every card_every_floors floors; a floor replayed after a quit |
| `_end(reason: StringName)` | func | Ends the run and updates the profile. NodeCoin comes only from kills: a run with no kill pays none (decision |
| `auto_pick_on()` | func | Auto-Pick Cards is bought and its Auto strip switch is on. |
| `card_offer()` | func | The offer of the oldest waiting card right, made on first look and kept until a pick (Later keeps it; GDD 9.1). |
| `pick_card(id: String, auto := false)` | func | Adds one stack of a card from the current offer. Double Card (GDD 9.4) may keep the rest of the offer for one more |
| `reroll_cards()` | func | Card Reroll Node: a fresh offer for the same right (not during a Double Card pick). |
| `auto_pick_cards()` | func | Auto-Pick Cards: picks every waiting right by the highest-rarity rule (Double Card included). |
| `_enter(s: State)` | func | The only place that changes state. |
| `_refresh_stats()` | func | Rebuilds stats when sources changed (once per step at most). |
| `_ready()` | func | Marks stats dirty when the Node tree or the army changes. |
| `mark_dirty()` | func | Stats, passives and army shooters rebuild before the next combat step. |

### game/autoload/save_manager.gd

_extends Node — Save files (GDD 14.3): one JSON per profile slot, atomic write (.tmp -> .bak -> .json), .bak fallback, version migratio…_

| Sembol | Tür | Açıklama |
|---|---|---|
| `SAVE_VERSION` | const | Current save format; migrate() lifts older files step by step. |
| `SLOTS` | const | Profile slots (0..SLOTS-1). |
| `_notification(what: int)` | func | Saves on quit (window close) so the floor's NodeCoin guard and card state are current. |
| `path(s: int, ext: String)` | func | Path of a slot file with an extension (json, bak, tmp). |
| `request_save()` | func | Asks for a save at the end of this frame (several triggers in one frame write once). |
| `_flush()` | func | Deferred write of a requested save. |
| `save_now()` | func | Writes the active slot now (no-op when autosave is off). |
| `build()` | func | The whole save document: profile plus the run in progress (null between runs). |
| `write_slot(s: int, data: Dictionary)` | func | Atomic write: .tmp is written and closed, the old .json becomes .bak, then .tmp becomes .json. |
| `read_slot(s: int)` | func | Reads a slot: the .json, or the .bak when the .json is missing or broken; {} when neither parses. |
| `migrate(data: Dictionary)` | func | Lifts an older save to SAVE_VERSION one version at a time. |
| `_to_v3(data: Dictionary)` | func | Version 3 (Round 56 E, GDD 4.3, 4.5): Evolve and Fusion are one purchase each, no stars. A run saved mid-way keeps |
| `_to_v2(data: Dictionary)` | func | Version 2 (Round 56 D, GDD 6.6): node prices follow the order the classes were unlocked in. An old save gets the |
| `load_slot(s: int)` | func | Loads a slot into Profile (a fresh profile when the slot is empty) and makes it active; returns the saved run or null. |
| `delete_slot(s: int)` | func | Deletes a slot's save files (.json, .bak, .tmp): the slot is empty again (GDD 14.3). The caller reloads the active |
| `slot_info(s: int)` | func | Short facts of a slot for the profile picker ({} when empty). |
| `guides_seen()` | func | Guides already shown on this computer (MC Round 22, user: once per account, not per profile): id -> true. Kept in |
| `mark_guide(id: String)` | func | Records a shown guide for every profile (only when saving is on: tests and the test profile write nothing). |
| `reset_guides()` | func | Forgets every shown guide (Settings: Show guides again). |
| `_write_account()` | func | Writes account.json (data shared by all profiles). |
| `_write_meta()` | func | Remembers the last active slot. |
| `last_slot()` | func | Last active slot (0 when unknown). |

### game/autoload/stat_system.gd

_extends Node — Stat aggregation (GDD 3.6 / 15.3): pct stats add within a source and multiply across sources._

| Sembol | Tür | Açıklama |
|---|---|---|
| `rebuild(run: RunState)` | func | Rebuilds all sources from the profile and the current run (run may be null). |
| `_add_passives(run: RunState)` | func | Element passives of classes on the field (GDD 4.4): base x P(L) x Evolved bonus x stacking x passive power. |
| `put(source: String, stat: String, v: float)` | func | Adds a value from one source; "stat:a+b" is split into two class stats. |
| `mult(stat: String)` | func | Product over sources of (1 + sum within source). |
| `add(stat: String)` | func | Plain sum, capped by stats.json (Endless caps are applied by callers). |
| `raw(stat: String)` | func | Plain sum without the stats.json cap (callers apply their own cap, as sim.py does). |
| `flag(stat: String)` | func | True when a flag stat is on. |

### game/autoload/steam_bridge.gd

_extends Node — Steamworks wrapper (GDD 14.6): uses GodotSteam when its "Steam" singleton exists and Steam starts; otherwise it is_

| Sembol | Tür | Açıklama |
|---|---|---|
| `CHECK_SIGNALS` | const | EventBus signals after which achievement conditions may have changed (kills are counted per floor). |
| `_ready()` | func | Starts Steam when GodotSteam is present and listens for events that can unlock achievements. |
| `_process(_delta: float)` | func | Steam callbacks every frame while Steam runs. |
| `queue_check()` | func | Checks the achievement conditions once at the end of this frame (several events in one frame check once). |
| `_check()` | func | Deferred achievement check. |
| `_report(id: String)` | func | Reports one unlocked achievement to Steam. |
| `sync_all()` | func | Re-sends every achievement of the loaded profile (Steam ignores ones already set), then checks for new ones. |

### game/autoload/telemetry.gd

_extends Node — Balance log (test telemetry): one CSV per game session and one summary CSV per run under user://telemetry, each with a_

| Sembol | Tür | Açıklama |
|---|---|---|
| `DIR` | const | Folder of the log files (tests point `dir` elsewhere). |
| `COLUMNS` | const | Columns of the session log. |
| `SUMMARY_COLUMNS` | const | Columns of a run summary. |
| `TICK_S` | const | Run seconds between two coins_tick rows. |
| `NOTICE_S` | const | Seconds the F9 notice stays on screen. |
| `BURST_S` | const | burst_damage (MC Round 18b): logged when the hero loses more than BURST_SHARE of Max HP within BURST_S of play time. |
| `BURST_SHARE` | const |  |
| `BURST_GAP_S` | const | Least play time between two burst_damage rows (one burst is one row). |
| `_ready()` | func | Opens the log before the main scene starts its first run (the test scene writes nothing); F9 works while the game |
| `_start(force := false)` | func | Creates this session's log file and starts listening; `force` opens it in the test scene too. |
| `_listen(on: bool)` | func | Connects (or disconnects) the EventBus signals the log listens to. |
| `_stop()` | func | Closes the session log and stops listening (game exit; tests close theirs). |
| `_exit_tree()` | func | Closes the session log. |
| `_close()` | func | Closes the session log and its mirror copy. |
| `_open_mirror(file_name: String)` | func | Opens the mirror copy of a log file (same name in mirror_dir), or null when there is no mirror folder or it cannot |
| `_on_paid(mc: float)` | func | MonCoin paid into the run. |
| `_on_test_clicker(on: bool, cps: int)` | func | The TEST-ONLY click simulator went on (or changed its rate) or off: details = clicks per second. |
| `_input(event: InputEvent)` | func | F9 shows the log path for a few seconds. |
| `_process(delta: float)` | func | Floor and region changes and the coins_tick rows of a run in play; the F9 notice timer. |
| `_playing(s: int)` | func | True for the states of a run in play (not idle, not ended). |
| `play_time(r: RunState)` | func | Run seconds of play: the run's clock less the time spent in the Revive stop (the Start Floor screen waits for the |
| `_end_prep(r: RunState)` | func | Closes a Revive stop in progress: its seconds join the run's waiting time and a prep_ended row tells how long it was. |
| `_on_state(s: int)` | func | A run state change: a new run, the floor it is on, the Revive stop, the start of a boss fight. |
| `_begin_run(r: RunState)` | func | A new run is being played (a fresh Revive or a saved run that continues). |
| `_check_floor()` | func | Logs floor_reached / region_reached when the run's floor changed. |
| `_on_boss_killed(F: int, _first: bool)` | func | A boss fell: its name and fight time; milestone bosses get a second row. |
| `_on_boss_passed(F: int)` | func | A boss already killed this cycle stepped aside in a Cruise floor (Boss Pass, GDD 2.4): no fight, its own row. |
| `_on_run_ended(reason: StringName, _floor_num: int)` | func | The run ended: a lost boss fight, the Endless unlock and the F999 finish, the run_ended row and the run summary. |
| `_end_reason(reason: StringName)` | func | run_ended details: stamina_out, killed_by:<monster>, or the reason itself (retreat, gate, crown, f999, cap). |
| `_killer()` | func | The monster that most likely landed the last hit: a boss on the field, else the attacking enemy with the highest |
| `_check_burst(now: float)` | func | burst_damage (MC Round 18b): the hero lost more than BURST_SHARE of Max HP within BURST_S; the row names what was |
| `_boss_left()` | func | Share of the boss's Max HP still left (boss_failed, MC Round 19); 1 when no boss is on the field. |
| `_monster(F: int, role: String)` | func | Name of the region monster that plays a role on floor F (regions.json), or the role itself. |
| `_on_node_bought(id: String, level: int, cost: float, fee: float)` | func | A node level was bought: node_purchased with its cost and the balance left (fee = the NodeCoin an Unlock costs |
| `_on_nodes_changed()` | func | Nodes changed (a purchase, respec, Rebirth or a profile load): scan at the end of the frame. Only a scan after a |
| `_on_rebirth(_rebirths: int)` | func | A Rebirth can open nodes that need Rebirths. |
| `_scan_later()` | func | The deferred node scan. |
| `_baseline()` | func | Takes the profile's available nodes as they are (a profile load or the session start). |
| `_scan_open(log_new: bool)` | func | Marks the nodes whose rules allow a purchase (Rebirth need met, parent rule met, not barred; the price is not |
| `_log(event: String, r: RunState, extra: Dictionary)` | func | Writes one log row: the run's values when a run is given, then the extra columns. |
| `_write_summary(r: RunState, why: String)` | func | The run summary: one small CSV per run. |
| `_write(files: Array, cells: Array)` | func | Writes one CSV line to each open file (the log and its mirror copy) and flushes it to disk (nothing is lost if the |
| `_num(x: float)` | func | A number for the log: two decimals, scientific (mantissa "e" exponent, six decimals) from 1e15. Godot's format |
| `_stamp()` | func | Local time as YYYYMMDD_HHMMSS. |
| `_unique(stem: String)` | func | A file name (stem + ".csv", then _2, _3 ...) that exists neither in dir nor in mirror_dir, so no old log or copy is |
| `_show_path()` | func | Shows the absolute path of the session log for NOTICE_S seconds. |

### game/autoload/test_bridge.gd

_extends Node — TEST-ONLY bridge for an outside tester (debug builds only; user request 17 Dec 2026): with --test-bridge=<port> and_

| Sembol | Tür | Açıklama |
|---|---|---|
| `VERSION` | const | Protocol version the tester's side checks on "hello". |
| `HOLD_SLEEP_MS` | const | Milliseconds the held game sleeps per frame (a fixed-fps game would spin at full CPU while it waits). |
| `BLOCK_GRACE_STEPS` | const | Physics steps an advance always runs before it may stop because the game waits for the player (a guide closes on |
| `EVENTS` | const | Signals of EventBus the bridge records as events: name -> argument names. |
| `EVENT_LIMIT` | const | Events kept between two replies at most (the oldest go first; a long advance through hordes stays small). |
| `HANDS_OFF` | const | The hand when the tester has set nothing: it does not click, break charges, or open chests. |
| `MISS_PX` | const | World pixels a missed click lands away from its target (a random pick in this range, any direction). |
| `AUTO_KEYS` | const | Auto strip switches: automation key -> the Node (or Rebirth node) that unlocks it (right_panel.gd AUTO). |
| `STEP_HZ` | const | Physics steps a second of the game at normal speed (project setting; "speed" multiplies it). |
| `UI_LIMIT` | const | Controls one "ui" answer lists at most (the rest are counted). |
| `SHOT_WIDTH` | const | Width in pixels a screenshot is scaled down to when the window is wider. |
| `MARK_S` | const | Real seconds the ring that shows where the tester clicked stays on screen. |
| `_ready()` | func | Starts listening when the game was started for a tester; a release build or a missing flag leaves the bridge off. |
| `_watch(sig: String, n: int)` | func | Records one EventBus signal as an event (a signal's argument count decides the handler). |
| `_event(sig: String, args: Array)` | func | Adds an event with the game time it happened at; an event the running advance waits for stops it. |
| `_hold()` | func | Holds the game: the scene tree is paused, so nothing moves (combat, timers, screens) until the next advance. |
| `_physics_process(delta: float)` | func | Counts the game time of an advance, plays the hand, and ends the advance: its time is up, a waited event came, a |
| `_blocked()` | func | Why the game cannot go on without the player ("" = it can): a guide, the Card Pick screen, a pause or the Revive stop. |
| `_condition(until: Array)` | func | The first condition of an advance's "until" list that holds now ("" = none): "can_buy" (the cheapest purchase of |
| `_finish_advance()` | func | Ends the advance in progress: holds the game and answers with why it stopped, the events and the new state. |
| `_settle()` | func | Lets the screen catch up with the game without letting game time pass: two frames run with the clock at zero and the run not stepping (no |
| `_process(_delta: float)` | func | Takes the tester's connection and commands (one JSON object per line); a held game sleeps a little every frame. |
| `_read_lines()` | func | Splits the received bytes into lines and runs each complete one. |
| `_run(msg: Dictionary)` | func | Runs one command. Every command but "advance" answers at once or a frame later; none of them lets game time pass. |
| `_start_advance(id: Variant, msg: Dictionary)` | func | Lets the game run for "seconds" of game time (default 1), or until one of the "until" events or conditions, or until |
| `_set_hands(msg: Dictionary)` | func | Sets the hand model (only the given fields change; "off": true resets it): cps (clicks a second on the monster |
| `_pick(r: Array)` | func | A random pick in a [min, max] range. |
| `_hand_tick(dt: float)` | func | Plays the hand for one step of game time: the weak point, chests, then one click when its pause is over. |
| `_hand_weak(dt: float, world: Node2D)` | func | The Boss weak point: a charge that starts gets one click after the hand's reaction time, unless the hand misses it. |
| `_hand_chests(dt: float, world: Node2D)` | func | Chests: each chest the hand sees gets one click after the hand's reaction time. |
| `_act(what: String, msg: Dictionary, out: Dictionary)` | func | Does one thing the player can do right now, through the function its button calls; returns "" or why it cannot be |
| `_screen()` | func | The current screen of the root scene (null before the first one). |
| `_find(file: String)` | func | The first node under the current screen whose script file is `file` (null when none). |
| `_clickable(text_key: String)` | func | A button of the current screen with this text key is visible and enabled (a player could click it now). |
| `_banner()` | func | The run end banner while it is up (null otherwise). |
| `_guide()` | func | The open guide (null when none). |
| `_screen_name()` | func | Name of the screen the player is on: the file name of its script ("main_menu", "realm", "node_tree_screen"...). |
| `_lines(run: RunState)` | func | Upgrade rows the right panel shows in this run. |
| `_auto_unlocked(key: String)` | func | An Auto strip switch is unlocked (its Node or Rebirth node is owned). |
| `_cards(ids: Array)` | func | Cards of an offer as the Card Pick screen shows them. |
| `_reply(id: Variant, out: Dictionary, with_state: bool)` | func | Answers a command: its own fields, the events since the last answer and (with_state) what the player sees now. |
| `_send(out: Dictionary)` | func | Sends one JSON line to the tester. |
| `observe()` | func | What the player sees now, as data: the screen, what holds the game, the run and the profile. |
| `_brief_state()` | func | The short state: what a tester needs between two decisions (the full one comes with "observe"). |
| `_panel(run: RunState)` | func | The right panel, the Merchant and the Auto strip as data: every row with its price and whether the |
| `_node_tree()` | func | The Node Tree as the player sees it between runs: Nodes that can be bought now, and the next ones the coins do not |
| `_ui(msg: Dictionary)` | func | The buttons and texts a player sees now: kind, text, rect [x, y, w, h] in screen pixels (1280x720) and what is wrong |
| `_ui_row(ctl: Control, view: Rect2, every: bool)` | func | One row of the "ui" list for a control ({} = not listed: hidden, empty, off screen, or a text inside a button). |
| `_label_clipped(l: Label)` | func | A label shows less than its text: lines that do not fit its height, or one line wider than the label. |
| `_inner_text(ctl: Control)` | func | The texts of the labels inside a button that has no text of its own (a Node tile), joined. |
| `_button_above(ctl: Control)` | func | The button a control sits inside (null when none). |
| `_screen_rect(ctl: Control)` | func | A control's rectangle in screen pixels (its own scale and its canvas layer included). |
| `_describe(ctl: Control)` | func | Short description of a control for an answer: its text (or its class and name). |
| `_ui_click(id: Variant, msg: Dictionary)` | func | A real mouse click on the screen, through the game's whole input path (so a covered or dead button does nothing): |
| `_ui_key(id: Variant, msg: Dictionary)` | func | A real key press and release through the game's input path: "key" is a key name ("Escape", "Q", "Space", "1"). |
| `_screenshot(id: Variant, msg: Dictionary)` | func | Saves a picture of the window as it is drawn now to "path" (PNG, at most SHOT_WIDTH wide); a game without a window |
| `_show_mark(at: Vector2)` | func | Draws a ring where the tester clicked, for MARK_S real seconds (someone watching the window sees the click). |
| `_draw_mark()` | func | The click ring: it grows and fades over its life. |
| `_plain(v: Variant)` | func | Turns a signal argument into something JSON can carry. |

### game/autoload/test_clicker.gd

_extends Node — TEST-ONLY human click simulator (balance testing, debug builds only; user request 12 Dec 2026): F10 turns it on / off,_

| Sembol | Tür | Açıklama |
|---|---|---|
| `RATES` | const | Click rates F11 steps through (clicks per second). |
| `DEFAULT_CPS` | const | Rate when the game starts. |
| `JITTER` | const | A human's clicks are not evenly spaced: every pause is the mean pause times 1 ± JITTER. |
| `LABEL_POS` | const | Screen spot of the "TEST CLICKER" label: bottom middle, just above the Stamina / HP card (y 584) and between the two |
| `WEAK_DELAY` | const | Seconds the clicker waits after a Boss charge starts before it clicks the weak point (a random pick in this range). |
| `_ready()` | func | Keys work in pause menus too; the clicker itself waits while the game is paused. |
| `_input(event: InputEvent)` | func | F10: on / off. [ / ]: slower / faster (macOS takes F11). F11: next click rate. |
| `_is_key(k: InputEventKey, key: Key, ch: String)` | func | True for the key that types `ch` (a Turkish Mac layout types [ ] with Option + 8 / 9) or the key at its place on a |
| `set_on(value: bool)` | func | Turns the clicker on or off; the balance log writes test_clicker_on / test_clicker_off with the rate. |
| `next_rate()` | func | Steps to the next rate of RATES, after the fastest back to the slowest (F11). |
| `step_rate(dir: int)` | func | One rate slower (dir = -1, [) or faster (dir = +1, ]); stops at the slowest and the fastest. |
| `_set_rate(value: int)` | func | Sets the rate; when it changes while on, the balance log writes test_clicker_on with the new rate. |
| `_process(delta: float)` | func | Clicks in real time (the player's hand does not follow the x2 / x4 game speed). |
| `_overlay_open()` | func | True while a guide, the Card Pick screen or a pause is up, or no Realm is on screen (the main menu's Quit button, |
| `tick(dt: float)` | func | Advances the clicker by dt real seconds: one left click when its pause is over and a monster is there. It waits out |
| `_weak_tick(dt: float)` | func | The Boss weak point: a charge that starts gets one click on its weak point after WEAK_DELAY seconds (real time). |
| `target()` | func | The world point to click: the standing member nearest the hero of the live monster nearest the hero; INF when the |
| `world_view()` | func | The world view that takes the clicks (null when no Realm is on screen). |
| `_send(world: Node2D, at: Vector2)` | func | One left click at a world point, pressed and released, given to the world view's input handler in its viewport's |
| `_show()` | func | Shows "TEST CLICKER: N CPS" while on, hides it while off. |

### game/scenes/main.gd

_extends Control — Root scene: switches between Main Menu, Realm, Summary, cutscenes, Node Tree and Rebirth. Esc opens the game menu_

| Sembol | Tür | Açıklama |
|---|---|---|
| `_ready()` | func | Sets locale and theme, loads the last profile slot (developer flags use a throwaway profile) and opens the menu. |
| `_dev_click(arg: String)` | func | Developer: sends a left click at window position "x,y[,seconds[,double]]" and prints where it landed in the world. |
| `_exit_tree()` | func | Releases the custom cursor textures before the engine shuts down. |
| `_apply_cursor()` | func | Sets the game's mouse cursor (art/ui/cursor.png, made with PixelLab): drawn at a whole multiple of its pixels that |
| `_dev_endurance(n: int)` | func | Developer profiles: the first n Endurance Nodes at full level, so the Stamina matches the profile's Record Boss. |
| `_dev_args(args: PackedStringArray)` | func | True when the command line asks for a developer run (it must not touch the player's save). |
| `show_menu(notice := "")` | func | Opens the main menu (Continue when a saved run waits); a notice opens its profile picker with that line. |
| `revive()` | func | Revive: starts a run on the start floor chosen in the Node Tree and opens the Realm; a saved run continues from the |
| `_delete_profile(slot: int)` | func | Deletes a profile slot (its Delete button clicked twice, GDD 14.3): the files go; the active slot starts over as a new |
| `_select_profile(slot: int)` | func | Switches the active profile slot: the current one is saved, the chosen one loaded. |
| `open_menu()` | func | Opens the game menu (Esc, the gear button): in a run the game pauses and the Realm shows the Pause overlay; on the |
| `close_menu()` | func | Closes the menu between runs. |
| `_in_run()` | func | A run is being played (not ended, not suspended). |
| `_screen_is(name: String)` | func | The current screen's script is res://.../<name>.gd. |
| `open_settings()` | func | Opens Settings over the current screen; in a run the game pauses first (the Pause overlay waits under it). |
| `close_settings()` | func | Closes the Settings layer. |
| `quit_to_menu()` | func | Pause → Quit: saves, stops the run and opens the menu, where Continue resumes from the start of the floor. |
| `_unhandled_key_input(event: InputEvent)` | func | Esc is the menu key and cannot be rebound (GDD 12.3): it closes Settings when open, else toggles the game menu (the |
| `esc_action(settings_open: bool, menu_open: bool, in_run: bool, screen: String)` | static func | What Esc does: "close_settings", "close_menu", "pause" (toggles the Pause overlay of a run), "settings" (the main |
| `toggle_dev_menu()` | func | Developer menu (F12, debug builds only; GDD 12.5): opens or closes it; a test profile rebuilds the main menu. |
| `_on_run_ended(reason: StringName, floor_num: int)` | func | A run ended: the Realm shows the run end banner for a short beat (the hero's ending clip and one word; a click |
| `_after_run_end(reason: StringName)` | func | After the run end banner: the gate boss opens the Rebirth screen (the first time after the Act 1 ending); the F200 |
| `_play_cutscene(keys: Array, title_key: String, label_key: String, after: Callable)` | func | Plays a panel cutscene (empty keys = the Prologue's own), then `after` (Node Tree when not valid). |
| `show_ascension()` | func | Opens the Eternal Ascension screen (Endless; from the Node Tree or after the F999 Final Boss). |
| `show_rebirth()` | func | Opens the Rebirth screen (offer after the gate boss, or the Rebirth Tree from the Node Tree). |
| `_on_screen_finished()` | func | A screen's "finished": a cutscene goes where it was told, every other screen to the Node Tree. |
| `show_nodes()` | func | Opens the Node Tree. |
| `show_achievements()` | func | Opens the Achievements screen (main menu; GDD 12.1). |
| `_set_screen(c: Control)` | func | Replaces the current screen. Screens between runs get the gear button that opens the game menu: the Node Tree has |
| `_shot_later(arg: String)` | func | Developer screenshot: waits (optional "path:seconds"), saves the viewport as PNG and quits. "path:seconds:count:gap" |

### game/scenes/main.tscn

_kök: Main (Control) · 1 node · script: res://scenes/main.gd_

### game/scenes/realm/realm.gd

_extends Control — Realm screen: the world fills the field (left 900 px) under a floating HUD; right purchase panel (380 px)._

| Sembol | Tür | Açıklama |
|---|---|---|
| `settings_requested` | signal | Settings was asked for from the Pause overlay. |
| `quit_requested` | signal | Quit to the main menu was asked for from the Pause overlay. |
| `_ready()` | func | Builds the screen tree in code. |
| `open_cards()` | func | Opens the Card Pick layer over the whole screen when a right waits (Select Card, K key). |
| `open_shop()` | func | Opens the Merchant layer over the whole screen when an offer waits (HUD Merchant button; GDD 5.4.1). |
| `show_run_end(reason: StringName, floor_num: int)` | func | The run ended: shows the run end banner over the whole screen and returns it (main.gd goes on at its "finished"). |
| `guide_rect(id: String)` | func | Screen rectangle of what a guide points at: a HUD control, a right panel control or a spot in the world. |
| `_spot(world_pos: Vector2, half: float)` | func | A square on the screen around a world point (half side in world px). |
| `_guide_tick(delta: float)` | func | Opens the guide whose moment has come (GDD 12.4): the game holds until the player does what it shows. |
| `_process(_delta: float)` | func | The Pause overlay follows RunManager.paused (Pause key, HUD button, Esc); it closes when the run ends. |
| `_unhandled_key_input(event: InputEvent)` | func | Keyboard shortcuts (GDD 12.3, rebindable in Settings): Pause, Select Card; F5 cycles game speed |

### game/scenes/realm/world_view.gd

_extends Node2D — Draws the world (fills the Realm field): region layers, sprites (or placeholder shapes) and effects; forwards mouse_

| Sembol | Tür | Açıklama |
|---|---|---|
| `TILE` | const | Checker tile size of the placeholder ground in world px. |
| `NUMBER_LIFE` | const | Floating number lifetime in seconds. |
| `NUMBER_MERGE_S` | const | Damage numbers: hits within this time and distance of a number add to it; at most this many on screen. |
| `NUMBER_MERGE_PX` | const |  |
| `NUMBER_MAX` | const |  |
| `RING_LIFE` | const | Strike ring lifetime in seconds. |
| `FORMATION_X` | const | Army formation slots left of the hero (world px, front column first; GDD 13.2: x 24-150). |
| `FORMATION_Y` | const |  |
| `HERO_SPRITE_OFFSET` | const | The hero sprite stands a little left of the combat point so melee enemies meet it instead of covering it. |
| `HERO_SHADOW_W` | const | Width of the hero's ground shadow as a share of the figure height (the animation cell is wider than the figure). |
| `PACE_RUN` | const | Running pace of the hero in world px per second; the region layers scroll left by it. The hero stands while it |
| `PACE_RATE` | const | Share of the remaining way to the wanted pace covered per second. |
| `HURT_TINT` | const | Hit feedback on the hero sprite: tint and its fade time in seconds. |
| `HURT_FLASH` | const |  |
| `ZOOM_RATE` | const | Camera (GDD 13.1): the zoom is fixed per map (region) and eases to a new map's zoom at this share of the remaining |
| `ZOOM_MARGIN` | const | World px kept between the outermost lane and the edge of the framed band (about one body). |
| `SPAWN_INSET` | const | Enemies enter this far inside the right edge of the view (world px at normal zoom). |
| `HERO_HAND` | const | The hand of the hero sprite that casts the Mouse spell, from the sprite centre (world px). |
| `SPELL_BEND` | const | Mouse spell look: sideways bend of its path as a share of the distance (random side, random amount), tail length |
| `SPELL_TAIL` | const |  |
| `SPELL_HEAD` | const |  |
| `CAST_MAX` | const | Most Majimon skill spells drawn in flight at once. |
| `STRIKE_MAX` | const | Most enemy strikes drawn at once; a back-row shot's flight and a melee burst's life in seconds. |
| `STRIKE_BURST_S` | const |  |
| `STRIKE_BOSS_SCALE` | const | Burst size of a boss blow against a monster's (Round 56 A). |
| `BEAM_S` | const | Seconds a Laser Rain beam stays lit after it hits, and its height above the hero. |
| `BEAM_H` | const |  |
| `HERO_NUMBER_MERGE_S` | const | Seconds within which the hero's damage numbers add up into one (hits of the same moment read as one number). |
| `HERO_NUMBER_BOSS` | const | Where the hero's "-N" starts in a Boss fight (from the hero's feet): left of the hero and above the Boss's HP bar. |
| `HERO_NUMBER_BOSS_SIZE` | const | Font size of the hero's "-N" in a Boss fight (12 elsewhere). |
| `SPARK_LIFE` | const | Impact spark lifetime in seconds. |
| `CORPSE_MAX` | const | Most death clips shown at once (a Blitz floor fells a crowd in one moment; the oldest clip goes first). |
| `FX_MAX` | const | Most hit and skill effects playing at once (the oldest drops first), the pause between the effects of a Fusion's |
| `FX_STAGGER` | const |  |
| `FX_FEET` | const |  |
| `FX_REST` | const | Readable monsters (GDD 13.1): a monster carries one hit effect at a time and stays clear for FX_REST seconds after |
| `FX_SKILL_MAX` | const |  |
| `FX_HIT_ALPHA` | const |  |
| `AREA_MAX` | const | Most skill areas on the ground at once (older ones go first). |
| `AREA_ALPHA` | const | Peak opacity of a skill area's fill (its edge is drawn twice as strong). |
| `FISSURE_HALF_H` | const | Half height of a fissure: it cuts across every lane of the widest map. |
| `LANE_RUN` | const | How far a lane wave runs past its main target (world px). |
| `CHEST_H` | const | World height of a chest, its drop-in time, how long an opened one plays and how many coins fly out of it. |
| `CHEST_DROP_S` | const |  |
| `CHEST_OPEN_S` | const |  |
| `CHEST_COINS` | const |  |
| `WEAK_SAFE` | const | Screen area of the field clear of the HUD cards (top cards and notices end at y 156, the bottom card starts at 584): |
| `BG_BASE` | const | Dark base mixed with the region colour for the ground. |
| `_ready()` | func | Subscribes to combat feedback signals. |
| `_process(delta: float)` | func | Updates camera, cursor and effects, and redraws every frame. |
| `_tick_units(step: float)` | func | Advances the clips of the army, LunaMon, the boss skill and the fallen monsters (they stay on the ground the hero |
| `_on_enemy_fell(pos: Vector2, role: StringName, is_boss: bool)` | func | A monster fell: its death clip plays where it stood (monsters without a clip just vanish). |
| `zoom_for(ext: float)` | static func | Zoom that frames `ext` lanes on each side of the hero line (1 = normal view). |
| `_zoom_base()` | static func | World px from the hero line to the edge of the framed band at normal zoom. |
| `lowest_zoom()` | static func | Farthest the camera pulls back: every lane of the largest map in view. |
| `map_zoom(F: int)` | static func | Fixed zoom of floor F's map (GDD 13.1): it frames every lane of the map (CombatSim.lanes_for) and its spawn distance |
| `view_rect()` | func | The part of the world the camera shows, in view coordinates (before world_origin). The view scales around the left |
| `_update_camera(delta: float)` | func | Camera (GDD 13.1): holds the current map's fixed zoom (easing once when the region changes), sets the SubViewport |
| `screen_point(p: Vector2)` | func | Where a world point is on the screen (guides point at chests and weak points; GDD 12.4). |
| `_unhandled_input(event: InputEvent)` | func | A left click inside the world is one manual Mouse strike at that point; a right click turns Auto-Strike on / off. |
| `pace_target()` | static func | Walking pace the hero wants now: 0 while it fights or waits, a run between floors and through a floor the army |
| `_on_hero_hp(hp: float, _max_hp: float)` | func | Hero HP changed (kept for the next comparison). |
| `_on_hero_hit(amount: float)` | func | The hero lost HP in this step (Round 56 A): the sprite flashes at every VFX level, the hurt clip may play (it |
| `_draw()` | func | Draws hero, army, enemies, shots, rings and numbers (the region layers are drawn by _draw_back / _draw_front). |
| `_draw_shadows(foes: Array, hero_at: Vector2, hero_h: float)` | func | Ground shadows of the army, the hero, LunaMon and the enemies (GDD 13.1), drawn before any body. |
| `_draw_spells()` | func | Mouse spells in flight (GDD 3.7): each leaves the hero's hand and bends to a random side on its way to the target. |
| `_draw_hands()` | func | What the player acts on by hand (GDD 3.4, 3.10): the Boss's weak point while it charges (a target mark and |
| `_draw_chest(pos: Vector2, left: float)` | func | A chest waiting for a click (GDD 3.10). It drops in from above, lands with a squash and a puff, then sits in a |
| `_draw_chest_open(o: Dictionary)` | func | A chest that was just opened: the lid pops (the open chest overshoots and settles), a beam of gold light rises, |
| `_draw_twinkle(p: Vector2, r: float, col: Color)` | func | A four-point twinkle. |
| `_draw_boss_kit()` | func | Boss kit effects (GDD 3.4): Heavy Strike warning ring on the hero, Flame Breath cone, projectiles (shootable), |
| `_sync_army()` | func | Army on the field (GDD 13.2): one entry per class (its Evolved form once it has one, the base units counted under |
| `_draw_army()` | func | The body of every army entry in its slot (no counters on the field: Round 49, Round 56 E), then the "+N" badge for |
| `_crisp_text(p: Vector2, text: String, size: int, col: Color)` | func | Text drawn at the world texture's own pixel size (user bug list #6): the glyphs are rasterised at size x the |
| `_slot_pos(i: int)` | func | Formation slot i: columns from the hero outward, rows centre / up / down. |
| `_ground_tex()` | func | Ground layer of the current region, or null (no run, or the art does not exist yet). |
| `_draw_strip(ci: CanvasItem, tex: Texture2D, y: float, view_w: float)` | func | One horizontally repeating strip of a region layer at world y, scrolled left by the walk distance. |
| `_draw_back()` | func | Back layers (GDD 13.1): the scenery strip along the top edge of the view, then the ground tile repeated below it |
| `_draw_front()` | func | Front layer (GDD 13.1): the foreground strip along the bottom edge of the view, over the sprites (its ground part |
| `_draw_ground(col: Color)` | func | Checkered placeholder ground tinted by the region element (UI reference look), scrolling while walking. |
| `_on_damage(pos: Vector2, amount: float, crit: bool)` | func | Adds a floating damage number. |
| `_on_shot(cid: String, _evolved: bool, target: Vector2, skill: bool, _bolts: int)` | func | A Majimon form attacked one target: its body plays the attack or skill clip (a class shows one body for its base |
| `_on_skill_cast(cid: String, evolved: bool, enemy: Dictionary, seconds: float)` | func | A Majimon form cast its skill (MC Round 27): its body plays the skill clip and a spell in the class colour flies |
| `_on_boss_rage()` | func | The Boss enters Rage (Round 56 B): red rings burst from its body; a faint red aura stays (_draw_boss_kit). |
| `_on_boss_ability(id: String)` | func | The boss began an ability: a non-damaging one plays the skill clip (a damaging one plays the attack clip on its |
| `_region_color()` | func | The region's element colour (enemy strikes and boss abilities are drawn in it). |
| `beam_x(k: int)` | static func | Lane x of Laser Rain beam k around the hero. |
| `_on_enemy_struck(enemy: Dictionary)` | func | An enemy's attack landed, in the step the HP drops (MC Round 27, Round 56 A): a burst in front of the hero in the |
| `_draw_strikes()` | func | Draws the enemy strikes: Back-row shots in flight (a glowing dart with a tail; CombatSim.shots, so the dart |
| `_draw_hero(hero_at: Vector2, hero_h: float, hero_tint: Color)` | func | Draws the hero (its clip, or the still sprite, or the shape) and LunaMon at its heel. |
| `_draw_casts()` | func | Majimon skill spells in flight: a glowing orb in the class colour with a fading trail on a bent path. |
| `_on_skill_area(cid: String, _evolved: bool, areas: Array, points: Array[Vector2])` | func | A Majimon skill struck its area (GDD 4.1): the area flashes on the ground for skill_area_flash_s in the class colour. |
| `_draw_skill_areas()` | func | Draws the skill areas (GDD 4.1): cone from the hero, lane wave, fissure across the lanes, circles and the hero ring |
| `_on_hit_fx(cid: String, evolved: bool, enemy: Dictionary, skill: bool, primary: bool)` | func | A Majimon attack struck an enemy (GDD 13.1). A basic attack plays its element's hit effect on the monster, and the |
| `_fx_busy(key: String, enemy: Dictionary, area: bool)` | func | True when a new effect would only pile up: the monster still carries a hit effect (or rests after one), or the |
| `_tick_fx(step: float)` | func | Advances the hit and skill effects in game time; a hit effect stays on its monster while the monster lives and |
| `_draw_fx()` | func | Draws the hit and skill effects (their own layer: over the bodies, sharp pixels; hits see-through). |
| `_on_strike(pos: Vector2, radius: float)` | func | A Mouse spell landed: an area strike flashes its circle (MC Round 3b), a single strike shows an impact spark (with |
| `_on_boss_charge(what: StringName, pos: Vector2, _value: float)` | func | Boss charge events: a gold burst where the charge was broken, a red ring on the hero when it lands. |
| `_boss_strike()` | func | The boss's next strike and the time since its last one: ability hits (BossAI) and a charge that is about to land. |
| `_on_chest_dropped(pos: Vector2, _seconds: float)` | func | A chest dropped: its drop-in animation starts now. |
| `_on_chest_opened(pos: Vector2, moncoin: float, _nodecoin: float)` | func | A chest was opened: the open chest with its burst of coins, gold rings and the MonCoin it paid as a floating number. |
| `_on_card_effect(kind: StringName, pos: Vector2, radius: float)` | func | A card mechanic fired: a ring in the card's colour (radius 0 = the kind's default size). |

### game/scenes/ui/achievement_toast.gd

_extends CanvasLayer — Achievement toast (GDD 14.6): a card slides in on any screen when an achievement unlocks, at the lowest free spot_

| Sembol | Tür | Açıklama |
|---|---|---|
| `SHOW_S` | const | Seconds each toast stays fully visible. |
| `FADE_S` | const | Slide / fade time. |
| `SCREEN` | const | The design screen the card is placed on. |
| `GAP` | const | Free space kept between the card and the screen edge / the things it must not cover. |
| `STEP` | const | Scan step of the placement search (px). |
| `FULL_W` | const | Least width of the full card (the short one is as wide as its name). |
| `_ready()` | func | Builds the hidden card and listens for unlocks. |
| `_on_unlocked(id: String)` | func | Queues an unlock and starts showing if idle. |
| `_next()` | func | Shows the next queued achievement: slide up into its spot, wait, fade out. |
| `_dismiss()` | func | A click on the card closes it at once; the next queued achievement follows. |
| `fit(busy: Array[Rect2])` | func | Sizes the card and returns its place among the busy rectangles: the full card where it covers nothing, otherwise |
| `cover(mine: Rect2, busy: Array[Rect2])` | func | Area of the busy rectangles under a rectangle. |
| `spot(card: Vector2, busy: Array[Rect2])` | func | Top-left corner for a card of this size: rows are tried from the bottom up and, in a row, from the centre outward; |
| `taken()` | func | Screen rectangles the card must not cover: every visible button, card and text of the screens below it, grown by |
| `collect(n: Node, out: Array[Rect2], clip: Rect2)` | func | Adds the rectangles of n and everything under it to out (see taken()); only the part inside clip counts, so rows |

### game/scenes/ui/achievements_screen.gd

_extends Control — Achievements screen (main menu; GDD 12.1, 21.6): every achievement of the game with its icon, text and progress._

| Sembol | Tür | Açıklama |
|---|---|---|
| `back_pressed` | signal | Back was pressed (returns to the main menu). |
| `FILTERS` | const | Filters: label key and what they keep. |
| `ROW` | const | Row size and columns of the list. |
| `COLUMNS` | const |  |
| `_ready()` | func | Builds the header, the filters and the scrolling list. |
| `_on_unlocked(_id: String)` | func | An unlock while the screen is open refreshes the list. |
| `shown()` | func | Achievements the current filter keeps, unlocked ones first within the data order. |
| `_fill()` | func | Rebuilds the list and the counter. |
| `_row(a: Dictionary)` | func | One achievement card: icon tile, name, description, progress bar or state, Steam tag. |
| `_unhandled_key_input(event: InputEvent)` | func | Esc returns to the main menu. |

### game/scenes/ui/ascension_screen.gd

_extends Control — Eternal Ascension screen (GDD 8, 12.1; UI reference Ascension): Endless level, record, enemy shift, Endless RC_

| Sembol | Tür | Açıklama |
|---|---|---|
| `revive_pressed` | signal | Player chose Revive. |
| `finished` | signal | Back to the Node Tree. |
| `PAD` | const | Screen padding and the width inside it. |
| `INNER_W` | const |  |
| `BAR_H` | const | Bar geometry inside the progress section. |
| `ROWS` | const | Rows of boss thresholds (two per row). |
| `_ready()` | func | Builds the screen from the profile. |
| `_build_header()` | func | Title "Eternal Ascension N", record pill, Eternity Complete badge, Back and Revive. |
| `_build_tiles()` | func | Three info tiles: enemy shift, Endless RC thresholds, Eternal Power. |
| `_tile(icon: String, sq: Color, glyph: Color, caption: String, value: String, gold: bool)` | func | One tile: coloured icon square, then caption + value (gold tile: title first, gold caption under it). |
| `_build_progress()` | func | Progress section: F201 -> F999 bar with record, next Milestone and Final Boss marks, the next boss thresholds and |
| `_build_thresholds(sec: Control, a2: int, last: int)` | func | Boss thresholds around the paid one: earned ones show "RC earned", the next one is gold with "Next". |
| `_threshold_row(F: int, earned: bool, is_next: bool, w: float)` | func | One threshold row: floor name (Boss / Milestone / Final Boss) and its state. |

### game/scenes/ui/card_picker.gd

_extends Control — Card Pick layer (UI reference 07, GDD 9.1 / 12.1): opened from Select Card over the Realm; the game waits while open._

| Sembol | Tür | Açıklama |
|---|---|---|
| `closed` | signal | The layer closed (Later, or no right left). |
| `CARD_GAP` | const |  |
| `ART_H` | const |  |
| `PIC_H` | const | Card pictures (res://art/cards/<id>.png): frame, art and rarity word are in the picture; the name and the |
| `PIC_H_WIDE` | const |  |
| `PIC_BOXES` | const |  |
| `PIC_DESC_SIZES` | const |  |
| `PIC_FOOT_H` | const |  |
| `_ready()` | func | Builds the layer and shows the current offer. |
| `_centered(l: Label)` | func | Centers a label's text. |
| `_foot_button(text: String)` | func | Dark footer button (Reroll, Later). |
| `_show()` | func | Fills header, cards and footer from the current offer; closes when no right waits. |
| `_picture_card(id: String, idx: int, h: float)` | func | One card button made of its picture: the name and the description are written into the picture's boxes; the class |
| `_pic_box(id: String, part: String, pad: float)` | func | A text box of a card picture as fractions of it, shrunk by pad on each side (from layout.json, else PIC_BOXES). |
| `_place(l: Label, box: Rect2, w: float, h: float)` | func | Puts a label on a card picture of size w x h at a fractional box. |
| `_card(id: String, idx: int, w: float)` | func | One card button without a picture: rarity art with pill, name, description, stack text, key hint and stack bar. |
| `_req_classes(c: Dictionary)` | static func | Classes named by a card's requirement (class:x, classes:a+b). |
| `_draw_art(a: Control, c: Dictionary, rc: Color)` | func | Placeholder art (no card pictures yet): rarity-tinted panel with element orbs or a rarity gem. |
| `_pick(id: String)` | func | Picks a card; shows the next right (or the Double Card pick), closes when none is left. |
| `close()` | func | Later: closes the layer; waiting rights stay in Select Card. |
| `_unhandled_key_input(event: InputEvent)` | func | Keys 1-4 pick a card; the Select Card key or Esc closes (Later). |

### game/scenes/ui/cutscene.gd

_extends Control — Panel cutscene (Prologue "Realm Collapse", GDD 6.2/11, UI reference): cards revealed one by one; click/Space next, Skip._

| Sembol | Tür | Açıklama |
|---|---|---|
| `finished` | signal | The cutscene finished or was skipped. |
| `DOT_DONE_W` | const | Width one done card takes in the progress row (a long gold bar and its gap). |
| `PICTURE_H` | const | Height of a card's picture; its text starts below it. |
| `_ready()` | func | Builds the title, cards, progress dots and Skip. |
| `_make_card(i: int, pos: Vector2, sz: Vector2)` | func | One story card: picture (clipped to its own box, so the map never runs under the text), number badge and text. |
| `_draw_picture(c: Control, i: int)` | func | Story pictures: a region map with the actors of the card; simple shapes only where the art is missing. |
| `_draw_region(c: Control, w: float, h: float, i: int)` | func | Draws the region map of card i (scenery strip, ground below, foreground strip) scaled to the picture width; false |
| `_actor(c: CanvasItem, kind: String, id: String, role: String, p: Vector2, h: float, col: Color)` | func | Draws a sprite of the given height, or its placeholder shape when the art is missing. |
| `_monster(role: String, region: int)` | func | File name of the first region's monster that plays a role ("" when the data has none). |
| `_draw_dots()` | func | Progress dots: done cards are long gold bars. |
| `_show()` | func | Reveals cards up to the current index; later ones stay dim. |
| `_advance()` | func | Next card, or finish after the last one. |
| `_gui_input(event: InputEvent)` | func | Click anywhere advances. |
| `_unhandled_key_input(event: InputEvent)` | func | Space advances. |

### game/scenes/ui/dev_menu.gd

_extends CanvasLayer — Developer menu (GDD 12.5, 14.6): F12 in debug builds only. Loads the late-game test profiles, adds currencies and_

| Sembol | Tür | Açıklama |
|---|---|---|
| `profile_changed` | signal | Main scene asks to rebuild the current screen after a profile change. |
| `_ready()` | func | Builds the panel. |
| `_add(text: String, cb: Callable)` | func | One menu button. |
| `_load(kind: String)` | func | Loads a test profile and rebuilds the screen. Saving stops until the game restarts, so the test profile never |
| `_add_moncoin()` | func | Adds MonCoin to the running run (1000 Front-row drops of the current floor). |
| `_next_boss()` | func | Fights the boss of the current ten-floor block now. |

### game/scenes/ui/dps_meter.gd

_extends Control — DPS meter (GDD 12.2): a button on the left edge of the field opens a small list of who deals the damage in this run_

| Sembol | Tür | Açıklama |
|---|---|---|
| `BUTTON_POS` | const | Where the toggle button sits on the HUD, and the list under it (kept left of the hero). |
| `BUTTON_SIZE` | const |  |
| `LIST_POS` | const |  |
| `LIST_W` | const |  |
| `HEAD_H` | const |  |
| `ROW_H` | const |  |
| `ROWS_MAX` | const | Most rows shown (the strongest sources) and seconds between two refreshes of the list. |
| `REFRESH_S` | const |  |
| `_ready()` | func | Builds the toggle button; the list itself is drawn in _draw. |
| `is_open()` | static func | True while the list is open (kept in the profile settings). |
| `toggle()` | func | Opens or closes the list. |
| `_style()` | func | The button looks pressed in while the list is open. |
| `_process(delta: float)` | func | Refreshes the open list a few times per second. |
| `source_name(src: String)` | static func | Display name of a meter source. |
| `source_color(src: String)` | static func | Colour of a meter source: its (first) element; gold for the Mouse and card effects. |
| `_draw()` | func | Draws the open list: header, then one row per source with a share bar, its name, damage per second and run share. |

### game/scenes/ui/fusion_page.gd

_extends Control — Fusion tab of the right panel (GDD 4.5, 5.4, 12.2; UI reference RealmFusion): Fusion Table with Inventory and the_

| Sembol | Tür | Açıklama |
|---|---|---|
| `SUBTABS` | const | Sub-tab label keys. |
| `CHIPS_SHOWN` | const | Excluded Classes chips shown before the "+N" chip. |
| `RULES_H` | const | Height of the Reserve / Excluded box at the bottom. |
| `_ready()` | func | Builds the sub-tabs, the three pages and the rules box (size is set by the panel before it enters the tree). |
| `_build_subtabs()` | func | Segmented Fusion Table / Collection / Favorites switch. |
| `_select(i: int)` | func | Shows one sub-tab. |
| `_build_table(pg: Control)` | func | Inventory grid (NovajiMon and the unlocked elements; the Evolved ones are bright) and the table card. |
| `_slot_tile(k: int)` | func | One round table slot: 0 = NovajiMon (faint silhouette until it has a star), 1-2 = the chosen elements. |
| `_sync_inventory()` | func | Rebuilds the Inventory tiles when the set of unlocked classes changes. |
| `_toggle_slot(cid: String)` | func | Puts an element on the table or takes it off (the second slot is replaced when both are full). |
| `_table_recipe()` | func | Recipe on the table, or "" when two different elements are not chosen. |
| `_on_fuse()` | func | Buys the recipe on the table (once per run; the parts stay Evolved); the table is cleared for the next one. |
| `_draw_result()` | func | Draws the result: the Fusion form, or a faint "?" body for an undiscovered recipe. |
| `_refresh_table(run: RunState)` | func | Inventory badges, slot drawings, result line, fee, status and the Fuse button. |
| `_build_collection(pg: Control)` | func | 28 recipe tiles in 4 columns; undiscovered ones show "???"; a discovered one toggles its favourite. |
| `_draw_coll_tile(b: Button, fid: String)` | func | A Collection tile: the Fusion body and its name (discovered), a gold corner mark for favourites. |
| `_refresh_collection(run: RunState)` | func | Collection header and tile states. |
| `_build_favorites(pg: Control)` | func | Auto-Fusion Favorite switch and one row per favourite with a one-click Fuse. |
| `_sync_favorites()` | func | Rebuilds the favourite rows when the list changes. |
| `_refresh_favorites(run: RunState)` | func | Switch state and per-favourite status (On the field / Ready / Missing) and Fuse price. |
| `_build_rules()` | func | Fusion Reserve slider (0..fusion_reserve_max) and Excluded Classes chips with a "+N" popup of every class. |
| `_chip(cid: String)` | func | A class chip: red with "×" when excluded; click toggles. |
| `_chip_order()` | func | Unlocked classes, excluded ones first. |
| `_refresh_rules()` | func | Rebuilds the chip row (and the popup) when exclusions or unlocked classes change. |
| `refresh()` | func | Refreshes the visible sub-tab and the rules box. |

### game/scenes/ui/guide_layer.gd

_extends Control — Guide overlay (GDD 12.4): dims the screen except the place the guide points at, shows a bubble with what to do and_

| Sembol | Tür | Açıklama |
|---|---|---|
| `finished` | signal | The guide closed (done, acknowledged or skipped). |
| `PAD` | const | Padding of the lit hole around its target and the bubble's width. |
| `BUBBLE_W` | const |  |
| `_ready()` | func | Builds the four dim panels around the hole, the pulsing frame and the bubble; holds the game. |
| `text(guide_id: String)` | static func | The guide's text. |
| `close()` | func | Marks the guide as seen, lets the game go on and closes. |
| `_process(delta: float)` | func | Follows the target; closes when the player has done it, or when the target stays out of sight. |
| `_layout()` | func | Places the dim panels around the hole and the bubble beside it. |
| `_draw_frame()` | func | Pulsing gold frame around the hole and an arrow from the bubble to it. |

### game/scenes/ui/hint_bubble.gd

_class_name HintBubble · extends PanelContainer — One-time FTUE hint (GDD 12.4): a gold bubble with a short line that fades after a few seconds._

| Sembol | Tür | Açıklama |
|---|---|---|
| `SHOW_SECONDS` | const | Seconds a hint stays on screen. |
| `make(pos: Vector2, width: float)` | static func | Builds a hidden bubble of the given width at a position. |
| `show_once(id: String)` | func | Shows the hint id once per profile (Profile.hint_once); returns true when it was shown. |
| `show_again(id: String)` | func | Shows the hint id now, even when it was seen before (the caller limits how often). |
| `dismiss()` | func | Hides the bubble now. |
| `showing()` | func | True while the bubble is on screen. |
| `_process(delta: float)` | func | Counts down and hides. |

### game/scenes/ui/hud.gd

_extends Control — Realm HUD floating over the field (UI reference): floor and wave cards, icon buttons, coin pills, notices, HP card._

| Sembol | Tür | Açıklama |
|---|---|---|
| `cards_requested` | signal | Select Card was pressed (the Realm opens the Card Pick layer). |
| `shop_requested` | signal | The Merchant button was pressed. |
| `RETREAT_ARM_S` | const | Seconds the Retreat button stays armed after its first click. |
| `_ready()` | func | Builds the HUD widgets. |
| `_card(pos: Vector2, sz: Vector2)` | func | A floating card at a rect. |
| `_build_floor_card()` | func | Region swatch, region name, floor number and zone badge. |
| `_build_shop_button()` | func | Merchant button under Select Card: visible while an offer waits; opens the Merchant layer. |
| `_build_start_floor()` | func | Start Wave (GDD 2.4): a large gold button in the middle of the field during the Revive stop, with one line above it. |
| `_build_wave_card()` | func | Floor label (enemies left of the stream), rage badge and progress bar. |
| `_build_buttons()` | func | Retreat and Pause buttons (top right). |
| `_on_retreat_pressed()` | func | Retreat ends the run, and its button sits beside Pause: the first click arms it (a notice asks for a second one), |
| `_build_coins()` | func | MonCoin, NodeCoin, MutateCoin and (Act 2) Rebirth Coin pills, then the Resolve badge. |
| `_build_notice()` | func | Toast card for Boss Pass and skipped-floor notices. |
| `_build_select_card()` | func | Select Card tile with its waiting badge (top right of the field, under the buttons), the Auto-pick notice in the |
| `_on_card_earned(_pending: int)` | func | A right arrived: the badge bounces once (the first right of the profile is explained by the card guide; GDD 9.1). |
| `_on_card_picked(id: String, auto: bool)` | func | Auto-Pick notice for 2 s in the Select Card corner, tinted with the card's rarity. |
| `_build_hp_card()` | func | Bottom card: Stamina row (run clock, GDD 2.6) and HP row (heart, HP text, regen, armor), each with its bar. |
| `_process(delta: float)` | func | Refreshes texts from the run each frame (UI only reads state). |
| `_update_stamina(run: RunState)` | func | Stamina row: whole numbers, the drain rate while it drains (nothing while it does not: the Revive stop and Overrun |
| `_watch_purchases(run: RunState)` | func | No-purchase hint (decision 12 Dec 2026 (7)): once per run, after no_buy_hint_s of fighting without a purchase while |
| `_update_fatigue(run: RunState)` | func | Late Fatigue badge (GDD 2.6, decision 12 Dec 2026 (6)): an orange countdown in the last minute before it starts, then a red drain multiplier, so the end of a long run never feels arbitrary. |
| `guide_rect(id: String)` | func | Screen rectangle of the HUD control a guide points at (empty while it is hidden). |
| `_on_auto_strike(on: bool)` | func | The Auto-Strike switch changed (right click, Auto strip): a short notice says which way. |
| `_ftue(run: RunState, st: int)` | func | FTUE hints that wait for a moment in play (GDD 12.4); each shows once per profile, one at a time. |
| `_update_zone()` | func | Zone badge: CRUISE / New Ground once a Record Boss exists, OVERRUN on a floor the army melts at once; beside |
| `_draw_segments()` | func | Floor progress bar: share of the stream already killed (empty at the Revive stop); in the boss fight the Boss's |
| `_notify(text: String, warn := false)` | func | Shows a short notice toast; warn = boss threat style (red tile, bolt icon). |
| `_on_boss_passed(f: int)` | func | Boss Pass notice. |
| `_on_boss_charge(what: StringName, _pos: Vector2, _value: float)` | func | Boss charged attack: a warning while it charges (and the hint the first time), then what became of it. |
| `_on_chest_opened(_pos: Vector2, moncoin: float, nodecoin: float)` | func | A chest was opened: what it paid. |
| `_on_blitz_finished(_from: int, to: int, moncoin: float, _nodecoin: float)` | func | Revive skipped the finished regions below the start floor: the Head Start MonCoin the run begins with. |
| `_on_class_evolved(cid: String, bonus: int)` | func | Evolve notice; Twin Evolution's free Power levels are named when it struck. |

### game/scenes/ui/main_menu.gd

_extends Control — Main menu (UI reference): Majimon logo, Revive (no Start/Play, GDD 2.2) or Continue for a saved run (GDD 14.3),_

| Sembol | Tür | Açıklama |
|---|---|---|
| `revive_pressed` | signal | Player pressed Revive (or Continue). |
| `nodes_pressed` | signal | Continue was pressed on a played profile with no waiting run: the Node Tree opens (the next run starts there). |
| `achievements_pressed` | signal | Achievements was pressed. |
| `profile_selected(slot: int)` | signal | Player chose another profile slot. |
| `profile_deleted(slot: int)` | signal | Player deleted a profile slot (second click of its Delete button). |
| `settings_requested` | signal | Player opened Settings. |
| `DELETE_ARM_S` | const | Seconds a profile's Delete button stays armed after its first click (a second click deletes, as Retreat). |
| `_ready()` | func | Builds the menu. |
| `_menu_button(parent: Node, key: String, icon: String, h: float, gold: bool)` | func | One menu button with an icon on the left. |
| `_build_profile_card()` | func | Profile card: best floor, record boss, rebirths, NodeCoin. |
| `show_slots()` | func | Opens the profile slot picker. |
| `_display_name()` | func | Hero name, or "Profile N" while unnamed. |
| `_build_slots()` | func | Profile slot picker (hidden until Profile is pressed): three save slots and the active hero's name. |
| `_delete_button(s: int)` | func | A slot's Delete button: the first click arms it (red, a notice asks for a second click), a second click within |
| `_disarm_delete()` | func | Returns the armed Delete button (if any) to its normal look. |
| `_process(delta: float)` | func | Counts down an armed Delete button. |
| `_stat_row(parent: Node, key: String, value: String, col: Color, icon: String)` | func | One inset "label ... value" row; returns the value label. |
| `_draw_stage()` | func | Centre stage: spotlight with the hero, LunaMon and two Majimon (their sprites, or shapes when the art is missing). |
| `_unhandled_key_input(event: InputEvent)` | func | Enter starts a run (GDD 12.3 shortcut). |

### game/scenes/ui/node_tree_screen.gd

_extends Control — Node Tree screen (GDD 6.1, UI reference): pan/zoom tree from nodes.json grid, detail panel with Buy, free Respec, Reviv…_

| Sembol | Tür | Açıklama |
|---|---|---|
| `revive_pressed` | signal | Player chose Revive. |
| `menu_requested` | signal | The gear button was pressed (the game menu: Settings, Main Menu). |
| `rebirth_pressed` | signal | Player opened the Rebirth screen (offer or Rebirth Tree; Act 2). |
| `ascension_pressed` | signal | Player opened the Eternal Ascension screen (Endless). |
| `CELL` | const | Grid cell size in pixels at zoom 1. |
| `TILE` | const | Node tile size at zoom 1. |
| `LINK_BOW` | const | how far a link bows out when it has to pass a tile that lies between its two ends |
| `LINK_BOW_STEPS` | const |  |
| `ICON` | const | Icon box inside a tile: 32 px icon art is drawn at twice its size, a form's sprite is fitted; glyphs use GLYPH. |
| `GLYPH` | const |  |
| `REQ_W` | const | Width of a tile's requirement line: a cell less a gap, so the lines of side-by-side tiles stay apart. |
| `ZOOM_MAX` | const | Wheel zoom range: the largest zoom, and the smallest one never above ZOOM_MIN_CAP (the real floor is the zoom |
| `ZOOM_MIN_CAP` | const |  |
| `VIEW_RECT` | const | Tree canvas rect on screen. |
| `BRANCH` | const | Branch colour and placeholder icon. |
| `BUY` | const | Tile looks (GDD 12.1, legend): every state has its own border, fill and marker. Can buy: bright border |
| `SHORT` | const |  |
| `MAXED` | const |  |
| `LOCKED` | const |  |
| `SELECTED` | const |  |
| `LEVEL` | const |  |
| `TILE_FILL` | const |  |
| `TILE_FILL_SHORT` | const |  |
| `MAXED_INK` | const |  |
| `PULSE_HZ` | const | Pulses per second of the glow on the tiles that can be bought, and the most level-bar segments drawn one by one. |
| `BAR_SEGMENTS_MAX` | const |  |
| `_ready()` | func | Builds the top bar, tree canvas, detail panel and dialogs. |
| `_fill_start_pick()` | func | Start floor picker (GDD 2.4): the highest first (0 in the profile = follow the highest). Shown once a region is |
| `_whole_tree_zoom()` | func | The wheel's smallest zoom: every tile of the tree (name and price lines included) fits the view at once, never |
| `_exit_tree()` | func | Remembers the view (pan and zoom) for the next visit. |
| `_build_top_bar()` | func | Title, coin pills, Respec, the start floor, Revive and the gear button of the game menu. |
| `_coin_pill(parent: Node, icon: String, col: Color)` | func | Inset pill with a coin icon; returns its value label. |
| `_make_tile(n: Dictionary)` | func | One node tile (button) with icon, level badge, name and requirement label. |
| `_draw_level_bar(bar: Control, id: String)` | func | Level bar of a tile: one gold segment per owned level (a plain share bar for long Nodes); drawn only while the |
| `look(id: String)` | func | What a tile looks like: "maxed", "buy" (the next level can be bought now), "short" (open, not enough coin), |
| `_parent_text(id: String)` | func | What a node whose parent rule is not met waits for: one level of its parent. |
| `_sealed(id: String)` | func | True for a node sealed until a later Rebirth (no Act 1 spoilers; the Echo branch opens one node per Rebirth). |
| `_block_text(id: String)` | func | Why an open node cannot be bought, as a short line for its tile and the detail panel ("" = no such reason): |
| `_refresh()` | func | Restyles every tile and the detail panel. |
| `_badge_box(col: Color, fill := Color("#121A31")` | func | Badge style: dark pill with a coloured border. |
| `_build_links_layer()` | func | The layer the link lines are drawn on: a Control is only drawn while its own rect is on screen, and _world is a |
| `_draw_links()` | func | Links between visible nodes; owned links take the branch colour (drawn on _links, in its own coordinates). |
| `link_points(parent: String, id: String, a: Vector2, b: Vector2)` | static func | Points of the link from a parent tile to its child: a straight line, or an arc around a tile that sits between the |
| `_build_detail()` | func | Right-hand detail panel: icon, branch, name, level, description, next costs, Buy, legend. |
| `_build_templates(v: VBoxContainer)` | func | Node Template block (GDD 6.1): five slot chips, Save Template and Load Template (respec + cheapest-first rebuy). |
| `_refresh_templates()` | func | Highlights the selected template slot; Load works only on a saved slot. |
| `_cost_row(parent: Node)` | func | Inset row "Next: Lv N ... Cost: X"; returns {panel, a, b}. |
| `_legend(parent: Node, key: String, fill: Color, border: Color, width: int)` | func | One legend entry: outlined square swatch and label. |
| `_update_detail()` | func | Fills the detail panel for the selected node. |
| `_cost_text(id: String)` | func | "Cost: N <currency>" of the next level of a node; an Unlock with a NodeCoin fee names both currencies. |
| `_on_tile(id: String)` | func | Selects a node on click (ignored after a drag). |
| `_on_tile_input(id: String, event: InputEvent)` | func | A double click on a node tile buys one level of it (the same purchase as the Buy button; ignored after a drag). |
| `_buy(id: String)` | func | Buys a level of Node id with its sound (a soft "no" when it cannot be bought); true when bought. |
| `_first_affordable()` | func | First node the player can buy now (default selection), else the Root. |
| `_view_input(event: InputEvent)` | func | Zoom with the wheel around the cursor, from the whole tree in view (_zoom_min) up to ZOOM_MAX. |
| `_input(event: InputEvent)` | func | Left-drag pans the tree; tracked globally so presses on node tiles still start a pan. Grab-to-pan (MC request |
| `_process(_delta: float)` | func | Refreshes the coin pills and pulses the glow of the tiles that can be bought. |

### game/scenes/ui/pause_menu.gd

_extends Control — The game menu (Esc; GDD 12.1). In a run it is the Pause overlay: Resume, Settings, Retreat, Main Menu. On the screens_

| Sembol | Tür | Açıklama |
|---|---|---|
| `settings_requested` | signal | Settings was chosen. |
| `quit_requested` | signal | Main Menu was chosen (a run resumes later from the start of its floor). |
| `closed` | signal | Back was chosen on the menu between runs. |
| `_ready()` | func | Dims the screen and builds the centred card. |
| `_row(v: VBoxContainer, text: String, icon: String, hint: String, style: String)` | func | One wide button: icon, text and a dim hint on the right (style "gold", "red" or plain). |
| `_unhandled_key_input(event: InputEvent)` | func | The pause key resumes a run (Esc is handled by main.gd). |

### game/scenes/ui/rebirth_screen.gd

_extends Control — Rebirth screen (GDD 7, 12.1; UI reference Rebirth): left card offers the Rebirth after the gate boss (Rebirth /_

| Sembol | Tür | Açıklama |
|---|---|---|
| `finished` | signal | Back to the Node Tree (Later, Continue or Back). |
| `PINK` | const | Pink accents of the reference. |
| `PINK_TEXT` | const |  |
| `TREE_RECT` | const | Rebirth Tree panel rectangle and tile sizes. |
| `ROOT_TILE` | const |  |
| `TILE` | const |  |
| `PATH_X` | const | Column centre x (inside the tree panel) of each path, and tile row y. |
| `ROW_Y` | const |  |
| `PATH_ICON` | const | Placeholder glyph per path. |
| `_ready()` | func | Builds both halves. |
| `_backdrop()` | func | Purple radial backdrop of the reference. |
| `_build_left()` | func | The left card for the current mode (offer, done, or a look from the Node Tree). |
| `_gain_box(big: String, small: String)` | func | Pink box with the Rebirth Coin icon, a big line and the coin multipliers. |
| `_info_box(title_key: String, body_key: String, col: Color, title_col: Color)` | func | Tinted Resets / Keeps box. |
| `_button(parent: Control, key: String, pink: bool)` | func | A big bottom button: pink (Rebirth) or plain. |
| `_style_pink(b: Button, radius: int)` | func | Pink button style (Rebirth, RC buys). |
| `_on_rebirth()` | func | Rebirth: profile resets and +RC (Profile.do_rebirth); the card turns to Continue and the tree to spending. |
| `_build_tree()` | func | Tree panel: title, path labels, connector layer, tiles laid out from the parent links, and the detail box. |
| `_layout()` | func | Tile centres: Root on top; each path's first node in its column, its children left/right below, their children |
| `_make_tile(n: Dictionary)` | func | One RC node tile: icon by path, cost badge while not owned. |
| `_draw_links()` | func | Elbow connectors from each parent down to its children. |
| `_build_detail()` | func | Detail box at the bottom: name, effect, state and the Buy button. |
| `_refresh()` | func | Tile looks, subtitle, connectors and the detail box. |
| `_update_detail()` | func | Name, effect, state line and Buy for the selected node. |

### game/scenes/ui/right_panel.gd

_extends Panel — Right purchase panel (GDD 12.2): the tab bar, Upgrade rows (Mouse, Vitality, Majimon Power, Passives),_

| Sembol | Tür | Açıklama |
|---|---|---|
| `MODES` | const | Buy modes: 1, 10, -1 = Max. |
| `LINES` | const | Fixed upgrade lines: line id, icon, icon tile colour, icon colour, detail key, multiplier function. |
| `TABS` | const | Tabs: label key, icon, key action. Tab 3 (Fusion) shows "???" and a lock until Elemental Fusion (Root) is bought. |
| `TAB_RECT` | const | The tab bar and the top of the pages under it (panel px). |
| `PAGE_TOP` | const |  |
| `PIP_EVERY` | const | Seconds between two checks of the tab pips. |
| `AUTO` | const | Auto strip: switch key, small label key, label key, tooltip key, node or rebirth node that unlocks it. |
| `EVOLVE_SEGMENTS` | const | Segments of a class card's Evolve bar (MonCoin progress toward the next Evolve stage). |
| `ROW_BG` | const | Row background and the blue Evolve button colour. |
| `ROW_PAD` | const | Side padding inside an Upgrade row. |
| `ROW_GAP` | const | Gap between a row's tile, texts and buy button. |
| `BUY_W` | const | Width of a row's buy button. |
| `NAME_MAX` | const | Largest font size of a row name; it shrinks until the name fits (name_size). |
| `NAME_MIN` | const | Smallest font size of a row name. |
| `DETAIL_MAX` | const | Font size of a row's detail line; it shrinks down to DETAIL_MIN until the whole line (the multiplier at its end) fits. |
| `DETAIL_MIN` | const | Smallest font size of a row's detail line; a line still too long drops its word and keeps the numbers. |
| `EVOLVE_BLUE` | const |  |
| `_ready()` | func | Builds the panel. |
| `_unhandled_key_input(event: InputEvent)` | func | Tab keys (default 1/2/3, rebindable) switch tabs (GDD 12.3); the Fusion tab stays locked in Act 1. |
| `_build_tabs()` | func | The tab bar: three wide segments (icon and name) in one inset strip. A tab switches on the press itself, glows on |
| `_select_tab(i: int)` | func | Switches tab when it is open. |
| `guide_prepare(id: String)` | func | Opens the tab a guide points into (GDD 12.4). |
| `guide_rect(id: String)` | func | Screen rectangle of the control a guide points at (empty while it is not on screen yet). |
| `_tab_open(i: int)` | func | A tab can be opened: Upgrade always, MajiMon with the first class, Fusion with Elemental Fusion (Root). |
| `_majimon_open()` | func | The MajiMon tab opens with the first unlocked class (NajiMon comes with the Root). |
| `_style_tabs()` | func | Restyles tabs after a switch or an unlock. |
| `tab_waiting(i: int)` | func | True when a tab that is not shown has something to buy: an affordable upgrade level (Upgrade), an affordable Evolve |
| `_build_upgrade_page()` | func | Upgrade tab: x1/x10/Max and a scrolling list of rows. |
| `_scroll(pos: Vector2, sz: Vector2)` | func | A vertical scroll area without a visible horizontal bar. |
| `_sync_upgrade_rows()` | func | Rebuilds the Upgrade rows when the set of lines changes (classes join, passives open, a class evolves: its Power row |
| `_section(text: String)` | func | Small section heading inside a list. |
| `_build_modes()` | func | Segmented x1 / x10 / Max control. |
| `_icon_tile_shape(icon: String, tile_col: Color, icon_col: Color)` | func | Icon tile with a vector icon. |
| `_icon_tile_fusion(fid: String, sz := 42.0)` | func | Icon tile with a Fusion's body. |
| `_icon_tile_majimon(cid: String, sz := 42.0)` | func | Icon tile with the class's placeholder Majimon (Evolved look once it evolved). |
| `_make_row(line: String, tile: Control, title: String, detail_key: String, fn: String)` | func | One upgrade row: icon tile, name, level detail and the gold buy button. |
| `name_room(tile_w: float)` | func | Width left for a row's name and detail next to a tile of this width, with the scrollbar showing. |
| `name_size(title: String, room: float)` | func | Largest font size (NAME_MAX down to NAME_MIN) at which a row name fits the room. |
| `detail_size(text: String, room: float)` | func | Largest font size (DETAIL_MAX down to DETAIL_MIN) at which a row's detail line fits the room; 0 when it does not |
| `_gold_button(min_size: Vector2)` | func | Gold buy button with a MonCoin icon on its left. |
| `_build_majimon_page()` | func | MajiMon tab: a card per unlocked class (no buying: one MajiMon per class, Round 47 A). |
| `_sync_cards()` | func | Rebuilds class cards when the unlocked set changes. |
| `_make_card(cid: String)` | func | One class card: icon, name, kit line, Focus / Spread, then the Evolve area: a "?" before the class's Evolve node, after |
| `_draw_segments(c: Control, cid: String)` | func | Evolve bar: EVOLVE_SEGMENTS segments filled by the MonCoin held toward the Evolve price (gold when affordable). |
| `_refresh_card(cid: String)` | func | Refreshes one class card. |
| `_refresh_mode(b: Button, cid: String, has_volley: bool)` | func | Focus / Spread switch of a class card: Focus gold, Spread in the element colour; hidden only outside a run. |
| `_build_auto_strip()` | func | Realm Auto strip: one switch tile per AUTO row at the bottom. |
| `_draw_switch(c: Control, key: String)` | func | Draws an on/off switch. |
| `_buy(line: String)` | func | Buys the current mode amount of a line; Max falls back to one level when that one is affordable (MC 13 Dec 2026: |
| `_flash(c: Control)` | func | Purchase feedback: the row or card just bought from lights up for a moment (only for the player's own clicks). |
| `_style_modes()` | func | Restyles the x1/x10/Max buttons after a mode change. |
| `_process(delta: float)` | func | Refreshes tabs, prices, levels, cards and switch states. |
| `_refresh_rows()` | func | Upgrade rows: level detail and the buy button for the current mode. |
| `_refresh_auto()` | func | Auto strip tiles: lock state, switch and tooltip. |
| `_unlocked(id: String)` | func | True when the node (or rebirth node) behind a switch is owned. |
| `_locked_tip(id: String)` | func | Tooltip of a locked Auto tile: the Node that unlocks it; a later unlock (not in the Node Tree) says so without naming |
| `_unlock_name_key(id: String)` | func | String key of the unlocking node's name. |

### game/scenes/ui/run_end_banner.gd

_extends Control — Run end banner (GDD 2.5): a short beat between the end of a run and what follows (Summary or a cutscene). A dark_

| Sembol | Tür | Açıklama |
|---|---|---|
| `finished` | signal | The pause is over (time ran out or the player skipped it). |
| `BAND_H` | const | Band height in px, and the height of the standing hero figure drawn in it. |
| `HERO_H` | const |  |
| `BAND_DELAY` | const | Seconds the ending is first watched in the world before the band opens over it; the band then replays the clip |
| `OPEN_S` | const | Seconds the band takes to open and the text to fade in. |
| `TEXT_IN_S` | const |  |
| `TITLE_SIZE` | const |  |
| `SUB_SIZE` | const |  |
| `COLORS` | const | Word colour per ending. |
| `kind_of(why: StringName)` | static func | Text key suffix and colour key of an ending: gate, crown and f999 are victories. |
| `_ready()` | func | Covers the whole screen so nothing under it is clicked during the pause. |
| `_process(delta: float)` | func | Counts the pause down and redraws. |
| `_gui_input(event: InputEvent)` | func | A click skips the pause (after a short guard, so the click that was meant for the fight does not). |
| `_unhandled_key_input(event: InputEvent)` | func | Any key skips the pause too. |
| `skip()` | func | Ends the pause early once the guard time has passed. |
| `_finish()` | func | Emits "finished" once. |
| `_draw()` | func | Dim, band, the hero's ending clip and the word with the floor under it. |

### game/scenes/ui/settings_screen.gd

_extends Control — Settings screen (GDD 12.3, UI reference "Settings"): Display, Audio and Controls columns; every change is saved at_

| Sembol | Tür | Açıklama |
|---|---|---|
| `closed` | signal | Player left the screen (Back button; Esc is handled by main.gd). |
| `DISPLAY` | const | Display segments: settings key, label key, [value, text key] choices. |
| `AUDIO` | const | Audio sliders: settings.audio key and label key. |
| `COLS` | const | Column x positions and widths (1.05 : 0.9 : 1.05 as in the reference). |
| `CAPTION` | const | Muted caption colour of the reference. |
| `_ready()` | func | Full-screen layer with the backdrop; the columns are built from the current settings. |
| `_build()` | func | Builds the header and the three columns. |
| `_rebuild()` | func | Rebuilds after a change (deferred: the pressed button is part of the old tree). |
| `_column(i: int, key: String, sep: int)` | func | One column card with its heading; returns the content box. |
| `_build_display(v: VBoxContainer)` | func | Display: four segmented choices and the Auto-skip Seen Cutscenes switch. |
| `_segment(v: VBoxContainer, key: String, label_key: String, opts: Array)` | func | Label and a row of choice buttons in an inset; the current value is gold. |
| `_set_value(key: String, val: Variant, redraw: bool)` | func | Stores a setting, applies it, saves and (for segments) redraws the choices. |
| `_build_audio(v: VBoxContainer)` | func | Audio: Master, Music and Sound Effects sliders (0–100) with their value. |
| `_build_controls(v: VBoxContainer)` | func | Controls: one row per action with its key (click, then press a key), the fixed Esc row, note and Reset to Default. |
| `_key_row(parent: Node, waiting: bool)` | func | Inset row for one key binding (gold-tinted while it waits for a key); returns the row with its HBox. |
| `_input(event: InputEvent)` | func | While a row waits, the next key press is bound to it (Esc cancels); nothing else sees that press. |

### game/scenes/ui/shop_picker.gd

_extends Control — Merchant layer (GDD 5.4.1): opened from the HUD's Merchant button over the Realm; the game waits while it is open._

| Sembol | Tür | Açıklama |
|---|---|---|
| `closed` | signal | The layer closed (a ware was bought, or Later). |
| `TILE` | const |  |
| `ART_PX` | const | Ware and Merchant pictures are 64 px pixel art shown at twice their size. |
| `_ready()` | func | Builds the layer from the run's open offer. |
| `_tile(run: RunState, wid: String, index: int)` | func | One ware: name, what it does, how many the run already holds, and its Buy button with the price. |
| `_art(tex: Texture2D)` | func | A pixel-art picture at ART_PX (sharp), or null when the art does not exist. |
| `_pick(index: int)` | func | Buys ware `index` when it is affordable; the offer is used up and the layer closes. |
| `close()` | func | Closes the layer; an offer that was not used waits for the next visit. |
| `_unhandled_key_input(event: InputEvent)` | func | Keys 1-3 buy, Esc is Later. |

### game/scenes/ui/summary.gd

_extends Control — Run Summary (GDD 2.5, UI reference): stat tiles, coins earned, hint chips; Upgrade (Node Tree) or Revive._

| Sembol | Tür | Açıklama |
|---|---|---|
| `revive_pressed` | signal | Player chose Revive. |
| `upgrade_pressed` | signal | Player chose Upgrade (open the Node Tree). |
| `_ready()` | func | Builds the summary from RunManager.run. |
| `_tile(parent: Node, key: String, value: String, hot: bool)` | func | Big stat tile; the first one is highlighted. |
| `_coin_row(parent: Node, icon: String, key: String, value: String, col: Color)` | func | Inset row: coin icon, label, gain on the right. |
| `_button(parent: Node, key: String, icon: String, gold: bool)` | func | Wide action button with an icon. |
| `_affordable_nodes()` | func | Number of Nodes the player can buy right now (encourages the Upgrade path, GDD 2.5). |
| `_unhandled_key_input(event: InputEvent)` | func | The Revive key (default R) = quick Revive on the Summary (GDD 12.3 shortcut). |

### game/scripts/combat/army.gd

_class_name Army · extends RefCounted — Majimon army in combat: one shooter per form (base / Evolved) with discrete attacks, skills and status effects (GDD 3.1…_

| Sembol | Tür | Açıklama |
|---|---|---|
| `rebuild(run: RunState, F: int)` | func | Rebuilds the shooters for floor F, keeping attack and skill timers of forms that stay. |
| `form_list(run: RunState, F: int)` | static func | Every form on the field with its per-hit damage (boss bonus excluded), rate, crit and kit values (GDD 3.7); |
| `_fusion_form` | static func | A Fusion shooter (sim.compute_power, Round 56 E): its Fusion Power row x the three Evolved parts' unit equivalents |
| `elem_mult(el: String)` | static func | Element Affinity multiplier of an element (GDD 6, decision 10 Dec 2026 (3)); NajiMon has no element. |
| `_class_mult_raw(run: RunState, cid: String)` | static func | Class damage multiplier without the region advantage: Node/card class bonus x Majimon Power level. |
| `has_elem(f: Dictionary, el: String)` | static func | True when a form carries an element (a Fusion carries both of its own). |
| `_form` | static func | One shooter record; evolved forms read the evo_* columns of classes.json. |
| `_area(c: Dictionary, evo: bool)` | static func | A class's skill area [shape, size px] (GDD 4.1, content.SKILL_SHAPES); Evolved areas are skill_shape_evo_mult larger. |
| `card_fx(run: RunState)` | static func | Card mechanics for attacks (GDD 9.5): values from StatSystem; "rate" stats grow 1 + stacks x (value - 1). |
| `haste_cap(run: RunState, F: int)` | static func | Skill Haste cap: Chrono Overdrive card or Endless raises it (GDD 3.7). |
| `decree_mult(run: RunState)` | static func | Sovereign's Decree card: damage x(1 + decree_per_weight x form weight; an Evolved form counts 1, a Fusion fusion_weight). |
| `form_dps(f: Dictionary)` | static func | Expected damage per second of a form against one target (crit averaged; used for DoT and the sim mirror). |
| `expected(run: RunState, F: int, vs_boss: bool, force_auto := false)` | static func | Mirror of sim.compute_power (test 7 checks it to 1e-9; Blitz Overrun sums its DPS). force_auto: Auto-Strike assumed. |
| `tick(dt: float, cs: CombatSim, hero_max_hp: float)` | func | Advances attack and skill timers and resolves hits; returns the hero heal from Life skills this tick. |
| `_land_skills` | func | Skill spells fly for skill_cast_s (MC Round 27); the ones that arrive resolve on the enemies alive now (same pool |
| `_resolve_skill(f: Dictionary, pool: Array[Dictionary], cs: CombatSim, hero_max_hp: float)` | func | One skill strikes (its area, skill cards, Life heal); returns the hero heal. |
| `_skill_cards(f: Dictionary, pool: Array[Dictionary], cs: CombatSim, base: float)` | func | Skill Echo (chance to recast at skill_echo_power) and Cataclysmic Convergence (every N-th skill: screen-wide nova). |
| `delay_front_skills(seconds: float)` | func | Wave Blast: the front formation column (first FRONT_SLOTS forms) waits longer for its skills (GDD 3.4). |
| `FRONT_SLOTS` | const | Forms in the front formation column (world_view draws three per column). |
| `_alive(list: Array[Dictionary])` | static func | Enemies of a list that are still alive. |
| `_attack(f: Dictionary, pool: Array[Dictionary], cs: CombatSim, skill: bool, power := 1.0)` | func | One attack or skill: primary takes full damage, extra targets take sec (skills: full). A basic attack's extra targets |
| `_aim(areas: Array, pool: Array[Dictionary], k: int)` | static func | Where a skill aims (GDD 4.1): of the AIM_CANDIDATES enemies nearest the hero, the one whose area holds the most |
| `AIM_CANDIDATES` | const | Enemies nearest the hero a skill weighs as its aim point. |
| `scaled_areas(areas: Array, scale: float)` | static func | Skill areas grown with the map (CombatSim.area_scale); a cone keeps its angle, its reach grows (third entry). |
| `area_targets(areas: Array, pool: Array[Dictionary], primary: Dictionary, k: int)` | static func | A skill's extra targets (GDD 4.1): up to k enemies of the pool besides the primary inside the form's areas (a Fusion |
| `_area_pick(shape: String, size: float, pool: Array[Dictionary], primary: Dictionary, k: int, scale := 1.0)` | static func | The k targets one area picks: a chain hops from body to body; "lowest" takes the weakest inside; the rest the |
| `in_area(shape: String, size: float, p: Vector2, p0: Vector2, scale := 1.0)` | static func | True when field point p lies in a skill area aimed at the primary at p0 (content.SKILL_SHAPES): cone from the hero |
| `_chain(pool: Array[Dictionary], primary: Dictionary, size: float, k: int)` | static func | Chain (NajiMon): from the primary to the nearest enemy not yet struck within size px of the last one, k hops at most. |
| `_has_same(list: Array, e: Dictionary)` | static func | True when the list holds this very enemy record (identity, not equal contents). |
| `_nearest(pool: Array[Dictionary], primary: Dictionary, k: int)` | static func | The k enemies of the pool nearest to the primary (extra targets), nearest first; each position is computed once. |
| `_spill(e: Dictionary, raw: float, dealt: float, pool: Array[Dictionary], cs: CombatSim, crit: bool, src: String)` | func | Overkill spill (GDD 3.5): the part of a killing hit the target did not need goes on to the next living enemy of the |
| `SPILL_MAX` | const | Times one killing hit may carry its leftover damage on (Overkill spill). |
| `_kinetic_burst(src: Dictionary, cs: CombatSim, raw: float, form_key := "")` | func | Kinetic Burst: a Naji crit sends a ripple around its target (damage share of the hit, small knockback). |
| `volley_shares(pool: Array[Dictionary], bolts: int, spread: bool)` | static func | Primary damage shares [enemy, weight]: Focus (or a single bolt) puts it all on the nearest enemy; Spread deals the |
| `_on_hit(f: Dictionary, e: Dictionary, cs: CombatSim, dps: float, primary: bool, share := 1.0)` | func | Hit effects of the form's elements (GDD 3.8; a Fusion applies both, GDD 4.5). dps: the form's hit DPS on this |
| `_element_hit(f: Dictionary, el: String, e: Dictionary, cs: CombatSim, dps: float, primary: bool, share: float)` | func | One element's hit effect. Control on hit (Knockback, Soak, Root) triggers with chance = the element's cc, its |
| `_on_skill(f: Dictionary, targets: Array[Dictionary], cs: CombatSim, base: float)` | func | Skill side effects: Earth stuns, Air pulls toward the primary target (Astral Storm: icicles on everyone in the vortex). |
| `_element_skill(f: Dictionary, el: String, targets: Array[Dictionary], cs: CombatSim, base: float)` | func | One element's skill side effect. |

### game/scripts/combat/boss_ai.gd

_class_name BossAI · extends RefCounted — Region Boss kit (GDD 3.4, 10.2): ability timers with the damage budget, Milestone Phase 2, projectiles, summons, regen._

| Sembol | Tür | Açıklama |
|---|---|---|
| `STRIKE_LEAD` | const | Wind-up before an ability hit that has no warning ring, so the attack clip reaches its impact frame first (Round 47). |
| `WAVE_S` | const | Seconds Wave Blast rolls from the Boss to the hero; the damage lands when it arrives (Round 56 A). |
| `_init(e: Dictionary, F: int, ascension: int)` | func | Sets up the kit of the boss on floor F. |
| `ab(id: String)` | static func | Ability data row. |
| `busy()` | func | True while a damaging ability is still playing out (no overlap). |
| `pending()` | func | True while any ability damage is still on its way (a wind-up, queued hits, a breath or a flying projectile): a |
| `tick(dt: float, cs: CombatSim)` | func | One step. Returns {"hits": Array of normal-damage multiples landing on the hero, "ids": the ability id of each hit, |
| `_damaging(id: String)` | static func | Abilities that hit the hero (the damage budget applies to them). |
| `budget(id: String)` | static func | Total damage of an ability in normal-hit multiples (its budget). |
| `_use(id: String, cs: CombatSim, out: Dictionary)` | func | Starts an ability; damaging ones push the next normal hits back by their budget. |
| `_play(dt: float, out: Dictionary)` | func | Advances wind-ups, queued hits, breath pulses and projectile spawns. |
| `_hit(out: Dictionary, mult: float, id: String)` | func | Records one ability hit on the hero for this step. |
| `next_strike()` | func | Seconds until the next ability strike lands or lets a projectile go (INF: none; 0 while a breath pours out). |
| `_move_projectiles(dt: float, out: Dictionary)` | func | Projectiles fly to the hero and hit on arrival. |
| `projectile_near(center: Vector2, radius: float)` | func | True when a projectile is inside a circle (a single-target Mouse strike aims at it instead of the body behind it). |
| `mouse_hit(center: Vector2, radius: float, dmg: float)` | func | A Mouse strike shoots down projectiles inside its circle (GDD 3.4); returns the positions of those destroyed. |
| `PROJECTILE_RADIUS` | const | Projectile body radius for Mouse hits and drawing. |
| `_phase_check()` | func | Milestone Phase 2 at phase_hp: faster attacks and shorter cooldowns (GDD 3.4). |
| `_regen(dt: float)` | func | Regeneration kit: heals regen_pct of Max HP per second unless Marked or Poisoned (GDD 3.4). |
| `poisoned(e: Dictionary)` | static func | True when an Earth form's Poison is on the enemy (an Earth Fusion's Poison is keyed "<fusion>~earth"). |

### game/scripts/combat/combat_sim.gd

_class_name CombatSim · extends RefCounted — Logic-only battlefield: enemy records, spawning, movement, hits, status effects and enemy attacks (no nodes, no drawing…_

| Sembol | Tür | Açıklama |
|---|---|---|
| `HERO_POS` | const | Hero position in world pixels (GDD 13.1 scene layout; visual constant). |
| `SHOT_S` | const | Seconds a Back-row monster's shot flies before it hits the hero (Round 56 A: the HP drops when the bolt arrives). |
| `LANE_SPREAD` | const | Vertical spread of enemy lanes around the hero line (world px). |
| `LANE_BASE_SIDE` | const | Lanes on each side of the hero line that fit the view without pulling the camera back (GDD 13.1). |
| `LANE_MAX_SIDE` | const | Most lanes on each side of the hero line; a larger crowd shares lanes. |
| `SWARM_OFFSET` | const | Summoned adds stand this much apart (world px, display only: their stop distance is the role's, as in sim.fight). |
| `PICK_SLACK` | const | Slack around a body for the single-target Mouse pick, as a share of its hit radius. |
| `PICK_SIZE_BIAS` | const | Single-target pick: how much a body's size counts against it (share of its hit radius added to the distance). |
| `AREA_BODY` | const | Share of a body's hit radius that an area strike may reach beyond its own circle. |
| `LANE_ARC` | const | Outer lanes stand this much further from the hero per lane (world px, display only), so a crowd closes in as an |
| `RANK_GAP` | const | A body that shares a lane with earlier ones stands this much further back per rank, up to RANK_MAX ranks (display |
| `RANK_MAX` | const |  |
| `RANK_TIGHT` | const | Ranks past RANK_MAX stand RANK_TIGHT x RANK_GAP apart, up to RANK_LIMIT ranks (user bug list #1: no stacked bodies). |
| `RANK_BODY_H` | const | Body height RANK_GAP is made for; taller bodies get a wider gap (x (h / RANK_BODY_H)^1.5). |
| `RANK_LIMIT` | const |  |
| `JITTER_Y` | const | Per-body display jitter: across the lane (share of LANE_SPREAD, centred) and along it (share of RANK_GAP). |
| `JITTER_X` | const |  |
| `MEMBER_DX` | const | Horde packs (GDD 2.3): world px between members along the walk and across it, and rows of a pack at most. |
| `MEMBER_DY` | const |  |
| `MEMBER_ROWS` | const |  |
| `STATUS` | const | Status fields every enemy record carries (GDD 3.8); timers count down in seconds. |
| `WHOLE_LIMIT` | const | Above this size a value is left as it is (the display shortens it; the integer rule matters for small numbers). |
| `clear()` | func | Removes every enemy and resets the segment clock. |
| `add_floor` | func | Adds the stream of floor F (GDD 2.3; no waves, crowd groups): slot i spawns at t + Formulas.slot_spawn_s from the |
| `floor_hp(F: int, density: int, asc: int = 0, count: int = -1, ramp: float = 1.0)` | static func | Total HP of the first `count` slots of floor F (Overrun check, GDD 2.4; -1 = every slot) x ramp (region-start |
| `floor_members(F: int, density: int, count: int = -1)` | static func | Creatures of the first `count` slots of floor F (-1 = every slot): each slot's bodies (a Swarm slot is |
| `add_boss(F: int, speed_mult: float, asc: int = 0)` | func | Adds the floor boss and its region kit (BossAI). |
| `add_summons(boss: Dictionary, count: int, hp: float, role: String, F: int, asc: int)` | func | Royal Summons: role-r adds at the boss with hp each; they drop no coins and leave when the boss falls (GDD 3.4). |
| `dismiss_adds()` | func | Removes summoned adds (the boss fell) without coins. |
| `pos_of(e: Dictionary)` | static func | World position of an enemy record (the approach is stretched by far_stretch, outer lanes stand back by LANE_ARC, |
| `area_scale()` | func | Skill area scale of this map (GDD 4.1): areas grow with the map (spawn distance / map_spawn_base_px, at least 1), |
| `field_pos(e: Dictionary)` | static func | Field position of an enemy record: pos_of without the camera's far stretch (skill areas, GDD 4.1: what the |
| `hit_radius(e: Dictionary)` | static func | Mouse hit radius of an enemy in world px: half its sprite height, fixed per role (it does not depend on the art file). |
| `alive_members(e: Dictionary)` | static func | Members of a pack still standing (GDD 2.3): ceil(HP / member HP), 0 once it falls; 1 for a single monster. |
| `member_offset(i: int, count: int)` | static func | World offset of pack member i (0 = front, nearest the hero) from the pack's position: rows across the lane, |
| `pack_reach(e: Dictionary)` | static func | Farthest a pack member stands from the pack's position (0 for a single monster); a cheap bound before member checks. |
| `member_points(e: Dictionary)` | static func | World positions of the standing members of an enemy (a single monster: its own position). The front falls first, |
| `holds(e: Dictionary)` | func | True while this enemy record is still on the field. |
| `pick(point: Vector2)` | func | The enemy under a point (single-target Mouse strike, GDD 3.7): among the bodies that contain the point, the one |
| `advance(dt: float)` | func | Advances time: fast-spawn rule (an empty field pulls the whole waiting stream forward, so the next group comes at |
| `map_lanes()` | func | Lanes of the current map (GDD 13.1): lanes_for(F), at most 2 * LANE_MAX_SIDE + 1; fixed per floor. |
| `_place(e: Dictionary, on: Array[Dictionary])` | func | Gives a body entering the field the lane with the fewest bodies (nearest the hero line on a tie); when every lane |
| `jitter(seq: int, salt: int)` | static func | A fixed pseudo-random number in [0, 1) for body seq (display spread and animation phase; uses no RNG stream, so |
| `active()` | func | Spawned enemies sorted by distance to the hero (primary target first); bodies at the same distance keep their |
| `hit(e: Dictionary, raw: float, primary: bool = true, majimon := false, crit := false, src := "")` | func | Applies already-multiplied damage to one enemy (GDD 3.7 order): resistance minus Shred, then Mark, then conditional |
| `whole(x: float)` | static func | Whole-number hit or coin drop (integer rule, GDD 3.9): weighted rounding keeps the expected value, so 5.4 is |
| `_dot_damage(e: Dictionary, d: float, shares: Dictionary = {})` | func | Takes whole points of damage-over-time from an enemy; the fraction waits in its accumulator. shares: damage meter |
| `effective_resist(e: Dictionary)` | static func | Resistance after Armor Shred (never below 0). |
| `cond_mult(e: Dictionary, majimon: bool)` | func | Conditional card multipliers on one enemy (GDD 3.7 step 4): low HP, slowed, armor broken, rooted; frenzy/overheal. |
| `in_radius(center: Vector2, radius: float)` | func | Active enemies whose body reaches into a circle (area Mouse strike). |
| `control(e: Dictionary, kind: String, amount: float)` | func | Applies a crowd-control effect; bosses get the Stagger rule (short duration, then immunity; GDD 3.4). |
| `status_tick(dt: float)` | func | DoT ticks and status timers (GDD 15.4 step 6). Execute is checked on every living normal enemy. |
| `_poison_wave(src: Dictionary)` | func | Tremor Echo: copies an enemy's Poison stacks to enemies within poison_wave_radius_px. |
| `spread_burn(dead: Dictionary, n: int)` | func | Wildfire Spread: a burning enemy that died passes its Burn to the n nearest living enemies. |
| `take_dead()` | func | Removes and returns dead enemies. |
| `enemy_attacks(dt: float, rage: float, dr: float, ranged_mult: float)` | func | Total damage enemies deal to the hero this tick (attack timers fire once per interval; stun stops them). |
| `_land_shots(dt: float)` | func | Advances the Back-row shots in flight; returns the damage of those that reach the hero in this step. |
| `total_hp()` | func | Sum of current HP of every enemy. |
| `lane_count(n: int)` | static func | Lanes in use for n bodies on the field: one each, up to LANE_MAX_SIDE on both sides of the hero line. |
| `lanes_for(F: int)` | static func | Lanes of floor F's map (GDD 13.1, display only): max(map_lanes_min, region), so maps widen as regions grow. |
| `lane_y(j: int, lanes: int)` | static func | Lane y of body j when `lanes` lanes are in use: the hero line first, then alternating up and down (0, -1, 1, -2, ...). |

### game/scripts/systems/achievement_system.gd

_class_name AchievementSystem · extends RefCounted — Achievement conditions (GDD 14.6, 21.6): each achievements.json condition is read from the profile and the live run._

| Sembol | Tür | Açıklama |
|---|---|---|
| `COUNTERS` | const | Counters a comparison condition may name. |
| `FLAGS` | const | Flags a "flag:" condition may name. |
| `known(cond: String)` | static func | The condition is written in a known form with a known counter, flag, node or floor. |
| `met(cond: String)` | static func | The condition holds now. |
| `counter(name: String)` | static func | Value of a counter (lifetime profile values; run-only ones read the live run). |
| `flag(name: String)` | static func | A named profile flag. |
| `unlock_new()` | static func | Unlocks every achievement whose condition holds now; returns the new ids (each is announced once). |
| `progress(cond: String)` | static func | Progress of a counter condition as [have, need] (">=" only); empty for flags, nodes, bosses and "<=" conditions. |
| `revealed(a: Dictionary)` | static func | The achievement may be shown: spoilers of Rebirth / Fusion stay hidden until the first Rebirth, those of Endless |
| `steam_name(id: String)` | static func | Steam API name of an achievement ("" when unknown). |

### game/scripts/systems/atmosphere.gd

_class_name Atmosphere · extends RefCounted — Atmosphere particles of a region (display only, GDD 13.1): small sprites from res://art/fx that drift across the_

| Sembol | Tür | Açıklama |
|---|---|---|
| `REGION_KINDS` | const | Particle set of each region, by region index 1-20 (regions.json order). Only things that would really drift in the |
| `KINDS` | const | Particle sets: sprite ids (res://art/fx/<id>.png, picked evenly), count at Full VFX, drift in world px per second |
| `GLOW` | const | Sprites that glow: they pulse and do not spin. |
| `RISING` | const | Sprites that rise instead of falling (heat and light go up). |
| `UPRIGHT` | const | Sprites drawn as they are, never turned (drawn upright or along the fall). |
| `NEAR_SHARE` | const | Share of the particles in the near layer (over the bodies); the rest is far (behind them, smaller and fainter). |
| `FAR_SCALE` | const |  |
| `FAR_ALPHA` | const |  |
| `NEAR_SCALE` | const |  |
| `MARGIN` | const | Particles leave and re-enter this far outside the view (share of the view), so they never pop at an edge. |
| `VFX_COUNT` | const | Count multiplier by VFX setting (Minimal, Balanced, Full). |
| `SWAY_RATE` | const |  |
| `PULSE_RATE` | const |  |
| `kind_of(region: int)` | static func | Particle set of a region index (1-20; "" outside the table). |
| `set_region(region: int, vfx: int)` | func | Switches to the set of a region and VFX level; the particles are rebuilt only when one of them changed. |
| `tick(delta: float, scroll_dx: float, view_size: Vector2)` | func | Moves the particles: their own drift plus the ground that slid left by `scroll_dx` world px; they wrap around |
| `draw(ci: CanvasItem, view: Rect2, near: bool)` | func | Draws one layer (near or far) into the view rectangle of a CanvasItem; leaves its transform reset. |

### game/scripts/systems/card_offer.gd

_class_name CardOffer · extends RefCounted — Card offers (GDD 9.2-9.3): rarity weights with Card Luck, eligibility on the field, weighted offer without_

| Sembol | Tür | Açıklama |
|---|---|---|
| `rarities()` | static func | Rarity ids in order, lowest first. |
| `rarity_weights()` | static func | Rarity weights: base + Card Luck I/II deltas per level; Mythic Awakening multiplies Mythic; negatives count as 0. |
| `fusion_types(run: RunState)` | static func | Fusion types on the field (Sovereign's Decree and Cataclysmic Convergence need them). |
| `eligible(card: Dictionary, run: RunState)` | static func | The card may be offered: stack not full and its requirement met by forms on the field (GDD 9.3 step 1). |
| `choices()` | static func | Offer size: card_choices_base + Card Choice. |
| `generate(run: RunState, n: int)` | static func | A weighted offer of up to n card ids without duplicates: draw a rarity among those with a card left, then a card. |
| `stacks_with(run: RunState, stat: String)` | static func | Stacks held of cards that carry a stat (Chilling Field area grows per stack). |
| `stack_rate(run: RunState, stat: String)` | static func | Rate stat of stacking cards: 1 + sum over cards of stacks x (value - 1) (Tremor Echo, Abyssal Fracture). |
| `rank(card_id: String)` | static func | Rank of a rarity (0 = Common). |
| `auto_pick(offer: Array[String])` | static func | Auto-Pick Cards rule: highest rarity, leftmost on ties (tools/sim.py pick_card_auto). |

### game/scripts/systems/damage_meter.gd

_class_name DamageMeter · extends RefCounted — Damage dealt per source in one run (DPS meter, GDD 12.2): run totals and the rate over the last seconds of fighting._

| Sembol | Tür | Açıklama |
|---|---|---|
| `WINDOW_S` | const | Seconds of fighting the current rate looks back on (one bucket per second of game time). |
| `MOUSE` | const | Source keys that are not army forms. |
| `CARDS` | const |  |
| `EXECUTE` | const |  |
| `add(src: String, d: float)` | func | Credits damage to a source: "mouse", an army form key ("fire", "fire+", "fire+water"), "cards" or "execute". |
| `tick(dt: float)` | func | Advances the fight clock (call only while enemies are on the field, so breaks do not thin the rate). |
| `rate(src: String)` | func | Damage per second of a source over the last WINDOW_S seconds of fighting. |
| `rows()` | func | Every source that dealt damage, strongest first: {src, total, dps, share (of the run's damage)}. |
| `dot_source(key: String)` | static func | Meter source of a damage-over-time key on an enemy ("fire+", "fire+water~fire", "fire~air+"): the form that applied it. |

### game/scripts/systems/dev_saves.gd

_class_name DevSaves · extends RefCounted — Test profiles (GDD 12.5), taken from the sim player so they have a real player's strength: Act 1 with record_

| Sembol | Tür | Açıklama |
|---|---|---|
| `KINDS` | const | Profile kinds and their fallback Rebirth count / record boss floor (used only when the sim data lacks the kind). |
| `SIM_PROFILES` | const | The sim player's profiles (tools/sim_report.py::dev_profiles): its Nodes, coins and Rebirth tree at those moments. |
| `apply(kind: String)` | static func | Replaces the profile with a test profile; false for an unknown kind. |
| `climb_nodecoin(F: int, R: int)` | static func | NodeCoin of one climb from F1 to F (every floor's stream and boss, Rebirth multiplier): the test profile's budget. |
| `_buy_rb_tree(all: bool)` | static func | Spends the profile's RC on the Rebirth tree in data order, parents first; `all` owns the whole RC tree. |
| `_fill_nodes()` | static func | Buys Node levels cheapest first with the budget (template slot 5 = every Node at max level, then emptied). |

### game/scripts/systems/formulas.gd

_class_name Formulas · extends RefCounted — Core balance formulas; a 1:1 port of tools/sim.py checked by tests/test_vectors.json._

| Sembol | Tür | Açıklama |
|---|---|---|
| `_p()` | static func | Params dictionary from GameData (loads it if needed). |
| `enemy_floor(F: int, asc: int)` | static func | Enemy floor after the Eternal Ascension shift: never pulled below endless_enemy_floor_min; lower floors are unchanged. |
| `hp(F: int, asc: int = 0)` | static func | Front-row enemy HP on floor F. |
| `round_coin(x: float)` | static func | Price rounding (integer rule): nearest whole number below coin_round_below (half up, at least 1). |
| `round_stat(x: float)` | static func | Pools such as HP and Stamina are whole numbers: nearest integer (half up, at least 1). |
| `roll_int(x: float, roll: float)` | static func | Weighted rounding for hits and coin drops: floor(x), plus 1 with the fractional part as chance (roll in [0,1)). |
| `enemy_hp(F: int, asc: int, role_mult: float)` | static func | Whole-number HP of one enemy: round(HP(F) x role multiplier). |
| `hero_max_hp(hp_add: float, vitality_level: int, hp_mult: float)` | static func | Hero Max HP = round((hero_base_hp + flat adds) x V(L) x percent multiplier). |
| `region_pos(F: int)` | static func | Per-floor difficulty (decision 13 Dec 2026 (4)): region counter that is a whole number mid-region (F5.5 = 0, |
| `mouse_floor_area(F: int)` | static func | The Mouse's built-in area on floor F (decision 13 Dec 2026 (6)): mouse_area_per_region per region past |
| `horde_members(F: int)` | static func | Mean horde members per floor slot (continuous): 1 + horde_per_region x region_pos, at least 1, at most horde_max. |
| `horde_size(F: int, i: int = 0)` | static func | Horde (GDD 2.3): pack size of floor slot i. The mean is horde_members(F); its fraction spreads over the slots |
| `region_number(F: int)` | static func | Non-cycling region number 1..20 (Endless stays at 20); drives Stamina drain and the element advantage. |
| `stamina_drain(F: int)` | static func | Base Stamina drain per second on floor F (decision 13 Dec 2026 (4), grows every floor): the larger of the linear part |
| `stamina_late_mult(F: int)` | static func | Extra Stamina drain of late Act 1 (GDD 2.6, Round 56 C): x stamina_late_growth^((F - from) / 10) from floor |
| `stamina_steps(record_boss: int)` | static func | Max Stamina steps: one per Region Boss from stamina_step_from_boss up to the Record Boss (0 in Act 1, capped). |
| `max_stamina(stamina_add: float, stamina_mult: float, steps: int)` | static func | Max Stamina = round((stamina_base + flat adds) x percent multiplier x stamina_step_mult^steps). |
| `crowd_hit_mult(n: int)` | static func | Attacker cap (MC Round 18): with n enemies hitting the hero, the first attacker_cap hit fully and the rest hit for |
| `armor_reduction(pts: float, max_hp: float, hit: float, cap: float)` | static func | Armor (GDD 3.5): share of hits it cuts = A / (A + armor_k x hit / Max HP), at most cap (armor points A: 0.05 = +5; |
| `stamina_drain_mult(pct_mult: float)` | static func | Stamina drain multiplier from Nodes, never below stamina_drain_min_mult. |
| `run_region(F: int, S: int)` | static func | Regions entered in this run after its first one (0 in the run's first region). |
| `start_ramp(F: int, S: int, cut: float)` | static func | Region-start ramp (GDD 2.4, decision 13 Dec 2026): a run that starts at a region's first floor above F1 meets lighter |
| `boss_calm_s(F: int)` | static func | Boss calm opening (GDD 3.4, Round 56 B): for this many seconds of a boss fight the Boss only swings; then it enters |
| `run_fatigue_mult(F: int, S: int)` | static func | Run Fatigue (GDD 2.6, decision 12 Dec 2026 (5)): Stamina drain x run_fatigue for each new region of the run. |
| `late_fatigue_mult(run_seconds: float)` | static func | Late Fatigue (GDD 2.6, decision 12 Dec 2026 (5)): after late_fatigue_start_s of a run the drain doubles every late_fatigue_double_s. |
| `overrun_window(F: int)` | static func | Overrun window in seconds: overrun_s in Acts 1-2, endless_overrun_s above F200 (decision 12 Dec 2026 (7)). |
| `region_advantage(F: int)` | static func | Region element advantage (continuous per floor, decision 13 Dec 2026 (4)): bonus + step x clamp((region_pos - |
| `dmg(F: int, asc: int = 0)` | static func | Front-row enemy damage per hit on floor F. |
| `moncoin(F: int)` | static func | Unmultiplied front-row MonCoin drop on the real floor F. |
| `nodecoin(F: int, overflow: bool)` | static func | Unmultiplied front-row NodeCoin drop; overflow uses the Node Overflow growth. |
| `is_boss_floor(F: int)` | static func | True on boss floors (every boss_every floors and the final floor). |
| `is_milestone_floor(F: int)` | static func | True on milestone boss floors. |
| `region_index(F: int)` | static func | Region index 1..20; Endless floors cycle back to region 1. |
| `boss_hp(F: int, asc: int = 0)` | static func | Boss HP on floor F (milestone bosses get an extra multiplier); a boss is one body: only horde^boss_horde_share (MC Round 14). |
| `boss_hp_region(F: int)` | static func | HP factor of an Act 1 Region Boss by region (GDD 3.4, Round 56 C): boss_hp_act1[region - 1] up to the last floor |
| `class_slot(order: Array, cid: String)` | static func | Price slot of an element class (GDD 6.6, Round 56 D): its place in the order the classes were unlocked (0 = first); |
| `node_slot_cost(kind: String, slot: int, L: int = 1)` | static func | NodeCoin price of a slot-priced node (GDD 6.6, Round 56 D). kind: "unlock" (the NodeCoin fee next to its 1 |
| `horde_hp_mult(F: int)` | static func | Horde HP multiplier (Balance v5, GDD 2.3): max(1, mean members x horde_member_hp), continuous per floor; bosses |
| `act2_steps(F: int)` | static func | Act 2 step (continuous, decision 13 Dec 2026 (4)): 0 up to F100, then 0.1 a floor (F110 = 1, F200 = 10; the old |
| `threat(F: int, top: float)` | static func | Threat ramp of normal monsters (GDD 2.3, Round 56 C): 1 up to threat_from_floor, linear to `top` over |
| `threat_hp(F: int)` | static func | HP factor of the floor stream's monsters (threat ramp; not the Boss). |
| `threat_dmg(F: int)` | static func | Damage factor of the floor stream's monsters (threat ramp; not the Boss). |
| `pack_hp_mult(F: int)` | static func | HP multiplier of a floor pack: the horde multiplier x act2_wave_growth^act2_steps(F) x threat_hp(F) (bosses: |
| `act2_ward(F: int)` | static func | Elemental Ward (Balance v5, GDD 3.1): Act 2 monsters cut the damage of Majimon that are not Fusions by |
| `boss_act2_mult(F: int)` | static func | Act 2 Boss HP multiplier (GDD 7.1): boss_act2_growth^act2_steps(F) (F110 = 1 step ... F200 = 10; flat in Endless). |
| `rebirth_enemy_dmg_mult(rebirths: int)` | static func | Enemy damage multiplier after `rebirths` Rebirths (GDD 7.1); enemy HP does not change. |
| `boss_coin_mult(F: int)` | static func | Boss coin multiplier on floor F. |
| `M(L: int)` | static func | Upgrade damage curve M(L) with a continuous exponent. |
| `V(L: int)` | static func | Hero Vitality curve V(L). |
| `passive_mult(L: int)` | static func | Passive upgrade curve P(L). |
| `upgrade_cost(base_cost: float, L: int, growth: float = 0.0)` | static func | Price of the next Realm Upgrade level (L = current level). The cap is hard (Round 47 F): Spending stops a row at it. |
| `skill_mastery_mult(L: int)` | static func | Skill Mastery curve (GDD 5.4.1): a class's skill damage x (1 + skill_mastery_bonus x L). |
| `shop_floor(F: int)` | static func | The Merchant comes at the end of this floor when it is fought (F5, F15, ...; GDD 5.4.1). |
| `shop_price_scale(F: int)` | static func | Merchant price scale on floor F (decision 13 Dec 2026 (6)): shop_price_floors floors less shop_price_floors_step per |
| `ware_price(unit: float, price: float, count: int)` | static func | Price of a Merchant ware: unit = the whole MonCoin income of the offer's floor, price = the ware's factor, |
| `upgrade_cost_bulk(base_cost: float, L: int, n: int, growth: float = 0.0)` | static func | Price of n consecutive Realm Upgrade levels starting at L (sum of the rounded level prices). |
| `upgrade_max_affordable(base_cost: float, L: int, balance: float, max_n: int, growth: float = 0.0)` | static func | Largest n such that n levels from L are affordable (capped by max_n). |
| `class_power_growth(step: float)` | static func | A MajiMon Power row's own price growth (user bug list #4): upgrade_cost_growth x price_step^class_power_growth_share. |
| `auto_strike_rate(level: int, speed_all: float = 1.0)` | static func | Auto-Strike strikes per second (GDD 3.7): step x (1 + Node level) x Attack Speed, capped at auto_strike_max_mult |
| `mouse_rate(level: int, speed_all: float = 1.0)` | static func | Expected Mouse strikes per second (sim and bot): the player clicks by hand until Auto-Strike is faster. |
| `class_units(L: int)` | static func | Unit equivalent of a class's single MajiMon (Round 47 A): 1 + cp_unit_coef x Power level^cp_unit_exp (1 at level 0). |
| `evolve_row_mult(L: int)` | static func | Multiplier of an Evolved row (GDD 4.3, Round 56 E): x evolve_row_growth per 10 levels of the TOTAL Power level. |
| `evolved_units(L: int)` | static func | Unit equivalent of an Evolved form (GDD 4.3, Round 56 E): Evolve is one purchase, no stars. A function of the total |
| `fusion_units(L: int)` | static func | Multiplier of a Fusion Power row "fp:<recipe>" (GDD 4.5, Round 56 E): 1 + fp_unit_coef x L^fp_unit_exp. |
| `evolve_cost(F: int, density: int, price: float = 1.0, cost_mult: float = 1.0)` | static func | MonCoin price of Evolve (GDD 4.3, Round 56 E: one purchase, no later stages): evolve_cost_floors floors' income of |
| `fusion_cost(F: int, density: int, cost_mult: float = 1.0)` | static func | MonCoin price of a Fusion recipe (GDD 4.5, Round 56 E: one purchase per recipe): fusion_cost_floors floors' income. |
| `fusion_power_cost(F: int, density: int, L: int, cost_mult: float = 1.0)` | static func | Price of level L + 1 of a Fusion Power row (GDD 4.5, Round 56 E): fp_cost_floors floors' income x fp_cost_growth^L |
| `floor_slots(density: int)` | static func | Enemy slots of a floor (GDD 2.3: no waves, a floor is one stream): floor_slots + density_slots per Crowd Density level. |
| `floor_coin_units(density: int, F: int, count: int = -1)` | static func | Front-equivalent coin units of the first `count` slots of floor F (all slots when -1). |
| `slot_role(i: int, F: int)` | static func | Enemy role of slot i on floor F: WAVE_PATTERN[3i mod 10] (locked roles fall back to front). |
| `map_spawn_distance(F: int)` | static func | Spawn distance of floor F's map (GDD 2.3): small maps first, base + step per region, capped. |
| `map_cap(F: int)` | static func | Capacity of floor F's map (GDD 2.3): at most this many packs on the field at once; the rest wait at the gate. Per floor: |
| `map_speed_mult(F: int)` | static func | Speed multiplier of floor F's map (GDD 2.3): creatures cross every map in the same time (spawn distance / base). |
| `floor_groups(F: int)` | static func | Groups of floor F (decision 13 Dec 2026 (4)): floor_groups on F1, rising evenly to floor_groups_dense on the first floor |
| `group_size(F: int, n_slots: int)` | static func | Crowd stream (GDD 2.3): slots of one group, ceil(slots / floor_groups(F)), small on the first floors (group_first + F - 1). |
| `slot_spawn_s(i: int, F: int, n_slots: int)` | static func | Mean seconds from the floor's start to slot i's spawn (GDD 2.3, Round 47: random spawns, no groups): group k's |
| `slot_spacing_s(F: int, n_slots: int)` | static func | Seconds between two slots' mean spawns on floor F (GDD 2.3): a group window shared by its slots. |
| `head_start_moncoin(F: int, density: int, floors: float)` | static func | Head Start (GDD 6): base MonCoin a run starts with, `floors` floors' income of its start floor F (before multipliers). |
| `resolve_bonus(stacks: int)` | static func | Share of damage, Max HP and Max Stamina from Resolve stacks (GDD 2.4): the first resolve_late_from stacks give |
| `resolve_after_run(resolve: int, new_boss: bool, lost: bool)` | static func | Resolve stacks after a run (GDD 2.4): 0 when the run killed a new Region Boss; +1 (at most resolve_max) when it |
| `top_start_floor(record_boss: int)` | static func | Highest start floor (GDD 2.4): the first floor of the highest region whose boss fell this cycle (Record Boss F100 -> |
| `trail_count(slots: int, trail_thin: float)` | static func | Enemy slots of a Cruise floor with Trail Memory (round half up, at least 1). |
| `boss_floor_count(F: int, count: int)` | static func | Slots of a boss floor's stream before the boss: boss_floor_stream of them (at least 1); other floors unchanged (MC Round 10). |
| `trail_coin_scale(density: int, F: int, count: int)` | static func | Per-kill coin multiplier that keeps a thinned floor's total coin equal to a full floor. |
| `can_afford(balance: float, price: float)` | static func | Purchase check with a relative epsilon; never compare floats with ==. |
| `crit_factor(chance: float, cdmg: float)` | static func | Expected crit multiplier: 1 + chance * (crit damage - 1), chance capped. |
| `upgrade_cap(upgrade_cap_add: float, rebirths: int)` | static func | Realm Upgrade soft cap (levels above it cost more) from the upgrade_cap stat bonus and rebirth count. |
| `remembered_path_floor(rebirths: int)` | static func | Remembered Path (GDD 7.3): highest boss floor counted as killed after Rebirth number `rebirths` |
| `boss_mutatecoin(tier: int)` | static func | MutateCoin of a Region Boss first kill: tier 0 base, 1 Mutate Abundance I, 2 Mutate Abundance II. |
| `endless_rc_gain(F: int, rewarded: int)` | static func | Endless RC (GDD 8.1): each new 10-floor boss threshold above F200 pays endless_rc_per_threshold on its first |
| `asc_charge(F: int, record_at_start: int)` | static func | Eternal Ascension charge (GDD 8.2): an Endless boss kill or Boss Pass no more than endless_asc_band floors below |
| `endless_cap_bonus(F: int)` | static func | Endless stretch of the Realm Upgrade level cap: + endless_upgrade_cap_per_floor x (F - 200). |
| `gate_floor(rebirths: int)` | static func | Next Rebirth step: the floor whose boss gives one Rebirth right (100 + 10 R). Only the first one (F100, the end of |
| `max_floor(rebirths: int, crown: bool)` | static func | Highest reachable floor: the end of Act 1 until the first Rebirth, then the end of Act 2, F999 with the Crown. |
| `rebirth_rights(rebirths: int, record_boss: int)` | static func | Rebirth rights waiting (GDD 7.1): Rebirth step bosses (F100, F110 ... F190) killed in this cycle minus the Rebirths |

### game/scripts/systems/fusion_table.gd

_class_name FusionTable · extends RefCounted — Elemental Fusion (GDD 4.5, 5.4; Round 56 E): recipes, the one-time price and the auto order (same as sim.next_fusion)._

| Sembol | Tür | Açıklama |
|---|---|---|
| `recipe_id(a: String, b: String)` | static func | Recipe id of two elements in data order ("fire+water"), or "" when the pair is not a recipe. |
| `elements(fid: String)` | static func | The two elements of a recipe. |
| `unlocked()` | static func | Fusion is open: the Elemental Fusion Root (rb_elemental_fusion) is owned. |
| `fee(run: RunState)` | static func | Price of a new recipe (Round 56 E: one purchase per recipe; Formulas.fusion_cost at the run's start floor, so it |
| `missing(run: RunState, fid: String)` | static func | Classes of a recipe that are not Evolved now (NajiMon first); empty when the parts are ready. |
| `can_fuse(run: RunState, fid: String)` | static func | A recipe can be bought now: Fusion open, not owned yet, NovajiMon and both elements Evolved, the price affordable. |
| `fuse(run: RunState, fid: String)` | static func | Buys a recipe (GDD 4.5, Round 56 E): the Fusion joins the field for the rest of the run; its parts are NOT consumed |
| `auto_choice(run: RunState, favorites_only := false)` | static func | The recipe the auto order buys next (sim.next_fusion): NovajiMon and two Evolved elements, not owned yet; the pair |
| `_key_greater(a: Array, b: Array)` | static func | Tuple comparison of two auto-order keys (Python's max in sim.next_fusion). |

### game/scripts/systems/game_settings.gd

_class_name GameSettings · extends RefCounted — Applies Profile.settings (GDD 12.3): window mode, audio buses, rebindable keys (InputMap actions), number format;_

| Sembol | Tür | Açıklama |
|---|---|---|
| `ACTIONS` | const | Rebindable actions, in the order of the Controls column (labels: ui.key.<action>). Esc is fixed (Settings). |
| `BUSES` | const | Audio buses and their settings.audio keys. |
| `MODIFIERS` | const | Keys that cannot be bound alone. |
| `apply_all()` | static func | Applies every setting that has an engine side. |
| `apply(key: String)` | static func | Applies one Display setting after a change. |
| `apply_window()` | static func | Fullscreen or windowed (never on a headless display or in developer runs). |
| `apply_audio()` | static func | Bus volumes from settings.audio (0..1, linear); the Music and SFX buses are created when missing. |
| `ensure_buses()` | static func | Makes the Music and SFX buses and the mix effects once (GDD 13.3): a gentle compressor on SFX keeps a crowd of |
| `_bus(bus_name: String)` | static func | Index of a bus, adding it (sent to Master) when it does not exist yet. |
| `apply_keys()` | static func | Rebuilds the InputMap actions from settings.keys (an empty key leaves the action unbound). |
| `key_code(act: String)` | static func | Keycode bound to an action (KEY_NONE when unbound). |
| `key_text(act: String)` | static func | Key name shown for an action ("—" when unbound). |
| `rebind(act: String, kc: Key)` | static func | Binds a key to an action; the same key is taken off any other action (GDD 12.3). Returns false for Esc/modifiers. |
| `reset_keys()` | static func | Restores the default keys. |
| `pressed(event: InputEvent, act: String)` | static func | True when the event presses the action (no echo; the action may be missing in tests). |
| `vfx_level()` | static func | VFX intensity: 2 = Full, 1 = Balanced, 0 = Minimal. |
| `dmg_numbers()` | static func | Damage number mode: "all", "crits" or "off". |
| `should_play_cutscene(id: String)` | static func | A cutscene plays unless Auto-skip Seen Cutscenes is on and it was seen before; marks it seen. |

### game/scripts/systems/guide.gd

_class_name Guide · extends RefCounted — Guides (GDD 12.4): the first time the player can use a feature the game stops, lights the place up and says how._

| Sembol | Tür | Açıklama |
|---|---|---|
| `STEPS` | const | Guide ids in the order they are checked. |
| `INFO` | const | Guides that only explain (closed with "Got it"); the others wait for the player's action. |
| `GAP_S` | const | Seconds between two guides, so they never chain without a breath. |
| `seen(id: String)` | static func | The guide was already shown on this profile or on any other profile of this computer. |
| `mark(id: String)` | static func | Marks a guide as shown, on this profile and for the whole account. |
| `reset_seen()` | static func | Settings: every guide shows once more (account list and this profile's marks are cleared). |
| `active()` | static func | Guides are on in the settings and for this session. |
| `due(run: RunState, st: int)` | static func | The first guide whose moment has come ("" when none): the run is in play and the feature can be used right now. |
| `_ready_now(id: String, run: RunState, fighting: bool)` | static func | The moment of one guide has come. |
| `begin(id: String, run: RunState)` | static func | Remembers where the player stands when a guide opens (to see the action happen). |
| `done(id: String, run: RunState)` | static func | The player did what the guide shows (or it is no longer possible): the guide closes and the game goes on. |
| `evolve_class(run: RunState)` | static func | The first class whose first Evolve is affordable now ("" when none). |
| `over_cap_line(run: RunState)` | static func | The first Upgrade row at its hard cap ("" when none): the Upgrade Cap hint (MC Round 9b; Round 47 F). |

### game/scripts/systems/hero_anim.gd

_class_name HeroAnim · extends RefCounted — Picks the hero's animation clip (display only, GDD 13): a looping base clip chosen by the walking pace, short_

| Sembol | Tür | Açıklama |
|---|---|---|
| `WALK_PACE` | const | Walking pace (world px per second) above which the base clip is "walk", then "run". |
| `RUN_PACE` | const |  |
| `HURT_GAP` | const | Seconds before a second "hurt" clip may play (the hit flash still shows every hit). |
| `HURT_HOLD` | const | Seconds the hurt clip holds against new casts, so a player who keeps clicking still sees the hit (Round 56 A). |
| `CAST_FROM` | const | First frame played of a clip that opens on the standing pose: the cast skips its wind-up because the spell has |
| `HURT_FROM` | const |  |
| `tick(delta: float, pace: float)` | func | Advances the clips and picks the base clip from the walking pace. |
| `cast()` | func | A Mouse spell left the hand. |
| `hurt()` | func | The hero took a hit; returns true when the hurt clip started (it interrupts a cast; the cooldown keeps it away). |
| `play_intro(kind: StringName)` | func | Revive: plays the intro clip ("revive" or "get_up") once before the first wave. |
| `end(reason: StringName)` | func | The run ended: plays the clip of that ending and keeps it. |
| `clip()` | func | Clip shown right now. |
| `time()` | func | Seconds into the clip shown right now. |
| `end_clip(reason: StringName)` | static func | Clip of a run ending: death, exhausted (one knee), retreat (magic exit); cap, gate, crown and f999 are victories. |
| `_play(name: String, from: int)` | func | Starts a one-shot clip at a frame. |

### game/scripts/systems/number_format.gd

_class_name NumberFormat · extends RefCounted — Player-facing number formatting (GDD 12.3 / 14.4): 999, 1.23K ... 1.00Dc, then 1.25e36._

| Sembol | Tür | Açıklama |
|---|---|---|
| `SUFFIX` | const | Short-scale suffixes; index = power of 1000. |
| `fmt(x: float)` | static func | Formats a number with three significant digits and a suffix. |
| `_sig3(v: float)` | static func | Three significant digits keeping trailing zeros (1.00, 12.3, 456). |
| `_sci(x: float)` | static func | Scientific form such as 1.25e36. |
| `_trim(s: String)` | static func | Removes trailing zeros and a trailing dot. |
| `grouped(n: int)` | static func | Whole number with thousands separators (e.g. 1,482) for counters such as kills. |

### game/scripts/systems/pause_menu_text.gd

_class_name PauseMenuText · extends RefCounted — Text of the first row of the game menu and of Back buttons (GDD 12.1): "Back to <screen name>"._

| Sembol | Tür | Açıklama |
|---|---|---|
| `back(screen_name: String)` | static func | "Back to <screen name>" for a screen script name ("node_tree_screen", "summary", "main_menu", ...); an unknown |

### game/scripts/systems/run_state.gd

_class_name RunState · extends RefCounted — State of one run (lost on death except what Profile already holds)._

| Sembol | Tür | Açıklama |
|---|---|---|
| `_init()` | func | Starts every class counter at zero. |
| `present(cid: String)` | func | True when any form of a class is on the field (passives and Power rows need this); a Fusion holds NajiMon and |
| `is_evolved(cid: String)` | func | The class's MajiMon is in its Evolved form. |
| `has_fusion(fid: String)` | func | The recipe was bought this run (its Fusion is on the field). |
| `fusion_types(with_cid := "")` | func | Fusion types on the field; with_cid limits them to recipes holding that element. |
| `form_weight()` | func | Form weight (GDD 4.5, Round 56 E; Sovereign's Decree): every Evolved form counts 1, every Fusion fusion_weight. |
| `present_classes()` | func | Class ids with any form on the field, in data order. |
| `lift_stars(d: Dictionary)` | static func | Lifts the packed fields of a run saved with stars (before Round 56 E) to the one-purchase model: a class with stars is |
| `SNAPSHOT_KEYS` | const | Fields of the floor-start snapshot (GDD 14.3): everything a floor replays from. |
| `LIVE_KEYS` | const | Fields saved live (they change mid-floor and must not replay): cards and rights, MutateCoin count. |
| `pack(keys: Array)` | func | The listed fields as JSON-ready values. |
| `unpack(d: Dictionary)` | func | Restores listed fields from JSON (numbers come back as float: int fields and int maps are converted). |
| `pending_cards()` | func | Card rights waiting for a pick. |
| `level(line: String)` | func | Level of an upgrade line. |

### game/scripts/systems/spending.gd

_class_name Spending · extends RefCounted — Realm purchases and the single auto-spend algorithm (GDD 5.4): Upgrades, Evolve and Fusion (one MajiMon per class,_

| Sembol | Tür | Açıklama |
|---|---|---|
| `ALWAYS_LINES` | const | Upgrade lines that are always visible. |
| `level_cap(run: RunState)` | static func | Hard cap of every Realm Upgrade line on the run's current floor (Round 47 F; Upgrade Cap Nodes raise it, Endless |
| `NO_CAP` | const | A level count no row reaches: the cap of a Fusion Power row (it has none). |
| `line_cap(run: RunState, line: String)` | static func | Cap of one row (Round 56 E): an Evolved class's Power row goes evolve_cap_bonus past the common cap (the row keeps |
| `rebirth_mult()` | static func | Price multiplier of run-priced purchases (Evolve, Fusion): the Rebirth MonCoin multiplier. |
| `fusion_lines(run: RunState)` | static func | Fusion Power rows of the recipes bought this run, in purchase order. |
| `all_lines(run: RunState)` | static func | Every row auto-buy and the no-purchase hint look at: the two hero rows, the class rows, then the Fusion Power rows. |
| `line_data(line: String)` | static func | upgrade_lines.json record of a line key ("cp:<class>" -> class_power, "pas:<class>" -> passive). |
| `growth(line: String)` | static func | Own price growth of a line (0 = the common upgrade_cost_growth); a MajiMon Power row grows by its class's own rate. |
| `base_cost(line: String)` | static func | Base price of an upgrade line; a MajiMon Power row costs base x its class's price x Trainer (user bug list #4). |
| `class_lines(run: RunState)` | static func | Class Power lines of classes on the field, their Skill Mastery lines, then Passive lines of active passives |
| `price(run: RunState, line: String, n: int)` | static func | Price of buying n levels of a line now (n <= 0 means none affordable). A Fusion Power row is priced from the run's |
| `MAX_BULK` | const | Most levels one Max purchase may buy. |
| `amount(run: RunState, line: String, mode: int)` | static func | How many levels a buy mode gives: 1, 10 or -1 (Max = as many as buy_max_share of the balance allows, at least 1: |
| `at_cap(run: RunState, line: String)` | static func | The line reached its hard cap: no more levels this run until an Upgrade Cap Node raises it (Round 47 F). |
| `buy_upgrade(run: RunState, line: String, n: int)` | static func | Buys n levels of a line if affordable; returns true on success. |
| `ware_price(run: RunState, wid: String)` | static func | Price of a ware of the open Merchant offer (GDD 5.4.1); INF when it is not on offer. |
| `buy_ware(run: RunState, wid: String)` | static func | Buys one ware of the open Merchant offer; the offer closes. Returns true on success. |
| `evolve_price(run: RunState, cid: String)` | static func | MonCoin price of the class's Evolve (Round 56 E: one purchase, no later stages); Merge Mastery and the Rebirth MonCoin |
| `can_evolve(run: RunState, cid: String)` | static func | The class's Evolve node is owned and its MajiMon is still in its base form on the field. |
| `evolve(run: RunState, cid: String)` | static func | Evolves a class's MajiMon for MonCoin (Round 56 E: once): the base form becomes the Evolved form and its Power row |
| `spendable(run: RunState)` | static func | MonCoin auto-buy may use: the balance minus the Fusion Reserve bank (the bank never exceeds the balance). |
| `cheapest_price(run: RunState)` | static func | Cheapest next purchase of the run (an upgrade level, an Evolve or a Fusion recipe; INF when none): the no-purchase |
| `auto_spend(run: RunState, force := false)` | static func | Auto-spend (GDD 5.4, same order as sim.spend): the cheapest affordable candidate; Evolve and a new Fusion recipe are |
| `_buy_loop(run: RunState, force: bool, upgrades: bool, evolving: bool, fusing: bool)` | static func | The auto-spend loop: the cheapest open candidate (Evolve and a new Fusion recipe weighed by evolve_spend_weight), until |

### game/scripts/systems/unit_anim.gd

_class_name UnitAnim · extends RefCounted — Animation clips of army forms, LunaMon and monsters (display only, GDD 13.2). An army form keeps a small state: a_

| Sembol | Tür | Açıklama |
|---|---|---|
| `SHOT_FROM` | const | First frame of a one-shot clip (frame 0 is the standing pose, and the shot has already left). |
| `RESTART_AFTER` | const | Share of an attack clip that must have played before the next attack may restart it (fast attackers do not stutter). |
| `HIT_AT` | const | Share of a monster's attack clip at which its hit lands. |
| `ATTACK_SHARE` | const | A monster's attack clip takes at most this share of its attack interval (fast attackers play it faster). |
| `_init(unit_kind: String, unit_id: String)` | func | An animation state for the unit res://art/<kind>/<id>.png. |
| `tick(delta: float, pace: float)` | func | Advances the clips and picks the base clip from the hero's walking pace (the army walks and runs with the hero). |
| `play(clip: String)` | func | Starts a one-shot clip ("attack" or "skill"); returns true when it started. A skill plays out before an attack |
| `clip()` | func | Clip shown right now. |
| `frame()` | func | Frame of the clip shown right now. |
| `enemy_pose` | static func | Pose of a monster from its combat record: [clip, frame], or ["", 0] when it has no sheet (the still sprite is |

### game/scripts/systems/visuals.gd

_class_name Visuals · extends RefCounted — World visuals (GDD 13): the sprite from res://art if the file exists, else a coloured placeholder shape; sizes do not a…_

| Sembol | Tür | Açıklama |
|---|---|---|
| `ELEMENT_COLORS` | const | Element colours for placeholders (UI palette family, TECHNICAL 4.11). |
| `ROLE_SHAPES` | const | Placeholder shape and half-size per enemy role (front square, tank big square, back triangle, swarm small circle). |
| `HERO_COLOR` | const | Hero colour (UI gold). |
| `HP_COLOR` | const | HP bar colour. |
| `STRIKE_COLOR` | const | Mouse strike ring colour. |
| `CURSOR_TIP` | const | Hot spot of the mouse cursor art (art/ui/cursor.png): the arrow tip, in art pixels. |
| `SPELL_COLOR` | const | Mouse spell colours (the hero's blue-violet flame): glow / trail and bright core. |
| `SPELL_CORE` | const |  |
| `CHILL_COLOR` | const | Chilling Field zone colour. |
| `CARD_FX` | const | Card mechanic rings (EventBus.card_effect kind -> [colour, default radius px]). |
| `SHIELD_COLOR` | const | Armor Stance shield ring. |
| `BREATH_COLOR` | const | Flame Breath cone. |
| `PROJECTILE_COLOR` | const | Boss projectiles (shoot them down with the Mouse). |
| `FIELD_SIZE` | const | Realm field on the 1280x720 UI: left of the 380 px right panel; the world fills all of it (UI reference). |
| `WORLD_SCALE` | const | World pixel scale in the field. One knob: 900/640 fills the field with a 640x512 world; 2.0 gives sharp |
| `COMBAT_BAND_H` | const | Height of the combat lane band in world px (CombatSim coordinates); centred vertically in the world view. |
| `RENDER_SCALE` | const | Supersampling of the world SubViewport: it renders RENDER_SCALE pixels per world px so the detailed sprites stay |
| `SPRITE_H` | const | Drawn height of a sprite in world px by kind (GDD 13.1); the art itself is larger and is scaled down. |
| `HERO_ANIMS` | const | Hero animation clips (res://art/hero/anim/<clip>.png: square cells in a row, made by tools/art_import.py): |
| `HERO_CELL` | const | Cell side of a hero animation sheet in art px, and the height of the standing figure inside a cell (the cell |
| `HERO_FIGURE_H` | const |  |
| `UNIT_CLIP_S` | const | Unit animation clips (Majimon forms, LunaMon and monsters; GDD 13.2): seconds one pass of a clip takes. Sheets are |
| `UNIT_CELL` | const | Cell side of a unit sheet in art px, the gap under the figure's feet and the longest side a figure may have in a |
| `UNIT_FOOT` | const |  |
| `UNIT_FIT` | const |  |
| `SPRITE_MAX_ASPECT` | const | A sprite may be this much wider than its height before it is scaled by width instead. |
| `MAP_SCALE` | const | World px per art px of the region layers (ground, top strip, front strip); with RENDER_SCALE it gives whole pixels. |
| `MAP_FRONT_TOP` | const | World-view y of the front strip's top row: just under the lowest army row, so the strip never covers a sprite |
| `world_view_size()` | static func | World SubViewport size in world pixels for the current scale. |
| `world_origin()` | static func | Offset from world-view pixels to CombatSim coordinates (combat band centred vertically). |
| `texture(kind: String, id: String)` | static func | Texture for res://art/<kind>/<id>.png, or null when no art exists yet. |
| `FX_HIT_SCALE` | const | World px per art px of an effect (res://art/vfx, made by tools/art_import.py vfx): a hit on a monster and a skill |
| `FX_SKILL_SCALE` | const |  |
| `FX_STEP` | const |  |
| `fx_spec(key: String)` | static func | Sheet record of an effect ("fire_hit", "air_skill"): {frames, w, h, px, py (pivot), fps, ground}; empty when the |
| `fx_scale(skill: bool, evolved: bool, on_boss: bool)` | static func | Drawn scale of an effect: by kind, larger for an Evolved or Fusion form and for a hit on a Boss. |
| `fx_key(cid: String, skill: bool)` | static func | Effect key of a class's basic hit or skill ("water", true -> "water_skill"). |
| `fx_life(key: String)` | static func | Seconds an effect plays (0 when the art is missing). |
| `draw_fx(ci: CanvasItem, key: String, t: float, p: Vector2, scale: float, alpha := 1.0)` | static func | Draws the frame of an effect t seconds in, its pivot at p (world px), scale world px per art px. False when the |
| `slug(display_name: String)` | static func | File name of a display name: "Timber Wolf" -> "timber_wolf" (tools/art_import.py uses the same rule). |
| `enemy_id(F: int, role: String)` | static func | Art id of the monster that plays a role in the region of floor F (regions.json monsters), "" when there is none. |
| `region_enemy_ids(F: int)` | static func | Art ids of every monster of the region of floor F. |
| `enemy_texture(F: int, role: String)` | static func | Sprite of the monster that plays a role in the region of floor F, or null. |
| `form_id(cid: String, evo: bool)` | static func | Art id of a base class or its Evolved form ("fire", "fire_evo"). |
| `icon(key: String)` | static func | Icon art for an icon key (nodes.json "icon", GDD 13): "majimon:<class>" / "majimon_evo:<class>" is that form's |
| `form_texture(cid: String, evo: bool, fusion := false)` | static func | Sprite of an army form: base class, Evolved form or Fusion recipe ("a+b"), or null. |
| `region_layer(F: int, layer: String)` | static func | The three layers of a region (GDD 13.1): "ground" (tiles both ways), "top" (scenery strip) and "front" (foreground |
| `card_layout(card_id: String)` | static func | Text boxes of a card picture as fractions of it: {"rarity", "name", "desc"} -> [x, y, w, h] (res://art/cards/ |
| `draw_art(ci: CanvasItem, kind: String, id: String, p: Vector2, h: float)` | static func | Draws the sprite res://art/<kind>/<id>.png centred at p with height h and returns true, or returns false when it |
| `sprite_size(tex: Texture2D, h: float)` | static func | Size a sprite is drawn at for the height h (width capped by SPRITE_MAX_ASPECT). |
| `draw_sprite(ci: CanvasItem, tex: Texture2D, p: Vector2, h: float, tint := Color.WHITE)` | static func | Draws a sprite centred at p with the given height in the caller's units (width capped by SPRITE_MAX_ASPECT); |
| `SHADOW_COLOR` | const | Ground shadow under every body (GDD 13.1): colour, width as a share of the body width, height as a share of the |
| `SHADOW_WIDTH` | const |  |
| `SHADOW_FLAT` | const |  |
| `SHADOW_SINK` | const |  |
| `SHADOW_POINTS` | const |  |
| `draw_shadow(ci: CanvasItem, foot: Vector2, body_w: float)` | static func | Draws a soft flat ellipse on the ground for a body whose feet are at `foot` and whose drawn width is `body_w` |
| `hero_frames(clip: String)` | static func | Frames in a hero animation clip (0 = no sheet, the still sprite is drawn instead). |
| `hero_clip_fps(clip: String)` | static func | Frames per second of a hero animation clip. |
| `hero_clip_length(clip: String)` | static func | Seconds a hero animation clip takes to play once. |
| `hero_frame(clip: String, t: float, n: int)` | static func | Frame shown `t` seconds into a clip of `n` frames: a looping clip wraps to its loop frame, the others hold the last. |
| `draw_hero(ci: CanvasItem, clip: String, t: float, p: Vector2, h: float, tint := Color.WHITE)` | static func | Draws the hero's animation frame with the standing figure `h` world px tall, centred on p (the same point and size |
| `unit_sheet(kind: String, id: String, clip: String)` | static func | Animation sheet of a unit clip, or null: the clip does not exist, or the sheet is still loading. Sheets load in the |
| `drop_unit_sheets(kind: String, keep: Array[String])` | static func | Forgets the loaded unit sheets of a kind, except those of the ids to keep (the monsters of a region left behind |
| `unit_frames(kind: String, id: String, clip: String)` | static func | Frames in a unit clip (0 = no sheet yet: the still sprite is drawn instead). |
| `unit_frame(clip: String, t: float, n: int, loop: bool)` | static func | Frame shown `t` seconds into a unit clip of `n` frames: a loop wraps, a one-shot holds its last frame. |
| `draw_unit` | static func | Draws one frame of a unit clip so that the standing figure is `h` world px tall and centred on p: the same point |
| `body_radius(role: String)` | static func | Placeholder body radius of a role (also used for mouse hit tolerance). |
| `element_color(el: String)` | static func | Colour of an element id. |
| `ETERNAL_TINT` | const | Tint the "Eternal" palette mixes into Endless regions (GDD 8.1). |
| `region_color(F: int)` | static func | Region colour of a floor: its element, shifted toward the Eternal palette on Endless floors (F201+). |
| `LUNAMON_COLOR` | const | LunaMon's warm light (GDD 13.2). |
| `LUNAMON_OFFSET` | const | LunaMon floats at the hero's shoulder (world px offset from the hero). |
| `LUNAMON_HEEL` | const | With its sprite LunaMon stands at the hero's heel instead (world px offset from the hero). |
| `draw_lunamon(ci: CanvasItem, hero: Vector2, clock: float)` | static func | Draws LunaMon, the hero's non-combat companion (GDD 3.1, 13.2): its sprite if the file exists, else a small |
| `draw_shape(ci: CanvasItem, role: String, p: Vector2, col: Color)` | static func | Draws one role shape centred at p on a CanvasItem. |
| `stack_tier(n: int)` | static func | Stack tier of a base form with n units (GDD 4.2): 0 single bolt, 1 volley (x3), 2 big bolts with trail (x6). |
| `draw_majimon(ci: CanvasItem, cid: String, evo: bool, p: Vector2, scale := 1.0)` | static func | Draws a Majimon icon centred at p: its sprite, or the placeholder (colour = element, a rounded body with eyes; |
| `class_color(cid: String)` | static func | Colour of a class's element. |
| `draw_fusion(ci: CanvasItem, fid: String, p: Vector2, scale := 1.0)` | static func | Draws a Fusion icon centred at p: its sprite, or the placeholder (GDD 4.5: a larger body split into its two |

### game/tests/run_tests.gd

_extends Node — Headless test scene: Formulas vectors, NumberFormat, run loop, army and combat scenarios. Exit code 0 = all passed._

| Sembol | Tür | Açıklama |
|---|---|---|
| `VECTORS` | const | Generated by tools/export_json.py from tools/sim.py. |
| `INT_ARG_FNS` | const | Arguments that are floors, levels or counts and must be passed as int. |
| `SCENARIO_SEEDS` | const | Seeds per combat scenario (test 7): the Godot average over all of them is compared with the sim. |
| `LOOP_MOUSE_BONUS` | const | Mouse damage bonus of the step-2 loop run (dev stat source; the loop tests the run cycle, not the first-run balance). |
| `SCENARIO_RELOAD_S` | const | Majimon reload time between scenario floors (the floor transition): the skill timers fill on the empty field, as the |
| `FORMAT_CASES` | const | Number format examples from GDD 14.4. |
| `_ready()` | func | Runs every suite, prints a summary and quits with the result code. |
| `_run_anims()` | func | GDD 13.2: Majimon forms, LunaMon and the Act 1 monsters are animated. Every sheet exists, an army form picks its |
| `_run_tree()` | func | GDD 12.1: a Node tile looks different when it can be bought, when the coin is short, when it is maxed, when it is |
| `_tree_playtest_fixes()` | func | Node Tree fixes from the 12 Dec 2026 playtest: a MutateCoin price keeps its violet when short (never the red of "not |
| `_run_playtest_ui()` | func | Screen fixes from the 12 Dec 2026 playtest: "1 new Node" in the singular, the Prologue's "next" hint after its |
| `t_kept_reset()` | func | Forgets the Node Tree view kept for the session (its next visit opens at the default zoom again). |
| `_run_meter()` | func | DPS meter (GDD 12.2): every point of damage is credited to its source (overkill is not), damage over time to the |
| `_run_field()` | func | Army on the field (GDD 13.2): one body per class or Fusion, each keeps its slot when others join, nothing flies |
| `_run_vfx()` | func | GDD 13.1: every class has a hit and a skill effect sheet; an attack tells the view which monster it struck and the |
| `_buttons_in(n: Node)` | func | Every Button under a node, in tree order. |
| `_label_with(n: Node, text: String)` | func | First Label under a node whose text is exactly `text` (null when none). |
| `_button_with(n: Node, text: String)` | func | The Button under a node that shows a text, or null. |
| `_run_menus()` | func | GDD 12.1-12.3: Esc opens the game menu (Pause in a run, the menu card between runs), the Node Tree has the gear |
| `_run_vectors()` | func | Calls every Formulas function listed in the vector file and compares with tolerance. |
| `_run_format()` | func | Checks NumberFormat against the documented examples. |
| `_run_loop()` | func | Plays one run from F1 with auto-strike and auto-spend until death (step 2 loop). A no-Node hero cannot clear F1 in |
| `_step_until(pred: Callable, max_steps: int)` | func | Steps the run until a predicate holds or the step budget runs out; returns true if the predicate held. |
| `_run_first_run()` | func | GDD 15.6-B #1 (Balance v3): the first run is a normal run with 20 Stamina; it ends "exhausted" after its Stamina clock, |
| `_run_stamina()` | func | GDD 2.6: Stamina drains by region rate in floor fights and transitions; not at the Revive stop or in Boss fights; a Boss kill and |
| `_whole(x: float)` | func | True when x is a whole number. |
| `BOT_MC_ORDER` | const | Order in which the playtest bot spends MutateCoin and Rebirth Coin (the simulator's player uses the same order). |
| `BOT_RC_ORDER` | const |  |
| `_run_playtest()` | func | Bot playthrough in the real game loop (developer report, never part of the default run): |
| `_start_probe()` | func | Developer probe (MC Round 58: "the first start at F11 is a coin flip"): many starts of one profile with different |
| `BOT_WARES` | const | Simulator preference order of the Merchant's wares (content.WARES sim_rank). |
| `_playtest_shop(run: RunState)` | func | The playtest bot at the Merchant (GDD 5.4.1), the simulator's player: while an offer waits it sets sim_shop_save of |
| `_playtest_hands(rng: RandomNumberGenerator)` | func | The playtest bot's hands (GDD 3.10): opens sim_chest_collect of the chests. |
| `_purchase_count(run: RunState)` | func | Purchases made in a run so far: Upgrade levels plus Evolves and Fusion recipes (the playtest bot's activity counter). |
| `_playtest_buy_nodes(policy: String, rng: RandomNumberGenerator)` | func | Spends Rebirth Coin, MutateCoin and NodeCoin by the bot's policy (cheapest, random, no_stamina, no_build); returns |
| `_run_soft_cap()` | func | GDD 5.2 hard cap (Round 47 F): every Upgrade row stops at its cap (Lv 20/20); Upgrade Cap Nodes raise it. |
| `_run_integers()` | func | GDD 3.9 integer rule: enemy HP, hero HP, Stamina maximum, hits, coins and prices are whole numbers. |
| `_run_climb()` | func | GDD 15.6-B #3 (decisions 10 Dec 2026 (4), 12 Dec 2026 (3)): Record Boss F50: a Revive starts on F51, the region after |
| `_run_overrun()` | func | GDD 2.4 (Overrun): a floor the army melts within overrun_s falls at once: full coins, no Stamina, no transition; |
| `_run_resolve()` | func | GDD 2.4 (Resolve): a lost run adds a stack (damage, Max HP and Max Stamina for the next run), a Retreat does not, |
| `_run_hands()` | func | GDD 3.10: the Boss's charged attack (break it by a click on the weak point |
| `_run_armor()` | func | GDD 3.5 Armor (decision 12 Dec 2026 (3)): it cuts each hit by its size next to Max HP, never more than armor_cap; a |
| `_run_skill_areas()` | func | GDD 4.1 skill areas (decision 12 Dec 2026 (3)): every class's skill strikes its own area; the main target is always |
| `_horde_probe()` | func | GDD 5.4.1 / 6.6: Merchant (offer on fought F5 floors, price, one ware per offer, run-long stat), Skill Mastery |
| `_dev_dump()` | func | Developer: prints the Nodes each Act 1 test profile owns, per branch, and its Stamina, HP and damage stats. |
| `_run_guide()` | func | player does the thing, an info guide with "Got it"; each shows once; the switch in Settings turns them off. |
| `_run_audio()` | func | Element Affinity (GDD 6): a class takes its element's bonus, a Fusion takes the bonuses of both elements multiplied. |
| `_run_affinity()` | func |  |
| `_run_prices()` | func | GDD 4.2, 6.3: every class has its own Power and Evolve price; a higher tier of a Node chain costs more than the second-to-last |
| `_run_depth()` | func | (own price growth, skill damage), exclusive Nodes, class Bonds, Kinship and the Echo branch. |
| `_run_army()` | func | GDD 4.2-4.4 / 5.4: one MajiMon per class, its Power, Evolve by MonCoin, passives, auto-spend and automation gating. |
| `_run_backline()` | func | GDD 3.1: Majimon skip the back row while a front enemy is up; Backline Focus classes aim at it first. |
| `_run_volley()` | func | Focus / Spread volley (GDD 4.2): shares always sum to 1; Focus hits one enemy, Spread splits over the nearest, |
| `_run_boss()` | func | Boss kit (GDD 3.4): the damage budget keeps the average boss DPS, Phase 2, regen, Armor Stance, summons, projectiles. |
| `_run_cards()` | func | GDD 15.6-B #8: 10 000 offers from one seed - first-slot rarity within 1% of its weight share, no duplicate and no |
| `_run_mouse()` | func | Mouse strike (GDD 3.7): single target until the first area bonus, free clicking, Auto-Strike, the spell's flight, the |
| `_click(button := MOUSE_BUTTON_LEFT, pressed := true)` | func | Atmosphere particles and ground shadows (GDD 13.1): every region has a particle set whose sprites exist; the VFX |
| `_run_toasts()` | func | Toasts close on a click (user decision): the shared helper, the achievement toast queue and the two HUD notices. |
| `_last_spawn(c: CombatSim)` | func | Spawn time of the last creature of a fresh floor (every group of the floor is due after it). |
| `_run_atmosphere()` | func |  |
| `_run_hero()` | func | Hero animation (GDD 13) and the two short beats around a run (GDD 2.5): every clip has its sheet; the clip follows |
| `_dummy(cs: CombatSim, dist: float, hp: float, y := 0.0)` | func | A plain test enemy (status fields included) at a distance from the hero and a lane offset. |
| `_run_card_fx()` | func | Card mechanics (GDD 9.5): conditional damage, Chilling Field, Permafrost, Tremor Echo, Wildfire, Magma Tempest, |
| `_run_scenarios()` | func | GDD 15.6-B #7: fixed armies at F30/F60/F100 - Army.expected equals sim.compute_power (1e-9); |
| `_run_power()` | func | Act 2 power vectors (GDD 4.5, 7.3): Fusion forms, Star Resonance, Fusion Overdrive, Passive Mastery, advantage once, |
| `_run_fusion()` | func | GDD 4.5 / 5.4 (Round 56 E): Fusion Table (one purchase per recipe, parts stay Evolved, price, Collection), Fusion Power |
| `_run_rebirth()` | func | GDD 7.1-7.4: gate and Rebirth resets, RC tree rules, Remembered Path, Mutate Abundance, Keep Merge, Eternal Power, |
| `_kill_boss(F: int)` | func | Kills the boss of floor F at once (dev jump, enemies cleared, reward order of a real kill). |
| `_run_endless()` | func | GDD 8 + test 6 (15.6-B): R10 gate -> F200 -> Crown; Endless RC thresholds paid once; Ascension charges, band and |
| `_run_achievements()` | func | GDD 14.6 / 21.6: every achievement condition is valid; each unlocks once when its condition holds; Steam is off |
| `_run_perf()` | func | GDD 14.1 / 19 (F200+ stress): one combat step with 100+ enemies, a full Endless army and every card hook stays well |
| `_disk(d: Dictionary)` | func | A save document after a trip through JSON text (as on disk). |
| `_run_save()` | func | GDD 14.3: profile round trip at full precision, atomic write with .bak fallback, migration, templates, hints. |
| `_run_telemetry()` | func | Balance log (test telemetry): the test scene writes no log; a forced session writes one CSV with a header and a row per |
| `_run_test_clicker()` | func | TEST-ONLY click simulator (user request 12 Dec 2026): off by default at 4 clicks a second, F10, [ / ] and F11, its label, clicks at the chosen |
| `_boss_of(F: int)` | func | Name of the boss of the region of floor F (regions.json). |
| `_csv(file: String)` | func | Rows of a CSV file written by the balance log (no quoted commas in test data). |
| `_filled_slots()` | func | Number of profile slots with a save file in the test folder. |
| `_run_r47()` | func | Round 47 functional checklist (MC Round 50: the user tests in game last; VSCC covers the list headless). Every check |
| `_run_resume()` | func | GDD 15.6-B test 9: leave with an offer open -> same offer and rights after loading; leave mid-floor -> the floor |
| `_fight_floors(r: RunState, count: int)` | func | Plays `count` whole floors (one enemy stream each) at full HP with the floor transition reload before each; |
| `_run_settings()` | func | GDD 12.3 Settings: key rebinding (duplicate key moves, Esc refused, reset), scientific numbers, settings merge, |
| `_check(ok: bool, name: String)` | func | Counts one named assertion. |
| `_err(msg: String)` | func | Records and prints one failure. |
| `_run_r54()` | func | Round 54 (MC Round 53 bug list): the Upgrade rows never push their buy buttons off screen and never clip a name, |
| `_run_r56()` | func | Round 56 A, hit sync: every step in which the hero loses HP shows it in the same step (tint, a red number and a |
| `_r56_evolve()` | func | Round 56 E (decision 28 Dec 2026): Evolve and a Fusion recipe are one purchase each, no stars; the Evolved row is a |
| `_r57()` | func | Round 57 (MC's F1-F100 replay of v0.97): Upgrade rows stay readable, a Fusion Power row at Lv 0 shows no cap, the |
| `_r56_tree()` | func | Round 56 D (Node Tree): Evolve hangs on Unlock, an Unlock costs 1 MutateCoin + a NodeCoin fee by its place in the |
| `_boss_dps_probe()` | func | Developer probe (Round 56 B3, `--only=boss_dps`): damage a Region Boss deals in the first 45 / 60 s of its fight, as |

### game/tests/run_tests.tscn

_kök: RunTests (Node) · 1 node · script: res://tests/run_tests.gd_

### game/ui/ui_icon.gd

_class_name UiIcon · extends Control — Small vector icon drawn in code (placeholder until icon art exists); kind picks the glyph._

| Sembol | Tür | Açıklama |
|---|---|---|
| `PIXEL_ART_MAX` | const | Art up to this size is pixel art: it is drawn at a whole multiple of its size; bigger pictures are fitted. |
| `make(k: String, col: Color, s: float = 20.0)` | static func | Creates an icon of a kind, colour and size. |
| `_draw()` | func | Draws the glyph inside the control rect. |
| `_poly(pts: Array, col: Color)` | func | Filled polygon in the icon colour. |
| `_line(pts: Array, w: float)` | func | Open polyline in the icon colour. |
| `_draw_art()` | func | Draws the icon art centred in the control: pixel icons at a whole multiple (sharp), bigger sprites fitted smoothly. |

### game/ui/theme/ui_theme.gd

_class_name UiTheme · extends RefCounted — Builds the single UI theme in code from the UI reference kit (TECHNICAL 4.11): colours, Fredoka/Nunito, rounded boxes._

| Sembol | Tür | Açıklama |
|---|---|---|
| `BG` | const |  |
| `BG_DEEP` | const |  |
| `PANEL_TOP` | const |  |
| `PANEL_BOTTOM` | const |  |
| `CARD` | const |  |
| `TILE` | const |  |
| `TILE_DARK` | const |  |
| `TILE_ACTIVE` | const |  |
| `INSET` | const |  |
| `GOLD` | const |  |
| `BUTTON_GOLD` | const |  |
| `BUTTON_GOLD_LIGHT` | const |  |
| `BUTTON_SHADOW` | const |  |
| `TEXT` | const |  |
| `TEXT_DIM` | const |  |
| `TEXT_ON_GOLD` | const |  |
| `PROGRESS` | const |  |
| `BLITZ` | const |  |
| `READY` | const |  |
| `HP` | const |  |
| `MONCOIN` | const |  |
| `NODECOIN` | const |  |
| `MUTATECOIN` | const |  |
| `REBIRTHCOIN` | const |  |
| `RETREAT` | const |  |
| `TEAL` | const |  |
| `TEAL_BORDER` | const |  |
| `FONTS` | const | Font roles: title (Fredoka 700), button (Fredoka 600), body (Nunito 700), body_heavy (Nunito 800). |
| `get_theme()` | static func | Returns the shared theme (built once). |
| `font(role: String)` | static func | Returns a weighted variation of a bundled variable font by role. |
| `backdrop(center: Vector2 = Vector2(0.5, 0.25)` | static func | Full-screen backdrop: soft radial glow over the deep background (menus, summary, cutscene, Node Tree). |
| `title_label(text: String, fs: int, col: Color = TEXT, shadow: Color = Color(0, 0, 0, 0.35)` | static func | Big Fredoka title with the gold drop shadow of the reference logo. |
| `box(col: Color, radius: int = 14, border: Color = Color(0, 0, 0, 0)` | static func | Rounded flat box helper. |
| `card(radius: int = 18, col: Color = CARD)` | static func | Floating card: rounded panel with a soft border and drop shadow (HUD cards, dialogs). |
| `label(text: String, fs: int, col: Color = TEXT, role: String = "body")` | static func | Creates a label with a font role, size and colour. |
| `pill(text: String, col: Color, fs: int = 14, solid: bool = false)` | static func | Small rounded pill (badge) with tinted background, border and text. |
| `make_gold(b: Button, radius: int = 14)` | static func | Gold primary button style set on one button. |
| `make_icon_button(b: Button, col: Color, border: Color)` | static func | Tinted square icon button (HUD: continuous wave, retreat, pause). |
| `_build()` | static func | Builds the theme: dark rounded tiles, light text, Fredoka buttons, Nunito body. |
| `menu_button(side: float)` | static func | The square gear button that opens the game menu (Settings, Main Menu); the tooltip names the key. |
| `click_to_close(card: Control, close: Callable)` | static func | Makes a toast card close on a left click: the card takes the click (it never reaches the world), every child lets |

## 5. Belge bölümleri

### CLAUDE.md

- GDD özeti (oyun kuralları buradan izlenir)
- Belge sistemi
- Bir şey yapmadan ÖNCE
- Bir şey yaptıktan SONRA
- Komutlar (ayrıntı: TECHNICAL §2.2, §9)
- Kesin kurallar
- Düzenleme kuralları
- Git
- Ortam

### docs/TECHNICAL.md

- 0. Hızlı bakış
- 1. Depo düzeni
- 2. Tek veri kaynağı ve üretim hattı
  - 2.1. Kim neyi üretir
  - 2.2. Komutlar
  - 2.3. Değişiklik türüne göre etki
- 3. tools/ modülleri
- 4. Godot mimarisi
  - 4.1. Proje yerleşimi (`game/` = `res://`)
  - 4.2. Autoload'lar ve statik sınıflar
  - 4.3. Savaş döngüsü (sabit 60 Hz)
  - 4.4. Run durum makinesi (`RunManager`)
  - 4.5. EventBus sinyalleri
  - 4.6. Sayılar
  - 4.7. Kayıt (GDD §14.3)
  - 4.8. Yerelleştirme (yalnızca İngilizce)
  - 4.9. Kodlama sırası (GDD §15.7)
  - 4.10. Görseller: sprite varsa sprite, yoksa yer tutucu (GDD §13, §18)
  - 4.11. UI/UX referans tasarımları
  - 4.12. Görsel üretim hattı: konsept → PixelLab → oyun (GDD §13, §18)
  - 4.13. Mouse vuruşu, şeritler ve kamera (GDD §2.3, §3.7, §13.1, §18)
  - 4.14. Ana karakter animasyonu, run bitiş yazısı ve Revive esi (GDD §2.5, §13, §18)
  - 4.15. Majimon, LunaMon ve canavar animasyonları (GDD §13, §18.2)
  - 4.16. Vuruş ve skill efektleri (GDD §13.2, §18)
  - 4.17. DPS metre (GDD §12.2, §18)
  - 4.18. Oyuncunun elleri: Boss'un yüklü saldırısı, sandık, otomasyon molası (GDD §3.10, §5.4, §18)
  - 4.19. Tüccar, Skill Mastery ve yeni Node kuralları (GDD §5.4.1, §6.6, §18)
  - 4.20. Kılavuzlar, Achievements ekranı, fiyat kuralları (GDD §3.7, §4.2, §6.5, §12, §18; 10 Aralık 2026 (2))
  - 4.21. Sürü paketleri, sayı birleştirme, Element Kalkanı ve Denge v5 (GDD §2.3, §3.1, §6.6, §18; 10 Aralık 2026 (3))
  - 4.22. Ses ve müzik (`Audio`; GDD §13.3, §18; 10 Aralık 2026 (3))
  - 4.23. Denge günlüğü (`Telemetry`; test telemetrisi, 12 Aralık 2026)
  - 4.24. Test tıklayıcısı (`TestClicker`; YALNIZCA TEST, 12 Aralık 2026)
  - 4.25. Test raporu kuralları (GDD §2.4, §2.6, §3.5, §4, §5.4.1, §6; karar 12 Aralık 2026 (3))
  - 4.26. Tester köprüsü (`TestBridge`; YALNIZCA TEST, 17 Aralık 2026)
- 5. Formül referansı (Godot `Formulas` ↔ simülatör ↔ test vektörleri)
- 6. Veri sözleşmeleri (`godot_data` → `res://`)
- 7. Eylem dizini
  - 7.1. Veri ve denge (değişiklik her zaman `content.py`'de)
  - 7.2. Oyun metni (yalnızca İngilizce)
  - 7.3. Oyun mantığı (referans uygulama → Godot karşılığı)
  - 7.4. Üretim hattı ve belgeler
- 8. Kodlama kuralları
- 9. Test ve doğrulama
  - 9.1. Python tarafı (şimdi çalışıyor)
  - 9.2. Godot tarafı (proje kurulunca)
- 10. Belge bakımı (zorunlu iş akışı)
- 11. Açık işler

### GDD & Balance/Majimon_GDD_v2.0.md

- 0. Bu Belge Nasıl Okunur
  - 0.1. Tek veri kaynağı kuralı
  - 0.2. Oyun Dili, Kimlikler ve Terimler
  - 0.3. Formül gösterimi
  - 0.4. v1.0 → v2.0 özeti
- 1. Yönetici Özeti ve Oyun Vizyonu
  - 1.1. Tek Cümlelik Özet
  - 1.2. Oyun Kimlik Kartı
  - 1.3. Hedef Kitle ve Oyuncu Fantezisi
  - 1.4. Tasarım Sütunları
  - 1.5. Kapsam Dışı Kurallar (Non-Goals)
- 2. Temel Oynanış Döngüsü ve Oyun Modları
  - 2.1. Üç Katmanlı Döngü
  - 2.2. Realm ve "Revive" Felsefesi
  - 2.3. Kat, Harita ve Boss Akışı
  - 2.4. Momentum Climb: Revive, Rekor Boss, Boss Pass ve başlangıç katı
  - 2.5. Ölüm, Özet Ekranı ve Retreat
  - 2.6. Stamina: Run Saati
  - 2.7. Oyun Modları
- 3. Savaş Mekaniği ve Stat Mimarisi
  - 3.1. Kamera, Konumlandırma ve Hedefleme
  - 3.2. Düşman Rolleri
  - 3.3. Düşman Eğrileri
  - 3.4. Boss, Öfke ve Kontrol Kuralları
  - 3.5. Ana Karakter (Hayatta Kalma)
  - 3.6. Stat Birleştirme Kuralı (StatSystem)
  - 3.7. Hasar Hattı
  - 3.8. Durum Etkileri
  - 3.9. Tam Sayı Kuralı
  - 3.10. Oyuncunun Elleri: Yüklü Saldırı ve Sandık
- 4. Majimon Sistemi: Sınıflar, Evolve ve Elemental Fusion
  - 4.1. Temel Sınıflar ve Taban Statlar
  - 4.2. Sınıf Başına Tek MajiMon (karar 17 Aralık 2026, Round 47 A)
  - 4.3. Evolve (Tier 2; karar 17 Aralık 2026, Round 47 B; tek alım: karar 28 Aralık 2026, Round 56 E)
  - 4.4. Pasifler
  - 4.5. Elemental Fusion (Tier 3, Act 2)
  - 4.6. Fusion Kataloğu (28)
- 5. Ekonomi, Para Birimleri ve Sayısal Denge Modeli
  - 5.1. Dört Para Birimi
  - 5.2. Realm Upgrade Menüsü (MonCoin, run içi)
  - 5.3. Birim Eşdeğeri, Evolve ve Fusion Fiyatları
  - 5.4. Harcama Önceliği ve Otomasyon
  - 5.4.1. MonCoin'e Anlamlı Harcama: Tüccar ve Skill Mastery
  - 5.5. Matematiksel Omurga (neden bu sayılar)
- 6. Normal Node Ağacı (128 Node)
  - 6.1. Mimari, Satın Alma ve Respec
  - 6.2. Prolog ve Root
  - 6.3. Fiyat Üretimi (tek formül)
  - 6.4. MutateCoin Bütçesi
  - 6.5. Dal Tabloları
  - 6.6. Derin Ağaç: Bağlar, Ödünleşimli Yollar ve Rebirth Dalı
- 7. Rebirth (Prestige) ve Act 2
  - 7.1. Rebirth Basamakları, Haklar ve Çarpanlar
  - 7.2. Sıfırlanan ve Korunan
  - 7.3. Rebirth Ağacı (16 RC Node + Crown + Eternal Power)
  - 7.4. Crown of Eternity ve Eternal Power
- 8. Endless Mode (F201–F999)
  - 8.1. Kurallar
  - 8.2. Eternal Ascension (kendi kendini dengeleyen ilerleme)
  - 8.3. Başlangıç Katı ve Sayı Hassasiyeti
- 9. Roguelite Kart Sistemi (42 Kart)
  - 9.1. Ne Zaman Kart Gelir
  - 9.2. Nadirlik
  - 9.3. Teklif Algoritması (Godot: `CardOffer.gd`)
  - 9.4. Kart Etkisinin Hesaba Girişi
  - 9.5. Kart Havuzu
- 10. Dünya, 20 Bölge ve Bestiary
  - 10.1. Element Avantaj Döngüsü
  - 10.2. Bölge ve Boss Verisi (oyun verisi: `regions.json`)
  - 10.3. Harita Yapısı
  - 10.4. Act 1 Yaratık Kataloğu (50 Monster)
  - 10.5. Act 2 Yaratık Kataloğu (50 Monster)
- 11. Hikaye, Anlatım ve Karakterler
  - 11.1. Dünya ve Ana Çatışma
  - 11.2. Ana Karakter ve Yoldaş: LunaMon
  - 11.3. İki Perdelik Hikaye Akışı ve Sürprizler
  - 11.4. v2.0 Anlatım Eklemeleri
- 12. UI / UX, Kontroller ve FTUE
  - 12.1. Ekran Akış Haritası
  - 12.2. Realm HUD ve Panel Yerleşimi
  - 12.2.1. Arayüz Stili (karar, 7 Aralık 2026)
  - 12.3. Kontroller, Kısayollar ve QoL
  - 12.4. İlk Kullanıcı Deneyimi (FTUE)
  - 12.5. Demo ve Test Kayıtları
- 13. Görsel Sanat Yönü ve Ses Tasarımı
  - 13.1. 2D Pixel Art Standartları
  - 13.2. Animasyon ve VFX
  - 13.3. Ses Tasarımı ve Müzik (kullanıcı isteği 10 Aralık 2026 (3))
- 14. Teknik Mimari, Kayıt ve Steam
  - 14.1. Motor ve Proje Yapısı
  - 14.2. Autoload'lar (Global Tekiller) ve Statik Sınıflar
  - 14.3. Kayıt Sistemi
  - 14.4. Sayı Hassasiyeti ve Biçim
  - 14.5. Performans
  - 14.6. Steam ve Yerelleştirme
- 15. Godot Uygulama Rehberi
  - 15.1. Veri Dosyaları (`res://data/`)
  - 15.2. Çekirdek Formüller (`Formulas.gd`)
  - 15.3. StatSystem
  - 15.4. Savaş Döngüsü (sabit 60 Hz)
  - 15.5. Run Akışı (`RunManager` durum makinesi)
  - 15.6. Prototip Ölçümleri ve Kabul Testleri
  - 15.7. Önerilen Kodlama Sırası
- 16. Simülasyon Doğrulaması
  - 16.1. Yöntem
  - 16.2. Kabul Ölçütleri
  - 16.3. Boss Başına Run Sayısı
  - 16.4. Rebirth Döngüleri
  - 16.5. Endless İlerlemesi (tohum 1)
  - 16.6. Zaman Düğmeleri (akışı değiştirmeden süre ayarı)
  - 16.7. Bilinen Yaklaşımlar
  - 16.8. Oyuncu Tipi Testi (Denge v3.1)
- 17. v1.0 İncelemesinin Karşılanması
- 18. Karar Kaydı
  - 18.1. Kullanıcı Kararları (7 Aralık 2026)
  - 18.2. Tasarım Varsayılanları (bu belgeyle karara bağlandı)
  - 18.3. Denge v3'ün Araştırma Dayanağı (8 Aralık 2026)
- 19. Üretim Yol Haritası ve Sürüm Geçmişi
  - 19.1. Üretim Aşamaları
  - 19.2. Çıkış Sonrası Genişletme
  - 19.3. Belge Sürüm Geçmişi
- 20. Kaynaklar
- 21. Ek: Oyun İçi İngilizce Metin Kataloğu
  - 21.1. Arayüz Metinleri (`ui.*`, 390 anahtar)
  - 21.2. Hikâye Altyazıları (`story.*`, 18 anahtar)
  - 21.3. Node Açıklamaları (`node.<id>.desc`)
  - 21.4. Rebirth Node Açıklamaları (`rb.<id>.desc`)
  - 21.5. Kart Açıklamaları (`card.<id>.desc`)
  - 21.6. Steam Başarımları (31)
  - 21.7. Diğer Oyun Metinleri

### tools/gdd_src (GDD v2 kaynakları → bölüm)

| Kaynak | İlk başlık |
|---|---|
| `tools/gdd_src/00_belge.md` | MAJIMON — Game Design Document v2.0 (Final) |
| `tools/gdd_src/01_vizyon.md` | 1. Yönetici Özeti ve Oyun Vizyonu |
| `tools/gdd_src/02_dongu.md` | 2. Temel Oynanış Döngüsü ve Oyun Modları |
| `tools/gdd_src/03_savas.md` | 3. Savaş Mekaniği ve Stat Mimarisi |
| `tools/gdd_src/04_majimon.md` | 4. Majimon Sistemi: Sınıflar, Evolve ve Elemental Fusion |
| `tools/gdd_src/05_ekonomi.md` | 5. Ekonomi, Para Birimleri ve Sayısal Denge Modeli |
| `tools/gdd_src/06_node.md` | 6. Normal Node Ağacı ({{X:node_count}} Node) |
| `tools/gdd_src/07_rebirth.md` | 7. Rebirth (Prestige) ve Act 2 |
| `tools/gdd_src/08_endless.md` | 8. Endless Mode (F201–F999) |
| `tools/gdd_src/09_kartlar.md` | 9. Roguelite Kart Sistemi (42 Kart) |
| `tools/gdd_src/10_dunya.md` | 10. Dünya, 20 Bölge ve Bestiary |
| `tools/gdd_src/11_hikaye.md` | 11. Hikaye, Anlatım ve Karakterler |
| `tools/gdd_src/12_ui.md` | 12. UI / UX, Kontroller ve FTUE |
| `tools/gdd_src/13_sanat.md` | 13. Görsel Sanat Yönü ve Ses Tasarımı |
| `tools/gdd_src/14_teknik.md` | 14. Teknik Mimari, Kayıt ve Steam |
| `tools/gdd_src/15_godot.md` | 15. Godot Uygulama Rehberi |
| `tools/gdd_src/16_sim.md` | 16. Simülasyon Doğrulaması |
| `tools/gdd_src/17_inceleme.md` | 17. v1.0 İncelemesinin Karşılanması |
| `tools/gdd_src/18_kararlar.md` | 18. Karar Kaydı |
| `tools/gdd_src/19_yol.md` | 19. Üretim Yol Haritası ve Sürüm Geçmişi |
| `tools/gdd_src/20_kaynak.md` | 20. Kaynaklar |
| `tools/gdd_src/21_metinler.md` | 21. Ek: Oyun İçi İngilizce Metin Kataloğu |

## 6. godot_data (üretilir: `tools/export_json.py`)

| Dosya | Yapı |
|---|---|
| `godot_data/README.md` | açıklama |
| `godot_data/achievements.json` | liste, 64 kayıt |
| `godot_data/boss_abilities.json` | nesne, 10 anahtar: heavy_strike, multi_strike, projectile_volley, armor_stance, regen, breath_cone, … |
| `godot_data/cards.json` | nesne, 7 anahtar: rarities, rarity_weights, luck1_delta, luck2_delta, mythic_awakening_mult, rarity_colors, … |
| `godot_data/classes.json` | liste, 9 kayıt |
| `godot_data/dev_profiles.json` | nesne, 5 anahtar: f50, f100, r1, act2, crown |
| `godot_data/enemy_roles.json` | nesne, 3 anahtar: roles, wave_pattern, role_unlock_floor |
| `godot_data/fusions.json` | liste, 28 kayıt |
| `godot_data/nodes.json` | liste, 128 kayıt |
| `godot_data/params.json` | nesne, 288 anahtar: version, language, floor_slots, density_slots, floor_groups, group_every_s, … |
| `godot_data/passives.json` | nesne, 8 anahtar: fire, water, earth, air, light, void, … |
| `godot_data/rebirth_nodes.json` | liste, 18 kayıt |
| `godot_data/regions.json` | liste, 20 kayıt |
| `godot_data/stats.json` | nesne, 81 anahtar: mouse_dmg_pct, mouse_dmg_add, majimon_dmg_pct, element_dmg_pct, class_dmg_pct, class_speed_pct, … |
| `godot_data/test_vectors.json` | nesne, 6 anahtar: version, tolerance_rel, note, vectors, combat, power |
| `godot_data/upgrade_lines.json` | nesne, 5 anahtar: mouse_attack, hero_vitality, class_power, passive, skill_mastery |
| `godot_data/wares.json` | liste, 6 kayıt |
| `godot_data/i18n/strings.csv` | CSV (`keys,en`) |

