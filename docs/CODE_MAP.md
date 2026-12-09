# Majimon — Kod ve Belge Haritası

> **OTOMATİK ÜRETİLİR — elle düzenleme.** Üretici: `python3 tools/build_map.py` (Claude Code hook'u her Edit/Write sonrası otomatik çalıştırır). Satır aralıkları dosyaların şu anki hâlidir.
> Bir sembolü okumak için yalnızca o aralığı oku: `Read(dosya, offset=başlangıç, limit=son-başlangıç+1)`.
> Arama: bu dosyada `grep` ile ad/açıklama ara (ör. `grep -n "Node fiyat" docs/CODE_MAP.md`).

İçindekiler: 1. Eylem dizini · 2. Dosyalar · 3. tools/ sembolleri · 4. game/ (Godot) · 5. Belge bölümleri · 6. godot_data

## 1. Eylem dizini (docs/TECHNICAL.md §7'den çözülür)

| Eylem | Kod → satır aralığı |
|---|---|
| Global denge parametresi | `tools/content.py::PARAMS` 20–256 |
| Düşman rolleri ve dalga deseni | `tools/content.py::ENEMY_ROLES` 261–268 · `tools/content.py::WAVE_PATTERN` 271–271 · `tools/content.py::ROLE_UNLOCK_FLOOR` 273–273 |
| Sınıf statları (9 sınıf + Evolved) | `tools/content.py::CLASSES` 281–354 |
| Pasifler | `tools/content.py::PASSIVES` 365–374 |
| Realm Upgrade satırları | `tools/content.py::UPGRADE_LINES` 377–382 |
| Node ekle/değiştir (92 Node) | `tools/content.py::NODES` 401–612 · `tools/content.py::N` 393–397 |
| Node fiyat üretimi | `tools/content.py::NODE_TF` 630–647 · `tools/content.py::node_cost_from_tf` 664–665 · `tools/content.py::apply_level_costs` 677–708 · `tools/content.py::round_price` 616–624 |
| Node seviye hedef katlarını yeniden dağıt | `tools/calibrate.py::calibrate` 119–191 |
| Node ağacı ekran konumu | `tools/content.py::node_grid_pos` 715–732 |
| Rebirth ağacı | `tools/content.py::REBIRTH_NODES` 738–790 |
| Kart ekle/değiştir | `tools/content.py::CARDS` 809–858 · `tools/content.py::C` 804–806 |
| Kart nadirlik ağırlıkları | `tools/content.py::RARITY_BASE_WEIGHTS` 797–797 · `tools/content.py::CARD_LUCK_1_DELTA` 798–798 · `tools/content.py::CARD_LUCK_2_DELTA` 799–799 · `tools/content.py::MYTHIC_AWAKENING_MYTHIC_WEIGHT_MULT` 800–800 |
| Fusion tarifleri | `tools/content.py::FUSIONS` 864–893 |
| Bölge, canavar, Boss kiti | `tools/content.py::REGIONS` 899–960 · `tools/content.py::BOSS_ABILITIES` 963–974 |
| Yeni stat tanımı | `tools/content.py::STAT_DEFS` 1007–1094 |
| Pacing kabul hedefleri | `tools/content.py::TARGETS` 979–995 |
| Arayüz metni ekle/değiştir | `tools/content.py::UI_STRINGS` 1157–1472 |
| Hikâye metni | `tools/content.py::STORY_STRINGS` 1475–1494 |
| Metin anahtarlarının tam listesi | `tools/content.py::game_strings` 1550–1605 |
| Başarım ekle | `tools/content.py::ACHIEVEMENTS` 1498–1530 |
| İzinli ASCII dışı semboller | `tools/content.py::EN_ALLOWED_NON_ASCII` 1105–1105 |
| Tasarım terimi → İngilizce terim | `tools/content.py::GLOSSARY` 1533–1547 |
| Dil doğrulaması (export) | `tools/export_json.py::§1)` 43–159 |
| Dil denetimi (crosscheck) | `tools/crosscheck.py::§5)` 244–323 · `tools/crosscheck.py::bad_chars` 251–252 |
| Düşman HP/hasar eğrisi | `tools/sim.py::hp_base` 36–38 · `tools/sim.py::dmg_base` 40–46 · `tools/sim.py::enemy_floor` 28–34 |
| Mouse tıklaması, büyü, tek hedef / alan | `tools/sim.py::compute_power` 469–606 · `game/scenes/realm/world_view.gd::_unhandled_input` 249–256 · `game/autoload/run_manager.gd::click` 269–275 · `game/autoload/run_manager.gd::_mouse_tick` 278–300 · `game/autoload/run_manager.gd::_cast` 313–326 · `game/autoload/run_manager.gd::_bolt_tick` 329–343 · `game/autoload/run_manager.gd::_land` 346–375 · `game/autoload/run_manager.gd::mouse_single` 308–310 · `game/scripts/combat/combat_sim.gd::pick` 161–174 · `game/scripts/combat/combat_sim.gd::hit_radius` 148–150 · `game/scripts/combat/combat_sim.gd::in_radius` 267–273 |
| Şeritler, Sürü dağılımı, kalabalık sırası | `game/scripts/combat/combat_sim.gd::add_wave` 69–99 · `game/scripts/combat/combat_sim.gd::lane_count` 427–429 · `game/scripts/combat/combat_sim.gd::lane_y` 432–436 · `game/scripts/combat/combat_sim.gd::pos_of` 140–145 · `game/scripts/combat/combat_sim.gd::lane_extent` 177–182 |
| Kamera (uzaklaşan görüş) | `game/scenes/realm/world_view.gd::_update_camera` 219–246 · `game/scenes/realm/world_view.gd::zoom_for` 204–208 · `game/scenes/realm/world_view.gd::view_rect` 211–216 · `game/scripts/combat/combat_sim.gd::pos_of` 140–145 |
| Büyü, imleç geri bildirimi (çizim) | `game/scenes/realm/world_view.gd::_draw_spells` 423–453 · `game/scenes/realm/world_view.gd::_draw_cursor` 402–420 · `game/scenes/realm/world_view.gd::_on_strike` 713–719 |
| Majimon / LunaMon / canavar animasyon üretimi (PixelLab Character) | `tools/art_import.py::char_plan` 695–712 · `tools/art_import.py::enemy_plan` 715–732 · `tools/art_import.py::char_ref` 735–748 · `tools/art_import.py::chars_create` 751–788 · `tools/art_import.py::chars_animate` 791–837 · `tools/art_import.py::characters` 420–458 |
| Tıklayınca kapanan bildirimler | `game/ui/theme/ui_theme.gd::click_to_close` 225–239 · `game/scenes/ui/achievement_toast.gd::_dismiss` 84–88 · `game/scenes/ui/hud.gd::_build_notice` 215–238 |
| Vuruş ve skill efektleri (üretim, sinyal, çizim) | `tools/art_import.py::vfx_fetch` 1022–1037 · `tools/art_import.py::vfx` 1040–1073 · `game/scripts/combat/army.gd::_attack` 324–381 · `game/scenes/realm/world_view.gd::_on_hit_fx` 670–691 · `game/scenes/realm/world_view.gd::_tick_fx` 694–701 · `game/scenes/realm/world_view.gd::_draw_fx` 704–710 · `game/scripts/systems/visuals.gd::fx_spec` 115–127 · `game/scripts/systems/visuals.gd::fx_scale` 130–132 · `game/scripts/systems/visuals.gd::draw_fx` 146–158 |
| Node karosu durumları (alınabilir / coin yetmiyor / fullenmiş / kilitli / seçili) | `game/scenes/ui/node_tree_screen.gd::look` 278–290 · `game/scenes/ui/node_tree_screen.gd::_refresh` 298–392 · `game/scenes/ui/node_tree_screen.gd::_make_tile` 191–256 · `game/scenes/ui/node_tree_screen.gd::_draw_level_bar` 259–275 · `game/scenes/ui/node_tree_screen.gd::_legend` 574–584 |
| Atmosfer partikülü, yer gölgesi | `game/scripts/systems/atmosphere.gd::set_region` 76–104 · `game/scripts/systems/atmosphere.gd::tick` 107–118 · `game/scripts/systems/atmosphere.gd::draw` 121–142 · `game/scripts/systems/visuals.gd::draw_shadow` 274–285 · `game/scenes/realm/world_view.gd::_draw_shadows` 372–399 · `tools/art_import.py::fx` 1000–1015 |
| Majimon / LunaMon / canavar animasyonu (sayfa, klip seçimi, çizim, ölüm) | `tools/art_import.py::unit_anims` 909–952 · `game/scripts/systems/unit_anim.gd::tick` 32–43 · `game/scripts/systems/unit_anim.gd::play` 46–57 · `game/scripts/systems/unit_anim.gd::enemy_pose` 76–110 · `game/scripts/systems/visuals.gd::unit_sheet` 335–358 · `game/scripts/systems/visuals.gd::draw_unit` 387–407 · `game/scripts/systems/visuals.gd::drop_unit_sheets` 361–372 · `game/scenes/realm/world_view.gd::_tick_units` 156–187 · `game/scenes/realm/world_view.gd::_on_enemy_fell` 190–201 · `game/scenes/realm/world_view.gd::_on_shot` 648–667 |
| Ana karakter animasyonu (klip seçimi, çizim) | `game/scripts/systems/hero_anim.gd::tick` 25–38 · `game/scripts/systems/hero_anim.gd::end_clip` 81–90 · `game/scripts/systems/visuals.gd::draw_hero` 315–326 · `game/scripts/systems/visuals.gd::hero_frame` 304–312 · `game/scenes/realm/world_view.gd::pace_target` 259–272 · `game/scenes/realm/world_view.gd::_on_hero_hp` 275–280 · `tools/art_import.py::hero_anims` 867–897 |
| Run bitiş yazısı ve esi | `tools/content.py::PARAMS` 20–256 · `game/scenes/ui/run_end_banner.gd::_draw` 78–109 · `game/scenes/ui/run_end_banner.gd::skip` 64–67 · `game/scenes/realm/realm.gd::show_run_end` 72–82 · `game/scenes/main.gd::_on_run_ended` 422–429 · `game/scenes/main.gd::_after_run_end` 432–449 |
| Revive esi | `tools/content.py::PARAMS` 20–256 · `game/autoload/run_manager.gd::begin_intro` 76–80 · `game/scenes/main.gd::revive` 264–281 |
| Oyun imleci | `game/scenes/main.gd::_apply_cursor` 226–239 · `game/scripts/systems/visuals.gd::CURSOR_TIP` 22–23 |
| Node'da çift tıklama | `game/scenes/ui/node_tree_screen.gd::_on_tile_input` 645–652 · `game/autoload/profile.gd::buy_node` 355–372 |
| Hero canı, öfke (Godot) | `tools/sim.py::fight` 645–753 · `tools/sim.py::compute_power` 469–606 · `game/autoload/run_manager.gd::_hero_tick` 532–546 · `game/autoload/run_manager.gd::_hero_tick` 532–546 · `game/autoload/run_manager.gd::rage_mult` 549–558 · `game/autoload/run_manager.gd::regen_per_s` 526–529 · `game/autoload/run_manager.gd::damage_reduction` 561–563 |
| Boss HP ve coin çarpanı | `tools/sim.py::boss_hp` 161–164 · `tools/sim.py::boss_coin_mult` 166–168 |
| MonCoin/NodeCoin düşümü | `tools/sim.py::moncoin_base` 48–50 · `tools/sim.py::nodecoin_base` 52–55 · `tools/sim.py::floor_coin_units` 202–214 |
| Auto-Pick Cards Node'u ve Realm Auto şeridi | `tools/content.py::NODES` 401–612 · `tools/sim.py::pick_card_auto` 952–958 · `tools/sim.py::grant_card_pick` 961–974 · `tools/sim.py::do_run` 1021–1239 · `game/autoload/run_manager.gd::auto_pick_cards` 873–881 · `game/scripts/systems/card_offer.gd::auto_pick` 122–128 · `game/scenes/ui/right_panel.gd::_build_auto_strip` 563–594 |
| Kart hakkı (her 10 kat), Select Card, seçim, Double Card, Reroll | `tools/content.py::PARAMS` 20–256 · `tools/sim.py::do_run` 1021–1239 · `tools/sim.py::grant_card_pick` 961–974 · `game/autoload/run_manager.gd::card_offer` 821–832 · `game/autoload/run_manager.gd::pick_card` 835–860 · `game/autoload/run_manager.gd::reroll_cards` 863–870 · `game/scenes/ui/card_picker.gd::_show` 112–147 · `game/scenes/ui/hud.gd::_build_select_card` 241–299 · `game/scenes/realm/realm.gd::open_cards` 55–69 |
| Kart mekanikleri (gerçek etki; sim simvalue) | `tools/content.py::CARDS` 809–858 · `tools/sim.py::build_stats` 422–456 · `game/scripts/combat/combat_sim.gd::cond_mult` 253–264 · `game/scripts/combat/combat_sim.gd::spread_burn` 358–375 · `game/scripts/combat/army.gd::card_fx` 140–156 · `game/autoload/run_manager.gd::_card_mods` 450–466 · `game/autoload/run_manager.gd::_chain_strike` 392–410 · `game/autoload/run_manager.gd::_card_tick` 413–424 |
| Region Boss kiti (yetenekler, hasar bütçesi, Phase 2, mermiler) | `tools/content.py::BOSS_ABILITIES` 963–974 · `tools/sim.py::fight` 645–753 · `game/scripts/combat/boss_ai.gd::tick` 58–82 · `game/scripts/combat/boss_ai.gd::_use` 101–130 · `game/scripts/combat/boss_ai.gd::budget` 90–98 · `game/scripts/combat/boss_ai.gd::mouse_hit` 181–193 · `game/autoload/run_manager.gd::_boss_kit_tick` 253–266 |
| Momentum Climb (Rekor Boss, Blitz, Cruise, Boss Pass) | `tools/sim.py::Profile.record_boss` 276–278 · `tools/sim.py::blitz_last_floor` 225–227 · `tools/sim.py::blitz_overrun` 620–623 · `tools/sim.py::army_total_dps` 615–617 · `tools/sim.py::trail_waves` 230–233 · `tools/sim.py::trail_coin_scale` 236–240 · `tools/sim.py::do_run` 1021–1239 |
| Stamina (run saati, bölge tüketimi, dolum, Endurance Node'ları) | `tools/sim.py::stamina_drain` 81–86 · `tools/sim.py::max_stamina` 88–90 · `tools/sim.py::do_run` 1021–1239 · `tools/calibrate.py::stamina_need` 48–51 · `game/autoload/run_manager.gd::_stamina_tick` 176–185 · `game/autoload/run_manager.gd::_refill_stamina` 188–191 · `game/scenes/ui/hud.gd::_update_stamina` 431–448 |
| Tam Sayı Kuralı (vuruş, düşüm, havuz, fiyat) | `tools/sim.py::roll_int` 67–74 · `tools/sim.py::round_coin` 57–61 · `tools/sim.py::round_stat` 63–65 · `game/scripts/combat/combat_sim.gd::whole` 229–234 · `game/scripts/combat/combat_sim.gd::_dot_damage` 237–244 · `game/autoload/run_manager.gd::_heal` 427–437 |
| Node fiyat dayanakları ve hedef katlar (kalibrasyon) | `tools/calibrate.py::fit_anchors` 218–239 · `tools/calibrate.py::run_income` 89–101 |
| LunaMon (savaş dışı yoldaş, yer tutucu) | `game/scripts/systems/visuals.gd::draw_lunamon` 440–452 |
| Upgrade eğrisi, fiyatı ve tavanı | `tools/sim.py::upg_dmg_mult` 170–172 · `tools/sim.py::upg_hp_mult` 174–176 · `tools/sim.py::upg_passive_mult` 178–180 · `tools/sim.py::upgrade_cost` 182–186 · `tools/sim.py::upgrade_cap` 761–764 · `game/scripts/systems/spending.gd::level_cap` 9–11 · `game/scripts/systems/spending.gd::over_cap` 55–57 · `game/scripts/systems/spending.gd::amount` 48–52 |
| Birim fiyatı (sınırsız ordu, k² freni, Recruiter indirimi), Evolve şartı | `tools/sim.py::unit_cost` 188–190 · `tools/sim.py::evolve_req` 766–768 · `tools/sim.py::spend` 771–835 · `game/scripts/systems/spending.gd::unit_price` 79–81 · `game/scripts/systems/spending.gd::can_recruit` 84–86 |
| Stat birleştirme ve pasifler | `tools/sim.py::Stats` 356–387 · `tools/sim.py::is_pct` 351–353 · `tools/sim.py::build_stats` 422–456 · `game/autoload/stat_system.gd::rebuild` 8–26 · `game/autoload/stat_system.gd::_add_passives` 29–45 |
| Ordu gücü ve kritik | `tools/sim.py::compute_power` 469–606 · `tools/sim.py::crit_factor` 463–466 · `game/scripts/combat/army.gd::form_list` 32–69 · `game/scripts/combat/army.gd::expected` 179–234 |
| Ordu saldırısı, hedefleme, element etkileri | `tools/sim.py::fight` 645–753 · `game/scripts/combat/army.gd::tick` 237–283 · `game/scripts/combat/army.gd::_attack` 324–381 · `game/scripts/combat/army.gd::volley_shares` 398–409 · `game/scripts/combat/army.gd::_on_hit` 412–416 · `game/scripts/combat/combat_sim.gd::control` 276–293 · `game/scripts/combat/combat_sim.gd::status_tick` 296–340 |
| Dalga üretimi | `tools/sim.py::make_wave` 626–642 |
| Savaş adımı (dalga/Boss, öfke, ölüm) | `tools/sim.py::fight` 645–753 |
| Otomatik harcama (Auto-Upgrade) | `tools/sim.py::spend` 771–835 · `game/scripts/systems/spending.gd::auto_spend` 146–160 · `game/scripts/systems/spending.gd::buy_unit` 89–101 · `game/scripts/systems/spending.gd::evolve` 119–137 |
| Fusion yapma, ücret, otomatik sıra | `tools/sim.py::fuse_all` 838–870 · `tools/sim.py::fusion_fee` 115–117 · `game/scripts/systems/fusion_table.gd::fuse` 45–72 · `game/scripts/systems/fusion_table.gd::auto_choice` 75–100 · `game/scripts/systems/fusion_table.gd::auto_fuse` 112–122 · `game/scripts/systems/formulas.gd::fusion_fee` 282–284 |
| Fusion gücü ve element vuruşları | `tools/sim.py::compute_power` 469–606 · `game/scripts/combat/army.gd::_fusion_form` 72–111 · `game/scripts/combat/army.gd::_element_hit` 419–466 · `game/scripts/combat/army.gd::_element_skill` 476–496 |
| Fusion Reserve kumbarası, Excluded Classes | `game/autoload/run_manager.gd::_pay` 503–523 · `game/scripts/systems/spending.gd::spendable` 140–143 · `game/scripts/systems/spending.gd::_buy_loop` 163–200 · `game/autoload/profile.gd::toggle_exclude` 414–421 |
| Fusion sekmesi (masa, koleksiyon, favoriler) | `game/scenes/ui/fusion_page.gd::refresh` 660–670 · `game/autoload/profile.gd::discover_fusion` 391–397 · `game/autoload/profile.gd::toggle_favorite` 400–406 |
| Rebirth (sıfırlama, Remembered Path, RC) ve RC ağacı | `tools/sim.py::do_rebirth` 1420–1443 · `tools/sim.py::remembered_path_floor` 128–130 · `tools/sim.py::boss_mutatecoin` 989–992 · `game/autoload/profile.gd::do_rebirth` 453–481 · `game/autoload/profile.gd::rebirth_ready` 436–438 · `game/autoload/profile.gd::can_buy_rb` 492–504 · `game/autoload/profile.gd::buy_rb` 507–525 · `game/autoload/profile.gd::take_relic` 528–535 · `game/scenes/ui/rebirth_screen.gd::_layout` 254–282 |
| Endless: Ascension yükü, Endless RC eşikleri, F999, esneyen tavanlar | `tools/sim.py::endless_rc_gain` 132–137 · `tools/sim.py::asc_charge` 139–142 · `tools/sim.py::endless_cap_bonus` 144–146 · `tools/sim.py::do_run` 1021–1239 · `tools/sim.py::finish_run` 1242–1276 · `game/autoload/run_manager.gd::_on_boss_killed` 729–772 · `game/autoload/run_manager.gd::_boss_pass` 714–726 · `game/autoload/run_manager.gd::_end` 791–813 · `game/autoload/run_manager.gd::damage_reduction` 561–563 · `game/autoload/run_manager.gd::regen_per_s` 526–529 · `game/scripts/systems/spending.gd::level_cap` 9–11 · `game/scripts/systems/formulas.gd::enemy_floor` 11–17 |
| Ascension ekranı, Endless düğmesi, Eternal paleti | `game/scenes/ui/ascension_screen.gd::_build_progress` 129–185 · `game/scenes/ui/ascension_screen.gd::_build_thresholds` 188–206 · `game/scenes/main.gd::show_ascension` 463–465 · `game/scripts/systems/visuals.gd::region_color` 424–429 |
| Geç oyun test profilleri (R1, R5/F150, Crown/F201) | `game/scripts/systems/dev_saves.gd::apply` 10–38 · `game/scripts/systems/dev_saves.gd::climb_nodecoin` 41–50 |
| Başarımlar: koşullar, açılma, bildirim, Steam | `tools/content.py::ACHIEVEMENTS` 1498–1530 · `game/scripts/systems/achievement_system.gd::met` 26–36 · `game/scripts/systems/achievement_system.gd::counter` 39–78 · `game/scripts/systems/achievement_system.gd::unlock_new` 98–110 · `game/autoload/steam_bridge.gd::queue_check` 38–43 · `game/autoload/steam_bridge.gd::sync_all` 62–70 · `game/scenes/ui/achievement_toast.gd::_next` 62–81 |
| Geliştirici menüsü (F12) | `game/scenes/ui/dev_menu.gd::_ready` 12–38 · `game/scenes/ui/dev_menu.gd::_load` 51–58 · `game/scenes/main.gd::toggle_dev_menu` 410–419 |
| Kapı / Crown ekran akışı, ara sahneler | `game/scenes/main.gd::_on_run_ended` 422–429 · `game/scenes/main.gd::_play_cutscene` 452–460 · `game/scenes/main.gd::show_rebirth` 468–470 · `game/autoload/run_manager.gd::_on_boss_killed` 729–772 |
| Auto-Node Architect (şablonu doldurma) | `game/autoload/profile.gd::fill_template` 538–561 · `game/autoload/run_manager.gd::_end` 791–813 |
| Kart teklifi | `tools/sim.py::rarity_weights` 877–886 · `tools/sim.py::card_eligible` 889–908 · `tools/sim.py::make_offer` 911–933 · `game/scripts/systems/card_offer.gd::rarity_weights` 12–23 · `game/scripts/systems/card_offer.gd::eligible` 31–52 · `game/scripts/systems/card_offer.gd::generate` 60–94 |
| Run akışı ve run sonu | `tools/sim.py::do_run` 1021–1239 · `tools/sim.py::finish_run` 1242–1276 |
| Rebirth basamağı, biriken haklar, son kat | `tools/sim.py::Profile.gate_floor` 291–294 · `tools/sim.py::Profile.max_floor` 284–289 · `tools/sim.py::rebirth_rights` 119–126 · `tools/sim.py::grant_rebirth_steps` 1413–1417 · `tools/sim.py::do_rebirth` 1420–1443 · `game/scripts/systems/formulas.gd::gate_floor` 321–325 · `game/scripts/systems/formulas.gd::max_floor` 328–334 · `game/scripts/systems/formulas.gd::rebirth_rights` 337–346 · `game/autoload/profile.gd::rebirth_rights` 431–433 · `game/autoload/profile.gd::grant_rebirth_steps` 441–450 · `game/autoload/profile.gd::do_rebirth` 453–481 |
| Node satın alınabilirlik (seviye, mühür, üst Node) | `tools/sim.py::node_available` 1292–1300 |
| Sınıf/Evolve/pasif kilidi | `tools/sim.py::class_unlocked` 403–407 · `tools/sim.py::evolve_unlocked` 410–414 · `tools/sim.py::passive_active` 417–419 · `game/autoload/profile.gd::class_unlocked` 272–274 · `game/autoload/profile.gd::evolve_unlocked` 277–279 · `game/autoload/profile.gd::passive_active` 282–284 |
| Sağ panel (Upgrade satırları, MajiMon sekmesi) | `game/scenes/ui/right_panel.gd::_sync_upgrade_rows` 247–274 · `game/scenes/ui/right_panel.gd::_make_card` 421–482 |
| Kayıt (atomik yazma, .bak, göç, profil yuvaları) | `game/autoload/save_manager.gd::write_slot` 56–72 · `game/autoload/save_manager.gd::read_slot` 75–87 · `game/autoload/save_manager.gd::migrate` 90–96 · `game/autoload/save_manager.gd::load_slot` 99–111 · `game/autoload/save_manager.gd::request_save` 27–32 · `game/autoload/profile.gd::to_dict` 132–152 · `game/autoload/profile.gd::from_dict` 155–236 |
| Kat başından devam, NC koruması, kart hakkı tekrarı | `game/autoload/run_manager.gd::resume` 100–120 · `game/autoload/run_manager.gd::save_dict` 123–131 · `game/autoload/run_manager.gd::_begin_floor` 593–620 · `game/autoload/run_manager.gd::_pay` 503–523 · `game/scripts/systems/run_state.gd::pack` 106–112 · `game/scripts/systems/run_state.gd::unpack` 115–146 |
| Node şablonları (5 yuva, respec + en ucuzdan yeniden alım) | `game/autoload/profile.gd::save_template` 239–242 · `game/autoload/profile.gd::apply_template` 245–251 · `game/scenes/ui/node_tree_screen.gd::_build_templates` 492–538 |
| FTUE ipuçları (ui.hint., profil başına bir kez) | `game/autoload/profile.gd::hint_once` 118–124 · `game/scenes/ui/hint_bubble.gd::show_once` 34–41 · `game/scenes/ui/hud.gd::_ftue` 451–480 |
| Ayarlar ekranı, tuş atama, ayarların uygulanması | `game/scenes/ui/settings_screen.gd::_build` 34–62 · `game/scenes/ui/settings_screen.gd::_input` 278–289 · `game/scripts/systems/game_settings.gd::apply_all` 17–22 · `game/scripts/systems/game_settings.gd::rebind` 88–100 · `game/scripts/systems/game_settings.gd::pressed` 110–112 · `game/scenes/main.gd::open_settings` 335–348 |
| Oyun menüsü (Esc), dişli düğmesi, Ana Menü'den Node Tree | `game/scenes/main.gd::esc_action` 394–407 · `game/scenes/main.gd::open_menu` 292–313 · `game/scenes/main.gd::close_menu` 316–321 · `game/scenes/main.gd::_set_screen` 488–521 · `game/ui/theme/ui_theme.gd::gear_button` 210–222 · `game/scenes/ui/pause_menu.gd::_ready` 17–67 · `game/scenes/ui/node_tree_screen.gd::_build_top_bar` 121–168 · `game/scenes/ui/main_menu.gd::_ready` 20–59 |
| Sağ panel sekme çubuğu, bekleyen alım noktası, alım parlaması | `game/scenes/ui/right_panel.gd::_build_tabs` 84–129 · `game/scenes/ui/right_panel.gd::_style_tabs` 156–183 · `game/scenes/ui/right_panel.gd::tab_waiting` 186–218 · `game/scenes/ui/right_panel.gd::_flash` 616–619 |
| HUD Retreat (iki tıklama) | `game/scenes/ui/hud.gd::_on_retreat_pressed` 171–179 |
| Pause katmanı ve menüye dönüş | `game/scenes/ui/pause_menu.gd::_ready` 17–67 · `game/scenes/realm/realm.gd::_process` 85–100 · `game/scenes/main.gd::quit_to_menu` 359–365 · `game/autoload/run_manager.gd::suspend` 134–139 |
| Ana Menü: Continue, profil seçici, kahraman adı | `game/scenes/ui/main_menu.gd::_build_slots` 129–178 · `game/scenes/main.gd::revive` 264–281 · `game/scenes/main.gd::_select_profile` 284–289 |
| Tam oyun simülasyonu | `tools/sim.py::simulate` 1450–1464 · `tools/sim.py::summarize` 1467–1479 |
| Simülasyon raporu | `tools/sim_report.py::one` 21–29 · `tools/sim_report.py::endless_probe` 32–56 · `tools/sim_report.py::climb_stats` 82–99 · `tools/sim_report.py::playtest_rows` 63–79 |
| Oyuncu tipi testi (Node alım alışkanlıkları, alımsız süre) | `tools/playtest.py::play` 22–64 · `tools/sim.py::pick_node` 1326–1355 · `tools/sim.py::buy_nodes` 1378–1410 · `tools/sim.py::buy_mc_nodes` 1358–1375 · `game/tests/run_tests.gd::_run_playtest` 710–837 |
| GDD'ye tablo yer tutucusu ekle | `tools/build_gdd.py::TABLES` 640–651 · `tools/build_gdd.py::fill` 657–675 |
| GDD bölümlerini birleştir | `tools/build_gdd.py::build_md` 678–686 |
| GDD sayı biçimi (oyunla aynı) | `tools/build_gdd.py::num` 32–55 |
| Markdown → Word blokları | `tools/build_gdd.py::md_to_blocks` 723–779 · `tools/md2docx.js::makeTable` 56–80 |
| Excel sayfaları | `tools/build_excel.py::SHEETS_DOC` 165–182 · `tools/build_excel.py::sheet` 62–67 |
| Excel formül önbelleği | `tools/build_excel.py::inject_cached_values` 1013–1077 |
| Excel oyun metinleri sayfası | `tools/build_excel.py::§15)` 966–1080 |
| JSON dosyası ekle | `tools/export_json.py::§2)` 160–231 · `tools/export_json.py::dump` 167–172 |
| Test vektörü ekle | `tools/export_json.py::§3)` 232–473 · `tools/export_json.py::tv` 238–241 |
| Çapraz kontrol ekle | `tools/crosscheck.py::ok` 33–34 |
| Yeni görsel ekle (sprite, kart) | `tools/art_import.py::plan` 73–120 · `tools/art_import.py::upload` 354–371 · `tools/art_import.py::unzoom` 182–199 · `tools/art_import.py::fetch` 394–414 · `tools/art_import.py::process` 1120–1175 · `tools/art_import.py::sheet` 1178–1203 |
| Dış çizgi düzeltmesi (açık noktaları temizle; oyun + PixelLab hesabı) | `tools/art_outline.py::fix` 95–102 · `tools/art_outline.py::pick` 84–92 · `tools/art_outline.py::check` 105–110 · `tools/art_import.py::outlined` 858–864 · `tools/art_import.py::outline_color` 847–855 · `tools/art_import.py::outline_push` 553–641 · `tools/art_import.py::outline_check` 644–680 |
| Ana karakterin gözleri (yeşil, boşluk doldurma) | `tools/art_hero.py::fix_eyes` 112–188 · `tools/art_hero.py::face_box` 98–109 · `tools/art_import.py::outlined` 858–864 |
| Düz ölüm: ölüm klibinden vuruş karelerini at | `tools/art_import.py::death_start` 958–963 · `tools/art_import.py::death_trim` 966–997 · `tools/art_import.py::unit_anims` 909–952 |
| Sprite yönünü ya da kesimini düzelt | `tools/art_import.py::process` 1120–1175 · `tools/art_import.py::cutout` 1076–1117 |
| Bölge harita katmanları | `tools/art_maps.py::build` 153–190 · `tools/art_maps.py::seamless_x` 97–109 · `tools/art_maps.py::detect_bands` 136–150 · `game/scenes/realm/world_view.gd::_draw_back` 585–602 · `game/scenes/realm/world_view.gd::_draw_front` 605–615 · `game/scenes/realm/world_view.gd::_draw_strip` 576–582 |
| Kart görseli ve yazı kutuları | `tools/art_cards.py::finish` 81–104 · `game/scenes/ui/card_picker.gd::_picture_card` 150–239 · `game/scenes/ui/card_picker.gd::_pic_box` 242–246 |
| Ana karakter animasyon karelerini indir | `tools/art_import.py::characters` 420–458 |
| PixelLab kütüphanesine kaydet | `tools/art_import.py::library` 246–351 · `tools/art_import.py::display_name` 211–231 · `tools/art_import.py::mcp_call` 167–179 |
| Sprite boyutu, dünya çözünürlüğü | `game/scripts/systems/visuals.gd::SPRITE_H` 51–54 · `game/scripts/systems/visuals.gd::RENDER_SCALE` 48–50 · `game/scripts/systems/visuals.gd::draw_sprite` 255–262 · `game/scripts/systems/visuals.gd::draw_art` 236–243 |
| Kod haritası (tarayıcılar, referans çözümü) | `tools/build_map.py::scan_python` 109–161 · `tools/build_map.py::scan_gd` 217–248 · `tools/build_map.py::resolve_refs` 308–347 |

## 2. Dosyalar

| Dosya | Satır | Görev |
|---|---|---|
| `tools/analyze.py` | 89 | Simulasyon raporu: pacing hedeflerini kontrol eder. Kullanim: python analyze.py [seed ...] |
| `tools/art_cards.py` | 104 | Kart gorsellerinin son islemi (GDD 13.1): yazi kutularini bulur, cerceveye gomulu nadirlik yazisini siler. |
| `tools/art_hero.py` | 194 | Ana karakterin goz duzeltmesi (GDD §13, karar 9 Aralik 2026): gozun ici bos (saydam) kalan kareleri doldurur ve gozleri |
| `tools/art_import.py` | 1257 | Gorsel hatti: referans gorseller (Majimon Character & Maps/) -> PixelLab -> game/art/. |
| `tools/art_maps.py` | 230 | Bolge konsept gorselini (gercek piksele indirilmis hali) oyunun uc harita katmanina boler (GDD 13.1). |
| `tools/art_outline.py` | 128 | Dis cizgi duzeltmesi (GDD §13, karar 9 Aralik 2026): PixelLab ciktilarinin cevresinde kalan acik renkli noktalari temiz… |
| `tools/build_excel.py` | 1080 | build_excel.py — content.py + sim_results.json → "GDD & Balance/Majimon_Balance_v2.0.xlsx" |
| `tools/build_gdd.py` | 791 | GDD v2.0 ureticisi. |
| `tools/build_map.py` | 525 | build_map.py — Proje haritasi ureticisi: docs/CODE_MAP.md (yalnizca Python standart kutuphanesi). |
| `tools/calibrate.py` | 248 | Node seviyelerinin hedef katlarini (tf) GUC KATKISINA gore otomatik dagitir. |
| `tools/content.py` | 1605 | MAJIMON — TEK VERI KAYNAGI (Single Source of Truth) |
| `tools/crosscheck.py` | 340 | crosscheck.py — GDD (md/docx) ↔ Balance Excel ↔ godot_data JSON çapraz denetimi + "oyun yalnızca İngilizce" kuralı. |
| `tools/export_json.py` | 542 | export_json.py — content.py → godot_data/*.json (+ test_vectors.json, achievements.json, i18n/strings.csv) |
| `tools/md2docx.js` | 219 | tools/md2docx.js — gdd_blocks.json → "GDD & Balance/Majimon_GDD_v2.0.docx" |
| `tools/playtest.py` | 112 | Oyuncu tipi testi ("tester" raporu): ayni oyunu farkli Node alim aliskanliklariyla oynatir ve nerede tikandigini olcer. |
| `tools/sim.py` | 1491 | MAJIMON denge simulatoru (referans uygulama). |
| `tools/sim_report.py` | 130 | Dondurulmus dengenin simulasyon raporu -> tools/sim_results.json |
| `game/autoload/event_bus.gd` | 72 | extends Node — Global signal hub: game logic emits, UI listens. Holds no state. |
| `game/autoload/game_data.gd` | 126 | extends Node — Read-only game data loaded once from res://data/*.json (generated by tools/export_json.py). |
| `game/autoload/profile.gd` | 569 | extends Node — Persistent player state (GDD 14.3); the single source of truth outside a run. SaveManager writes it. |
| `game/autoload/rng.gd` | 25 | extends Node — The only sources of randomness: combat, card offers and Twin Evolution. |
| `game/autoload/run_manager.gd` | 914 | extends Node — Run state machine and fixed-step combat loop (GDD 2.3, 15.4, 15.5). |
| `game/autoload/save_manager.gd` | 143 | extends Node — Save files (GDD 14.3): one JSON per profile slot, atomic write (.tmp -> .bak -> .json), .bak fallback, version migratio… |
| `game/autoload/stat_system.gd` | 85 | extends Node — Stat aggregation (GDD 3.6 / 15.3): pct stats add within a source and multiply across sources. |
| `game/autoload/steam_bridge.gd` | 70 | extends Node — Steamworks wrapper (GDD 14.6): uses GodotSteam when its "Steam" singleton exists and Steam starts; otherwise it is |
| `game/scenes/main.gd` | 538 | extends Control — Root scene: switches between Main Menu, Realm, Summary, cutscenes, Node Tree and Rebirth. Esc opens the game menu |
| `game/scenes/main.tscn` | 10 | kök: Main (Control) · 1 node · script: res://scenes/main.gd |
| `game/scenes/realm/realm.gd` | 116 | extends Control — Realm screen: the world fills the field (left 900 px) under a floating HUD; right purchase panel (380 px). |
| `game/scenes/realm/world_view.gd` | 728 | extends Node2D — Draws the world (fills the Realm field): region layers, sprites (or placeholder shapes) and effects; forwards mouse |
| `game/scenes/ui/achievement_toast.gd` | 88 | extends CanvasLayer — Achievement toast (GDD 14.6): a card slides in at the top of any screen when an achievement unlocks; several |
| `game/scenes/ui/ascension_screen.gd` | 247 | extends Control — Eternal Ascension screen (GDD 8, 12.1; UI reference Ascension): Endless level, record, enemy shift, Endless RC |
| `game/scenes/ui/card_picker.gd` | 384 | extends Control — Card Pick layer (UI reference 07, GDD 9.1 / 12.1): opened from Select Card over the Realm; the game waits while open. |
| `game/scenes/ui/cutscene.gd` | 179 | extends Control — Panel cutscene (Prologue "Realm Collapse", GDD 6.2/11, UI reference): cards revealed one by one; click/Space next, Skip. |
| `game/scenes/ui/dev_menu.gd` | 77 | extends CanvasLayer — Developer menu (GDD 12.5, 14.6): F12 in debug builds only. Loads the late-game test profiles, adds currencies and |
| `game/scenes/ui/fusion_page.gd` | 670 | extends Control — Fusion tab of the right panel (GDD 4.5, 5.4, 12.2; UI reference RealmFusion): Fusion Table with Inventory and the |
| `game/scenes/ui/hint_bubble.gd` | 59 | class_name HintBubble · extends PanelContainer — One-time FTUE hint (GDD 12.4): a gold bubble with a short line that fades after a few seconds. |
| `game/scenes/ui/hud.gd` | 554 | extends Control — Realm HUD floating over the field (UI reference): floor and wave cards, icon buttons, coin pills, notices, HP card. |
| `game/scenes/ui/main_menu.gd` | 228 | extends Control — Main menu (UI reference): Majimon logo, Revive (no Start/Play, GDD 2.2) or Continue for a saved run (GDD 14.3), |
| `game/scenes/ui/node_tree_screen.gd` | 698 | extends Control — Node Tree screen (GDD 6.1, UI reference): pan/zoom tree from nodes.json grid, detail panel with Buy, free Respec, Reviv… |
| `game/scenes/ui/pause_menu.gd` | 117 | extends Control — The game menu (Esc; GDD 12.1). In a run it is the Pause overlay: Resume, Settings, Retreat, Main Menu. On the screens |
| `game/scenes/ui/rebirth_screen.gd` | 428 | extends Control — Rebirth screen (GDD 7, 12.1; UI reference Rebirth): left card offers the Rebirth after the gate boss (Rebirth / |
| `game/scenes/ui/right_panel.gd` | 734 | extends Panel — Right purchase panel (GDD 12.2): the tab bar, Upgrade rows (Mouse, Vitality, Majimon Power, Passives), |
| `game/scenes/ui/run_end_banner.gd` | 109 | extends Control — Run end banner (GDD 2.5): a short beat between the end of a run and what follows (Summary or a cutscene). A dark |
| `game/scenes/ui/settings_screen.gd` | 289 | extends Control — Settings screen (GDD 12.3, UI reference "Settings"): Display, Audio and Controls columns; every change is saved at |
| `game/scenes/ui/summary.gd` | 153 | extends Control — Run Summary (GDD 2.5, UI reference): stat tiles, coins earned, hint chips; Upgrade (Node Tree) or Revive. |
| `game/scripts/combat/army.gd` | 496 | class_name Army · extends RefCounted — Majimon army in combat: one shooter per form (base / Evolved) with discrete attacks, skills and status effects (GDD 3.1… |
| `game/scripts/combat/boss_ai.gd` | 230 | class_name BossAI · extends RefCounted — Region Boss kit (GDD 3.4, 10.2): ability timers with the damage budget, Milestone Phase 2, projectiles, summons, regen. |
| `game/scripts/combat/combat_sim.gd` | 436 | class_name CombatSim · extends RefCounted — Logic-only battlefield: enemy records, spawning, movement, hits, status effects and enemy attacks (no nodes, no drawing… |
| `game/scripts/systems/achievement_system.gd` | 118 | class_name AchievementSystem · extends RefCounted — Achievement conditions (GDD 14.6, 21.6): each achievements.json condition is read from the profile and the live run. |
| `game/scripts/systems/atmosphere.gd` | 142 | class_name Atmosphere · extends RefCounted — Atmosphere particles of a region (display only, GDD 13.1): small sprites from res://art/fx that drift across the |
| `game/scripts/systems/card_offer.gd` | 128 | class_name CardOffer · extends RefCounted — Card offers (GDD 9.2-9.3): rarity weights with Card Luck, eligibility on the field, weighted offer without |
| `game/scripts/systems/dev_saves.gd` | 79 | class_name DevSaves · extends RefCounted — Late-game test profiles (GDD 12.5): R1 start, R5 at F150 and Crown at F201, built from the data so they follow |
| `game/scripts/systems/formulas.gd` | 346 | class_name Formulas · extends RefCounted — Core balance formulas; a 1:1 port of tools/sim.py checked by tests/test_vectors.json. |
| `game/scripts/systems/fusion_table.gd` | 122 | class_name FusionTable · extends RefCounted — Elemental Fusion (GDD 4.5, 5.4): recipes, fee, fusing stars and the auto-fusion order (same as sim.fuse_all). |
| `game/scripts/systems/game_settings.gd` | 134 | class_name GameSettings · extends RefCounted — Applies Profile.settings (GDD 12.3): window mode, audio buses, rebindable keys (InputMap actions), number format; |
| `game/scripts/systems/hero_anim.gd` | 96 | class_name HeroAnim · extends RefCounted — Picks the hero's animation clip (display only, GDD 13): a looping base clip chosen by the walking pace, short |
| `game/scripts/systems/number_format.gd` | 71 | class_name NumberFormat · extends RefCounted — Player-facing number formatting (GDD 12.3 / 14.4): 999, 1.23K ... 1.00Dc, then 1.25e36. |
| `game/scripts/systems/run_state.gd` | 167 | class_name RunState · extends RefCounted — State of one run (lost on death except what Profile already holds). |
| `game/scripts/systems/spending.gd` | 200 | class_name Spending · extends RefCounted — Realm purchases and the single auto-spend algorithm (GDD 5.4): Upgrades, Majimon units and Evolve. |
| `game/scripts/systems/unit_anim.gd` | 110 | class_name UnitAnim · extends RefCounted — Animation clips of army forms, LunaMon and monsters (display only, GDD 13.2). An army form keeps a small state: a |
| `game/scripts/systems/visuals.gd` | 546 | class_name Visuals · extends RefCounted — World visuals (GDD 13): the sprite from res://art if the file exists, else a coloured placeholder shape; sizes do not a… |
| `game/tests/run_tests.gd` | 2705 | extends Node — Headless test scene: Formulas vectors, NumberFormat, run loop, army and combat scenarios. Exit code 0 = all passed. |
| `game/tests/run_tests.tscn` | 6 | kök: RunTests (Node) · 1 node · script: res://tests/run_tests.gd |
| `game/ui/ui_icon.gd` | 151 | class_name UiIcon · extends Control — Small vector icon drawn in code (placeholder until icon art exists); kind picks the glyph. |
| `game/ui/theme/ui_theme.gd` | 239 | class_name UiTheme · extends RefCounted — Builds the single UI theme in code from the UI reference kit (TECHNICAL 4.11): colours, Fredoka/Nunito, rounded boxes. |

## 3. tools/ sembolleri

### tools/analyze.py (89 satır)

_Simulasyon raporu: pacing hedeflerini kontrol eder. Kullanim: python analyze.py [seed ...]_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 9–26 | `region_report(prof)` | def | Her (rebirth, boss katı) icin: bolgeye ilk giristen boss kesimine kadar kac run (o bolgede biten run sayisi). |
| 29–75 | `summary(prof, print_runs)` | def |  |

### tools/art_cards.py (104 satır)

_Kart gorsellerinin son islemi (GDD 13.1): yazi kutularini bulur, cerceveye gomulu nadirlik yazisini siler._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 20–33 | `_flood(near, seen, sy, sx)` | def | near maskesinde (sy, sx)'ten baslayan 4-komsu bagli alan. |
| 36–73 | `_component(rgb, alpha, part)` | def | Arama bolgesindeki koyu renklerden birinin, kutu olcusune uyan ve ortalanmis en buyuk bagli alani: (maske, renk). |
| 76–78 | `_bbox(mask)` | def |  |
| 81–104 | `finish(im)` | def | Kesilmis kart gorselini temizler ve buyutur; (gorsel, yerlesim) dondurur. Yerlesim oranlari [x, y, w, h]. |

### tools/art_hero.py (194 satır)

_Ana karakterin goz duzeltmesi (GDD §13, karar 9 Aralik 2026): gozun ici bos (saydam) kalan kareleri doldurur ve gozleri_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 37–42 | `ROTATION_EYES` | sabit | Elle verilen goz kutulari (x0, y0, x1, y1; uclar dahil), 192x240 yon tuvalinde |
| 45–54 | `_hsv(a)` | def | (hue derece, saturation, value) dizileri. |
| 57–77 | `_components(mask, diag)` | def | Bagli bolgeler: [(piksel listesi), ...]. |
| 80–88 | `_near(mask, r)` | def | Maskenin r piksel cevresi (capraz dahil). |
| 91–95 | `_green(v)` | def |  |
| 98–109 | `face_box(a)` | def | Yuz kutusu (x0, y0, x1, y1) ya da None: ten rengindeki en buyuk bagli bolge. |
| 112–188 | `fix_eyes(im, boxes)` | def | Gozleri duzeltir. (yeni gorsel, {filled, green}) dondurur. boxes verilirse (ROTATION_EYES) iris o kutularda |

### tools/art_import.py (1257 satır)

_Gorsel hatti: referans gorseller (Majimon Character & Maps/) -> PixelLab -> game/art/._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 58–60 | `slug(name)` | def | 'Timber Wolf' -> 'timber_wolf' (dosya adi). |
| 63–65 | `load()` | def | Manifest sozlugu (anahtar -> girdi). |
| 68–70 | `save(m)` | def | Manifesti yazar. |
| 73–120 | `plan()` | def | Referans dosyalarini oyun verisindeki kimliklerle esler; var olan girdilerin is bilgisini korur. |
| 127–164 | `_mcp_post(body, timeout)` | def | PixelLab MCP sunucusuna tek JSON-RPC istegi (anahtar ~/.claude.json'daki bu projenin ayarindan okunur). |
| 167–179 | `mcp_call(tool, args, timeout)` | def | Bir PixelLab aracini cagirir; donen metni verir. |
| 182–199 | `unzoom(group)` | def | Gruptaki yuklenmis ama isi baslatilmamis girdiler icin unzoom_image baslatir (0.1 hak / gorsel). |
| 202–205 | `FOLDERS` | sabit |  |
| 211–231 | `display_name(k, e)` | def | PixelLab kutuphanesinde gorunen ad (referans dosya adindan). |
| 234–243 | `_lib_upload(path, state)` | def | Bir dosyayi (PNG ya da GIF) PixelLab'e yukler; upload:<id> dondurur (yukleme adresi 10 dakikada bir yenilenir). |
| 246–351 | `library(group)` | def | Islenmis gorselleri PixelLab hesabina kaydeder: sprite -> Objects (animate_object ile sonradan canlandirilir), |
| 354–371 | `upload(group, url)` | def | Gruptaki henuz yuklenmemis referanslari yukler. |
| 374–380 | `pending(group)` | def | Is baslatilmamis girdileri yazar. |
| 383–391 | `set_jobs(pairs)` | def | ANAHTAR=JOB ciftlerini kaydeder. |
| 394–414 | `fetch()` | def | Is kimligi olup ham dosyasi olmayanlari indirir. |
| 420–458 | `characters(key)` | def | PixelLab Character'larinin (art_library.json "characters") yon ve animasyon karelerini |
| 466–486 | `_char_zip(cid, tmp)` | def | Bir Character'in ZIP'ini indirir ve acar: (rotations {yon: Image}, anims {klasor adi: {yon: [Image, ...]}}). |
| 489–495 | `_same(a, b)` | def | Iki gorselin gorunen pikselleri ayni mi (saydam piksellerin altindaki renk sayilmaz). |
| 498–550 | `_gif(frames)` | def | Kareleri kayipsiz bir GIF'e cevirir (save_to_asset bir animasyonu boyle alir): her kare kendi renk tablosuyla, |
| 553–641 | `outline_push(keys)` | def | Dis cizgi duzeltmesini (art_outline.py) PixelLab hesabina kaydeder; uretim hakki harcamaz, hicbir sey silmez: |
| 644–680 | `outline_check(keys, table)` | def | Kontrol: hesaptaki Character'lari yeniden indirir; her yon ve her animasyon icin kenardaki farkli renk sayisini |
| 695–712 | `char_plan()` | def | Canlandirilacak formlar: anahtar -> {name, sprite (game/art yolu), subject, body, anims: {ad: hareket}}. |
| 715–732 | `enemy_plan(spec)` | def | Canlandirilacak dusmanlar (CHAR_ENEMY_ACTS): "enemy_<kimlik>" -> char_plan ile ayni bicim + facing, folder. |
| 735–748 | `char_ref(k, p)` | def | Formun sprite'ini CHAR_CANVAS tuvale oturtur (gerekirse CHAR_FIT'e kucultur) ve tools/art_raw/<k>_character/ |
| 751–788 | `chars_create(keys)` | def | Oyundaki sprite'tan PixelLab Character kurar (uretim yok: butun yonler bizden, 0,25 hak). Sprite CHAR_CANVAS |
| 791–837 | `chars_animate(keys, only, redo)` | def | Formlarin animasyonlarini siraya koyar (pixminimax, 8 kare, yalnizca bakis yonu: animasyon basina 1 hak). |
| 847–855 | `outline_color(key, images)` | def | Bir anahtarin dis cizgi rengi (art_outline.pick): Character'i varsa 8 yon gorselinden, yoksa verilen gorsellerden |
| 858–864 | `outlined(key, im)` | def | Dis cizgi duzeltmesi uygulanmis gorsel (renk secilemediyse gorselin kendisi). Ana karakterde once goz duzeltmesi |
| 867–897 | `hero_anims()` | def | Ana karakterin animasyon karelerini oyun sayfalarina cevirir: tools/art_raw/hero_character/anim/<ad>/NN.png -> |
| 904–906 | `_frame_diff(a, b)` | def | Iki karenin ortalama piksel farki (0 = ayni). |
| 909–952 | `unit_anims(keys)` | def | Majimon, LunaMon ve canavar Character karelerini oyun sayfalarina cevirir (hak harcamaz): |
| 958–963 | `death_start(key, count)` | def | Olum klibinin oyuna giren ilk karesi. Uretilmis klipte (DEATH_FULL kare) ilk kareler duran poz ve vurus izidir: |
| 966–997 | `death_trim(keys)` | def | PixelLab'teki olum animasyonlarindan vurus izi tasiyan kareleri atar (karar 9 Aralik 2026: duz olum; uretim hakki |
| 1000–1015 | `fx()` | def | Atmosfer partikulleri (GDD 13.1): tools/art_raw/fx/*.png (PixelLab'te uretilen 32 px nesneler, klasor |
| 1022–1037 | `vfx_fetch()` | def | Vurus ve skill efektleri (GDD 13.1): PixelLab VFX aracinda kurulup "My effects"e kaydedilen efektlerin |
| 1040–1073 | `vfx()` | def | Efekt sayfalari -> game/art/vfx/<anahtar>.png (kareler tek sirada) ve index.json (kare sayisi, hucre |
| 1076–1117 | `cutout(im, keep_pockets, tol, pocket_min)` | def | Kenardan baslayan beyaz zemini seffaf yapar; kapali beyaz cepleri (>= pocket_min piksel) de temizler. |
| 1120–1175 | `process(group)` | def | Ham ciktilari oyun dosyalarina cevirir (sprite: kesme + dis cizgi duzeltmesi + kirpma + ayna; kart: yalniz dis zemin). |
| 1178–1203 | `sheet(group, raw, out_dir)` | def | Grup icin etiketli inceleme tablosu (koyu damali zemin; ham ya da islenmis). |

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

### tools/art_outline.py (128 satır)

_Dis cizgi duzeltmesi (GDD §13, karar 9 Aralik 2026): PixelLab ciktilarinin cevresinde kalan acik renkli noktalari temiz…_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 30–31 | `_visible(a)` | def |  |
| 34–37 | `_open_side(vis)` | def | Her piksel icin: dort komsusundan en az biri saydam mi (tuvalin disi saydam sayilir). |
| 40–43 | `edge(a)` | def | Kenar pikseli maskesi. |
| 46–49 | `dark(a)` | def | Koyu piksel maskesi (parlaklik < LUM_DARK). |
| 52–56 | `clear_soft(a)` | def | Adim a: yari saydam pikselleri siler. Silinen piksel sayisini dondurur. |
| 59–62 | `_count4(mask)` | def | Her piksel icin: dort komsusundan kaci maskede. |
| 65–72 | `strip_stuck(a)` | def | Adim b (tek tur): koyu cizginin disina yapismis acik kenar piksellerini siler. Silinen piksel sayisini dondurur. |
| 75–81 | `edge_colors(a, only_dark)` | def | Kenar piksellerinin renk sayimi. |
| 84–92 | `pick(images)` | def | Dis cizgi rengi: gorsellerdeki (yari saydamlar silindikten sonra) koyu kenar pikselleri arasinda en sik gorulen |
| 95–102 | `fix(im, color)` | def | Uc adimi uygular. (yeni gorsel, {soft, erased, painted}) dondurur. color = (r, g, b). |
| 105–110 | `check(im)` | def | Kontrol: (kenardaki farkli renk sayisi, yari saydam piksel sayisi). Duzeltilmis gorselde (1, 0) olmalidir; |
| 113–114 | `to_hex(c)` | def |  |
| 117–118 | `from_hex(s)` | def |  |

### tools/build_excel.py (1080 satır)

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
| 779–901 | **§ 13) Simulasyon** | bolum |  |
| 902–965 | **§ 14) Akis_Kontrol** | bolum |  |
| 966–1080 | **§ 15) Oyun_Metinleri — OYUN TAMAMEN INGILIZCE (GDD §0.2, §14.6, §21)** | bolum |  |
| 1013–1077 | `inject_cached_values(path)` | def |  |

### tools/build_gdd.py (791 satır)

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
| 117–189 | **§ X: skalerler** | bolum |  |
| 120–124 | `endless_first(floor)` | def |  |
| 190–653 | **§ T: tablolar** | bolum |  |
| 193–209 | `T_identity()` | def | TABLES['identity'] girdisi |
| 212–219 | `T_climb()` | def | TABLES['climb'] girdisi |
| 222–229 | `T_climb_zones()` | def | TABLES['climb_zones'] girdisi |
| 232–237 | `T_stamina()` | def | TABLES['stamina'] girdisi |
| 240–249 | `POLICY_TR` | sabit |  |
| 252–263 | `T_playtest()` | def | TABLES['playtest'] girdisi |
| 266–273 | `T_stamina_steps()` | def | TABLES['stamina_steps'] girdisi |
| 276–284 | `T_enemy_roles()` | def | TABLES['enemy_roles'] girdisi |
| 287–293 | `T_wave_pattern()` | def | TABLES['wave_pattern'] girdisi |
| 296–304 | `T_floor_table()` | def | TABLES['floor_table'] girdisi |
| 307–311 | `T_boss_abilities()` | def | TABLES['boss_abilities'] girdisi |
| 314–318 | `T_stats()` | def | TABLES['stats'] girdisi |
| 321–350 | `T_classes()` | def | TABLES['classes'] girdisi |
| 353–359 | `T_passives()` | def | TABLES['passives'] girdisi |
| 362–368 | `T_fusions()` | def | TABLES['fusions'] girdisi |
| 371–376 | `T_upgrade_lines()` | def | TABLES['upgrade_lines'] girdisi |
| 379–384 | `T_upgrade_curve()` | def | TABLES['upgrade_curve'] girdisi |
| 387–391 | `T_unit_cost()` | def | TABLES['unit_cost'] girdisi |
| 394–405 | `T_node_summary()` | def | TABLES['node_summary'] girdisi |
| 408–411 | `eff_tr(n)` | def |  |
| 414–430 | `T_nodes(branches)` | def |  |
| 433–447 | `T_rebirth_gates()` | def | TABLES['rebirth_gates'] girdisi |
| 450–468 | `T_cycles()` | def | TABLES['cycles'] girdisi |
| 471–478 | `T_rebirth_nodes()` | def | TABLES['rebirth_nodes'] girdisi |
| 481–495 | `T_rarity()` | def | TABLES['rarity'] girdisi |
| 498–503 | `T_cards()` | def | TABLES['cards'] girdisi |
| 506–513 | `T_regions()` | def | TABLES['regions'] girdisi |
| 516–518 | `mm(k, f)` | def |  |
| 521–558 | `T_sim_summary()` | def | TABLES['sim_summary'] girdisi |
| 561–576 | `T_boss_runs()` | def | TABLES['boss_runs'] girdisi |
| 579–588 | `T_endless_progress()` | def | TABLES['endless_progress'] girdisi |
| 591–592 | `T_glossary()` | def | TABLES['glossary'] girdisi |
| 595–596 | `T_ui_strings()` | def | TABLES['ui_strings'] girdisi |
| 599–600 | `T_story_strings()` | def | TABLES['story_strings'] girdisi |
| 603–605 | `T_achievements()` | def | TABLES['achievements'] girdisi |
| 608–609 | `T_strings_nodes()` | def | TABLES['strings_nodes'] girdisi |
| 612–613 | `T_strings_rb()` | def | TABLES['strings_rb'] girdisi |
| 616–617 | `T_strings_cards()` | def | TABLES['strings_cards'] girdisi |
| 620–637 | `T_strings_misc()` | def | TABLES['strings_misc'] girdisi |
| 640–651 | `TABLES` | sabit |  |
| 654–688 | **§ Birlestirme** | bolum |  |
| 657–675 | `fill(text)` | def |  |
| 678–686 | `build_md()` | def |  |
| 689–791 | **§ Markdown -> blok JSON (md2docx.js girdisi)** | bolum |  |
| 692–710 | `inline(s)` | def | '**kalin**' ve '`kod`' -> [{t, b, c}] |
| 713–720 | `split_row(line)` | def |  |
| 723–779 | `md_to_blocks(md)` | def |  |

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

### tools/content.py (1605 satır)

_MAJIMON — TEK VERI KAYNAGI (Single Source of Truth)_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 15–15 | `VERSION` | sabit |  |
| 17–257 | **§ 1) GLOBAL PARAMETRELER** | bolum |  |
| 20–256 | `PARAMS` | sabit |  |
| 258–274 | **§ 2) DUSMAN ROLLERI (Ön Sıra, Tank, Arka Sıra, Sürü, Boss)** | bolum |  |
| 261–268 | `ENEMY_ROLES` | sabit |  |
| 271–271 | `WAVE_PATTERN` | sabit | Dalga deseni: wave w (0..9), slot i -> role = WAVE_PATTERN[(w + 3*i) % 10] |
| 273–273 | `ROLE_UNLOCK_FLOOR` | sabit | Rollerin ilk gorulmeye basladigi kat (oyunun cok basinda sadece Ön Sıra gelir) |
| 275–383 | **§ 3) MAJIMON SINIFLARI (9)** | bolum |  |
| 281–354 | `CLASSES` | sabit | dmg: vurus basi hasar, rate: vurus/sn, crit: TABAN kritik sansi (tavan degil!) |
| 357–357 | `UNIT_DMG_SCALE` | sabit | Dusuk sayili baslangic (kullanici karari 2026-12-08): sinif vurus hasarlari x0.25 olceklenir (NajiMon 2.5, FajiMon 4 ..… |
| 360–360 | `CLASS_BY_ID` | sabit |  |
| 361–361 | `ELEMENTS` | sabit |  |
| 365–374 | `PASSIVES` | sabit | Pasifler: taban deger (Pasif Upgrade seviyesi L ile: deger = taban * (1 + 0.10*L)) |
| 377–382 | `UPGRADE_LINES` | sabit | Realm Upgrade menusu satirlari (MonCoin) — taban fiyat; fiyat(L) = taban * 1.25^L (L = mevcut seviye) |
| 384–734 | **§ 4) NORMAL NODE AGACI (92 Node)** | bolum |  |
| 393–397 | `N(id, branch, tier, d, l, parent, max_lv, cost, r, effects, name, desc_tr, desc_en, currency, sim_w, sealed_until_rebirth, unlocks)` | def | Konum: dal-yerel (derinlik d, serit l). Donusum: N:(l,-d) E:(d,l) W:(-d,l) S:(l,d) ; root (0,0); naji: KD diyagonal; |
| 401–612 | `NODES` | sabit |  |
| 613–613 | `NODE_BY_ID` | sabit |  |
| 616–624 | `round_price(x)` | def | Fiyat yuvarlama (her seviye AYRI yuvarlanir): <100 tam sayi; >=100 ilk 2 anlamli basamak (1234 -> 1200). |
| 630–647 | `NODE_TF` | sabit | Hedef efektif kat (tf): Node'un 1. seviyesinin "tipik oyuncu" tarafindan alinmasi beklenen kat. |
| 650–661 | `node_cost_log10(tf)` | def |  |
| 664–665 | `node_cost_from_tf(tf)` | def |  |
| 668–674 | `apply_node_tf()` | def |  |
| 677–708 | `apply_level_costs()` | def | content_levels.json (calibrate.py ciktisi) varsa: her seviyenin hedef kati -> o seviyenin fiyati. |
| 715–732 | `node_grid_pos(n)` | def | Dal-yerel (d,l) -> Godot agac ekraninda izgara (x,y). 1 izgara = 96 px onerilir. |
| 735–791 | **§ 5) REBIRTH NODE AGACI (16 RC Node + Crown of Eternity + Eternal Power)** | bolum |  |
| 738–790 | `REBIRTH_NODES` | sabit |  |
| 792–860 | **§ 6) ROGUELITE KARTLARI (42)** | bolum |  |
| 796–796 | `RARITIES` | sabit | Nadirlik agirliklari (toplam 100). Card Luck I/II ve Mythic Awakening asagidaki delta'lari ekler. |
| 797–797 | `RARITY_BASE_WEIGHTS` | sabit |  |
| 798–798 | `CARD_LUCK_1_DELTA` | sabit |  |
| 799–799 | `CARD_LUCK_2_DELTA` | sabit |  |
| 800–800 | `MYTHIC_AWAKENING_MYTHIC_WEIGHT_MULT` | sabit |  |
| 801–801 | `RARITY_COLORS` | sabit |  |
| 804–806 | `C(id, rarity, name, req, max_stack, effects, desc_tr, desc_en, sim_value)` | def |  |
| 809–858 | `CARDS` | sabit | req: None \| "class:<id>" (temel/evolved/fusion herhangi bir formu sahnede) \| "classes:a+b" \| "elements>=3" \| "mythic_aw… |
| 859–859 | `CARD_BY_ID` | sabit |  |
| 861–894 | **§ 7) FUSION KATALOGU (28) — her tarif teknik olarak NovajiMon + 2 farkli Evolved** | bolum |  |
| 864–893 | `FUSIONS` | sabit |  |
| 895–975 | **§ 8) BOLGELER (20) ve CANAVARLAR (100)** | bolum |  |
| 899–960 | `REGIONS` | sabit | advantage: o bolgede +%20 hasar alan Majimon ailesi (temel+evolved+o elementi iceren fusion) |
| 963–974 | `BOSS_ABILITIES` | sabit | Boss yetenek sablonlari (Godot: BossAbility kaynaklari). Sayilar boss'un normal vurus hasarina gore. |
| 976–996 | **§ 9) PACING HEDEFLERI (simulasyon kabul kriterleri)** | bolum |  |
| 979–995 | `TARGETS` | sabit |  |
| 997–1096 | **§ 10) STAT SOZLUGU (Godot StatSystem bunu okur)** | bolum |  |
| 1007–1094 | `STAT_DEFS` | sabit | kind: |
| 1097–1605 | **§ 11) OYUN DILI ve OYUN ICI METINLER — OYUN TAMAMEN INGILIZCEDIR** | bolum |  |
| 1103–1103 | `GAME_LANGUAGE` | sabit | Kullanici karari (2026-12-07): oyuncunun gordugu HER metin Ingilizcedir (UI, hikaye, aciklamalar, basarimlar, |
| 1105–1105 | `EN_ALLOWED_NON_ASCII` | sabit | Ingilizce metinlerde ASCII disinda izin verilen semboller (pixel font bunlari da icermeli; GDD §13.1) |
| 1107–1116 | `PASSIVE_TEXT_EN` | sabit |  |
| 1120–1131 | `BOSS_ABILITY_EN` | sabit |  |
| 1136–1137 | `REGION_THEME_EN` | sabit |  |
| 1141–1141 | `ROLE_NAME_EN` | sabit |  |
| 1145–1147 | `CLASS_HIT_TYPE_EN` | sabit |  |
| 1151–1152 | `ELEMENT_NAME_EN` | sabit |  |
| 1153–1154 | `RARITY_NAME_EN` | sabit |  |
| 1157–1472 | `UI_STRINGS` | sabit | Oyuncuya gorunen arayuz metinleri. {ad} = calisma zamaninda doldurulan deger (Godot: tr(key).format({...})). |
| 1475–1494 | `STORY_STRINGS` | sabit | Hikaye metinleri (GDD §11). Ara sahne panelleri bu satirlari altyazi olarak kullanir. |
| 1498–1530 | `ACHIEVEMENTS` | sabit | Steam basarimlari (31). condition: GameData/AchievementSystem'in okudugu kosul (kayit alanlari §14.3). |
| 1533–1547 | `GLOSSARY` | sabit | Tasarim terimi (GDD, Turkce) -> oyundaki Ingilizce terim. Oyun metinleri bu terimleri kullanir. |
| 1550–1605 | `game_strings()` | def | Oyuncuya gorunen TUM metinler, Godot anahtar sirasiyla: [(anahtar, Ingilizce metin, kategori)]. |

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

### tools/export_json.py (542 satır)

_export_json.py — content.py → godot_data/*.json (+ test_vectors.json, achievements.json, i18n/strings.csv)_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 38–40 | `check(cond, msg)` | def |  |
| 43–159 | **§ 1) Butunluk kontrolleri** | bolum |  |
| 50–56 | `stat_ok(stat)` | def |  |
| 134–143 | `s(key, en)` | def |  |
| 160–231 | **§ 2) Dosyalar** | bolum |  |
| 167–172 | `dump(name, obj)` | def |  |
| 232–473 | **§ 3) Test vektorleri (Formulas.gd, GDD §15.2 / §15.6-A) — simulatorun KENDI fonksiyonlarindan** | bolum |  |
| 238–241 | `tv(fn, args, expect)` | def |  |
| 244–250 | `with_asc(asc, f, *a)` | def |  |
| 300–306 | `class _St` | class | sim.Stats yerine gecen tek statli sahte nesne (yalnizca .a()). |
| 302–303 | `_St.__init__(**kw)` | def |  |
| 305–306 | `_St.a(k)` | def |  |
| 377–390 | `COMBAT_SCENARIOS` | sabit | Savas senaryolari (GDD §15.6-B test 7): sabit ordu, F30/F60/F100'de 20 normal dalga (w = k mod 10), her dalga tam canla. |
| 422–438 | `POWER_SCENARIOS` | sabit | Act 2 guc senaryolari (GDD §4.5, §7.3): Fusion formlari, Star Resonance, Fusion Overdrive, Passive Mastery, bolge |
| 474–483 | **§ 4) i18n/strings.csv (keys,en) — OYUN YALNIZCA INGILIZCE (GDD §0.2, §14.6)** | bolum |  |
| 484–516 | **§ 5) README** | bolum |  |
| 517–542 | **§ 6) game/ kopyasi (Godot projesi = res://; TECHNICAL §6). game/ yoksa atlanir.** | bolum |  |
| 523–539 | `sync_to_game()` | def | godot_data ciktisini game/data, game/i18n ve game/tests altina kopyalar. |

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

### tools/sim.py (1491 satır)

_MAJIMON denge simulatoru (referans uygulama)._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 22–242 | **§ 1) TEMEL FORMULLER (Godot: Formulas.gd)** | bolum |  |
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
| 119–126 | `rebirth_rights(rebirths, record_boss)` | def | Biriken Rebirth hakki (GDD 7.1): bu dongude kesilen Rebirth basamagi Boss'lari (F100, F110 ... F190) eksi |
| 128–130 | `remembered_path_floor(rebirths)` | def | Remembered Path: Rebirth sonrasi (yeni R) kesilmis sayilan en yuksek Boss kati = az once kesilen kapi - 50. |
| 132–137 | `endless_rc_gain(F, rewarded)` | def | Endless RC (GDD §8.1): F200 ustu her yeni 10'luk Boss esiginin ilk kesimi endless_rc_per_threshold RC verir. |
| 139–142 | `asc_charge(F, record_at_start)` | def | Eternal Ascension yuku (GDD §8.2): run basindaki Endless rekorunun en fazla endless_asc_band kat altindaki |
| 144–146 | `endless_cap_bonus(F)` | def | Endless'ta Realm Upgrade tavaninin esnemesi: + endless_upgrade_cap_per_floor x (F - 200). |
| 148–150 | `is_boss_floor(F)` | def | Her 10. kat ve F999 Boss katidir. |
| 152–154 | `is_milestone_floor(F)` | def | Her 50. kat ve F999 Milestone Boss katidir. |
| 156–159 | `region_index(F)` | def | 1..20; Endless (F201+) bolgeleri 1'den itibaren dongusel tekrar eder. |
| 161–164 | `boss_hp(F)` | def | Boss HP'si = taban HP x boss_hp_mult (Milestone ise ek carpan). |
| 166–168 | `boss_coin_mult(F)` | def | Boss coin carpani (Milestone ise ek carpan). |
| 170–172 | `upg_dmg_mult(L)` | def | Upgrade hasar egrisi M(L) (Mouse Attack / Majimon Damage). |
| 174–176 | `upg_hp_mult(L)` | def | Hero Vitality egrisi V(L). |
| 178–180 | `upg_passive_mult(L)` | def | Pasif Upgrade egrisi P(L) = 1 + linear*L. |
| 182–186 | `upgrade_cost(line, L, cap)` | def | Realm Upgrade satirinin (L+1). seviyesinin fiyati (L = mevcut seviye; round_coin ile tam sayi). |
| 188–190 | `unit_cost(k)` | def | Bir sinifin k. biriminin carpansiz MonCoin fiyati (yuvarlanmamis egri). |
| 192–194 | `unit_price(k, cost_mult)` | def | Odenen birim fiyati: round_coin(UnitCost(k) x Recruiter carpani). |
| 196–200 | `node_level_cost(node, L)` | def | L = satin alinacak seviye (1..max). Fiyat her seviye icin AYRI yuvarlanir (inceleme maddesi). |
| 202–214 | `floor_coin_units(density, F, waves)` | def | Bir kattaki ilk `waves` dalganin (varsayilan 10) toplam coin carpani (Front = 1.0). Temel yuva sayisi + Wave Density. |
| 216–222 | `blitz_cruise_len(blitz_level, swift_return)` | def | Blitz'in Rekor Boss'un kac kat altinda bittigi (Cruise uzunlugu); Blitz Path seviyesi 0..5 tabloya bakar. |
| 225–227 | `blitz_last_floor(record_boss, blitz_level, swift_return)` | def | Blitz bolgesinin son kati (0 = Blitz yok). Blitz F1..bu kat arasindadir. |
| 230–233 | `trail_waves(trail_thin)` | def | Trail Memory ile gecilmis bir katin dalga sayisi: round_half_up(10 x (1 - azaltma)), azaltma tavanli. |
| 236–240 | `trail_coin_scale(density, F, waves)` | def | Seyreltilmis katta oldurme basina coin carpani: katin toplam coin'i 10 dalgadaki ile ayni kalir. |
| 243–458 | **§ 2) PROFIL ve RUN DURUMU** | bolum |  |
| 246–298 | `class Profile` | class |  |
| 247–274 | `Profile.__init__()` | def |  |
| 276–278 | `Profile.record_boss()` | def | Rekor Boss: bu dongude kesilen en yuksek Boss kati (0 = yok). Boss Pass ve Blitz buna gore calisir. |
| 280–282 | `Profile.lv(nid)` | def | Node seviyesi (alinmamissa 0). |
| 284–289 | `Profile.max_floor()` | def | Cikilabilecek en yuksek kat: ilk Rebirth'e kadar Act 1 sonu (F100), sonra Act 2 sonu (F200), Crown ile F999. |
| 291–294 | `Profile.gate_floor()` | def | Siradaki Rebirth basamagi: Boss'u kesilince 1 Rebirth hakki veren kat (100 + 10*R). Yalniz R0'da (F100, |
| 296–298 | `Profile.rebirth_rights()` | def | Bu dongude biriken, henuz kullanilmamis Rebirth hakki. |
| 301–337 | `class RunState` | class |  |
| 302–337 | `RunState.__init__(start_floor)` | def |  |
| 345–348 | `PCT_STATS_PREFIX` | sabit |  |
| 351–353 | `is_pct(stat)` | def | Stat carpimsal (pct) mi? Ayni kaynak toplanir, farkli kaynaklar carpilir. |
| 356–387 | `class Stats` | class |  |
| 357–359 | `Stats.__init__()` | def |  |
| 361–373 | `Stats.put(source, stat, value)` | def | Bir kaynaktan stat ekler; 'stat:a+b' iki ayri sinif statina bolunur. |
| 375–383 | `Stats.mult(stat)` | def | pct statin carpani: kaynak basina (1+toplam) degerlerinin carpimi. |
| 385–387 | `Stats.a(stat, default)` | def | Toplamsal statin degeri (add/count/flag). |
| 390–400 | `present_classes(run)` | def | Sahnede herhangi bir formu bulunan siniflar (kart havuzu filtresi icin). |
| 403–407 | `class_unlocked(profile, cid)` | def | Sinif acik mi (NajiMon: Awakening, digerleri: unlock_<sinif> Node'u). |
| 410–414 | `evolve_unlocked(profile, cid)` | def | Sinifin Evolve Node'u alinmis mi. |
| 417–419 | `passive_active(profile, e)` | def | Elementin pasif Node'u alinmis mi. |
| 422–456 | `build_stats(profile, run)` | def | Profil (Node, Rebirth, Eternal Power) + run (kart, pasif) kaynaklarindan Stats kurar. |
| 459–608 | **§ 4) SAVAS GUCU (Godot: ArmyPower.gd) — sim icin yaklasik ST/AoE ayrimi** | bolum |  |
| 463–466 | `crit_factor(chance, cdmg)` | def | Kritik beklenti carpani: 1 + sans x (kritik hasar - 1), sans tavanli. |
| 469–606 | `compute_power(profile, run, st, F, vs_boss)` | def | Doner: dict(mouse_st, mouse_aoe[list], maj_st, maj_aoe[list], mark, shred, execute, cc, hp, regen, dr) |
| 609–755 | **§ 5) DALGA ve BOSS SAVASI (zaman adimli, dt=0.1 sn)** | bolum |  |
| 615–617 | `army_total_dps(pw)` | def | Ordunun tum hedeflere toplam saniyelik hasari (tek hedef + AoE yuvalari). |
| 620–623 | `blitz_overrun(enemies, pw)` | def | Ezici guc: toplam DPS, Blitz katinin toplam canini blitz_overrun_s icinde eritiyor mu (kat aninda duser). |
| 626–642 | `make_wave(F, w, density, enemy_speed_mult, execute)` | def | Bir dalganin dusman listesini dalga deseninden uretir (rol acilis katlari uygulanir). |
| 645–753 | `fight(enemies, pw, run, profile, st, F, is_boss, rage, boss_regen, time_cap, harmless, kit)` | def | Doner: ('win'\|'dead'\|'stall', sure, oldurulenler listesi). harmless=True: Blitz, dusmanlar hasar vermez. |
| 756–872 | **§ 6) RUN-ICI SATIN ALMA POLITIKASI (Auto-Upgrade ile ayni mantik: en ucuz once)** | bolum |  |
| 761–764 | `upgrade_cap(st, profile)` | def | Upgrade seviye tavani (taban + Node + Rebirth basina). |
| 766–768 | `evolve_req(profile, st)` | def | Evolve icin gereken birim sayisi (alt sinirli). |
| 771–835 | `spend(profile, run, st, F)` | def | Otomatik harcama algoritmasi (GDD §5.4): Upgrade, birim, Evolve sirasiyla MonCoin harcar. |
| 838–870 | `fuse_all(profile, run, F)` | def | Uygun tum Fusion tariflerini ucretiyle yapar (ucret = 20 x MonCoinBase(F)). |
| 873–976 | **§ 7) KART TEKLIFI (Godot: CardOffer.gd)** | bolum |  |
| 877–886 | `rarity_weights(profile, st)` | def | Card Luck seviyeleri ve Mythic Awakening ile nadirlik agirliklari. |
| 889–908 | `card_eligible(card, profile, run)` | def | Kart teklif havuzuna girebilir mi (yigin tavani ve gereksinim). |
| 911–933 | `make_offer(profile, run, st, n_choices, rng)` | def | Agirlikli, kopyasiz kart teklifi uretir. |
| 939–949 | `pick_card(offer)` | def | Sim oyuncusunun kart secim politikasi (nadirlik + guc etkisi puani). |
| 952–958 | `pick_card_auto(offer)` | def | Auto-Pick Cards kurali (oyundaki CardOffer.auto_pick ile ayni): en yuksek nadirlik, esitlikte en soldaki. |
| 961–974 | `grant_card_pick(profile, run, st, rng, choose, auto)` | def | Kart teklifi uretip birini secer ve run'a ekler (auto=True: Auto-Pick Cards kurali). |
| 977–1278 | **§ 8) BIR RUN (Godot: RunManager.gd)** | bolum |  |
| 989–992 | `boss_mutatecoin(profile)` | def | Region Boss ilk kesiminde dusen MutateCoin: temel / Mutate Abundance I / Mutate Abundance II. |
| 995–996 | `rebirth_mc_mult(profile)` | def |  |
| 998–999 | `rebirth_nc_mult(profile)` | def |  |
| 1002–1018 | `boss_fight(profile, run, st, F, espeed)` | def | F katinin Region Boss savasi (kit, yenilenme, ofke dahil). Doner: (sonuc, sure, oldurulenler, guc). |
| 1021–1239 | `do_run(profile, rng, start_floor, verbose)` | def | Tek bir run'i bastan sona oynatir (Momentum Climb: Blitz / Cruise / yeni katlar, Boss, olum / Stamina bitimi / kapi). |
| 1242–1276 | `finish_run(profile, run, verbose, rebirth)` | def | Run sonu: NC/Ascension/rekor guncellemesi ve istatistikler. |
| 1279–1445 | **§ 9) NODE / MC / RC SATIN ALMA POLITIKASI** | bolum |  |
| 1283–1285 | `MC_PRIORITY` | sabit |  |
| 1286–1289 | `RC_PRIORITY` | sabit |  |
| 1292–1300 | `node_available(profile, n)` | def | Node satin alinabilir mi (maks seviye, muhur, ust Node). |
| 1316–1323 | `nc_candidates(profile)` | def | Alinabilir NodeCoin seviyeleri: (fiyat, node) listesi. |
| 1326–1355 | `pick_node(profile, cands)` | def | Politikaya gore siradaki NodeCoin seviyesini secer; (fiyat, node) ya da None (alim yok). |
| 1358–1375 | `buy_mc_nodes(profile)` | def | MutateCoin Node'lari: oncelik sirasiyla, ust Node'u alinmis olanlar. Alinan sayiyi dondurur. |
| 1378–1410 | `buy_nodes(profile)` | def | Sim oyuncusunun Node alim politikasi; politika profile.policy (NODE_POLICIES). |
| 1413–1417 | `grant_rebirth_steps(profile, steps)` | def | Rebirth basamaklarini isler: sayac ve basamak basina RC (sifirlama yapmaz). |
| 1420–1443 | `do_rebirth(profile)` | def | Rebirth: biriken haklarin hepsi birden kullanilir (sayac, RC), sonra sifirlamalar ve korunan degerler. |
| 1446–1491 | **§ 10) TAM OYUN SIMULASYONU** | bolum |  |
| 1450–1464 | `simulate(seed, max_hours, stop_after_crown, verbose, policy, max_runs)` | def | Tek tohumla tam oyun simulasyonu (Crown'a, sure sinirina ya da run sinirina kadar); policy: NODE_POLICIES. |
| 1467–1479 | `summarize(prof)` | def | Simulasyon profilinden ozet metrikleri (saatler, Boss basina run, oranlar) cikarir. |

### tools/sim_report.py (130 satır)

_Dondurulmus dengenin simulasyon raporu -> tools/sim_results.json_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 21–29 | `one(seed)` | def |  |
| 32–56 | `endless_probe(seed)` | def | F200 sonrasi: Crown alindiktan sonra ENDLESS_EXTRA_H saat daha oyna; ulasilan kat ve RC. |
| 63–79 | `playtest_rows(pool)` | def | Oyuncu tipi testi (playtest.py): her Node alim aliskanligi icin ozet satir. |
| 82–99 | `climb_stats(seeds)` | def | Momentum Climb: Rekor Boss bandina gore yeniden tirmanis (Rekor Boss'un ustune cikis) suresi ve Blitz payi. |

## 4. game/ (Godot projesi)

### game/autoload/event_bus.gd (72 satır)

_extends Node — Global signal hub: game logic emits, UI listens. Holds no state._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `enemy_killed(role: StringName, coins: float, is_boss: bool)` | signal | An enemy died; coins already include all multipliers. |
| 6–7 | `enemy_fell(pos: Vector2, role: StringName, is_boss: bool)` | signal | A dead enemy left the field at a world position (display: its death clip plays there). |
| 8–9 | `wave_cleared(floor_num: int, wave: int)` | signal | Every enemy of a wave is dead. |
| 10–11 | `floor_cleared(floor_num: int)` | signal | The last wave (and boss, if any) of a floor is done. |
| 12–13 | `boss_killed(floor_num: int, first_in_cycle: bool)` | signal | A floor boss was killed in combat. |
| 14–15 | `boss_passed(floor_num: int)` | signal | A floor boss was skipped by Boss Pass (rewards still given). |
| 16–17 | `card_offered(card_ids: Array, rerolls_left: int)` | signal | A card offer was generated for the oldest pending card. |
| 18–19 | `currency_changed(currency: StringName, value: float)` | signal | A currency balance changed (moncoin, nodecoin, mutatecoin, rebirthcoin). |
| 20–21 | `run_state_changed(state: int)` | signal | The run state machine entered a new state. |
| 22–23 | `run_ended(reason: StringName, floor_num: int)` | signal | The run ended; reason is death, exhausted, retreat, cap, gate, crown or f999. |
| 24–25 | `rebirth_right_earned(rights: int)` | signal | An Act 2 Rebirth step boss fell: a Rebirth right was banked and the run goes on (rights = waiting now). |
| 26–27 | `rebirth_done(rebirths: int)` | signal | A rebirth finished. |
| 28–29 | `card_earned(pending: int)` | signal | A card right was earned (every card_every_floors floors). |
| 30–31 | `hero_hp_changed(hp: float, max_hp: float)` | signal | Hero health changed. |
| 32–33 | `stamina_changed(stamina: float, max_stamina: float)` | signal | Stamina changed (run clock, GDD 2.6). |
| 34–35 | `nodes_changed()` | signal | A Normal Node level was bought or refunded. |
| 36–37 | `mouse_struck(pos: Vector2, radius: float)` | signal | A mouse strike landed (world position, radius) for the strike ring effect. |
| 38–39 | `mouse_cast(target: Vector2)` | signal | A Mouse spell left the hero's hand toward a world point (the hero's cast clip). |
| 40–41 | `run_intro(kind: StringName, seconds: float)` | signal | A fresh run waits `seconds` before its first wave while the hero's intro clip plays (kind: revive or get_up). |
| 42–43 | `damage_dealt(pos: Vector2, amount: float, crit: bool)` | signal | Damage was dealt to an enemy (world position) for floating numbers. |
| 44–45 | `blitz_ended(floor_num: int)` | signal | The Blitz guard fired on a floor: leftovers come as normal waves. |
| 46–47 | `majimon_attacked(cid: String, evolved: bool, target: Vector2, skill: bool, bolts: int)` | signal | A Majimon form attacked one target (skill = true for its skill; bolts = volley bolts flying to it); the world view draws the shot. |
| 48–49 | `majimon_hit(cid: String, evolved: bool, enemy: Dictionary, skill: bool, primary: bool)` | signal | A Majimon attack or skill struck an enemy record (primary = its main target; the view plays the hit / skill effect). |
| 50–51 | `boss_ability(id: String)` | signal | The Region Boss used a kit ability (boss_abilities.json id): HUD toast and world effects. |
| 52–53 | `projectile_destroyed(pos: Vector2)` | signal | A Mouse strike shot down a boss projectile (world position). |
| 54–55 | `boss_phase()` | signal | A Milestone Boss entered Phase 2 (GDD 3.4). |
| 56–58 | `card_effect(kind: StringName, pos: Vector2, radius: float)` | signal | A card mechanic fired (kind: chain, kinetic, echo, nova, astral, poison_wave, freeze, frenzy, vampiric) at a world |
| 59–60 | `card_picked(card_id: String, auto: bool)` | signal | A card was added to the run (auto = Auto-Pick). |
| 61–62 | `army_changed()` | signal | Units were bought or a class evolved; stats and the army rebuild. |
| 63–64 | `class_evolved(cid: String, stars: int)` | signal | A class evolved (stars gained this time). |
| 65–66 | `fusion_made(fid: String, stars: int, discovered: bool)` | signal | A Fusion was made (GDD 4.5): recipe id, its stars now, first time in the collection. |
| 67–68 | `rb_bought(id: String)` | signal | A Rebirth node was bought (or an Eternal Power level). |
| 69–70 | `achievement_unlocked(id: String)` | signal | An achievement was unlocked (GDD 14.6); SteamBridge reports it, the toast shows it. |
| 71–72 | `profile_loaded()` | signal | A profile slot was loaded (or started fresh). |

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

### game/autoload/profile.gd (569 satır)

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
| 431–433 | `rebirth_rights()` | func | Rebirth rights waiting in this cycle (GDD 7.1): one per Rebirth step boss killed (F100, F110 ... F190). |
| 436–438 | `rebirth_ready()` | func | A Rebirth right waits (the Rebirth button stays on the Node screen until it is used; GDD 7.1). |
| 441–450 | `grant_rebirth_steps(steps: int)` | func | Applies Rebirth steps without any reset: the count and the Rebirth Coin of each step (the Crown uses it for rights |
| 453–481 | `do_rebirth()` | func | Rebirth (GDD 7.2, sim.do_rebirth): every waiting right is used at once (count and RC up by that many steps, at |
| 484–489 | `rc_tree_complete()` | func | The 16 RC nodes (Crown and Eternal Power excluded) are all owned. |
| 492–504 | `can_buy_rb(id: String)` | func | A Rebirth node may be bought now: RC enough and parent owned; the Crown comes only with the Relic; Eternal Power |
| 507–525 | `buy_rb(id: String)` | func | Buys a Rebirth node (Eternal Power: one more level); returns success. |
| 528–535 | `take_relic()` | func | F200 boss (GDD 7.4): the Aurelia Sovereign Relic drops and opens the Crown of Eternity (Endless follows). |
| 538–561 | `fill_template(i: int)` | func | Auto-Node Architect (GDD 7.3): buys the selected template's missing levels cheapest first while the balance lasts |
| 564–569 | `_auto_toggle_on(stat: String)` | func | An automation switch starts on when its node is first bought (GDD 18.2). |

### game/autoload/rng.gd (25 satır)

_extends Node — The only sources of randomness: combat, card offers and Twin Evolution._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 9–13 | `seed_run(run_seed: int)` | func | Seeds all three generators from one run seed. |
| 16–18 | `get_states()` | func | Returns the generator states for saving. |
| 21–25 | `set_states(s: Dictionary)` | func | Restores generator states from a save. |

### game/autoload/run_manager.gd (914 satır)

_extends Node — Run state machine and fixed-step combat loop (GDD 2.3, 15.4, 15.5)._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `State` | enum | Run states; transitions only through _enter(). Boss Pass is instant (no state of its own). |
| 6–7 | `Zone` | enum | Momentum Climb zone of the current floor (GDD 2.4). |
| 9–10 | `DT` | const | Fixed simulation step (60 Hz physics). |
| 46–56 | `_physics_process(_delta: float)` | func | Runs combat steps at the fixed rate, speed times per frame. |
| 59–73 | `start_run()` | func | Starts a new run from floor 1 with 0 MonCoin (Revive, GDD 2.4). |
| 76–80 | `begin_intro(kind: StringName)` | func | Revive: holds the fresh run for revive_pause_s while the hero's intro clip plays (real time, display only; the |
| 83–97 | `_reset_run_side()` | func | Clears the per-run helpers of RunManager (combat, army, card timers). |
| 100–120 | `resume(saved: Dictionary)` | func | Continues a saved run from the start of its floor (GDD 14.3): the floor snapshot, then the live card state and |
| 123–131 | `save_dict()` | func | The run part of the save: floor snapshot plus live card state; null between runs. |
| 134–139 | `suspend()` | func | Leaves the Realm for the main menu mid-run: the run stops here (the save resumes it from the floor start). |
| 142–145 | `retreat()` | func | Ends the run safely (Retreat button). |
| 148–150 | `refresh_hero_max_hp()` | func | Recomputes hero max HP after a Vitality change (a whole number, GDD 3.9). |
| 153–156 | `refresh_max_stamina()` | func | Recomputes Max Stamina from Endurance Nodes and the Record Boss steps of this cycle (GDD 2.6). |
| 159–168 | `stamina_draining()` | func | Stamina is draining now: waves, wave gaps and floor transitions cost Stamina; Blitz floors and Boss fights do not. |
| 171–173 | `stamina_drain_per_s()` | func | Stamina spent per second on the current floor (region rate x Node multiplier); also shown on the HUD. |
| 176–185 | `_stamina_tick(dt: float)` | func | Spends Stamina for this step; at 0 the run ends as "exhausted". Returns true when it ended. |
| 188–191 | `_refill_stamina()` | func | A Boss kill or Boss Pass refills Stamina (boss_kill_stamina_pct of the maximum). |
| 194–250 | `combat_step(dt: float)` | func | One fixed combat step in the GDD 15.4 order. |
| 253–266 | `_boss_kit_tick(dt: float)` | func | Boss kit step (GDD 3.4): ability hits in normal-hit multiples go through armor and rage like normal hits; |
| 269–275 | `click(at: Vector2)` | func | A manual click at a world point. It strikes at once when the cooldown is over; otherwise it waits at most |
| 278–300 | `_mouse_tick(dt: float, fighting := true)` | func | Mouse strike (GDD 3.7): a manual click or Auto-Strike under the cursor casts a spell when the cooldown is over, and |
| 303–305 | `mouse_interval()` | func | Seconds between two Mouse strikes right now. |
| 308–310 | `mouse_single()` | func | True while the Mouse strike hits one target only: no Mouse area bonus yet (GDD 3.7). |
| 313–326 | `_cast(target: Vector2)` | func | Casts one Mouse strike at a world point: the spell leaves the hero and lands after mouse_bolt_s. A single-target |
| 329–343 | `_bolt_tick(dt: float)` | func | Moves the spells in flight (a single-target spell follows its enemy) and lands those that arrive. |
| 346–375 | `_land(b: Dictionary)` | func | A Mouse spell lands: damage to its target (single) or to every enemy in its circle (area), Chain Strike, and boss |
| 378–389 | `_sim_mouse_target(act: Array[Dictionary])` | func | Mouse target of the simulated player (sim.fight): the nearest Back Row enemy while a front row stands (Majimon |
| 392–410 | `_chain_strike(at: Vector2, struck: Array[Dictionary])` | func | Chain Strike: every chain_strike_every-th strike also hits the nearest enemies outside the strike circle. |
| 413–424 | `_card_tick(dt: float)` | func | Card timers each step: Soul Siphon frenzy and Circle of Rebirth overheal set the all-damage multiplier. |
| 427–437 | `_heal(amount: float)` | func | Heals the hero in whole points (the fraction waits in heal_acc); the part above max HP feeds Circle of Rebirth. |
| 440–447 | `_on_executes(n: int)` | func | Executes this step: Circle of Rebirth heal, Soul Siphon frenzy. |
| 450–466 | `_card_mods()` | func | Combat modifiers of the run's cards (CombatSim.mods); "all" is set every step by _card_tick. |
| 469–475 | `_mouse_damage(vs_boss: bool)` | func | Mouse hit damage before crit and resistance (GDD 3.7). |
| 478–500 | `_collect_dead()` | func | Removes dead enemies and pays coins (NodeCoin goes to the profile at once). |
| 503–523 | `_pay(units: float)` | func | Pays front-equivalent coin units of the current floor; returns the MonCoin paid. |
| 526–529 | `regen_per_s()` | func | Hero HP regenerated per second (capped share of max HP); also shown on the HUD. |
| 532–546 | `_hero_tick(dt: float, incoming: float)` | func | Regen then damage; Second Wind once per run; death ends the run. |
| 549–558 | `rage_mult()` | func | Wave or boss rage multiplier for the current segment (GDD 3.4). |
| 561–563 | `damage_reduction()` | func | Hero damage reduction from armor (capped); also shown on the HUD. |
| 566–568 | `_endless()` | func | The current floor is an Endless floor (above F200): the caps stretch (GDD 8.1). |
| 571–579 | `_wave_gap()` | func | Seconds between waves (Continuous Wave node shortens it). |
| 582–590 | `_transition_time()` | func | Floor transition time by zone (Blitz / Cruise / normal). |
| 593–620 | `_begin_floor()` | func | Sets up a new floor and picks its Momentum Climb zone (GDD 2.4). |
| 623–634 | `_start_blitz()` | func | Blitz: the floor's waves come together, fast and harmless; overrun if the army melts it at once. |
| 637–640 | `army_dps()` | func | Expected total damage per second of Mouse and army (sim.army_total_dps), used for Blitz overrun. |
| 643–657 | `_blitz_guard()` | func | Blitz guard fired: group the leftovers by wave and fight them as normal waves. |
| 660–675 | `_next_rest_group()` | func | Sends the next leftover Blitz group as a normal, harmful wave. |
| 678–684 | `_start_wave(w: int)` | func | Spawns wave w of the current floor. |
| 687–702 | `_on_segment_cleared()` | func | Called when every enemy of the current segment is dead. |
| 705–711 | `dev_boss(F: int)` | func | Developer: jump straight to the boss of floor F (manual tests and screenshots). |
| 714–726 | `_boss_pass()` | func | Boss Pass: a boss already killed this cycle steps aside; coins, full heal, full Stamina and the Endless Ascension charge, no |
| 729–772 | `_on_boss_killed()` | func | Boss reward order (GDD 15.5): coins (already paid) -> MC on first kill (Mutate Abundance tier) -> Endless RC and |
| 775–788 | `_floor_done()` | func | Floor finished: card right every card_every_floors floors, then the floor transition. |
| 791–813 | `_end(reason: StringName)` | func | Ends the run and updates the profile. The very first run always leaves at least the Root price (GDD 6.2). |
| 816–818 | `auto_pick_on()` | func | Auto-Pick Cards is bought and its Auto strip switch is on. |
| 821–832 | `card_offer()` | func | The offer of the oldest waiting card right, made on first look and kept until a pick (Later keeps it; GDD 9.1). |
| 835–860 | `pick_card(id: String, auto := false)` | func | Adds one stack of a card from the current offer. Double Card (GDD 9.4) may keep the rest of the offer for one more |
| 863–870 | `reroll_cards()` | func | Card Reroll Node: a fresh offer for the same right (not during a Double Card pick). |
| 873–881 | `auto_pick_cards()` | func | Auto-Pick Cards: picks every waiting right by the highest-rarity rule (Double Card included). |
| 884–888 | `_enter(s: State)` | func | The only place that changes state. |
| 891–903 | `_refresh_stats()` | func | Rebuilds stats when sources changed (once per step at most). |
| 906–909 | `_ready()` | func | Marks stats dirty when the Node tree or the army changes. |
| 912–914 | `mark_dirty()` | func | Stats, passives and army shooters rebuild before the next combat step. |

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

### game/scenes/main.gd (538 satır)

_extends Control — Root scene: switches between Main Menu, Realm, Summary, cutscenes, Node Tree and Rebirth. Esc opens the game menu_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 12–197 | `_ready()` | func | Sets locale and theme, loads the last profile slot (developer flags use a throwaway profile) and opens the menu. |
| 200–217 | `_dev_click(arg: String)` | func | Developer: sends a left click at window position "x,y[,seconds[,double]]" and prints where it landed in the world. |
| 220–223 | `_exit_tree()` | func | Releases the custom cursor textures before the engine shuts down. |
| 226–239 | `_apply_cursor()` | func | Sets the game's mouse cursor (art/ui/cursor.png, made with PixelLab): drawn at a whole multiple of its pixels that |
| 242–245 | `_dev_endurance(n: int)` | func | Developer profiles: the first n Endurance Nodes at full level, so the Stamina matches the profile's Record Boss. |
| 248–253 | `_dev_args(args: PackedStringArray)` | func | True when the command line asks for a developer run (it must not touch the player's save). |
| 256–261 | `show_menu()` | func | Opens the main menu (Continue when a saved run waits). |
| 264–281 | `revive()` | func | Revive: starts a run from F1 and opens the Realm; a saved run continues from the start of its floor instead. |
| 284–289 | `_select_profile(slot: int)` | func | Switches the active profile slot: the current one is saved, the chosen one loaded. |
| 292–313 | `open_menu()` | func | Opens the game menu (Esc, the gear button): in a run the game pauses and the Realm shows the Pause overlay; on the |
| 316–321 | `close_menu()` | func | Closes the menu between runs. |
| 324–327 | `_in_run()` | func | A run is being played (not ended, not suspended). |
| 330–332 | `_screen_is(name: String)` | func | The current screen's script is res://.../<name>.gd. |
| 335–348 | `open_settings()` | func | Opens Settings over the current screen; in a run the game pauses first (the Pause overlay waits under it). |
| 351–356 | `close_settings()` | func | Closes the Settings layer. |
| 359–365 | `quit_to_menu()` | func | Pause → Quit: saves, stops the run and opens the menu, where Continue resumes from the start of the floor. |
| 368–391 | `_unhandled_key_input(event: InputEvent)` | func | Esc is the menu key and cannot be rebound (GDD 12.3): it closes Settings when open, else toggles the game menu (the |
| 394–407 | `esc_action(settings_open: bool, menu_open: bool, in_run: bool, screen: String)` | static func | What Esc does: "close_settings", "close_menu", "pause" (toggles the Pause overlay of a run), "settings" (the main |
| 410–419 | `toggle_dev_menu()` | func | Developer menu (F12, debug builds only; GDD 12.5): opens or closes it; a test profile rebuilds the main menu. |
| 422–429 | `_on_run_ended(reason: StringName, floor_num: int)` | func | A run ended: the Realm shows the run end banner for a short beat (the hero's ending clip and one word; a click |
| 432–449 | `_after_run_end(reason: StringName)` | func | After the run end banner: the gate boss opens the Rebirth screen (the first time after the Act 1 ending); the F200 |
| 452–460 | `_play_cutscene(keys: Array, title_key: String, label_key: String, after: Callable)` | func | Plays a panel cutscene (empty keys = the Prologue's own), then `after` (Node Tree when not valid). |
| 463–465 | `show_ascension()` | func | Opens the Eternal Ascension screen (Endless; from the Node Tree or after the F999 Final Boss). |
| 468–470 | `show_rebirth()` | func | Opens the Rebirth screen (offer after the gate boss, or the Rebirth Tree from the Node Tree). |
| 473–480 | `_on_screen_finished()` | func | A screen's "finished": a cutscene goes where it was told, every other screen to the Node Tree. |
| 483–485 | `show_nodes()` | func | Opens the Node Tree. |
| 488–521 | `_set_screen(c: Control)` | func | Replaces the current screen. Screens between runs get the gear button that opens the game menu: the Node Tree has |
| 524–538 | `_shot_later(arg: String)` | func | Developer screenshot: waits (optional "path:seconds"), saves the viewport as PNG and quits. "path:seconds:count:gap" |

### game/scenes/main.tscn (10 satır)

_kök: Main (Control) · 1 node · script: res://scenes/main.gd_

### game/scenes/realm/realm.gd (116 satır)

_extends Control — Realm screen: the world fills the field (left 900 px) under a floating HUD; right purchase panel (380 px)._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `settings_requested` | signal | Settings was asked for from the Pause overlay. |
| 6–7 | `quit_requested` | signal | Quit to the main menu was asked for from the Pause overlay. |
| 16–52 | `_ready()` | func | Builds the screen tree in code. |
| 55–69 | `open_cards()` | func | Opens the Card Pick layer over the whole screen when a right waits (Select Card, K key). |
| 72–82 | `show_run_end(reason: StringName, floor_num: int)` | func | The run ended: shows the run end banner over the whole screen and returns it (main.gd goes on at its "finished"). |
| 85–100 | `_process(_delta: float)` | func | The Pause overlay follows RunManager.paused (Pause key, HUD button, Esc); it closes when the run ends. |
| 103–116 | `_unhandled_key_input(event: InputEvent)` | func | Keyboard shortcuts (GDD 12.3, rebindable in Settings): Pause, Continuous Wave, Select Card; F5 cycles game speed |

### game/scenes/realm/world_view.gd (728 satır)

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
| 18–19 | `HERO_SHADOW_W` | const | Width of the hero's ground shadow as a share of the figure height (the animation cell is wider than the figure). |
| 20–22 | `PACE_WALK` | const | Walking pace of the hero in world px per second; the region layers scroll left by it. The hero stands while it |
| 23–23 | `PACE_RUN` | const |  |
| 24–25 | `PACE_RATE` | const | Share of the remaining way to the wanted pace covered per second (a short gap between waves is only a few steps). |
| 26–27 | `HURT_TINT` | const | Hit feedback on the hero sprite: tint and its fade time in seconds. |
| 28–28 | `HURT_FLASH` | const |  |
| 29–32 | `ZOOM_OUT_RATE` | const | Camera (GDD 13.1): the view pulls back when enemies use more lanes than fit, and returns slowly. Speeds are the |
| 33–33 | `ZOOM_IN_RATE` | const |  |
| 34–34 | `ZOOM_HOLD` | const |  |
| 35–36 | `ZOOM_MARGIN` | const | World px kept between the outermost lane and the edge of the framed band (about one body). |
| 37–38 | `SPAWN_INSET` | const | Enemies enter this far inside the right edge of the view (world px at normal zoom). |
| 39–40 | `HERO_HAND` | const | The hand of the hero sprite that casts the Mouse spell, from the sprite centre (world px). |
| 41–43 | `SPELL_BEND` | const | Mouse spell look: sideways bend of its path as a share of the distance (random side, random amount), tail length |
| 44–44 | `SPELL_TAIL` | const |  |
| 45–45 | `SPELL_HEAD` | const |  |
| 46–47 | `SPARK_LIFE` | const | Impact spark lifetime in seconds. |
| 48–49 | `CORPSE_MAX` | const | Most death clips shown at once (a Blitz floor fells a crowd in one moment; the oldest clip goes first). |
| 50–52 | `FX_MAX` | const | Most hit and skill effects playing at once (the oldest drops first), the pause between the effects of a Fusion's |
| 53–53 | `FX_STAGGER` | const |  |
| 54–54 | `FX_FEET` | const |  |
| 81–82 | `BG_BASE` | const | Dark base mixed with the region colour for the ground. |
| 85–112 | `_ready()` | func | Subscribes to combat feedback signals. |
| 115–153 | `_process(delta: float)` | func | Updates camera, cursor and effects, and redraws every frame. |
| 156–187 | `_tick_units(step: float)` | func | Advances the clips of the army, LunaMon, the boss skill and the fallen monsters (they stay on the ground the hero |
| 190–201 | `_on_enemy_fell(pos: Vector2, role: StringName, is_boss: bool)` | func | A monster fell: its death clip plays where it stood (monsters without a clip just vanish). |
| 204–208 | `zoom_for(ext: float)` | static func | Zoom that frames `ext` lanes on each side of the hero line (1 = normal view). |
| 211–216 | `view_rect()` | func | The part of the world the camera shows, in view coordinates (before world_origin). The view scales around the left |
| 219–246 | `_update_camera(delta: float)` | func | Camera (GDD 13.1): follows the lanes in use, sets the SubViewport transform and the approach stretch that keeps |
| 249–256 | `_unhandled_input(event: InputEvent)` | func | A left click inside the world is one manual Mouse strike at that point. |
| 259–272 | `pace_target()` | static func | Walking pace the hero wants now: 0 while it fights or waits, a walk between waves, a run between floors and through |
| 275–280 | `_on_hero_hp(hp: float, _max_hp: float)` | func | Hero HP changed: a drop flashes the sprite and may play the hurt clip. |
| 283–369 | `_draw()` | func | Draws hero, army, enemies, shots, rings and numbers (the region layers are drawn by _draw_back / _draw_front). |
| 372–399 | `_draw_shadows(foes: Array, hero_at: Vector2, hero_h: float)` | func | Ground shadows of the army, the hero, LunaMon and the enemies (GDD 13.1), drawn before any body. |
| 402–420 | `_draw_cursor()` | func | Cursor feedback in the world: the strike circle once the Mouse hits an area, a bracket on the enemy a single-target |
| 423–453 | `_draw_spells()` | func | Mouse spells in flight (GDD 3.7): each leaves the hero's hand and bends to a random side on its way to the target. |
| 456–484 | `_draw_boss_kit()` | func | Boss kit effects (GDD 3.4): Heavy Strike warning ring on the hero, Flame Breath cone, projectiles (shootable), |
| 487–529 | `_draw_army()` | func | One sprite per form on the field (xN counter or ★), at most visible_army_max, then a "+N" badge (GDD 13.2). |
| 532–537 | `_draw_tag(p: Vector2, tag: String, gold: bool)` | func | The xN / ★N counter under a form. |
| 540–560 | `_draw_bolt(sh: Dictionary, k: float, c: Color)` | func | Bolts in flight to one target; x3 volley = several bolts (Focus: all to one enemy, Spread: one per enemy), |
| 563–567 | `_slot_pos(i: int)` | func | Formation slot i: columns from the hero outward, rows centre / up / down. |
| 570–573 | `_ground_tex()` | func | Ground layer of the current region, or null (no run, or the art does not exist yet). |
| 576–582 | `_draw_strip(ci: CanvasItem, tex: Texture2D, y: float, view_w: float)` | func | One horizontally repeating strip of a region layer at world y, scrolled left by the walk distance. |
| 585–602 | `_draw_back()` | func | Back layers (GDD 13.1): the scenery strip along the top edge of the view, then the ground tile repeated below it |
| 605–615 | `_draw_front()` | func | Front layer (GDD 13.1): the foreground strip along the bottom edge of the view, over the sprites (its ground part |
| 618–635 | `_draw_ground(col: Color)` | func | Checkered placeholder ground tinted by the region element (UI reference look), scrolling while walking. |
| 638–645 | `_on_damage(pos: Vector2, amount: float, crit: bool)` | func | Adds a floating damage number. |
| 648–667 | `_on_shot(cid: String, evolved: bool, target: Vector2, skill: bool, bolts: int)` | func | A Majimon form fired at one target: bolts from its formation slot (or a ring for skills); the form plays its |
| 670–691 | `_on_hit_fx(cid: String, evolved: bool, enemy: Dictionary, skill: bool, primary: bool)` | func | A Majimon attack struck an enemy (GDD 13.1). A basic attack plays its element's hit effect on the monster once the |
| 694–701 | `_tick_fx(step: float)` | func | Advances the hit and skill effects in game time; a hit effect stays on its monster while the monster lives. |
| 704–710 | `_draw_fx()` | func | Draws the hit and skill effects (their own layer: over the bodies, sharp pixels). |
| 713–719 | `_on_strike(pos: Vector2, radius: float)` | func | A Mouse spell landed: a ring of its radius and an impact spark. |
| 722–728 | `_on_card_effect(kind: StringName, pos: Vector2, radius: float)` | func | A card mechanic fired: a ring in the card's colour (radius 0 = the kind's default size). |

### game/scenes/ui/achievement_toast.gd (88 satır)

_extends CanvasLayer — Achievement toast (GDD 14.6): a card slides in at the top of any screen when an achievement unlocks; several_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–6 | `SHOW_S` | const | Seconds each toast stays fully visible. |
| 7–8 | `FADE_S` | const | Slide / fade time. |
| 18–52 | `_ready()` | func | Builds the hidden card and listens for unlocks. |
| 55–59 | `_on_unlocked(id: String)` | func | Queues an unlock and starts showing if idle. |
| 62–81 | `_next()` | func | Shows the next queued achievement: slide down, wait, fade out. |
| 84–88 | `_dismiss()` | func | A click on the card closes it at once; the next queued achievement follows. |

### game/scenes/ui/ascension_screen.gd (247 satır)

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
| 129–185 | `_build_progress()` | func | Progress section: F201 -> F999 bar with record, next Milestone and Final Boss marks, the next boss thresholds and |
| 188–206 | `_build_thresholds(sec: Control, a2: int, last: int)` | func | Boss thresholds around the paid one: earned ones show "RC earned", the next one is gold with "Next". |
| 209–247 | `_threshold_row(F: int, earned: bool, is_next: bool, w: float)` | func | One threshold row: floor name (Boss / Milestone / Final Boss) and its state. |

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

### game/scenes/ui/hud.gd (554 satır)

_extends Control — Realm HUD floating over the field (UI reference): floor and wave cards, icon buttons, coin pills, notices, HP card._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `cards_requested` | signal | Select Card was pressed (the Realm opens the Card Pick layer). |
| 7–8 | `RETREAT_ARM_S` | const | Seconds the Retreat button stays armed after its first click. |
| 52–77 | `_ready()` | func | Builds the HUD widgets. |
| 80–88 | `_card(pos: Vector2, sz: Vector2)` | func | A floating card at a rect. |
| 91–117 | `_build_floor_card()` | func | Region swatch, region name, floor number and zone badge. |
| 120–137 | `_build_wave_card()` | func | Wave label, rage badge and progress segments. |
| 140–168 | `_build_buttons()` | func | Continuous Wave, Retreat and Pause buttons (top right). |
| 171–179 | `_on_retreat_pressed()` | func | Retreat ends the run, and its button sits beside Pause: the first click arms it (a notice asks for a second one), |
| 182–212 | `_build_coins()` | func | MonCoin, NodeCoin, MutateCoin and (Act 2) Rebirth Coin pills. |
| 215–238 | `_build_notice()` | func | Toast card for Boss Pass and Blitz guard notices. |
| 241–299 | `_build_select_card()` | func | Select Card tile with its waiting badge (top right of the field, under the buttons), the Auto-pick notice in the |
| 302–306 | `_on_card_earned(_pending: int)` | func | A right arrived: the badge bounces once; the first right of the profile shows the hint (GDD 9.1). |
| 309–316 | `_on_card_picked(id: String, auto: bool)` | func | Auto-Pick notice for 2 s in the Select Card corner, tinted with the card's rarity. |
| 319–373 | `_build_hp_card()` | func | Bottom card: Stamina row (run clock, GDD 2.6) and HP row (heart, HP text, regen, armor), each with its bar. |
| 376–428 | `_process(delta: float)` | func | Refreshes texts from the run each frame (UI only reads state). |
| 431–448 | `_update_stamina(run: RunState)` | func | Stamina row: whole numbers, the drain rate while it drains ("No Stamina cost" in Blitz and Boss fights), the bar, |
| 451–480 | `_ftue(run: RunState, st: int)` | func | FTUE hints that wait for a moment in play (GDD 12.4); each shows once per profile, one at a time. |
| 483–486 | `_blitz_to()` | func | Last Blitz floor of this run. |
| 489–505 | `_update_zone()` | func | Zone badge: BLITZ / CRUISE / New Ground, only once a Record Boss exists. |
| 508–526 | `_draw_segments()` | func | Wave (or Blitz floor) progress segments. |
| 529–536 | `_notify(text: String, warn := false)` | func | Shows a short notice toast; warn = boss threat style (red tile, bolt icon). |
| 539–542 | `_on_boss_passed(f: int)` | func | Boss Pass notice. |
| 545–547 | `_on_blitz_ended(_f: int)` | func | Blitz guard notice. |
| 550–554 | `_on_class_evolved(cid: String, _stars: int)` | func | Evolve notice with the class's total stars. |

### game/scenes/ui/main_menu.gd (228 satır)

_extends Control — Main menu (UI reference): Majimon logo, Revive (no Start/Play, GDD 2.2) or Continue for a saved run (GDD 14.3),_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–6 | `revive_pressed` | signal | Player pressed Revive (or Continue). |
| 7–8 | `nodes_pressed` | signal | Node Tree was pressed (shown once a run has been finished and no run waits). |
| 9–10 | `profile_selected(slot: int)` | signal | Player chose another profile slot. |
| 11–12 | `settings_requested` | signal | Player opened Settings. |
| 20–59 | `_ready()` | func | Builds the menu. |
| 62–80 | `_menu_button(parent: Node, key: String, icon: String, h: float, gold: bool)` | func | One menu button with an icon on the left. |
| 83–116 | `_build_profile_card()` | func | Profile card: best floor, record boss, rebirths, NodeCoin. |
| 119–121 | `show_slots()` | func | Opens the profile slot picker. |
| 124–126 | `_display_name()` | func | Hero name, or "Profile N" while unnamed. |
| 129–178 | `_build_slots()` | func | Profile slot picker (hidden until Profile is pressed): three save slots and the active hero's name. |
| 181–203 | `_stat_row(parent: Node, key: String, value: String, col: Color, icon: String)` | func | One inset "label ... value" row; returns the value label. |
| 206–220 | `_draw_stage()` | func | Centre stage: spotlight with the hero, LunaMon and two Majimon (their sprites, or shapes when the art is missing). |
| 223–228 | `_unhandled_key_input(event: InputEvent)` | func | Enter starts a run (GDD 12.3 shortcut). |

### game/scenes/ui/node_tree_screen.gd (698 satır)

_extends Control — Node Tree screen (GDD 6.1, UI reference): pan/zoom tree from nodes.json grid, detail panel with Buy, free Respec, Reviv…_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `revive_pressed` | signal | Player chose Revive. |
| 6–7 | `menu_requested` | signal | The gear button was pressed (the game menu: Settings, Main Menu). |
| 8–9 | `rebirth_pressed` | signal | Player opened the Rebirth screen (offer or Rebirth Tree; Act 2). |
| 10–11 | `ascension_pressed` | signal | Player opened the Eternal Ascension screen (Endless). |
| 13–14 | `CELL` | const | Grid cell size in pixels at zoom 1. |
| 15–16 | `TILE` | const | Node tile size at zoom 1. |
| 17–18 | `VIEW_RECT` | const | Tree canvas rect on screen. |
| 19–23 | `BRANCH` | const | Branch colour and placeholder icon. |
| 25–29 | `BUY` | const | Tile looks (GDD 12.1, legend): every state has its own border, fill and marker. Can buy: bright border |
| 30–30 | `SHORT` | const |  |
| 31–31 | `MAXED` | const |  |
| 32–32 | `LOCKED` | const |  |
| 33–33 | `SELECTED` | const |  |
| 34–34 | `LEVEL` | const |  |
| 35–35 | `TILE_FILL` | const |  |
| 36–36 | `TILE_FILL_SHORT` | const |  |
| 37–37 | `MAXED_INK` | const |  |
| 38–39 | `PULSE_HZ` | const | Pulses per second of the glow on the tiles that can be bought, and the most level-bar segments drawn one by one. |
| 40–40 | `BAR_SEGMENTS_MAX` | const |  |
| 61–112 | `_ready()` | func | Builds the top bar, tree canvas, detail panel and dialogs. |
| 115–118 | `_exit_tree()` | func | Remembers the view (pan and zoom) for the next visit. |
| 121–168 | `_build_top_bar()` | func | Title, coin pills, Respec, Revive and the gear button of the game menu. |
| 171–188 | `_coin_pill(parent: Node, icon: String, col: Color)` | func | Inset pill with a coin icon; returns its value label. |
| 191–256 | `_make_tile(n: Dictionary)` | func | One node tile (button) with icon, level badge, name and requirement label. |
| 259–275 | `_draw_level_bar(bar: Control, id: String)` | func | Level bar of a tile: one gold segment per owned level (a plain share bar for long Nodes); drawn only while the |
| 278–290 | `look(id: String)` | func | What a tile looks like: "maxed", "buy" (the next level can be bought now), "short" (open, not enough coin), |
| 293–295 | `_sealed(id: String)` | func | True for a node sealed until the first Rebirth (no Act 1 spoilers). |
| 298–392 | `_refresh()` | func | Restyles every tile and the detail panel. |
| 395–402 | `_badge_box(col: Color, fill := Color("#121A31")` | func | Badge style: dark pill with a coloured border. |
| 405–421 | `_draw_links()` | func | Links between visible nodes; owned links take the branch colour. |
| 424–489 | `_build_detail()` | func | Right-hand detail panel: icon, branch, name, level, description, next costs, Buy, legend. |
| 492–538 | `_build_templates(v: VBoxContainer)` | func | Node Template block (GDD 6.1): five slot chips, Save Template and Load Template (respec + cheapest-first rebuy). |
| 541–551 | `_refresh_templates()` | func | Highlights the selected template slot; Load works only on a saved slot. |
| 554–571 | `_cost_row(parent: Node)` | func | Inset row "Next: Lv N ... Cost: X"; returns {panel, a, b}. |
| 574–584 | `_legend(parent: Node, key: String, fill: Color, border: Color, width: int)` | func | One legend entry: outlined square swatch and label. |
| 587–634 | `_update_detail()` | func | Fills the detail panel for the selected node. |
| 637–642 | `_on_tile(id: String)` | func | Selects a node on click (ignored after a drag). |
| 645–652 | `_on_tile_input(id: String, event: InputEvent)` | func | A double click on a node tile buys one level of it (the same purchase as the Buy button; ignored after a drag). |
| 655–660 | `_first_affordable()` | func | First node the player can buy now (default selection), else the Root. |
| 663–672 | `_view_input(event: InputEvent)` | func | Zoom with the wheel around the cursor. |
| 675–688 | `_input(event: InputEvent)` | func | Left-drag pans the tree; tracked globally so presses on node tiles still start a pan. |
| 691–698 | `_process(_delta: float)` | func | Refreshes the coin pills and pulses the glow of the tiles that can be bought. |

### game/scenes/ui/pause_menu.gd (117 satır)

_extends Control — The game menu (Esc; GDD 12.1). In a run it is the Pause overlay: Resume, Settings, Retreat, Main Menu. On the screens_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 6–7 | `settings_requested` | signal | Settings was chosen. |
| 8–9 | `quit_requested` | signal | Main Menu was chosen (a run resumes later from the start of its floor). |
| 10–11 | `closed` | signal | Back was chosen on the menu between runs. |
| 17–67 | `_ready()` | func | Dims the screen and builds the centred card. |
| 70–110 | `_row(v: VBoxContainer, text: String, icon: String, hint: String, style: String)` | func | One wide button: icon, text and a dim hint on the right (style "gold", "red" or plain). |
| 113–117 | `_unhandled_key_input(event: InputEvent)` | func | The pause key resumes a run (Esc is handled by main.gd). |

### game/scenes/ui/rebirth_screen.gd (428 satır)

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
| 71–136 | `_build_left()` | func | The left card for the current mode (offer, done, or a look from the Node Tree). |
| 139–159 | `_gain_box(big: String, small: String)` | func | Pink box with the Rebirth Coin icon, a big line and the coin multipliers. |
| 162–180 | `_info_box(title_key: String, body_key: String, col: Color, title_col: Color)` | func | Tinted Resets / Keeps box. |
| 183–193 | `_button(parent: Control, key: String, pink: bool)` | func | A big bottom button: pink (Rebirth) or plain. |
| 196–210 | `_style_pink(b: Button, radius: int)` | func | Pink button style (Rebirth, RC buys). |
| 213–219 | `_on_rebirth()` | func | Rebirth: profile resets and +RC (Profile.do_rebirth); the card turns to Continue and the tree to spending. |
| 224–251 | `_build_tree()` | func | Tree panel: title, path labels, connector layer, tiles laid out from the parent links, and the detail box. |
| 254–282 | `_layout()` | func | Tile centres: Root on top; each path's first node in its column, its children left/right below, their children |
| 285–315 | `_make_tile(n: Dictionary)` | func | One RC node tile: icon by path, cost badge while not owned. |
| 318–332 | `_draw_links()` | func | Elbow connectors from each parent down to its children. |
| 335–363 | `_build_detail()` | func | Detail box at the bottom: name, effect, state and the Buy button. |
| 366–398 | `_refresh()` | func | Tile looks, subtitle, connectors and the detail box. |
| 401–428 | `_update_detail()` | func | Name, effect, state line and Buy for the selected node. |

### game/scenes/ui/right_panel.gd (734 satır)

_extends Panel — Right purchase panel (GDD 12.2): the tab bar, Upgrade rows (Mouse, Vitality, Majimon Power, Passives),_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–6 | `MODES` | const | Buy modes: 1, 10, -1 = Max. |
| 7–10 | `LINES` | const | Fixed upgrade lines: line id, icon, icon tile colour, icon colour, detail key, multiplier function. |
| 12–14 | `TABS` | const | Tabs: label key, icon, key action. Tab 3 (Fusion) shows "???" and a lock until Elemental Fusion (Root) is bought. |
| 15–16 | `TAB_RECT` | const | The tab bar and the top of the pages under it (panel px). |
| 17–17 | `PAGE_TOP` | const |  |
| 18–19 | `PIP_EVERY` | const | Seconds between two checks of the tab pips. |
| 20–24 | `AUTO` | const | Auto strip: switch key, small label key, label key, tooltip key, node or rebirth node that unlocks it. |
| 26–27 | `ROW_BG` | const | Row background and the blue Evolve button colour. |
| 28–28 | `EVOLVE_BLUE` | const |  |
| 50–68 | `_ready()` | func | Builds the panel. |
| 71–81 | `_unhandled_key_input(event: InputEvent)` | func | Tab keys (default 1/2/3, rebindable) switch tabs (GDD 12.3); the Fusion tab stays locked in Act 1. |
| 84–129 | `_build_tabs()` | func | The tab bar: three wide segments (icon and name) in one inset strip. A tab switches on the press itself, glows on |
| 132–135 | `_select_tab(i: int)` | func | Switches tab when it is open. |
| 138–145 | `_tab_open(i: int)` | func | A tab can be opened: Upgrade always, MajiMon with the first class, Fusion with Elemental Fusion (Root). |
| 148–153 | `_majimon_open()` | func | The MajiMon tab opens with the first unlocked class (NajiMon comes with the Root). |
| 156–183 | `_style_tabs()` | func | Restyles tabs after a switch or an unlock. |
| 186–218 | `tab_waiting(i: int)` | func | True when a tab that is not shown has something to buy: an affordable upgrade level (Upgrade), an affordable unit |
| 221–235 | `_build_upgrade_page()` | func | Upgrade tab: x1/x10/Max and a scrolling list of rows. |
| 238–244 | `_scroll(pos: Vector2, sz: Vector2)` | func | A vertical scroll area without a visible horizontal bar. |
| 247–274 | `_sync_upgrade_rows()` | func | Rebuilds the Upgrade rows when the set of lines changes (classes join, passives open). |
| 277–282 | `_section(text: String)` | func | Small section heading inside a list. |
| 285–307 | `_build_modes()` | func | Segmented x1 / x10 / Max control. |
| 310–319 | `_icon_tile_shape(icon: String, tile_col: Color, icon_col: Color)` | func | Icon tile with a vector icon. |
| 322–332 | `_icon_tile_majimon(cid: String, sz := 42.0)` | func | Icon tile with the class's placeholder Majimon (Evolved look once it has stars). |
| 335–362 | `_make_row(line: String, tile: Control, title: String, detail_key: String, fn: String)` | func | One upgrade row: icon tile, name, level detail and the gold buy button. |
| 365–378 | `_gold_button(min_size: Vector2)` | func | Gold buy button with a MonCoin icon on its left. |
| 381–401 | `_build_majimon_page()` | func | MajiMon tab: army header and a card per unlocked class. |
| 404–418 | `_sync_cards()` | func | Rebuilds class cards when the unlocked set changes. |
| 421–482 | `_make_card(cid: String)` | func | One class card: icon, name, kit line, status, Evolve progress segments, Buy and Evolve buttons. |
| 485–497 | `_draw_segments(c: Control, cid: String)` | func | Evolve progress: one segment per required unit, filled by base units on the field. |
| 500–543 | `_refresh_card(cid: String)` | func | Refreshes one class card. |
| 546–560 | `_refresh_mode(b: Button, cid: String, has_volley: bool)` | func | Focus / Spread switch of a class card: Focus gold, Spread in the element colour; hidden before the first volley. |
| 563–594 | `_build_auto_strip()` | func | Realm Auto strip: three switch tiles at the bottom. |
| 597–604 | `_draw_switch(c: Control, key: String)` | func | Draws an on/off switch. |
| 607–613 | `_buy(line: String)` | func | Buys the current mode amount of a line. |
| 616–619 | `_flash(c: Control)` | func | Purchase feedback: the row or card just bought from lights up for a moment (only for the player's own clicks). |
| 622–632 | `_style_modes()` | func | Restyles the x1/x10/Max buttons after a mode change. |
| 635–662 | `_process(delta: float)` | func | Refreshes tabs, prices, levels, cards and switch states. |
| 665–696 | `_refresh_rows()` | func | Upgrade rows: level detail and the buy button for the current mode. |
| 699–722 | `_refresh_auto()` | func | Auto strip tiles: lock state, switch and tooltip. |
| 725–729 | `_unlocked(id: String)` | func | True when the node (or rebirth node) behind a switch is owned. |
| 732–734 | `_unlock_name_key(id: String)` | func | String key of the unlocking node's name. |

### game/scenes/ui/run_end_banner.gd (109 satır)

_extends Control — Run end banner (GDD 2.5): a short beat between the end of a run and what follows (Summary or a cutscene). A dark_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–6 | `finished` | signal | The pause is over (time ran out or the player skipped it). |
| 8–9 | `BAND_H` | const | Band height in px, and the height of the standing hero figure drawn in it. |
| 10–10 | `HERO_H` | const |  |
| 11–13 | `BAND_DELAY` | const | Seconds the ending is first watched in the world before the band opens over it; the band then replays the clip |
| 14–15 | `OPEN_S` | const | Seconds the band takes to open and the text to fade in. |
| 16–16 | `TEXT_IN_S` | const |  |
| 17–17 | `TITLE_SIZE` | const |  |
| 18–18 | `SUB_SIZE` | const |  |
| 19–22 | `COLORS` | const | Word colour per ending. |
| 31–33 | `kind_of(why: StringName)` | static func | Text key suffix and colour key of an ending: gate, crown and f999 are victories. |
| 36–39 | `_ready()` | func | Covers the whole screen so nothing under it is clicked during the pause. |
| 42–47 | `_process(delta: float)` | func | Counts the pause down and redraws. |
| 50–54 | `_gui_input(event: InputEvent)` | func | A click skips the pause (after a short guard, so the click that was meant for the fight does not). |
| 57–61 | `_unhandled_key_input(event: InputEvent)` | func | Any key skips the pause too. |
| 64–67 | `skip()` | func | Ends the pause early once the guard time has passed. |
| 70–75 | `_finish()` | func | Emits "finished" once. |
| 78–109 | `_draw()` | func | Dim, band, the hero's ending clip and the word with the floor under it. |

### game/scenes/ui/settings_screen.gd (289 satır)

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
| 261–275 | `_key_row(parent: Node, waiting: bool)` | func | Inset row for one key binding (gold-tinted while it waits for a key); returns the row with its HBox. |
| 278–289 | `_input(event: InputEvent)` | func | While a row waits, the next key press is bound to it (Esc cancels); nothing else sees that press. |

### game/scenes/ui/summary.gd (153 satır)

_extends Control — Run Summary (GDD 2.5, UI reference): stat tiles, coins earned, hint chips; Upgrade (Node Tree) or Revive._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `revive_pressed` | signal | Player chose Revive. |
| 6–7 | `upgrade_pressed` | signal | Player chose Upgrade (open the Node Tree). |
| 10–79 | `_ready()` | func | Builds the summary from RunManager.run. |
| 82–96 | `_tile(parent: Node, key: String, value: String, hot: bool)` | func | Big stat tile; the first one is highlighted. |
| 99–118 | `_coin_row(parent: Node, icon: String, key: String, value: String, col: Color)` | func | Inset row: coin icon, label, gain on the right. |
| 121–135 | `_button(parent: Node, key: String, icon: String, gold: bool)` | func | Wide action button with an icon. |
| 138–144 | `_affordable_nodes()` | func | Number of Nodes the player can buy right now (encourages the Upgrade path, GDD 2.5). |
| 147–153 | `_unhandled_key_input(event: InputEvent)` | func | The Revive key (default R) = quick Revive on the Summary (GDD 12.3 shortcut). |

### game/scripts/combat/army.gd (496 satır)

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
| 324–381 | `_attack(f: Dictionary, pool: Array[Dictionary], cs: CombatSim, skill: bool, power := 1.0)` | func | One attack or skill: primary takes full damage, extra targets (nearest to the primary) take sec (skills: full). |
| 384–395 | `_kinetic_burst(src: Dictionary, cs: CombatSim, raw: float)` | func | Kinetic Burst: a Naji crit sends a ripple around its target (damage share of the hit, small knockback). |
| 398–409 | `volley_shares(pool: Array[Dictionary], bolts: int, spread: bool)` | static func | Primary damage shares [enemy, weight]: Focus (or a single bolt) puts it all on the nearest enemy; Spread deals the |
| 412–416 | `_on_hit(f: Dictionary, e: Dictionary, cs: CombatSim, dps: float, primary: bool, share := 1.0)` | func | Hit effects of the form's elements (GDD 3.8; a Fusion applies both, GDD 4.5). dps: the form's hit DPS on this |
| 419–466 | `_element_hit(f: Dictionary, el: String, e: Dictionary, cs: CombatSim, dps: float, primary: bool, share: float)` | func | One element's hit effect. Control on hit (Knockback, Soak, Root) triggers with chance = the element's cc, its |
| 469–473 | `_on_skill(f: Dictionary, targets: Array[Dictionary], cs: CombatSim, base: float)` | func | Skill side effects: Earth stuns, Air pulls toward the primary target (Astral Storm: icicles on everyone in the vortex). |
| 476–496 | `_element_skill(f: Dictionary, el: String, targets: Array[Dictionary], cs: CombatSim, base: float)` | func | One element's skill side effect. |

### game/scripts/combat/boss_ai.gd (230 satır)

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
| 173–178 | `projectile_near(center: Vector2, radius: float)` | func | True when a projectile is inside a circle (a single-target Mouse strike aims at it instead of the body behind it). |
| 181–193 | `mouse_hit(center: Vector2, radius: float, dmg: float)` | func | A Mouse strike shoots down projectiles inside its circle (GDD 3.4); returns the positions of those destroyed. |
| 196–197 | `PROJECTILE_RADIUS` | const | Projectile body radius for Mouse hits and drawing. |
| 200–210 | `_phase_check()` | func | Milestone Phase 2 at phase_hp: faster attacks and shorter cooldowns (GDD 3.4). |
| 213–222 | `_regen(dt: float)` | func | Regeneration kit: heals regen_pct of Max HP per second unless Marked or Poisoned (GDD 3.4). |
| 225–230 | `poisoned(e: Dictionary)` | static func | True when an Earth form's Poison is on the enemy. |

### game/scripts/combat/combat_sim.gd (436 satır)

_class_name CombatSim · extends RefCounted — Logic-only battlefield: enemy records, spawning, movement, hits, status effects and enemy attacks (no nodes, no drawing…_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–6 | `HERO_POS` | const | Hero position in world pixels (GDD 13.1 scene layout; visual constant). |
| 7–8 | `LANE_SPREAD` | const | Vertical spread of enemy lanes around the hero line (world px). |
| 9–10 | `LANE_BASE_SIDE` | const | Lanes on each side of the hero line that fit the view without pulling the camera back (GDD 13.1). |
| 11–12 | `LANE_MAX_SIDE` | const | Most lanes on each side of the hero line; a larger crowd shares lanes. |
| 13–14 | `SWARM_OFFSET` | const | Swarm members stop this much apart inside their group (world px). |
| 15–17 | `SWARM_GAP` | const | Members of one Swarm slot start this far apart along the approach (world px); each also takes its own lane, so |
| 18–19 | `PICK_SLACK` | const | Slack around a body for the single-target Mouse pick, as a share of its hit radius. |
| 20–21 | `PICK_SIZE_BIAS` | const | Single-target pick: how much a body's size counts against it (share of its hit radius added to the distance). |
| 22–23 | `AREA_BODY` | const | Share of a body's hit radius that an area strike may reach beyond its own circle. |
| 24–26 | `LANE_ARC` | const | Outer lanes stand this much further from the hero per lane (world px, display only), so a crowd closes in as an |
| 27–28 | `RANK_GAP` | const | A body that shares a lane with earlier ones stops this much further back per rank, up to RANK_MAX ranks. |
| 29–29 | `RANK_MAX` | const |  |
| 34–40 | `STATUS` | const | Status fields every enemy record carries (GDD 3.8); timers count down in seconds. |
| 42–43 | `WHOLE_LIMIT` | const | Above this size a value is left as it is (the display shortens it; the integer rule matters for small numbers). |
| 62–66 | `clear()` | func | Removes every enemy and resets the segment clock. |
| 69–99 | `add_wave(F: int, w: int, density: int, speed_mult: float, spawn_at: float, harmless: bool, asc: int = 0)` | func | Adds wave w of floor F (slot i spawns at spawn_at + i * slot_stagger_s). |
| 102–115 | `add_boss(F: int, speed_mult: float, asc: int = 0)` | func | Adds the floor boss and its region kit (BossAI). |
| 118–132 | `add_summons(boss: Dictionary, count: int, hp: float, role: String, F: int, asc: int)` | func | Royal Summons: role-r adds at the boss with hp each; they drop no coins and leave when the boss falls (GDD 3.4). |
| 135–137 | `dismiss_adds()` | func | Removes summoned adds (the boss fell) without coins. |
| 140–145 | `pos_of(e: Dictionary)` | static func | World position of an enemy record (the approach is stretched by far_stretch, outer lanes stand back by LANE_ARC). |
| 148–150 | `hit_radius(e: Dictionary)` | static func | Mouse hit radius of an enemy in world px: half its sprite height, fixed per role (it does not depend on the art file). |
| 153–158 | `holds(e: Dictionary)` | func | True while this enemy record is still on the field. |
| 161–174 | `pick(point: Vector2)` | func | The enemy under a point (single-target Mouse strike, GDD 3.7): among the bodies that contain the point, the one |
| 177–182 | `lane_extent()` | func | Largest lane offset (in lanes) of the enemies on the field or waiting to spawn; the camera frames this (GDD 13.1). |
| 185–202 | `advance(dt: float)` | func | Advances time: fast-spawn rule, then movement toward the stop distance (slow, root and stun apply). |
| 205–212 | `active()` | func | Spawned enemies sorted by distance to the hero (primary target first). |
| 215–226 | `hit(e: Dictionary, raw: float, primary: bool = true, majimon := false, crit := false)` | func | Applies already-multiplied damage to one enemy (GDD 3.7 order): resistance minus Shred, then Mark, then conditional |
| 229–234 | `whole(x: float)` | static func | Whole-number hit or coin drop (integer rule, GDD 3.9): weighted rounding keeps the expected value, so 5.4 is |
| 237–244 | `_dot_damage(e: Dictionary, d: float)` | func | Takes whole points of damage-over-time from an enemy; the fraction waits in its accumulator. |
| 247–250 | `effective_resist(e: Dictionary)` | static func | Resistance after Armor Shred (never below 0). |
| 253–264 | `cond_mult(e: Dictionary, majimon: bool)` | func | Conditional card multipliers on one enemy (GDD 3.7 step 4): low HP, slowed, armor broken, rooted; frenzy/overheal. |
| 267–273 | `in_radius(center: Vector2, radius: float)` | func | Active enemies whose body reaches into a circle (area Mouse strike). |
| 276–293 | `control(e: Dictionary, kind: String, amount: float)` | func | Applies a crowd-control effect; bosses get the Stagger rule (short duration, then immunity; GDD 3.4). |
| 296–340 | `status_tick(dt: float)` | func | DoT ticks and status timers (GDD 15.4 step 6). Execute is checked on every living normal enemy. |
| 343–355 | `_poison_wave(src: Dictionary)` | func | Tremor Echo: copies an enemy's Poison stacks to enemies within poison_wave_radius_px. |
| 358–375 | `spread_burn(dead: Dictionary, n: int)` | func | Wildfire Spread: a burning enemy that died passes its Burn to the n nearest living enemies. |
| 378–388 | `take_dead()` | func | Removes and returns dead enemies. |
| 391–416 | `enemy_attacks(dt: float, rage: float, dr: float, ranged_mult: float)` | func | Total damage enemies deal to the hero this tick (attack timers fire once per interval; stun stops them). |
| 419–424 | `total_hp()` | func | Sum of current HP of every enemy (Blitz overrun check). |
| 427–429 | `lane_count(n: int)` | static func | Lanes in use for n bodies on the field: one each, up to LANE_MAX_SIDE on both sides of the hero line. |
| 432–436 | `lane_y(j: int, lanes: int)` | static func | Lane y of body j when `lanes` lanes are in use: the hero line first, then alternating up and down (0, -1, 1, -2, ...). |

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

### game/scripts/systems/atmosphere.gd (142 satır)

_class_name Atmosphere · extends RefCounted — Atmosphere particles of a region (display only, GDD 13.1): small sprites from res://art/fx that drift across the_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 6–10 | `REGION_KINDS` | const | Particle set of each region, by region index 1-20 (regions.json order). Only things that would really drift in the |
| 12–43 | `KINDS` | const | Particle sets: sprite ids (res://art/fx/<id>.png, picked evenly), count at Full VFX, drift in world px per second |
| 45–47 | `GLOW` | const | Sprites that glow: they pulse and do not spin. |
| 48–50 | `RISING` | const | Sprites that rise instead of falling (heat and light go up). |
| 51–52 | `UPRIGHT` | const | Sprites drawn as they are, never turned (drawn upright or along the fall). |
| 53–54 | `NEAR_SHARE` | const | Share of the particles in the near layer (over the bodies); the rest is far (behind them, smaller and fainter). |
| 55–55 | `FAR_SCALE` | const |  |
| 56–56 | `FAR_ALPHA` | const |  |
| 57–57 | `NEAR_SCALE` | const |  |
| 58–59 | `MARGIN` | const | Particles leave and re-enter this far outside the view (share of the view), so they never pop at an edge. |
| 60–61 | `VFX_COUNT` | const | Count multiplier by VFX setting (Minimal, Balanced, Full). |
| 62–62 | `SWAY_RATE` | const |  |
| 63–63 | `PULSE_RATE` | const |  |
| 71–73 | `kind_of(region: int)` | static func | Particle set of a region index (1-20; "" outside the table). |
| 76–104 | `set_region(region: int, vfx: int)` | func | Switches to the set of a region and VFX level; the particles are rebuilt only when one of them changed. |
| 107–118 | `tick(delta: float, scroll_dx: float, view_size: Vector2)` | func | Moves the particles: their own drift plus the ground that slid left by `scroll_dx` world px; they wrap around |
| 121–142 | `draw(ci: CanvasItem, view: Rect2, near: bool)` | func | Draws one layer (near or far) into the view rectangle of a CanvasItem; leaves its transform reset. |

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

### game/scripts/systems/formulas.gd (346 satır)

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
| 321–325 | `gate_floor(rebirths: int)` | static func | Next Rebirth step: the floor whose boss gives one Rebirth right (100 + 10 R). Only the first one (F100, the end of |
| 328–334 | `max_floor(rebirths: int, crown: bool)` | static func | Highest reachable floor: the end of Act 1 until the first Rebirth, then the end of Act 2, F999 with the Crown. |
| 337–346 | `rebirth_rights(rebirths: int, record_boss: int)` | static func | Rebirth rights waiting (GDD 7.1): Rebirth step bosses (F100, F110 ... F190) killed in this cycle minus the Rebirths |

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

### game/scripts/systems/hero_anim.gd (96 satır)

_class_name HeroAnim · extends RefCounted — Picks the hero's animation clip (display only, GDD 13): a looping base clip chosen by the walking pace, short_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 6–7 | `WALK_PACE` | const | Walking pace (world px per second) above which the base clip is "walk", then "run". |
| 8–8 | `RUN_PACE` | const |  |
| 9–10 | `HURT_GAP` | const | Seconds before a second "hurt" clip may play (the hit flash still shows every hit). |
| 11–13 | `CAST_FROM` | const | First frame played of a clip that opens on the standing pose: the cast skips its wind-up because the spell has |
| 14–14 | `HURT_FROM` | const |  |
| 25–38 | `tick(delta: float, pace: float)` | func | Advances the clips and picks the base clip from the walking pace. |
| 41–45 | `cast()` | func | A Mouse spell left the hand. |
| 48–54 | `hurt()` | func | The hero took a hit; returns true when the hurt clip started (casting and the cooldown keep it away). |
| 57–61 | `play_intro(kind: StringName)` | func | Revive: plays the intro clip ("revive" or "get_up") once before the first wave. |
| 64–68 | `end(reason: StringName)` | func | The run ended: plays the clip of that ending and keeps it. |
| 71–73 | `clip()` | func | Clip shown right now. |
| 76–78 | `time()` | func | Seconds into the clip shown right now. |
| 81–90 | `end_clip(reason: StringName)` | static func | Clip of a run ending: death, exhausted (one knee), retreat (magic exit); cap, gate, crown and f999 are victories. |
| 93–96 | `_play(name: String, from: int)` | func | Starts a one-shot clip at a frame. |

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

### game/scripts/systems/unit_anim.gd (110 satır)

_class_name UnitAnim · extends RefCounted — Animation clips of army forms, LunaMon and monsters (display only, GDD 13.2). An army form keeps a small state: a_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 7–8 | `SHOT_FROM` | const | First frame of a one-shot clip (frame 0 is the standing pose, and the shot has already left). |
| 9–10 | `RESTART_AFTER` | const | Share of an attack clip that must have played before the next attack may restart it (fast attackers do not stutter). |
| 11–12 | `HIT_AT` | const | Share of a monster's attack clip at which its hit lands. |
| 13–14 | `ATTACK_SHARE` | const | A monster's attack clip takes at most this share of its attack interval (fast attackers play it faster). |
| 25–29 | `_init(unit_kind: String, unit_id: String)` | func | An animation state for the unit res://art/<kind>/<id>.png. |
| 32–43 | `tick(delta: float, pace: float)` | func | Advances the clips and picks the base clip from the hero's walking pace (the army walks and runs with the hero). |
| 46–57 | `play(clip: String)` | func | Starts a one-shot clip ("attack" or "skill"); returns true when it started. A skill plays out before an attack |
| 60–62 | `clip()` | func | Clip shown right now. |
| 65–73 | `frame()` | func | Frame of the clip shown right now. |
| 76–110 | `enemy_pose(e: Dictionary, enemy_id: String, clock: float, skill_t := -1.0)` | static func | Pose of a monster from its combat record: [clip, frame], or ["", 0] when it has no sheet (the still sprite is |

### game/scripts/systems/visuals.gd (546 satır)

_class_name Visuals · extends RefCounted — World visuals (GDD 13): the sprite from res://art if the file exists, else a coloured placeholder shape; sizes do not a…_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–9 | `ELEMENT_COLORS` | const | Element colours for placeholders (UI palette family, TECHNICAL 4.11). |
| 11–14 | `ROLE_SHAPES` | const | Placeholder shape and half-size per enemy role (front square, tank big square, back triangle, swarm small circle). |
| 16–17 | `HERO_COLOR` | const | Hero colour (UI gold). |
| 18–19 | `HP_COLOR` | const | HP bar colour. |
| 20–21 | `STRIKE_COLOR` | const | Mouse strike ring colour. |
| 22–23 | `CURSOR_TIP` | const | Hot spot of the mouse cursor art (art/ui/cursor.png): the arrow tip, in art pixels. |
| 24–25 | `SPELL_COLOR` | const | Mouse spell colours (the hero's blue-violet flame): glow / trail and bright core. |
| 26–26 | `SPELL_CORE` | const |  |
| 27–28 | `CHILL_COLOR` | const | Chilling Field zone colour. |
| 29–33 | `CARD_FX` | const | Card mechanic rings (EventBus.card_effect kind -> [colour, default radius px]). |
| 35–36 | `SHIELD_COLOR` | const | Armor Stance shield ring. |
| 37–38 | `BREATH_COLOR` | const | Flame Breath cone. |
| 39–40 | `PROJECTILE_COLOR` | const | Boss projectiles (shoot them down with the Mouse). |
| 41–42 | `FIELD_SIZE` | const | Realm field on the 1280x720 UI: left of the 380 px right panel; the world fills all of it (UI reference). |
| 43–45 | `WORLD_SCALE` | const | World pixel scale in the field. One knob: 900/640 fills the field with a 640x512 world; 2.0 gives sharp |
| 46–47 | `COMBAT_BAND_H` | const | Height of the combat lane band in world px (CombatSim coordinates); centred vertically in the world view. |
| 48–50 | `RENDER_SCALE` | const | Supersampling of the world SubViewport: it renders RENDER_SCALE pixels per world px so the detailed sprites stay |
| 51–54 | `SPRITE_H` | const | Drawn height of a sprite in world px by kind (GDD 13.1); the art itself is larger and is scaled down. |
| 56–61 | `HERO_ANIMS` | const | Hero animation clips (res://art/hero/anim/<clip>.png: square cells in a row, made by tools/art_import.py): |
| 63–65 | `HERO_CELL` | const | Cell side of a hero animation sheet in art px, and the height of the standing figure inside a cell (the cell |
| 66–66 | `HERO_FIGURE_H` | const |  |
| 67–70 | `UNIT_CLIP_S` | const | Unit animation clips (Majimon forms, LunaMon and monsters; GDD 13.2): seconds one pass of a clip takes. Sheets are |
| 71–73 | `UNIT_CELL` | const | Cell side of a unit sheet in art px, the gap under the figure's feet and the longest side a figure may have in a |
| 74–74 | `UNIT_FOOT` | const |  |
| 75–75 | `UNIT_FIT` | const |  |
| 76–77 | `SPRITE_MAX_ASPECT` | const | A sprite may be this much wider than its height before it is scaled by width instead. |
| 78–79 | `MAP_SCALE` | const | World px per art px of the region layers (ground, top strip, front strip); with RENDER_SCALE it gives whole pixels. |
| 80–82 | `MAP_FRONT_TOP` | const | World-view y of the front strip's top row: just under the lowest army row, so the strip never covers a sprite |
| 85–87 | `world_view_size()` | static func | World SubViewport size in world pixels for the current scale. |
| 90–92 | `world_origin()` | static func | Offset from world-view pixels to CombatSim coordinates (combat band centred vertically). |
| 97–102 | `texture(kind: String, id: String)` | static func | Texture for res://art/<kind>/<id>.png, or null when no art exists yet. |
| 105–108 | `FX_HIT_SCALE` | const | World px per art px of an effect (res://art/vfx, made by tools/art_import.py vfx): a hit on a monster and a skill |
| 109–109 | `FX_SKILL_SCALE` | const |  |
| 110–110 | `FX_STEP` | const |  |
| 115–127 | `fx_spec(key: String)` | static func | Sheet record of an effect ("fire_hit", "air_skill"): {frames, w, h, px, py (pivot), fps, ground}; empty when the |
| 130–132 | `fx_scale(skill: bool, evolved: bool, on_boss: bool)` | static func | Drawn scale of an effect: by kind, larger for an Evolved or Fusion form and for a hit on a Boss. |
| 135–137 | `fx_key(cid: String, skill: bool)` | static func | Effect key of a class's basic hit or skill ("water", true -> "water_skill"). |
| 140–143 | `fx_life(key: String)` | static func | Seconds an effect plays (0 when the art is missing). |
| 146–158 | `draw_fx(ci: CanvasItem, key: String, t: float, p: Vector2, scale: float)` | static func | Draws the frame of an effect t seconds in, its pivot at p (world px), scale world px per art px. False when the |
| 161–173 | `slug(display_name: String)` | static func | File name of a display name: "Timber Wolf" -> "timber_wolf" (tools/art_import.py uses the same rule). |
| 179–188 | `enemy_id(F: int, role: String)` | static func | Art id of the monster that plays a role in the region of floor F (regions.json monsters), "" when there is none. |
| 191–196 | `region_enemy_ids(F: int)` | static func | Art ids of every monster of the region of floor F. |
| 199–202 | `enemy_texture(F: int, role: String)` | static func | Sprite of the monster that plays a role in the region of floor F, or null. |
| 205–207 | `form_id(cid: String, evo: bool)` | static func | Art id of a base class or its Evolved form ("fire", "fire_evo"). |
| 210–214 | `form_texture(cid: String, evo: bool, fusion := false)` | static func | Sprite of an army form: base class, Evolved form or Fusion recipe ("a+b"), or null. |
| 217–220 | `region_layer(F: int, layer: String)` | static func | The three layers of a region (GDD 13.1): "ground" (tiles both ways), "top" (scenery strip) and "front" (foreground |
| 226–233 | `card_layout(card_id: String)` | static func | Text boxes of a card picture as fractions of it: {"rarity", "name", "desc"} -> [x, y, w, h] (res://art/cards/ |
| 236–243 | `draw_art(ci: CanvasItem, kind: String, id: String, p: Vector2, h: float)` | static func | Draws the sprite res://art/<kind>/<id>.png centred at p with height h and returns true, or returns false when it |
| 246–252 | `sprite_size(tex: Texture2D, h: float)` | static func | Size a sprite is drawn at for the height h (width capped by SPRITE_MAX_ASPECT). |
| 255–262 | `draw_sprite(ci: CanvasItem, tex: Texture2D, p: Vector2, h: float, tint := Color.WHITE)` | static func | Draws a sprite centred at p with the given height in the caller's units (width capped by SPRITE_MAX_ASPECT); |
| 265–267 | `SHADOW_COLOR` | const | Ground shadow under every body (GDD 13.1): colour, width as a share of the body width, height as a share of the |
| 268–268 | `SHADOW_WIDTH` | const |  |
| 269–269 | `SHADOW_FLAT` | const |  |
| 270–270 | `SHADOW_SINK` | const |  |
| 271–271 | `SHADOW_POINTS` | const |  |
| 274–285 | `draw_shadow(ci: CanvasItem, foot: Vector2, body_w: float)` | static func | Draws a soft flat ellipse on the ground for a body whose feet are at `foot` and whose drawn width is `body_w` |
| 288–291 | `hero_frames(clip: String)` | static func | Frames in a hero animation clip (0 = no sheet, the still sprite is drawn instead). |
| 294–296 | `hero_clip_fps(clip: String)` | static func | Frames per second of a hero animation clip. |
| 299–301 | `hero_clip_length(clip: String)` | static func | Seconds a hero animation clip takes to play once. |
| 304–312 | `hero_frame(clip: String, t: float, n: int)` | static func | Frame shown `t` seconds into a clip of `n` frames: a looping clip wraps to its loop frame, the others hold the last. |
| 315–326 | `draw_hero(ci: CanvasItem, clip: String, t: float, p: Vector2, h: float, tint := Color.WHITE)` | static func | Draws the hero's animation frame with the standing figure `h` world px tall, centred on p (the same point and size |
| 335–358 | `unit_sheet(kind: String, id: String, clip: String)` | static func | Animation sheet of a unit clip, or null: the clip does not exist, or the sheet is still loading. Sheets load in the |
| 361–372 | `drop_unit_sheets(kind: String, keep: Array[String])` | static func | Forgets the loaded unit sheets of a kind, except those of the ids to keep (the monsters of a region left behind |
| 375–378 | `unit_frames(kind: String, id: String, clip: String)` | static func | Frames in a unit clip (0 = no sheet yet: the still sprite is drawn instead). |
| 381–384 | `unit_frame(clip: String, t: float, n: int, loop: bool)` | static func | Frame shown `t` seconds into a unit clip of `n` frames: a loop wraps, a one-shot holds its last frame. |
| 387–407 | `draw_unit` | static func | Draws one frame of a unit clip so that the standing figure is `h` world px tall and centred on p: the same point |
| 410–412 | `body_radius(role: String)` | static func | Placeholder body radius of a role (also used for mouse hit tolerance). |
| 415–417 | `element_color(el: String)` | static func | Colour of an element id. |
| 420–421 | `ETERNAL_TINT` | const | Tint the "Eternal" palette mixes into Endless regions (GDD 8.1). |
| 424–429 | `region_color(F: int)` | static func | Region colour of a floor: its element, shifted toward the Eternal palette on Endless floors (F201+). |
| 432–433 | `LUNAMON_COLOR` | const | LunaMon's warm light (GDD 13.2). |
| 434–435 | `LUNAMON_OFFSET` | const | LunaMon floats at the hero's shoulder (world px offset from the hero). |
| 436–437 | `LUNAMON_HEEL` | const | With its sprite LunaMon stands at the hero's heel instead (world px offset from the hero). |
| 440–452 | `draw_lunamon(ci: CanvasItem, hero: Vector2, clock: float)` | static func | Draws LunaMon, the hero's non-combat companion (GDD 3.1, 13.2): its sprite if the file exists, else a small |
| 455–476 | `draw_shape(ci: CanvasItem, role: String, p: Vector2, col: Color)` | static func | Draws one role shape centred at p on a CanvasItem. |
| 479–483 | `stack_tier(n: int)` | static func | Stack tier of a base form with n units (GDD 4.2): 0 single bolt, 1 volley (x3), 2 big bolts with trail (x6). |
| 486–505 | `draw_majimon(ci: CanvasItem, cid: String, evo: bool, p: Vector2, scale := 1.0)` | static func | Draws a Majimon icon centred at p: its sprite, or the placeholder (colour = element, a rounded body with eyes; |
| 508–510 | `class_color(cid: String)` | static func | Colour of a class's element. |
| 513–546 | `draw_fusion(ci: CanvasItem, fid: String, p: Vector2, scale := 1.0)` | static func | Draws a Fusion icon centred at p: its sprite, or the placeholder (GDD 4.5: a larger body split into its two |

### game/tests/run_tests.gd (2705 satır)

_extends Node — Headless test scene: Formulas vectors, NumberFormat, run loop, army and combat scenarios. Exit code 0 = all passed._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `VECTORS` | const | Generated by tools/export_json.py from tools/sim.py. |
| 6–15 | `INT_ARG_FNS` | const | Arguments that are floors, levels or counts and must be passed as int. |
| 17–18 | `SCENARIO_SEEDS` | const | Seeds per combat scenario (test 7): the Godot average over all of them is compared with the sim. |
| 19–21 | `SCENARIO_RELOAD_S` | const | Majimon reload time between scenario waves. sim.fight has no wave gap (its skills are an average flow), so the |
| 22–25 | `FORMAT_CASES` | const | Number format examples from GDD 14.4. |
| 32–53 | `_ready()` | func | Runs every suite, prints a summary and quits with the result code. |
| 56–179 | `_run_anims()` | func | GDD 13.2: Majimon forms, LunaMon and the Act 1 monsters are animated. Every sheet exists, an army form picks its |
| 182–240 | `_run_tree()` | func | GDD 12.1: a Node tile looks different when it can be bought, when the coin is short, when it is maxed, when it is |
| 243–327 | `_run_vfx()` | func | GDD 13.1: every class has a hit and a skill effect sheet; an attack tells the view which monster it struck and the |
| 330–337 | `_buttons_in(n: Node)` | func | Every Button under a node, in tree order. |
| 340–345 | `_button_with(n: Node, text: String)` | func | The Button under a node that shows a text, or null. |
| 348–485 | `_run_menus()` | func | GDD 12.1-12.3: Esc opens the game menu (Pause in a run, the menu card between runs), the Node Tree has the gear |
| 488–515 | `_run_vectors()` | func | Calls every Formulas function listed in the vector file and compares with tolerance. |
| 518–525 | `_run_format()` | func | Checks NumberFormat against the documented examples. |
| 528–552 | `_run_loop()` | func | Plays one run from F1 with auto-strike and auto-spend until death (step 2 loop). |
| 555–564 | `_step_until(pred: Callable, max_steps: int)` | func | Steps the run until a predicate holds or the step budget runs out; returns true if the predicate held. |
| 567–604 | `_run_first_run()` | func | GDD 15.6-B #1 (Balance v3): the first run is a normal run with 20 Stamina; it ends "exhausted" after about 20 s, |
| 607–692 | `_run_stamina()` | func | GDD 2.6: Stamina drains by region rate in waves, gaps and transitions; not in Blitz or Boss fights; a Boss kill and |
| 695–697 | `_whole(x: float)` | func | True when x is a whole number. |
| 700–703 | `BOT_MC_ORDER` | const | Order in which the playtest bot spends MutateCoin and Rebirth Coin (the simulator's player uses the same order). |
| 704–707 | `BOT_RC_ORDER` | const |  |
| 710–837 | `_run_playtest()` | func | Bot playthrough in the real game loop (developer report, never part of the default run): |
| 840–847 | `_purchase_count(run: RunState)` | func | Purchases made in a run so far: Upgrade levels plus units bought (the playtest bot's activity counter). |
| 850–895 | `_playtest_buy_nodes(policy: String, rng: RandomNumberGenerator)` | func | Spends Rebirth Coin, MutateCoin and NodeCoin by the bot's policy (cheapest, random, no_stamina, no_build); returns |
| 898–943 | `_run_soft_cap()` | func | GDD 5.2 soft cap: Upgrade levels above the cap stay buyable at a surcharge, so MonCoin always has a use. |
| 946–998 | `_run_integers()` | func | GDD 3.9 integer rule: enemy HP, hero HP, Stamina maximum, hits, coins and prices are whole numbers. |
| 1001–1041 | `_run_climb()` | func | GDD 15.6-B #3: Record Boss F50, Blitz Path 0: F1-30 Blitz (harmless), F31-50 Cruise, 5 Boss Passes, 5 card rights. |
| 1044–1064 | `_run_blitz_guard()` | func | GDD 15.6-B #3 (guard): a Blitz floor not cleared in blitz_guard_s sends its leftovers as harmful waves. |
| 1067–1136 | `_run_army()` | func | GDD 4.2-4.4 / 5.4: unit prices and cap, Evolve rules, passives, auto-spend order and automation gating. |
| 1139–1169 | `_run_backline()` | func | GDD 3.1: Majimon skip the back row while a front enemy is up; Backline Focus classes aim at it first. |
| 1172–1222 | `_run_volley()` | func | Focus / Spread volley (GDD 4.2): shares always sum to 1; Focus hits one enemy, Spread splits over the nearest, |
| 1225–1301 | `_run_boss()` | func | Boss kit (GDD 3.4): the damage budget keeps the average boss DPS, Phase 2, regen, Armor Stance, summons, projectiles. |
| 1304–1409 | `_run_cards()` | func | GDD 15.6-B #8: 10 000 offers from one seed - first-slot rarity within 1% of its weight share, no duplicate and no |
| 1412–1536 | `_run_mouse()` | func | Mouse strike (GDD 3.7): single target until the first area bonus, the short click buffer, the spell's flight, the |
| 1539–1547 | `_click(button := MOUSE_BUTTON_LEFT, pressed := true)` | func | Atmosphere particles and ground shadows (GDD 13.1): every region has a particle set whose sprites exist; the VFX |
| 1550–1604 | `_run_toasts()` | func | Toasts close on a click (user decision): the shared helper, the achievement toast queue and the two HUD notices. |
| 1607–1663 | `_run_atmosphere()` | func |  |
| 1666–1774 | `_run_hero()` | func | Hero animation (GDD 13) and the two short beats around a run (GDD 2.5): every clip has its sheet; the clip follows |
| 1777–1786 | `_dummy(cs: CombatSim, dist: float, hp: float, y := 0.0)` | func | A plain test enemy (status fields included) at a distance from the hero and a lane offset. |
| 1789–1899 | `_run_card_fx()` | func | Card mechanics (GDD 9.5): conditional damage, Chilling Field, Permafrost, Tremor Echo, Wildfire, Magma Tempest, |
| 1902–1970 | `_run_scenarios()` | func | GDD 15.6-B #7: fixed armies at F30/F60/F100 - Army.expected equals sim.compute_power (1e-9); |
| 1973–2015 | `_run_power()` | func | Act 2 power vectors (GDD 4.5, 7.3): Fusion forms, Star Resonance, Fusion Overdrive, Passive Mastery, advantage once, |
| 2018–2138 | `_run_fusion()` | func | GDD 4.5 / 5.4: Fusion Table (stars, unit power, fee, Collection), weighted stars, auto order, Reserve, Excluded |
| 2141–2263 | `_run_rebirth()` | func | GDD 7.1-7.4: gate and Rebirth resets, RC tree rules, Remembered Path, Mutate Abundance, Keep Merge, Eternal Power, |
| 2266–2271 | `_kill_boss(F: int)` | func | Kills the boss of floor F at once (dev jump, enemies cleared, reward order of a real kill). |
| 2274–2402 | `_run_endless()` | func | GDD 8 + test 6 (15.6-B): R10 gate -> F200 -> Crown; Endless RC thresholds paid once; Ascension charges, band and |
| 2405–2458 | `_run_achievements()` | func | GDD 14.6 / 21.6: every achievement condition is valid; each unlocks once when its condition holds; Steam is off |
| 2461–2495 | `_run_perf()` | func | GDD 14.1 / 19 (F200+ stress): one combat step with 100+ enemies, a full Endless army and every card hook stays well |
| 2498–2500 | `_disk(d: Dictionary)` | func | A save document after a trip through JSON text (as on disk). |
| 2503–2558 | `_run_save()` | func | GDD 14.3: profile round trip at full precision, atomic write with .bak fallback, migration, templates, hints. |
| 2561–2618 | `_run_resume()` | func | GDD 15.6-B test 9: leave with an offer open -> same offer and rights after loading; leave mid-floor -> the floor |
| 2621–2655 | `_fight_waves(r: RunState, count: int)` | func | Plays waves 0..count-1 (w = k mod 10) at full HP with the wave gap reload before each; returns [time sum, |
| 2658–2691 | `_run_settings()` | func | GDD 12.3 Settings: key rebinding (duplicate key moves, Esc refused, reset), scientific numbers, settings merge, |
| 2694–2699 | `_check(ok: bool, name: String)` | func | Counts one named assertion. |
| 2702–2705 | `_err(msg: String)` | func | Records and prints one failure. |

### game/tests/run_tests.tscn (6 satır)

_kök: RunTests (Node) · 1 node · script: res://tests/run_tests.gd_

### game/ui/ui_icon.gd (151 satır)

_class_name UiIcon · extends Control — Small vector icon drawn in code (placeholder until icon art exists); kind picks the glyph._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 11–19 | `make(k: String, col: Color, s: float = 20.0)` | static func | Creates an icon of a kind, colour and size. |
| 22–141 | `_draw()` | func | Draws the glyph inside the control rect. |
| 144–146 | `_poly(pts: Array, col: Color)` | func | Filled polygon in the icon colour. |
| 149–151 | `_line(pts: Array, w: float)` | func | Open polyline in the icon colour. |

### game/ui/theme/ui_theme.gd (239 satır)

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
| 210–222 | `gear_button(side: float)` | static func | The square gear button that opens the game menu (Settings, Main Menu); the tooltip names the key. |
| 225–239 | `click_to_close(card: Control, close: Callable)` | static func | Makes a toast card close on a left click: the card takes the click (it never reaches the world), every child lets |

## 5. Belge bölümleri

### CLAUDE.md (110 satır)

| Satır | Başlık |
|---|---|
| 10–41 | GDD özeti (oyun kuralları buradan izlenir) |
| 42–50 | Belge sistemi |
| 51–57 | Bir şey yapmadan ÖNCE |
| 58–65 | Bir şey yaptıktan SONRA |
| 66–95 | Komutlar (ayrıntı: TECHNICAL §2.2, §9) |
| 96–105 | Kesin kurallar |
| 106–110 | Ortam |

### docs/TECHNICAL.md (859 satır)

| Satır | Başlık |
|---|---|
| 14–40 | 0. Hızlı bakış |
| 41–79 | 1. Depo düzeni |
| 80–136 | 2. Tek veri kaynağı ve üretim hattı |
| 85–101 | ↳ 2.1. Kim neyi üretir |
| 102–124 | ↳ 2.2. Komutlar |
| 125–136 | ↳ 2.3. Değişiklik türüne göre etki |
| 137–160 | 3. tools/ modülleri |
| 161–550 | 4. Godot mimarisi |
| 166–186 | ↳ 4.1. Proje yerleşimi (`game/` = `res://`) |
| 187–205 | ↳ 4.2. Autoload'lar ve statik sınıflar |
| 206–228 | ↳ 4.3. Savaş döngüsü (sabit 60 Hz) |
| 229–257 | ↳ 4.4. Run durum makinesi (`RunManager`) |
| 258–288 | ↳ 4.5. EventBus sinyalleri |
| 289–300 | ↳ 4.6. Sayılar |
| 301–321 | ↳ 4.7. Kayıt (GDD §14.3) |
| 322–328 | ↳ 4.8. Yerelleştirme (yalnızca İngilizce) |
| 329–340 | ↳ 4.9. Kodlama sırası (GDD §15.7) |
| 341–362 | ↳ 4.10. Görseller: sprite varsa sprite, yoksa yer tutucu (GDD §13, §18) |
| 363–384 | ↳ 4.11. UI/UX referans tasarımları |
| 385–432 | ↳ 4.12. Görsel üretim hattı: konsept → PixelLab → oyun (GDD §13, §18) |
| 433–460 | ↳ 4.13. Mouse vuruşu, şeritler ve kamera (GDD §2.3, §3.7, §13.1, §18) |
| 461–484 | ↳ 4.14. Ana karakter animasyonu, run bitiş yazısı ve Revive esi (GDD §2.5, §13, §18) |
| 485–529 | ↳ 4.15. Majimon, LunaMon ve canavar animasyonları (GDD §13, §18.2) |
| 530–550 | ↳ 4.16. Vuruş ve skill efektleri (GDD §13.2, §18) |
| 551–593 | 5. Formül referansı (Godot `Formulas` ↔ simülatör ↔ test vektörleri) |
| 594–618 | 6. Veri sözleşmeleri (`godot_data` → `res://`) |
| 619–757 | 7. Eylem dizini |
| 624–644 | ↳ 7.1. Veri ve denge (değişiklik her zaman `content.py`'de) |
| 645–657 | ↳ 7.2. Oyun metni (yalnızca İngilizce) |
| 658–727 | ↳ 7.3. Oyun mantığı (referans uygulama → Godot karşılığı) |
| 728–757 | ↳ 7.4. Üretim hattı ve belgeler |
| 758–784 | 8. Kodlama kuralları |
| 785–807 | 9. Test ve doğrulama |
| 787–796 | ↳ 9.1. Python tarafı (şimdi çalışıyor) |
| 797–807 | ↳ 9.2. Godot tarafı (proje kurulunca) |
| 808–835 | 10. Belge bakımı (zorunlu iş akışı) |
| 836–859 | 11. Açık işler |

### GDD & Balance/Majimon_GDD_v2.0.md (3553 satır)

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
| 165–315 | 2. Temel Oynanış Döngüsü ve Oyun Modları |
| 167–174 | ↳ 2.1. Üç Katmanlı Döngü |
| 175–178 | ↳ 2.2. Realm ve "Revive" Felsefesi |
| 179–205 | ↳ 2.3. Dalga, Kat ve Boss Akışı |
| 206–244 | ↳ 2.4. Momentum Climb: Revive, Rekor Boss, Boss Pass ve Blitz |
| 245–253 | ↳ 2.5. Ölüm, Özet Ekranı ve Retreat |
| 254–306 | ↳ 2.6. Stamina: Run Saati |
| 307–315 | ↳ 2.7. Oyun Modları |
| 316–613 | 3. Savaş Mekaniği ve Stat Mimarisi |
| 318–337 | ↳ 3.1. Kamera, Konumlandırma ve Hedefleme |
| 338–364 | ↳ 3.2. Düşman Rolleri |
| 365–409 | ↳ 3.3. Düşman Eğrileri |
| 410–440 | ↳ 3.4. Boss, Öfke ve Kontrol Kuralları |
| 441–453 | ↳ 3.5. Ana Karakter (Hayatta Kalma) |
| 454–548 | ↳ 3.6. Stat Birleştirme Kuralı (StatSystem) |
| 549–585 | ↳ 3.7. Hasar Hattı |
| 586–602 | ↳ 3.8. Durum Etkileri |
| 603–613 | ↳ 3.9. Tam Sayı Kuralı |
| 614–969 | 4. Majimon Sistemi: Sınıflar, Evolve ve Elemental Fusion |
| 616–714 | ↳ 4.1. Temel Sınıflar ve Taban Statlar |
| 715–731 | ↳ 4.2. Satın Alma ve Öz Birikimi (sınırsız ordu) |
| 732–810 | ↳ 4.3. Evolve (Tier 2) |
| 811–833 | ↳ 4.4. Pasifler |
| 834–873 | ↳ 4.5. Elemental Fusion (Tier 3, Act 2) |
| 874–969 | ↳ 4.6. Fusion Kataloğu (28) |
| 970–1079 | 5. Ekonomi, Para Birimleri ve Sayısal Denge Modeli |
| 972–986 | ↳ 5.1. Dört Para Birimi |
| 987–1017 | ↳ 5.2. Realm Upgrade Menüsü (MonCoin, run içi) |
| 1018–1037 | ↳ 5.3. Birim, Evolve ve Fusion Fiyatları |
| 1038–1067 | ↳ 5.4. Harcama Önceliği ve Otomasyon |
| 1068–1079 | ↳ 5.5. Matematiksel Omurga (neden bu sayılar) |
| 1080–1286 | 6. Normal Node Ağacı (92 Node) |
| 1082–1107 | ↳ 6.1. Mimari, Satın Alma ve Respec |
| 1108–1118 | ↳ 6.2. Prolog ve Root |
| 1119–1145 | ↳ 6.3. Fiyat Üretimi (tek formül) |
| 1146–1154 | ↳ 6.4. MutateCoin Bütçesi |
| 1155–1286 | ↳ 6.5. Dal Tabloları |
| 1287–1367 | 7. Rebirth (Prestige) ve Act 2 |
| 1289–1319 | ↳ 7.1. Rebirth Basamakları, Haklar ve Çarpanlar |
| 1320–1330 | ↳ 7.2. Sıfırlanan ve Korunan |
| 1331–1360 | ↳ 7.3. Rebirth Ağacı (16 RC Node + Crown + Eternal Power) |
| 1361–1367 | ↳ 7.4. Crown of Eternity ve Eternal Power |
| 1368–1415 | 8. Endless Mode (F201–F999) |
| 1370–1394 | ↳ 8.1. Kurallar |
| 1395–1406 | ↳ 8.2. Eternal Ascension (kendi kendini dengeleyen ilerleme) |
| 1407–1415 | ↳ 8.3. Başlangıç Katı ve Sayı Hassasiyeti |
| 1416–1517 | 9. Roguelite Kart Sistemi (42 Kart) |
| 1418–1431 | ↳ 9.1. Ne Zaman Kart Gelir |
| 1432–1445 | ↳ 9.2. Nadirlik |
| 1446–1462 | ↳ 9.3. Teklif Algoritması (Godot: `CardOffer.gd`) |
| 1463–1470 | ↳ 9.4. Kart Etkisinin Hesaba Girişi |
| 1471–1517 | ↳ 9.5. Kart Havuzu |
| 1518–1817 | 10. Dünya, 20 Bölge ve Bestiary |
| 1520–1529 | ↳ 10.1. Element Avantaj Döngüsü |
| 1530–1556 | ↳ 10.2. Bölge ve Boss Verisi (oyun verisi: `regions.json`) |
| 1557–1607 | ↳ 10.3. Harita Yapısı |
| 1608–1711 | ↳ 10.4. Act 1 Yaratık Kataloğu (50 Monster) |
| 1712–1817 | ↳ 10.5. Act 2 Yaratık Kataloğu (50 Monster) |
| 1818–1863 | 11. Hikaye, Anlatım ve Karakterler |
| 1820–1827 | ↳ 11.1. Dünya ve Ana Çatışma |
| 1828–1832 | ↳ 11.2. Ana Karakter ve Yoldaş: LunaMon |
| 1833–1847 | ↳ 11.3. İki Perdelik Hikaye Akışı ve Sürprizler |
| 1848–1863 | ↳ 11.4. v2.0 Anlatım Eklemeleri |
| 1864–2002 | 12. UI / UX, Kontroller ve FTUE |
| 1868–1889 | ↳ 12.1. Ekran Akış Haritası |
| 1890–1910 | ↳ 12.2. Realm HUD ve Panel Yerleşimi |
| 1911–1924 | ↳ 12.2.1. Arayüz Stili (karar, 7 Aralık 2026) |
| 1925–1976 | ↳ 12.3. Kontroller, Kısayollar ve QoL |
| 1977–1997 | ↳ 12.4. İlk Kullanıcı Deneyimi (FTUE) |
| 1998–2002 | ↳ 12.5. Demo ve Test Kayıtları |
| 2003–2106 | 13. Görsel Sanat Yönü ve Ses Tasarımı |
| 2027–2067 | ↳ 13.1. 2D Pixel Art Standartları |
| 2068–2098 | ↳ 13.2. Animasyon ve VFX |
| 2099–2106 | ↳ 13.3. Müzik ve Ses |
| 2107–2230 | 14. Teknik Mimari, Kayıt ve Steam |
| 2109–2127 | ↳ 14.1. Motor ve Proje Yapısı |
| 2128–2140 | ↳ 14.2. Autoload'lar (Global Tekiller) ve Statik Sınıflar |
| 2141–2190 | ↳ 14.3. Kayıt Sistemi |
| 2191–2205 | ↳ 14.4. Sayı Hassasiyeti ve Biçim |
| 2206–2212 | ↳ 14.5. Performans |
| 2213–2230 | ↳ 14.6. Steam ve Yerelleştirme |
| 2231–2485 | 15. Godot Uygulama Rehberi |
| 2235–2258 | ↳ 15.1. Veri Dosyaları (`res://data/`) |
| 2259–2348 | ↳ 15.2. Çekirdek Formüller (`Formulas.gd`) |
| 2349–2399 | ↳ 15.3. StatSystem |
| 2400–2417 | ↳ 15.4. Savaş Döngüsü (sabit 60 Hz) |
| 2418–2445 | ↳ 15.5. Run Akışı (`RunManager` durum makinesi) |
| 2446–2473 | ↳ 15.6. Prototip Ölçümleri ve Kabul Testleri |
| 2474–2485 | ↳ 15.7. Önerilen Kodlama Sırası |
| 2486–2679 | 16. Simülasyon Doğrulaması |
| 2488–2501 | ↳ 16.1. Yöntem |
| 2502–2526 | ↳ 16.2. Kabul Ölçütleri |
| 2527–2596 | ↳ 16.3. Boss Başına Run Sayısı |
| 2597–2614 | ↳ 16.4. Rebirth Döngüleri |
| 2615–2631 | ↳ 16.5. Endless İlerlemesi (tohum 1) |
| 2632–2643 | ↳ 16.6. Zaman Düğmeleri (akışı değiştirmeden süre ayarı) |
| 2644–2652 | ↳ 16.7. Bilinen Yaklaşımlar |
| 2653–2679 | ↳ 16.8. Oyuncu Tipi Testi (Denge v3.1) |
| 2680–2720 | 17. v1.0 İncelemesinin Karşılanması |
| 2721–2891 | 18. Karar Kaydı |
| 2723–2786 | ↳ 18.1. Kullanıcı Kararları (7 Aralık 2026) |
| 2787–2879 | ↳ 18.2. Tasarım Varsayılanları (bu belgeyle karara bağlandı) |
| 2880–2891 | ↳ 18.3. Denge v3'ün Araştırma Dayanağı (8 Aralık 2026) |
| 2892–2928 | 19. Üretim Yol Haritası ve Sürüm Geçmişi |
| 2894–2911 | ↳ 19.1. Üretim Aşamaları |
| 2912–2919 | ↳ 19.2. Çıkış Sonrası Genişletme |
| 2920–2928 | ↳ 19.3. Belge Sürüm Geçmişi |
| 2929–2947 | 20. Kaynaklar |
| 2948–3553 | 21. Ek: Oyun İçi İngilizce Metin Kataloğu |
| 2952–3253 | ↳ 21.1. Arayüz Metinleri (`ui.*`, 297 anahtar) |
| 3254–3276 | ↳ 21.2. Hikâye Altyazıları (`story.*`, 18 anahtar) |
| 3277–3373 | ↳ 21.3. Node Açıklamaları (`node.<id>.desc`) |
| 3374–3396 | ↳ 21.4. Rebirth Node Açıklamaları (`rb.<id>.desc`) |
| 3397–3443 | ↳ 21.5. Kart Açıklamaları (`card.<id>.desc`) |
| 3444–3481 | ↳ 21.6. Steam Başarımları (31) |
| 3482–3553 | ↳ 21.7. Diğer Oyun Metinleri |

### tools/gdd_src (GDD v2 kaynakları → bölüm)

| Kaynak | Satır | İlk başlık |
|---|---|---|
| `tools/gdd_src/00_belge.md` | 60 | MAJIMON — Game Design Document v2.0 (Final) |
| `tools/gdd_src/01_vizyon.md` | 40 | 1. Yönetici Özeti ve Oyun Vizyonu |
| `tools/gdd_src/02_dongu.md` | 105 | 2. Temel Oynanış Döngüsü ve Oyun Modları |
| `tools/gdd_src/03_savas.md` | 163 | 3. Savaş Mekaniği ve Stat Mimarisi |
| `tools/gdd_src/04_majimon.md` | 293 | 4. Majimon Sistemi: Sınıflar, Evolve ve Elemental Fusion |
| `tools/gdd_src/05_ekonomi.md` | 81 | 5. Ekonomi, Para Birimleri ve Sayısal Denge Modeli |
| `tools/gdd_src/06_node.md` | 99 | 6. Normal Node Ağacı ({{X:node_count}} Node) |
| `tools/gdd_src/07_rebirth.md` | 49 | 7. Rebirth (Prestige) ve Act 2 |
| `tools/gdd_src/08_endless.md` | 47 | 8. Endless Mode (F201–F999) |
| `tools/gdd_src/09_kartlar.md` | 51 | 9. Roguelite Kart Sistemi (42 Kart) |
| `tools/gdd_src/10_dunya.md` | 278 | 10. Dünya, 20 Bölge ve Bestiary |
| `tools/gdd_src/11_hikaye.md` | 45 | 11. Hikaye, Anlatım ve Karakterler |
| `tools/gdd_src/12_ui.md` | 138 | 12. UI / UX, Kontroller ve FTUE |
| `tools/gdd_src/13_sanat.md` | 103 | 13. Görsel Sanat Yönü ve Ses Tasarımı |
| `tools/gdd_src/14_teknik.md` | 123 | 14. Teknik Mimari, Kayıt ve Steam |
| `tools/gdd_src/15_godot.md` | 254 | 15. Godot Uygulama Rehberi |
| `tools/gdd_src/16_sim.md` | 74 | 16. Simülasyon Doğrulaması |
| `tools/gdd_src/17_inceleme.md` | 40 | 17. v1.0 İncelemesinin Karşılanması |
| `tools/gdd_src/18_kararlar.md` | 170 | 18. Karar Kaydı |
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
| `godot_data/params.json` | 5383 | nesne, 177 anahtar: version, language, waves_per_floor, boss_every, milestone_every, act1_last_floor, … |
| `godot_data/passives.json` | 454 | nesne, 8 anahtar: fire, water, earth, air, light, void, … |
| `godot_data/rebirth_nodes.json` | 3215 | liste, 18 kayıt |
| `godot_data/regions.json` | 10199 | liste, 20 kayıt |
| `godot_data/stats.json` | 4418 | nesne, 79 anahtar: mouse_dmg_pct, mouse_dmg_add, majimon_dmg_pct, class_dmg_pct, class_speed_pct, speed_all_pct, … |
| `godot_data/test_vectors.json` | 130955 | nesne, 6 anahtar: version, tolerance_rel, note, vectors, combat, power |
| `godot_data/upgrade_lines.json` | 239 | nesne, 4 anahtar: mouse_attack, hero_vitality, class_power, passive |
| `godot_data/i18n/strings.csv` | 45487 | CSV, 1040 satır (başlık dahil) |

