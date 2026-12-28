# -*- coding: utf-8 -*-
"""
build_excel.py — content.py + sim_results.json → "GDD & Balance/Majimon_Balance_v2.0.xlsx"

Kurallar
- Tüm tasarım sayıları Parametreler sayfasındaki adlandırılmış hücrelerden (p_<anahtar>) okunur.
  Formüller canlıdır: bir parametre değişince Kat_Tablosu, Upgrade, Node fiyatları vb. yeniden hesaplanır.
- Excel bir "ne olur?" aracıdır. Oyunun gerçek verisi yine content.py → export_json.py'dir.
  Excel'de beğenilen bir değer content.py'ye yazılmalı ve scriptler yeniden çalıştırılmalıdır.
- Simülasyon sonuçları (Simulasyon sayfası) veri olarak yazılır; özetleri formüldür.
Renkler: mavi yazı = girdi, siyah = formül, yeşil = başka sayfadan bağlantı, sarı dolgu = oynanabilir ana girdi.
"""
import json
import os
import re
import sys

from openpyxl import Workbook
from openpyxl.comments import Comment
from openpyxl.styles import Alignment, Border, Font, PatternFill, Side
from openpyxl.utils import get_column_letter
from openpyxl.workbook.defined_name import DefinedName

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import content as C  # noqa: E402

P = C.PARAMS
SIM = json.load(open(os.path.join(HERE, "sim_results.json")))
OUT = os.path.join(os.path.dirname(HERE), "GDD & Balance", "Majimon_Balance_v2.0.xlsx")

# ---------------------------------------------------------------------------
# Stil
# ---------------------------------------------------------------------------
FONT = "Arial"
F_IN = Font(name=FONT, size=10, color="0000FF")
F_CALC = Font(name=FONT, size=10, color="000000")
F_LINK = Font(name=FONT, size=10, color="008000")
F_TXT = Font(name=FONT, size=10, color="000000")
F_NOTE = Font(name=FONT, size=9, italic=True, color="595959")
F_HDR = Font(name=FONT, size=10, bold=True, color="FFFFFF")
F_TITLE = Font(name=FONT, size=14, bold=True, color="1F4E79")
F_SUB = Font(name=FONT, size=11, bold=True, color="1F4E79")
FILL_HDR = PatternFill("solid", fgColor="1F4E79")
FILL_KEY = PatternFill("solid", fgColor="FFFF00")
FILL_GREY = PatternFill("solid", fgColor="F2F2F2")
THIN = Side(style="thin", color="BFBFBF")
BORDER = Border(top=THIN, bottom=THIN, left=THIN, right=THIN)
WRAP = Alignment(wrap_text=True, vertical="top")
CENTER = Alignment(horizontal="center", vertical="center", wrap_text=True)

FMT_BIG = '[<1000]0.00;[<1000000]#,##0;0.00E+00'
FMT_INT = '[<1000000]#,##0;0.00E+00'
FMT_RATIO = '0.000'
FMT_PCT = '0.0%'
FMT_H = '0.00'

wb = Workbook()
wb.remove(wb.active)


def sheet(name, widths):
    ws = wb.create_sheet(name)
    for i, w in enumerate(widths, start=1):
        ws.column_dimensions[get_column_letter(i)].width = w
    ws.sheet_view.zoomScale = 100
    return ws


def title(ws, text, note=None):
    ws["A1"] = text
    ws["A1"].font = F_TITLE
    if note:
        ws["A2"] = note
        ws["A2"].font = F_NOTE


def sub(ws, row, text, col=1):
    c = ws.cell(row=row, column=col, value=text)
    c.font = F_SUB
    return c


def hdr(ws, row, labels, col=1):
    for i, t in enumerate(labels):
        c = ws.cell(row=row, column=col + i, value=t)
        c.font = F_HDR
        c.fill = FILL_HDR
        c.alignment = CENTER
        c.border = BORDER
    ws.row_dimensions[row].height = 30


def put(ws, row, col, value, kind="txt", fmt=None, key=False, wrap=False):
    c = ws.cell(row=row, column=col, value=value)
    c.font = {"in": F_IN, "calc": F_CALC, "link": F_LINK, "txt": F_TXT, "note": F_NOTE}[kind]
    c.border = BORDER
    if fmt:
        c.number_format = fmt
    if key:
        c.fill = FILL_KEY
    if wrap:
        c.alignment = WRAP
    return c


def name(nm, ws, ref):
    wb.defined_names[nm] = DefinedName(nm, attr_text="%s!%s" % (q(ws.title), ref))


def q(title_):
    return "'%s'" % title_ if re.search(r"[^A-Za-z0-9_]", title_) else title_


def absref(col, row):
    return "$%s$%d" % (get_column_letter(col), row)


def roundp(x):
    """content.round_price'ın Excel karşılığı: <100 tam sayı (en az 1), >=100 ilk 2 anlamlı basamak."""
    return "IF({x}<100,MAX(1,ROUND({x},0)),ROUND({x},1-INT(LOG10({x}))))".format(x=x)


def roundc(x):
    """sim.round_coin'in Excel karşılığı: p_coin_round_below altında en yakın tam sayı (en az 1), üstünde değişmez."""
    return "IF({x}<p_coin_round_below,MAX(1,FLOOR({x}+0.5,1)),{x})".format(x=x)


def fx_str(v):
    if v is None:
        return ""
    if isinstance(v, float) and v.is_integer() and abs(v) < 1e15:
        return str(int(v))
    return str(v)


# ---------------------------------------------------------------------------
# PARAMS kaynak yorumlarini oku (grup + aciklama)
# ---------------------------------------------------------------------------
def param_meta():
    src = open(os.path.join(HERE, "content.py"), encoding="utf-8").read()
    body = src[src.index("PARAMS = {"):]
    body = body[:body.index("\n}\n")]
    group, meta, last = "", {}, None
    for line in body.splitlines()[1:]:
        s = line.strip()
        m = re.match(r"#\s*---\s*(.+?)\s*-*\s*$", s)
        if m:
            group = m.group(1).strip(" -")
            last = None
            continue
        m = re.match(r'"(\w+)":\s*(.+?),?\s*(#\s*(.*))?$', s)
        if m:
            last = m.group(1)
            meta[last] = [group, (m.group(4) or "").strip()]
            continue
        if s.startswith("#") and last:
            meta[last][1] = (meta[last][1] + " " + s.lstrip("# ").strip()).strip()
    return meta


# ===========================================================================
# 1) Okuma
# ===========================================================================
SHEETS_DOC = [
    ("Parametreler", "Tüm tasarım sabitleri (content.py PARAMS). Her hücrenin Excel adı p_<anahtar>; formüller bu adları kullanır."),
    ("Dusmanlar", "Düşman rolleri, kat deseni ve bir kattaki toplam coin birimi (p_floor_coin_units)."),
    ("Kat_Tablosu", "F1–F200 ve Endless örnek katları: düşman HP/hasar, Boss HP, taban ve oyuncu (Rebirth çarpanlı) düşümleri, Stipend, Fusion ücreti."),
    ("Upgrade", "Realm Upgrade satırları, seviye fiyatları ve M(L)/V(L)/P(L) güç eğrileri."),
    ("Birimler", "Round 47: sınıf başına tek MajiMon; MajiMon Power seviyesinin birim eşdeğeri."),
    ("Stamina", "Stamina (run saati): bölgenin ilk ve son katındaki saniyelik tüketim, element avantajı ve Rebirth başına taban Max Stamina."),
    ("Siniflar", "9 sınıfın temel/evolved statları, temel DPS ve 8 pasif."),
    ("Fusion", "28 Fusion tarifi; malzeme Evolved adları formülle bulunur."),
    ("Nodelar", "92 Node: dal, konum, efekt, açıklama ve toplam fiyat."),
    ("Node_Seviyeleri", "Her Node seviyesinin fiyatı: hedef kat → dayanak enterpolasyonu → yuvarlama → seviye içi ≥×1.10 ve en az +1 kuralı."),
    ("Rebirth", "Rebirth kapıları ve çarpanları, 16 RC Node + Crown + Eternal Power."),
    ("Kartlar", "Nadirlik ağırlıkları (Card Luck/Mythic Awakening girdili) ve 42 kart."),
    ("Bolgeler", "20 bölge, canavarlar, Boss yetenek setleri ve yetenek şablonları."),
    ("Simulasyon", "sim_report.py çıktısı (6 tohum): özet, Boss başına run, döngüler, Endless, Momentum Climb tırmanışı."),
    ("Akis_Kontrol", "Kabul ölçütleri: hedef aralıkları ve ✔/✘ durumu; veri bütünlüğü kontrolleri."),
    ("Oyun_Metinleri", "OYUN TAMAMEN İNGİLİZCEDİR. Oyuncuya görünen her metin: Godot anahtarı + İngilizce metin (godot_data/i18n/strings.csv ile birebir aynı)."),
]

ws = sheet("Okuma", [24, 130])
title(ws, "Majimon — Sayısal Denge Modeli v2.0 (Final)",
      "Kaynak: tools/content.py (tek veri kaynağı) · Üretici: tools/build_excel.py · Tarih: 7 Aralık 2026")
