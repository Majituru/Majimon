# Majimon — Değişiklik Günlüğü

En yeni sürüm en üsttedir. Sürüm başına **bir girdi, en çok 5 satır**: ne değişti, neden, doğrulama. Yalnızca son 5 sürüm burada kalır; eskiler ve (1)–(42) ayrıntılı girdileri `docs/archive/CHANGELOG_old.md`'dedir.

## update-v0.62 – Round 34 (weak point clear of the HUD, Boss HP bar, Summary guard) (2026-12-14)
- Zayıf nokta artık HUD kartlarının altına düşmüyor (`RunManager.weak_bounds` ← `world_view.gd::WEAK_SAFE`): MC'nin tıklamalarını kart yutuyordu, test tıklayıcısı arayüzü atladığı için kesebiliyordu.
- Boss savaşında üst çubuk Boss'un kalan canını gösterir (önce hep doluydu); Özet düğmeleri `P.summary_click_guard_s` tıklanmaz.
- Godot tam paket 3102 geçti, bilinen 4 eski başarısızlık; yükleme 54/0. v0.53 arşive.

## update-v0.59 – Round 32 (current HP grows with Max HP) (2026-12-14)
- Run içinde Max HP her büyüdüğünde (Vitality, kart, mal, sahneye giren sınıfın pasifi) mevcut can da o kadar artar (`RunManager.refresh_hero_max_hp`; önce yalnızca Vitality); MC'nin run'ı 6.15K / 9.23K canla başlıyordu.
- Resolve'un yeni Boss'ta yarıya inmesi kullanıcı kararı (13 Aralık 2026 (14)); büyük adımlarla 8 → 4 yükün etkisi yarıdan çok düşüyor, kullanıcıya soruldu.
- Godot tam paket 3102 geçti, bilinen 4 eski başarısızlık. v0.52 arşive.

## update-v0.57 – Round 31 (Resolve helps a stuck player sooner) (2026-12-14)
- MC'nin F40 Tempest Roc'u 6 deneme sürüyordu (her Node'u alan oyuncu): Resolve'un büyük adımı 2. yükten, yük başına +%50 (`resolve_late_from` 2, `resolve_late_per_stack` 0.5); HUD Resolve ipucu `Formulas.resolve_bonus`'u gösterir.
- Boss canı / hasarı değişmedi (Godot ve sim'de aynı formül; Boss hasarını düşürmek ilk Boss'u 6.5 dk'ya çekiyordu).
- Sim (3 tohum, iki politika): Boss denemeleri ≤ 4, Act 1 2.51–2.56 sa. Godot tam paket 3102 geçti, bilinen 4 eski başarısızlık. v0.51 arşive.

## update-v0.56 – Round 30 (no baked-in effects in MajiMon clips, summary check) (2026-12-14)
- 18 Majimon formunun saldırı / yetenek klibi de `scrub_effects` ile temizlendi (FajiMon'un ağız ateşi; hamle sağa, `facing`); evo_void yeteneği ve evo_light saldırısı için `art_anims.json` classes `scrub_evo_*` aralığı.
- Özet kilitlenmesi (MC Round 30): çalışan oyun v0.55'in `summary.gd`'sini eski `RunState` ile yeniden yükledi; yeni açılışta yok. Özet'in sonuna dek kurulduğunu sınayan test eklendi.
- Başsız yükleme kontrolü artık telemetri yazmaz (`res://tests/` argümanı). Doğrulama: yükleme 54/0, anims / vfx / field / playtest_ui 57 geçti. v0.50 arşive.

## update-v0.55 – Round 29 (boss fails end by death, stronger late Resolve) (2026-12-14)
- Boss savaşında Stamina azalır ama 1'in altına inmez (`RunManager._stamina_tick`, sim aynı); 3. yükten sonra her Resolve yükü +%30 (`Formulas.resolve_bonus`, `resolve_late_*`); `nodecoin_base` 1.45 → 1.2 (Act 1 ≥ 2.5 sa).
- Kahraman ve LunaMon Boss'un önüne çizilir (`world_view.gd::_draw_hero`); Özet süresi Revive durağını saymaz (`RunState.prep_time`).
- Sim (3 tohum, iki politika): her Boss 1–4 deneme, Act 1 2.55–3.04 sa; ilk Boss ~8.6 dk (hedef 12–35, kullanıcıya soruldu).
- Godot tam paket 3100+ geçti; bilinen 4 eski başarısızlık (perf, 3 senaryo sapması). v0.49 arşive.
