# Majimon — Kod ve Belge Haritası

> **OTOMATİK ÜRETİLİR — elle düzenleme.** Üretici: `python3 tools/build_map.py` (Claude Code hook'u her Edit/Write sonrası otomatik çalıştırır). Satır aralıkları dosyaların şu anki hâlidir.
> Bir sembolü okumak için yalnızca o aralığı oku: `Read(dosya, offset=başlangıç, limit=son-başlangıç+1)`.
> Arama: bu dosyada `grep` ile ad/açıklama ara (ör. `grep -n "Node fiyat" docs/CODE_MAP.md`).

İçindekiler: 1. Eylem dizini · 2. Dosyalar · 3. tools/ sembolleri · 4. game/ (Godot) · 5. Belge bölümleri · 6. godot_data

## 1. Eylem dizini (docs/TECHNICAL.md §7'den çözülür)

| Eylem | Kod → satır aralığı |
|---|---|
| Global denge parametresi | `tools/content.py::PARAMS` 20–324 |
| Düşman rolleri ve dalga deseni | `tools/content.py::ENEMY_ROLES` 329–336 · `tools/content.py::WAVE_PATTERN` 339–339 · `tools/content.py::ROLE_UNLOCK_FLOOR` 341–341 |
| Sınıf statları (9 sınıf + Evolved) | `tools/content.py::CLASSES` 349–422 |
| Pasifler | `tools/content.py::PASSIVES` 433–442 |
| Realm Upgrade satırları | `tools/content.py::UPGRADE_LINES` 445–452 |
| Node ekle/değiştir (109 Node) | `tools/content.py::NODES` 498–810 · `tools/content.py::N` 487–494 |
| Node fiyat üretimi | `tools/content.py::NODE_TF` 874–897 · `tools/content.py::node_cost_from_tf` 934–935 · `tools/content.py::apply_level_costs` 947–978 · `tools/content.py::round_price` 860–868 |
| Node seviye hedef katlarını yeniden dağıt | `tools/calibrate.py::calibrate` 119–191 |
| Node ağacı ekran konumu | `tools/content.py::node_grid_pos` 1023–1042 |
| Rebirth ağacı | `tools/content.py::REBIRTH_NODES` 1048–1101 |
| Kart ekle/değiştir | `tools/content.py::CARDS` 1120–1169 · `tools/content.py::C` 1115–1117 |
| Kart nadirlik ağırlıkları | `tools/content.py::RARITY_BASE_WEIGHTS` 1108–1108 · `tools/content.py::CARD_LUCK_1_DELTA` 1109–1109 · `tools/content.py::CARD_LUCK_2_DELTA` 1110–1110 · `tools/content.py::MYTHIC_AWAKENING_MYTHIC_WEIGHT_MULT` 1111–1111 |
| Fusion tarifleri | `tools/content.py::FUSIONS` 1175–1204 |
| Bölge, canavar, Boss kiti | `tools/content.py::REGIONS` 1210–1271 · `tools/content.py::BOSS_ABILITIES` 1274–1285 |
| Yeni stat tanımı | `tools/content.py::STAT_DEFS` 1320–1410 |
| Pacing kabul hedefleri | `tools/content.py::TARGETS` 1290–1308 |
| Arayüz metni ekle/değiştir | `tools/content.py::UI_STRINGS` 1473–1880 |
| Hikâye metni | `tools/content.py::STORY_STRINGS` 1883–1902 |
| Metin anahtarlarının tam listesi | `tools/content.py::game_strings` 2026–2084 |
| Başarım ekle (Steam: ACHIEVEMENTS; yalnızca oyun içi: GAMEACHIEVEMENTS; simge ACHICON, gizleme ACHREVEAL) | `tools/content.py::ACHIEVEMENTS` 1906–1938 |
| İzinli ASCII dışı semboller | `tools/content.py::EN_ALLOWED_NON_ASCII` 1421–1421 |
| Tasarım terimi → İngilizce terim | `tools/content.py::GLOSSARY` 2009–2023 |
| Dil doğrulaması (export) | `tools/export_json.py::§1)` 43–171 |
| Dil denetimi (crosscheck) | `tools/crosscheck.py::§5)` 249–331 · `tools/crosscheck.py::bad_chars` 256–257 |
| Düşman HP/hasar eğrisi | `tools/sim.py::hp_base` 36–38 · `tools/sim.py::dmg_base` 40–46 · `tools/sim.py::enemy_floor` 28–34 |
| Mouse tıklaması, büyü, tek hedef / alan | `tools/sim.py::compute_power` 628–773 · `game/scenes/realm/world_view.gd::_unhandled_input` 276–288 · `game/autoload/run_manager.gd::click` 387–403 · `game/autoload/run_manager.gd::_mouse_tick` 406–432 · `game/autoload/run_manager.gd::_cast` 460–473 · `game/autoload/run_manager.gd::_bolt_tick` 476–490 · `game/autoload/run_manager.gd::_land` 493–525 · `game/autoload/run_manager.gd::mouse_single` 455–457 · `game/scripts/combat/combat_sim.gd::pick` 231–248 · `game/scripts/combat/combat_sim.gd::hit_radius` 173–175 · `game/scripts/combat/combat_sim.gd::in_radius` 355–366 |
| Şeritler, Sürü dağılımı, kalabalık sırası | `game/scripts/combat/combat_sim.gd::add_wave` 79–111 · `game/scripts/combat/combat_sim.gd::lane_count` 527–529 · `game/scripts/combat/combat_sim.gd::lane_y` 532–536 · `game/scripts/combat/combat_sim.gd::pos_of` 165–170 · `game/scripts/combat/combat_sim.gd::lane_extent` 251–256 |
| Kamera (uzaklaşan görüş) | `game/scenes/realm/world_view.gd::_update_camera` 239–266 · `game/scenes/realm/world_view.gd::zoom_for` 224–228 · `game/scenes/realm/world_view.gd::view_rect` 231–236 · `game/scripts/combat/combat_sim.gd::pos_of` 165–170 |
| Büyü ve vuruş patlaması (çizim; imleçte işaret yok) | `game/scenes/realm/world_view.gd::_draw_spells` 441–471 · `game/scenes/realm/world_view.gd::_on_strike` 947–955 |
| Elle vuruş (serbest tıklama), Auto-Strike hızı, sağ tık anahtarı | `tools/sim.py::mouse_rate` 254–256 · `tools/sim.py::auto_strike_rate` 248–252 · `game/autoload/run_manager.gd::click` 387–403 · `game/autoload/run_manager.gd::_mouse_tick` 406–432 · `game/autoload/run_manager.gd::toggle_auto_strike` 445–452 · `game/scripts/systems/formulas.gd::auto_strike_rate` 265–271 · `game/scenes/realm/world_view.gd::_unhandled_input` 276–288 |
| Majimon / LunaMon / canavar animasyon üretimi (PixelLab Character) | `tools/art_import.py::char_plan` 756–773 · `tools/art_import.py::enemy_plan` 776–793 · `tools/art_import.py::char_ref` 796–809 · `tools/art_import.py::chars_create` 812–849 · `tools/art_import.py::chars_animate` 852–898 · `tools/art_import.py::characters` 420–458 |
| Tıklayınca kapanan bildirimler | `game/ui/theme/ui_theme.gd::click_to_close` 225–239 · `game/scenes/ui/achievement_toast.gd::_dismiss` 84–88 · `game/scenes/ui/hud.gd::_build_notice` 354–377 |
| Vuruş ve skill efektleri (üretim, sinyal, çizim) | `tools/art_import.py::vfx_fetch` 1141–1156 · `tools/art_import.py::vfx` 1159–1192 · `game/scripts/combat/army.gd::_attack` 332–389 · `game/scenes/realm/world_view.gd::_on_hit_fx` 886–908 · `game/scenes/realm/world_view.gd::_fx_busy` 911–922 · `game/scenes/realm/world_view.gd::_tick_fx` 925–934 · `game/scenes/realm/world_view.gd::_draw_fx` 937–944 · `game/scripts/systems/visuals.gd::fx_spec` 115–127 · `game/scripts/systems/visuals.gd::fx_scale` 130–132 · `game/scripts/systems/visuals.gd::draw_fx` 146–158 |
| Ordunun sahnedeki dizilişi (sınıf başına tek gövde, sabit yuva) | `game/scenes/realm/world_view.gd::_sync_army` 668–720 · `game/scenes/realm/world_view.gd::_draw_army` 723–767 · `game/scenes/realm/world_view.gd::_slot_pos` 778–782 · `game/scenes/realm/world_view.gd::_on_shot` 870–883 |
| DPS metre (kim ne kadar hasar veriyor) | `game/scripts/systems/damage_meter.gd::add` 20–25 · `game/scripts/systems/damage_meter.gd::rows` 49–59 · `game/scripts/combat/combat_sim.gd::hit` 289–302 · `game/scripts/combat/combat_sim.gd::_dot_damage` 313–328 · `game/scenes/ui/dps_meter.gd::toggle` 44–49 · `game/scenes/ui/dps_meter.gd::_draw` 98–123 |
| Node karosu durumları (alınabilir / coin yetmiyor / fullenmiş / kilitli / seçili) | `game/scenes/ui/node_tree_screen.gd::look` 301–315 · `game/scenes/ui/node_tree_screen.gd::_refresh` 335–434 · `game/scenes/ui/node_tree_screen.gd::_make_tile` 213–279 · `game/scenes/ui/node_tree_screen.gd::_draw_level_bar` 282–298 · `game/scenes/ui/node_tree_screen.gd::_legend` 617–627 |
| Atmosfer partikülü, yer gölgesi | `game/scripts/systems/atmosphere.gd::set_region` 76–104 · `game/scripts/systems/atmosphere.gd::tick` 107–118 · `game/scripts/systems/atmosphere.gd::draw` 121–142 · `game/scripts/systems/visuals.gd::draw_shadow` 284–295 · `game/scenes/realm/world_view.gd::_draw_shadows` 410–438 · `tools/art_import.py::fx` 1062–1077 |
| Majimon / LunaMon / canavar animasyonu (sayfa, klip seçimi, çizim, ölüm) | `tools/art_import.py::unit_anims` 971–1014 · `game/scripts/systems/unit_anim.gd::tick` 32–43 · `game/scripts/systems/unit_anim.gd::play` 46–57 · `game/scripts/systems/unit_anim.gd::enemy_pose` 76–111 · `game/scripts/systems/visuals.gd::unit_sheet` 345–368 · `game/scripts/systems/visuals.gd::draw_unit` 397–417 · `game/scripts/systems/visuals.gd::drop_unit_sheets` 371–382 · `game/scenes/realm/world_view.gd::_tick_units` 176–207 · `game/scenes/realm/world_view.gd::_on_enemy_fell` 210–221 · `game/scenes/realm/world_view.gd::_on_shot` 870–883 |
| Ana karakter animasyonu (klip seçimi, çizim) | `game/scripts/systems/hero_anim.gd::tick` 25–38 · `game/scripts/systems/hero_anim.gd::end_clip` 81–90 · `game/scripts/systems/visuals.gd::draw_hero` 325–336 · `game/scripts/systems/visuals.gd::hero_frame` 314–322 · `game/scenes/realm/world_view.gd::pace_target` 291–304 · `game/scenes/realm/world_view.gd::_on_hero_hp` 307–312 · `tools/art_import.py::hero_anims` 929–959 |
| Run bitiş yazısı ve esi | `tools/content.py::PARAMS` 20–324 · `game/scenes/ui/run_end_banner.gd::_draw` 78–109 · `game/scenes/ui/run_end_banner.gd::skip` 64–67 · `game/scenes/realm/realm.gd::show_run_end` 98–108 · `game/scenes/main.gd::_on_run_ended` 469–476 · `game/scenes/main.gd::_after_run_end` 479–496 |
| Revive esi | `tools/content.py::PARAMS` 20–324 · `game/autoload/run_manager.gd::begin_intro` 176–180 · `game/scenes/main.gd::revive` 309–327 |
| Oyun imleci | `game/scenes/main.gd::_apply_cursor` 271–284 · `game/scripts/systems/visuals.gd::CURSOR_TIP` 22–23 |
| Node'da çift tıklama | `game/scenes/ui/node_tree_screen.gd::_on_tile_input` 696–703 · `game/autoload/profile.gd::buy_node` 384–401 |
| Hero canı, öfke (Godot) | `tools/sim.py::fight` 814–922 · `tools/sim.py::compute_power` 628–773 · `game/autoload/run_manager.gd::_hero_tick` 727–741 · `game/autoload/run_manager.gd::_hero_tick` 727–741 · `game/autoload/run_manager.gd::rage_mult` 744–753 · `game/autoload/run_manager.gd::regen_per_s` 721–724 · `game/autoload/run_manager.gd::damage_reduction` 756–758 |
| Boss HP ve coin çarpanı | `tools/sim.py::boss_hp` 195–199 · `tools/sim.py::boss_coin_mult` 201–203 |
| MonCoin/NodeCoin düşümü | `tools/sim.py::moncoin_base` 48–50 · `tools/sim.py::nodecoin_base` 52–55 · `tools/sim.py::floor_coin_units` 268–280 |
| Auto-Pick Cards Node'u ve Realm Auto şeridi | `tools/content.py::NODES` 498–810 · `tools/sim.py::pick_card_auto` 1141–1147 · `tools/sim.py::grant_card_pick` 1150–1163 · `tools/sim.py::do_run` 1211–1439 · `game/autoload/run_manager.gd::auto_pick_cards` 1226–1234 · `game/scripts/systems/card_offer.gd::auto_pick` 122–128 · `game/scenes/ui/right_panel.gd::_build_auto_strip` 611–645 |
| Kart hakkı (her 10 kat), Select Card, seçim, Double Card, Reroll | `tools/content.py::PARAMS` 20–324 · `tools/sim.py::do_run` 1211–1439 · `tools/sim.py::grant_card_pick` 1150–1163 · `game/autoload/run_manager.gd::card_offer` 1174–1185 · `game/autoload/run_manager.gd::pick_card` 1188–1213 · `game/autoload/run_manager.gd::reroll_cards` 1216–1223 · `game/scenes/ui/card_picker.gd::_show` 113–148 · `game/scenes/ui/hud.gd::_build_select_card` 380–434 · `game/scenes/realm/realm.gd::open_cards` 65–79 |
| Kart mekanikleri (gerçek etki; sim simvalue) | `tools/content.py::CARDS` 1120–1169 · `tools/sim.py::build_stats` 566–615 · `game/scripts/combat/combat_sim.gd::cond_mult` 337–352 · `game/scripts/combat/combat_sim.gd::spread_burn` 458–475 · `game/scripts/combat/army.gd::card_fx` 150–166 · `game/autoload/run_manager.gd::_card_mods` 600–616 · `game/autoload/run_manager.gd::_chain_strike` 542–560 · `game/autoload/run_manager.gd::_card_tick` 563–574 |
| Region Boss kiti (yetenekler, hasar bütçesi, Phase 2, mermiler) | `tools/content.py::BOSS_ABILITIES` 1274–1285 · `tools/sim.py::fight` 814–922 · `game/scripts/combat/boss_ai.gd::tick` 58–82 · `game/scripts/combat/boss_ai.gd::_use` 101–130 · `game/scripts/combat/boss_ai.gd::budget` 90–98 · `game/scripts/combat/boss_ai.gd::mouse_hit` 181–193 · `game/autoload/run_manager.gd::_boss_kit_tick` 371–384 |
| Momentum Climb (Rekor Boss, Blitz, Cruise, Boss Pass) | `tools/sim.py::Profile.record_boss` 415–417 · `tools/sim.py::blitz_last_floor` 291–293 · `tools/sim.py::overrun` 787–790 · `tools/sim.py::head_start_moncoin` 296–298 · `tools/sim.py::resolve_after_run` 358–365 · `tools/sim.py::army_total_dps` 782–784 · `tools/sim.py::trail_waves` 368–371 · `tools/sim.py::trail_coin_scale` 374–378 · `tools/sim.py::do_run` 1211–1439 |
| Ana karakter yetenekleri (Nova, Rally, Guard) | `tools/sim.py::hero_skills` 308–314 · `tools/sim.py::with_hero_skills` 317–347 · `game/scripts/systems/hero_skills.gd::unlocked` 17–22 · `game/autoload/run_manager.gd::use_skill` 775–794 · `game/autoload/run_manager.gd::skill_usable` 766–772 · `game/autoload/run_manager.gd::taken_reduction` 761–763 · `game/scenes/ui/hud.gd::_update_skills` 232–256 |
| Boss'un yüklü saldırısı ve zayıf nokta | `tools/sim.py::with_hero_skills` 317–347 · `game/autoload/run_manager.gd::_charge_tick` 797–828 · `game/autoload/run_manager.gd::_break_charge` 831–840 · `game/scenes/realm/world_view.gd::_draw_hands` 474–513 |
| Tüccar (Merchant) ve malları | `tools/content.py::WARES` 456–469 · `tools/sim.py::shop_floor` 228–230 · `tools/sim.py::ware_price` 232–234 · `game/autoload/run_manager.gd::_merchant_visit` 866–872 · `game/autoload/run_manager.gd::_open_offer` 875–889 · `game/scripts/systems/spending.gd::buy_ware` 102–115 · `game/scenes/ui/hud.gd::_build_shop_button` 140–165 |
| Skill Mastery satırı | `tools/sim.py::skill_mastery_mult` 224–226 · `tools/sim.py::upgrade_cost` 217–222 · `game/scripts/systems/spending.gd::line_cap` 30–32 · `game/scripts/systems/spending.gd::growth` 25–27 · `game/scripts/combat/army.gd::form_list` 32–71 |
| Node kuralları: dışlama, sınıf bağı, sınıf sayısı, Rebirth mührü | `tools/content.py::N` 487–494 · `tools/sim.py::node_available` 1494–1504 · `tools/sim.py::build_stats` 566–615 · `game/autoload/profile.gd::node_barred_by` 352–357 · `game/autoload/profile.gd::can_buy_node` 369–381 · `game/autoload/stat_system.gd::rebuild` 8–50 · `game/scenes/ui/node_tree_screen.gd::_block_text` 323–332 |
| Node fiyat eğrisini ileri katlarda germek | `tools/content.py::node_cost_log10` 919–931 |
| Node simgesi seç / değiştir, yeni simge ekle | `tools/content.py::node_icon` 841–857 · `tools/art_import.py::icons` 1107–1134 · `game/scripts/systems/visuals.gd::icon` 210–217 · `game/ui/ui_icon.gd::_draw_art` 170–181 |
| Sandık animasyonu (düşüş, bekleme, açılış, coin saçılması) | `game/scenes/realm/world_view.gd::_draw_chest` 516–575 · `game/scenes/realm/world_view.gd::_draw_chest_open` 578–625 · `game/scenes/realm/world_view.gd::_on_chest_opened` 987–997 |
| Sınıfa göre birim fiyatı | `tools/sim.py::class_cost_mult` 240–242 · `tools/content.py::CLASSES` 349–422 · `game/scripts/systems/formulas.gd::class_cost_mult` 260–262 · `game/scripts/systems/spending.gd::class_mult` 123–126 |
| Node basamak fiyatı (üst basamak alt basamağın son iki seviyesi arasında) | `tools/content.py::apply_chain_prices` 994–1014 |
| Sandık | `tools/sim.py::chest_bonus` 350–352 · `game/autoload/run_manager.gd::_drop_chest` 854–863 · `game/autoload/run_manager.gd::_open_chest` 909–917 · `game/scenes/realm/world_view.gd::_draw_chest` 516–575 |
| Otomasyon yalnızca geçilmiş katlarda | `game/scripts/systems/spending.gd::auto_resting` 211–214 · `game/scripts/systems/spending.gd::auto_spend` 191–208 · `game/scenes/ui/right_panel.gd::_refresh_auto` 753–785 |
| Stamina (run saati, bölge tüketimi, dolum, Endurance Node'ları) | `tools/sim.py::stamina_drain` 108–113 · `tools/sim.py::max_stamina` 115–117 · `tools/sim.py::do_run` 1211–1439 · `tools/calibrate.py::stamina_need` 48–51 · `game/autoload/run_manager.gd::_stamina_tick` 289–298 · `game/autoload/run_manager.gd::_refill_stamina` 301–304 · `game/scenes/ui/hud.gd::_update_stamina` 566–583 |
| Tam Sayı Kuralı (vuruş, düşüm, havuz, fiyat) | `tools/sim.py::roll_int` 67–74 · `tools/sim.py::round_coin` 57–61 · `tools/sim.py::round_stat` 63–65 · `game/scripts/combat/combat_sim.gd::whole` 305–310 · `game/scripts/combat/combat_sim.gd::_dot_damage` 313–328 · `game/autoload/run_manager.gd::_heal` 577–587 |
| Node fiyat dayanakları ve hedef katlar (kalibrasyon) | `tools/calibrate.py::fit_anchors` 218–239 · `tools/calibrate.py::run_income` 89–101 |
| LunaMon (savaş dışı yoldaş, yer tutucu) | `game/scripts/systems/visuals.gd::draw_lunamon` 450–462 |
| Upgrade eğrisi, fiyatı ve tavanı | `tools/sim.py::upg_dmg_mult` 205–207 · `tools/sim.py::upg_hp_mult` 209–211 · `tools/sim.py::upg_passive_mult` 213–215 · `tools/sim.py::upgrade_cost` 217–222 · `tools/sim.py::upgrade_cap` 930–933 · `game/scripts/systems/spending.gd::level_cap` 9–11 · `game/scripts/systems/spending.gd::over_cap` 71–73 · `game/scripts/systems/spending.gd::amount` 63–68 |
| Birim fiyatı (sınırsız ordu, k² freni, Recruiter indirimi), Evolve şartı | `tools/sim.py::unit_cost` 236–238 · `tools/sim.py::evolve_req` 935–937 · `tools/sim.py::spend` 940–1024 · `game/scripts/systems/spending.gd::unit_price` 118–120 · `game/scripts/systems/spending.gd::can_recruit` 129–131 |
| Stat birleştirme ve pasifler | `tools/sim.py::Stats` 500–531 · `tools/sim.py::is_pct` 495–497 · `tools/sim.py::build_stats` 566–615 · `game/autoload/stat_system.gd::rebuild` 8–50 · `game/autoload/stat_system.gd::_add_passives` 53–69 |
| Ordu gücü ve kritik | `tools/sim.py::compute_power` 628–773 · `tools/sim.py::crit_factor` 622–625 · `game/scripts/combat/army.gd::form_list` 32–71 · `game/scripts/combat/army.gd::expected` 189–242 |
| Ordu saldırısı, hedefleme, element etkileri | `tools/sim.py::fight` 814–922 · `game/scripts/combat/army.gd::tick` 245–291 · `game/scripts/combat/army.gd::_attack` 332–389 · `game/scripts/combat/army.gd::volley_shares` 406–417 · `game/scripts/combat/army.gd::_on_hit` 420–424 · `game/scripts/combat/combat_sim.gd::control` 369–386 · `game/scripts/combat/combat_sim.gd::status_tick` 389–440 |
| Dalga üretimi | `tools/sim.py::make_wave` 793–811 |
| Savaş adımı (dalga/Boss, öfke, ölüm) | `tools/sim.py::fight` 814–922 |
| Otomatik harcama (Auto-Upgrade) | `tools/sim.py::spend` 940–1024 · `game/scripts/systems/spending.gd::auto_spend` 191–208 · `game/scripts/systems/spending.gd::buy_unit` 134–146 · `game/scripts/systems/spending.gd::evolve` 164–182 |
| Fusion yapma, ücret, otomatik sıra | `tools/sim.py::fuse_all` 1027–1059 · `tools/sim.py::fusion_fee` 142–144 · `game/scripts/systems/fusion_table.gd::fuse` 45–72 · `game/scripts/systems/fusion_table.gd::auto_choice` 75–100 · `game/scripts/systems/fusion_table.gd::auto_fuse` 112–122 · `game/scripts/systems/formulas.gd::fusion_fee` 376–378 |
| Fusion gücü ve element vuruşları | `tools/sim.py::compute_power` 628–773 · `game/scripts/combat/army.gd::_fusion_form` 74–116 · `game/scripts/combat/army.gd::_element_hit` 427–474 · `game/scripts/combat/army.gd::_element_skill` 484–504 |
| Fusion Reserve kumbarası, Excluded Classes | `game/autoload/run_manager.gd::_pay` 685–718 · `game/scripts/systems/spending.gd::spendable` 185–188 · `game/scripts/systems/spending.gd::_buy_loop` 217–254 · `game/autoload/profile.gd::toggle_exclude` 443–450 |
| Fusion sekmesi (masa, koleksiyon, favoriler) | `game/scenes/ui/fusion_page.gd::refresh` 660–670 · `game/autoload/profile.gd::discover_fusion` 420–426 · `game/autoload/profile.gd::toggle_favorite` 429–435 |
| Rebirth (sıfırlama, Remembered Path, RC) ve RC ağacı | `tools/sim.py::do_rebirth` 1624–1648 · `tools/sim.py::remembered_path_floor` 155–157 · `tools/sim.py::boss_mutatecoin` 1178–1181 · `game/autoload/profile.gd::do_rebirth` 482–511 · `game/autoload/profile.gd::rebirth_ready` 465–467 · `game/autoload/profile.gd::can_buy_rb` 522–534 · `game/autoload/profile.gd::buy_rb` 537–555 · `game/autoload/profile.gd::take_relic` 558–565 · `game/scenes/ui/rebirth_screen.gd::_layout` 254–282 |
| Endless: Ascension yükü, Endless RC eşikleri, F999, esneyen tavanlar | `tools/sim.py::endless_rc_gain` 159–164 · `tools/sim.py::asc_charge` 166–169 · `tools/sim.py::endless_cap_bonus` 171–173 · `tools/sim.py::do_run` 1211–1439 · `tools/sim.py::finish_run` 1442–1478 · `game/autoload/run_manager.gd::_on_boss_killed` 1067–1111 · `game/autoload/run_manager.gd::_boss_pass` 1052–1064 · `game/autoload/run_manager.gd::_end` 1143–1166 · `game/autoload/run_manager.gd::damage_reduction` 756–758 · `game/autoload/run_manager.gd::regen_per_s` 721–724 · `game/scripts/systems/spending.gd::level_cap` 9–11 · `game/scripts/systems/formulas.gd::enemy_floor` 11–17 |
| Ascension ekranı, Endless düğmesi, Eternal paleti | `game/scenes/ui/ascension_screen.gd::_build_progress` 129–185 · `game/scenes/ui/ascension_screen.gd::_build_thresholds` 188–206 · `game/scenes/main.gd::show_ascension` 510–512 · `game/scripts/systems/visuals.gd::region_color` 434–439 |
| Test profilleri (sim oyuncusundan: Act 1 F50, Act 1 F90 / F100 kapısı, Rebirth 1 başı, Act 2 sınırı (Rekor ≥ F150, Rebirth'ten önce), Crown / F201; tools/simreport.py::devprofiles) | `tools/sim_report.py::dev_profiles` 73–110 · `game/scripts/systems/dev_saves.gd::apply` 16–61 · `game/scripts/systems/dev_saves.gd::climb_nodecoin` 64–73 |
| Başarımlar: koşullar, açılma, bildirim, Steam, Achievements ekranı | `tools/content.py::ACHIEVEMENTS` 1906–1938 · `tools/content.py::GAME_ACHIEVEMENTS` 1942–1978 · `game/scripts/systems/achievement_system.gd::met` 27–37 · `game/scripts/systems/achievement_system.gd::counter` 40–83 · `game/scripts/systems/achievement_system.gd::unlock_new` 103–115 · `game/autoload/steam_bridge.gd::queue_check` 38–43 · `game/autoload/steam_bridge.gd::sync_all` 62–70 · `game/scenes/ui/achievement_toast.gd::_next` 62–81 · `game/scenes/ui/achievements_screen.gd::_fill` 94–106 · `game/scripts/systems/achievement_system.gd::revealed` 126–136 · `game/scripts/systems/achievement_system.gd::progress` 118–123 |
| Geliştirici menüsü (F12) | `game/scenes/ui/dev_menu.gd::_ready` 12–41 · `game/scenes/ui/dev_menu.gd::_load` 54–61 · `game/scenes/main.gd::toggle_dev_menu` 457–466 |
| Kapı / Crown ekran akışı, ara sahneler | `game/scenes/main.gd::_on_run_ended` 469–476 · `game/scenes/main.gd::_play_cutscene` 499–507 · `game/scenes/main.gd::show_rebirth` 515–517 · `game/autoload/run_manager.gd::_on_boss_killed` 1067–1111 |
| Auto-Node Architect (şablonu doldurma) | `game/autoload/profile.gd::fill_template` 568–591 · `game/autoload/run_manager.gd::_end` 1143–1166 |
| Kart teklifi | `tools/sim.py::rarity_weights` 1066–1075 · `tools/sim.py::card_eligible` 1078–1097 · `tools/sim.py::make_offer` 1100–1122 · `game/scripts/systems/card_offer.gd::rarity_weights` 12–23 · `game/scripts/systems/card_offer.gd::eligible` 31–52 · `game/scripts/systems/card_offer.gd::generate` 60–94 |
| Run akışı ve run sonu | `tools/sim.py::do_run` 1211–1439 · `tools/sim.py::finish_run` 1442–1478 |
| Rebirth basamağı, biriken haklar, son kat | `tools/sim.py::Profile.gate_floor` 430–433 · `tools/sim.py::Profile.max_floor` 423–428 · `tools/sim.py::rebirth_rights` 146–153 · `tools/sim.py::grant_rebirth_steps` 1617–1621 · `tools/sim.py::do_rebirth` 1624–1648 · `game/scripts/systems/formulas.gd::gate_floor` 415–419 · `game/scripts/systems/formulas.gd::max_floor` 422–428 · `game/scripts/systems/formulas.gd::rebirth_rights` 431–440 · `game/autoload/profile.gd::rebirth_rights` 460–462 · `game/autoload/profile.gd::grant_rebirth_steps` 470–479 · `game/autoload/profile.gd::do_rebirth` 482–511 |
| Node satın alınabilirlik (seviye, mühür, üst Node) | `tools/sim.py::node_available` 1494–1504 |
| Sınıf/Evolve/pasif kilidi | `tools/sim.py::class_unlocked` 547–551 · `tools/sim.py::evolve_unlocked` 554–558 · `tools/sim.py::passive_active` 561–563 · `game/autoload/profile.gd::class_unlocked` 293–295 · `game/autoload/profile.gd::evolve_unlocked` 298–300 · `game/autoload/profile.gd::passive_active` 303–305 |
| Sağ panel (Upgrade satırları, MajiMon sekmesi) | `game/scenes/ui/right_panel.gd::_sync_upgrade_rows` 288–322 · `game/scenes/ui/right_panel.gd::_make_card` 469–530 |
| Kayıt (atomik yazma, .bak, göç, profil yuvaları) | `game/autoload/save_manager.gd::write_slot` 56–72 · `game/autoload/save_manager.gd::read_slot` 75–87 · `game/autoload/save_manager.gd::migrate` 90–96 · `game/autoload/save_manager.gd::load_slot` 99–111 · `game/autoload/save_manager.gd::request_save` 27–32 · `game/autoload/profile.gd::to_dict` 139–160 · `game/autoload/profile.gd::from_dict` 163–246 |
| Kat başından devam, NC koruması, kart hakkı tekrarı | `game/autoload/run_manager.gd::resume` 209–232 · `game/autoload/run_manager.gd::save_dict` 235–243 · `game/autoload/run_manager.gd::_begin_floor` 944–968 · `game/autoload/run_manager.gd::_pay` 685–718 · `game/scripts/systems/run_state.gd::pack` 112–118 · `game/scripts/systems/run_state.gd::unpack` 121–159 |
| Node şablonları (5 yuva, respec + en ucuzdan yeniden alım) | `game/autoload/profile.gd::save_template` 249–252 · `game/autoload/profile.gd::apply_template` 255–261 · `game/scenes/ui/node_tree_screen.gd::_build_templates` 535–581 |
| Kılavuzlar (oyunu durdurur, yeri gösterir; ui.guide.) | `game/scripts/systems/guide.gd::due` 35–46 · `game/scripts/systems/guide.gd::done` 87–111 · `game/scenes/ui/guide_layer.gd::_layout` 116–142 · `game/scenes/realm/realm.gd::_guide_tick` 131–153 · `game/scenes/realm/realm.gd::guide_rect` 111–121 · `game/scenes/ui/right_panel.gd::guide_rect` 149–176 · `game/scenes/ui/hud.gd::guide_rect` 586–598 |
| FTUE ipuçları (ui.hint., profil başına bir kez, oyunu durdurmaz) | `game/autoload/profile.gd::hint_once` 125–131 · `game/scenes/ui/hint_bubble.gd::show_once` 34–41 · `game/scenes/ui/hud.gd::_ftue` 606–628 |
| Ayarlar ekranı, tuş atama, ayarların uygulanması | `game/scenes/ui/settings_screen.gd::_build` 34–62 · `game/scenes/ui/settings_screen.gd::_input` 296–307 · `game/scripts/systems/game_settings.gd::apply_all` 18–23 · `game/scripts/systems/game_settings.gd::rebind` 107–119 · `game/scripts/systems/game_settings.gd::pressed` 129–131 · `game/scenes/main.gd::open_settings` 382–395 |
| Oyun menüsü (Esc), menü düğmesi, "Back to <ekran>", Ana Menü Continue | `game/scenes/main.gd::esc_action` 441–454 · `game/scenes/main.gd::open_menu` 338–360 · `game/scenes/main.gd::close_menu` 363–368 · `game/scenes/main.gd::_set_screen` 540–578 · `game/ui/theme/ui_theme.gd::menu_button` 210–222 · `game/scripts/systems/pause_menu_text.gd::back` 6–13 · `game/scenes/ui/pause_menu.gd::_ready` 20–70 · `game/scenes/ui/node_tree_screen.gd::_build_top_bar` 125–190 · `game/scenes/ui/main_menu.gd::_ready` 22–68 |
| Sağ panel sekme çubuğu, bekleyen alım noktası, alım parlaması | `game/scenes/ui/right_panel.gd::_build_tabs` 86–131 · `game/scenes/ui/right_panel.gd::_style_tabs` 197–224 · `game/scenes/ui/right_panel.gd::tab_waiting` 227–259 · `game/scenes/ui/right_panel.gd::_flash` 667–671 |
| HUD Retreat (iki tıklama) | `game/scenes/ui/hud.gd::_on_retreat_pressed` 310–318 |
| Pause katmanı ve menüye dönüş | `game/scenes/ui/pause_menu.gd::_ready` 20–70 · `game/scenes/realm/realm.gd::_process` 156–172 · `game/scenes/main.gd::quit_to_menu` 406–412 · `game/autoload/run_manager.gd::suspend` 246–251 |
| Ana Menü: Continue, profil seçici, kahraman adı | `game/scenes/ui/main_menu.gd::_build_slots` 138–187 · `game/scenes/main.gd::revive` 309–327 · `game/scenes/main.gd::_select_profile` 330–335 |
| Başlangıç katı, atlanan katların ödemesi, Revive durağı, Start Wave, Head Start, Auto Wave Start | `tools/sim.py::do_run` 1211–1439 · `tools/sim.py::head_start_moncoin` 296–298 · `game/autoload/run_manager.gd::start_run` 77–112 · `game/autoload/run_manager.gd::max_start_floor` 115–118 · `game/autoload/run_manager.gd::start_floors` 121–132 · `game/autoload/run_manager.gd::_blitz_floor` 971–984 · `game/autoload/run_manager.gd::_enter_prep` 135–153 · `game/autoload/run_manager.gd::start_wave` 156–168 · `game/autoload/run_manager.gd::auto_wave_on` 171–173 · `game/scenes/ui/hud.gd::_build_start_wave` 168–189 · `game/scenes/ui/node_tree_screen.gd::_build_top_bar` 125–190 |
| Sürü paketleri (üye canı, üye üye coin, çizim) | `tools/sim.py::horde_size` 81–85 · `tools/sim.py::horde_hp_mult` 88–91 · `tools/sim.py::pack_hp_mult` 101–105 · `game/scripts/combat/combat_sim.gd::add_wave` 79–111 · `game/scripts/combat/combat_sim.gd::alive_members` 178–185 · `game/scripts/combat/combat_sim.gd::member_points` 208–220 · `game/scripts/combat/combat_sim.gd::pack_reach` 199–205 · `game/autoload/run_manager.gd::_collect_dead` 628–659 · `game/autoload/run_manager.gd::_pay_members` 662–682 |
| Element Affinity, Element Kalkanı (Fusion duvarı) | `tools/sim.py::compute_power` 628–773 · `tools/sim.py::act2_ward` 94–98 · `game/scripts/combat/army.gd::elem_mult` 119–121 · `game/scripts/systems/formulas.gd::act2_ward` 169–174 |
| Ses efekti çalma, kopya sınırı, öncelik, müzik geçişi ve kısma | `game/autoload/audio.gd::play` 131–199 · `game/autoload/audio.gd::_steal` 202–211 · `game/autoload/audio.gd::duck` 214–217 · `game/autoload/audio.gd::wanted_music` 226–238 · `game/autoload/audio.gd::play_music` 241–261 · `game/autoload/audio.gd::_connect_events` 297–334 · `game/scripts/systems/game_settings.gd::ensure_buses` 53–68 |
| Ses üretimi ve işleme (PixelLab → game/audio) | `tools/audio_import.py::make` 84–115 · `tools/audio_import.py::fetch` 156–202 · `tools/audio_import.py::pick` 118–143 · `tools/audio_import.py::process` 392–432 · `tools/audio_import.py::trim_mp3_loop` 350–389 |
| Tam oyun simülasyonu | `tools/sim.py::simulate` 1655–1669 · `tools/sim.py::summarize` 1672–1684 |
| Simülasyon raporu | `tools/sim_report.py::one` 21–29 · `tools/sim_report.py::endless_probe` 32–56 · `tools/sim_report.py::climb_stats` 136–152 · `tools/sim_report.py::playtest_rows` 117–133 |
| Oyuncu tipi testi (Node alım alışkanlıkları, alımsız süre) | `tools/playtest.py::play` 23–65 · `tools/sim.py::pick_node` 1530–1559 · `tools/sim.py::buy_nodes` 1582–1614 · `tools/sim.py::buy_mc_nodes` 1562–1579 · `game/tests/run_tests.gd::_run_playtest` 844–985 |
| GDD'ye tablo yer tutucusu ekle | `tools/build_gdd.py::TABLES` 724–736 · `tools/build_gdd.py::fill` 742–760 |
| GDD bölümlerini birleştir | `tools/build_gdd.py::build_md` 763–771 |
| GDD sayı biçimi (oyunla aynı) | `tools/build_gdd.py::num` 32–55 |
| Markdown → Word blokları | `tools/build_gdd.py::md_to_blocks` 808–864 · `tools/md2docx.js::makeTable` 56–80 |
| Excel sayfaları | `tools/build_excel.py::SHEETS_DOC` 165–182 · `tools/build_excel.py::sheet` 62–67 |
| Excel formül önbelleği | `tools/build_excel.py::inject_cached_values` 1033–1098 |
| Excel oyun metinleri sayfası | `tools/build_excel.py::§15)` 986–1101 |
| JSON dosyası ekle | `tools/export_json.py::§2)` 172–264 · `tools/export_json.py::dump` 179–184 |
| Test vektörü ekle | `tools/export_json.py::§3)` 265–541 · `tools/export_json.py::tv` 271–274 |
| Çapraz kontrol ekle | `tools/crosscheck.py::ok` 33–34 |
| Yeni görsel ekle (sprite, kart) | `tools/art_import.py::plan` 73–120 · `tools/art_import.py::upload` 354–371 · `tools/art_import.py::unzoom` 182–199 · `tools/art_import.py::fetch` 394–414 · `tools/art_import.py::process` 1239–1294 · `tools/art_import.py::sheet` 1297–1322 |
| Dış çizgi düzeltmesi (açık noktaları temizle; oyun + PixelLab hesabı) | `tools/art_outline.py::fix` 95–102 · `tools/art_outline.py::pick` 84–92 · `tools/art_outline.py::check` 105–110 · `tools/art_import.py::outlined` 919–926 · `tools/art_import.py::outline_color` 908–916 · `tools/art_import.py::outline_push` 605–702 · `tools/art_import.py::outline_check` 705–741 |
| Ana karakterin gözleri (beyaz göz akı, yeşil iris, siyah göz bebeği; tablodan çizim) | `tools/art_hero.py::detect` 236–259 · `tools/art_hero.py::opening` 135–175 · `tools/art_hero.py::geometry` 188–200 · `tools/art_hero.py::redraw` 223–233 · `tools/art_hero.py::check` 331–343 · `tools/art_import.py::outlined` 919–926 · `tools/art_import.py::hero_anims` 929–959 · `tools/art_import.py::_hero_sources` 556–571 · `tools/art_import.py::hero_check` 574–602 |
| Düz ölüm: ölüm klibinden vuruş karelerini at | `tools/art_import.py::death_start` 1020–1025 · `tools/art_import.py::death_trim` 1028–1059 · `tools/art_import.py::unit_anims` 971–1014 |
| Sprite yönünü ya da kesimini düzelt | `tools/art_import.py::process` 1239–1294 · `tools/art_import.py::cutout` 1195–1236 |
| Bölge harita katmanları | `tools/art_maps.py::build` 153–190 · `tools/art_maps.py::seamless_x` 97–109 · `tools/art_maps.py::detect_bands` 136–150 · `game/scenes/realm/world_view.gd::_draw_back` 800–817 · `game/scenes/realm/world_view.gd::_draw_front` 820–830 · `game/scenes/realm/world_view.gd::_draw_strip` 791–797 |
| Kart görseli ve yazı kutuları | `tools/art_cards.py::finish` 81–104 · `game/scenes/ui/card_picker.gd::_picture_card` 151–240 · `game/scenes/ui/card_picker.gd::_pic_box` 243–247 |
| Ana karakter animasyon karelerini indir | `tools/art_import.py::characters` 420–458 |
| PixelLab kütüphanesine kaydet | `tools/art_import.py::library` 246–351 · `tools/art_import.py::display_name` 211–231 · `tools/art_import.py::mcp_call` 167–179 |
| Sprite boyutu, dünya çözünürlüğü | `game/scripts/systems/visuals.gd::SPRITE_H` 51–54 · `game/scripts/systems/visuals.gd::RENDER_SCALE` 48–50 · `game/scripts/systems/visuals.gd::draw_sprite` 265–272 · `game/scripts/systems/visuals.gd::draw_art` 246–253 |
| Kod haritası (tarayıcılar, referans çözümü) | `tools/build_map.py::scan_python` 109–161 · `tools/build_map.py::scan_gd` 217–248 · `tools/build_map.py::resolve_refs` 308–347 |

## 2. Dosyalar

| Dosya | Satır | Görev |
|---|---|---|
| `tools/analyze.py` | 89 | Simulasyon raporu: pacing hedeflerini kontrol eder. Kullanim: python analyze.py [seed ...] |
| `tools/art_cards.py` | 104 | Kart gorsellerinin son islemi (GDD 13.1): yazi kutularini bulur, cerceveye gomulu nadirlik yazisini siler. |
| `tools/art_hero.py` | 355 | Ana karakterin gozleri (kullanici karari, GDD 13.1 / 18): goz aki BEYAZ, iris YESIL, goz bebegi SIYAH. |
| `tools/art_import.py` | 1382 | Gorsel hatti: referans gorseller (Majimon Character & Maps/) -> PixelLab -> game/art/. |
| `tools/art_maps.py` | 230 | Bolge konsept gorselini (gercek piksele indirilmis hali) oyunun uc harita katmanina boler (GDD 13.1). |
| `tools/art_outline.py` | 128 | Dis cizgi duzeltmesi (GDD §13, karar 9 Aralik 2026): PixelLab ciktilarinin cevresinde kalan acik renkli noktalari temiz… |
| `tools/audio_import.py` | 488 | Ses hatti (GDD 13.3, TECHNICAL 4.22): tools/audio.json tarifleri -> PixelLab -> tools/audio_raw/ -> game/audio/. |
| `tools/build_excel.py` | 1101 | build_excel.py — content.py + sim_results.json → "GDD & Balance/Majimon_Balance_v2.0.xlsx" |
| `tools/build_gdd.py` | 876 | GDD v2.0 ureticisi. |
| `tools/build_map.py` | 525 | build_map.py — Proje haritasi ureticisi: docs/CODE_MAP.md (yalnizca Python standart kutuphanesi). |
| `tools/calibrate.py` | 248 | Node seviyelerinin hedef katlarini (tf) GUC KATKISINA gore otomatik dagitir. |
| `tools/content.py` | 2084 | MAJIMON — TEK VERI KAYNAGI (Single Source of Truth) |
| `tools/crosscheck.py` | 348 | crosscheck.py — GDD (md/docx) ↔ Balance Excel ↔ godot_data JSON çapraz denetimi + "oyun yalnızca İngilizce" kuralı. |
| `tools/export_json.py` | 610 | export_json.py — content.py → godot_data/*.json (+ test_vectors.json, achievements.json, i18n/strings.csv) |
| `tools/md2docx.js` | 219 | tools/md2docx.js — gdd_blocks.json → "GDD & Balance/Majimon_GDD_v2.0.docx" |
| `tools/playtest.py` | 113 | Oyuncu tipi testi ("tester" raporu): ayni oyunu farkli Node alim aliskanliklariyla oynatir ve nerede tikandigini olcer. |
| `tools/sim.py` | 1696 | MAJIMON denge simulatoru (referans uygulama). |
| `tools/sim_report.py` | 186 | Dondurulmus dengenin simulasyon raporu -> tools/sim_results.json |
| `game/autoload/audio.gd` | 407 | extends Node — Sound and music (GDD 13.3, TECHNICAL 4.22). Data: res://audio/index.json (tools/audio_import.py). Sound effects come |
| `game/autoload/event_bus.gd` | 92 | extends Node — Global signal hub: game logic emits, UI listens. Holds no state. |
| `game/autoload/game_data.gd` | 131 | extends Node — Read-only game data loaded once from res://data/*.json (generated by tools/export_json.py). |
| `game/autoload/profile.gd` | 599 | extends Node — Persistent player state (GDD 14.3); the single source of truth outside a run. SaveManager writes it. |
| `game/autoload/rng.gd` | 25 | extends Node — The only sources of randomness: combat, card offers and Twin Evolution. |
| `game/autoload/run_manager.gd` | 1271 | extends Node — Run state machine and fixed-step combat loop (GDD 2.3, 15.4, 15.5). |
| `game/autoload/save_manager.gd` | 143 | extends Node — Save files (GDD 14.3): one JSON per profile slot, atomic write (.tmp -> .bak -> .json), .bak fallback, version migratio… |
| `game/autoload/stat_system.gd` | 109 | extends Node — Stat aggregation (GDD 3.6 / 15.3): pct stats add within a source and multiply across sources. |
| `game/autoload/steam_bridge.gd` | 70 | extends Node — Steamworks wrapper (GDD 14.6): uses GodotSteam when its "Steam" singleton exists and Steam starts; otherwise it is |
| `game/scenes/main.gd` | 595 | extends Control — Root scene: switches between Main Menu, Realm, Summary, cutscenes, Node Tree and Rebirth. Esc opens the game menu |
| `game/scenes/main.tscn` | 10 | kök: Main (Control) · 1 node · script: res://scenes/main.gd |
| `game/scenes/realm/realm.gd` | 194 | extends Control — Realm screen: the world fills the field (left 900 px) under a floating HUD; right purchase panel (380 px). |
| `game/scenes/realm/world_view.gd` | 1006 | extends Node2D — Draws the world (fills the Realm field): region layers, sprites (or placeholder shapes) and effects; forwards mouse |
| `game/scenes/ui/achievement_toast.gd` | 88 | extends CanvasLayer — Achievement toast (GDD 14.6): a card slides in at the top of any screen when an achievement unlocks; several |
| `game/scenes/ui/achievements_screen.gd` | 182 | extends Control — Achievements screen (main menu; GDD 12.1, 21.6): every achievement of the game with its icon, text and progress. |
| `game/scenes/ui/ascension_screen.gd` | 247 | extends Control — Eternal Ascension screen (GDD 8, 12.1; UI reference Ascension): Endless level, record, enemy shift, Endless RC |
| `game/scenes/ui/card_picker.gd` | 385 | extends Control — Card Pick layer (UI reference 07, GDD 9.1 / 12.1): opened from Select Card over the Realm; the game waits while open. |
| `game/scenes/ui/cutscene.gd` | 179 | extends Control — Panel cutscene (Prologue "Realm Collapse", GDD 6.2/11, UI reference): cards revealed one by one; click/Space next, Skip. |
| `game/scenes/ui/dev_menu.gd` | 80 | extends CanvasLayer — Developer menu (GDD 12.5, 14.6): F12 in debug builds only. Loads the late-game test profiles, adds currencies and |
| `game/scenes/ui/dps_meter.gd` | 123 | extends Control — DPS meter (GDD 12.2): a button on the left edge of the field opens a small list of who deals the damage in this run |
| `game/scenes/ui/fusion_page.gd` | 670 | extends Control — Fusion tab of the right panel (GDD 4.5, 5.4, 12.2; UI reference RealmFusion): Fusion Table with Inventory and the |
| `game/scenes/ui/guide_layer.gd` | 162 | extends Control — Guide overlay (GDD 12.4): dims the screen except the place the guide points at, shows a bubble with what to do and |
| `game/scenes/ui/hint_bubble.gd` | 59 | class_name HintBubble · extends PanelContainer — One-time FTUE hint (GDD 12.4): a gold bubble with a short line that fades after a few seconds. |
| `game/scenes/ui/hud.gd` | 715 | extends Control — Realm HUD floating over the field (UI reference): floor and wave cards, icon buttons, coin pills, notices, HP card. |
| `game/scenes/ui/main_menu.gd` | 240 | extends Control — Main menu (UI reference): Majimon logo, Revive (no Start/Play, GDD 2.2) or Continue for a saved run (GDD 14.3), |
| `game/scenes/ui/node_tree_screen.gd` | 756 | extends Control — Node Tree screen (GDD 6.1, UI reference): pan/zoom tree from nodes.json grid, detail panel with Buy, free Respec, Reviv… |
| `game/scenes/ui/pause_menu.gd` | 120 | extends Control — The game menu (Esc; GDD 12.1). In a run it is the Pause overlay: Resume, Settings, Retreat, Main Menu. On the screens |
| `game/scenes/ui/rebirth_screen.gd` | 428 | extends Control — Rebirth screen (GDD 7, 12.1; UI reference Rebirth): left card offers the Rebirth after the gate boss (Rebirth / |
| `game/scenes/ui/right_panel.gd` | 797 | extends Panel — Right purchase panel (GDD 12.2): the tab bar, Upgrade rows (Mouse, Vitality, Majimon Power, Passives), |
| `game/scenes/ui/run_end_banner.gd` | 109 | extends Control — Run end banner (GDD 2.5): a short beat between the end of a run and what follows (Summary or a cutscene). A dark |
| `game/scenes/ui/settings_screen.gd` | 307 | extends Control — Settings screen (GDD 12.3, UI reference "Settings"): Display, Audio and Controls columns; every change is saved at |
| `game/scenes/ui/shop_picker.gd` | 142 | extends Control — Merchant layer (GDD 5.4.1): opened from the HUD's Merchant button over the Realm; the game waits while it is open. |
| `game/scenes/ui/summary.gd` | 153 | extends Control — Run Summary (GDD 2.5, UI reference): stat tiles, coins earned, hint chips; Upgrade (Node Tree) or Revive. |
| `game/scripts/combat/army.gd` | 504 | class_name Army · extends RefCounted — Majimon army in combat: one shooter per form (base / Evolved) with discrete attacks, skills and status effects (GDD 3.1… |
| `game/scripts/combat/boss_ai.gd` | 230 | class_name BossAI · extends RefCounted — Region Boss kit (GDD 3.4, 10.2): ability timers with the damage budget, Milestone Phase 2, projectiles, summons, regen. |
| `game/scripts/combat/combat_sim.gd` | 536 | class_name CombatSim · extends RefCounted — Logic-only battlefield: enemy records, spawning, movement, hits, status effects and enemy attacks (no nodes, no drawing… |
| `game/scripts/systems/achievement_system.gd` | 144 | class_name AchievementSystem · extends RefCounted — Achievement conditions (GDD 14.6, 21.6): each achievements.json condition is read from the profile and the live run. |
| `game/scripts/systems/atmosphere.gd` | 142 | class_name Atmosphere · extends RefCounted — Atmosphere particles of a region (display only, GDD 13.1): small sprites from res://art/fx that drift across the |
| `game/scripts/systems/card_offer.gd` | 128 | class_name CardOffer · extends RefCounted — Card offers (GDD 9.2-9.3): rarity weights with Card Luck, eligibility on the field, weighted offer without |
| `game/scripts/systems/damage_meter.gd` | 67 | class_name DamageMeter · extends RefCounted — Damage dealt per source in one run (DPS meter, GDD 12.2): run totals and the rate over the last seconds of fighting. |
| `game/scripts/systems/dev_saves.gd` | 102 | class_name DevSaves · extends RefCounted — Test profiles (GDD 12.5), taken from the sim player so they have a real player's strength: Act 1 with record |
| `game/scripts/systems/formulas.gd` | 440 | class_name Formulas · extends RefCounted — Core balance formulas; a 1:1 port of tools/sim.py checked by tests/test_vectors.json. |
| `game/scripts/systems/fusion_table.gd` | 122 | class_name FusionTable · extends RefCounted — Elemental Fusion (GDD 4.5, 5.4): recipes, fee, fusing stars and the auto-fusion order (same as sim.fuse_all). |
| `game/scripts/systems/game_settings.gd` | 153 | class_name GameSettings · extends RefCounted — Applies Profile.settings (GDD 12.3): window mode, audio buses, rebindable keys (InputMap actions), number format; |
| `game/scripts/systems/guide.gd` | 127 | class_name Guide · extends RefCounted — Guides (GDD 12.4): the first time the player can use a feature the game stops, lights the place up and says how. |
| `game/scripts/systems/hero_anim.gd` | 96 | class_name HeroAnim · extends RefCounted — Picks the hero's animation clip (display only, GDD 13): a looping base clip chosen by the walking pace, short |
| `game/scripts/systems/hero_skills.gd` | 62 | class_name HeroSkills · extends RefCounted — Hero skills of a run (GDD 3.10): Nova, Rally and Guard. The player triggers them by hand; nothing uses them |
| `game/scripts/systems/number_format.gd` | 71 | class_name NumberFormat · extends RefCounted — Player-facing number formatting (GDD 12.3 / 14.4): 999, 1.23K ... 1.00Dc, then 1.25e36. |
| `game/scripts/systems/pause_menu_text.gd` | 13 | class_name PauseMenuText · extends RefCounted — Text of the first row of the game menu and of Back buttons (GDD 12.1): "Back to <screen name>". |
| `game/scripts/systems/run_state.gd` | 180 | class_name RunState · extends RefCounted — State of one run (lost on death except what Profile already holds). |
| `game/scripts/systems/spending.gd` | 254 | class_name Spending · extends RefCounted — Realm purchases and the single auto-spend algorithm (GDD 5.4): Upgrades, Majimon units and Evolve. |
| `game/scripts/systems/unit_anim.gd` | 111 | class_name UnitAnim · extends RefCounted — Animation clips of army forms, LunaMon and monsters (display only, GDD 13.2). An army form keeps a small state: a |
| `game/scripts/systems/visuals.gd` | 556 | class_name Visuals · extends RefCounted — World visuals (GDD 13): the sprite from res://art if the file exists, else a coloured placeholder shape; sizes do not a… |
| `game/tests/run_tests.gd` | 3724 | extends Node — Headless test scene: Formulas vectors, NumberFormat, run loop, army and combat scenarios. Exit code 0 = all passed. |
| `game/tests/run_tests.tscn` | 6 | kök: RunTests (Node) · 1 node · script: res://tests/run_tests.gd |
| `game/ui/ui_icon.gd` | 181 | class_name UiIcon · extends Control — Small vector icon drawn in code (placeholder until icon art exists); kind picks the glyph. |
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

### tools/art_hero.py (355 satır)

_Ana karakterin gozleri (kullanici karari, GDD 13.1 / 18): goz aki BEYAZ, iris YESIL, goz bebegi SIYAH._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 46–51 | `table()` | def | art_hero_eyes.json: {"zones": {anahtar: [kutu, ...]}, "eyes": {anahtar: {"size": [w, h], "eyes": [...]}}}. |
| 54–60 | `raw_path(key)` | def | Bir anahtarin tools/art_raw altindaki dosyasi (depo kokune gore). |
| 63–66 | `original(key)` | def | Duzeltme oncesi ozgun kare (EYE_REV surumunden). |
| 69–84 | `_hsv(a)` | def | RGBA dizisinden (h derece, s, v). |
| 87–111 | `holes(a)` | def | Figurun icinde kalan seffaf pikseller (kenardan ulasilamayan bosluk). |
| 114–122 | `seeds(a)` | def | Bir goz kutusunun icinde goz sayilan pikseller: gri, mor / pembe / camgobegi, beyaz ve seffaf delik |
| 125–132 | `box_rows(zone)` | def | Kutu modunda aciklik: kutunun kendisi, koseleri yuvarlatilmis. |
| 135–175 | `opening(a, zone)` | def | Goz acikligi: kutudaki goz piksellerinin disbukey zarfi, satir araliklari olarak [[y, x0, x1], ...]. |
| 178–180 | `iris_d(w)` | def | Iris capi, acikligin genisliginden: yakin goz 8, uzak goz 4, cok dar goz 3 / 2 piksel. |
| 183–185 | `pupil_d(d)` | def | Goz bebegi capi, iris capindan. |
| 188–200 | `geometry(rows, d)` | def | Aciklik -> iris [cx, cy, rx, ry] (piksel kenari koordinati): yatayda acikligin agirlik merkezi, dusey ortasi; |
| 203–220 | `paint(a, eyes)` | def | Gozleri bir RGBA dizisine cizer (yerinde): aciklik beyaz, iris yesil, goz bebegi siyah. |
| 223–233 | `redraw(im, key)` | def | Bir kareyi gozleri bastan cizilmis olarak dondurur. Tabloda yoksa (goz kapali) ya da kare boyu tabloyla |
| 236–259 | `detect()` | def | "zones" -> "eyes": her anahtarin ozgun karesinde aciklik ve iris olculur. Kutu: [x0, y0, x1, y1] ve istege |
| 262–270 | `keys_on_disk()` | def | tools/art_raw'daki butun ana karakter kareleri: [(anahtar, dosya yolu)]. |
| 273–313 | `sheet(out_dir, zoom, cw, ch)` | def | Denetim tablolari (grup basina bir PNG): ustte ozgun kare ve kutulari, altta yeni goz. |
| 316–328 | `audit(im, key)` | def | Bir karede kurala uymayan goz pikseli sayisi: tablodaki aciklikta, cizilmesi gereken renkten (beyaz / yesil / |
| 331–343 | `check()` | def | tools/art_raw'daki ana karakter karelerini tablodan gecirir ve kurala uymayan goz pikseli kalmadigini dogrular. |

### tools/art_import.py (1382 satır)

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
| 489–498 | `_same(a, b)` | def | Iki gorselin gorunen pikselleri ayni mi (saydam piksellerin altindaki renk sayilmaz). Renkler dogrudan |
| 501–553 | `_gif(frames)` | def | Kareleri kayipsiz bir GIF'e cevirir (save_to_asset bir animasyonu boyle alir): her kare kendi renk tablosuyla, |
| 556–571 | `_hero_sources(rot, anims, facing)` | def | Ana karakterin hesaba kaydedilecek kaynak kareleri: hesaptan inen (rot, anims) ile ayni bicimde, ama 8 yon |
| 574–602 | `hero_check()` | def | Ana karakter kontrolu: hesaptaki Character yeniden indirilir; her yon gorseli ve bakis yonundeki her animasyon |
| 605–702 | `outline_push(keys)` | def | Dis cizgi duzeltmesini (art_outline.py) PixelLab hesabina kaydeder; uretim hakki harcamaz, hicbir sey silmez: |
| 705–741 | `outline_check(keys, table)` | def | Kontrol: hesaptaki Character'lari yeniden indirir; her yon ve her animasyon icin kenardaki farkli renk sayisini |
| 756–773 | `char_plan()` | def | Canlandirilacak formlar: anahtar -> {name, sprite (game/art yolu), subject, body, anims: {ad: hareket}}. |
| 776–793 | `enemy_plan(spec)` | def | Canlandirilacak dusmanlar (CHAR_ENEMY_ACTS): "enemy_<kimlik>" -> char_plan ile ayni bicim + facing, folder. |
| 796–809 | `char_ref(k, p)` | def | Formun sprite'ini CHAR_CANVAS tuvale oturtur (gerekirse CHAR_FIT'e kucultur) ve tools/art_raw/<k>_character/ |
| 812–849 | `chars_create(keys)` | def | Oyundaki sprite'tan PixelLab Character kurar (uretim yok: butun yonler bizden, 0,25 hak). Sprite CHAR_CANVAS |
| 852–898 | `chars_animate(keys, only, redo)` | def | Formlarin animasyonlarini siraya koyar (pixminimax, 8 kare, yalnizca bakis yonu: animasyon basina 1 hak). |
| 908–916 | `outline_color(key, images)` | def | Bir anahtarin dis cizgi rengi (art_outline.pick): Character'i varsa 8 yon gorselinden, yoksa verilen gorsellerden |
| 919–926 | `outlined(key, im, eyes)` | def | Dis cizgi duzeltmesi uygulanmis gorsel (renk secilemediyse gorselin kendisi). eyes: ana karakterin goz tablosu |
| 929–959 | `hero_anims()` | def | Ana karakterin animasyon karelerini oyun sayfalarina cevirir: tools/art_raw/hero_character/anim/<ad>/NN.png -> |
| 966–968 | `_frame_diff(a, b)` | def | Iki karenin ortalama piksel farki (0 = ayni). |
| 971–1014 | `unit_anims(keys)` | def | Majimon, LunaMon ve canavar Character karelerini oyun sayfalarina cevirir (hak harcamaz): |
| 1020–1025 | `death_start(key, count)` | def | Olum klibinin oyuna giren ilk karesi. Uretilmis klipte (DEATH_FULL kare) ilk kareler duran poz ve vurus izidir: |
| 1028–1059 | `death_trim(keys)` | def | PixelLab'teki olum animasyonlarindan vurus izi tasiyan kareleri atar (karar 9 Aralik 2026: duz olum; uretim hakki |
| 1062–1077 | `fx()` | def | Atmosfer partikulleri (GDD 13.1): tools/art_raw/fx/*.png (PixelLab'te uretilen 32 px nesneler, klasor |
| 1084–1086 | `icon_name(key, size)` | def | PixelLab'teki ad: 32 px simgeler "Icon - ...", 64 px arayuz gorselleri "UI - ...". |
| 1089–1104 | `icons_file()` | def | Simge nesnelerini PixelLab hesabinda adlandirir ve klasorune koyar (32 px -> "Majimon 10 - Icons", 64 px -> |
| 1107–1134 | `icons()` | def | Simgeler (GDD 13): tools/art_raw/icons/<anahtar>.png -> game/art. Node simgeleri game/data/nodes.json "icon" |
| 1141–1156 | `vfx_fetch()` | def | Vurus ve skill efektleri (GDD 13.1): PixelLab VFX aracinda kurulup "My effects"e kaydedilen efektlerin |
| 1159–1192 | `vfx()` | def | Efekt sayfalari -> game/art/vfx/<anahtar>.png (kareler tek sirada) ve index.json (kare sayisi, hucre |
| 1195–1236 | `cutout(im, keep_pockets, tol, pocket_min)` | def | Kenardan baslayan beyaz zemini seffaf yapar; kapali beyaz cepleri (>= pocket_min piksel) de temizler. |
| 1239–1294 | `process(group)` | def | Ham ciktilari oyun dosyalarina cevirir (sprite: kesme + dis cizgi duzeltmesi + kirpma + ayna; kart: yalniz dis zemin). |
| 1297–1322 | `sheet(group, raw, out_dir)` | def | Grup icin etiketli inceleme tablosu (koyu damali zemin; ham ya da islenmis). |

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

### tools/audio_import.py (488 satır)

_Ses hatti (GDD 13.3, TECHNICAL 4.22): tools/audio.json tarifleri -> PixelLab -> tools/audio_raw/ -> game/audio/._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 40–41 | `load_recipe()` | def |  |
| 44–47 | `load_manifest()` | def |  |
| 50–53 | `save_manifest(m)` | def |  |
| 56–59 | `field(text, name)` | def | 'name: value' satirinin degeri (yoksa None). |
| 62–145 | **§ make / pick: PixelLab uretimleri** | bolum |  |
| 65–81 | `_create(tool, args, tries)` | def | Uretim baslatir; ayni anda calisan is siniri doluysa bir is bitene dek bekleyip yeniden dener. |
| 84–115 | `make(kind, keys)` | def |  |
| 118–143 | `pick(keys)` | def | Muzik: indirilmis iki denemeden olcuyle birini secer ve onun dongu uretimini baslatir. |
| 146–224 | **§ fetch: indirilecek baglantilar (CDN) ve ham dosyalar** | bolum |  |
| 149–153 | `_download(url, path)` | def |  |
| 156–202 | `fetch()` | def |  |
| 205–222 | `_loop_points(text)` | def | get_music metninden dongu baslangici ve sonu (sn). |
| 225–488 | **§ Olcum ve isleme (yerel)** | bolum |  |
| 228–241 | `read_wav(path)` | def |  |
| 244–251 | `decode(path)` | def | WAV ya da MP3 -> (ornekler [n, kanal], ornekleme hizi). MP3 macOS afconvert ile gecici WAV'a cozulur. |
| 254–255 | `db(x)` | def |  |
| 258–275 | `analyze(path)` | def |  |
| 278–285 | `write_wav(path, mono, sr)` | def |  |
| 288–312 | `process_sfx(src, dst, max_s)` | def |  |
| 321–347 | `_frames(buf)` | def | MP3 (Layer III) cercevelerinin [(konum, uzunluk)] listesi ve ornekleme hizi. |
| 350–389 | `trim_mp3_loop(src, dst, loop_end)` | def | MP3'u loop_end'de keser: o ornegi iceren cerceveye kadar tutar, fazlasini LAME basligindaki son dolguya yazar |
| 392–432 | `process()` | def |  |
| 435–447 | `seam_score(path, ls, le)` | def | Dongu dikisinin purussuzlugu: loop_end oncesi ve loop_start sonrasi 0,3 sn'nin RMS farki (dB) + spektrum farki. |
| 450–460 | `report()` | def |  |
| 463–468 | `redo(keys)` | def |  |

### tools/build_excel.py (1101 satır)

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
| 587–693 | **§ 10) Nodelar + Node_Seviyeleri** | bolum |  |
| 610–615 | `chain_target(n)` | def | Basamak kurali (content.apply_chain_prices) bu Node'a uygulaniyorsa ust basamak, yoksa None. |
| 694–754 | **§ 11) Rebirth** | bolum |  |
| 755–795 | **§ 12) Kartlar** | bolum |  |
| 796–921 | **§ 13) Simulasyon** | bolum |  |
| 922–985 | **§ 14) Akis_Kontrol** | bolum |  |
| 986–1101 | **§ 15) Oyun_Metinleri — OYUN TAMAMEN INGILIZCE (GDD §0.2, §14.6, §21)** | bolum |  |
| 1033–1098 | `inject_cached_values(path)` | def |  |

### tools/build_gdd.py (876 satır)

_GDD v2.0 ureticisi._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 26–83 | **§ Sayi bicimleri** | bolum |  |
| 32–55 | `num(x, sig)` | def | Oyunun sayi bicimi (§12.3): <1000 tam/ondalik, sonra K..Dc, sonra bilimsel. |
| 58–67 | `pval(v)` | def |  |
| 70–71 | `pct(v, d)` | def |  |
| 74–81 | `md_table(header, rows)` | def |  |
| 84–117 | **§ Yardimci veri** | bolum |  |
| 98–100 | `class_name(cid)` | def |  |
| 103–115 | `req_tr(req)` | def |  |
| 118–206 | **§ X: skalerler** | bolum |  |
| 121–125 | `endless_first(floor)` | def |  |
| 207–738 | **§ T: tablolar** | bolum |  |
| 210–226 | `T_identity()` | def | TABLES['identity'] girdisi |
| 229–236 | `T_climb()` | def | TABLES['climb'] girdisi |
| 239–246 | `T_climb_zones()` | def | TABLES['climb_zones'] girdisi |
| 249–254 | `T_stamina()` | def | TABLES['stamina'] girdisi |
| 257–266 | `POLICY_TR` | sabit |  |
| 269–280 | `T_playtest()` | def | TABLES['playtest'] girdisi |
| 283–290 | `T_stamina_steps()` | def | TABLES['stamina_steps'] girdisi |
| 293–301 | `T_enemy_roles()` | def | TABLES['enemy_roles'] girdisi |
| 304–310 | `T_wave_pattern()` | def | TABLES['wave_pattern'] girdisi |
| 313–321 | `T_floor_table()` | def | TABLES['floor_table'] girdisi |
| 324–328 | `T_boss_abilities()` | def | TABLES['boss_abilities'] girdisi |
| 331–335 | `T_stats()` | def | TABLES['stats'] girdisi |
| 338–367 | `T_classes()` | def | TABLES['classes'] girdisi |
| 370–376 | `T_passives()` | def | TABLES['passives'] girdisi |
| 379–385 | `T_fusions()` | def | TABLES['fusions'] girdisi |
| 388–394 | `T_upgrade_lines()` | def | TABLES['upgrade_lines'] girdisi |
| 397–402 | `T_upgrade_curve()` | def | TABLES['upgrade_curve'] girdisi |
| 405–409 | `T_unit_cost()` | def | TABLES['unit_cost'] girdisi |
| 412–414 | `T_wares()` | def | TABLES['wares'] girdisi |
| 417–428 | `T_node_summary()` | def | TABLES['node_summary'] girdisi |
| 431–434 | `eff_tr(n)` | def |  |
| 437–457 | `T_nodes(branches)` | def |  |
| 460–474 | `T_rebirth_gates()` | def | TABLES['rebirth_gates'] girdisi |
| 477–495 | `T_cycles()` | def | TABLES['cycles'] girdisi |
| 498–505 | `T_rebirth_nodes()` | def | TABLES['rebirth_nodes'] girdisi |
| 508–522 | `T_rarity()` | def | TABLES['rarity'] girdisi |
| 525–530 | `T_cards()` | def | TABLES['cards'] girdisi |
| 533–540 | `T_regions()` | def | TABLES['regions'] girdisi |
| 543–545 | `mm(k, f)` | def |  |
| 548–585 | `T_sim_summary()` | def | TABLES['sim_summary'] girdisi |
| 588–603 | `T_boss_runs()` | def | TABLES['boss_runs'] girdisi |
| 606–615 | `T_endless_progress()` | def | TABLES['endless_progress'] girdisi |
| 618–619 | `T_glossary()` | def | TABLES['glossary'] girdisi |
| 622–623 | `T_ui_strings()` | def | TABLES['ui_strings'] girdisi |
| 626–627 | `T_story_strings()` | def | TABLES['story_strings'] girdisi |
| 630–632 | `T_achievements()` | def | TABLES['achievements'] girdisi |
| 635–640 | `T_class_prices()` | def | TABLES['class_prices'] girdisi |
| 643–645 | `T_game_achievements()` | def | TABLES['game_achievements'] girdisi |
| 648–649 | `T_strings_nodes()` | def | TABLES['strings_nodes'] girdisi |
| 652–653 | `T_strings_rb()` | def | TABLES['strings_rb'] girdisi |
| 656–657 | `T_strings_cards()` | def | TABLES['strings_cards'] girdisi |
| 660–677 | `T_strings_misc()` | def | TABLES['strings_misc'] girdisi |
| 682–699 | `SFX_WHEN` | sabit | Sesin ne zaman caldigi (game/autoload/audio.gd::_connect_events ile ayni; belge metni) |
| 703–709 | `T_sfx()` | def | TABLES['sfx'] girdisi |
| 712–721 | `T_music()` | def | TABLES['music'] girdisi |
| 724–736 | `TABLES` | sabit |  |
| 739–773 | **§ Birlestirme** | bolum |  |
| 742–760 | `fill(text)` | def |  |
| 763–771 | `build_md()` | def |  |
| 774–876 | **§ Markdown -> blok JSON (md2docx.js girdisi)** | bolum |  |
| 777–795 | `inline(s)` | def | '**kalin**' ve '`kod`' -> [{t, b, c}] |
| 798–805 | `split_row(line)` | def |  |
| 808–864 | `md_to_blocks(md)` | def |  |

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

### tools/content.py (2084 satır)

_MAJIMON — TEK VERI KAYNAGI (Single Source of Truth)_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 15–15 | `VERSION` | sabit |  |
| 17–325 | **§ 1) GLOBAL PARAMETRELER** | bolum |  |
| 20–324 | `PARAMS` | sabit |  |
| 326–342 | **§ 2) DUSMAN ROLLERI (Ön Sıra, Tank, Arka Sıra, Sürü, Boss)** | bolum |  |
| 329–336 | `ENEMY_ROLES` | sabit |  |
| 339–339 | `WAVE_PATTERN` | sabit | Dalga deseni: wave w (0..9), slot i -> role = WAVE_PATTERN[(w + 3*i) % 10] |
| 341–341 | `ROLE_UNLOCK_FLOOR` | sabit | Rollerin ilk gorulmeye basladigi kat (oyunun cok basinda sadece Ön Sıra gelir) |
| 343–471 | **§ 3) MAJIMON SINIFLARI (9)** | bolum |  |
| 349–422 | `CLASSES` | sabit | dmg: vurus basi hasar, rate: vurus/sn, crit: TABAN kritik sansi (tavan degil!) |
| 425–425 | `UNIT_DMG_SCALE` | sabit | Dusuk sayili baslangic (kullanici karari 2026-12-08): sinif vurus hasarlari x0.25 olceklenir (NajiMon 2.5, FajiMon 4 ..… |
| 428–428 | `CLASS_BY_ID` | sabit |  |
| 429–429 | `ELEMENTS` | sabit |  |
| 433–442 | `PASSIVES` | sabit | Pasifler: taban deger (Pasif Upgrade seviyesi L ile: deger = taban * (1 + 0.10*L)) |
| 445–452 | `UPGRADE_LINES` | sabit | Realm Upgrade menusu satirlari (MonCoin) — taban fiyat; fiyat(L) = taban * 1.25^L (L = mevcut seviye) |
| 456–469 | `WARES` | sabit | Tuccarin mallari (Denge v4 adim 5): run boyu suren bonuslar; ayni mal ust uste alinirsa bonus TOPLANIR (tek kaynak "sho… |
| 470–470 | `WARE_BY_ID` | sabit |  |
| 472–1044 | **§ 4) NORMAL NODE AGACI (92 Node)** | bolum |  |
| 487–494 | `N(id, branch, tier, d, l, parent, max_lv, cost, r, effects, name, desc_tr, desc_en, currency, sim_w, sealed_until_rebirth, unlocks, excludes, needs, per_class, req_rebirth, grid)` | def | Konum: dal-yerel (derinlik d, serit l). Donusum: N:(l,-d) E:(d,l) W:(-d,l) S:(l,d) ; root (0,0); naji: KD diyagonal; |
| 498–810 | `NODES` | sabit |  |
| 811–811 | `NODE_BY_ID` | sabit |  |
| 816–828 | `NODE_ICON_BY_STAT` | sabit | Node simgeleri (GDD 13, karar 10 Aralik 2026): simge Node'un DALINA gore degil VERDIGI OZELLIGE gore secilir. |
| 829–838 | `NODE_ICON_BY_ID` | sabit | ozel simgeler: takaslar, baglar ve ayni ozelligin ust basamaklari |
| 841–857 | `node_icon(n)` | def | Node'un simge anahtari: ozel kayit -> sinif Node'lari (Unlock = temel sprite, Evolve = Evolved sprite, |
| 860–868 | `round_price(x)` | def | Fiyat yuvarlama (her seviye AYRI yuvarlanir): <100 tam sayi; >=100 ilk 2 anlamli basamak (1234 -> 1200). |
| 874–897 | `NODE_TF` | sabit | Hedef efektif kat (tf): Node'un 1. seviyesinin "tipik oyuncu" tarafindan alinmasi beklenen kat. |
| 901–916 | `NODE_LEVEL_TF` | sabit | Yeni Node'larin (Denge v4 adim 6) seviye hedef katlari: content_levels.json'da (calibrate.py) kaydi olmayan Node'lar ic… |
| 919–931 | `node_cost_log10(tf)` | def |  |
| 934–935 | `node_cost_from_tf(tf)` | def |  |
| 938–944 | `apply_node_tf()` | def |  |
| 947–978 | `apply_level_costs()` | def | content_levels.json (calibrate.py ciktisi) varsa: her seviyenin hedef kati -> o seviyenin fiyati. |
| 981–981 | `CHAIN_MAX_GAP` | sabit | ust basamagin ilk fiyati alt basamagin ilk fiyatinin en cok bu kati ise zincir kurali uygulanir |
| 984–991 | `node_chain_child(n)` | def | Ayni ailenin bir ust basamagi (endurance_1 -> endurance_2), yalnizca dogrudan cocugu ise; yoksa None. |
| 994–1014 | `apply_chain_prices()` | def | Kullanici karari (10 Aralik 2026 (2)): ust basamagin ilk seviyesi, alt basamagin SON IKI seviyesinin fiyatlari |
| 1017–1017 | `NODE_BY_ID_EARLY` | sabit |  |
| 1023–1042 | `node_grid_pos(n)` | def | Dal-yerel (d,l) -> Godot agac ekraninda izgara (x,y). 1 izgara = 96 px onerilir. |
| 1045–1102 | **§ 5) REBIRTH NODE AGACI (16 RC Node + Crown of Eternity + Eternal Power)** | bolum |  |
| 1048–1101 | `REBIRTH_NODES` | sabit |  |
| 1103–1171 | **§ 6) ROGUELITE KARTLARI (42)** | bolum |  |
| 1107–1107 | `RARITIES` | sabit | Nadirlik agirliklari (toplam 100). Card Luck I/II ve Mythic Awakening asagidaki delta'lari ekler. |
| 1108–1108 | `RARITY_BASE_WEIGHTS` | sabit |  |
| 1109–1109 | `CARD_LUCK_1_DELTA` | sabit |  |
| 1110–1110 | `CARD_LUCK_2_DELTA` | sabit |  |
| 1111–1111 | `MYTHIC_AWAKENING_MYTHIC_WEIGHT_MULT` | sabit |  |
| 1112–1112 | `RARITY_COLORS` | sabit |  |
| 1115–1117 | `C(id, rarity, name, req, max_stack, effects, desc_tr, desc_en, sim_value)` | def |  |
| 1120–1169 | `CARDS` | sabit | req: None \| "class:<id>" (temel/evolved/fusion herhangi bir formu sahnede) \| "classes:a+b" \| "elements>=3" \| "mythic_aw… |
| 1170–1170 | `CARD_BY_ID` | sabit |  |
| 1172–1205 | **§ 7) FUSION KATALOGU (28) — her tarif teknik olarak NovajiMon + 2 farkli Evolved** | bolum |  |
| 1175–1204 | `FUSIONS` | sabit |  |
| 1206–1286 | **§ 8) BOLGELER (20) ve CANAVARLAR (100)** | bolum |  |
| 1210–1271 | `REGIONS` | sabit | advantage: o bolgede +%20 hasar alan Majimon ailesi (temel+evolved+o elementi iceren fusion) |
| 1274–1285 | `BOSS_ABILITIES` | sabit | Boss yetenek sablonlari (Godot: BossAbility kaynaklari). Sayilar boss'un normal vurus hasarina gore. |
| 1287–1309 | **§ 9) PACING HEDEFLERI (simulasyon kabul kriterleri)** | bolum |  |
| 1290–1308 | `TARGETS` | sabit |  |
| 1310–1412 | **§ 10) STAT SOZLUGU (Godot StatSystem bunu okur)** | bolum |  |
| 1320–1410 | `STAT_DEFS` | sabit | kind: |
| 1413–2084 | **§ 11) OYUN DILI ve OYUN ICI METINLER — OYUN TAMAMEN INGILIZCEDIR** | bolum |  |
| 1419–1419 | `GAME_LANGUAGE` | sabit | Kullanici karari (2026-12-07): oyuncunun gordugu HER metin Ingilizcedir (UI, hikaye, aciklamalar, basarimlar, |
| 1421–1421 | `EN_ALLOWED_NON_ASCII` | sabit | Ingilizce metinlerde ASCII disinda izin verilen semboller (pixel font bunlari da icermeli; GDD §13.1) |
| 1423–1432 | `PASSIVE_TEXT_EN` | sabit |  |
| 1436–1447 | `BOSS_ABILITY_EN` | sabit |  |
| 1452–1453 | `REGION_THEME_EN` | sabit |  |
| 1457–1457 | `ROLE_NAME_EN` | sabit |  |
| 1461–1463 | `CLASS_HIT_TYPE_EN` | sabit |  |
| 1467–1468 | `ELEMENT_NAME_EN` | sabit |  |
| 1469–1470 | `RARITY_NAME_EN` | sabit |  |
| 1473–1880 | `UI_STRINGS` | sabit | Oyuncuya gorunen arayuz metinleri. {ad} = calisma zamaninda doldurulan deger (Godot: tr(key).format({...})). |
| 1883–1902 | `STORY_STRINGS` | sabit | Hikaye metinleri (GDD §11). Ara sahne panelleri bu satirlari altyazi olarak kullanir. |
| 1906–1938 | `ACHIEVEMENTS` | sabit | Steam basarimlari (31). condition: GameData/AchievementSystem'in okudugu kosul (kayit alanlari §14.3). |
| 1942–1978 | `GAME_ACHIEVEMENTS` | sabit | Yalnizca oyun ici basarimlar (kullanici karari 10 Aralik 2026 (2)): Steam'e gitmez, Ana Menu > Achievements ekraninda |
| 1981–1999 | `ACH_ICON` | sabit | Basarim simgesi (tools/art_icons.json anahtari) ve ne zaman gorunur oldugu. reveal: "" her zaman; "rebirth" ilk |
| 2000–2006 | `ACH_REVEAL` | sabit |  |
| 2009–2023 | `GLOSSARY` | sabit | Tasarim terimi (GDD, Turkce) -> oyundaki Ingilizce terim. Oyun metinleri bu terimleri kullanir. |
| 2026–2084 | `game_strings()` | def | Oyuncuya gorunen TUM metinler, Godot anahtar sirasiyla: [(anahtar, Ingilizce metin, kategori)]. |

### tools/crosscheck.py (348 satır)

_crosscheck.py — GDD (md/docx) ↔ Balance Excel ↔ godot_data JSON çapraz denetimi + "oyun yalnızca İngilizce" kuralı._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 33–34 | `ok(cond, label, detail)` | def |  |
| 37–42 | `close(a, b, rel)` | def |  |
| 45–46 | `J(name)` | def |  |
| 49–98 | **§ 1) JSON ↔ content.py** | bolum |  |
| 83–89 | `_asc(a, f, F)` | def |  |
| 99–198 | **§ 2) Excel ↔ JSON (önbellek değerleri; Excel açılışta aynı formülleri yeniden hesaplar)** | bolum |  |
| 199–232 | **§ 3) GDD ↔ JSON** | bolum |  |
| 233–248 | **§ 4) GDD docx ↔ md** | bolum |  |
| 249–331 | **§ 5) Dil: OYUN TAMAMEN İNGİLİZCE (GDD §0.2, §14.6, §15.6 test 11, §21)** | bolum |  |
| 256–257 | `bad_chars(t)` | def |  |
| 332–348 | **§ 6) Proje haritasi: docs/CODE_MAP.md guncel ve docs/TECHNICAL.md referanslari cozuluyor** | bolum |  |

### tools/export_json.py (610 satır)

_export_json.py — content.py → godot_data/*.json (+ test_vectors.json, achievements.json, i18n/strings.csv)_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 38–40 | `check(cond, msg)` | def |  |
| 43–171 | **§ 1) Butunluk kontrolleri** | bolum |  |
| 50–56 | `stat_ok(stat)` | def |  |
| 146–155 | `s(key, en)` | def |  |
| 172–264 | **§ 2) Dosyalar** | bolum |  |
| 179–184 | `dump(name, obj)` | def |  |
| 265–541 | **§ 3) Test vektorleri (Formulas.gd, GDD §15.2 / §15.6-A) — simulatorun KENDI fonksiyonlarindan** | bolum |  |
| 271–274 | `tv(fn, args, expect)` | def |  |
| 277–283 | `with_asc(asc, f, *a)` | def |  |
| 354–360 | `class _St` | class | sim.Stats yerine gecen tek statli sahte nesne (yalnizca .a()). |
| 356–357 | `_St.__init__(**kw)` | def |  |
| 359–360 | `_St.a(k)` | def |  |
| 445–458 | `COMBAT_SCENARIOS` | sabit | Savas senaryolari (GDD §15.6-B test 7): sabit ordu, F30/F60/F100'de 20 normal dalga (w = k mod 10), her dalga tam canla. |
| 490–506 | `POWER_SCENARIOS` | sabit | Act 2 guc senaryolari (GDD §4.5, §7.3): Fusion formlari, Star Resonance, Fusion Overdrive, Passive Mastery, bolge |
| 542–551 | **§ 4) i18n/strings.csv (keys,en) — OYUN YALNIZCA INGILIZCE (GDD §0.2, §14.6)** | bolum |  |
| 552–584 | **§ 5) README** | bolum |  |
| 585–610 | **§ 6) game/ kopyasi (Godot projesi = res://; TECHNICAL §6). game/ yoksa atlanir.** | bolum |  |
| 591–607 | `sync_to_game()` | def | godot_data ciktisini game/data, game/i18n ve game/tests altina kopyalar. |

### tools/md2docx.js (219 satır)

_tools/md2docx.js — gdd_blocks.json → "GDD & Balance/Majimon_GDD_v2.0.docx"_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 21–30 | `runsOf(runs, opt = {})` | fn |  |
| 32–34 | `textLen(cell)` | fn |  |
| 36–51 | `colWidths(rows)` | fn |  |
| 56–80 | `makeTable(rows)` | fn |  |
| 169–172 | `hstyle(size, color, before, after)` | fn |  |

### tools/playtest.py (113 satır)

_Oyuncu tipi testi ("tester" raporu): ayni oyunu farkli Node alim aliskanliklariyla oynatir ve nerede tikandigini olcer._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 23–65 | `play(args)` | def | Bir (politika, tohum) oyununu oynatir ve olcumleri dondurur. |
| 68–71 | `avg(rows, key)` | def | Ulasilan tohumlarin ortalamasi ve kac tohumun ulastigi. |
| 74–78 | `fmt(v, n, total, unit)` | def |  |

### tools/sim.py (1696 satır)

_MAJIMON denge simulatoru (referans uygulama)._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 22–380 | **§ 1) TEMEL FORMULLER (Godot: Formulas.gd)** | bolum |  |
| 28–34 | `enemy_floor(F)` | def | Dusman statlarinin hesaplandigi kat. Eternal Ascension egriyi 4L kat geri ceker, ama endless_enemy_floor_min'in |
| 36–38 | `hp_base(F)` | def | Normal dusman taban HP'si: hp_base * hp_growth^(enemy_floor-1). |
| 40–46 | `dmg_base(F)` | def | Normal dusman taban hasari (dusman katina gore); F200 ustunde endless_dmg_growth ile devam eder. |
| 48–50 | `moncoin_base(F)` | def | Gercek kattaki carpansiz On Sira MonCoin dusumu (MonCoinBase(F)). |
| 52–55 | `nodecoin_base(F, overflow)` | def | Kat basina carpansiz NodeCoin; overflow=True ise Node Overflow egimi kullanilir. |
| 57–61 | `round_coin(x)` | def | Fiyat yuvarlama (tam sayi kurali): coin_round_below altinda en yakin tam sayi (yarim yukari, en az 1); ustunde degismez. |
| 63–65 | `round_stat(x)` | def | Can / Stamina gibi havuzlar tam sayidir: en yakin tam sayi (yarim yukari, en az 1). |
| 67–74 | `roll_int(x, roll)` | def | Agirlikli yuvarlama (tam sayi vurus/coin): x'in tam kismi, kesir kismi olasiligiyla +1 (roll: [0,1) rastgele sayi). |
| 77–79 | `region_number(F)` | def | Dongusel olmayan bolge numarasi: 1..20 (F200 ustu 20'de kalir). Stamina tuketimi ve element avantaji bunu kullanir. |
| 81–85 | `horde_size(F)` | def | Suru (GDD 2.3): bir dalga yuvasinin paket boyu. 1. bolge 1, sonra bolge basina +horde_per_region, en cok horde_max. |
| 88–91 | `horde_hp_mult(F)` | def | Suru can carpani (Denge v5, GDD 2.3): uyeler kendi canini tasir, max(1, paket boyu x horde_member_hp). Boss da |
| 94–98 | `act2_ward(F)` | def | Elemental Ward (Denge v5, GDD 3.1): Act 2 canavarlari Fusion olmayan Majimon'un hasarini F100'un ustundeki her |
| 101–105 | `pack_hp_mult(F)` | def | Dalga paketinin can carpani: suru carpani x Act 2'de F100'un ustundeki her bolge icin act2_wave_growth |
| 108–113 | `stamina_drain(F)` | def | Saniyelik taban Stamina tuketimi: 1. bolge stamina_drain_base; r. bolge round(stamina_drain_r2 x growth^(r-2)). |
| 115–117 | `max_stamina(stamina_add, stamina_mult, steps)` | def | Max Stamina = round((stamina_base + duz ek) x yuzde carpani x stamina_step_mult^basamak). |
| 119–123 | `stamina_steps(record_boss)` | def | Max Stamina basamagi: Rekor Boss stamina_step_from_boss'tan itibaren her Region Boss icin 1 (en cok stamina_step_max). |
| 126–128 | `stamina_drain_mult(pct_mult)` | def | Stamina tuketim carpani (Node'lar): en az stamina_drain_min_mult. |
| 130–132 | `region_advantage(F)` | def | Bolge element avantaji: region_advantage_bonus + region_advantage_step x ((bolge-1) // region_advantage_tier). |
| 134–136 | `enemy_hp(F, role_mult)` | def | Bir dusmanin tam sayi cani: round(HP(F) x rol carpani), en az 1. |
| 138–140 | `hero_max_hp(hp_add, vitality_level, hp_mult)` | def | Hero Max HP = round((hero_base_hp + duz ek) x V(L) x yuzde carpani). |
| 142–144 | `fusion_fee(F)` | def | Fusion ucreti: o katin carpansiz taban On Sira dusumunun fusion_fee_front_drops kati (Rebirth/Coin Gain yok). |
| 146–153 | `rebirth_rights(rebirths, record_boss)` | def | Biriken Rebirth hakki (GDD 7.1): bu dongude kesilen Rebirth basamagi Boss'lari (F100, F110 ... F190) eksi |
| 155–157 | `remembered_path_floor(rebirths)` | def | Remembered Path: Rebirth sonrasi (yeni R) kesilmis sayilan en yuksek Boss kati = az once kesilen kapi - 50. |
| 159–164 | `endless_rc_gain(F, rewarded)` | def | Endless RC (GDD §8.1): F200 ustu her yeni 10'luk Boss esiginin ilk kesimi endless_rc_per_threshold RC verir. |
| 166–169 | `asc_charge(F, record_at_start)` | def | Eternal Ascension yuku (GDD §8.2): run basindaki Endless rekorunun en fazla endless_asc_band kat altindaki |
| 171–173 | `endless_cap_bonus(F)` | def | Endless'ta Realm Upgrade tavaninin esnemesi: + endless_upgrade_cap_per_floor x (F - 200). |
| 175–177 | `is_boss_floor(F)` | def | Her 10. kat ve F999 Boss katidir. |
| 179–181 | `is_milestone_floor(F)` | def | Her 50. kat ve F999 Milestone Boss katidir. |
| 183–186 | `region_index(F)` | def | 1..20; Endless (F201+) bolgeleri 1'den itibaren dongusel tekrar eder. |
| 188–192 | `boss_act2_mult(F)` | def | Act 2 Boss dayanikliligi: F100'un ustundeki her bolge icin x boss_act2_growth (F110 = 1 basamak ... F200 = 10; |
| 195–199 | `boss_hp(F)` | def | Boss HP'si = taban HP x boss_hp_mult (Milestone ise ek carpan) x Act 2 carpani x suru carpani (Denge v5: Boss |
| 201–203 | `boss_coin_mult(F)` | def | Boss coin carpani (Milestone ise ek carpan). |
| 205–207 | `upg_dmg_mult(L)` | def | Upgrade hasar egrisi M(L) (Mouse Attack / Majimon Damage). |
| 209–211 | `upg_hp_mult(L)` | def | Hero Vitality egrisi V(L). |
| 213–215 | `upg_passive_mult(L)` | def | Pasif Upgrade egrisi P(L) = 1 + linear*L. |
| 217–222 | `upgrade_cost(line, L, cap)` | def | Realm Upgrade satirinin (L+1). seviyesinin fiyati (L = mevcut seviye; round_coin ile tam sayi). |
| 224–226 | `skill_mastery_mult(L)` | def | Skill Mastery (sk:<sinif>) egrisi: o sinifin skill hasari x(1 + bonus x L). |
| 228–230 | `shop_floor(F)` | def | Bu katin sonunda Tuccar gelir mi (savasilan katlarda; F5, F15, ...). |
| 232–234 | `ware_price(unit, price, count)` | def | Tuccar malinin fiyati: unit = teklifin geldigi katin toplam MonCoin geliri; count = bu run'da ayni maldan alinan. |
| 236–238 | `unit_cost(k)` | def | Bir sinifin k. biriminin carpansiz MonCoin fiyati (yuvarlanmamis egri). |
| 240–242 | `class_cost_mult(price, step, k)` | def | Sinifin fiyat carpani: taban carpan x adim^k (ucuz baslayip dik artan / pahali baslayip yumusak artan siniflar). |
| 244–246 | `class_price_mult(cid, k)` | def |  |
| 248–252 | `auto_strike_rate(level, speed_all)` | def | Auto-Strike vurus/sn: adim x (1 + seviye) x Attack Speed, tavan normal oyuncu hizinin auto_strike_max_mult kati. |
| 254–256 | `mouse_rate(level, speed_all)` | def | Beklenen Mouse vurus/sn: oyuncu elle tiklar (normal hiz x isabet); Auto-Strike bunu gecince o sayilir. |
| 258–260 | `unit_price(k, cost_mult)` | def | Odenen birim fiyati: round_coin(UnitCost(k) x Recruiter carpani). |
| 262–266 | `node_level_cost(node, L)` | def | L = satin alinacak seviye (1..max). Fiyat her seviye icin AYRI yuvarlanir (inceleme maddesi). |
| 268–280 | `floor_coin_units(density, F, waves)` | def | Bir kattaki ilk `waves` dalganin (varsayilan 10) toplam coin carpani (Front = 1.0). Temel yuva sayisi + Wave Density. |
| 282–288 | `blitz_cruise_len(blitz_level, swift_return)` | def | Blitz'in Rekor Boss'un kac kat altinda bittigi (Cruise uzunlugu); Blitz Path seviyesi 0..5 tabloya bakar. |
| 291–293 | `blitz_last_floor(record_boss, blitz_level, swift_return)` | def | Blitz bolgesinin son kati (0 = Blitz yok). Blitz F1..bu kat arasindadir. |
| 296–298 | `head_start_moncoin(F, density, floors)` | def | Head Start (GDD 6): run'in baslangic katinin `floors` katlik MonCoin geliri (carpanlardan once). |
| 302–305 | `rebirth_enemy_dmg_mult(rebirths)` | def | Rebirth basina dusman hasari: x rebirth_enemy_dmg_mult^R (R0'da 1). Rebirth'in MonCoin carpani ana karakterin |
| 308–314 | `hero_skills(profile)` | def | Acik ana karakter yetenekleri (GDD 3.10): [nova, rally, guard]. skill_unlock_boss[i] katinin Boss'u bir kez kesilince |
| 317–347 | `with_hero_skills(pw, profile, boss)` | def | Savas gucune oyuncunun ELLE kullandigi seylerin ortalama etkisini ekler (sim oyuncusu: sim_skill_use verim, |
| 350–352 | `chest_bonus()` | def | Savasilan bir katin sandiktan gelen ortalama ek coin payi (sim oyuncusu sim_chest_collect kadarini toplar). |
| 358–365 | `resolve_after_run(resolve, new_boss, lost)` | def | Run bitince Resolve yuku (GDD 2.4): bu run'da yeni bir Region Boss kesildiyse 0; run yenilgiyle (olum, yorulma) |
| 368–371 | `trail_waves(trail_thin)` | def | Trail Memory ile gecilmis bir katin dalga sayisi: round_half_up(10 x (1 - azaltma)), azaltma tavanli. |
| 374–378 | `trail_coin_scale(density, F, waves)` | def | Seyreltilmis katta oldurme basina coin carpani: katin toplam coin'i 10 dalgadaki ile ayni kalir. |
| 381–617 | **§ 2) PROFIL ve RUN DURUMU** | bolum |  |
| 384–437 | `class Profile` | class |  |
| 385–413 | `Profile.__init__()` | def |  |
| 415–417 | `Profile.record_boss()` | def | Rekor Boss: bu dongude kesilen en yuksek Boss kati (0 = yok). Boss Pass ve Blitz buna gore calisir. |
| 419–421 | `Profile.lv(nid)` | def | Node seviyesi (alinmamissa 0). |
| 423–428 | `Profile.max_floor()` | def | Cikilabilecek en yuksek kat: ilk Rebirth'e kadar Act 1 sonu (F100), sonra Act 2 sonu (F200), Crown ile F999. |
| 430–433 | `Profile.gate_floor()` | def | Siradaki Rebirth basamagi: Boss'u kesilince 1 Rebirth hakki veren kat (100 + 10*R). Yalniz R0'da (F100, |
| 435–437 | `Profile.rebirth_rights()` | def | Bu dongude biriken, henuz kullanilmamis Rebirth hakki. |
| 440–481 | `class RunState` | class |  |
| 441–481 | `RunState.__init__(start_floor)` | def |  |
| 489–492 | `PCT_STATS_PREFIX` | sabit |  |
| 495–497 | `is_pct(stat)` | def | Stat carpimsal (pct) mi? Ayni kaynak toplanir, farkli kaynaklar carpilir. |
| 500–531 | `class Stats` | class |  |
| 501–503 | `Stats.__init__()` | def |  |
| 505–517 | `Stats.put(source, stat, value)` | def | Bir kaynaktan stat ekler; 'stat:a+b' iki ayri sinif statina bolunur. |
| 519–527 | `Stats.mult(stat)` | def | pct statin carpani: kaynak basina (1+toplam) degerlerinin carpimi. |
| 529–531 | `Stats.a(stat, default)` | def | Toplamsal statin degeri (add/count/flag). |
| 534–544 | `present_classes(run)` | def | Sahnede herhangi bir formu bulunan siniflar (kart havuzu filtresi icin). |
| 547–551 | `class_unlocked(profile, cid)` | def | Sinif acik mi (NajiMon: Awakening, digerleri: unlock_<sinif> Node'u). |
| 554–558 | `evolve_unlocked(profile, cid)` | def | Sinifin Evolve Node'u alinmis mi. |
| 561–563 | `passive_active(profile, e)` | def | Elementin pasif Node'u alinmis mi. |
| 566–615 | `build_stats(profile, run)` | def | Profil (Node, Rebirth, Eternal Power) + run (kart, pasif) kaynaklarindan Stats kurar. |
| 618–775 | **§ 4) SAVAS GUCU (Godot: ArmyPower.gd) — sim icin yaklasik ST/AoE ayrimi** | bolum |  |
| 622–625 | `crit_factor(chance, cdmg)` | def | Kritik beklenti carpani: 1 + sans x (kritik hasar - 1), sans tavanli. |
| 628–773 | `compute_power(profile, run, st, F, vs_boss)` | def | Doner: dict(mouse_st, mouse_aoe[list], maj_st, maj_aoe[list], mark, shred, execute, cc, hp, regen, dr) |
| 776–924 | **§ 5) DALGA ve BOSS SAVASI (zaman adimli, dt=0.1 sn)** | bolum |  |
| 782–784 | `army_total_dps(pw)` | def | Ordunun tum hedeflere toplam saniyelik hasari (tek hedef + AoE yuvalari). |
| 787–790 | `overrun(enemies, pw)` | def | Ezici guc (Overrun): toplam DPS, katin toplam canini overrun_s icinde eritiyor mu (kat aninda duser). |
| 793–811 | `make_wave(F, w, density, enemy_speed_mult, execute, rebirths)` | def | Bir dalganin dusman listesini dalga deseninden uretir (rol acilis katlari uygulanir; Rebirth carpani hasarda). |
| 814–922 | `fight(enemies, pw, run, profile, st, F, is_boss, rage, boss_regen, time_cap, harmless, kit)` | def | Doner: ('win'\|'dead'\|'stall', sure, oldurulenler listesi). harmless=True: Blitz, dusmanlar hasar vermez. |
| 925–1061 | **§ 6) RUN-ICI SATIN ALMA POLITIKASI (Auto-Upgrade ile ayni mantik: en ucuz once)** | bolum |  |
| 930–933 | `upgrade_cap(st, profile)` | def | Upgrade seviye tavani (taban + Node + Rebirth basina). |
| 935–937 | `evolve_req(profile, st)` | def | Evolve icin gereken birim sayisi (alt sinirli). |
| 940–1024 | `spend(profile, run, st, F)` | def | Otomatik harcama algoritmasi (GDD §5.4): Upgrade, birim, Evolve sirasiyla MonCoin harcar. |
| 1027–1059 | `fuse_all(profile, run, F)` | def | Uygun tum Fusion tariflerini ucretiyle yapar (ucret = 20 x MonCoinBase(F)). |
| 1062–1165 | **§ 7) KART TEKLIFI (Godot: CardOffer.gd)** | bolum |  |
| 1066–1075 | `rarity_weights(profile, st)` | def | Card Luck seviyeleri ve Mythic Awakening ile nadirlik agirliklari. |
| 1078–1097 | `card_eligible(card, profile, run)` | def | Kart teklif havuzuna girebilir mi (yigin tavani ve gereksinim). |
| 1100–1122 | `make_offer(profile, run, st, n_choices, rng)` | def | Agirlikli, kopyasiz kart teklifi uretir. |
| 1128–1138 | `pick_card(offer)` | def | Sim oyuncusunun kart secim politikasi (nadirlik + guc etkisi puani). |
| 1141–1147 | `pick_card_auto(offer)` | def | Auto-Pick Cards kurali (oyundaki CardOffer.auto_pick ile ayni): en yuksek nadirlik, esitlikte en soldaki. |
| 1150–1163 | `grant_card_pick(profile, run, st, rng, choose, auto)` | def | Kart teklifi uretip birini secer ve run'a ekler (auto=True: Auto-Pick Cards kurali). |
| 1166–1480 | **§ 8) BIR RUN (Godot: RunManager.gd)** | bolum |  |
| 1178–1181 | `boss_mutatecoin(profile)` | def | Region Boss ilk kesiminde dusen MutateCoin: temel / Mutate Abundance I / Mutate Abundance II. |
| 1184–1185 | `rebirth_mc_mult(profile)` | def |  |
| 1187–1188 | `rebirth_nc_mult(profile)` | def |  |
| 1191–1208 | `boss_fight(profile, run, st, F, espeed)` | def | F katinin Region Boss savasi (kit, yenilenme, ofke dahil). Doner: (sonuc, sure, oldurulenler, guc). |
| 1211–1439 | `do_run(profile, rng, start_floor, verbose)` | def | Tek bir run'i bastan sona oynatir (Momentum Climb: Blitz / Cruise / yeni katlar, Boss, olum / Stamina bitimi / kapi). |
| 1442–1478 | `finish_run(profile, run, verbose, rebirth)` | def | Run sonu: NC/Ascension/rekor guncellemesi ve istatistikler. |
| 1481–1650 | **§ 9) NODE / MC / RC SATIN ALMA POLITIKASI** | bolum |  |
| 1485–1487 | `MC_PRIORITY` | sabit |  |
| 1488–1491 | `RC_PRIORITY` | sabit |  |
| 1494–1504 | `node_available(profile, n)` | def | Node satin alinabilir mi (maks seviye, muhur, ust Node). |
| 1520–1527 | `nc_candidates(profile)` | def | Alinabilir NodeCoin seviyeleri: (fiyat, node) listesi. |
| 1530–1559 | `pick_node(profile, cands)` | def | Politikaya gore siradaki NodeCoin seviyesini secer; (fiyat, node) ya da None (alim yok). |
| 1562–1579 | `buy_mc_nodes(profile)` | def | MutateCoin Node'lari: oncelik sirasiyla, ust Node'u alinmis olanlar. Alinan sayiyi dondurur. |
| 1582–1614 | `buy_nodes(profile)` | def | Sim oyuncusunun Node alim politikasi; politika profile.policy (NODE_POLICIES). |
| 1617–1621 | `grant_rebirth_steps(profile, steps)` | def | Rebirth basamaklarini isler: sayac ve basamak basina RC (sifirlama yapmaz). |
| 1624–1648 | `do_rebirth(profile)` | def | Rebirth: biriken haklarin hepsi birden kullanilir (sayac, RC), sonra sifirlamalar ve korunan degerler. |
| 1651–1696 | **§ 10) TAM OYUN SIMULASYONU** | bolum |  |
| 1655–1669 | `simulate(seed, max_hours, stop_after_crown, verbose, policy, max_runs)` | def | Tek tohumla tam oyun simulasyonu (Crown'a, sure sinirina ya da run sinirina kadar); policy: NODE_POLICIES. |
| 1672–1684 | `summarize(prof)` | def | Simulasyon profilinden ozet metrikleri (saatler, Boss basina run, oranlar) cikarir. |

### tools/sim_report.py (186 satır)

_Dondurulmus dengenin simulasyon raporu -> tools/sim_results.json_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 21–29 | `one(seed)` | def |  |
| 32–56 | `endless_probe(seed)` | def | F200 sonrasi: Crown alindiktan sonra ENDLESS_EXTRA_H saat daha oyna; ulasilan kat ve RC. |
| 65–70 | `_dev_snapshot(prof)` | def | Sim oyuncusunun profili, Godot DevSaves'in yukleyecegi bicimde. |
| 73–110 | `dev_profiles(seed)` | def | F12 test profilleri (GDD §12.5): sim oyuncusunun Rekor Boss'u F50 / F90'a ilk ulastigi, ilk Rebirth'i yaptigi, |
| 117–133 | `playtest_rows(pool)` | def | Oyuncu tipi testi (playtest.py): her Node alim aliskanligi icin ozet satir. |
| 136–152 | `climb_stats(seeds)` | def | Momentum Climb: Rekor Boss bandina gore yeniden tirmanis (Rekor Boss'un ustune cikis) suresi ve Blitz payi. |

## 4. game/ (Godot projesi)

### game/autoload/audio.gd (407 satır)

_extends Node — Sound and music (GDD 13.3, TECHNICAL 4.22). Data: res://audio/index.json (tools/audio_import.py). Sound effects come_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 7–8 | `INDEX` | const | Generated sound table (see tools/audio.json for what each field means). |
| 9–10 | `POOL` | const | Players in the sound pool (the mixer's max_voices caps how many sound at once). |
| 11–12 | `DENSITY_DB` | const | Same-sound density: every copy already playing lowers a new one by this much (dB), so a crowd stays one layer. |
| 13–14 | `AUTO_DB` | const | Auto-Strike's landing is this much softer than a click's (automation stays in the background). |
| 15–16 | `UI_CLICK_WINDOW` | const | A sound effect started within this many seconds of a UI button press replaces the plain click. |
| 17–19 | `SCREEN_KEYS` | const | Script file name of a screen -> screen_music key. |
| 54–76 | `_ready()` | func | Builds the sound pool and the two music players, loads the index and connects the game events. |
| 79–83 | `_exit_tree()` | func | On quit: stops every player and lets the streams go (nothing plays or stays loaded past the tree). |
| 86–92 | `stop_all(mute := false)` | func | Silences every sound and the music at once; mute also keeps anything new from starting (quit, tests). |
| 95–123 | `_load_index()` | func | Reads index.json and loads every stream that exists (music loops from loop_start to the file's end). |
| 126–128 | `_now()` | func | Seconds since start, also while paused. |
| 131–199 | `play(id: StringName, db_add := 0.0)` | func | Plays sound `id` unless its cooldown or voice limit says no; true when it started. |
| 202–211 | `_steal(prio: int)` | func | Oldest playing voice with a lower priority than prio (-1 when every voice matters as much). |
| 214–217 | `duck(amount_db: float, hold_s: float)` | func | Lowers the music by amount_db for at least hold_s (key moments; the largest duck wins). |
| 220–223 | `set_screen(c: Node)` | func | The current screen changed (main.gd::_set_screen); its music follows on the next frame. |
| 226–238 | `wanted_music()` | func | Track the game wants now: Boss fight, the run's region, or the screen's theme ("" keeps what plays). |
| 241–261 | `play_music(id: String)` | func | Crossfades to track id (the old one fades out; a track heard again soon resumes where it stopped). |
| 264–283 | `_process(delta: float)` | func | Every frame: follows the wanted track, runs the crossfade and the music duck (pause lowers it too). |
| 286–291 | `_old_id()` | func | Id of the track the old player still holds (for its gain while it fades out). |
| 297–334 | `_connect_events()` | func | Connects every EventBus signal that makes a sound. |
| 337–344 | `_on_boss_charge(what: StringName, _p: Vector2, _v: float)` | func | The Boss's charged attack: it starts, lands (not broken) or is broken by the player. |
| 347–350 | `_boss_skill()` | func | A Boss ability (decided at the frame's end: when the charged attack started in the same moment, it speaks alone). |
| 353–357 | `_on_hero_hp(hp: float, max_hp: float)` | func | The hero lost health: a dull thud (small regen ticks and full heals are silent). |
| 360–363 | `_on_mouse_landed(_p: Vector2, manual: bool, crit: bool)` | func | A Mouse spell landed: the crit sound replaces the hit; Auto-Strike's hits sound softer than the player's clicks. |
| 366–372 | `_on_majimon_hit(cid: String, _evolved: bool, _enemy: Dictionary, skill: bool, primary: bool)` | func | A Majimon skill landed on its main target: the element's sound (basic attacks are silent; GDD 13.3). |
| 375–384 | `_on_state(state: int)` | func | Run state changes: the Boss appears, or Start Wave ends the Revive stop. |
| 387–395 | `_on_run_ended(reason: StringName, _f: int)` | func | End of a run: victory at the F100 gate or the Crown, silence on Retreat, otherwise defeat. |
| 398–401 | `_on_node_added(n: Node)` | func | Every button clicks softly, unless a more telling sound (buy, Node, card...) started with the same press. |
| 404–407 | `_on_button_pressed()` | func | A button was pressed: the plain click, unless a more telling sound just started. |

### game/autoload/event_bus.gd (92 satır)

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
| 38–39 | `mouse_cast(target: Vector2, manual: bool)` | signal | A Mouse spell left the hero's hand toward a world point (the hero's cast clip); manual = a click, not Auto-Strike. |
| 40–41 | `mouse_landed(pos: Vector2, manual: bool, crit: bool)` | signal | A Mouse spell's damage was dealt (after mouse_struck): manual = a click, crit = it struck at least one critical hit. |
| 42–43 | `run_intro(kind: StringName, seconds: float)` | signal | A fresh run waits `seconds` before its first wave while the hero's intro clip plays (kind: revive or get_up). |
| 44–45 | `damage_dealt(pos: Vector2, amount: float, crit: bool)` | signal | Damage was dealt to an enemy (world position) for floating numbers. |
| 46–47 | `blitz_started(from_floor: int, to_floor: int, seconds: float)` | signal | The Blitz scene started: floors from_floor..to_floor are crossed without a fight in `seconds` (GDD 2.4). |
| 48–49 | `blitz_finished(from_floor: int, to_floor: int, moncoin: float, nodecoin: float)` | signal | The Blitz scene is over: the coins its floors paid in total. |
| 50–51 | `hero_skill_used(id: StringName, seconds: float)` | signal | A hero skill was used (nova / rally / guard); seconds = how long its effect lasts (0 for an instant one). |
| 52–53 | `boss_charge(what: StringName, pos: Vector2, value: float)` | signal | Boss charged attack (GDD 3.4): what = start (weak point at pos, seconds to break it), broken, hit (damage dealt). |
| 54–56 | `auto_strike_toggled(on: bool)` | signal | The Merchant arrived with an offer of wares (GDD 5.4.1). |
| 57–57 | `shop_offered(ware_ids: Array)` | signal |  |
| 58–59 | `ware_bought(ware_id: String)` | signal | A ware was bought from the Merchant. |
| 60–61 | `chest_dropped(pos: Vector2, seconds: float)` | signal | A chest dropped on the field at pos; it waits `seconds` for a click. |
| 62–63 | `chest_opened(pos: Vector2, moncoin: float, nodecoin: float)` | signal | A chest was opened by a click: the coins it paid. |
| 64–65 | `floor_overrun(floor_num: int)` | signal | The army overruns this floor: it falls at once (no Stamina cost, no transition). |
| 66–67 | `majimon_attacked(cid: String, evolved: bool, target: Vector2, skill: bool, bolts: int)` | signal | A Majimon form attacked one target (skill = true for its skill; bolts = volley bolts flying to it); the world view draws the shot. |
| 68–69 | `majimon_hit(cid: String, evolved: bool, enemy: Dictionary, skill: bool, primary: bool)` | signal | A Majimon attack or skill struck an enemy record (primary = its main target; the view plays the hit / skill effect). |
| 70–71 | `boss_ability(id: String)` | signal | The Region Boss used a kit ability (boss_abilities.json id): HUD toast and world effects. |
| 72–73 | `projectile_destroyed(pos: Vector2)` | signal | A Mouse strike shot down a boss projectile (world position). |
| 74–75 | `boss_phase()` | signal | A Milestone Boss entered Phase 2 (GDD 3.4). |
| 76–78 | `card_effect(kind: StringName, pos: Vector2, radius: float)` | signal | A card mechanic fired (kind: chain, kinetic, echo, nova, astral, poison_wave, freeze, frenzy, vampiric) at a world |
| 79–80 | `card_picked(card_id: String, auto: bool)` | signal | A card was added to the run (auto = Auto-Pick). |
| 81–82 | `army_changed()` | signal | Units were bought or a class evolved; stats and the army rebuild. |
| 83–84 | `class_evolved(cid: String, stars: int)` | signal | A class evolved (stars gained this time). |
| 85–86 | `fusion_made(fid: String, stars: int, discovered: bool)` | signal | A Fusion was made (GDD 4.5): recipe id, its stars now, first time in the collection. |
| 87–88 | `rb_bought(id: String)` | signal | A Rebirth node was bought (or an Eternal Power level). |
| 89–90 | `achievement_unlocked(id: String)` | signal | An achievement was unlocked (GDD 14.6); SteamBridge reports it, the toast shows it. |
| 91–92 | `profile_loaded()` | signal | A profile slot was loaded (or started fresh). |

### game/autoload/game_data.gd (131 satır)

_extends Node — Read-only game data loaded once from res://data/*.json (generated by tools/export_json.py)._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `SCHEMA_VERSION` | const | Schema version this build expects in params.json. |
| 6–7 | `DATA_DIR` | const | Folder that holds the generated JSON files. |
| 8–17 | `INT_PARAMS` | const | params.json keys that are written as integers. |
| 47–49 | `_init()` | func | Loads data as early as possible so other autoloads can use it. |
| 52–111 | `load_all()` | func | Loads every data file and builds the lookup indexes; safe to call twice. |
| 114–116 | `stat_kind(stat: String)` | func | Returns the base stat kind ("pct", "add", "count", "flag") of a stat key such as "class_dmg_pct:fire". |
| 119–121 | `region_for_floor(floor_num: int)` | func | Returns the region record (1..20) for a floor. |
| 124–131 | `_read(file_name: String)` | func | Reads and parses one JSON file from DATA_DIR. |

### game/autoload/profile.gd (599 satır)

_extends Node — Persistent player state (GDD 14.3); the single source of truth outside a run. SaveManager writes it._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `TEMPLATE_SLOTS` | const | Node Template slots (GDD 6.1). |
| 6–9 | `STAT_KEYS` | const | Lifetime counters kept in the save (achievements read them). |
| 10–14 | `DEFAULT_AUTOMATION` | const | Automation choices kept in the profile (GDD 5.4): Realm Auto switches, Auto-Fusion Favorite, Fusion Reserve share, |
| 15–21 | `DEFAULT_SETTINGS` | const | Settings that do not change the game (GDD 12.3); the Settings screen edits them. |
| 61–100 | `reset()` | func | Clears everything (new profile). |
| 103–110 | `_ready()` | func | Makes the reset state valid before the first save is read; counts Evolves (and Evolved classes) for the lifetime |
| 113–117 | `new_seed()` | func | A fresh random profile seed (new profile). |
| 120–122 | `run_seed()` | func | Seed of the next run: derived from the profile seed and the run count. |
| 125–131 | `hint_once(id: String)` | func | First call for a hint id returns true and marks it seen (FTUE hints show once per profile, GDD 12.4). |
| 134–136 | `bump(stat: String, v: float = 1.0)` | func | Adds to a lifetime counter. |
| 139–160 | `to_dict()` | func | The profile as save JSON (GDD 14.3 schema); run is added by SaveManager. |
| 163–246 | `from_dict(d: Dictionary)` | func | Restores the profile from save JSON (JSON numbers come back as float: ints are converted). |
| 249–252 | `save_template(i: int)` | func | Stores the current tree in a template slot (GDD 6.1). |
| 255–261 | `apply_template(i: int)` | func | Applies a template: free respec, then the template's node levels bought cheapest first while the balance lasts. |
| 264–272 | `node_stat(stat: String)` | func | Sum of an "add" or "count" stat over the owned Nodes alone (no run, no cards), capped like StatSystem.add. |
| 275–277 | `node_level(id: String)` | func | Current level of a Normal Node (0 if not bought). |
| 280–285 | `record_boss()` | func | Record Boss: highest boss floor killed in this rebirth cycle (0 = none). |
| 288–290 | `has_rb(id: String)` | func | True when a Rebirth node is owned. |
| 293–295 | `class_unlocked(cid: String)` | func | Class is unlocked: NajiMon by the Root, the others by their Unlock node (GDD 4.2). |
| 298–300 | `evolve_unlocked(cid: String)` | func | The class's Evolve node is owned (GDD 4.3). |
| 303–305 | `passive_active(cid: String)` | func | The element's passive node is owned (NajiMon has none; GDD 4.4). |
| 308–310 | `focus_on(cid: String)` | func | True when the class's volley hits one enemy (Focus); false when its bolts split across nearby enemies (Spread). |
| 313–316 | `toggle_focus(cid: String)` | func | Switches a class between Focus and Spread (kept across runs). |
| 319–331 | `backline_classes(count: int)` | func | Classes that may hit the back row directly: the player's picks, filled in class order up to the Backline Focus count. |
| 334–337 | `add_nodecoin(v: float)` | func | Adds NodeCoin earned in a run (written at once, GDD 2.5). |
| 340–343 | `add_mutatecoin(v: int)` | func | Adds MutateCoin. |
| 346–349 | `node_parent_ok(id: String)` | func | True when the parent of a node has at least one level (root has no parent). |
| 352–357 | `node_barred_by(id: String)` | func | Id of an owned node that excludes this one (mutually exclusive paths, GDD 6.6), or "" when none does. |
| 360–366 | `node_next_cost(id: String)` | func | Price of the next level of a node, or -1 when maxed. |
| 369–381 | `can_buy_node(id: String)` | func | True when the next level can be bought now. |
| 384–401 | `buy_node(id: String)` | func | Buys one level of a node; returns true on success. |
| 404–417 | `respec()` | func | Free respec: refunds every node except the root (GDD 6.1). |
| 420–426 | `discover_fusion(fid: String)` | func | Adds a recipe to the Fusion Collection; true when it is new (GDD 4.5). |
| 429–435 | `toggle_favorite(fid: String)` | func | Adds or removes a discovered recipe from the favourites (Auto-Fusion Favorite makes them). |
| 438–440 | `excluded(cid: String)` | func | The class is in Excluded Classes: auto-spend never buys or evolves it (manual buys stay free; GDD 5.4). |
| 443–450 | `toggle_exclude(cid: String)` | func | Adds or removes a class from Excluded Classes. |
| 453–457 | `mutate_tier()` | func | MutateCoin tier of Region Boss first kills: 0 base, 1 Mutate Abundance I, 2 Mutate Abundance II. |
| 460–462 | `rebirth_rights()` | func | Rebirth rights waiting in this cycle (GDD 7.1): one per Rebirth step boss killed (F100, F110 ... F190). |
| 465–467 | `rebirth_ready()` | func | A Rebirth right waits (the Rebirth button stays on the Node screen until it is used; GDD 7.1). |
| 470–479 | `grant_rebirth_steps(steps: int)` | func | Applies Rebirth steps without any reset: the count and the Rebirth Coin of each step (the Crown uses it for rights |
| 482–511 | `do_rebirth()` | func | Rebirth (GDD 7.2, sim.do_rebirth): every waiting right is used at once (count and RC up by that many steps, at |
| 514–519 | `rc_tree_complete()` | func | The 16 RC nodes (Crown and Eternal Power excluded) are all owned. |
| 522–534 | `can_buy_rb(id: String)` | func | A Rebirth node may be bought now: RC enough and parent owned; the Crown comes only with the Relic; Eternal Power |
| 537–555 | `buy_rb(id: String)` | func | Buys a Rebirth node (Eternal Power: one more level); returns success. |
| 558–565 | `take_relic()` | func | F200 boss (GDD 7.4): the Aurelia Sovereign Relic drops and opens the Crown of Eternity (Endless follows). |
| 568–591 | `fill_template(i: int)` | func | Auto-Node Architect (GDD 7.3): buys the selected template's missing levels cheapest first while the balance lasts |
| 594–599 | `_auto_toggle_on(stat: String)` | func | An automation switch starts on when its node is first bought (GDD 18.2). |

### game/autoload/rng.gd (25 satır)

_extends Node — The only sources of randomness: combat, card offers and Twin Evolution._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 9–13 | `seed_run(run_seed: int)` | func | Seeds all three generators from one run seed. |
| 16–18 | `get_states()` | func | Returns the generator states for saving. |
| 21–25 | `set_states(s: Dictionary)` | func | Restores generator states from a save. |

### game/autoload/run_manager.gd (1271 satır)

_extends Node — Run state machine and fixed-step combat loop (GDD 2.3, 15.4, 15.5)._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–6 | `State` | enum | Run states; transitions only through _enter(). Boss Pass is instant (no state of its own). PREP is the Revive stop |
| 7–8 | `Zone` | enum | Momentum Climb zone of the current floor (GDD 2.4); the Blitz floors below the start floor are never played. |
| 10–11 | `DT` | const | Fixed simulation step (60 Hz physics). |
| 12–13 | `SPEND_EVERY_S` | const | Auto-buy looks at the shop at most this often in a fight (seconds; a step-by-step check costs too much with hordes). |
| 64–74 | `_physics_process(_delta: float)` | func | Runs combat steps at the fixed rate, speed times per frame. |
| 77–112 | `start_run(start := 0)` | func | Starts a new run (Revive, GDD 2.4) with 0 Majimon on the chosen start floor (0 = the highest): the Blitz floors below |
| 115–118 | `max_start_floor()` | func | Highest floor a run may start on (GDD 2.4): the first floor after the Blitz floors of the Record Boss. |
| 121–132 | `start_floors()` | func | Floors the Node Tree offers as the start (GDD 2.4): F1, the first floor of every region below the highest start, and |
| 135–153 | `_enter_prep(snap: Dictionary = {})` | func | Revive stop (GDD 2.4): the run waits on its start floor, nothing spawns and no Stamina is spent, until Start Wave or |
| 156–168 | `start_wave()` | func | Start Wave (HUD button, Auto Wave Start): the Revive stop ends; the hero enters at full health and Stamina (purchases |
| 171–173 | `auto_wave_on()` | func | Auto Wave Start (Node + Auto strip switch, GDD 6): the Revive stop ends by itself after auto-buy spent. |
| 176–180 | `begin_intro(kind: StringName)` | func | Revive: holds the fresh run for revive_pause_s while the hero's intro clip plays (real time, display only; the |
| 183–206 | `_reset_run_side()` | func | Clears the per-run helpers of RunManager (combat, army, card timers). |
| 209–232 | `resume(saved: Dictionary)` | func | Continues a saved run from the start of its floor (GDD 14.3): the floor snapshot, then the live card state and |
| 235–243 | `save_dict()` | func | The run part of the save: floor snapshot plus live card state; null between runs. |
| 246–251 | `suspend()` | func | Leaves the Realm for the main menu mid-run: the run stops here (the save resumes it from the floor start). |
| 254–257 | `retreat()` | func | Ends the run safely (Retreat button). |
| 260–262 | `refresh_hero_max_hp()` | func | Recomputes hero max HP after a Vitality change (a whole number, GDD 3.9). |
| 265–268 | `refresh_max_stamina()` | func | Recomputes Max Stamina from Endurance Nodes and the Record Boss steps of this cycle (GDD 2.6). |
| 271–281 | `stamina_draining()` | func | Stamina is draining now: waves, wave gaps and floor transitions cost Stamina; the Revive stop, Overrun floors and |
| 284–286 | `stamina_drain_per_s()` | func | Stamina spent per second on the current floor (region rate x Node multiplier); also shown on the HUD. |
| 289–298 | `_stamina_tick(dt: float)` | func | Spends Stamina for this step; at 0 the run ends as "exhausted". Returns true when it ended. |
| 301–304 | `_refill_stamina()` | func | A Boss kill or Boss Pass refills Stamina (boss_kill_stamina_pct of the maximum). |
| 307–368 | `combat_step(dt: float)` | func | One fixed combat step in the GDD 15.4 order. |
| 371–384 | `_boss_kit_tick(dt: float)` | func | Boss kit step (GDD 3.4): ability hits in normal-hit multiples go through armor and rage like normal hits; |
| 387–403 | `click(at: Vector2)` | func | A manual click at a world point: one Mouse strike, at once (GDD 3.7). The player strikes as often as they click; |
| 406–432 | `_mouse_tick(dt: float, fighting := true)` | func | Mouse strikes (GDD 3.7): every manual click casts a spell; Auto-Strike adds its own spells under the cursor at |
| 435–437 | `auto_strike_rate()` | func | Auto-Strike strikes per second right now (0 without the Node). |
| 440–442 | `auto_strike_on()` | func | Auto-Strike is owned and its switch is on (Realm Auto strip; right click in the field toggles it). |
| 445–452 | `toggle_auto_strike()` | func | Turns the Auto-Strike switch on or off (right click, Auto strip); false when the Node is not owned. |
| 455–457 | `mouse_single()` | func | True while the Mouse strike hits one target only: no Mouse area bonus yet (GDD 3.7). |
| 460–473 | `_cast(target: Vector2, manual := false)` | func | Casts one Mouse strike at a world point: the spell leaves the hero and lands after mouse_bolt_s. A single-target |
| 476–490 | `_bolt_tick(dt: float)` | func | Moves the spells in flight (a single-target spell follows its enemy) and lands those that arrive. |
| 493–525 | `_land(b: Dictionary)` | func | A Mouse spell lands: damage to its target (single) or to every enemy in its circle (area), Chain Strike, and boss |
| 528–539 | `_sim_mouse_target(act: Array[Dictionary])` | func | Mouse target of the simulated player (sim.fight): the nearest Back Row enemy while a front row stands (Majimon |
| 542–560 | `_chain_strike(at: Vector2, struck: Array[Dictionary])` | func | Chain Strike: every chain_strike_every-th strike also hits the nearest enemies outside the strike circle. |
| 563–574 | `_card_tick(dt: float)` | func | Card timers each step: Soul Siphon frenzy and Circle of Rebirth overheal set the all-damage multiplier. |
| 577–587 | `_heal(amount: float)` | func | Heals the hero in whole points (the fraction waits in heal_acc); the part above max HP feeds Circle of Rebirth. |
| 590–597 | `_on_executes(n: int)` | func | Executes this step: Circle of Rebirth heal, Soul Siphon frenzy. |
| 600–616 | `_card_mods()` | func | Combat modifiers of the run's cards (CombatSim.mods); "all" is set every step by _card_tick. |
| 619–625 | `_mouse_damage(vs_boss: bool)` | func | Mouse hit damage before crit and resistance (GDD 3.7). |
| 628–659 | `_collect_dead()` | func | Pays the members of packs that fell this step and removes dead enemies (NodeCoin goes to the profile at once). |
| 662–682 | `_pay_members(e: Dictionary, n: int, last: bool)` | func | n members of enemy e fell: their share of its coin is paid, they count as kills and each leaves a body. |
| 685–718 | `_pay(units: float, of_floor := 0, acc: Dictionary = {}, last := true)` | func | Pays front-equivalent coin units of the current floor (or of floor `of_floor`, for a chest opened later); returns |
| 721–724 | `regen_per_s()` | func | Hero HP regenerated per second (capped share of max HP); also shown on the HUD. |
| 727–741 | `_hero_tick(dt: float, incoming: float)` | func | Regen then damage; Second Wind once per run; death ends the run. |
| 744–753 | `rage_mult()` | func | Wave or boss rage multiplier for the current segment (GDD 3.4). |
| 756–758 | `damage_reduction()` | func | Hero damage reduction from armor (capped); also shown on the HUD. |
| 761–763 | `taken_reduction()` | func | Share of a normal hit the hero does not take: armor (capped) and, on top of it, the Guard skill while it is up. |
| 766–772 | `skill_usable(id: String)` | func | The skill can be used now: unlocked, off cooldown, and the run is in a fight or between its waves (not in the |
| 775–794 | `use_skill(id: String)` | func | Uses a hero skill by hand (GDD 3.10). Nova hits every enemy on the field for skill_nova_seconds of the expected |
| 797–828 | `_charge_tick(dt: float)` | func | Boss charged attack (GDD 3.4): from boss_charge_first_s on, every boss_charge_every_s the Boss charges for |
| 831–840 | `_break_charge()` | func | The player clicked the weak point in time: the charge is broken and the Boss is staggered (it does not attack and |
| 843–851 | `dev_chest(open := false)` | func | Developer: drops a chest now, or opens the first waiting one (screenshots of the chest animations). |
| 854–863 | `_drop_chest(force := false)` | func | Chest (GDD 3.10): a fought floor may drop one when its last wave falls; it waits chest_life_s for a manual click. |
| 866–872 | `_merchant_visit()` | func | Merchant (GDD 5.4.1): at the end of a fought floor F5, F15, ... three wares are offered; one may be bought. The |
| 875–889 | `_open_offer()` | func | Rolls the Merchant's offer for the current floor and announces it. |
| 892–898 | `dev_shop()` | func | Developer: the Merchant comes now, with enough MonCoin for one ware (screenshots). |
| 901–906 | `_chest_tick(dt: float)` | func | Chests fade when their time is up. |
| 909–917 | `_open_chest(i: int)` | func | Opens chest i: pays its share of the coins of the floor it dropped on. |
| 920–922 | `_endless()` | func | The current floor is an Endless floor (above F200): the caps stretch (GDD 8.1). |
| 925–933 | `_wave_gap()` | func | Seconds between waves (Continuous Wave node shortens it). |
| 936–941 | `_transition_time()` | func | Floor transition time by zone (Cruise / normal); an Overrun floor has none. |
| 944–968 | `_begin_floor()` | func | Sets up a new floor and picks its Momentum Climb zone (GDD 2.4). |
| 971–984 | `_blitz_floor(F: int)` | func | Pays one Blitz floor at Revive (GDD 2.4): the floor's coins (Lucky Drop as its average), a Boss Pass on a boss |
| 987–1005 | `_try_overrun()` | func | Overrun (GDD 2.4): when the army's total DPS melts the floor's whole HP within overrun_s, its waves come together, |
| 1008–1011 | `army_dps()` | func | Expected total damage per second of Mouse and army (sim.army_total_dps), used for Overrun. |
| 1014–1020 | `_start_wave(w: int)` | func | Spawns wave w of the current floor. |
| 1023–1040 | `_on_segment_cleared()` | func | Called when every enemy of the current segment is dead. |
| 1043–1049 | `dev_boss(F: int)` | func | Developer: jump straight to the boss of floor F (manual tests and screenshots). |
| 1052–1064 | `_boss_pass()` | func | Boss Pass: a boss already killed this cycle steps aside; coins, full heal, full Stamina and the Endless Ascension charge, no |
| 1067–1111 | `_on_boss_killed()` | func | Boss reward order (GDD 15.5): coins (already paid) -> MC on first kill (Mutate Abundance tier) -> Endless RC and |
| 1114–1127 | `_floor_done()` | func | Floor finished: card right every card_every_floors floors, then the floor transition (an Overrun floor has none: |
| 1130–1140 | `_card_right(F: int, pick_now: bool)` | func | Card Milestone (GDD 9.1): floor F banks a card right every card_every_floors floors; a floor replayed after a quit |
| 1143–1166 | `_end(reason: StringName)` | func | Ends the run and updates the profile. The very first run always leaves at least the Root price (GDD 6.2). |
| 1169–1171 | `auto_pick_on()` | func | Auto-Pick Cards is bought and its Auto strip switch is on. |
| 1174–1185 | `card_offer()` | func | The offer of the oldest waiting card right, made on first look and kept until a pick (Later keeps it; GDD 9.1). |
| 1188–1213 | `pick_card(id: String, auto := false)` | func | Adds one stack of a card from the current offer. Double Card (GDD 9.4) may keep the rest of the offer for one more |
| 1216–1223 | `reroll_cards()` | func | Card Reroll Node: a fresh offer for the same right (not during a Double Card pick). |
| 1226–1234 | `auto_pick_cards()` | func | Auto-Pick Cards: picks every waiting right by the highest-rarity rule (Double Card included). |
| 1237–1245 | `_enter(s: State)` | func | The only place that changes state. |
| 1248–1260 | `_refresh_stats()` | func | Rebuilds stats when sources changed (once per step at most). |
| 1263–1266 | `_ready()` | func | Marks stats dirty when the Node tree or the army changes. |
| 1269–1271 | `mark_dirty()` | func | Stats, passives and army shooters rebuild before the next combat step. |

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

### game/autoload/stat_system.gd (109 satır)

_extends Node — Stat aggregation (GDD 3.6 / 15.3): pct stats add within a source and multiply across sources._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 8–50 | `rebuild(run: RunState)` | func | Rebuilds all sources from the profile and the current run (run may be null). |
| 53–69 | `_add_passives(run: RunState)` | func | Element passives of classes on the field (GDD 4.4): base x P(L) x Evolved bonus x stacking x passive power. |
| 72–84 | `put(source: String, stat: String, v: float)` | func | Adds a value from one source; "stat:a+b" is split into two class stats. |
| 87–92 | `mult(stat: String)` | func | Product over sources of (1 + sum within source). |
| 95–99 | `add(stat: String)` | func | Plain sum, capped by stats.json (Endless caps are applied by callers). |
| 102–104 | `raw(stat: String)` | func | Plain sum without the stats.json cap (callers apply their own cap, as sim.py does). |
| 107–109 | `flag(stat: String)` | func | True when a flag stat is on. |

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

### game/scenes/main.gd (595 satır)

_extends Control — Root scene: switches between Main Menu, Realm, Summary, cutscenes, Node Tree and Rebirth. Esc opens the game menu_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 12–242 | `_ready()` | func | Sets locale and theme, loads the last profile slot (developer flags use a throwaway profile) and opens the menu. |
| 245–262 | `_dev_click(arg: String)` | func | Developer: sends a left click at window position "x,y[,seconds[,double]]" and prints where it landed in the world. |
| 265–268 | `_exit_tree()` | func | Releases the custom cursor textures before the engine shuts down. |
| 271–284 | `_apply_cursor()` | func | Sets the game's mouse cursor (art/ui/cursor.png, made with PixelLab): drawn at a whole multiple of its pixels that |
| 287–290 | `_dev_endurance(n: int)` | func | Developer profiles: the first n Endurance Nodes at full level, so the Stamina matches the profile's Record Boss. |
| 293–298 | `_dev_args(args: PackedStringArray)` | func | True when the command line asks for a developer run (it must not touch the player's save). |
| 301–306 | `show_menu()` | func | Opens the main menu (Continue when a saved run waits). |
| 309–327 | `revive()` | func | Revive: starts a run on the start floor chosen in the Node Tree and opens the Realm; a saved run continues from the |
| 330–335 | `_select_profile(slot: int)` | func | Switches the active profile slot: the current one is saved, the chosen one loaded. |
| 338–360 | `open_menu()` | func | Opens the game menu (Esc, the gear button): in a run the game pauses and the Realm shows the Pause overlay; on the |
| 363–368 | `close_menu()` | func | Closes the menu between runs. |
| 371–374 | `_in_run()` | func | A run is being played (not ended, not suspended). |
| 377–379 | `_screen_is(name: String)` | func | The current screen's script is res://.../<name>.gd. |
| 382–395 | `open_settings()` | func | Opens Settings over the current screen; in a run the game pauses first (the Pause overlay waits under it). |
| 398–403 | `close_settings()` | func | Closes the Settings layer. |
| 406–412 | `quit_to_menu()` | func | Pause → Quit: saves, stops the run and opens the menu, where Continue resumes from the start of the floor. |
| 415–438 | `_unhandled_key_input(event: InputEvent)` | func | Esc is the menu key and cannot be rebound (GDD 12.3): it closes Settings when open, else toggles the game menu (the |
| 441–454 | `esc_action(settings_open: bool, menu_open: bool, in_run: bool, screen: String)` | static func | What Esc does: "close_settings", "close_menu", "pause" (toggles the Pause overlay of a run), "settings" (the main |
| 457–466 | `toggle_dev_menu()` | func | Developer menu (F12, debug builds only; GDD 12.5): opens or closes it; a test profile rebuilds the main menu. |
| 469–476 | `_on_run_ended(reason: StringName, floor_num: int)` | func | A run ended: the Realm shows the run end banner for a short beat (the hero's ending clip and one word; a click |
| 479–496 | `_after_run_end(reason: StringName)` | func | After the run end banner: the gate boss opens the Rebirth screen (the first time after the Act 1 ending); the F200 |
| 499–507 | `_play_cutscene(keys: Array, title_key: String, label_key: String, after: Callable)` | func | Plays a panel cutscene (empty keys = the Prologue's own), then `after` (Node Tree when not valid). |
| 510–512 | `show_ascension()` | func | Opens the Eternal Ascension screen (Endless; from the Node Tree or after the F999 Final Boss). |
| 515–517 | `show_rebirth()` | func | Opens the Rebirth screen (offer after the gate boss, or the Rebirth Tree from the Node Tree). |
| 520–527 | `_on_screen_finished()` | func | A screen's "finished": a cutscene goes where it was told, every other screen to the Node Tree. |
| 530–532 | `show_nodes()` | func | Opens the Node Tree. |
| 535–537 | `show_achievements()` | func | Opens the Achievements screen (main menu; GDD 12.1). |
| 540–578 | `_set_screen(c: Control)` | func | Replaces the current screen. Screens between runs get the gear button that opens the game menu: the Node Tree has |
| 581–595 | `_shot_later(arg: String)` | func | Developer screenshot: waits (optional "path:seconds"), saves the viewport as PNG and quits. "path:seconds:count:gap" |

### game/scenes/main.tscn (10 satır)

_kök: Main (Control) · 1 node · script: res://scenes/main.gd_

### game/scenes/realm/realm.gd (194 satır)

_extends Control — Realm screen: the world fills the field (left 900 px) under a floating HUD; right purchase panel (380 px)._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `settings_requested` | signal | Settings was asked for from the Pause overlay. |
| 6–7 | `quit_requested` | signal | Quit to the main menu was asked for from the Pause overlay. |
| 21–62 | `_ready()` | func | Builds the screen tree in code. |
| 65–79 | `open_cards()` | func | Opens the Card Pick layer over the whole screen when a right waits (Select Card, K key). |
| 82–95 | `open_shop()` | func | Opens the Merchant layer over the whole screen when an offer waits (HUD Merchant button; GDD 5.4.1). |
| 98–108 | `show_run_end(reason: StringName, floor_num: int)` | func | The run ended: shows the run end banner over the whole screen and returns it (main.gd goes on at its "finished"). |
| 111–121 | `guide_rect(id: String)` | func | Screen rectangle of what a guide points at: a HUD control, a right panel control or a spot in the world. |
| 124–128 | `_spot(world_pos: Vector2, half: float)` | func | A square on the screen around a world point (half side in world px). |
| 131–153 | `_guide_tick(delta: float)` | func | Opens the guide whose moment has come (GDD 12.4): the game holds until the player does what it shows. |
| 156–172 | `_process(_delta: float)` | func | The Pause overlay follows RunManager.paused (Pause key, HUD button, Esc); it closes when the run ends. |
| 175–194 | `_unhandled_key_input(event: InputEvent)` | func | Keyboard shortcuts (GDD 12.3, rebindable in Settings): Pause, Continuous Wave, Select Card; F5 cycles game speed |

### game/scenes/realm/world_view.gd (1006 satır)

_extends Node2D — Draws the world (fills the Realm field): region layers, sprites (or placeholder shapes) and effects; forwards mouse_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–6 | `TILE` | const | Checker tile size of the placeholder ground in world px. |
| 7–8 | `NUMBER_LIFE` | const | Floating number lifetime in seconds. |
| 9–10 | `NUMBER_MERGE_S` | const | Damage numbers: hits within this time and distance of a number add to it; at most this many on screen. |
| 11–11 | `NUMBER_MERGE_PX` | const |  |
| 12–12 | `NUMBER_MAX` | const |  |
| 13–14 | `RING_LIFE` | const | Strike ring lifetime in seconds. |
| 15–16 | `FORMATION_X` | const | Army formation slots left of the hero (world px, front column first; GDD 13.2: x 24-150). |
| 17–17 | `FORMATION_Y` | const |  |
| 18–19 | `HERO_SPRITE_OFFSET` | const | The hero sprite stands a little left of the combat point so melee enemies meet it instead of covering it. |
| 20–21 | `HERO_SHADOW_W` | const | Width of the hero's ground shadow as a share of the figure height (the animation cell is wider than the figure). |
| 22–24 | `PACE_WALK` | const | Walking pace of the hero in world px per second; the region layers scroll left by it. The hero stands while it |
| 25–25 | `PACE_RUN` | const |  |
| 26–27 | `PACE_RATE` | const | Share of the remaining way to the wanted pace covered per second (a short gap between waves is only a few steps). |
| 28–29 | `HURT_TINT` | const | Hit feedback on the hero sprite: tint and its fade time in seconds. |
| 30–30 | `HURT_FLASH` | const |  |
| 31–34 | `ZOOM_OUT_RATE` | const | Camera (GDD 13.1): the view pulls back when enemies use more lanes than fit, and returns slowly. Speeds are the |
| 35–35 | `ZOOM_IN_RATE` | const |  |
| 36–36 | `ZOOM_HOLD` | const |  |
| 37–38 | `ZOOM_MARGIN` | const | World px kept between the outermost lane and the edge of the framed band (about one body). |
| 39–40 | `SPAWN_INSET` | const | Enemies enter this far inside the right edge of the view (world px at normal zoom). |
| 41–42 | `HERO_HAND` | const | The hand of the hero sprite that casts the Mouse spell, from the sprite centre (world px). |
| 43–45 | `SPELL_BEND` | const | Mouse spell look: sideways bend of its path as a share of the distance (random side, random amount), tail length |
| 46–46 | `SPELL_TAIL` | const |  |
| 47–47 | `SPELL_HEAD` | const |  |
| 48–49 | `SPARK_LIFE` | const | Impact spark lifetime in seconds. |
| 50–51 | `CORPSE_MAX` | const | Most death clips shown at once (a Blitz floor fells a crowd in one moment; the oldest clip goes first). |
| 52–54 | `FX_MAX` | const | Most hit and skill effects playing at once (the oldest drops first), the pause between the effects of a Fusion's |
| 55–55 | `FX_STAGGER` | const |  |
| 56–56 | `FX_FEET` | const |  |
| 57–59 | `FX_REST` | const | Readable monsters (GDD 13.1): a monster carries one hit effect at a time and stays clear for FX_REST seconds after |
| 60–60 | `FX_SKILL_MAX` | const |  |
| 61–61 | `FX_HIT_ALPHA` | const |  |
| 67–68 | `CHEST_H` | const | World height of a chest, its drop-in time, how long an opened one plays and how many coins fly out of it. |
| 69–69 | `CHEST_DROP_S` | const |  |
| 70–70 | `CHEST_OPEN_S` | const |  |
| 71–71 | `CHEST_COINS` | const |  |
| 96–97 | `BG_BASE` | const | Dark base mixed with the region colour for the ground. |
| 100–131 | `_ready()` | func | Subscribes to combat feedback signals. |
| 134–173 | `_process(delta: float)` | func | Updates camera, cursor and effects, and redraws every frame. |
| 176–207 | `_tick_units(step: float)` | func | Advances the clips of the army, LunaMon, the boss skill and the fallen monsters (they stay on the ground the hero |
| 210–221 | `_on_enemy_fell(pos: Vector2, role: StringName, is_boss: bool)` | func | A monster fell: its death clip plays where it stood (monsters without a clip just vanish). |
| 224–228 | `zoom_for(ext: float)` | static func | Zoom that frames `ext` lanes on each side of the hero line (1 = normal view). |
| 231–236 | `view_rect()` | func | The part of the world the camera shows, in view coordinates (before world_origin). The view scales around the left |
| 239–266 | `_update_camera(delta: float)` | func | Camera (GDD 13.1): follows the lanes in use, sets the SubViewport transform and the approach stretch that keeps |
| 269–273 | `screen_point(p: Vector2)` | func | Where a world point is on the screen (guides point at chests and weak points; GDD 12.4). |
| 276–288 | `_unhandled_input(event: InputEvent)` | func | A left click inside the world is one manual Mouse strike at that point; a right click turns Auto-Strike on / off. |
| 291–304 | `pace_target()` | static func | Walking pace the hero wants now: 0 while it fights or waits, a walk between waves, a run between floors, through |
| 307–312 | `_on_hero_hp(hp: float, _max_hp: float)` | func | Hero HP changed: a drop flashes the sprite and may play the hurt clip. |
| 315–407 | `_draw()` | func | Draws hero, army, enemies, shots, rings and numbers (the region layers are drawn by _draw_back / _draw_front). |
| 410–438 | `_draw_shadows(foes: Array, hero_at: Vector2, hero_h: float)` | func | Ground shadows of the army, the hero, LunaMon and the enemies (GDD 13.1), drawn before any body. |
| 441–471 | `_draw_spells()` | func | Mouse spells in flight (GDD 3.7): each leaves the hero's hand and bends to a random side on its way to the target. |
| 474–513 | `_draw_hands()` | func | What the player acts on by hand (GDD 3.4, 3.10): the Boss's weak point while it charges (a target mark and |
| 516–575 | `_draw_chest(pos: Vector2, left: float)` | func | A chest waiting for a click (GDD 3.10). It drops in from above, lands with a squash and a puff, then sits in a |
| 578–625 | `_draw_chest_open(o: Dictionary)` | func | A chest that was just opened: the lid pops (the open chest overshoots and settles), a beam of gold light rises, |
| 628–634 | `_draw_twinkle(p: Vector2, r: float, col: Color)` | func | A four-point twinkle. |
| 637–665 | `_draw_boss_kit()` | func | Boss kit effects (GDD 3.4): Heavy Strike warning ring on the hero, Flame Breath cone, projectiles (shootable), |
| 668–720 | `_sync_army()` | func | Army on the field (GDD 13.2): one entry per class (its Evolved form once it has one, the base units counted under |
| 723–767 | `_draw_army()` | func | The body of every army entry in its slot, with its counters (x base units, ★ stars), then the "+N" badge for |
| 770–775 | `_draw_tag(p: Vector2, tag: String, gold: bool)` | func | The xN / ★N counter under a form. |
| 778–782 | `_slot_pos(i: int)` | func | Formation slot i: columns from the hero outward, rows centre / up / down. |
| 785–788 | `_ground_tex()` | func | Ground layer of the current region, or null (no run, or the art does not exist yet). |
| 791–797 | `_draw_strip(ci: CanvasItem, tex: Texture2D, y: float, view_w: float)` | func | One horizontally repeating strip of a region layer at world y, scrolled left by the walk distance. |
| 800–817 | `_draw_back()` | func | Back layers (GDD 13.1): the scenery strip along the top edge of the view, then the ground tile repeated below it |
| 820–830 | `_draw_front()` | func | Front layer (GDD 13.1): the foreground strip along the bottom edge of the view, over the sprites (its ground part |
| 833–850 | `_draw_ground(col: Color)` | func | Checkered placeholder ground tinted by the region element (UI reference look), scrolling while walking. |
| 853–867 | `_on_damage(pos: Vector2, amount: float, crit: bool)` | func | Adds a floating damage number. |
| 870–883 | `_on_shot(cid: String, _evolved: bool, target: Vector2, skill: bool, _bolts: int)` | func | A Majimon form attacked one target: its body plays the attack or skill clip (a class shows one body for its base |
| 886–908 | `_on_hit_fx(cid: String, evolved: bool, enemy: Dictionary, skill: bool, primary: bool)` | func | A Majimon attack struck an enemy (GDD 13.1). A basic attack plays its element's hit effect on the monster, and the |
| 911–922 | `_fx_busy(key: String, enemy: Dictionary, area: bool)` | func | True when a new effect would only pile up: the monster still carries a hit effect (or rests after one), or the |
| 925–934 | `_tick_fx(step: float)` | func | Advances the hit and skill effects in game time; a hit effect stays on its monster while the monster lives and |
| 937–944 | `_draw_fx()` | func | Draws the hit and skill effects (their own layer: over the bodies, sharp pixels; hits see-through). |
| 947–955 | `_on_strike(pos: Vector2, radius: float)` | func | A Mouse spell landed: an impact spark at the point (no ring of the strike area: the burst is enough; with effects |
| 958–967 | `_on_hero_skill(id: StringName, _seconds: float)` | func | A hero skill was used: Nova sweeps the whole field; Rally and Guard flash a ring on the hero (their auras are drawn |
| 970–977 | `_on_boss_charge(what: StringName, pos: Vector2, _value: float)` | func | Boss charge events: a gold burst where the charge was broken, a red ring on the hero when it lands. |
| 980–984 | `_on_chest_dropped(pos: Vector2, _seconds: float)` | func | A chest dropped: its drop-in animation starts now. |
| 987–997 | `_on_chest_opened(pos: Vector2, moncoin: float, _nodecoin: float)` | func | A chest was opened: the open chest with its burst of coins, gold rings and the MonCoin it paid as a floating number. |
| 1000–1006 | `_on_card_effect(kind: StringName, pos: Vector2, radius: float)` | func | A card mechanic fired: a ring in the card's colour (radius 0 = the kind's default size). |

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

### game/scenes/ui/achievements_screen.gd (182 satır)

_extends Control — Achievements screen (main menu; GDD 12.1, 21.6): every achievement of the game with its icon, text and progress._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–6 | `back_pressed` | signal | Back was pressed (returns to the main menu). |
| 8–9 | `FILTERS` | const | Filters: label key and what they keep. |
| 10–11 | `ROW` | const | Row size and columns of the list. |
| 12–12 | `COLUMNS` | const |  |
| 20–76 | `_ready()` | func | Builds the header, the filters and the scrolling list. |
| 79–81 | `_on_unlocked(_id: String)` | func | An unlock while the screen is open refreshes the list. |
| 84–91 | `shown()` | func | Achievements the current filter keeps, unlocked ones first within the data order. |
| 94–106 | `_fill()` | func | Rebuilds the list and the counter. |
| 109–174 | `_row(a: Dictionary)` | func | One achievement card: icon tile, name, description, progress bar or state, Steam tag. |
| 177–182 | `_unhandled_key_input(event: InputEvent)` | func | Esc returns to the main menu. |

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

### game/scenes/ui/card_picker.gd (385 satır)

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
| 26–84 | `_ready()` | func | Builds the layer and shows the current offer. |
| 87–90 | `_centered(l: Label)` | func | Centers a label's text. |
| 93–110 | `_foot_button(text: String)` | func | Dark footer button (Reroll, Later). |
| 113–148 | `_show()` | func | Fills header, cards and footer from the current offer; closes when no right waits. |
| 151–240 | `_picture_card(id: String, idx: int, h: float)` | func | One card button made of its picture: the name and the description are written into the picture's boxes; the class |
| 243–247 | `_pic_box(id: String, part: String, pad: float)` | func | A text box of a card picture as fractions of it, shrunk by pad on each side (from layout.json, else PIC_BOXES). |
| 250–253 | `_place(l: Label, box: Rect2, w: float, h: float)` | func | Puts a label on a card picture of size w x h at a fractional box. |
| 256–323 | `_card(id: String, idx: int, w: float)` | func | One card button without a picture: rarity art with pill, name, description, stack text, key hint and stack bar. |
| 326–337 | `_req_classes(c: Dictionary)` | static func | Classes named by a card's requirement (class:x, classes:a+b). |
| 340–357 | `_draw_art(a: Control, c: Dictionary, rc: Color)` | func | Placeholder art (no card pictures yet): rarity-tinted panel with element orbs or a rarity gem. |
| 360–363 | `_pick(id: String)` | func | Picks a card; shows the next right (or the Double Card pick), closes when none is left. |
| 366–370 | `close()` | func | Later: closes the layer; waiting rights stay in Select Card. |
| 373–385 | `_unhandled_key_input(event: InputEvent)` | func | Keys 1-4 pick a card; the Select Card key or Esc closes (Later). |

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

### game/scenes/ui/dev_menu.gd (80 satır)

_extends CanvasLayer — Developer menu (GDD 12.5, 14.6): F12 in debug builds only. Loads the late-game test profiles, adds currencies and_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 6–7 | `profile_changed` | signal | Main scene asks to rebuild the current screen after a profile change. |
| 12–41 | `_ready()` | func | Builds the panel. |
| 44–51 | `_add(text: String, cb: Callable)` | func | One menu button. |
| 54–61 | `_load(kind: String)` | func | Loads a test profile and rebuilds the screen. Saving stops until the game restarts, so the test profile never |
| 64–70 | `_add_moncoin()` | func | Adds MonCoin to the running run (1000 Front-row drops of the current floor). |
| 73–80 | `_next_boss()` | func | Fights the boss of the current ten-floor block now. |

### game/scenes/ui/dps_meter.gd (123 satır)

_extends Control — DPS meter (GDD 12.2): a button on the left edge of the field opens a small list of who deals the damage in this run_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–6 | `BUTTON_POS` | const | Where the toggle button sits on the HUD, and the list under it (kept left of the hero). |
| 7–7 | `BUTTON_SIZE` | const |  |
| 8–8 | `LIST_POS` | const |  |
| 9–9 | `LIST_W` | const |  |
| 10–10 | `HEAD_H` | const |  |
| 11–11 | `ROW_H` | const |  |
| 12–13 | `ROWS_MAX` | const | Most rows shown (the strongest sources) and seconds between two refreshes of the list. |
| 14–14 | `REFRESH_S` | const |  |
| 23–36 | `_ready()` | func | Builds the toggle button; the list itself is drawn in _draw. |
| 39–41 | `is_open()` | static func | True while the list is open (kept in the profile settings). |
| 44–49 | `toggle()` | func | Opens or closes the list. |
| 52–55 | `_style()` | func | The button looks pressed in while the list is open. |
| 58–66 | `_process(delta: float)` | func | Refreshes the open list a few times per second. |
| 69–84 | `source_name(src: String)` | static func | Display name of a meter source. |
| 87–95 | `source_color(src: String)` | static func | Colour of a meter source: its (first) element; gold for the Mouse and card effects. |
| 98–123 | `_draw()` | func | Draws the open list: header, then one row per source with a share bar, its name, damage per second and run share. |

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

### game/scenes/ui/guide_layer.gd (162 satır)

_extends Control — Guide overlay (GDD 12.4): dims the screen except the place the guide points at, shows a bubble with what to do and_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–6 | `finished` | signal | The guide closed (done, acknowledged or skipped). |
| 8–9 | `PAD` | const | Padding of the lit hole around its target and the bubble's width. |
| 10–10 | `BUBBLE_W` | const |  |
| 25–76 | `_ready()` | func | Builds the four dim panels around the hole, the pulsing frame and the bubble; holds the game. |
| 79–90 | `text(guide_id: String)` | static func | The guide's text; the skill guide names the key of the skill that is ready. |
| 93–100 | `close()` | func | Marks the guide as seen, lets the game go on and closes. |
| 103–113 | `_process(delta: float)` | func | Follows the target; closes when the player has done it, or when the target stays out of sight. |
| 116–142 | `_layout()` | func | Places the dim panels around the hole and the bubble beside it. |
| 145–162 | `_draw_frame()` | func | Pulsing gold frame around the hole and an arrow from the bubble to it. |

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

### game/scenes/ui/hud.gd (715 satır)

_extends Control — Realm HUD floating over the field (UI reference): floor and wave cards, icon buttons, coin pills, notices, HP card._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `cards_requested` | signal | Select Card was pressed (the Realm opens the Card Pick layer). |
| 6–7 | `shop_requested` | signal | The Merchant button was pressed. |
| 9–10 | `RETREAT_ARM_S` | const | Seconds the Retreat button stays armed after its first click. |
| 60–92 | `_ready()` | func | Builds the HUD widgets. |
| 95–103 | `_card(pos: Vector2, sz: Vector2)` | func | A floating card at a rect. |
| 106–137 | `_build_floor_card()` | func | Region swatch, region name, floor number and zone badge. |
| 140–165 | `_build_shop_button()` | func | Merchant button under Select Card: visible while an offer waits; opens the Merchant layer. |
| 168–189 | `_build_start_wave()` | func | Start Wave (GDD 2.4): a large gold button in the middle of the field during the Revive stop, with one line above it. |
| 192–229 | `_build_skills()` | func | Hero skill bar (GDD 3.10): one button per unlocked skill at the right end of the strip above the bottom card; |
| 232–256 | `_update_skills()` | func | Skill buttons: hidden until unlocked; cooldown shade and seconds; a bright border while the timed effect lasts. |
| 259–276 | `_build_wave_card()` | func | Wave label, rage badge and progress segments. |
| 279–307 | `_build_buttons()` | func | Continuous Wave, Retreat and Pause buttons (top right). |
| 310–318 | `_on_retreat_pressed()` | func | Retreat ends the run, and its button sits beside Pause: the first click arms it (a notice asks for a second one), |
| 321–351 | `_build_coins()` | func | MonCoin, NodeCoin, MutateCoin and (Act 2) Rebirth Coin pills. |
| 354–377 | `_build_notice()` | func | Toast card for Boss Pass and Blitz guard notices. |
| 380–434 | `_build_select_card()` | func | Select Card tile with its waiting badge (top right of the field, under the buttons), the Auto-pick notice in the |
| 437–439 | `_on_card_earned(_pending: int)` | func | A right arrived: the badge bounces once (the first right of the profile is explained by the card guide; GDD 9.1). |
| 442–449 | `_on_card_picked(id: String, auto: bool)` | func | Auto-Pick notice for 2 s in the Select Card corner, tinted with the card's rarity. |
| 452–506 | `_build_hp_card()` | func | Bottom card: Stamina row (run clock, GDD 2.6) and HP row (heart, HP text, regen, armor), each with its bar. |
| 509–563 | `_process(delta: float)` | func | Refreshes texts from the run each frame (UI only reads state). |
| 566–583 | `_update_stamina(run: RunState)` | func | Stamina row: whole numbers, the drain rate while it drains ("No Stamina cost" in Blitz, Overrun and Boss fights), the bar, |
| 586–598 | `guide_rect(id: String)` | func | Screen rectangle of the HUD control a guide points at (empty while it is hidden). |
| 601–603 | `_on_auto_strike(on: bool)` | func | The Auto-Strike switch changed (right click, Auto strip): a short notice says which way. |
| 606–628 | `_ftue(run: RunState, st: int)` | func | FTUE hints that wait for a moment in play (GDD 12.4); each shows once per profile, one at a time. |
| 631–655 | `_update_zone()` | func | Zone badge: CRUISE / New Ground once a Record Boss exists, OVERRUN on a floor the army melts at once; beside |
| 658–670 | `_draw_segments()` | func | Wave progress segments (empty during the Revive stop). |
| 673–680 | `_notify(text: String, warn := false)` | func | Shows a short notice toast; warn = boss threat style (red tile, bolt icon). |
| 683–686 | `_on_boss_passed(f: int)` | func | Boss Pass notice. |
| 689–697 | `_on_boss_charge(what: StringName, _pos: Vector2, _value: float)` | func | Boss charged attack: a warning while it charges (and the hint the first time), then what became of it. |
| 700–702 | `_on_chest_opened(_pos: Vector2, moncoin: float, nodecoin: float)` | func | A chest was opened: what it paid. |
| 705–708 | `_on_blitz_finished(_from: int, to: int, moncoin: float, nodecoin: float)` | func | Revive skipped the Blitz floors below the start floor: what they paid in total. |
| 711–715 | `_on_class_evolved(cid: String, _stars: int)` | func | Evolve notice with the class's total stars. |

### game/scenes/ui/main_menu.gd (240 satır)

_extends Control — Main menu (UI reference): Majimon logo, Revive (no Start/Play, GDD 2.2) or Continue for a saved run (GDD 14.3),_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–6 | `revive_pressed` | signal | Player pressed Revive (or Continue). |
| 7–8 | `nodes_pressed` | signal | Continue was pressed on a played profile with no waiting run: the Node Tree opens (the next run starts there). |
| 9–10 | `achievements_pressed` | signal | Achievements was pressed. |
| 11–12 | `profile_selected(slot: int)` | signal | Player chose another profile slot. |
| 13–14 | `settings_requested` | signal | Player opened Settings. |
| 22–68 | `_ready()` | func | Builds the menu. |
| 71–89 | `_menu_button(parent: Node, key: String, icon: String, h: float, gold: bool)` | func | One menu button with an icon on the left. |
| 92–125 | `_build_profile_card()` | func | Profile card: best floor, record boss, rebirths, NodeCoin. |
| 128–130 | `show_slots()` | func | Opens the profile slot picker. |
| 133–135 | `_display_name()` | func | Hero name, or "Profile N" while unnamed. |
| 138–187 | `_build_slots()` | func | Profile slot picker (hidden until Profile is pressed): three save slots and the active hero's name. |
| 190–212 | `_stat_row(parent: Node, key: String, value: String, col: Color, icon: String)` | func | One inset "label ... value" row; returns the value label. |
| 215–229 | `_draw_stage()` | func | Centre stage: spotlight with the hero, LunaMon and two Majimon (their sprites, or shapes when the art is missing). |
| 232–240 | `_unhandled_key_input(event: InputEvent)` | func | Enter starts a run (GDD 12.3 shortcut). |

### game/scenes/ui/node_tree_screen.gd (756 satır)

_extends Control — Node Tree screen (GDD 6.1, UI reference): pan/zoom tree from nodes.json grid, detail panel with Buy, free Respec, Reviv…_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `revive_pressed` | signal | Player chose Revive. |
| 6–7 | `menu_requested` | signal | The gear button was pressed (the game menu: Settings, Main Menu). |
| 8–9 | `rebirth_pressed` | signal | Player opened the Rebirth screen (offer or Rebirth Tree; Act 2). |
| 10–11 | `ascension_pressed` | signal | Player opened the Eternal Ascension screen (Endless). |
| 13–14 | `CELL` | const | Grid cell size in pixels at zoom 1. |
| 15–16 | `TILE` | const | Node tile size at zoom 1. |
| 17–18 | `ICON` | const | Icon box inside a tile: 32 px icon art is drawn at twice its size, a form's sprite is fitted; glyphs use GLYPH. |
| 19–19 | `GLYPH` | const |  |
| 20–21 | `VIEW_RECT` | const | Tree canvas rect on screen. |
| 22–27 | `BRANCH` | const | Branch colour and placeholder icon. |
| 29–33 | `BUY` | const | Tile looks (GDD 12.1, legend): every state has its own border, fill and marker. Can buy: bright border |
| 34–34 | `SHORT` | const |  |
| 35–35 | `MAXED` | const |  |
| 36–36 | `LOCKED` | const |  |
| 37–37 | `SELECTED` | const |  |
| 38–38 | `LEVEL` | const |  |
| 39–39 | `TILE_FILL` | const |  |
| 40–40 | `TILE_FILL_SHORT` | const |  |
| 41–41 | `MAXED_INK` | const |  |
| 42–43 | `PULSE_HZ` | const | Pulses per second of the glow on the tiles that can be bought, and the most level-bar segments drawn one by one. |
| 44–44 | `BAR_SEGMENTS_MAX` | const |  |
| 65–116 | `_ready()` | func | Builds the top bar, tree canvas, detail panel and dialogs. |
| 119–122 | `_exit_tree()` | func | Remembers the view (pan and zoom) for the next visit. |
| 125–190 | `_build_top_bar()` | func | Title, coin pills, Respec, the start floor, Revive and the gear button of the game menu. |
| 193–210 | `_coin_pill(parent: Node, icon: String, col: Color)` | func | Inset pill with a coin icon; returns its value label. |
| 213–279 | `_make_tile(n: Dictionary)` | func | One node tile (button) with icon, level badge, name and requirement label. |
| 282–298 | `_draw_level_bar(bar: Control, id: String)` | func | Level bar of a tile: one gold segment per owned level (a plain share bar for long Nodes); drawn only while the |
| 301–315 | `look(id: String)` | func | What a tile looks like: "maxed", "buy" (the next level can be bought now), "short" (open, not enough coin), |
| 318–320 | `_sealed(id: String)` | func | True for a node sealed until a later Rebirth (no Act 1 spoilers; the Echo branch opens one node per Rebirth). |
| 323–332 | `_block_text(id: String)` | func | Why an open node cannot be bought, as a short line for its tile and the detail panel ("" = no such reason): |
| 335–434 | `_refresh()` | func | Restyles every tile and the detail panel. |
| 437–444 | `_badge_box(col: Color, fill := Color("#121A31")` | func | Badge style: dark pill with a coloured border. |
| 447–463 | `_draw_links()` | func | Links between visible nodes; owned links take the branch colour. |
| 466–532 | `_build_detail()` | func | Right-hand detail panel: icon, branch, name, level, description, next costs, Buy, legend. |
| 535–581 | `_build_templates(v: VBoxContainer)` | func | Node Template block (GDD 6.1): five slot chips, Save Template and Load Template (respec + cheapest-first rebuy). |
| 584–594 | `_refresh_templates()` | func | Highlights the selected template slot; Load works only on a saved slot. |
| 597–614 | `_cost_row(parent: Node)` | func | Inset row "Next: Lv N ... Cost: X"; returns {panel, a, b}. |
| 617–627 | `_legend(parent: Node, key: String, fill: Color, border: Color, width: int)` | func | One legend entry: outlined square swatch and label. |
| 630–685 | `_update_detail()` | func | Fills the detail panel for the selected node. |
| 688–693 | `_on_tile(id: String)` | func | Selects a node on click (ignored after a drag). |
| 696–703 | `_on_tile_input(id: String, event: InputEvent)` | func | A double click on a node tile buys one level of it (the same purchase as the Buy button; ignored after a drag). |
| 706–710 | `_buy(id: String)` | func | Buys a level of Node id with its sound (a soft "no" when it cannot be bought); true when bought. |
| 713–718 | `_first_affordable()` | func | First node the player can buy now (default selection), else the Root. |
| 721–730 | `_view_input(event: InputEvent)` | func | Zoom with the wheel around the cursor. |
| 733–746 | `_input(event: InputEvent)` | func | Left-drag pans the tree; tracked globally so presses on node tiles still start a pan. |
| 749–756 | `_process(_delta: float)` | func | Refreshes the coin pills and pulses the glow of the tiles that can be bought. |

### game/scenes/ui/pause_menu.gd (120 satır)

_extends Control — The game menu (Esc; GDD 12.1). In a run it is the Pause overlay: Resume, Settings, Retreat, Main Menu. On the screens_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 6–7 | `settings_requested` | signal | Settings was chosen. |
| 8–9 | `quit_requested` | signal | Main Menu was chosen (a run resumes later from the start of its floor). |
| 10–11 | `closed` | signal | Back was chosen on the menu between runs. |
| 20–70 | `_ready()` | func | Dims the screen and builds the centred card. |
| 73–113 | `_row(v: VBoxContainer, text: String, icon: String, hint: String, style: String)` | func | One wide button: icon, text and a dim hint on the right (style "gold", "red" or plain). |
| 116–120 | `_unhandled_key_input(event: InputEvent)` | func | The pause key resumes a run (Esc is handled by main.gd). |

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

### game/scenes/ui/right_panel.gd (797 satır)

_extends Panel — Right purchase panel (GDD 12.2): the tab bar, Upgrade rows (Mouse, Vitality, Majimon Power, Passives),_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–6 | `MODES` | const | Buy modes: 1, 10, -1 = Max. |
| 7–10 | `LINES` | const | Fixed upgrade lines: line id, icon, icon tile colour, icon colour, detail key, multiplier function. |
| 12–14 | `TABS` | const | Tabs: label key, icon, key action. Tab 3 (Fusion) shows "???" and a lock until Elemental Fusion (Root) is bought. |
| 15–16 | `TAB_RECT` | const | The tab bar and the top of the pages under it (panel px). |
| 17–17 | `PAGE_TOP` | const |  |
| 18–19 | `PIP_EVERY` | const | Seconds between two checks of the tab pips. |
| 20–26 | `AUTO` | const | Auto strip: switch key, small label key, label key, tooltip key, node or rebirth node that unlocks it. |
| 28–29 | `ROW_BG` | const | Row background and the blue Evolve button colour. |
| 30–30 | `EVOLVE_BLUE` | const |  |
| 52–70 | `_ready()` | func | Builds the panel. |
| 73–83 | `_unhandled_key_input(event: InputEvent)` | func | Tab keys (default 1/2/3, rebindable) switch tabs (GDD 12.3); the Fusion tab stays locked in Act 1. |
| 86–131 | `_build_tabs()` | func | The tab bar: three wide segments (icon and name) in one inset strip. A tab switches on the press itself, glows on |
| 134–137 | `_select_tab(i: int)` | func | Switches tab when it is open. |
| 140–146 | `guide_prepare(id: String)` | func | Opens the tab a guide points into (GDD 12.4). |
| 149–176 | `guide_rect(id: String)` | func | Screen rectangle of the control a guide points at (empty while it is not on screen yet). |
| 179–186 | `_tab_open(i: int)` | func | A tab can be opened: Upgrade always, MajiMon with the first class, Fusion with Elemental Fusion (Root). |
| 189–194 | `_majimon_open()` | func | The MajiMon tab opens with the first unlocked class (NajiMon comes with the Root). |
| 197–224 | `_style_tabs()` | func | Restyles tabs after a switch or an unlock. |
| 227–259 | `tab_waiting(i: int)` | func | True when a tab that is not shown has something to buy: an affordable upgrade level (Upgrade), an affordable unit |
| 262–276 | `_build_upgrade_page()` | func | Upgrade tab: x1/x10/Max and a scrolling list of rows. |
| 279–285 | `_scroll(pos: Vector2, sz: Vector2)` | func | A vertical scroll area without a visible horizontal bar. |
| 288–322 | `_sync_upgrade_rows()` | func | Rebuilds the Upgrade rows when the set of lines changes (classes join, passives open). |
| 325–330 | `_section(text: String)` | func | Small section heading inside a list. |
| 333–355 | `_build_modes()` | func | Segmented x1 / x10 / Max control. |
| 358–367 | `_icon_tile_shape(icon: String, tile_col: Color, icon_col: Color)` | func | Icon tile with a vector icon. |
| 370–380 | `_icon_tile_majimon(cid: String, sz := 42.0)` | func | Icon tile with the class's placeholder Majimon (Evolved look once it has stars). |
| 383–410 | `_make_row(line: String, tile: Control, title: String, detail_key: String, fn: String)` | func | One upgrade row: icon tile, name, level detail and the gold buy button. |
| 413–426 | `_gold_button(min_size: Vector2)` | func | Gold buy button with a MonCoin icon on its left. |
| 429–449 | `_build_majimon_page()` | func | MajiMon tab: army header and a card per unlocked class. |
| 452–466 | `_sync_cards()` | func | Rebuilds class cards when the unlocked set changes. |
| 469–530 | `_make_card(cid: String)` | func | One class card: icon, name, kit line, status, Evolve progress segments, Buy and Evolve buttons. |
| 533–545 | `_draw_segments(c: Control, cid: String)` | func | Evolve progress: one segment per required unit, filled by base units on the field. |
| 548–591 | `_refresh_card(cid: String)` | func | Refreshes one class card. |
| 594–608 | `_refresh_mode(b: Button, cid: String, has_volley: bool)` | func | Focus / Spread switch of a class card: Focus gold, Spread in the element colour; hidden before the first volley. |
| 611–645 | `_build_auto_strip()` | func | Realm Auto strip: one switch tile per AUTO row at the bottom. |
| 648–655 | `_draw_switch(c: Control, key: String)` | func | Draws an on/off switch. |
| 658–664 | `_buy(line: String)` | func | Buys the current mode amount of a line. |
| 667–671 | `_flash(c: Control)` | func | Purchase feedback: the row or card just bought from lights up for a moment (only for the player's own clicks). |
| 674–684 | `_style_modes()` | func | Restyles the x1/x10/Max buttons after a mode change. |
| 687–714 | `_process(delta: float)` | func | Refreshes tabs, prices, levels, cards and switch states. |
| 717–750 | `_refresh_rows()` | func | Upgrade rows: level detail and the buy button for the current mode. |
| 753–785 | `_refresh_auto()` | func | Auto strip tiles: lock state, switch and tooltip. |
| 788–792 | `_unlocked(id: String)` | func | True when the node (or rebirth node) behind a switch is owned. |
| 795–797 | `_unlock_name_key(id: String)` | func | String key of the unlocking node's name. |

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

### game/scenes/ui/settings_screen.gd (307 satır)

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
| 89–129 | `_build_display(v: VBoxContainer)` | func | Display: four segmented choices and the Auto-skip Seen Cutscenes switch. |
| 132–162 | `_segment(v: VBoxContainer, key: String, label_key: String, opts: Array)` | func | Label and a row of choice buttons in an inset; the current value is gold. |
| 165–171 | `_set_value(key: String, val: Variant, redraw: bool)` | func | Stores a setting, applies it, saves and (for segments) redraws the choices. |
| 174–206 | `_build_audio(v: VBoxContainer)` | func | Audio: Master, Music and Sound Effects sliders (0–100) with their value. |
| 209–276 | `_build_controls(v: VBoxContainer)` | func | Controls: one row per action with its key (click, then press a key), the fixed Esc row, note and Reset to Default. |
| 279–293 | `_key_row(parent: Node, waiting: bool)` | func | Inset row for one key binding (gold-tinted while it waits for a key); returns the row with its HBox. |
| 296–307 | `_input(event: InputEvent)` | func | While a row waits, the next key press is bound to it (Esc cancels); nothing else sees that press. |

### game/scenes/ui/shop_picker.gd (142 satır)

_extends Control — Merchant layer (GDD 5.4.1): opened from the HUD's Merchant button over the Realm; the game waits while it is open._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–6 | `closed` | signal | The layer closed (a ware was bought, or Later). |
| 8–8 | `TILE` | const |  |
| 9–10 | `ART_PX` | const | Ware and Merchant pictures are 64 px pixel art shown at twice their size. |
| 16–59 | `_ready()` | func | Builds the layer from the run's open offer. |
| 62–102 | `_tile(run: RunState, wid: String, index: int)` | func | One ware: name, what it does, how many the run already holds, and its Buy button with the price. |
| 105–116 | `_art(tex: Texture2D)` | func | A pixel-art picture at ART_PX (sharp), or null when the art does not exist. |
| 119–122 | `_pick(index: int)` | func | Buys ware `index` when it is affordable; the offer is used up and the layer closes. |
| 125–129 | `close()` | func | Closes the layer; an offer that was not used waits for the next visit. |
| 132–142 | `_unhandled_key_input(event: InputEvent)` | func | Keys 1-3 buy, Esc is Later. |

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

### game/scripts/combat/army.gd (504 satır)

_class_name Army · extends RefCounted — Majimon army in combat: one shooter per form (base / Evolved) with discrete attacks, skills and status effects (GDD 3.1…_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 15–29 | `rebuild(run: RunState, F: int)` | func | Rebuilds the shooters for floor F, keeping attack and skill timers of forms that stay. |
| 32–71 | `form_list(run: RunState, F: int)` | static func | Every form on the field with its per-hit damage (boss bonus excluded), rate, crit and kit values (GDD 3.7); |
| 74–116 | `_fusion_form` | static func | A Fusion shooter (sim.compute_power): power of the spent stars' units x evolve_power_mult x transfer, class |
| 119–121 | `elem_mult(el: String)` | static func | Element Affinity multiplier of an element (GDD 6, decision 10 Dec 2026 (3)); NajiMon has no element. |
| 124–126 | `_class_mult_raw(run: RunState, cid: String)` | static func | Class damage multiplier without the region advantage: Node/card class bonus x Majimon Power level. |
| 129–131 | `has_elem(f: Dictionary, el: String)` | static func | True when a form carries an element (a Fusion carries both of its own). |
| 134–147 | `_form` | static func | One shooter record; evolved forms read the evo_* columns of classes.json. |
| 150–166 | `card_fx(run: RunState)` | static func | Card mechanics for attacks (GDD 9.5): values from StatSystem; "rate" stats grow 1 + stacks x (value - 1). |
| 169–174 | `haste_cap(run: RunState, F: int)` | static func | Skill Haste cap: Chrono Overdrive card or Endless raises it (GDD 3.7). |
| 177–181 | `decree_mult(run: RunState)` | static func | Sovereign's Decree card: damage x(1 + decree_per_star x weighted stars; a Fusion star counts fusion_star_weight). |
| 184–186 | `form_dps(f: Dictionary)` | static func | Expected damage per second of a form against one target (crit averaged; used for DoT and the sim mirror). |
| 189–242 | `expected(run: RunState, F: int, vs_boss: bool, force_auto := false)` | static func | Mirror of sim.compute_power (test 7 checks it to 1e-9; Blitz Overrun sums its DPS). force_auto: Auto-Strike assumed. |
| 245–291 | `tick(dt: float, cs: CombatSim, hero_max_hp: float)` | func | Advances attack and skill timers and resolves hits; returns the hero heal from Life skills this tick. |
| 294–310 | `_skill_cards(f: Dictionary, pool: Array[Dictionary], cs: CombatSim, base: float)` | func | Skill Echo (chance to recast at skill_echo_power) and Cataclysmic Convergence (every N-th skill: screen-wide nova). |
| 313–316 | `delay_front_skills(seconds: float)` | func | Wave Blast: the front formation column (first FRONT_SLOTS forms) waits longer for its skills (GDD 3.4). |
| 319–320 | `FRONT_SLOTS` | const | Forms in the front formation column (world_view draws three per column). |
| 323–329 | `_alive(list: Array[Dictionary])` | static func | Enemies of a list that are still alive. |
| 332–389 | `_attack(f: Dictionary, pool: Array[Dictionary], cs: CombatSim, skill: bool, power := 1.0)` | func | One attack or skill: primary takes full damage, extra targets (nearest to the primary) take sec (skills: full). |
| 392–403 | `_kinetic_burst(src: Dictionary, cs: CombatSim, raw: float, form_key := "")` | func | Kinetic Burst: a Naji crit sends a ripple around its target (damage share of the hit, small knockback). |
| 406–417 | `volley_shares(pool: Array[Dictionary], bolts: int, spread: bool)` | static func | Primary damage shares [enemy, weight]: Focus (or a single bolt) puts it all on the nearest enemy; Spread deals the |
| 420–424 | `_on_hit(f: Dictionary, e: Dictionary, cs: CombatSim, dps: float, primary: bool, share := 1.0)` | func | Hit effects of the form's elements (GDD 3.8; a Fusion applies both, GDD 4.5). dps: the form's hit DPS on this |
| 427–474 | `_element_hit(f: Dictionary, el: String, e: Dictionary, cs: CombatSim, dps: float, primary: bool, share: float)` | func | One element's hit effect. Control on hit (Knockback, Soak, Root) triggers with chance = the element's cc, its |
| 477–481 | `_on_skill(f: Dictionary, targets: Array[Dictionary], cs: CombatSim, base: float)` | func | Skill side effects: Earth stuns, Air pulls toward the primary target (Astral Storm: icicles on everyone in the vortex). |
| 484–504 | `_element_skill(f: Dictionary, el: String, targets: Array[Dictionary], cs: CombatSim, base: float)` | func | One element's skill side effect. |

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

### game/scripts/combat/combat_sim.gd (536 satır)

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
| 30–31 | `MEMBER_DX` | const | Horde packs (GDD 2.3): world px between members along the walk and across it, and rows of a pack at most. |
| 32–32 | `MEMBER_DY` | const |  |
| 33–33 | `MEMBER_ROWS` | const |  |
| 38–44 | `STATUS` | const | Status fields every enemy record carries (GDD 3.8); timers count down in seconds. |
| 46–47 | `WHOLE_LIMIT` | const | Above this size a value is left as it is (the display shortens it; the integer rule matters for small numbers). |
| 72–76 | `clear()` | func | Removes every enemy and resets the segment clock. |
| 79–111 | `add_wave(F: int, w: int, density: int, speed_mult: float, spawn_at: float, harmless: bool, asc: int = 0)` | func | Adds wave w of floor F (slot i spawns at spawn_at + i * slot_stagger_s). |
| 114–124 | `floor_hp(F: int, waves: int, density: int, asc: int = 0)` | static func | Total HP of the first `waves` waves of floor F (Overrun check, GDD 2.4); no enemy is made and no RNG is used. |
| 127–140 | `add_boss(F: int, speed_mult: float, asc: int = 0)` | func | Adds the floor boss and its region kit (BossAI). |
| 143–157 | `add_summons(boss: Dictionary, count: int, hp: float, role: String, F: int, asc: int)` | func | Royal Summons: role-r adds at the boss with hp each; they drop no coins and leave when the boss falls (GDD 3.4). |
| 160–162 | `dismiss_adds()` | func | Removes summoned adds (the boss fell) without coins. |
| 165–170 | `pos_of(e: Dictionary)` | static func | World position of an enemy record (the approach is stretched by far_stretch, outer lanes stand back by LANE_ARC). |
| 173–175 | `hit_radius(e: Dictionary)` | static func | Mouse hit radius of an enemy in world px: half its sprite height, fixed per role (it does not depend on the art file). |
| 178–185 | `alive_members(e: Dictionary)` | static func | Members of a pack still standing (GDD 2.3): ceil(HP / member HP), 0 once it falls; 1 for a single monster. |
| 188–196 | `member_offset(i: int, count: int)` | static func | World offset of pack member i (0 = front, nearest the hero) from the pack's position: rows across the lane, |
| 199–205 | `pack_reach(e: Dictionary)` | static func | Farthest a pack member stands from the pack's position (0 for a single monster); a cheap bound before member checks. |
| 208–220 | `member_points(e: Dictionary)` | static func | World positions of the standing members of an enemy (a single monster: its own position). The front falls first, |
| 223–228 | `holds(e: Dictionary)` | func | True while this enemy record is still on the field. |
| 231–248 | `pick(point: Vector2)` | func | The enemy under a point (single-target Mouse strike, GDD 3.7): among the bodies that contain the point, the one |
| 251–256 | `lane_extent()` | func | Largest lane offset (in lanes) of the enemies on the field or waiting to spawn; the camera frames this (GDD 13.1). |
| 259–276 | `advance(dt: float)` | func | Advances time: fast-spawn rule, then movement toward the stop distance (slow, root and stun apply). |
| 279–286 | `active()` | func | Spawned enemies sorted by distance to the hero (primary target first). |
| 289–302 | `hit(e: Dictionary, raw: float, primary: bool = true, majimon := false, crit := false, src := "")` | func | Applies already-multiplied damage to one enemy (GDD 3.7 order): resistance minus Shred, then Mark, then conditional |
| 305–310 | `whole(x: float)` | static func | Whole-number hit or coin drop (integer rule, GDD 3.9): weighted rounding keeps the expected value, so 5.4 is |
| 313–328 | `_dot_damage(e: Dictionary, d: float, shares: Dictionary = {})` | func | Takes whole points of damage-over-time from an enemy; the fraction waits in its accumulator. shares: damage meter |
| 331–334 | `effective_resist(e: Dictionary)` | static func | Resistance after Armor Shred (never below 0). |
| 337–352 | `cond_mult(e: Dictionary, majimon: bool)` | func | Conditional card multipliers on one enemy (GDD 3.7 step 4): low HP, slowed, armor broken, rooted; frenzy/overheal. |
| 355–366 | `in_radius(center: Vector2, radius: float)` | func | Active enemies whose body reaches into a circle (area Mouse strike). |
| 369–386 | `control(e: Dictionary, kind: String, amount: float)` | func | Applies a crowd-control effect; bosses get the Stagger rule (short duration, then immunity; GDD 3.4). |
| 389–440 | `status_tick(dt: float)` | func | DoT ticks and status timers (GDD 15.4 step 6). Execute is checked on every living normal enemy. |
| 443–455 | `_poison_wave(src: Dictionary)` | func | Tremor Echo: copies an enemy's Poison stacks to enemies within poison_wave_radius_px. |
| 458–475 | `spread_burn(dead: Dictionary, n: int)` | func | Wildfire Spread: a burning enemy that died passes its Burn to the n nearest living enemies. |
| 478–488 | `take_dead()` | func | Removes and returns dead enemies. |
| 491–516 | `enemy_attacks(dt: float, rage: float, dr: float, ranged_mult: float)` | func | Total damage enemies deal to the hero this tick (attack timers fire once per interval; stun stops them). |
| 519–524 | `total_hp()` | func | Sum of current HP of every enemy. |
| 527–529 | `lane_count(n: int)` | static func | Lanes in use for n bodies on the field: one each, up to LANE_MAX_SIDE on both sides of the hero line. |
| 532–536 | `lane_y(j: int, lanes: int)` | static func | Lane y of body j when `lanes` lanes are in use: the hero line first, then alternating up and down (0, -1, 1, -2, ...). |

### game/scripts/systems/achievement_system.gd (144 satır)

_class_name AchievementSystem · extends RefCounted — Achievement conditions (GDD 14.6, 21.6): each achievements.json condition is read from the profile and the live run._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 6–10 | `COUNTERS` | const | Counters a comparison condition may name. |
| 11–12 | `FLAGS` | const | Flags a "flag:" condition may name. |
| 15–24 | `known(cond: String)` | static func | The condition is written in a known form with a known counter, flag, node or floor. |
| 27–37 | `met(cond: String)` | static func | The condition holds now. |
| 40–83 | `counter(name: String)` | static func | Value of a counter (lifetime profile values; run-only ones read the live run). |
| 86–100 | `flag(name: String)` | static func | A named profile flag. |
| 103–115 | `unlock_new()` | static func | Unlocks every achievement whose condition holds now; returns the new ids (each is announced once). |
| 118–123 | `progress(cond: String)` | static func | Progress of a counter condition as [have, need] (">=" only); empty for flags, nodes, bosses and "<=" conditions. |
| 126–136 | `revealed(a: Dictionary)` | static func | The achievement may be shown: spoilers of Rebirth / Fusion stay hidden until the first Rebirth, those of Endless |
| 139–144 | `steam_name(id: String)` | static func | Steam API name of an achievement ("" when unknown). |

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

### game/scripts/systems/damage_meter.gd (67 satır)

_class_name DamageMeter · extends RefCounted — Damage dealt per source in one run (DPS meter, GDD 12.2): run totals and the rate over the last seconds of fighting._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–6 | `WINDOW_S` | const | Seconds of fighting the current rate looks back on (one bucket per second of game time). |
| 7–8 | `MOUSE` | const | Source keys that are not army forms. |
| 9–9 | `CARDS` | const |  |
| 10–10 | `EXECUTE` | const |  |
| 11–12 | `NOVA` | const | Source id of the hero skill Nova. |
| 20–25 | `add(src: String, d: float)` | func | Credits damage to a source: "mouse", an army form key ("fire", "fire+", "fire+water"), "cards" or "execute". |
| 28–36 | `tick(dt: float)` | func | Advances the fight clock (call only while enemies are on the field, so breaks do not thin the rate). |
| 39–46 | `rate(src: String)` | func | Damage per second of a source over the last WINDOW_S seconds of fighting. |
| 49–59 | `rows()` | func | Every source that dealt damage, strongest first: {src, total, dps, share (of the run's damage)}. |
| 62–67 | `dot_source(key: String)` | static func | Meter source of a damage-over-time key on an enemy ("fire+", "fire+water~fire", "fire~air+"): the form that applied it. |

### game/scripts/systems/dev_saves.gd (102 satır)

_class_name DevSaves · extends RefCounted — Test profiles (GDD 12.5), taken from the sim player so they have a real player's strength: Act 1 with record_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 8–9 | `KINDS` | const | Profile kinds and their fallback Rebirth count / record boss floor (used only when the sim data lacks the kind). |
| 12–13 | `SIM_PROFILES` | const | The sim player's profiles (tools/sim_report.py::dev_profiles): its Nodes, coins and Rebirth tree at those moments. |
| 16–61 | `apply(kind: String)` | static func | Replaces the profile with a test profile; false for an unknown kind. |
| 64–73 | `climb_nodecoin(F: int, R: int)` | static func | NodeCoin of one climb from F1 to F (every floor's waves and boss, Rebirth multiplier): the test profile's budget. |
| 76–91 | `_buy_rb_tree(all: bool)` | static func | Spends the profile's RC on the Rebirth tree in data order, parents first; `all` owns the whole RC tree. |
| 94–102 | `_fill_nodes()` | static func | Buys Node levels cheapest first with the budget (template slot 5 = every Node at max level, then emptied). |

### game/scripts/systems/formulas.gd (440 satır)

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
| 57–61 | `horde_size(F: int)` | static func | Horde (GDD 2.3): pack size of one wave slot. Region 1 is 1, then +horde_per_region a region, at most horde_max. |
| 64–69 | `region_number(F: int)` | static func | Non-cycling region number 1..20 (Endless stays at 20); drives Stamina drain and the element advantage. |
| 72–78 | `stamina_drain(F: int)` | static func | Base Stamina drain per second on floor F (region 1: base; region r: round(r2 x growth^(r-2))). |
| 81–85 | `stamina_steps(record_boss: int)` | static func | Max Stamina steps: one per Region Boss from stamina_step_from_boss up to the Record Boss (0 in Act 1, capped). |
| 88–91 | `max_stamina(stamina_add: float, stamina_mult: float, steps: int)` | static func | Max Stamina = round((stamina_base + flat adds) x percent multiplier x stamina_step_mult^steps). |
| 94–96 | `stamina_drain_mult(pct_mult: float)` | static func | Stamina drain multiplier from Nodes, never below stamina_drain_min_mult. |
| 99–103 | `region_advantage(F: int)` | static func | Region element advantage: bonus + step x ((region - 1) / tier). |
| 106–113 | `dmg(F: int, asc: int = 0)` | static func | Front-row enemy damage per hit on floor F. |
| 116–119 | `moncoin(F: int)` | static func | Unmultiplied front-row MonCoin drop on the real floor F. |
| 122–126 | `nodecoin(F: int, overflow: bool)` | static func | Unmultiplied front-row NodeCoin drop; overflow uses the Node Overflow growth. |
| 129–132 | `is_boss_floor(F: int)` | static func | True on boss floors (every boss_every floors and the final floor). |
| 135–138 | `is_milestone_floor(F: int)` | static func | True on milestone boss floors. |
| 141–146 | `region_index(F: int)` | static func | Region index 1..20; Endless floors cycle back to region 1. |
| 149–153 | `boss_hp(F: int, asc: int = 0)` | static func | Boss HP on floor F (milestone bosses get an extra multiplier). |
| 156–159 | `horde_hp_mult(F: int)` | static func | Horde HP multiplier (Balance v5, GDD 2.3): members carry their own HP, max(1, pack size x horde_member_hp); bosses |
| 162–166 | `pack_hp_mult(F: int)` | static func | HP multiplier of a wave pack: the horde multiplier x act2_wave_growth per region above F100 (bosses: boss_act2_mult). |
| 169–174 | `act2_ward(F: int)` | static func | Elemental Ward (Balance v5, GDD 3.1): Act 2 monsters cut the damage of Majimon that are not Fusions by |
| 177–181 | `boss_act2_mult(F: int)` | static func | Act 2 Boss HP multiplier (GDD 7.1): boss_act2_growth per region above F100, at most boss_act2_steps_max steps. |
| 184–186 | `rebirth_enemy_dmg_mult(rebirths: int)` | static func | Enemy damage multiplier after `rebirths` Rebirths (GDD 7.1); enemy HP does not change. |
| 189–192 | `boss_coin_mult(F: int)` | static func | Boss coin multiplier on floor F. |
| 195–198 | `M(L: int)` | static func | Upgrade damage curve M(L) with a continuous exponent. |
| 201–204 | `V(L: int)` | static func | Hero Vitality curve V(L). |
| 207–209 | `passive_mult(L: int)` | static func | Passive upgrade curve P(L). |
| 212–219 | `upgrade_cost(base_cost: float, L: int, cap: int = -1, growth: float = 0.0)` | static func | Price of the next Realm Upgrade level (L = current level). The cap is soft: with cap >= 0 every level above it |
| 222–224 | `skill_mastery_mult(L: int)` | static func | Skill Mastery curve (GDD 5.4.1): a class's skill damage x (1 + skill_mastery_bonus x L). |
| 227–230 | `shop_floor(F: int)` | static func | The Merchant comes at the end of this floor when it is fought (F5, F15, ...; GDD 5.4.1). |
| 233–237 | `ware_price(unit: float, price: float, count: int)` | static func | Price of a Merchant ware: unit = the whole MonCoin income of the offer's floor, price = the ware's factor, |
| 240–245 | `upgrade_cost_bulk(base_cost: float, L: int, n: int, cap: int = -1, growth: float = 0.0)` | static func | Price of n consecutive Realm Upgrade levels starting at L (sum of the rounded level prices). |
| 248–257 | `upgrade_max_affordable(base_cost: float, L: int, balance: float, max_n: int, cap: int = -1, growth: float = 0.0)` | static func | Largest n such that n levels from L are affordable (capped by max_n). |
| 260–262 | `class_cost_mult(price: float, step: float, k: int)` | static func | Price multiplier of a class for its k-th unit: its base price x its step per unit already bought (GDD 4.2). |
| 265–271 | `auto_strike_rate(level: int, speed_all: float = 1.0)` | static func | Auto-Strike strikes per second (GDD 3.7): step x (1 + Node level) x Attack Speed, capped at auto_strike_max_mult |
| 274–276 | `mouse_rate(level: int, speed_all: float = 1.0)` | static func | Expected Mouse strikes per second (sim and bot): the player clicks by hand until Auto-Strike is faster. |
| 279–281 | `unit_price(k: int, cost_mult: float = 1.0)` | static func | Paid price of the k-th unit: round_coin(unit_cost(k) x Recruiter multiplier). |
| 284–288 | `unit_cost(k: int)` | static func | Unrounded MonCoin price curve of the k-th unit of a class in this run (the k^2 term is the army's natural brake). |
| 291–302 | `floor_coin_units(density: int, F: int, waves: int = -1)` | static func | Front-equivalent coin units of the first `waves` waves of floor F (all waves when -1). |
| 305–311 | `wave_role(w: int, i: int, F: int)` | static func | Enemy role of slot i in wave w on floor F (locked roles fall back to front). |
| 314–316 | `head_start_moncoin(F: int, density: int, floors: float)` | static func | Head Start (GDD 6): base MonCoin a run starts with, `floors` floors' income of its start floor F (before multipliers). |
| 319–326 | `resolve_after_run(resolve: int, new_boss: bool, lost: bool)` | static func | Resolve stacks after a run (GDD 2.4): 0 when the run killed a new Region Boss; +1 (at most resolve_max) when it |
| 329–336 | `blitz_last_floor(record_boss: int, blitz_level: int, swift_return: bool)` | static func | Last Blitz floor for record boss B (0 means no Blitz zone). |
| 339–343 | `trail_waves(trail_thin: float)` | static func | Wave count of a Cruise floor with Trail Memory (round half up). |
| 346–350 | `trail_coin_scale(density: int, F: int, waves: int)` | static func | Per-kill coin multiplier that keeps a thinned floor's total coin equal to a full floor. |
| 353–355 | `can_afford(balance: float, price: float)` | static func | Purchase check with a relative epsilon; never compare floats with ==. |
| 358–361 | `crit_factor(chance: float, cdmg: float)` | static func | Expected crit multiplier: 1 + chance * (crit damage - 1), chance capped. |
| 364–367 | `upgrade_cap(upgrade_cap_add: float, rebirths: int)` | static func | Realm Upgrade soft cap (levels above it cost more) from the upgrade_cap stat bonus and rebirth count. |
| 370–373 | `evolve_req(evolve_req_add: float)` | static func | Units needed for an Evolve (evolve_req stat is negative). |
| 376–378 | `fusion_fee(F: int)` | static func | Fusion fee (GDD 4.5): fusion_fee_front_drops x the floor's base Front-row MonCoin drop (no Rebirth or Coin Gain). |
| 381–385 | `remembered_path_floor(rebirths: int)` | static func | Remembered Path (GDD 7.3): highest boss floor counted as killed after Rebirth number `rebirths` |
| 388–390 | `boss_mutatecoin(tier: int)` | static func | MutateCoin of a Region Boss first kill: tier 0 base, 1 Mutate Abundance I, 2 Mutate Abundance II. |
| 393–399 | `endless_rc_gain(F: int, rewarded: int)` | static func | Endless RC (GDD 8.1): each new 10-floor boss threshold above F200 pays endless_rc_per_threshold on its first |
| 402–406 | `asc_charge(F: int, record_at_start: int)` | static func | Eternal Ascension charge (GDD 8.2): an Endless boss kill or Boss Pass no more than endless_asc_band floors below |
| 409–412 | `endless_cap_bonus(F: int)` | static func | Endless stretch of the Realm Upgrade level cap: + endless_upgrade_cap_per_floor x (F - 200). |
| 415–419 | `gate_floor(rebirths: int)` | static func | Next Rebirth step: the floor whose boss gives one Rebirth right (100 + 10 R). Only the first one (F100, the end of |
| 422–428 | `max_floor(rebirths: int, crown: bool)` | static func | Highest reachable floor: the end of Act 1 until the first Rebirth, then the end of Act 2, F999 with the Crown. |
| 431–440 | `rebirth_rights(rebirths: int, record_boss: int)` | static func | Rebirth rights waiting (GDD 7.1): Rebirth step bosses (F100, F110 ... F190) killed in this cycle minus the Rebirths |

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

### game/scripts/systems/game_settings.gd (153 satır)

_class_name GameSettings · extends RefCounted — Applies Profile.settings (GDD 12.3): window mode, audio buses, rebindable keys (InputMap actions), number format;_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 6–8 | `ACTIONS` | const | Rebindable actions, in the order of the Controls column (labels: ui.key.<action>). Esc is fixed (Settings). |
| 9–10 | `BUSES` | const | Audio buses and their settings.audio keys. |
| 11–12 | `MODIFIERS` | const | Keys that cannot be bound alone. |
| 18–23 | `apply_all()` | static func | Applies every setting that has an engine side. |
| 26–32 | `apply(key: String)` | static func | Applies one Display setting after a change. |
| 35–40 | `apply_window()` | static func | Fullscreen or windowed (never on a headless display or in developer runs). |
| 43–50 | `apply_audio()` | static func | Bus volumes from settings.audio (0..1, linear); the Music and SFX buses are created when missing. |
| 53–68 | `ensure_buses()` | static func | Makes the Music and SFX buses and the mix effects once (GDD 13.3): a gentle compressor on SFX keeps a crowd of |
| 71–79 | `_bus(bus_name: String)` | static func | Index of a bus, adding it (sent to Master) when it does not exist yet. |
| 82–92 | `apply_keys()` | static func | Rebuilds the InputMap actions from settings.keys (an empty key leaves the action unbound). |
| 95–98 | `key_code(act: String)` | static func | Keycode bound to an action (KEY_NONE when unbound). |
| 101–104 | `key_text(act: String)` | static func | Key name shown for an action ("—" when unbound). |
| 107–119 | `rebind(act: String, kc: Key)` | static func | Binds a key to an action; the same key is taken off any other action (GDD 12.3). Returns false for Esc/modifiers. |
| 122–126 | `reset_keys()` | static func | Restores the default keys. |
| 129–131 | `pressed(event: InputEvent, act: String)` | static func | True when the event presses the action (no echo; the action may be missing in tests). |
| 134–141 | `vfx_level()` | static func | VFX intensity: 2 = Full, 1 = Balanced, 0 = Minimal. |
| 144–146 | `dmg_numbers()` | static func | Damage number mode: "all", "crits" or "off". |
| 149–153 | `should_play_cutscene(id: String)` | static func | A cutscene plays unless Auto-skip Seen Cutscenes is on and it was seen before; marks it seen. |

### game/scripts/systems/guide.gd (127 satır)

_class_name Guide · extends RefCounted — Guides (GDD 12.4): the first time the player can use a feature the game stops, lights the place up and says how._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 6–8 | `STEPS` | const | Guide ids in the order they are checked. |
| 9–10 | `INFO` | const | Guides that only explain (closed with "Got it"); the others wait for the player's action. |
| 11–12 | `GAP_S` | const | Seconds between two guides, so they never chain without a breath. |
| 19–21 | `seen(id: String)` | static func | The guide was already shown on this profile. |
| 24–27 | `mark(id: String)` | static func | Marks a guide as shown. |
| 30–32 | `active()` | static func | Guides are on in the settings and for this session. |
| 35–46 | `due(run: RunState, st: int)` | static func | The first guide whose moment has come ("" when none): the run is in play and the feature can be used right now. |
| 49–78 | `_ready_now(id: String, run: RunState, fighting: bool)` | static func | The moment of one guide has come. |
| 81–84 | `begin(id: String, run: RunState)` | static func | Remembers where the player stands when a guide opens (to see the action happen). |
| 87–111 | `done(id: String, run: RunState)` | static func | The player did what the guide shows (or it is no longer possible): the guide closes and the game goes on. |
| 114–119 | `evolve_class(run: RunState)` | static func | The first class that can Evolve now ("" when none). |
| 122–127 | `ready_skill()` | static func | The first hero skill that is ready ("" when none). |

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

### game/scripts/systems/hero_skills.gd (62 satır)

_class_name HeroSkills · extends RefCounted — Hero skills of a run (GDD 3.10): Nova, Rally and Guard. The player triggers them by hand; nothing uses them_

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 6–7 | `IDS` | const | Skill ids in bar order (also the order of P.skill_unlock_boss). |
| 8–9 | `LOOK` | const | Icon glyph (UiIcon) and bar colour of each skill. |
| 17–22 | `unlocked(id: String)` | static func | A skill is unlocked for good once the boss of its floor fell (0 = with the Root Node). |
| 25–27 | `unlock_floor(id: String)` | static func | Floor whose boss unlocks the skill (0 = Root Node). |
| 30–32 | `cooldown(id: String)` | static func | Cooldown length of a skill in seconds. |
| 35–37 | `ready(id: String)` | func | True when the skill is unlocked and off cooldown. |
| 40–44 | `start(id: String)` | func | Starts the cooldown (and the timed effect) of a skill that was just used. |
| 47–52 | `tick(dt: float)` | func | Advances cooldowns and timed effects. |
| 55–57 | `rally_mult()` | func | Majimon damage multiplier while Rally lasts. |
| 60–62 | `guard_dr()` | func | Share of incoming damage Guard removes right now (0 when it is not up). |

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

### game/scripts/systems/pause_menu_text.gd (13 satır)

_class_name PauseMenuText · extends RefCounted — Text of the first row of the game menu and of Back buttons (GDD 12.1): "Back to <screen name>"._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 6–13 | `back(screen_name: String)` | static func | "Back to <screen name>" for a screen script name ("node_tree_screen", "summary", "main_menu", ...); an unknown |

### game/scripts/systems/run_state.gd (180 satır)

_class_name RunState · extends RefCounted — State of one run (lost on death except what Profile already holds)._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 49–56 | `_init()` | func | Starts every class counter at zero. |
| 59–67 | `present(cid: String)` | func | True when any form of a class is on the field (passives and Power rows need this); a Fusion holds NajiMon and |
| 70–72 | `fusion_stars(fid: String)` | func | Stars of a Fusion type (0 if never made this run). |
| 75–81 | `fusion_types(with_cid := "")` | func | Fusion types on the field (stars > 0); with_cid limits them to recipes holding that element. |
| 84–91 | `weighted_stars()` | func | Weighted stars (GDD 4.5): every Evolved star counts 1, every Fusion star fusion_star_weight. |
| 94–100 | `present_classes()` | func | Class ids with any form on the field, in data order. |
| 103–106 | `SNAPSHOT_KEYS` | const | Fields of the floor-start snapshot (GDD 14.3): everything a floor replays from. |
| 107–109 | `LIVE_KEYS` | const | Fields saved live (they change mid-floor and must not replay): cards and rights, MutateCoin count. |
| 112–118 | `pack(keys: Array)` | func | The listed fields as JSON-ready values. |
| 121–159 | `unpack(d: Dictionary)` | func | Restores listed fields from JSON (numbers come back as float: int fields and int maps are converted). |
| 162–164 | `pending_cards()` | func | Card rights waiting for a pick. |
| 167–175 | `army_size()` | func | Units on the field: base units plus units inside Evolved stars and Fusions. |
| 178–180 | `level(line: String)` | func | Level of an upgrade line. |

### game/scripts/systems/spending.gd (254 satır)

_class_name Spending · extends RefCounted — Realm purchases and the single auto-spend algorithm (GDD 5.4): Upgrades, Majimon units and Evolve._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 5–6 | `ALWAYS_LINES` | const | Upgrade lines that are always visible. |
| 9–11 | `level_cap(run: RunState)` | static func | Soft cap of every Realm Upgrade line on the run's current floor (Endless stretches it, GDD 8.1); levels above it cost more. |
| 14–22 | `line_data(line: String)` | static func | upgrade_lines.json record of a line key ("cp:<class>" -> class_power, "pas:<class>" -> passive). |
| 25–27 | `growth(line: String)` | static func | Own price growth of a line (0 = the common upgrade_cost_growth). |
| 30–32 | `line_cap(run: RunState, line: String)` | static func | Soft cap of a line: Skill Mastery has none (its own steep price is its limit). |
| 35–37 | `base_cost(line: String)` | static func | Base price of an upgrade line. |
| 40–51 | `class_lines(run: RunState)` | static func | Class Power lines of classes on the field, their Skill Mastery lines, then Passive lines of active passives |
| 54–56 | `price(run: RunState, line: String, n: int)` | static func | Price of buying n levels of a line now (n <= 0 means none affordable). |
| 59–60 | `MAX_BULK` | const | Most levels one Max purchase may buy. |
| 63–68 | `amount(run: RunState, line: String, mode: int)` | static func | How many levels a buy mode gives: 1, 10 or -1 (Max = as many as the balance allows, at least 1). |
| 71–73 | `over_cap(run: RunState, line: String)` | static func | The next level of a line is above the soft cap (it costs upgrade_overcap_growth more per level above). |
| 76–92 | `buy_upgrade(run: RunState, line: String, n: int)` | static func | Buys n levels of a line if affordable; returns true on success. |
| 95–99 | `ware_price(run: RunState, wid: String)` | static func | Price of a ware of the open Merchant offer (GDD 5.4.1); INF when it is not on offer. |
| 102–115 | `buy_ware(run: RunState, wid: String)` | static func | Buys one ware of the open Merchant offer; the offer closes. Returns true on success. |
| 118–120 | `unit_price(run: RunState, cid: String)` | static func | Price of the next unit of a class (counts units spent on Evolve too; Recruiter discount). |
| 123–126 | `class_mult(run: RunState, cid: String)` | static func | The class's own price multiplier for its next unit (classes.json price, price_step). |
| 129–131 | `can_recruit(_run: RunState, cid: String)` | static func | The class is unlocked (the army has no cap; GDD 4.2, 18). |
| 134–146 | `buy_unit(run: RunState, cid: String)` | static func | Buys one unit of a class if possible; returns true on success. |
| 149–151 | `evolve_req()` | static func | Base units needed for Evolve. |
| 154–156 | `evolve_fee(run: RunState, cid: String)` | static func | Evolve fee: the next unit's price x evolve_fee_units (GDD 4.3). |
| 159–161 | `evolve_ready(run: RunState, cid: String)` | static func | Evolve node owned and enough base units (the fee is checked separately). |
| 164–182 | `evolve(run: RunState, cid: String)` | static func | Evolves a class: spends evolve_req base units and the fee; Twin Evolution may give 2 stars. Returns success. |
| 185–188 | `spendable(run: RunState)` | static func | MonCoin auto-buy may use: the balance minus the Fusion Reserve bank (the bank never exceeds the balance). |
| 191–208 | `auto_spend(run: RunState, force := false)` | static func | Auto-spend (GDD 5.4, same order as sim.spend): Evolve first, then the cheapest candidate, Fusion last. |
| 211–214 | `auto_resting()` | static func | Auto-buy rests on New Ground (GDD 5.4, Balance v4): it spends only on floors already cleared this cycle (the Blitz |
| 217–254 | `_buy_loop(run: RunState, force: bool, upgrades: bool, recruit: bool, evolving: bool)` | static func | Steps 1-2 of the auto-spend: Evolve when ready, else the cheapest open candidate, until nothing is affordable. |

### game/scripts/systems/unit_anim.gd (111 satır)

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
| 76–111 | `enemy_pose(e: Dictionary, enemy_id: String, clock: float, skill_t := -1.0, phase := 0.0)` | static func | Pose of a monster from its combat record: [clip, frame], or ["", 0] when it has no sheet (the still sprite is |

### game/scripts/systems/visuals.gd (556 satır)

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
| 146–158 | `draw_fx(ci: CanvasItem, key: String, t: float, p: Vector2, scale: float, alpha := 1.0)` | static func | Draws the frame of an effect t seconds in, its pivot at p (world px), scale world px per art px. False when the |
| 161–173 | `slug(display_name: String)` | static func | File name of a display name: "Timber Wolf" -> "timber_wolf" (tools/art_import.py uses the same rule). |
| 179–188 | `enemy_id(F: int, role: String)` | static func | Art id of the monster that plays a role in the region of floor F (regions.json monsters), "" when there is none. |
| 191–196 | `region_enemy_ids(F: int)` | static func | Art ids of every monster of the region of floor F. |
| 199–202 | `enemy_texture(F: int, role: String)` | static func | Sprite of the monster that plays a role in the region of floor F, or null. |
| 205–207 | `form_id(cid: String, evo: bool)` | static func | Art id of a base class or its Evolved form ("fire", "fire_evo"). |
| 210–217 | `icon(key: String)` | static func | Icon art for an icon key (nodes.json "icon", GDD 13): "majimon:<class>" / "majimon_evo:<class>" is that form's |
| 220–224 | `form_texture(cid: String, evo: bool, fusion := false)` | static func | Sprite of an army form: base class, Evolved form or Fusion recipe ("a+b"), or null. |
| 227–230 | `region_layer(F: int, layer: String)` | static func | The three layers of a region (GDD 13.1): "ground" (tiles both ways), "top" (scenery strip) and "front" (foreground |
| 236–243 | `card_layout(card_id: String)` | static func | Text boxes of a card picture as fractions of it: {"rarity", "name", "desc"} -> [x, y, w, h] (res://art/cards/ |
| 246–253 | `draw_art(ci: CanvasItem, kind: String, id: String, p: Vector2, h: float)` | static func | Draws the sprite res://art/<kind>/<id>.png centred at p with height h and returns true, or returns false when it |
| 256–262 | `sprite_size(tex: Texture2D, h: float)` | static func | Size a sprite is drawn at for the height h (width capped by SPRITE_MAX_ASPECT). |
| 265–272 | `draw_sprite(ci: CanvasItem, tex: Texture2D, p: Vector2, h: float, tint := Color.WHITE)` | static func | Draws a sprite centred at p with the given height in the caller's units (width capped by SPRITE_MAX_ASPECT); |
| 275–277 | `SHADOW_COLOR` | const | Ground shadow under every body (GDD 13.1): colour, width as a share of the body width, height as a share of the |
| 278–278 | `SHADOW_WIDTH` | const |  |
| 279–279 | `SHADOW_FLAT` | const |  |
| 280–280 | `SHADOW_SINK` | const |  |
| 281–281 | `SHADOW_POINTS` | const |  |
| 284–295 | `draw_shadow(ci: CanvasItem, foot: Vector2, body_w: float)` | static func | Draws a soft flat ellipse on the ground for a body whose feet are at `foot` and whose drawn width is `body_w` |
| 298–301 | `hero_frames(clip: String)` | static func | Frames in a hero animation clip (0 = no sheet, the still sprite is drawn instead). |
| 304–306 | `hero_clip_fps(clip: String)` | static func | Frames per second of a hero animation clip. |
| 309–311 | `hero_clip_length(clip: String)` | static func | Seconds a hero animation clip takes to play once. |
| 314–322 | `hero_frame(clip: String, t: float, n: int)` | static func | Frame shown `t` seconds into a clip of `n` frames: a looping clip wraps to its loop frame, the others hold the last. |
| 325–336 | `draw_hero(ci: CanvasItem, clip: String, t: float, p: Vector2, h: float, tint := Color.WHITE)` | static func | Draws the hero's animation frame with the standing figure `h` world px tall, centred on p (the same point and size |
| 345–368 | `unit_sheet(kind: String, id: String, clip: String)` | static func | Animation sheet of a unit clip, or null: the clip does not exist, or the sheet is still loading. Sheets load in the |
| 371–382 | `drop_unit_sheets(kind: String, keep: Array[String])` | static func | Forgets the loaded unit sheets of a kind, except those of the ids to keep (the monsters of a region left behind |
| 385–388 | `unit_frames(kind: String, id: String, clip: String)` | static func | Frames in a unit clip (0 = no sheet yet: the still sprite is drawn instead). |
| 391–394 | `unit_frame(clip: String, t: float, n: int, loop: bool)` | static func | Frame shown `t` seconds into a unit clip of `n` frames: a loop wraps, a one-shot holds its last frame. |
| 397–417 | `draw_unit` | static func | Draws one frame of a unit clip so that the standing figure is `h` world px tall and centred on p: the same point |
| 420–422 | `body_radius(role: String)` | static func | Placeholder body radius of a role (also used for mouse hit tolerance). |
| 425–427 | `element_color(el: String)` | static func | Colour of an element id. |
| 430–431 | `ETERNAL_TINT` | const | Tint the "Eternal" palette mixes into Endless regions (GDD 8.1). |
| 434–439 | `region_color(F: int)` | static func | Region colour of a floor: its element, shifted toward the Eternal palette on Endless floors (F201+). |
| 442–443 | `LUNAMON_COLOR` | const | LunaMon's warm light (GDD 13.2). |
| 444–445 | `LUNAMON_OFFSET` | const | LunaMon floats at the hero's shoulder (world px offset from the hero). |
| 446–447 | `LUNAMON_HEEL` | const | With its sprite LunaMon stands at the hero's heel instead (world px offset from the hero). |
| 450–462 | `draw_lunamon(ci: CanvasItem, hero: Vector2, clock: float)` | static func | Draws LunaMon, the hero's non-combat companion (GDD 3.1, 13.2): its sprite if the file exists, else a small |
| 465–486 | `draw_shape(ci: CanvasItem, role: String, p: Vector2, col: Color)` | static func | Draws one role shape centred at p on a CanvasItem. |
| 489–493 | `stack_tier(n: int)` | static func | Stack tier of a base form with n units (GDD 4.2): 0 single bolt, 1 volley (x3), 2 big bolts with trail (x6). |
| 496–515 | `draw_majimon(ci: CanvasItem, cid: String, evo: bool, p: Vector2, scale := 1.0)` | static func | Draws a Majimon icon centred at p: its sprite, or the placeholder (colour = element, a rounded body with eyes; |
| 518–520 | `class_color(cid: String)` | static func | Colour of a class's element. |
| 523–556 | `draw_fusion(ci: CanvasItem, fid: String, p: Vector2, scale := 1.0)` | static func | Draws a Fusion icon centred at p: its sprite, or the placeholder (GDD 4.5: a larger body split into its two |

### game/tests/run_tests.gd (3724 satır)

_extends Node — Headless test scene: Formulas vectors, NumberFormat, run loop, army and combat scenarios. Exit code 0 = all passed._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 4–5 | `VECTORS` | const | Generated by tools/export_json.py from tools/sim.py. |
| 6–16 | `INT_ARG_FNS` | const | Arguments that are floors, levels or counts and must be passed as int. |
| 18–19 | `SCENARIO_SEEDS` | const | Seeds per combat scenario (test 7): the Godot average over all of them is compared with the sim. |
| 20–22 | `SCENARIO_RELOAD_S` | const | Majimon reload time between scenario waves. sim.fight has no wave gap (its skills are an average flow), so the |
| 23–26 | `FORMAT_CASES` | const | Number format examples from GDD 14.4. |
| 35–65 | `_ready()` | func | Runs every suite, prints a summary and quits with the result code. |
| 68–191 | `_run_anims()` | func | GDD 13.2: Majimon forms, LunaMon and the Act 1 monsters are animated. Every sheet exists, an army form picks its |
| 194–252 | `_run_tree()` | func | GDD 12.1: a Node tile looks different when it can be bought, when the coin is short, when it is maxed, when it is |
| 255–292 | `_run_meter()` | func | DPS meter (GDD 12.2): every point of damage is credited to its source (overkill is not), damage over time to the |
| 295–334 | `_run_field()` | func | Army on the field (GDD 13.2): one body per class or Fusion, each keeps its slot when others join, nothing flies |
| 337–429 | `_run_vfx()` | func | GDD 13.1: every class has a hit and a skill effect sheet; an attack tells the view which monster it struck and the |
| 432–439 | `_buttons_in(n: Node)` | func | Every Button under a node, in tree order. |
| 442–450 | `_label_with(n: Node, text: String)` | func | First Label under a node whose text is exactly `text` (null when none). |
| 453–458 | `_button_with(n: Node, text: String)` | func | The Button under a node that shows a text, or null. |
| 461–616 | `_run_menus()` | func | GDD 12.1-12.3: Esc opens the game menu (Pause in a run, the menu card between runs), the Node Tree has the gear |
| 619–646 | `_run_vectors()` | func | Calls every Formulas function listed in the vector file and compares with tolerance. |
| 649–656 | `_run_format()` | func | Checks NumberFormat against the documented examples. |
| 659–683 | `_run_loop()` | func | Plays one run from F1 with auto-strike and auto-spend until death (step 2 loop). |
| 686–695 | `_step_until(pred: Callable, max_steps: int)` | func | Steps the run until a predicate holds or the step budget runs out; returns true if the predicate held. |
| 698–735 | `_run_first_run()` | func | GDD 15.6-B #1 (Balance v3): the first run is a normal run with 20 Stamina; it ends "exhausted" after about 20 s, |
| 738–826 | `_run_stamina()` | func | GDD 2.6: Stamina drains by region rate in waves, gaps and transitions; not in Blitz or Boss fights; a Boss kill and |
| 829–831 | `_whole(x: float)` | func | True when x is a whole number. |
| 834–837 | `BOT_MC_ORDER` | const | Order in which the playtest bot spends MutateCoin and Rebirth Coin (the simulator's player uses the same order). |
| 838–841 | `BOT_RC_ORDER` | const |  |
| 844–985 | `_run_playtest()` | func | Bot playthrough in the real game loop (developer report, never part of the default run): |
| 988–989 | `BOT_WARES` | const | Simulator preference order of the Merchant's wares (content.WARES sim_rank). |
| 992–1004 | `_playtest_shop(run: RunState)` | func | The playtest bot at the Merchant (GDD 5.4.1), the simulator's player: while an offer waits it sets sim_shop_save of |
| 1007–1026 | `_playtest_hands(rng: RandomNumberGenerator, skill_at: Dictionary)` | func | The playtest bot's hands (GDD 3.10): presses each ready skill after a random wait (about sim_skill_use of the ideal |
| 1029–1036 | `_purchase_count(run: RunState)` | func | Purchases made in a run so far: Upgrade levels plus units bought (the playtest bot's activity counter). |
| 1039–1084 | `_playtest_buy_nodes(policy: String, rng: RandomNumberGenerator)` | func | Spends Rebirth Coin, MutateCoin and NodeCoin by the bot's policy (cheapest, random, no_stamina, no_build); returns |
| 1087–1132 | `_run_soft_cap()` | func | GDD 5.2 soft cap: Upgrade levels above the cap stay buyable at a surcharge, so MonCoin always has a use. |
| 1135–1187 | `_run_integers()` | func | GDD 3.9 integer rule: enemy HP, hero HP, Stamina maximum, hits, coins and prices are whole numbers. |
| 1190–1281 | `_run_climb()` | func | GDD 15.6-B #3: Record Boss F50, Blitz Path 0: F1-44 are crossed by the Blitz scene (no fight, lump rewards, 4 Boss |
| 1284–1344 | `_run_overrun()` | func | GDD 2.4 (Overrun): a floor the army melts within overrun_s falls at once: full coins, no Stamina, no transition; |
| 1347–1391 | `_run_resolve()` | func | GDD 2.4 (Resolve): a lost run adds a stack (damage, Max HP and Max Stamina for the next run), a Retreat does not, |
| 1394–1486 | `_run_hands()` | func | GDD 3.10: hero skills (unlock, effect, cooldown), the Boss's charged attack (break it by a click on the weak point |
| 1489–1595 | `_horde_probe()` | func | GDD 5.4.1 / 6.6: Merchant (offer on fought F5 floors, price, one ware per offer, run-long stat), Skill Mastery |
| 1598–1609 | `_dev_dump()` | func | Developer: prints the Nodes each Act 1 test profile owns, per branch, and its Stamina, HP and damage stats. |
| 1612–1693 | `_run_guide()` | func | player does the thing, an info guide with "Got it"; each shows once; the switch in Settings turns them off. |
| 1696–1796 | `_run_audio()` | func | Element Affinity (GDD 6): a class takes its element's bonus, a Fusion takes the bonuses of both elements multiplied. |
| 1799–1822 | `_run_affinity()` | func |  |
| 1825–1871 | `_run_prices()` | func | GDD 4.2, 6.5: every class has its own unit price; a higher tier of a Node chain opens between the last two level |
| 1874–1992 | `_run_depth()` | func | (own price growth, no cap, skill damage), exclusive Nodes, class Bonds, Kinship and the Echo branch. |
| 1995–2065 | `_run_army()` | func | GDD 4.2-4.4 / 5.4: unit prices and cap, Evolve rules, passives, auto-spend order and automation gating. |
| 2068–2098 | `_run_backline()` | func | GDD 3.1: Majimon skip the back row while a front enemy is up; Backline Focus classes aim at it first. |
| 2101–2151 | `_run_volley()` | func | Focus / Spread volley (GDD 4.2): shares always sum to 1; Focus hits one enemy, Spread splits over the nearest, |
| 2154–2230 | `_run_boss()` | func | Boss kit (GDD 3.4): the damage budget keeps the average boss DPS, Phase 2, regen, Armor Stance, summons, projectiles. |
| 2233–2338 | `_run_cards()` | func | GDD 15.6-B #8: 10 000 offers from one seed - first-slot rarity within 1% of its weight share, no duplicate and no |
| 2341–2506 | `_run_mouse()` | func | Mouse strike (GDD 3.7): single target until the first area bonus, free clicking, Auto-Strike, the spell's flight, the |
| 2509–2517 | `_click(button := MOUSE_BUTTON_LEFT, pressed := true)` | func | Atmosphere particles and ground shadows (GDD 13.1): every region has a particle set whose sprites exist; the VFX |
| 2520–2574 | `_run_toasts()` | func | Toasts close on a click (user decision): the shared helper, the achievement toast queue and the two HUD notices. |
| 2577–2633 | `_run_atmosphere()` | func |  |
| 2636–2744 | `_run_hero()` | func | Hero animation (GDD 13) and the two short beats around a run (GDD 2.5): every clip has its sheet; the clip follows |
| 2747–2756 | `_dummy(cs: CombatSim, dist: float, hp: float, y := 0.0)` | func | A plain test enemy (status fields included) at a distance from the hero and a lane offset. |
| 2759–2869 | `_run_card_fx()` | func | Card mechanics (GDD 9.5): conditional damage, Chilling Field, Permafrost, Tremor Echo, Wildfire, Magma Tempest, |
| 2872–2940 | `_run_scenarios()` | func | GDD 15.6-B #7: fixed armies at F30/F60/F100 - Army.expected equals sim.compute_power (1e-9); |
| 2943–2985 | `_run_power()` | func | Act 2 power vectors (GDD 4.5, 7.3): Fusion forms, Star Resonance, Fusion Overdrive, Passive Mastery, advantage once, |
| 2988–3109 | `_run_fusion()` | func | GDD 4.5 / 5.4: Fusion Table (stars, unit power, fee, Collection), weighted stars, auto order, Reserve, Excluded |
| 3112–3234 | `_run_rebirth()` | func | GDD 7.1-7.4: gate and Rebirth resets, RC tree rules, Remembered Path, Mutate Abundance, Keep Merge, Eternal Power, |
| 3237–3242 | `_kill_boss(F: int)` | func | Kills the boss of floor F at once (dev jump, enemies cleared, reward order of a real kill). |
| 3245–3384 | `_run_endless()` | func | GDD 8 + test 6 (15.6-B): R10 gate -> F200 -> Crown; Endless RC thresholds paid once; Ascension charges, band and |
| 3387–3471 | `_run_achievements()` | func | GDD 14.6 / 21.6: every achievement condition is valid; each unlocks once when its condition holds; Steam is off |
| 3474–3511 | `_run_perf()` | func | GDD 14.1 / 19 (F200+ stress): one combat step with 100+ enemies, a full Endless army and every card hook stays well |
| 3514–3516 | `_disk(d: Dictionary)` | func | A save document after a trip through JSON text (as on disk). |
| 3519–3574 | `_run_save()` | func | GDD 14.3: profile round trip at full precision, atomic write with .bak fallback, migration, templates, hints. |
| 3577–3634 | `_run_resume()` | func | GDD 15.6-B test 9: leave with an offer open -> same offer and rights after loading; leave mid-floor -> the floor |
| 3637–3673 | `_fight_waves(r: RunState, count: int)` | func | Plays waves 0..count-1 (w = k mod 10) at full HP with the wave gap reload before each; returns [time sum, |
| 3676–3709 | `_run_settings()` | func | GDD 12.3 Settings: key rebinding (duplicate key moves, Esc refused, reset), scientific numbers, settings merge, |
| 3712–3717 | `_check(ok: bool, name: String)` | func | Counts one named assertion. |
| 3720–3723 | `_err(msg: String)` | func | Records and prints one failure. |

### game/tests/run_tests.tscn (6 satır)

_kök: RunTests (Node) · 1 node · script: res://tests/run_tests.gd_

### game/ui/ui_icon.gd (181 satır)

_class_name UiIcon · extends Control — Small vector icon drawn in code (placeholder until icon art exists); kind picks the glyph._

| Satır | Sembol | Tür | Açıklama |
|---|---|---|---|
| 11–12 | `PIXEL_ART_MAX` | const | Art up to this size is pixel art: it is drawn at a whole multiple of its size; bigger pictures are fitted. |
| 17–25 | `make(k: String, col: Color, s: float = 20.0)` | static func | Creates an icon of a kind, colour and size. |
| 28–157 | `_draw()` | func | Draws the glyph inside the control rect. |
| 160–162 | `_poly(pts: Array, col: Color)` | func | Filled polygon in the icon colour. |
| 165–167 | `_line(pts: Array, w: float)` | func | Open polyline in the icon colour. |
| 170–181 | `_draw_art()` | func | Draws the icon art centred in the control: pixel icons at a whole multiple (sharp), bigger sprites fitted smoothly. |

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
| 210–222 | `menu_button(side: float)` | static func | The square gear button that opens the game menu (Settings, Main Menu); the tooltip names the key. |
| 225–239 | `click_to_close(card: Control, close: Callable)` | static func | Makes a toast card close on a left click: the card takes the click (it never reaches the world), every child lets |

## 5. Belge bölümleri

### CLAUDE.md (118 satır)

| Satır | Başlık |
|---|---|
| 10–45 | GDD özeti (oyun kuralları buradan izlenir) |
| 46–54 | Belge sistemi |
| 55–61 | Bir şey yapmadan ÖNCE |
| 62–69 | Bir şey yaptıktan SONRA |
| 70–103 | Komutlar (ayrıntı: TECHNICAL §2.2, §9) |
| 104–113 | Kesin kurallar |
| 114–118 | Ortam |

### docs/TECHNICAL.md (987 satır)

| Satır | Başlık |
|---|---|
| 14–40 | 0. Hızlı bakış |
| 41–79 | 1. Depo düzeni |
| 80–137 | 2. Tek veri kaynağı ve üretim hattı |
| 85–101 | ↳ 2.1. Kim neyi üretir |
| 102–125 | ↳ 2.2. Komutlar |
| 126–137 | ↳ 2.3. Değişiklik türüne göre etki |
| 138–161 | 3. tools/ modülleri |
| 162–646 | 4. Godot mimarisi |
| 167–188 | ↳ 4.1. Proje yerleşimi (`game/` = `res://`) |
| 189–207 | ↳ 4.2. Autoload'lar ve statik sınıflar |
| 208–230 | ↳ 4.3. Savaş döngüsü (sabit 60 Hz) |
| 231–265 | ↳ 4.4. Run durum makinesi (`RunManager`) |
| 266–303 | ↳ 4.5. EventBus sinyalleri |
| 304–315 | ↳ 4.6. Sayılar |
| 316–336 | ↳ 4.7. Kayıt (GDD §14.3) |
| 337–343 | ↳ 4.8. Yerelleştirme (yalnızca İngilizce) |
| 344–355 | ↳ 4.9. Kodlama sırası (GDD §15.7) |
| 356–377 | ↳ 4.10. Görseller: sprite varsa sprite, yoksa yer tutucu (GDD §13, §18) |
| 378–399 | ↳ 4.11. UI/UX referans tasarımları |
| 400–456 | ↳ 4.12. Görsel üretim hattı: konsept → PixelLab → oyun (GDD §13, §18) |
| 457–484 | ↳ 4.13. Mouse vuruşu, şeritler ve kamera (GDD §2.3, §3.7, §13.1, §18) |
| 485–508 | ↳ 4.14. Ana karakter animasyonu, run bitiş yazısı ve Revive esi (GDD §2.5, §13, §18) |
| 509–553 | ↳ 4.15. Majimon, LunaMon ve canavar animasyonları (GDD §13, §18.2) |
| 554–575 | ↳ 4.16. Vuruş ve skill efektleri (GDD §13.2, §18) |
| 576–582 | ↳ 4.17. DPS metre (GDD §12.2, §18) |
| 583–598 | ↳ 4.18. Oyuncunun elleri: yetenekler, Boss'un yüklü saldırısı, sandık, otomasyon molası (GDD §3.10, §5.4, §18) |
| 599–614 | ↳ 4.19. Tüccar, Skill Mastery ve yeni Node kuralları (GDD §5.4.1, §6.6, §18) |
| 615–625 | ↳ 4.20. Kılavuzlar, Achievements ekranı, fiyat kuralları (GDD §3.7, §4.2, §6.5, §12, §18; 10 Aralık 2026 (2)) |
| 626–635 | ↳ 4.21. Sürü paketleri, sayı birleştirme, Element Kalkanı ve Denge v5 (GDD §2.3, §3.1, §6.6, §18; 10 Aralık 2026 (3)) |
| 636–646 | ↳ 4.22. Ses ve müzik (`Audio`; GDD §13.3, §18; 10 Aralık 2026 (3)) |
| 647–698 | 5. Formül referansı (Godot `Formulas` ↔ simülatör ↔ test vektörleri) |
| 699–723 | 6. Veri sözleşmeleri (`godot_data` → `res://`) |
| 724–883 | 7. Eylem dizini |
| 729–749 | ↳ 7.1. Veri ve denge (değişiklik her zaman `content.py`'de) |
| 750–762 | ↳ 7.2. Oyun metni (yalnızca İngilizce) |
| 763–853 | ↳ 7.3. Oyun mantığı (referans uygulama → Godot karşılığı) |
| 854–883 | ↳ 7.4. Üretim hattı ve belgeler |
| 884–910 | 8. Kodlama kuralları |
| 911–933 | 9. Test ve doğrulama |
| 913–922 | ↳ 9.1. Python tarafı (şimdi çalışıyor) |
| 923–933 | ↳ 9.2. Godot tarafı (proje kurulunca) |
| 934–961 | 10. Belge bakımı (zorunlu iş akışı) |
| 962–987 | 11. Açık işler |

### GDD & Balance/Majimon_GDD_v2.0.md (3991 satır)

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
| 165–317 | 2. Temel Oynanış Döngüsü ve Oyun Modları |
| 167–174 | ↳ 2.1. Üç Katmanlı Döngü |
| 175–178 | ↳ 2.2. Realm ve "Revive" Felsefesi |
| 179–206 | ↳ 2.3. Dalga, Kat ve Boss Akışı |
| 207–246 | ↳ 2.4. Momentum Climb: Revive, Rekor Boss, Boss Pass ve Blitz |
| 247–255 | ↳ 2.5. Ölüm, Özet Ekranı ve Retreat |
| 256–308 | ↳ 2.6. Stamina: Run Saati |
| 309–317 | ↳ 2.7. Oyun Modları |
| 318–649 | 3. Savaş Mekaniği ve Stat Mimarisi |
| 320–340 | ↳ 3.1. Kamera, Konumlandırma ve Hedefleme |
| 341–367 | ↳ 3.2. Düşman Rolleri |
| 368–412 | ↳ 3.3. Düşman Eğrileri |
| 413–444 | ↳ 3.4. Boss, Öfke ve Kontrol Kuralları |
| 445–457 | ↳ 3.5. Ana Karakter (Hayatta Kalma) |
| 458–555 | ↳ 3.6. Stat Birleştirme Kuralı (StatSystem) |
| 556–592 | ↳ 3.7. Hasar Hattı |
| 593–609 | ↳ 3.8. Durum Etkileri |
| 610–620 | ↳ 3.9. Tam Sayı Kuralı |
| 621–649 | ↳ 3.10. Oyuncunun Elleri: Yetenekler, Yüklü Saldırı ve Sandık |
| 650–1018 | 4. Majimon Sistemi: Sınıflar, Evolve ve Elemental Fusion |
| 652–750 | ↳ 4.1. Temel Sınıflar ve Taban Statlar |
| 751–780 | ↳ 4.2. Satın Alma ve Öz Birikimi (sınırsız ordu) |
| 781–859 | ↳ 4.3. Evolve (Tier 2) |
| 860–882 | ↳ 4.4. Pasifler |
| 883–922 | ↳ 4.5. Elemental Fusion (Tier 3, Act 2) |
| 923–1018 | ↳ 4.6. Fusion Kataloğu (28) |
| 1019–1156 | 5. Ekonomi, Para Birimleri ve Sayısal Denge Modeli |
| 1021–1035 | ↳ 5.1. Dört Para Birimi |
| 1036–1067 | ↳ 5.2. Realm Upgrade Menüsü (MonCoin, run içi) |
| 1068–1087 | ↳ 5.3. Birim, Evolve ve Fusion Fiyatları |
| 1088–1119 | ↳ 5.4. Harcama Önceliği ve Otomasyon |
| 1120–1144 | ↳ 5.4.1. MonCoin'e Anlamlı Harcama: Tüccar ve Skill Mastery |
| 1145–1156 | ↳ 5.5. Matematiksel Omurga (neden bu sayılar) |
| 1157–1423 | 6. Normal Node Ağacı (119 Node) |
| 1159–1187 | ↳ 6.1. Mimari, Satın Alma ve Respec |
| 1188–1198 | ↳ 6.2. Prolog ve Root |
| 1199–1228 | ↳ 6.3. Fiyat Üretimi (tek formül) |
| 1229–1237 | ↳ 6.4. MutateCoin Bütçesi |
| 1238–1406 | ↳ 6.5. Dal Tabloları |
| 1407–1423 | ↳ 6.6. Derin Ağaç: Bağlar, Ödünleşimli Yollar ve Rebirth Dalı |
| 1424–1510 | 7. Rebirth (Prestige) ve Act 2 |
| 1426–1462 | ↳ 7.1. Rebirth Basamakları, Haklar ve Çarpanlar |
| 1463–1473 | ↳ 7.2. Sıfırlanan ve Korunan |
| 1474–1503 | ↳ 7.3. Rebirth Ağacı (16 RC Node + Crown + Eternal Power) |
| 1504–1510 | ↳ 7.4. Crown of Eternity ve Eternal Power |
| 1511–1558 | 8. Endless Mode (F201–F999) |
| 1513–1537 | ↳ 8.1. Kurallar |
| 1538–1549 | ↳ 8.2. Eternal Ascension (kendi kendini dengeleyen ilerleme) |
| 1550–1558 | ↳ 8.3. Başlangıç Katı ve Sayı Hassasiyeti |
| 1559–1660 | 9. Roguelite Kart Sistemi (42 Kart) |
| 1561–1574 | ↳ 9.1. Ne Zaman Kart Gelir |
| 1575–1588 | ↳ 9.2. Nadirlik |
| 1589–1605 | ↳ 9.3. Teklif Algoritması (Godot: `CardOffer.gd`) |
| 1606–1613 | ↳ 9.4. Kart Etkisinin Hesaba Girişi |
| 1614–1660 | ↳ 9.5. Kart Havuzu |
| 1661–1960 | 10. Dünya, 20 Bölge ve Bestiary |
| 1663–1672 | ↳ 10.1. Element Avantaj Döngüsü |
| 1673–1699 | ↳ 10.2. Bölge ve Boss Verisi (oyun verisi: `regions.json`) |
| 1700–1750 | ↳ 10.3. Harita Yapısı |
| 1751–1854 | ↳ 10.4. Act 1 Yaratık Kataloğu (50 Monster) |
| 1855–1960 | ↳ 10.5. Act 2 Yaratık Kataloğu (50 Monster) |
| 1961–2006 | 11. Hikaye, Anlatım ve Karakterler |
| 1963–1970 | ↳ 11.1. Dünya ve Ana Çatışma |
| 1971–1975 | ↳ 11.2. Ana Karakter ve Yoldaş: LunaMon |
| 1976–1990 | ↳ 11.3. İki Perdelik Hikaye Akışı ve Sürprizler |
| 1991–2006 | ↳ 11.4. v2.0 Anlatım Eklemeleri |
| 2007–2156 | 12. UI / UX, Kontroller ve FTUE |
| 2011–2032 | ↳ 12.1. Ekran Akış Haritası |
| 2033–2059 | ↳ 12.2. Realm HUD ve Panel Yerleşimi |
| 2060–2073 | ↳ 12.2.1. Arayüz Stili (karar, 7 Aralık 2026) |
| 2074–2129 | ↳ 12.3. Kontroller, Kısayollar ve QoL |
| 2130–2151 | ↳ 12.4. İlk Kullanıcı Deneyimi (FTUE) |
| 2152–2156 | ↳ 12.5. Demo ve Test Kayıtları |
| 2157–2367 | 13. Görsel Sanat Yönü ve Ses Tasarımı |
| 2181–2222 | ↳ 13.1. 2D Pixel Art Standartları |
| 2223–2255 | ↳ 13.2. Animasyon ve VFX |
| 2256–2367 | ↳ 13.3. Ses Tasarımı ve Müzik (kullanıcı isteği 10 Aralık 2026 (3)) |
| 2368–2491 | 14. Teknik Mimari, Kayıt ve Steam |
| 2370–2388 | ↳ 14.1. Motor ve Proje Yapısı |
| 2389–2401 | ↳ 14.2. Autoload'lar (Global Tekiller) ve Statik Sınıflar |
| 2402–2451 | ↳ 14.3. Kayıt Sistemi |
| 2452–2466 | ↳ 14.4. Sayı Hassasiyeti ve Biçim |
| 2467–2473 | ↳ 14.5. Performans |
| 2474–2491 | ↳ 14.6. Steam ve Yerelleştirme |
| 2492–2746 | 15. Godot Uygulama Rehberi |
| 2496–2519 | ↳ 15.1. Veri Dosyaları (`res://data/`) |
| 2520–2609 | ↳ 15.2. Çekirdek Formüller (`Formulas.gd`) |
| 2610–2660 | ↳ 15.3. StatSystem |
| 2661–2678 | ↳ 15.4. Savaş Döngüsü (sabit 60 Hz) |
| 2679–2706 | ↳ 15.5. Run Akışı (`RunManager` durum makinesi) |
| 2707–2734 | ↳ 15.6. Prototip Ölçümleri ve Kabul Testleri |
| 2735–2746 | ↳ 15.7. Önerilen Kodlama Sırası |
| 2747–2924 | 16. Simülasyon Doğrulaması |
| 2749–2762 | ↳ 16.1. Yöntem |
| 2763–2787 | ↳ 16.2. Kabul Ölçütleri |
| 2788–2841 | ↳ 16.3. Boss Başına Run Sayısı |
| 2842–2859 | ↳ 16.4. Rebirth Döngüleri |
| 2860–2876 | ↳ 16.5. Endless İlerlemesi (tohum 1) |
| 2877–2888 | ↳ 16.6. Zaman Düğmeleri (akışı değiştirmeden süre ayarı) |
| 2889–2897 | ↳ 16.7. Bilinen Yaklaşımlar |
| 2898–2924 | ↳ 16.8. Oyuncu Tipi Testi (Denge v3.1) |
| 2925–2965 | 17. v1.0 İncelemesinin Karşılanması |
| 2966–3170 | 18. Karar Kaydı |
| 2968–3061 | ↳ 18.1. Kullanıcı Kararları (7 Aralık 2026) |
| 3062–3158 | ↳ 18.2. Tasarım Varsayılanları (bu belgeyle karara bağlandı) |
| 3159–3170 | ↳ 18.3. Denge v3'ün Araştırma Dayanağı (8 Aralık 2026) |
| 3171–3207 | 19. Üretim Yol Haritası ve Sürüm Geçmişi |
| 3173–3190 | ↳ 19.1. Üretim Aşamaları |
| 3191–3198 | ↳ 19.2. Çıkış Sonrası Genişletme |
| 3199–3207 | ↳ 19.3. Belge Sürüm Geçmişi |
| 3208–3226 | 20. Kaynaklar |
| 3227–3991 | 21. Ek: Oyun İçi İngilizce Metin Kataloğu |
| 3231–3624 | ↳ 21.1. Arayüz Metinleri (`ui.*`, 389 anahtar) |
| 3625–3647 | ↳ 21.2. Hikâye Altyazıları (`story.*`, 18 anahtar) |
| 3648–3771 | ↳ 21.3. Node Açıklamaları (`node.<id>.desc`) |
| 3772–3794 | ↳ 21.4. Rebirth Node Açıklamaları (`rb.<id>.desc`) |
| 3795–3841 | ↳ 21.5. Kart Açıklamaları (`card.<id>.desc`) |
| 3842–3919 | ↳ 21.6. Steam Başarımları (31) |
| 3920–3991 | ↳ 21.7. Diğer Oyun Metinleri |

### tools/gdd_src (GDD v2 kaynakları → bölüm)

| Kaynak | Satır | İlk başlık |
|---|---|---|
| `tools/gdd_src/00_belge.md` | 60 | MAJIMON — Game Design Document v2.0 (Final) |
| `tools/gdd_src/01_vizyon.md` | 40 | 1. Yönetici Özeti ve Oyun Vizyonu |
| `tools/gdd_src/02_dongu.md` | 107 | 2. Temel Oynanış Döngüsü ve Oyun Modları |
| `tools/gdd_src/03_savas.md` | 194 | 3. Savaş Mekaniği ve Stat Mimarisi |
| `tools/gdd_src/04_majimon.md` | 296 | 4. Majimon Sistemi: Sınıflar, Evolve ve Elemental Fusion |
| `tools/gdd_src/05_ekonomi.md` | 101 | 5. Ekonomi, Para Birimleri ve Sayısal Denge Modeli |
| `tools/gdd_src/06_node.md` | 128 | 6. Normal Node Ağacı ({{X:node_count}} Node) |
| `tools/gdd_src/07_rebirth.md` | 55 | 7. Rebirth (Prestige) ve Act 2 |
| `tools/gdd_src/08_endless.md` | 47 | 8. Endless Mode (F201–F999) |
| `tools/gdd_src/09_kartlar.md` | 51 | 9. Roguelite Kart Sistemi (42 Kart) |
| `tools/gdd_src/10_dunya.md` | 278 | 10. Dünya, 20 Bölge ve Bestiary |
| `tools/gdd_src/11_hikaye.md` | 45 | 11. Hikaye, Anlatım ve Karakterler |
| `tools/gdd_src/12_ui.md` | 149 | 12. UI / UX, Kontroller ve FTUE |
| `tools/gdd_src/13_sanat.md` | 151 | 13. Görsel Sanat Yönü ve Ses Tasarımı |
| `tools/gdd_src/14_teknik.md` | 123 | 14. Teknik Mimari, Kayıt ve Steam |
| `tools/gdd_src/15_godot.md` | 254 | 15. Godot Uygulama Rehberi |
| `tools/gdd_src/16_sim.md` | 74 | 16. Simülasyon Doğrulaması |
| `tools/gdd_src/17_inceleme.md` | 40 | 17. v1.0 İncelemesinin Karşılanması |
| `tools/gdd_src/18_kararlar.md` | 204 | 18. Karar Kaydı |
| `tools/gdd_src/19_yol.md` | 36 | 19. Üretim Yol Haritası ve Sürüm Geçmişi |
| `tools/gdd_src/20_kaynak.md` | 18 | 20. Kaynaklar |
| `tools/gdd_src/21_metinler.md` | 37 | 21. Ek: Oyun İçi İngilizce Metin Kataloğu |

## 6. godot_data (üretilir: `tools/export_json.py`)

| Dosya | Bayt | Yapı |
|---|---|---|
| `godot_data/README.md` | 1766 | açıklama |
| `godot_data/achievements.json` | 9115 | liste, 66 kayıt |
| `godot_data/boss_abilities.json` | 856 | nesne, 10 anahtar: heavy_strike, multi_strike, projectile_volley, armor_stance, regen, breath_cone, … |
| `godot_data/cards.json` | 9453 | nesne, 7 anahtar: rarities, rarity_weights, luck1_delta, luck2_delta, mythic_awakening_mult, rarity_colors, … |
| `godot_data/classes.json` | 6955 | liste, 9 kayıt |
| `godot_data/dev_profiles.json` | 9967 | nesne, 5 anahtar: f50, f100, r1, act2, crown |
| `godot_data/enemy_roles.json` | 987 | nesne, 3 anahtar: roles, wave_pattern, role_unlock_floor |
| `godot_data/fusions.json` | 3660 | liste, 28 kayıt |
| `godot_data/nodes.json` | 61985 | liste, 119 kayıt |
| `godot_data/params.json` | 6421 | nesne, 218 anahtar: version, language, waves_per_floor, boss_every, milestone_every, act1_last_floor, … |
| `godot_data/passives.json` | 454 | nesne, 8 anahtar: fire, water, earth, air, light, void, … |
| `godot_data/rebirth_nodes.json` | 3215 | liste, 18 kayıt |
| `godot_data/regions.json` | 10199 | liste, 20 kayıt |
| `godot_data/stats.json` | 4586 | nesne, 82 anahtar: mouse_dmg_pct, mouse_dmg_add, majimon_dmg_pct, element_dmg_pct, class_dmg_pct, class_speed_pct, … |
| `godot_data/test_vectors.json` | 150700 | nesne, 6 anahtar: version, tolerance_rel, note, vectors, combat, power |
| `godot_data/upgrade_lines.json` | 389 | nesne, 5 anahtar: mouse_attack, hero_vitality, class_power, passive, skill_mastery |
| `godot_data/wares.json` | 757 | liste, 6 kayıt |
| `godot_data/i18n/strings.csv` | 58685 | CSV, 1270 satır (başlık dahil) |