r = 4
sub(ws, r, "Bu dosya nasıl kullanılır")
notes = [
    "1. Oyunun gerçek sayıları content.py'dedir. Bu dosya o sayıları gösterir ve 'ne olur?' denemesi için canlı formüller içerir.",
    "2. Mavi yazılı hücreler girdidir; değiştirilebilir. Siyah yazılı hücreler formüldür; elle yazılmaz. Yeşil yazı başka sayfadan bağlantıdır.",
    "3. Sarı dolgulu hücreler oynanabilir ana girdilerdir (ör. Kat_Tablosu'nda Rebirth seviyesi, Kartlar'da Card Luck seviyesi).",
    "4. Bir değeri kalıcı yapmak için content.py'de değiştirin ve şu komutları sırayla çalıştırın: sim_report.py → build_gdd.py → build_excel.py → export_json.py.",
    "5. Simulasyon sayfası, varsayılan parametrelerle koşturulmuş simülasyonun sonucudur. Excel'de parametre değiştirmek simülasyonu yeniden koşturmaz.",
    "6. Akis_Kontrol sayfasındaki 'Node fiyatı content.py ile aynı' kontrolü yalnızca varsayılan parametrelerde 0 farklı satır gösterir.",
    "7. Sayılar 64-bit float'tır (Excel 15 anlamlı basamak). 1 milyondan büyük değerler bilimsel gösterimle (1.23E+45) yazılır.",
    "8. OYUN TAMAMEN İNGİLİZCEDİR. '(EN)' sütunları ve Oyun_Metinleri sayfası oyunda görünen metinlerdir. '(TR)' sütunları yalnızca tasarım notudur ve oyuna girmez.",
]
for t in notes:
    r += 1
    ws.cell(row=r, column=1, value=t).font = F_TXT
    ws.merge_cells(start_row=r, start_column=1, end_row=r, end_column=2)
r += 2
sub(ws, r, "Sayfalar")
r += 1
hdr(ws, r, ["Sayfa", "İçerik"])
for nm, d in SHEETS_DOC:
    r += 1
    put(ws, r, 1, nm)
    put(ws, r, 2, d, wrap=True)
r += 2
sub(ws, r, "Renk anahtarı")
for t, f, fill in [("Girdi (değiştirilebilir)", F_IN, None), ("Formül", F_CALC, None), ("Başka sayfadan bağlantı", F_LINK, None),
                   ("Oynanabilir ana girdi", F_IN, FILL_KEY)]:
    r += 1
    c = ws.cell(row=r, column=1, value=t)
    c.font = f
    c.border = BORDER
    if fill:
        c.fill = fill

# ===========================================================================
# 2) Parametreler
# ===========================================================================
ws = sheet("Parametreler", [22, 32, 14, 30, 100])
PS = ws
title(ws, "Parametreler (content.py → PARAMS)", "Mavi değerler girdidir. 'Excel adı' sütunu formüllerde kullanılan adlandırılmış hücredir.")
hdr(ws, 4, ["Grup", "Anahtar (JSON)", "Değer", "Excel adı", "Açıklama (content.py yorumu)"])
meta = param_meta()
r = 4
PNAME = {}
for k, v in P.items():
    if isinstance(v, (list, dict)):
        continue
    r += 1
    g, d = meta.get(k, ["", ""])
    put(ws, r, 1, g)
    put(ws, r, 2, k)
    put(ws, r, 3, v, "in", fmt="General")
    put(ws, r, 4, "p_" + k)
    put(ws, r, 5, d, "note", wrap=False)
    name("p_" + k, ws, absref(3, r))
    PNAME[k] = "p_" + k
# türetilmiş / content.py içinde sabit olanlar
r += 2
sub(ws, r, "Türetilmiş ve kod içi sabitler")
r += 1
hdr(ws, r, ["Grup", "Anahtar", "Değer", "Excel adı", "Açıklama"])
r += 1
put(ws, r, 1, "Kat yapisi")
put(ws, r, 2, "floor_coin_units")
ROW_FCU = r  # formul Dusmanlar sayfasi yazilinca baglanir
put(ws, r, 4, "p_floor_coin_units")
put(ws, r, 5, "Bir katın p_floor_slots yuvasının toplam coin birimi (Ön Sıra kesimi = 1), Crowd Density 0.", "note")
name("p_floor_coin_units", ws, absref(3, r))

r += 2
sub(ws, r, "Node fiyat dayanakları (node_cost_anchors): hedef kat → log10(fiyat)")
r += 1
hdr(ws, r, ["#", "Hedef kat (tf)", "log10 fiyat", "Fiyat (10^c, ölçeksiz)", "Not"])
a0 = r + 1
for i, (tf, c) in enumerate(P["node_cost_anchors"], start=1):
    r += 1
    put(ws, r, 1, i)
    put(ws, r, 2, tf, "in")
    put(ws, r, 3, c, "in")
    put(ws, r, 4, "=10^C%d" % r, "calc", FMT_INT)
    put(ws, r, 5, "tf 100'den sonra kat başına +p_node_cost_slope_after; tümüne +p_node_cost_scale eklenir." if i == 1 else "", "note")
a1 = r
name("anc_tf", ws, "$B$%d:$B$%d" % (a0, a1))
name("anc_c", ws, "$C$%d:$C$%d" % (a0, a1))
ws.freeze_panes = "A5"

# ===========================================================================
# 3) Dusmanlar
# ===========================================================================
ws = sheet("Dusmanlar", [16, 10, 10, 12, 12, 12, 10, 10, 10, 14, 14])
title(ws, "Düşman Rolleri ve Kat Deseni", "Rol çarpanları Ön Sıra (front) değerine göredir. Boss değerleri Kat_Tablosu'nda.")
hdr(ws, 4, ["Rol (id)", "hp ×", "dmg ×", "Saldırı aralığı (sn)", "Hız (px/sn)", "Durma (px)", "Direnç", "Coin ×", "Menzilli",
            "Açılış katı", "Ad (TR)"])
roles = ["front", "tank", "back", "swarm", "boss"]
r = 4
for k in roles:
    r += 1
    d = C.ENEMY_ROLES[k]
    put(ws, r, 1, k)
    for j, f in enumerate(["hp", "dmg", "interval", "speed", "stop", "resist", "coin"], start=2):
        put(ws, r, j, d[f] if d[f] is not None else "Boss", "in")
    put(ws, r, 9, "evet" if d["ranged"] else "hayır", "in")
    put(ws, r, 10, C.ROLE_UNLOCK_FLOOR.get(k, "her 10. kat"), "in")
    put(ws, r, 11, d["name_tr"])
name("role_id", ws, "$A$5:$A$9")
name("role_coin", ws, "$H$5:$H$9")
name("role_unlock", ws, "$J$5:$J$9")

r += 2
sub(ws, r, "Kat deseni: yuva i → rol = WAVE_PATTERN[3i mod 10] (her 10 yuvada desenin hepsi bir kez gelir)")
r += 1
hdr(ws, r, ["Desen indeksi", "Rol"])
p0 = r + 1
for i, role in enumerate(C.WAVE_PATTERN):
    r += 1
    put(ws, r, 1, i)
    put(ws, r, 2, role, "in")
name("wave_pattern", ws, "$B$%d:$B$%d" % (p0, r))

r += 2
sub(ws, r, "Kat coin birimi (F ≥ 6, tüm roller açık): ilk p_floor_slots yuva temel, sonrakiler Crowd Density ile açılır (seviye başına p_density_slots)")
r += 1
max_slots = int(P["floor_slots"] + P["density_slots"])
hdr(ws, r, ["Yuva i", "Rol", "Coin birimi", "Temel yuva mı"])
s0 = r + 1
for i in range(max_slots):
    r += 1
    put(ws, r, 1, i)
    put(ws, r, 2, "=INDEX(wave_pattern,MOD(3*A%d,10)+1)" % r, "calc")
    put(ws, r, 3, '=INDEX(role_coin,MATCH(B%d,role_id,0))*IF(B%d="swarm",p_swarm_group_size,1)' % (r, r), "calc", FMT_RATIO)
    put(ws, r, 4, "=IF(A%d<p_floor_slots,1,0)" % r, "calc")
s1 = r
r += 1
put(ws, r, 1, "Kat coin birimi (CD 0)")
put(ws, r, 2, "=SUMPRODUCT(C%d:C%d,D%d:D%d)" % (s0, s1, s0, s1), "calc", FMT_RATIO)
FCU_REF = "Dusmanlar!$B$%d" % r
put(ws, r, 3, "← Parametreler!p_floor_coin_units", "note")
PS.cell(row=ROW_FCU, column=3, value="=" + FCU_REF).font = F_LINK
PS.cell(row=ROW_FCU, column=3).border = BORDER
PS.cell(row=ROW_FCU, column=3).number_format = FMT_RATIO
ws.freeze_panes = "A5"

# ===========================================================================
# 4) Bolgeler (Kat_Tablosu bolge adlarini buradan okur)
# ===========================================================================
ws = sheet("Bolgeler", [6, 6, 26, 18, 10, 12, 12, 20, 20, 20, 20, 26, 44])
title(ws, "Bölgeler ve Boss Yetenekleri", "Bölge i = F(10i−9)…F(10i). Endless (F201+) bölgeleri 1'den itibaren döngüsel tekrar eder.")
hdr(ws, 4, ["#", "Act", "Bölge", "Tema (EN)", "Element", "Avantajlı aile (+%20)", "Katlar", "Ön Sıra", "Tank", "Arka Sıra", "Sürü",
            "Boss", "Boss yetenek seti"])
r = 4
for g in C.REGIONS:
    r += 1
    mons = dict(g["monsters"])
    put(ws, r, 1, g["idx"], "in")
    put(ws, r, 2, g["act"], "in")
    put(ws, r, 3, g["name"], "in")
    put(ws, r, 4, g["theme_en"], "in")
    put(ws, r, 5, g["element"], "in")
    put(ws, r, 6, g["advantage"], "in")
    put(ws, r, 7, '="F"&((A%d-1)*p_boss_every+1)&"–F"&(A%d*p_boss_every)' % (r, r), "calc")
    for j, role in enumerate(["front", "tank", "back", "swarm", "boss"], start=8):
        put(ws, r, j, mons.get(role, ""), "in")
    put(ws, r, 13, ", ".join(g["boss_kit"]), "in", wrap=True)
