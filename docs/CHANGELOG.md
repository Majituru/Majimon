# Majimon — Değişiklik Günlüğü

En yeni sürüm en üsttedir. Sürüm başına **bir girdi, en çok 5 satır**: ne değişti, neden, doğrulama. Yalnızca son 5 sürüm burada kalır; eskiler ve (1)–(42) ayrıntılı girdileri `docs/archive/CHANGELOG_old.md`'dedir.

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

## update-v0.06 – Smooth difficulty & frontier starts (2026-12-13)
- Zorluk bölge basamağıyla değil kat başına artar (`Formulas.region_pos`); Boss kesimi canın %25'ini verir; Boss Streak kaldırıldı; Boss canı ×20.
- Kendini ayarlayan kese (`Profile.floor_coin`, önceki run'ın o katlardaki MonCoin'inin %70'i) + bölge başı rampası; kat iadesi katta harcanan Stamina'nın %60'ı.
- Revive durağında Auto-distribute; Max bir satıra MonCoin'in en çok yarısını harcar. Node ağacı görünümü, uzun bitiş yazısı, test etiketi düzeltmeleri.
- Doğrulama: crosscheck 48/48, Godot 3035/0, `playtest.py 4`; 7 ölçütün 4'ü tam geçti, Boss tehdit oranı ~1,2× (hedef 3–4×) açık nokta.

## Update v0.05 – Balance: dense floors, Boss Streak, Late Fatigue HUD (2026-12-12)
- Test tıklayıcısı (F10, `[` / `]`); test raporu düzeltmeleri: arayüz hataları, Stamina + Armor sınırları, yetenek alanları, bölge atlama.
- Run hedefi 8–15 dk: başlangıç kesesi, kat başına Stamina iadesi; bir run birkaç Boss geçebilir (Boss Streak), Run / Geç Yorgunluk.
- Bölge 3+ yoğun katlar, Geç Yorgunluk rozeti, Endless eski hızında, alımsız süre ipucu.
