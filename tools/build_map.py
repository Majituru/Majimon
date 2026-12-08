#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
build_map.py — Proje haritasi ureticisi: docs/CODE_MAP.md (yalnizca Python standart kutuphanesi).

Ne yapar
- tools/ (Python, JS) ve game/ (Godot: .gd, .tscn) dosyalarindaki bolum, fonksiyon, sinif, sabit, sinyal...
  icin "dosya -> sembol -> satir araligi" tablosu cikarir. Aciklama = docstring / '##' yorumunun ilk satiri.
- Belgelerin (GDD v2 md, docs/TECHNICAL.md, CLAUDE.md) baslik -> satir araligi haritasini cikarir.
- docs/TECHNICAL.md icindeki `dosya::sembol` referanslarini cozer ve "Eylem dizini"ni uretir.
  Cozulemeyen referans = belge eskimis demektir -> hata.

Kullanim
  python3 tools/build_map.py           # docs/CODE_MAP.md'yi yazar
  python3 tools/build_map.py --check   # harita guncel degilse ya da hata varsa cikis kodu 1 (dosya yazmaz)
  python3 tools/build_map.py --quiet   # Claude Code hook'u icin: sessiz; hata varsa stderr + cikis kodu 2

Harita deterministiktir (zaman damgasi yok): ayni kaynak = ayni dosya.
"""
import ast
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
OUT = os.path.join(ROOT, "docs", "CODE_MAP.md")
TECH = os.path.join(ROOT, "docs", "TECHNICAL.md")
GAME = os.path.join(ROOT, "game")
DATA = os.path.join(ROOT, "godot_data")
DOCS = [  # (yol, gosterilecek baslik seviyeleri)
    ("CLAUDE.md", (2,)),
    ("docs/TECHNICAL.md", (2, 3)),
    ("GDD & Balance/Majimon_GDD_v2.0.md", (2, 3)),
]
SKIP_DIRS = {".godot", "addons", ".import", "__pycache__", ".git"}
BANNER = re.compile(r"^#\s?[-=]{10,}\s*$")
TITLE = re.compile(r"^#\s+(\S.*?)\s*$")
REF = re.compile(r"`([A-Za-z0-9_./\-]+\.(?:py|js|gd|tscn))::([^`\s]+)`")

ERRORS = []


def rel(p):
    return os.path.relpath(p, ROOT).replace(os.sep, "/")


def read(p):
    with open(p, encoding="utf-8", errors="replace") as f:
        return f.read()


def first_line(text, limit=120):
    for ln in (text or "").strip().splitlines():
        ln = ln.strip().strip("#").strip()
        if ln:
            return ln if len(ln) <= limit else ln[: limit - 1] + "…"
    return ""


def cell(t):
    return (t or "").replace("|", "\\|").replace("\n", " ")


# ---------------------------------------------------------------------------
# Python
# ---------------------------------------------------------------------------
def py_args(fn):
    a = fn.args
    names = [x.arg for x in a.posonlyargs + a.args]
    if a.vararg:
        names.append("*" + a.vararg.arg)
    names += [x.arg for x in a.kwonlyargs]
    if a.kwarg:
        names.append("**" + a.kwarg.arg)
    if names and names[0] in ("self", "cls"):
        names = names[1:]
    return ", ".join(names)


def comment_doc(lines, lineno):
    """Docstring yoksa: def satirinin hemen ustundeki '#' yorumu ya da satir sonu yorumu."""
    j = lineno - 2
    top = None
    while j >= 0 and lines[j].strip().startswith("#") and not BANNER.match(lines[j].strip()) \
            and not lines[j].startswith("# -*-"):
        top = lines[j].strip()
        j -= 1
    if top:
        return first_line(top)
    line = lines[lineno - 1]
    if "  # " in line:
        return first_line(line.split("  # ", 1)[1])
    return ""


def banner_sections(lines, comment="#"):
    secs = []
    for i in range(len(lines) - 2):
        if BANNER.match(lines[i]) and TITLE.match(lines[i + 1]) and not BANNER.match(lines[i + 1]) \
                and BANNER.match(lines[i + 2]):
            secs.append([i + 1, None, TITLE.match(lines[i + 1]).group(1)])
    for k, s in enumerate(secs):
        s[1] = secs[k + 1][0] - 1 if k + 1 < len(secs) else len(lines)
    return secs


def scan_python(path):
    src = read(path)
    lines = src.splitlines()
    info = dict(path=rel(path), lines=len(lines), role="", rows=[], index={})
    try:
        tree = ast.parse(src)
    except SyntaxError as e:
        ERRORS.append("%s: Python ayristirilamadi (satir %s: %s)" % (info["path"], e.lineno, e.msg))
        info["role"] = "AYRISTIRILAMADI"
        return info
    info["role"] = first_line(ast.get_docstring(tree) or "")
    # fonksiyonu kayit tablosunda gosteren sozlukler (or. build_gdd.TABLES = {"identity": T_identity})
    registry = {}
    for node in tree.body:
        if isinstance(node, ast.Assign) and isinstance(node.value, ast.Dict) and len(node.targets) == 1 \
                and isinstance(node.targets[0], ast.Name) and node.value.values \
                and all(isinstance(v, ast.Name) for v in node.value.values):
            for k, v in zip(node.value.keys, node.value.values):
                if isinstance(k, ast.Constant):
                    registry[v.id] = "%s[%r] girdisi" % (node.targets[0].id, k.value)
    rows = []
    for s, e, title in banner_sections(lines):
        rows.append((s, e, "§ " + title, "bolum", ""))
        info["index"]["§" + title] = (s, e)

    def add_fn(fn, prefix=""):
        start = min([fn.lineno] + [d.lineno for d in fn.decorator_list])
        doc = first_line(ast.get_docstring(fn) or "") or comment_doc(lines, fn.lineno) or registry.get(fn.name, "")
        name = "%s%s(%s)" % (prefix, fn.name, py_args(fn))
        rows.append((start, fn.end_lineno, name, "def", doc))
        info["index"].setdefault(prefix + fn.name, (start, fn.end_lineno))

    for node in tree.body:
        if isinstance(node, (ast.FunctionDef, ast.AsyncFunctionDef)):
            add_fn(node)
        elif isinstance(node, ast.ClassDef):
            doc = first_line(ast.get_docstring(node) or "") or comment_doc(lines, node.lineno)
            rows.append((node.lineno, node.end_lineno, "class " + node.name, "class", doc))
            info["index"].setdefault(node.name, (node.lineno, node.end_lineno))
            for m in node.body:
                if isinstance(m, (ast.FunctionDef, ast.AsyncFunctionDef)):
                    add_fn(m, node.name + ".")
        elif isinstance(node, (ast.Assign, ast.AnnAssign)):
            targets = node.targets if isinstance(node, ast.Assign) else [node.target]
            names = [t.id for t in targets if isinstance(t, ast.Name) and t.id.isupper() and len(t.id) > 1]
            span = node.end_lineno - node.lineno + 1
            if names and (span >= 3 or os.path.basename(path) == "content.py"):
                for nm in names:
                    rows.append((node.lineno, node.end_lineno, nm, "sabit", comment_doc(lines, node.lineno)))
                    info["index"].setdefault(nm, (node.lineno, node.end_lineno))
    rows.sort(key=lambda r: (r[0], 0 if r[3] == "bolum" else 1))
    info["rows"] = rows
    return info


# ---------------------------------------------------------------------------
# JavaScript (basit: ust seviye function / const = function|arrow)
# ---------------------------------------------------------------------------
JS_FN = re.compile(r"^(?:async\s+)?function\s+(\w+)\s*\(([^)]*)\)")
JS_CONST = re.compile(r"^(?:const|let|var)\s+(\w+)\s*=\s*(?:async\s*)?(?:function\b[^(]*\(([^)]*)\)|\(([^)]*)\)\s*=>|(\w+)\s*=>)")


def js_block_end(lines, i):
    depth, started = 0, False
    for j in range(i, len(lines)):
        ln = re.sub(r"//.*$", "", lines[j])
        ln = re.sub(r"'(?:\\.|[^'\\])*'|\"(?:\\.|[^\"\\])*\"|`(?:\\.|[^`\\])*`", "''", ln)
        for ch in ln:
            if ch == "{":
                depth += 1
                started = True
            elif ch == "}":
                depth -= 1
        if started and depth <= 0:
            return j + 1
        if not started and ln.rstrip().endswith(";"):
            return j + 1
    return len(lines)


def scan_js(path):
    lines = read(path).splitlines()
    info = dict(path=rel(path), lines=len(lines), role="", rows=[], index={})
    for ln in lines[:15]:
        if ln.strip().startswith("//"):
            info["role"] = first_line(ln.strip().lstrip("/"))
            break
    for i, ln in enumerate(lines):
        m = JS_FN.match(ln)
        m2 = JS_CONST.match(ln) if not m else None
        if not (m or m2):
            continue
        name = m.group(1) if m else m2.group(1)
        args = m.group(2) if m else next((g for g in m2.groups()[1:] if g is not None), "")
        end = js_block_end(lines, i)
        above = lines[i - 1].strip() if i else ""
        doc = first_line(above.lstrip("/*").rstrip("*/")) if above.startswith(("//", "/*", "*")) else ""
        info["rows"].append((i + 1, end, "%s(%s)" % (name, args.strip()), "fn", doc))
        info["index"].setdefault(name, (i + 1, end))
    return info


# ---------------------------------------------------------------------------
# GDScript (Godot 4) ve sahneler
# ---------------------------------------------------------------------------
GD_DECL = re.compile(r"^(static\s+func|func|signal|const|enum|class)\s+(\w+)\s*(\([^)]*\))?")


def scan_gd(path):
    lines = read(path).splitlines()
    info = dict(path=rel(path), lines=len(lines), role="", rows=[], index={})
    head = []
    for ln in lines[:12]:
        s = ln.strip()
        if s.startswith("class_name") or s.startswith("extends"):
            head.append(s)
        elif s.startswith("##") and not info["role"]:
            info["role"] = first_line(s.lstrip("#"))
    if head:
        info["role"] = (" · ".join(head) + (" — " + info["role"] if info["role"] else "")).strip()
    tops = [i for i, ln in enumerate(lines) if ln and not ln[0].isspace() and not ln.startswith("#")]
    for k, i in enumerate(tops):
        m = GD_DECL.match(lines[i])
        if not m:
            continue
        kind, name, args = m.group(1).replace("static ", "static "), m.group(2), m.group(3) or ""
        nxt = tops[k + 1] if k + 1 < len(tops) else len(lines)
        end = nxt
        while end > i + 1 and (not lines[end - 1].strip() or lines[end - 1].lstrip().startswith("#")):
            end -= 1
        doc = []
        j = i - 1
        while j >= 0 and lines[j].strip().startswith("##"):
            doc.insert(0, lines[j].strip().lstrip("#").strip())
            j -= 1
        d = doc[0] if doc else (first_line(lines[i].split("#", 1)[1]) if " #" in lines[i] else "")
        label = name + args if kind in ("func", "static func", "signal") else name
        info["rows"].append((i + 1 - len(doc), end, label, kind, d))
        info["index"].setdefault(name, (i + 1 - len(doc), end))
    return info


def scan_tscn(path):
    txt = read(path)
    lines = txt.splitlines()
    nodes = re.findall(r'^\[node name="([^"]+)"(?: type="([^"]+)")?', txt, re.M)
    scripts = re.findall(r'^\[ext_resource[^\]]*type="Script"[^\]]*path="([^"]+)"', txt, re.M)
    root = "%s (%s)" % nodes[0] if nodes else "?"
    role = "kök: %s · %d node · script: %s" % (root, len(nodes), ", ".join(scripts) or "—")
    return dict(path=rel(path), lines=len(lines), role=role, rows=[], index={})


# ---------------------------------------------------------------------------
# Markdown basliklari
# ---------------------------------------------------------------------------
def md_headings(path, levels):
    lines = read(path).splitlines()
    heads, fence = [], False
    for i, ln in enumerate(lines):
        if ln.startswith("```"):
            fence = not fence
            continue
        m = re.match(r"^(#{1,6})\s+(.*\S)\s*$", ln)
        if m and not fence:
            heads.append([i + 1, len(m.group(1)), m.group(2), None])
    for k, h in enumerate(heads):
        end = len(lines)
        for h2 in heads[k + 1:]:
            if h2[1] <= h[1]:
                end = h2[0] - 1
                break
        h[3] = end
    return len(lines), [h for h in heads if h[1] in levels]


# ---------------------------------------------------------------------------
# Toplama
# ---------------------------------------------------------------------------
def collect():
    files = []
    for nm in sorted(os.listdir(HERE)):
        p = os.path.join(HERE, nm)
        if nm.endswith(".py"):
            files.append(scan_python(p))
        elif nm.endswith(".js"):
            files.append(scan_js(p))
    game = []
    if os.path.isdir(GAME):
        for dp, dn, fn in os.walk(GAME):
            dn[:] = sorted(d for d in dn if d not in SKIP_DIRS)
            for nm in sorted(fn):
                p = os.path.join(dp, nm)
                if nm.endswith(".gd"):
                    game.append(scan_gd(p))
                elif nm.endswith(".tscn"):
                    game.append(scan_tscn(p))
    return files, game


def resolve_refs(by_path):
    """TECHNICAL.md icindeki `dosya::sembol` referanslari -> [(etiket, dosya, sembol, (bas, son) | None, dizinde_mi)].

    Butun referanslar dogrulanir (kirik olan ERRORS'a girer); Eylem dizinine yalnizca '## 7.' bolumundekiler girer.
    Kod bloklari (```) atlanir."""
    if not os.path.exists(TECH):
        return []
    out, heading, top, fence = [], "", "", False
    for ln in read(TECH).splitlines():
        if ln.lstrip().startswith("```"):
            fence = not fence
            continue
        if fence:
            continue
        m = re.match(r"^(#{2,3})\s+(.*\S)", ln)
        if m:
            heading = m.group(2)
            if m.group(1) == "##":
                top = heading
            continue
        refs = REF.findall(ln)
        if not refs:
            continue
        if ln.lstrip().startswith("|"):
            label = re.sub(r"[`*_]", "", ln.strip().strip("|").split("|")[0]).strip()
        else:
            label = heading
        for path, sym in refs:
            f = by_path.get(path)
            rng = None
            if f is not None:
                if sym.startswith("§"):
                    want = sym[1:]
                    rng = next((v for k, v in f["index"].items() if k.startswith("§") and k[1:].startswith(want)), None)
                else:
                    rng = f["index"].get(sym)
            if rng is None:
                ERRORS.append("docs/TECHNICAL.md: kirik referans `%s::%s` (%s)" % (path, sym, label))
            out.append((label, path, sym, rng, top.startswith("7.")))
    return out


def render():
    files, game = collect()
    by_path = {f["path"]: f for f in files + game}
    refs = [r[:4] for r in resolve_refs(by_path) if r[4]]
    L = []
    w = L.append
    w("# Majimon — Kod ve Belge Haritası")
    w("")
    w("> **OTOMATİK ÜRETİLİR — elle düzenleme.** Üretici: `python3 tools/build_map.py` (Claude Code hook'u her "
      "Edit/Write sonrası otomatik çalıştırır). Satır aralıkları dosyaların şu anki hâlidir.")
    w("> Bir sembolü okumak için yalnızca o aralığı oku: `Read(dosya, offset=başlangıç, limit=son-başlangıç+1)`.")
    w("> Arama: bu dosyada `grep` ile ad/açıklama ara (ör. `grep -n \"Node fiyat\" docs/CODE_MAP.md`).")
    w("")
    w("İçindekiler: 1. Eylem dizini · 2. Dosyalar · 3. tools/ sembolleri · 4. game/ (Godot) · 5. Belge bölümleri · 6. godot_data")
    w("")
    # 1) Eylem dizini
    w("## 1. Eylem dizini (docs/TECHNICAL.md §7'den çözülür)")
    w("")
    if refs:
        w("| Eylem | Kod → satır aralığı |")
        w("|---|---|")
        groups = []
        for label, path, sym, rng in refs:
            where = "%d–%d" % rng if rng else "✘ KIRIK"
            item = "`%s::%s` %s" % (path, sym, where)
            if groups and groups[-1][0] == label:
                groups[-1][1].append(item)
            else:
                groups.append((label, [item]))
        for label, items in groups:
            w("| %s | %s |" % (cell(label), " · ".join(items)))
    else:
        w("_docs/TECHNICAL.md henüz yok ya da referans içermiyor._")
    w("")
    # 2) Dosyalar
    w("## 2. Dosyalar")
    w("")
    w("| Dosya | Satır | Görev |")
    w("|---|---|---|")
    for f in files + game:
        w("| `%s` | %d | %s |" % (f["path"], f["lines"], cell(f["role"])))
    w("")
    # 3) tools sembolleri
    w("## 3. tools/ sembolleri")
    w("")
    for f in files:
        w("### %s (%d satır)" % (f["path"], f["lines"]))
        w("")
        if f["role"]:
            w("_%s_" % cell(f["role"]))
            w("")
        if not f["rows"]:
            w("_sembol yok_")
            w("")
            continue
        w("| Satır | Sembol | Tür | Açıklama |")
        w("|---|---|---|---|")
        for s, e, name, kind, doc in f["rows"]:
            nm = "**%s**" % cell(name) if kind == "bolum" else "`%s`" % cell(name)
            w("| %d–%d | %s | %s | %s |" % (s, e, nm, kind, cell(doc)))
        w("")
    # 4) game
    w("## 4. game/ (Godot projesi)")
    w("")
    if not game:
        w("_Godot projesi henüz oluşturulmadı (`game/project.godot` yok). Oluşunca `.gd` fonksiyonları, sinyalleri, "
          "sabitleri ve `.tscn` sahneleri burada otomatik listelenir. Açıklama = fonksiyonun üstündeki `##` yorumu._")
        w("")
    for f in game:
        w("### %s (%d satır)" % (f["path"], f["lines"]))
        w("")
        if f["role"]:
            w("_%s_" % cell(f["role"]))
            w("")
        if f["rows"]:
            w("| Satır | Sembol | Tür | Açıklama |")
            w("|---|---|---|---|")
            for s, e, name, kind, doc in f["rows"]:
                w("| %d–%d | `%s` | %s | %s |" % (s, e, cell(name), kind, cell(doc)))
            w("")
    # 5) belgeler
    w("## 5. Belge bölümleri")
    w("")
    for path, levels in DOCS:
        p = os.path.join(ROOT, path)
        if not os.path.exists(p):
            w("### %s — _yok_" % path)
            w("")
            continue
        n, heads = md_headings(p, levels)
        w("### %s (%d satır)" % (path, n))
        w("")
        w("| Satır | Başlık |")
        w("|---|---|")
        top = min(levels)
        for s, lv, title, e in heads:
            w("| %d–%d | %s%s |" % (s, e, "↳ " if lv > top else "", cell(title)))
        w("")
    src_dir = os.path.join(HERE, "gdd_src")
    if os.path.isdir(src_dir):
        w("### tools/gdd_src (GDD v2 kaynakları → bölüm)")
        w("")
        w("| Kaynak | Satır | İlk başlık |")
        w("|---|---|---|")
        for nm in sorted(os.listdir(src_dir)):
            if nm.endswith(".md"):
                txt = read(os.path.join(src_dir, nm)).splitlines()
                h = next((ln.lstrip("#").strip() for ln in txt if ln.startswith("#")), "")
                w("| `tools/gdd_src/%s` | %d | %s |" % (nm, len(txt), cell(h)))
        w("")
    # 6) data
    w("## 6. godot_data (üretilir: `tools/export_json.py`)")
    w("")
    w("| Dosya | Bayt | Yapı |")
    w("|---|---|---|")
    if os.path.isdir(DATA):
        for dp, dn, fn in os.walk(DATA):
            dn.sort()
            for nm in sorted(fn):
                p = os.path.join(dp, nm)
                shape = ""
                if nm.endswith(".json"):
                    try:
                        d = json.loads(read(p))
                        if isinstance(d, list):
                            shape = "liste, %d kayıt" % len(d)
                        elif isinstance(d, dict):
                            ks = list(d.keys())
                            shape = "nesne, %d anahtar: %s%s" % (len(ks), ", ".join(ks[:6]), ", …" if len(ks) > 6 else "")
                    except ValueError:
                        shape = "GEÇERSİZ JSON"
                        ERRORS.append("%s: gecersiz JSON" % rel(p))
                elif nm.endswith(".csv"):
                    shape = "CSV, %d satır (başlık dahil)" % len(read(p).splitlines())
                elif nm.endswith(".md"):
                    shape = "açıklama"
                else:
                    continue
                w("| `%s` | %d | %s |" % (rel(p), os.path.getsize(p), cell(shape)))
    w("")
    return "\n".join(L) + "\n"


def main():
    args = set(sys.argv[1:])
    text = render()
    if "--check" in args:
        cur = read(OUT) if os.path.exists(OUT) else ""
        stale = cur != text
        for e in ERRORS:
            print("HATA:", e)
        if stale:
            print("HATA: docs/CODE_MAP.md guncel degil -> python3 tools/build_map.py")
        if stale or ERRORS:
            raise SystemExit(1)
        print("CODE_MAP guncel, referanslar cozuldu.")
        return
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    old = read(OUT) if os.path.exists(OUT) else None
    if old != text:
        with open(OUT, "w", encoding="utf-8") as f:
            f.write(text)
    if "--quiet" in args:
        if ERRORS:
            sys.stderr.write("build_map: harita yazildi ama sorun var:\n" + "\n".join("  - " + e for e in ERRORS) + "\n")
            raise SystemExit(2)
        return
    print("yazildi: %s (%d satir)%s" % (rel(OUT), text.count("\n"), "" if old != text else " — degisiklik yok"))
    for e in ERRORS:
        print("HATA:", e)
    if ERRORS:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