reg0, reg1 = 5, r
name("region_name", ws, "$C$%d:$C$%d" % (reg0, reg1))
r += 2
sub(ws, r, "Boss yetenek şablonları (sayılar Boss'un normal vuruş hasarına göre)")
r += 1
hdr(ws, r, ["", "", "Yetenek (id)", "Bekleme (sn)", "Hasar ×", "Vuruş", "Süre (sn)", "Ek", "Oyundaki ad (EN)", "", "", "Description (EN)"])
for k, a in C.BOSS_ABILITIES.items():
    r += 1
    put(ws, r, 3, k, "in")
    put(ws, r, 4, a.get("cd"), "in")
    put(ws, r, 5, a.get("dmg_mult"), "in")
    put(ws, r, 6, a.get("hits"), "in")
    put(ws, r, 7, a.get("duration"), "in")
    extra = ", ".join("%s=%s" % (kk, vv) for kk, vv in a.items()
                      if kk not in ("cd", "dmg_mult", "hits", "duration", "desc_tr", "name_en", "desc_en"))
    put(ws, r, 8, extra, "in")
    put(ws, r, 9, a["name_en"], "txt")
    ws.merge_cells(start_row=r, start_column=9, end_row=r, end_column=11)
    put(ws, r, 12, a["desc_en"], "txt", wrap=True)
    ws.merge_cells(start_row=r, start_column=12, end_row=r, end_column=13)
ws.freeze_panes = "A5"

# ===========================================================================
# 5) Kat_Tablosu
# ===========================================================================
ws = sheet("Kat_Tablosu", [7, 7, 22, 11, 9, 13, 13, 13, 13, 13, 13, 13, 13, 13, 14, 14, 14, 13])
title(ws, "Kat Tablosu (F1–F200 + Endless örnekleri)",
      "Taban = çarpansız; Oyuncu = Rebirth çarpanlı (Coin Gain/Node Harvester/kart hariç). Coin'ler gerçek kattan, Endless düşman statları düşman katından hesaplanır.")
put(ws, 3, 1, "Rebirth (R)")
put(ws, 3, 3, 0, "in", key=True)
name("in_R", ws, "$C$3")
put(ws, 3, 4, "0–10. Oyuncu düşümü ×10^R MonCoin, ×3^R NodeCoin.", "note")
put(ws, 4, 1, "Eternal Ascension (L)")
put(ws, 4, 3, 0, "in", key=True)
name("in_ASC", ws, "$C$4")
put(ws, 4, 4, "Endless düşman katı = max(201, F − 4L). F ≤ 200 etkilenmez.", "note")
put(ws, 5, 1, "Node Overflow (0/1)")
put(ws, 5, 3, 0, "in", key=True)
name("in_OVF", ws, "$C$5")
put(ws, 5, 4, "1 ise NodeCoin büyüme tabanı p_nodecoin_growth_overflow.", "note")
for rr in (3, 4, 5):
    ws.merge_cells(start_row=rr, start_column=1, end_row=rr, end_column=2)
HR = 7
hdr(ws, HR, ["Kat (F)", "Bölge #", "Bölge", "Boss türü", "Düşman katı", "Ön Sıra HP", "Ön Sıra hasar", "Boss HP", "Boss hasar",
             "MonCoin taban (Ön Sıra)", "NodeCoin taban (Ön Sıra)", "Kat MonCoin (tüm yuvalar, CD0)", "Boss MonCoin taban",
             "Boss NodeCoin taban", "Oyuncu MonCoin / Ön Sıra (×R)", "Oyuncu NodeCoin / Ön Sıra (×R)",
             "En yüksek başlangıç katı (Rekor Boss bu kat)", "Fusion ücreti"])
floors = list(range(1, 201)) + [201, 210, 250, 300, 350, 400, 450, 500, 600, 700, 800, 900, 990, 999]
r = HR
KAT_ROW = {}
for F in floors:
    r += 1
    KAT_ROW[F] = r
    A = "$A%d" % r
    put(ws, r, 1, F, "in")
    put(ws, r, 2, "=MOD(INT((%s-1)/p_boss_every),20)+1" % A, "calc")
    put(ws, r, 3, "=INDEX(region_name,B%d)" % r, "link")
    put(ws, r, 4, '=IF(OR(MOD(%s,p_milestone_every)=0,%s=p_endless_last_floor),"Milestone",IF(MOD(%s,p_boss_every)=0,"Boss",""))'
        % (A, A, A), "calc")
    put(ws, r, 5, "=IF(%s>p_act2_last_floor,MAX(p_act2_last_floor+1,%s-p_endless_asc_floors*in_ASC),%s)" % (A, A, A), "calc")
    put(ws, r, 6, "=p_hp_base*p_hp_growth^(E%d-1)" % r, "calc", FMT_BIG)
    put(ws, r, 7, "=IF(%s>p_act2_last_floor,p_dmg_base*p_dmg_growth^(p_act2_last_floor-1)*p_endless_dmg_growth^(E%d-p_act2_last_floor),"
                  "p_dmg_base*p_dmg_growth^(%s-1))" % (A, r, A), "calc", FMT_BIG)
    put(ws, r, 8, '=IF(D%d="","",F%d*p_boss_hp_mult*IF(D%d="Milestone",p_milestone_boss_hp_mult,1))' % (r, r, r), "calc", FMT_BIG)
    put(ws, r, 9, '=IF(D%d="","",G%d*p_boss_dmg_mult)' % (r, r), "calc", FMT_BIG)
    put(ws, r, 10, "=p_moncoin_base*p_moncoin_growth^(%s-1)" % A, "calc", FMT_BIG)
    put(ws, r, 11, "=p_nodecoin_base*IF(in_OVF=1,p_nodecoin_growth_overflow,p_nodecoin_growth)^(%s-1)" % A, "calc", FMT_BIG)
    put(ws, r, 12, "=J%d*p_floor_coin_units" % r, "calc", FMT_BIG)
    put(ws, r, 13, '=IF(D%d="","",J%d*p_boss_coin_mult*IF(D%d="Milestone",p_milestone_boss_coin_mult,1))' % (r, r, r), "calc", FMT_BIG)
    put(ws, r, 14, '=IF(D%d="","",K%d*p_boss_coin_mult*IF(D%d="Milestone",p_milestone_boss_coin_mult,1))' % (r, r, r), "calc", FMT_BIG)
    put(ws, r, 15, "=J%d*p_rebirth_moncoin_mult^in_R" % r, "calc", FMT_BIG)
    put(ws, r, 16, "=K%d*p_rebirth_nodecoin_mult^in_R" % r, "calc", FMT_BIG)
    put(ws, r, 17, '=IF(D%d="","",MAX(1,INT(%s/p_boss_every)*p_boss_every+1))' % (r, A), "calc")
    put(ws, r, 18, "=p_fusion_cost_floors*L%d" % r, "calc", FMT_BIG)
    if F > 200 and F == 201:
        for cc in range(1, 19):
            ws.cell(row=r, column=cc).border = Border(top=Side(style="medium", color="1F4E79"), bottom=THIN, left=THIN, right=THIN)
ws.freeze_panes = ws.cell(row=HR + 1, column=4)
ws.cell(row=r + 2, column=1, value="En yüksek başlangıç katı = kesilmiş en yüksek Boss'un ardındaki bölgenin ilk katı (Node gerekmez; atlanan katlar coin vermez; GDD §2.4). "
        "Fusion ücreti = tarif başına tek alım: o katın p_fusion_cost_floors katlık geliri (Rebirth çarpanı ayrıca uygulanır).").font = F_NOTE

# ===========================================================================
# 6) Upgrade
# ===========================================================================
ws = sheet("Upgrade", [8, 14, 14, 14, 14, 14, 12, 12, 12, 12])
title(ws, "Realm Upgrade (MonCoin)", "fiyat(L) = round_coin(taban × p_upgrade_cost_growth^L) (L = mevcut seviye; p_coin_round_below altında tam sayı). Güç: M(L) = (1+0.10L)·2^(L/10). Sert tavan (Round 47 F): her satır p_upgrade_cap_base + Upgrade Cap Node'larında durur (Lv 20/20); fiyat tavandan etkilenmez.")
hdr(ws, 4, ["", "Satır (id)", "Ad", "Taban fiyat", "Tür"])
r = 4
UPG = {}
for k, u in C.UPGRADE_LINES.items():
    r += 1
    put(ws, r, 2, k)
    put(ws, r, 3, u["name_tr"])
    put(ws, r, 4, u["base_cost"], "in")
    put(ws, r, 5, u["kind"])
    UPG[k] = absref(4, r)
HR = r + 2
hdr(ws, HR, ["L", "Fiyat çarpanı", "Mouse Attack fiyatı", "Hero Vitality fiyatı", "Sınıf Gücü fiyatı", "Pasif fiyatı",
             "M(L) hasar", "V(L) HP", "P(L) pasif", "M(L)/M(L−1)"])
r = HR
for L in range(0, 251):
    r += 1
    put(ws, r, 1, L, "in")
    put(ws, r, 2, "=p_upgrade_cost_growth^A%d" % r, "calc", FMT_BIG)
    for j, k in enumerate(["mouse_attack", "hero_vitality", "class_power", "passive"], start=3):
        put(ws, r, j, "=" + roundc("%s*B%d" % (UPG[k], r)), "calc", FMT_BIG)
    put(ws, r, 7, "=(1+p_upg_dmg_linear*A%d)*p_upg_dmg_step^(A%d/10)" % (r, r), "calc", FMT_BIG)
    put(ws, r, 8, "=(1+p_upg_hp_linear*A%d)*p_upg_hp_step^(A%d/10)" % (r, r), "calc", FMT_BIG)
    put(ws, r, 9, "=1+p_upg_passive_linear*A%d" % r, "calc", FMT_RATIO)
    put(ws, r, 10, '=IF(A%d=0,"",G%d/G%d)' % (r, r, r - 1), "calc", FMT_RATIO)
