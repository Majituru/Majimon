# Majimon — Değişiklik Günlüğü

En yeni sürüm en üsttedir. Sürüm başına **bir girdi, en çok 5 satır**: ne değişti, neden, doğrulama. Yalnızca son 5 sürüm burada kalır; eskiler ve (1)–(42) ayrıntılı girdileri `docs/archive/CHANGELOG_old.md`'dedir.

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

## update-v0.53 – tests (boss projectile, charge growth) (2026-12-14)
- İki eski test düzeldi, oyun kodu değişmedi: Boss mermisi testi tek uzun adımda mermiyi kahramana uçuruyordu (artık 60 Hz adım); yüklü saldırı büyümesi testi "yüklü saldırı öldürmez" sınırına takılıyordu (ikinci saldırıdan önce can dolar).
- Tam pakette kalan bilinen başarısızlıklar: perf (F420'de 210 düşman ~6 ms, hedef 4 ms) ve senaryo sapması (Godot katı sim'den ~%20 kısa; `horde_member_hp` 0,3'ten). v0.48 arşive.

## update-v0.52 – Round 27 (no baked-in effects in monster attack clips) (2026-12-14)
- 31 canavarın saldırı ve 10 Boss'un yetenek klibindeki gömülü efekt (ateş, su, ışın, kesik) yerelde temizlendi: siluetin dışına taşan ya da duran pozda olmayan renkteki kareler bir önceki temiz pozun kahramana hamlesiyle değişir (`art_import.py::scrub_effects`; 11 klipte `art_anims.json` `scrub_<klip>` aralığı).
- PixelLab'in "Clean" yeniden üretimleri de efekt çizdi; indirildi ama oyuna girmez (silinmedi). Vuruşu Godot çizer (v0.51).
- Doğrulama: 41 sayfa gözle denetlendi; Godot import, yükleme 54/0, anims / vfx / field 50 geçti. v0.47 arşive.
