# Majimon — Değişiklik Günlüğü

En yeni sürüm en üsttedir. Sürüm başına **bir girdi, en çok 5 satır**: ne değişti, neden, doğrulama. Yalnızca son 5 sürüm burada kalır; eskiler ve (1)–(42) ayrıntılı girdileri `docs/archive/CHANGELOG_old.md`'dedir.

## update-v0.10 – Round 2b: no boss ability during a charge (2026-12-13)
- MC Round 2b + AG Review 7: yüklü saldırı sürerken Boss hasar yeteneği başlatmaz (`BossAI.hold`); yüklü saldırı süren yetenek / uçan mermi inmeden başlamaz (`BossAI.pending`).
- Kaçırılan yüklü vuruş aynı adımın diğer vuruşlarıyla birlikte en az 1 can bırakır; `boss_charge_hp_pct` 0,35 kaldı.
- Test tıklayıcısı zayıf nokta tıklamasını kılavuz / Card Pick / duraklatma altında harcamaz, açılıp kapanınca sıfırlar.
- Doğrulama: test / sim yok (MC kuralı); betikler derlendi. v0.06 girdisi arşive taşındı.

## update-v0.09 – boss heavy strike, debug weak point, Max fix, UI (2026-12-13)
- MC Round 2: Boss'un tek darbesi en çok Max HP'nin %45'i (Milestone %70), kesilmeyen yüklü saldırı tek başına öldürmez (`RunManager.boss_hit_cap`); profilin ilk run'ında canavar vuruşu ×0,5 (`first_run_soft`).
- Test tıklayıcısı (debug) yüklü saldırıda zayıf noktaya 0,3–0,8 sn sonra tıklar; etiketi alt ortada, popup'larda gizli. Resolve rozeti coin satırında; Node ağacı imlece bağlı tut-sürükle.
- Max alınabilen 1 seviye varken boş kalmaz; x1 / x10 / Max seçimi run'lar arasında kalır. Node fiyatları ve diğer denge değişmedi.
- Doğrulama: MC'nin kuralı gereği test / sim çalışmadı; yalnızca betikler derlendi (0 test). v0.05 girdisi arşive taşındı.

## update-v0.08 – no full reads of CODE_MAP / TECHNICAL (2026-12-13)
- CLAUDE.md "Düzenleme kuralları": `docs/CODE_MAP.md` ve `docs/TECHNICAL.md` asla baştan sona okunmaz, bölüm `grep` ile bulunur.
- v0.04 girdisi buradan çıktı (ayrıntısı `docs/archive/CHANGELOG_old.md` (27)–(30)).

## update-v0.06.1 – small-diff workflow (2026-12-13)
- Küçük düzenleme küçük diff versin diye: `CODE_MAP.md`'den satır numaraları kaldırıldı (`build_map.py` yalnızca dosya / sembol / başlık yazar).
- Üretilmiş dosyalar git'ten çıktı (`.gitignore`): `godot_data/`, `game/tests/test_vectors.json`, `tools/sim_results.json`, `tools/gdd_blocks.json`.
- `TECHNICAL.md` kısaldı (ayrıntılar `docs/archive/TECHNICAL_details.md`), CHANGELOG sürüm başına 5 satıra indi (eskiler arşivde).
- CLAUDE.md'ye "Düzenleme kuralları" eklendi. Doğrulama: `build_map.py --check` geçti; tek satırlık deneme commit'i 1 dosyaya dokundu. Oyun ve denge değişmedi.

## update-v0.07 – Git workflow on main + playtest notes (2026-12-13)
- Feature branch yok: her biten değişiklik `main`'e "update-vX.YY – <kısa>" olarak commit edilip push edilir (CLAUDE.md "Git").
- Dış testçinin not dosyaları `game/playtest/INBOX.md`, `OUTBOX.md` depoya alındı.