UPG_ROW0 = HR + 1
ws.freeze_panes = ws.cell(row=HR + 1, column=2)

# ===========================================================================
# 7) Birimler
# ===========================================================================
ws = sheet("Birimler", [10, 18])
title(ws, "MajiMon birim eşdeğeri (Round 47)", "Sınıf başına tek MajiMon, alım yok. Gücü eski ordunun birim sayısı yerine MajiMon Power seviyesinden gelen birim eşdeğeriyle ölçeklenir: 1 + p_cp_unit_coef × L^p_cp_unit_exp. Evolve fiyatı = katın p_evolve_cost_floors katlık MonCoin geliri × p_evolve_cost_growth^yıldız × sınıfın price'ı.")
hdr(ws, 4, ["L (Power)", "Birim eşdeğeri"])
r = 4
for L in range(0, 101):
    r += 1
    put(ws, r, 1, L, "in")
    put(ws, r, 2, "=1+p_cp_unit_coef*A%d^p_cp_unit_exp" % r, "calc", FMT_RATIO)
ws.freeze_panes = "A5"

# ===========================================================================
# 7b) Stamina
# ===========================================================================
ws = sheet("Stamina", [10, 14, 16, 16, 18, 12, 20, 22])
title(ws, "Stamina (run saati)", "Max Stamina = round((p_stamina_base + düz eklemeler) × yüzde çarpanı × p_stamina_step_mult^basamak). Basamak: Rekor Boss F100 ve üstüyse (Rekor Boss − p_stamina_step_from_boss)/10 + 1, en çok p_stamina_step_max (Act 1'de 0). "
      "Tüketim kat başına büyür (karar 13 Aralık 2026 (4)): doğrusal kısım p_stamina_drain_base + p_stamina_drain_per_floor × (F − 1) ile üstel kısım p_stamina_drain_r2 × p_stamina_drain_growth^(bölge sayacı − 1)'in büyüğü; bölge sayacı = (F − 1 − 4,5) / 10 (bölge ortasında tam sayı). "
      "Tüketim kat savaşında, Boss savaşında ve kat geçişinde işler; Overrun katlarında ve Revive durağında işlemez. Kat kesimi, Boss kesimi ve Boss Pass Stamina'yı doldurmaz (Round 47 D); Boss savaşında Stamina 1'in altına inmez.")
hdr(ws, 4, ["Bölge", "Katlar", "Tüketim, ilk kat (/sn)", "Tüketim, son kat (/sn)", "Element avantajı, son kat", "Basamak (Rekor Boss)", "Taban Max Stamina", "Node'suz süre, bölge 1 (sn)"])


def _rpos(f):
    """Bolge sayaci (sim.region_pos) Excel formulu: f kat ifadesi."""
    return "((MIN(%s,p_act2_last_floor-(p_boss_every-1)/2)-1-(p_boss_every-1)/2)/p_boss_every)" % f


def _drain(f):
    """sim.stamina_drain Excel formulu."""
    rp = _rpos(f)
    return ("MAX(p_stamina_drain_base+p_stamina_drain_per_floor*(MIN(%s,p_act2_last_floor)-1),"
            "IF(%s>=1,p_stamina_drain_r2*p_stamina_drain_growth^(%s-1),0))" % (f, rp, rp))


r = 4
for g in range(1, 21):
    r += 1
    put(ws, r, 1, g, "in")
    put(ws, r, 2, "F%d–F%d" % ((g - 1) * 10 + 1, g * 10))
    put(ws, r, 3, "=" + _drain("((A%d-1)*p_boss_every+1)" % r), "calc", "0.00")
    put(ws, r, 4, "=" + _drain("(A%d*p_boss_every)" % r), "calc", "0.00")
    put(ws, r, 5, "=p_region_advantage_bonus+p_region_advantage_step*MIN(3,MAX(0,(%s-(p_region_advantage_tier-1)/2)/p_region_advantage_tier))"
        % _rpos("(A%d*p_boss_every)" % r), "calc", "0%")
    if g <= 11:
        put(ws, r, 6, g - 1, "in")
        put(ws, r, 7, "=MAX(1,FLOOR(p_stamina_base*p_stamina_step_mult^F%d+0.5,1))" % r, "calc", FMT_BIG)
        put(ws, r, 8, "=G%d/p_stamina_drain_base" % r, "calc", FMT_BIG)
put(ws, r + 2, 1, "Endless katları F195.5'in (bölge 20'nin ortası) tüketimini ve F200'ün doğrusal kısmını kullanır. Node tüketim çarpanı en az p_stamina_drain_min_mult olabilir.", "note")
ws.freeze_panes = "A5"

# ===========================================================================
# 8) Siniflar
# ===========================================================================
ws = sheet("Siniflar", [10, 11, 13, 13] + [9] * 30)
title(ws, "Majimon Sınıfları", "dmg = vuruş başı hasar, rate = vuruş/sn, crit = TABAN kritik şansı. evo_* = Evolved form değerleri.")
fields = ["id", "element", "base", "evo", "dmg", "rate", "crit", "targets", "sec", "dot", "mark", "shred", "execute", "cc",
          "skill_mult", "skill_targets", "skill_cd", "evo_targets", "evo_sec", "evo_dot", "evo_mark", "evo_shred", "evo_execute",
          "evo_cc", "evo_crit_bonus", "evo_critdmg_bonus", "evo_skill_mult", "evo_skill_targets", "passive"]
hdr(ws, 4, fields + ["Temel DPS (tek hedef, kritik beklentili)", "Hit type (EN)"])
r = 4
for c in C.CLASSES:
    r += 1
    for j, f in enumerate(fields, start=1):
        put(ws, r, j, c[f], "in")
    put(ws, r, len(fields) + 1, "=E%d*F%d*(1+MIN(1,G%d)*(p_crit_damage_base-1))" % (r, r, r), "calc", "0.00")
    put(ws, r, len(fields) + 2, c["hit_type_en"])
cls0, cls1 = 5, r
name("cls_id", ws, "$A$%d:$A$%d" % (cls0, cls1))
name("cls_element", ws, "$B$%d:$B$%d" % (cls0, cls1))
name("cls_evo", ws, "$D$%d:$D$%d" % (cls0, cls1))
ws.column_dimensions[get_column_letter(len(fields) + 1)].width = 18
ws.column_dimensions[get_column_letter(len(fields) + 2)].width = 18
r += 2
sub(ws, r, "Pasifler (Pasif Upgrade seviyesi L ile: değer = taban × P(L))")
put(ws, r, 6, "Pasif seviyesi L:")
put(ws, r, 8, 0, "in", key=True)
LREF = absref(8, r)
r += 1
hdr(ws, r, ["Element", "Stat", "Taban", "L'deki değer", "Oyundaki metin (EN)"])
for el, p in C.PASSIVES.items():
    r += 1
    put(ws, r, 1, el)
    put(ws, r, 2, p["stat"])
    put(ws, r, 3, p["base"], "in")
    put(ws, r, 4, "=C%d*(1+p_upg_passive_linear*%s)" % (r, LREF), "calc", "0.000")
    put(ws, r, 5, p["text_en"])
    ws.merge_cells(start_row=r, start_column=5, end_row=r, end_column=12)
ws.freeze_panes = "B5"

# ===========================================================================
# 9) Fusion
# ===========================================================================
ws = sheet("Fusion", [5, 10, 10, 15, 13, 22, 16, 16])
title(ws, "Elemental Fusion Kataloğu (28)", "Her tarif = NovajiMon + iki farklı elementin Evolved formu. Tarif başına tek alım: p_fusion_cost_floors × run'ın başlangıç katının geliri; parçalar harcanmaz.")
hdr(ws, 4, ["#", "Element A", "Element B", "Fusion", "Tema", "Fusion skill", "Malzeme A (Evolved)", "Malzeme B (Evolved)"])
r = 4
for i, (a, b, nm, th, sk) in enumerate(C.FUSIONS, start=1):
    r += 1
    put(ws, r, 1, i)
    put(ws, r, 2, a, "in")
    put(ws, r, 3, b, "in")
    put(ws, r, 4, nm, "in")
    put(ws, r, 5, th, "in")
    put(ws, r, 6, sk, "in")
    put(ws, r, 7, "=INDEX(cls_evo,MATCH(B%d,cls_element,0))" % r, "link")
    put(ws, r, 8, "=INDEX(cls_evo,MATCH(C%d,cls_element,0))" % r, "link")
ws.freeze_panes = "A5"

# ===========================================================================
# 10) Nodelar + Node_Seviyeleri
# ===========================================================================
wsN = sheet("Nodelar", [18, 24, 9, 6, 18, 7, 7, 6, 7, 6, 6, 7, 7, 8, 40, 16, 14, 14, 60, 60])
wsL = sheet("Node_Seviyeleri", [18, 8, 7, 12, 10, 14, 14, 14, 14, 10])
title(wsN, "Node Ağacı (92 Node)", "effects: aynı Node'un seviyeleri TOPLANIR, farklı Node'lar ÇARPILIR. Izgara: 1 birim = 96 px önerilir.")
title(wsL, "Node Seviye Fiyatları",
      "Fiyat = yuvarla(10^(C(tf) + p_node_cost_scale + p_node_cost_stretch × max(0, tf − 10) / 90)); C = dayanak enterpolasyonu. Hedef katı olmayan seviyeler: yuvarla(L1 fiyatı × r^(L−1)). Merdiven: her seviye ≥ önceki × g, g = MAX(p_node_ladder_min, p_node_ladder_ratio − p_node_ladder_drop × LOG10(L1 fiyatı)). Basamak: zincirin üst basamağının L1'i alt basamağın son iki seviyesi arasına çekilir (geometrik orta); son seviyeyi bir merdiven adımından az aşan da. tf 10–20 arasında +p_node_cost_lift'e yükselen sabit kaldırma eklenir.")
hdr(wsN, 4, ["id", "Ad", "Dal", "Tier", "Üst Node", "Maks. sv", "Para", "r", "tf (L1)", "d", "l", "Izgara x", "Izgara y",
             "Act 2'ye kadar mühürlü", "Efektler (seviye başı)", "Açtıkları", "L1 fiyatı", "Toplam fiyat", "Açıklama (TR)",
             "Description (EN)"])
hdr(wsL, 4, ["Node id", "Seviye", "Para", "Hedef kat (tf)", "C(tf) log10", "Ham fiyat 10^(C+ölçek)", "Yuvarlanmış", "Fiyat",
             "content.py fiyatı", "Aynı mı?"])
rN, rL = 4, 4
NROW = {}
node_rows = []
LROW = {}   # Node id -> Node_Seviyeleri'ndeki ilk satiri (basamak kurali ust basamagin ilk fiyatini okur)
_r = rL
for _n in C.NODES:
    LROW[_n["id"]] = _r + 1
    _r += _n["max_lv"]


def chain_parent(n):
    """Basamak kurali (content.apply_ladders) bu Node'un L1'ini alt basamaga gore itiyorsa alt basamak, yoksa None."""
    p = C.chain_parent(n)
    return p if p is not None and p["max_lv"] >= 2 else None
for n in C.NODES:
    rN += 1
    NROW[n["id"]] = rN
    gx, gy = C.node_grid_pos(n)
    vals = [n["id"], n["name"], n["branch"], n["tier"], n["parent"] or "", n["max_lv"], n["currency"], n["r"],
            n.get("tf") if n.get("tf") is not None else "", n["d"], n["l"], gx, gy, "evet" if n["sealed_until_rebirth"] else "",
            "; ".join("%s %s" % (s, fx_str(v)) for s, v in n["effects"]), ", ".join(n["unlocks"])]
    for j, v in enumerate(vals, start=1):
        put(wsN, rN, j, v, "in" if j > 1 else "txt")
    put(wsN, rN, 19, n["desc_tr"], wrap=False)
    put(wsN, rN, 20, n["desc_en"], wrap=False)
    # seviyeler
    first_row = rL + 1
    for L in range(1, n["max_lv"] + 1):
        rL += 1
        put(wsL, rL, 1, n["id"])
        put(wsL, rL, 2, L)
        put(wsL, rL, 3, "=Nodelar!$G$%d" % rN, "link")
        tf = n["level_tf"][L - 1] if n["currency"] == "nc" else None
        if L == 1 and tf is None and n["currency"] == "nc" and n["id"] != "awakening":
            tf = n["tf"]   # seviye hedef katlari yoksa (Act 2 Node'lari) L1 = Node'un tf'si; sonraki seviyeler r carpaniyla
        D, E, Fh, G, H = ("%s%d" % (c_, rL) for c_ in "DEFGH")
        if n["currency"] == "mc" or n["id"] == "awakening" or n["id"] in C.NODE_COST_FIX:   # dogrudan verilen fiyat
            put(wsL, rL, 4, tf if tf is not None else "", "in")
            put(wsL, rL, 7, C.NODE_COST_FIX.get(n["id"], [1] * n["max_lv"])[L - 1], "in")
            put(wsL, rL, 8, "=G%d" % rL, "calc", FMT_INT)
        else:
            if tf is not None:
                put(wsL, rL, 4, tf, "in")
                put(wsL, rL, 5, "=IF({t}<=INDEX(anc_tf,1),INDEX(anc_c,1),IF({t}>=INDEX(anc_tf,COUNT(anc_tf)),"
                                 "INDEX(anc_c,COUNT(anc_tf))+p_node_cost_slope_after*({t}-INDEX(anc_tf,COUNT(anc_tf))),"
                                 "INDEX(anc_c,MATCH({t},anc_tf,1))+(INDEX(anc_c,MATCH({t},anc_tf,1)+1)-INDEX(anc_c,MATCH({t},anc_tf,1)))"
                                 "*({t}-INDEX(anc_tf,MATCH({t},anc_tf,1)))/(INDEX(anc_tf,MATCH({t},anc_tf,1)+1)-INDEX(anc_tf,MATCH({t},anc_tf,1)))))"
                    .format(t=D), "calc", "0.0000")
                put(wsL, rL, 6, "=10^(%s+p_node_cost_scale+p_node_cost_stretch*MAX(0,%s-10)/90+p_node_cost_lift*MIN(1,MAX(0,%s-10)/p_node_cost_lift_span))"
                    % (E, D, D), "calc", FMT_BIG)
                put(wsL, rL, 7, "=" + roundp(Fh), "calc", FMT_INT)
            else:
                put(wsL, rL, 4, "", "in")
                put(wsL, rL, 7, "=" + roundp("$G$%d*Nodelar!$H$%d^(B%d-1)" % (first_row, rN, rL)), "calc", FMT_INT)
            cp = chain_parent(n)
            if L == 1 and cp is not None:   # basamak kurali: L1 alt basamagin son iki seviyesi arasina cekilir
                lo = "$H$%d" % (LROW[cp["id"]] + cp["max_lv"] - 2)
                hi = "$H$%d" % (LROW[cp["id"]] + cp["max_lv"] - 1)
                step = "MAX(p_node_ladder_min,p_node_ladder_ratio-p_node_ladder_drop*LOG10(%s))" % hi
                if n["id"] in C.CHAIN_ABOVE:   # istisna (12 Aralik 2026 (4)): L1 alt basamagin son seviyesinin ustunde
                    put(wsL, rL, 8, "=MAX(G%d,%s)" % (rL, roundp("%s*p_chain_above_mult" % hi)), "calc", FMT_INT)
                else:
                  put(wsL, rL, 8, "=IF(OR(G{r}<={lo},AND(G{r}>={hi},G{r}<{hi}*{st})),MAX({lo}+1,{m}),G{r})".format(
                    r=rL, lo=lo, hi=hi, st=step, m=roundp("SQRT(%s*%s)" % (lo, hi))), "calc", FMT_INT)
            elif L == 1:
                put(wsL, rL, 8, "=G%d" % rL, "calc", FMT_INT)
            else:   # merdiven: her seviye en az onceki x g (g L1 fiyatindan), en az +1
                g = "MAX(p_node_ladder_min,p_node_ladder_ratio-p_node_ladder_drop*LOG10($H$%d))" % first_row
                need = "MAX(%s,H%d+1)" % (roundp("H%d*%s" % (rL - 1, g)), rL - 1)
                c = "IF(G%d>=%s,G%d,%s)" % (rL, need, rL, need)
                t0, t1 = n["level_tf"][L - 2], n["level_tf"][L - 1]
                if (t0 is not None and t1 is not None and C.PARAMS["node_spike_from_tf"] <= t1 <= C.PARAMS["node_spike_to_tf"]
                        and t1 - t0 <= C.PARAMS["node_spike_gap"]):   # sicrama tavani (content.apply_ladders, 13 Aralik 2026 (6))
                    c = "MIN(%s,MAX(%s,%s))" % (c, need, roundp("H%d*MAX(%s,p_node_spike_max)" % (rL - 1, g)))
                put(wsL, rL, 8, "=" + c, "calc", FMT_INT)
        put(wsL, rL, 9, n["costs"][L - 1], "note", FMT_INT)
        put(wsL, rL, 10, '=IF(ABS(H%d-I%d)<=1E-9*MAX(1,ABS(I%d)),"✔","✘")' % (rL, rL, rL), "calc")
    last_row = rL
    put(wsN, rN, 17, "=Node_Seviyeleri!$H$%d" % first_row, "link", FMT_INT)
    put(wsN, rN, 18, "=SUM(Node_Seviyeleri!$H$%d:$H$%d)" % (first_row, last_row), "link", FMT_INT)
NL0, NL1 = 5, rL
N0, N1 = 5, rN
wsN.freeze_panes = "B5"
wsL.freeze_panes = "C5"
# dal ozeti
r = rN + 2
sub(wsN, r, "Dal özeti (NodeCoin toplamı tüm seviyeleri içerir; MutateCoin Node'ları 1 MC/seviye)")
r += 1
hdr(wsN, r, ["Dal", "Node sayısı", "Seviye sayısı", "NodeCoin toplamı", "MutateCoin toplamı"])
for b in ["root", "naji", "stamina", "health", "attack", "utility", "chance", "pact", "echo"]:
    r += 1
    put(wsN, r, 1, b)
    put(wsN, r, 2, '=COUNTIF($C$%d:$C$%d,A%d)' % (N0, N1, r), "calc")
    put(wsN, r, 3, '=SUMIF($C$%d:$C$%d,A%d,$F$%d:$F$%d)' % (N0, N1, r, N0, N1), "calc")
    put(wsN, r, 4, '=SUMIFS($R$%d:$R$%d,$C$%d:$C$%d,A%d,$G$%d:$G$%d,"nc")' % (N0, N1, N0, N1, r, N0, N1), "calc", FMT_INT)
    put(wsN, r, 5, '=SUMIFS($R$%d:$R$%d,$C$%d:$C$%d,A%d,$G$%d:$G$%d,"mc")' % (N0, N1, N0, N1, r, N0, N1), "calc", FMT_INT)
sum0 = r - 5
r += 1
put(wsN, r, 1, "Toplam")
for j in range(2, 6):
    cl = get_column_letter(j)
    put(wsN, r, j, "=SUM(%s%d:%s%d)" % (cl, sum0, cl, r - 1), "calc", FMT_INT)
NODE_TOTAL_ROW = r

# ===========================================================================
# 11) Rebirth
# ===========================================================================
ws = sheet("Rebirth", [8, 12, 14, 16, 16, 12, 18, 16, 16])
title(ws, "Rebirth (Act 2) ve Rebirth Ağacı", "Gate(R) = 100 + 10R. MaxFloor = min(200, 100 + 10R). Her Rebirth +1 RC; NC ve MC bakiyeleri sıfırlanır.")
hdr(ws, 4, ["R", "Kat tavanı", "Kapı Boss'u", "MonCoin çarpanı", "NodeCoin çarpanı", "Toplam RC (Rebirth)",
            "City Checkpoint (R sonrası)", "Döngü süresi (sim, sa)", "Döngü run (sim)"])
cyc_h, cyc_r = {}, {}
for s in SIM["per_seed"].values():
    for k, v in s["summary"]["cycle_hours"].items():
        cyc_h.setdefault(int(k), []).append(v)
    for k, v in s["summary"]["cycle_runs"].items():
        cyc_r.setdefault(int(k), []).append(v)
r = 4
for R in range(0, 11):
    r += 1
    put(ws, r, 1, R, "in")
    put(ws, r, 2, '="F"&MIN(p_act2_last_floor,p_act1_last_floor+p_boss_every*A%d)' % r, "calc")
    put(ws, r, 3, '=IF(A%d<10,"F"&(p_act1_last_floor+p_boss_every*A%d),"F"&p_act2_last_floor&" (Crown)")' % (r, r), "calc")
    put(ws, r, 4, "=p_rebirth_moncoin_mult^A%d" % r, "calc", FMT_BIG)
    put(ws, r, 5, "=p_rebirth_nodecoin_mult^A%d" % r, "calc", FMT_BIG)
    put(ws, r, 6, "=A%d*p_rebirth_rc_per_rebirth" % r, "calc")
    put(ws, r, 7, '=IF(A%d=0,"—","F"&(p_act1_last_floor-p_boss_every+p_boss_every*A%d-50+1))' % (r, r), "calc")
    put(ws, r, 8, "=Simulasyon!%s" % "X", "link", FMT_H)  # sonra baglanir
    put(ws, r, 9, "=Simulasyon!%s" % "X", "link", "0.0")
REB_ROW0 = 5
r += 2
sub(ws, r, "Rebirth Node'ları (RC)")
r += 1
hdr(ws, r, ["", "id", "Yol", "Bedel (RC)", "Üst Node", "Tekrarlanabilir", "Name (EN)", "Açıklama (TR)", "Description (EN)"])
ws.column_dimensions["G"].width = 30
ws.column_dimensions["H"].width = 70
ws.column_dimensions["I"].width = 70
rb0 = r + 1
for n in C.REBIRTH_NODES:
    r += 1
    put(ws, r, 2, n["id"])
    put(ws, r, 3, n["path"], "in")
    put(ws, r, 4, n["cost"] if n.get("special_cost") is None else n["special_cost"], "in")
    put(ws, r, 5, n["parent"] or "", "in")
    put(ws, r, 6, "evet" if n.get("repeatable") else "", "in")
    put(ws, r, 7, n["name"])
    put(ws, r, 8, n["desc_tr"])
    put(ws, r, 9, n["desc_en"])
rb1 = r
r += 1
put(ws, r, 2, "RC ağacı toplamı (tekrarlanabilir ve Crown hariç)")
put(ws, r, 4, '=SUMIFS(D%d:D%d,F%d:F%d,"<>evet",C%d:C%d,"<>hidden")' % (rb0, rb1, rb0, rb1, rb0, rb1), "calc")
RC_TOTAL = "Rebirth!$D$%d" % r
r += 2
sub(ws, r, "Eternal Power (ağaç bitince, RC başına; toplamsal)")
r += 1
hdr(ws, r, ["n", "Hasar çarpanı", "Max HP çarpanı"])
for k in range(0, 101, 5):
    r += 1
    put(ws, r, 1, k, "in")
    put(ws, r, 2, "=1+p_eternal_power_per_rc*A%d" % r, "calc", "0.00")
    put(ws, r, 3, "=1+p_eternal_power_per_rc*A%d" % r, "calc", "0.00")
ws.freeze_panes = "A5"
REBIRTH_WS = ws

# ===========================================================================
# 12) Kartlar
# ===========================================================================
ws = sheet("Kartlar", [24, 12, 24, 26, 9, 40, 60, 60])
title(ws, "Roguelite Kartları", "Ağırlık = max(0, taban + Δ1·CardLuckI + Δ2·CardLuckII); Mythic Awakening varsa Mythic ×2. Olasılık = ağırlık / toplam.")
put(ws, 3, 1, "Card Luck I seviyesi")
put(ws, 3, 2, 0, "in", key=True)
put(ws, 4, 1, "Card Luck II seviyesi")
put(ws, 4, 2, 0, "in", key=True)
put(ws, 5, 1, "Mythic Awakening (0/1)")
put(ws, 5, 2, 0, "in", key=True)
hdr(ws, 7, ["Nadirlik", "Taban ağırlık", "Δ Card Luck I", "Δ Card Luck II", "Renk", "Etkin ağırlık", "Olasılık", "Kart sayısı"])
r = 7
for rar in C.RARITIES:
    r += 1
    put(ws, r, 1, rar)
    put(ws, r, 2, C.RARITY_BASE_WEIGHTS[rar], "in")
    put(ws, r, 3, C.CARD_LUCK_1_DELTA[rar], "in")
    put(ws, r, 4, C.CARD_LUCK_2_DELTA[rar], "in")
    put(ws, r, 5, C.RARITY_COLORS[rar], "in")
    put(ws, r, 6, '=MAX(0,(B%d+C%d*$B$3+D%d*$B$4)*IF(AND(A%d="mythic",$B$5=1),%s,1))'
        % (r, r, r, r, C.MYTHIC_AWAKENING_MYTHIC_WEIGHT_MULT), "calc", "0.00")
    put(ws, r, 7, "=F%d/SUM($F$8:$F$13)" % r, "calc", FMT_PCT)
    put(ws, r, 8, '=COUNTIF($B$17:$B$200,A%d)' % r, "calc")
r = 15
sub(ws, r, "Kart listesi (42)")
r += 1
hdr(ws, r, ["id", "Nadirlik", "Ad", "Gereksinim", "Maks. yığın", "Efektler (yığın başı)", "Açıklama (TR)", "Description (EN)"])
for c in C.CARDS:
    r += 1
    put(ws, r, 1, c["id"])
    put(ws, r, 2, c["rarity"], "in")
    put(ws, r, 3, c["name"], "in")
    put(ws, r, 4, c["req"] or "", "in")
    put(ws, r, 5, c["max_stack"], "in")
    put(ws, r, 6, "; ".join("%s %s" % (s, fx_str(v)) for s, v in c["effects"]), "in")
    put(ws, r, 7, c["desc_tr"])
    put(ws, r, 8, c["desc_en"])
CARD_COUNT = "COUNTA(Kartlar!$A$17:$A$200)"
ws.freeze_panes = "A8"

# ===========================================================================
# 13) Simulasyon
# ===========================================================================
ws = sheet("Simulasyon", [16] + [11] * 17)
title(ws, "Simülasyon Sonuçları (tools/sim_report.py, varsayılan parametreler, 6 tohum)",
      "Bu sayfadaki ham değerler simülasyon çıktısıdır (veri). Min/ort./maks. satırları formüldür. Gerçek oyuncu tahmini: süreler ×1.3–1.5.")
sub(ws, 4, "A) Tohum başına özet")
cols = [("act1_h", "Act 1 (sa)", FMT_H), ("f200_h", "F200 (sa)", FMT_H), ("runs", "Run (F200'e)", "0"),
        ("zero_node_pct", "Node'suz ölüm %", "0.0"), ("run_len_min_median", "Run süresi medyan (dk)", "0.0"),
        ("floors_per_run_median", "Run başına kat (medyan)", "0"), ("normal_boss_runs_mean", "Normal Boss run (ort.)", "0.00"),
        ("normal_boss_runs_max", "Normal Boss run (maks.)", "0"), ("act1_normal_boss_runs_mean", "Act 1 normal Boss run (ort.)", "0.00"),
        ("first_run_s", "İlk run (sn)", "0"), ("first_boss_min", "İlk Boss (dk)", "0.0"), ("exhausted_pct", "Stamina ile biten run %", "0.0"),
        ("ms_max", "Milestone run (maks.)", "0"), ("ms_mean", "Milestone run (ort.)", "0.00"),
        ("reclimb_min_median", "Tırmanış medyan (dk)", "0.0"), ("run_len_min_max", "En uzun run (dk)", "0.0"),
        ("run_len_min_max_act1", "En uzun run, Act 1 (dk)", "0.0"),
        ("idle_max_s", "En uzun alımsız süre (sn)", "0")]
hdr(ws, 5, ["Tohum"] + [c_[1] for c_ in cols])
r = 5
for seed, s in SIM["per_seed"].items():
    r += 1
    sm = s["summary"]
    put(ws, r, 1, int(seed))
    for j, (k, _, fmt) in enumerate(cols, start=2):
        if k == "ms_max":
            v = max(sm["milestone_runs"])
        elif k == "ms_mean":
            v = sum(sm["milestone_runs"]) / len(sm["milestone_runs"])
        else:
            v = sm[k]
        put(ws, r, j, v, "in", fmt)
s0, s1 = 6, r
SIMROW = {}
for lab, fn in [("Min", "MIN"), ("Ortalama", "AVERAGE"), ("Maks.", "MAX")]:
    r += 1
    put(ws, r, 1, lab)
    SIMROW[lab] = r
    for j, (k, _, fmt) in enumerate(cols, start=2):
        cl = get_column_letter(j)
        put(ws, r, j, "=%s(%s%d:%s%d)" % (fn, cl, s0, cl, s1), "calc", fmt)
SIMCOL = {k: get_column_letter(j) for j, (k, _, _) in enumerate(cols, start=2)}

# B) Dongu sureleri
r += 2
sub(ws, r, "B) Rebirth döngüleri (tohum başına saat ve run)")
r += 1
seeds = list(SIM["per_seed"].keys())
hdr(ws, r, ["Döngü"] + ["sa · t%s" % s_ for s_ in seeds] + ["Ort. sa", "Ort. run"])
cyc_rows = {}
for R in range(0, 11):
    r += 1
    put(ws, r, 1, R)
    for j, s_ in enumerate(seeds, start=2):
        put(ws, r, j, SIM["per_seed"][s_]["summary"]["cycle_hours"].get(str(R)), "in", FMT_H)
    cl0, cl1 = get_column_letter(2), get_column_letter(1 + len(seeds))
    if all(SIM["per_seed"][s_]["summary"]["cycle_hours"].get(str(R)) is None for s_ in seeds):
        put(ws, r, 2 + len(seeds), 0.0, "in", FMT_H)   # hicbir tohum bu donguyu oynamadi (biriken Rebirth haklari donguyu atlatir)
    else:
        put(ws, r, 2 + len(seeds), "=AVERAGE(%s%d:%s%d)" % (cl0, r, cl1, r), "calc", FMT_H)
    runs_avg = sum(SIM["per_seed"][s_]["summary"]["cycle_runs"].get(str(R), 0) for s_ in seeds) / len(seeds)
    put(ws, r, 3 + len(seeds), runs_avg, "in", "0.0")
    cyc_rows[R] = r
avg_h_col = get_column_letter(2 + len(seeds))
avg_r_col = get_column_letter(3 + len(seeds))
for R in range(0, 11):
    REBIRTH_WS.cell(row=REB_ROW0 + R, column=8, value="=Simulasyon!$%s$%d" % (avg_h_col, cyc_rows[R]))
    REBIRTH_WS.cell(row=REB_ROW0 + R, column=9, value="=Simulasyon!$%s$%d" % (avg_r_col, cyc_rows[R]))
put(ws, r + 1, 1, "Ort. run sütunu: 6 tohumun döngü run sayısı ortalaması (sim_report.py).", "note")
r += 1

# C) Boss basina run (ham, tohum x boss)
r += 2
sub(ws, r, "C) Boss başına run (ham veri: döngü × Boss × tohum)")
r += 1
hdr(ws, r, ["Döngü (R)", "Boss katı", "Tür", "Tohum", "Run", "İlk kesim (sa)"])
br0 = r + 1
for seed, s in SIM["per_seed"].items():
    for b in s["boss_runs"]:
        r += 1
        put(ws, r, 1, b["rb"], "in")
        put(ws, r, 2, b["boss"], "in")
        put(ws, r, 3, '=IF(MOD(B{0},p_milestone_every)=0,"Milestone",IF(B{0}=p_act1_last_floor+p_boss_every*A{0},"Kapı","Normal"))'
            .format(r), "calc")
        put(ws, r, 4, int(seed), "in")
        put(ws, r, 5, b["runs"], "in")
        put(ws, r, 6, b["hours"], "in", FMT_H)
br1 = r
name("sim_br_type", ws, "$C$%d:$C$%d" % (br0, br1))
name("sim_br_runs", ws, "$E$%d:$E$%d" % (br0, br1))

# D) Endless
r += 2
sub(ws, r, "D) Endless (Crown sonrası) run kaydı")
END = SIM["endless_probe"]
r += 1
for lab, v, fmt in [("Run sayısı", END["runs"], "0"), ("En iyi kat", END["best_floor"], "0"),
                    ("Final Boss (F999) kesildi", 1 if END.get("final_boss_killed") else 0, "0"),
                    ("Crown → en iyi kat (sa)", END["hours_to_best"], FMT_H), ("Eternal Ascension", END["ascension"], "0"),
                    ("Eternal Power", END["eternal_power"], "0"), ("Kazanılan RC (toplam)", END["rc_earned"], "0"),
                    ("Run süresi medyan (dk)", END["run_minutes_median"], "0.0")]:
    put(ws, r, 1, lab)
    put(ws, r, 3, v, "in", fmt)
    if lab.startswith("Crown"):
        END_H = "Simulasyon!$C$%d" % r
    if lab.startswith("Final"):
        END_F = "Simulasyon!$C$%d" % r
    r += 1
hdr(ws, r, ["Run #", "Başlangıç", "Bitiş", "Sebep", "Dakika", "Ascension", "Eternal", "RC (toplam)", "Crown'dan sonra (sa)"])
for i, e in enumerate(END["all_runs"], start=1):
    r += 1
    put(ws, r, 1, i)
    for j, k in enumerate(["start", "end", "reason", "minutes", "ascension", "eternal", "rc_earned", "hours_after_crown"], start=2):
        put(ws, r, j, e[k], "in", FMT_H if k in ("minutes", "hours_after_crown") else None)

# E) Momentum Climb: yeniden tirmanis
r += 2
sub(ws, r, "E) Momentum Climb: Rekor Boss'a göre yeniden tırmanış (en yüksek başlangıç katından)")
r += 1
hdr(ws, r, ["Rekor Boss bandı", "Run", "Tırmanış dk (medyan)", "Tırmanış dk (en çok)", "Blitz kat (medyan)",
            "Overrun kat (medyan)", "Boss Pass (medyan)", "Rekoru aşan %"])
for e in SIM["climb"]:
    r += 1
    for j, k in enumerate(["band", "runs", "reclimb_min_median", "reclimb_min_max", "blitz_floors_median",
                           "overrun_floors_median", "passed_median", "reached_pct"], start=1):
        put(ws, r, j, e[k], "in", FMT_H if k in ("reclimb_min_median", "reclimb_min_max") else None)
ws.freeze_panes = "B6"

# ===========================================================================
# 14) Akis_Kontrol
# ===========================================================================
ws = sheet("Akis_Kontrol", [46, 12, 12, 14, 10, 70])
title(ws, "Akış ve Bütünlük Kontrolleri", "Hedef aralıkları content.py TARGETS ve kullanıcı kararlarından gelir (GDD §1.4, §16, §18).")
hdr(ws, 4, ["Ölçüt", "Hedef min", "Hedef maks.", "Sonuç", "Durum", "Kaynak / not"])
T = C.TARGETS
mean, mx = SIMROW["Ortalama"], SIMROW["Maks."]
checks = [
    ("Act 1 (F100 kapısı) süresi, ort. (sa)", T["act1_hours"][0], T["act1_hours"][1], "=Simulasyon!%s%d" % (SIMCOL["act1_h"], mean), FMT_H,
     "Sim oyuncusu; gerçek oyuncu ≈ ×1.3–1.5"),
    ("F200 (Crown) süresi, ort. (sa)", T["f200_hours"][0], T["f200_hours"][1], "=Simulasyon!%s%d" % (SIMCOL["f200_h"], mean), FMT_H,
     "Sim oyuncusu; gerçek oyuncu ≈ ×1.3–1.5"),
    ("Node alamadan biten run %, en kötü tohum", 0, 10, "=Simulasyon!%s%d" % (SIMCOL["zero_node_pct"], mx), "0.0",
     "Kullanıcı kuralı: neredeyse her run sonunda en az 1 Node (alınacak Node varken)"),
    ("İlk run süresi (sn)", T["first_run_seconds"][0], T["first_run_seconds"][1], "=Simulasyon!%s%d" % (SIMCOL["first_run_s"], mean), "0",
     "Kullanıcı kararı: ilk run Stamina ile ~20 sn'de biter"),
    ("İlk Boss (F10) kesimi, ort. (dk)", T["first_boss_minutes"][0], T["first_boss_minutes"][1],
     "=Simulasyon!%s%d" % (SIMCOL["first_boss_min"], mean), FMT_H, "Denge v3: oyun başı zorlar"),
    ("Normal Boss başına run, en kötü", T["runs_per_normal_boss"][0], T["runs_per_normal_boss"][1],
     "=Simulasyon!%s%d" % (SIMCOL["normal_boss_runs_max"], mx), "0", "Denge v3: Stamina dalı ve build gerektirir"),
    ("Normal Boss run (ham veri maks.)", T["runs_per_normal_boss"][0], T["runs_per_normal_boss"][1],
     '=_xlfn.MAXIFS(sim_br_runs,sim_br_type,"Normal")', "0", "Simulasyon C) tablosundan"),
    ("Milestone Boss başına run, en kötü", 1, T["runs_per_milestone_boss"][1], "=Simulasyon!%s%d" % (SIMCOL["ms_max"], mx), "0",
     "Kullanıcı izni: her 50 katta bir Boss biraz daha zor olabilir"),
    ("Run içinde en uzun alımsız süre (sn), en kötü tohum", 0, T["idle_seconds_max"], "=Simulasyon!%s%d" % (SIMCOL["idle_max_s"], mx), "0",
     "Kullanıcı kuralı: oyuncu 2–3 dk boyunca hiçbir şey satın almadan kalmamalı (yumuşak Upgrade tavanı)"),
    ("En uzun run, Act 1 (dk), en kötü tohum", 0, T["run_minutes_max"], "=Simulasyon!%s%d" % (SIMCOL["run_len_min_max_act1"], mx), "0.0",
     "Stamina her bölgede run saatidir (Rekor Boss basamağı)"),
    ("En uzun run, Act 1–2 (dk), en kötü tohum", 0, T["run_minutes_max_act2"], "=Simulasyon!%s%d" % (SIMCOL["run_len_min_max"], mx), "0.0",
     "Act 2'de kat sınırı yok: büyük tırmanış run'ları biraz daha uzun olabilir (kullanıcı kararı 9 Aralık 2026)"),
    ("Endless: Crown → F999 (sa)", T["endless_hours"][0], T["endless_hours"][1], "=" + END_H, FMT_H, ""),
    ("Endless: F999 Final Boss kesildi (1 = evet)", 1, 1, "=" + END_F, "0", ""),
    ("Momentum Climb: Rekor Boss'a yeniden tırmanış, medyan (dk), en kötü tohum", T["reclimb_minutes"][0], T["reclimb_minutes"][1],
     "=Simulasyon!%s%d" % (SIMCOL["reclimb_min_median"], mx), FMT_H,
     "Kullanıcı kuralı: her run F1'den; geçilmiş katlar hızlı ve zorlanmadan geçilir (GDD §2.4)"),
    ("Node sayısı", len(C.NODES), len(C.NODES), "=COUNTA(Nodelar!$A$%d:$A$%d)" % (N0, N1), "0", ""),
    ("Node fiyatı content.py ile farklı olan seviye", 0, 0, '=COUNTIF(Node_Seviyeleri!$J$%d:$J$%d,"✘")' % (NL0, NL1), "0",
     "Yalnızca varsayılan parametrelerde 0 olmalı"),
    ("RC ağacı toplam bedeli", 25, 25, "=" + RC_TOTAL, "0", "16 RC Node"),
    ("Kart sayısı", 42, 42, "=" + CARD_COUNT, "0", ""),
    ("Fusion tarifi sayısı", 28, 28, "=COUNTA(Fusion!$D$5:$D$40)", "0", ""),
    ("Oyun metni anahtarı (İngilizce, strings.csv satırı)", len(C.game_strings()), len(C.game_strings()),
     '=COUNTIF(Oyun_Metinleri!$B$1:$B$3000,"*.*")', "0", "Oyun tamamen İngilizce (GDD §0.2, §21)"),
    ("Başarım (Steam + oyun içi)", len(C.ACHIEVEMENTS) + len(C.GAME_ACHIEVEMENTS), len(C.ACHIEVEMENTS) + len(C.GAME_ACHIEVEMENTS),
     '=COUNTIF(Oyun_Metinleri!$B$1:$B$3000,"ach.*.name")', "0", "GDD §21.6: %d Steam + %d oyun içi" % (len(C.ACHIEVEMENTS), len(C.GAME_ACHIEVEMENTS))),
    ("Bölge sayısı", 20, 20, "=COUNTA(region_name)", "0", ""),
]
r = 4
for lab, lo, hi, f, fmt, note in checks:
    r += 1
    put(ws, r, 1, lab)
    put(ws, r, 2, lo, "in", fmt)
    put(ws, r, 3, hi, "in", fmt)
    put(ws, r, 4, f, "link", fmt)
    put(ws, r, 5, '=IF(AND(D{0}>=B{0},D{0}<=C{0}),"✔","✘")'.format(r), "calc")
    put(ws, r, 6, note, "note")
    ws.cell(row=r, column=5).alignment = CENTER
r += 1
put(ws, r, 1, "Tüm kontroller")
put(ws, r, 5, '=IF(COUNTIF(E5:E%d,"✘")=0,"✔","✘")' % (r - 1), "calc")
ws.cell(row=r, column=1).font = Font(name=FONT, size=10, bold=True)
ws.freeze_panes = "A5"

# ===========================================================================
# 15) Oyun_Metinleri — OYUN TAMAMEN INGILIZCE (GDD §0.2, §14.6, §21)
# ===========================================================================
ws = sheet("Oyun_Metinleri", [16, 34, 110])
title(ws, "Oyun İçi İngilizce Metin Kataloğu",
      "Oyuncunun gördüğü her metin buradadır ve İngilizcedir. Godot: tr(anahtar). Kaynak: content.game_strings() → godot_data/i18n/strings.csv (keys,en).")
GS = C.game_strings()
cats = []
for _k, _en, _cat in GS:
    if _cat not in cats:
        cats.append(_cat)
r = 4
hdr(ws, r, ["Kategori", "Anahtar sayısı", ""])
GS0 = 6 + len(cats) + 3
for cat in cats:
    r += 1
    put(ws, r, 1, cat)
    put(ws, r, 2, '=COUNTIF($A$%d:$A$%d,A%d)' % (GS0, GS0 + len(GS) - 1, r), "calc")
r += 1
put(ws, r, 1, "Toplam")
put(ws, r, 2, '=COUNTA($B$%d:$B$%d)' % (GS0, GS0 + len(GS) - 1), "calc")
ws.cell(row=r, column=1).font = Font(name=FONT, size=10, bold=True)
GS_TOTAL_ROW = r
r = GS0 - 1
hdr(ws, r, ["Kategori", "Anahtar (Godot tr)", "English text (in game)"])
for _k, _en, _cat in GS:
    r += 1
    put(ws, r, 1, _cat)
    put(ws, r, 2, _k)
    put(ws, r, 3, _en)
ws.freeze_panes = "A%d" % GS0

# sayfa sirasi
order = ["Okuma", "Akis_Kontrol", "Parametreler", "Kat_Tablosu", "Dusmanlar", "Upgrade", "Birimler", "Stamina", "Siniflar", "Fusion",
         "Nodelar", "Node_Seviyeleri", "Rebirth", "Kartlar", "Bolgeler", "Simulasyon", "Oyun_Metinleri"]
wb._sheets = [wb[n] for n in order]
wb.calculation.fullCalcOnLoad = True
wb.save(OUT)
print("yazildi:", OUT)
print("node level rows:", NL1 - NL0 + 1, "kat rows:", len(floors))


# ---------------------------------------------------------------------------
# Onbellek degerleri (istege bagli): Excel dosyayi acinca zaten yeniden hesaplar (fullCalcOnLoad).
# Bu adim, Excel disindaki okuyucular (Quick Look, pandas, Godot araclari) de sayilari gorsun diye
# formul sonuclarini <v> olarak dosyaya yazar. "formulas" paketi yoksa atlanir.
# ---------------------------------------------------------------------------
def inject_cached_values(path):
    try:
        import formulas  # pip install formulas
    except ImportError:
        print("onbellek: 'formulas' paketi yok, atlandi (Excel acilista hesaplar)")
        return
    import io
    import math
    import zipfile
    from xml.sax.saxutils import escape
    sol = formulas.ExcelModel().loads(path).finish().calculate()
    titles = [ws_.title for ws_ in wb.worksheets]
    upper = {t.upper(): t for t in titles}
    vals = {}
    for k, v in sol.items():
        m = re.match(r"'\[[^\]]+\](.+)'!([A-Z]+\d+)$", k)
        if not m or m.group(1) not in upper:
            continue
        try:
            x = v.value[0, 0]
        except Exception:
            x = v
        if hasattr(x, "item"):
            try:
                x = x.item()
            except Exception:
                x = str(x)
        vals[(upper[m.group(1)], m.group(2))] = x
    zin = zipfile.ZipFile(path)
    buf = io.BytesIO()
    zout = zipfile.ZipFile(buf, "w", zipfile.ZIP_DEFLATED)
    n_set, n_err = 0, 0
    # formul hucre disina tasmaz ([^<]*: XML'de '<' kacisli), var olan t="..." atilir (cift t= Excel'i bozar)
    cell_re = re.compile(r'<c r="([A-Z]+\d+)"([^>]*)><f>([^<]*)</f><v></v></c>')
    for item in zin.infolist():
        data = zin.read(item.filename)
        m = re.match(r"xl/worksheets/sheet(\d+)\.xml$", item.filename)
        if m:
            title_ = titles[int(m.group(1)) - 1]

            def rep(mm):
                nonlocal n_set, n_err
                ref, attrs, f = mm.group(1), re.sub(r'\s+t="[^"]*"', "", mm.group(2)), mm.group(3)
                x = vals.get((title_, ref))
                if x is None:
                    return mm.group(0)
                n_set += 1
                if isinstance(x, bool):
                    return '<c r="%s"%s t="b"><f>%s</f><v>%d</v></c>' % (ref, attrs, f, int(x))
                if isinstance(x, (int, float)):
                    if isinstance(x, float) and abs(x) >= 1 and abs(x - round(x)) <= 1e-9 * abs(x):
                        x = float(round(x))   # ROUND sonucundaki float gurultusu (6099999.999999999 -> 6100000)
                    return '<c r="%s"%s><f>%s</f><v>%s</v></c>' % (ref, attrs, f, repr(float(x)) if not float(x).is_integer() else str(int(x)) if abs(x) < 1e15 else repr(float(x)))
                sx = str(x)
                if sx.startswith("#"):
                    n_err += 1
                    print("  formul hatasi: %s!%s = %s  (%s)" % (title_, ref, sx, f[:120]))
                    return '<c r="%s"%s t="e"><f>%s</f><v>%s</v></c>' % (ref, attrs, f, escape(sx))
                return '<c r="%s"%s t="str"><f>%s</f><v>%s</v></c>' % (ref, attrs, f, escape(sx))

            data = cell_re.sub(rep, data.decode("utf-8")).encode("utf-8")
        zout.writestr(item, data)
    zout.close()
    open(path, "wb").write(buf.getvalue())
    print("onbellek: %d formul degeri yazildi, %d hata" % (n_set, n_err))
    if n_err:
        raise SystemExit("formul hatasi var")


inject_cached_values(OUT)
