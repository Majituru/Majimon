"""Ses hatti (GDD 13.3, TECHNICAL 4.22): tools/audio.json tarifleri -> PixelLab -> tools/audio_raw/ -> game/audio/.

  python3 audio_import.py make [sfx|music] [ANAHTAR ...]  # eksik uretimleri baslatir (hak harcar; kimlikler audio_manifest.json'a)
  python3 audio_import.py fetch                           # biten uretimlerin ham dosyalarini indirir (hak harcamaz)
  python3 audio_import.py pick [ANAHTAR ...]              # muzik: iki denemeden birini olcuyle secer, loop uretimini baslatir (4 hak)
  python3 audio_import.py process                         # ham -> game/audio/sfx/*.wav, game/audio/music/*.mp3 + index.json (hak harcamaz)
  python3 audio_import.py report                          # olcum tablosu (sure, tepe, yukseklik, sessizlik)
  python3 audio_import.py redo ANAHTAR ...                # bir sesin kaydini siler (sonraki make yeniden uretir)

Ham dosyalar saklanir: islem (kirpma, normallestirme, dongu kesimi) hak harcamadan yeniden yapilabilir.
Ses islemleri yerelde yapilir (numpy; MP3 cozme icin macOS afconvert). PixelLab anahtari yalnizca ~/.claude.json'dan okunur.
"""
import json
import os
import re
import struct
import subprocess
import sys
import tempfile
import time
import wave

import numpy as np

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from art_import import mcp_call   # noqa: E402  (PixelLab MCP cagrisi; anahtar ~/.claude.json)

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
RECIPE = os.path.join(ROOT, "tools", "audio.json")
MANIFEST = os.path.join(ROOT, "tools", "audio_manifest.json")
RAW = os.path.join(ROOT, "tools", "audio_raw")
OUT = os.path.join(ROOT, "game", "audio")
UUID = r"[0-9a-f]{8}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{4}-[0-9a-f]{12}"

SFX_TARGET_DB = -14.0     # en yuksek 100 ms penceresinin RMS'i (kisa seslerin algilanan yuksekligi)
SFX_PEAK_DB = -1.0        # tepe siniri
MUSIC_TARGET_DB = -20.0   # muzigin ortalama RMS hedefi (oyunda ayrica tarifteki db eklenir)


def load_recipe():
    return json.load(open(RECIPE))


def load_manifest():
    if os.path.exists(MANIFEST):
        return json.load(open(MANIFEST))
    return {"sfx": {}, "music": {}}


def save_manifest(m):
    with open(MANIFEST, "w") as f:
        json.dump(m, f, indent=1, sort_keys=True)
        f.write("\n")


def field(text, name):
    """'name: value' satirinin degeri (yoksa None)."""
    m = re.search(r"^\s*%s:\s*(.+?)\s*$" % re.escape(name), text, re.M)
    return m.group(1) if m else None


# ---------------------------------------------------------------------------
# make / pick: PixelLab uretimleri
# ---------------------------------------------------------------------------
def _create(tool, args, tries=40):
    """Uretim baslatir; ayni anda calisan is siniri doluysa bir is bitene dek bekleyip yeniden dener."""
    for _ in range(tries):
        try:
            t = mcp_call(tool, args)
        except RuntimeError as err:
            t = str(err)
        if re.search(UUID, t) and "refused" not in t.lower():
            return t
        if "limit" in t.lower() or "concurrent" in t.lower() or "running" in t.lower():
            try:
                mcp_call("wait_for_jobs", {"timeout_seconds": 50})
            except RuntimeError:
                time.sleep(20)
            continue
        return t
    return t


def make(kind=None, keys=()):
    r, m = load_recipe(), load_manifest()
    if kind in (None, "sfx"):
        for k, v in r["sfx"].items():
            if keys and k not in keys or m["sfx"].get(k, {}).get("id"):
                continue
            t = _create("create_sound_effect", {"prompt": r["prefix_sfx"] + v["prompt"], "seconds": v["seconds"],
                                                "name": "majimon_sfx_" + k})
            sid = field(t, "sound_effect_id")
            if not sid:
                print("HATA", k, t[:300])
                continue
            m["sfx"][k] = {"id": sid}
            save_manifest(m)
            print("sfx", k, sid)
            time.sleep(0.3)
    if kind in (None, "music"):
        for k, v in r["music"].items():
            if keys and k not in keys or m["music"].get(k, {}).get("takes"):
                continue
            t = _create("create_music", {"style": r["prefix_music"] + v["style"] + r["mix_music"], "bpm": v["bpm"],
                                          "length_s": v["length_s"], "exclude": r["exclude_music"], "instrumental": True,
                                          "name": "majimon_music_" + k})
            ids = list(dict.fromkeys(re.findall(UUID, t)))
            if not ids:
                print("HATA", k, t[:400])
                continue
            m["music"][k] = {"takes": ids}
            save_manifest(m)
            print("music", k, ids)
            print(t)
            time.sleep(0.5)


def pick(keys=()):
    """Muzik: indirilmis iki denemeden olcuyle birini secer ve onun dongu uretimini baslatir."""
    r, m = load_recipe(), load_manifest()
    for k, e in m["music"].items():
        if keys and k not in keys or e.get("loop_job") or e.get("loops"):
            continue
        files = e.get("files", {})
        if len(files) < len(e.get("takes", [])) or not files:
            print("bekliyor (indirilmedi):", k)
            continue
        scored = []
        for sid, path in files.items():
            a = analyze(os.path.join(ROOT, path))
            target = r["music"][k]["length_s"]
            score = abs(a["dur"] - target) / target + a["gap_s"] * 0.5 + a["swing_db"] * 0.05 + (1.0 if a["peak_db"] > -0.1 else 0)
            scored.append((score, sid, a))
        scored.sort()
        best = scored[0][1]
        t = _create("make_music_loop", {"song_id": best})
        ids = [x for x in dict.fromkeys(re.findall(UUID, t)) if x != best]
        e["chosen"] = best
        e["pick_scores"] = {sid: round(s, 3) for s, sid, _ in scored}
        e["loops"] = ids
        save_manifest(m)
        print("loop", k, best, "->", ids)
        print(t)


# ---------------------------------------------------------------------------
# fetch: indirilecek baglantilar (CDN) ve ham dosyalar
# ---------------------------------------------------------------------------
def _download(url, path):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    tmp = path + ".part"
    subprocess.run(["curl", "-sSL", "--fail", "-o", tmp, url], check=True)
    os.replace(tmp, path)


def fetch():
    m = load_manifest()
    waiting = 0
    for k, e in m["sfx"].items():
        if e.get("file") and os.path.exists(os.path.join(ROOT, e["file"])) or not e.get("id"):
            continue
        t = mcp_call("get_sound_effect", {"sound_effect_id": e["id"]})
        url = field(t, "audio")
        if not url or not url.startswith("http"):
            waiting += 1
            st = field(t, "status")
            if st == "failed":   # not charged; make asks again
                print("sfx", k, "basarisiz, yeniden uretilecek:", (field(t, "error") or "")[:80])
                m.setdefault("failed", {}).setdefault(k, []).append(e["id"])
                e["id"] = None
                save_manifest(m)
            elif st and st not in ("running", "queued", "pending", "processing"):
                print("sfx", k, "durum:", st)
            continue
        rel = os.path.join("tools", "audio_raw", "sfx", "%s__%s.wav" % (k, e["id"][:8]))
        _download(url, os.path.join(ROOT, rel))
        e["file"] = rel
        save_manifest(m)
        print("indirildi sfx", k)
    for k, e in m["music"].items():
        for group in ("takes", "loops"):
            for sid in e.get(group, []):
                store = e.setdefault("files" if group == "takes" else "loop_files", {})
                if sid in store and os.path.exists(os.path.join(ROOT, store[sid])):
                    continue
                t = mcp_call("get_music", {"song_id": sid})
                url = field(t, "audio")
                if not url or not url.startswith("http"):
                    waiting += 1
                    continue
                rel = os.path.join("tools", "audio_raw", "music", "%s__%s__%s.mp3" % (k, group[:-1], sid[:8]))
                _download(url, os.path.join(ROOT, rel))
                store[sid] = rel
                if group == "loops":
                    ls, le = _loop_points(t)
                    e.setdefault("loop_points", {})[sid] = [ls, le]
                    if ls is None:
                        print("UYARI loop noktasi okunamadi:", k, sid)
                        print(t)
                save_manifest(m)
                print("indirildi music", k, group, sid[:8])
    print("bekleyen:", waiting)


def _loop_points(text):
    """get_music metninden dongu baslangici ve sonu (sn)."""
    ls = le = None
    for line in text.splitlines():
        low = line.lower()
        nums = re.findall(r"(\d+(?:\.\d+)?)\s*s\b", line)
        if "loop_start" in low or "loop start" in low:
            v = re.findall(r"(\d+(?:\.\d+)?)", line.split(":", 1)[-1])
            ls = float(v[0]) if v else ls
        if "loop_end" in low or "loop end" in low:
            v = re.findall(r"(\d+(?:\.\d+)?)", line.split(":", 1)[-1])
            le = float(v[0]) if v else le
        m = re.search(r"plays to\s*(\d+(?:\.\d+)?)\s*s.*?back to\s*(\d+(?:\.\d+)?)\s*s", low)
        if m:   # "loop: plays to <end> s, then jumps back to <start> s"
            le, ls = float(m.group(1)), float(m.group(2))
        elif ls is None and le is None and low.strip().startswith("loop:") and len(nums) >= 2:
            ls, le = float(nums[0]), float(nums[1])
    return ls, le


# ---------------------------------------------------------------------------
# Olcum ve isleme (yerel)
# ---------------------------------------------------------------------------
def read_wav(path):
    with wave.open(path) as w:
        sr, ch, sw, n = w.getframerate(), w.getnchannels(), w.getsampwidth(), w.getnframes()
        raw = w.readframes(n)
    if sw == 2:
        a = np.frombuffer(raw, "<i2").astype(np.float64) / 32768.0
    elif sw == 3:
        b = np.frombuffer(raw, np.uint8).reshape(-1, 3)
        a = ((b[:, 0].astype(np.int32) | (b[:, 1].astype(np.int32) << 8) | (b[:, 2].astype(np.int32) << 16)) << 8 >> 8) / 8388608.0
    elif sw == 4:
        a = np.frombuffer(raw, "<i4").astype(np.float64) / 2147483648.0
    else:
        raise ValueError("desteklenmeyen ornek genisligi %d" % sw)
    return a.reshape(-1, ch), sr


def decode(path):
    """WAV ya da MP3 -> (ornekler [n, kanal], ornekleme hizi). MP3 macOS afconvert ile gecici WAV'a cozulur."""
    if path.endswith(".wav"):
        return read_wav(path)
    with tempfile.TemporaryDirectory() as d:
        out = os.path.join(d, "x.wav")
        subprocess.run(["afconvert", "-f", "WAVE", "-d", "LEI16", path, out], check=True, capture_output=True)
        return read_wav(out)


def db(x):
    return 20.0 * np.log10(max(float(x), 1e-9))


def analyze(path):
    a, sr = decode(path)
    mono = a.mean(axis=1)
    peak = np.abs(mono).max() if len(mono) else 0.0
    win = max(1, int(sr * 0.1))
    n = len(mono) // win
    rms = np.sqrt((mono[: n * win].reshape(n, win) ** 2).mean(axis=1)) if n else np.zeros(1)
    loud = rms[rms > 10 ** (-50 / 20)]
    gap = 0.0   # en uzun sessiz bolum (bastan ve sondan sonra)
    run = 0
    for v in rms:
        run = run + 1 if v < 10 ** (-45 / 20) else 0
        gap = max(gap, run * 0.1)
    secs = rms.reshape(-1) if len(rms) else rms
    sec_rms = [db(np.sqrt((mono[i: i + sr] ** 2).mean())) for i in range(0, max(1, len(mono) - sr), sr)]
    return dict(dur=len(mono) / sr, sr=sr, ch=a.shape[1], peak_db=db(peak), rms_db=db(np.sqrt((loud ** 2).mean())) if len(loud) else -99.0,
                max100_db=db(secs.max()) if len(secs) else -99.0, gap_s=gap,
                swing_db=float(np.std(sec_rms)) if len(sec_rms) > 2 else 0.0)


def write_wav(path, mono, sr):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    pcm = np.clip(np.round(mono * 32767.0), -32768, 32767).astype("<i2")
    with wave.open(path, "wb") as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(sr)
        w.writeframes(pcm.tobytes())


def process_sfx(src, dst, max_s):
    a, sr = decode(src)
    mono = a.mean(axis=1)
    peak = np.abs(mono).max()
    if peak <= 1e-6:
        raise ValueError("sessiz dosya: " + src)
    on = np.nonzero(np.abs(mono) > peak * 10 ** (-40 / 20))[0]
    start = max(0, int(on[0]) - int(sr * 0.002))
    tail = np.nonzero(np.abs(mono) > peak * 10 ** (-50 / 20))[0]
    end = min(len(mono), int(tail[-1]) + int(sr * 0.01), start + int(sr * max_s))
    x = mono[start:end].copy()
    fi = min(len(x), int(sr * 0.003))
    x[:fi] *= np.linspace(0.0, 1.0, fi)
    fo = min(len(x), int(sr * 0.04))
    x[len(x) - fo:] *= np.linspace(1.0, 0.0, fo) ** 2
    win = max(1, int(sr * 0.1))
    loud = max((np.sqrt((x[i: i + win] ** 2).mean()) for i in range(0, max(1, len(x) - win + 1), max(1, win // 4))), default=0.0)
    gain = 10 ** ((SFX_TARGET_DB - db(loud)) / 20)
    x *= gain
    pk = np.abs(x).max()
    lim = 10 ** (SFX_PEAK_DB / 20)
    if pk > lim:
        x *= lim / pk
    write_wav(dst, x, sr)
    return len(x) / sr, db(np.abs(x).max())


# --- MP3 cerceveleri: dongu sonunda kesme (ornek hassasiyetinde, LAME padding ile) ---
_BR = {1: [0, 32, 40, 48, 56, 64, 80, 96, 112, 128, 160, 192, 224, 256, 320],
       2: [0, 8, 16, 24, 32, 40, 48, 56, 64, 80, 96, 112, 128, 144, 160]}
_SR = {3: [44100, 48000, 32000], 2: [22050, 24000, 16000], 0: [11025, 12000, 8000]}


def _frames(buf):
    """MP3 (Layer III) cercevelerinin [(konum, uzunluk)] listesi ve ornekleme hizi."""
    i = 0
    if buf[:3] == b"ID3":
        size = (buf[6] << 21) | (buf[7] << 14) | (buf[8] << 7) | buf[9]
        i = 10 + size
    out, sr = [], None
    while i + 4 <= len(buf):
        h = struct.unpack(">I", buf[i:i + 4])[0]
        if (h >> 21) & 0x7FF != 0x7FF:
            i += 1
            continue
        ver = (h >> 19) & 3
        layer = (h >> 17) & 3
        bri = (h >> 12) & 15
        sri = (h >> 10) & 3
        pad = (h >> 9) & 1
        if ver == 1 or layer != 1 or bri in (0, 15) or sri == 3:
            i += 1
            continue
        rate = _SR[ver][sri]
        br = _BR[1 if ver == 3 else 2][bri] * 1000
        length = (144 if ver == 3 else 72) * br // rate + pad
        out.append((i, length))
        sr = rate
        i += length
    return out, sr


def trim_mp3_loop(src, dst, loop_end):
    """MP3'u loop_end'de keser: o ornegi iceren cerceveye kadar tutar, fazlasini LAME basligindaki son dolguya yazar
    (cozucu onu atar). Xing/Info basligindaki cerceve ve bayt sayilari guncellenir."""
    buf = bytearray(open(src, "rb").read())
    frames, sr = _frames(buf)
    if not frames:
        raise ValueError("MP3 cercevesi yok: " + src)
    first_off, first_len = frames[0]
    head = bytes(buf[first_off:first_off + first_len])
    xi = max(head.find(b"Xing"), head.find(b"Info"))
    delay = 0
    audio_frames = frames
    if xi >= 0:
        audio_frames = frames[1:]
        li = xi + 120
        if head[li:li + 4] == b"LAME" or head[li:li + 4] == b"Lavc" or head[li:li + 4] == b"Lavf":
            d = head[li + 21:li + 24]
            delay = (d[0] << 4) | (d[1] >> 4)
    want = int(round(loop_end * sr)) + delay + 529   # 529: cozucu gecikmesi (LAME/minimp3 kurali)
    keep = min(len(audio_frames), (want + 1151) // 1152)
    pad_samples = keep * 1152 - want
    last_off, last_len = audio_frames[keep - 1]
    end_byte = last_off + last_len
    out = bytearray(buf[:end_byte])
    if xi >= 0:
        flags = struct.unpack(">I", out[first_off + xi + 4:first_off + xi + 8])[0]
        p = first_off + xi + 8
        if flags & 1:
            out[p:p + 4] = struct.pack(">I", keep)
            p += 4
        if flags & 2:
            out[p:p + 4] = struct.pack(">I", len(out) - first_off)
        li = first_off + xi + 120
        if out[li:li + 4] in (b"LAME", b"Lavc", b"Lavf"):
            pad = max(0, min(4095, pad_samples))
            out[li + 22] = (out[li + 22] & 0xF0) | ((pad >> 8) & 0x0F)
            out[li + 23] = pad & 0xFF
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    open(dst, "wb").write(bytes(out))
    return keep, pad_samples, sr


def process():
    r, m = load_recipe(), load_manifest()
    index = {"sfx": {}, "music": {}, "region_music": r["region_music"], "screen_music": r["screen_music"],
             "boss_music": r["boss_music"], "mixer": r["mixer"]}
    for k, v in r["sfx"].items():
        e = m["sfx"].get(k, {})
        if not e.get("file"):
            print("eksik sfx:", k)
            continue
        dst = os.path.join(OUT, "sfx", k + ".wav")
        dur, pk = process_sfx(os.path.join(ROOT, e["file"]), dst, v["max_s"])
        index["sfx"][k] = {"file": "res://audio/sfx/%s.wav" % k, "db": v["db"], "voices": v["voices"], "cooldown": v["cooldown"],
                           "pitch": v["pitch"], "prio": v["prio"], "duck": v["duck"], "len": round(dur, 3)}
    for k, v in r["music"].items():
        e = m["music"].get(k, {})
        lf = e.get("loop_files", {})
        lp = e.get("loop_points", {})
        cand = [(sid, path) for sid, path in lf.items() if lp.get(sid) and lp[sid][0] is not None]
        if not cand:
            print("eksik muzik (dongu yok):", k)
            continue
        best = None
        for sid, path in cand:
            seam = seam_score(os.path.join(ROOT, path), lp[sid][0], lp[sid][1])
            if best is None or seam < best[0]:
                best = (seam, sid, path)
        seam, sid, path = best
        e["loop_chosen"] = sid
        ls, le = lp[sid]
        dst = os.path.join(OUT, "music", k + ".mp3")
        trim_mp3_loop(os.path.join(ROOT, path), dst, le)
        a = analyze(dst)
        gain = max(-12.0, min(12.0, MUSIC_TARGET_DB - a["rms_db"]))
        index["music"][k] = {"file": "res://audio/music/%s.mp3" % k, "loop_start": round(ls, 3), "loop_end": round(le, 3),
                             "gain_db": round(gain + v["db"], 2), "len": round(a["dur"], 2), "seam": round(seam, 3)}
    save_manifest(m)
    os.makedirs(OUT, exist_ok=True)
    with open(os.path.join(OUT, "index.json"), "w") as f:
        json.dump(index, f, indent=1)
        f.write("\n")
    print("yazildi: game/audio (%d sfx, %d muzik)" % (len(index["sfx"]), len(index["music"])))


def seam_score(path, ls, le):
    """Dongu dikisinin purussuzlugu: loop_end oncesi ve loop_start sonrasi 0,3 sn'nin RMS farki (dB) + spektrum farki."""
    a, sr = decode(path)
    mono = a.mean(axis=1)
    n = int(sr * 0.3)
    e0, s0 = int(le * sr), int(ls * sr)
    if e0 - n < 0 or s0 + n > len(mono) or e0 > len(mono):
        return 99.0
    pre, post = mono[e0 - n:e0], mono[s0:s0 + n]
    rd = abs(db(np.sqrt((pre ** 2).mean())) - db(np.sqrt((post ** 2).mean())))
    fa, fb = np.abs(np.fft.rfft(pre)), np.abs(np.fft.rfft(post))
    sd = float(np.abs(np.log1p(fa) - np.log1p(fb)).mean())
    return rd * 0.2 + sd


def report():
    m = load_manifest()
    print("%-14s %6s %8s %8s %8s %6s" % ("ses", "sure", "tepe", "rms", "max100", "bosluk"))
    for k, e in sorted(m["sfx"].items()):
        if e.get("file"):
            a = analyze(os.path.join(ROOT, e["file"]))
            print("%-14s %6.2f %8.1f %8.1f %8.1f %6.1f" % (k, a["dur"], a["peak_db"], a["rms_db"], a["max100_db"], a["gap_s"]))
    for k, e in sorted(m["music"].items()):
        for sid, path in list(e.get("files", {}).items()) + list(e.get("loop_files", {}).items()):
            a = analyze(os.path.join(ROOT, path))
            print("%-14s %6.1f %8.1f %8.1f  salinim %.1f dB  bosluk %.1f  %s" % (k, a["dur"], a["peak_db"], a["rms_db"], a["swing_db"], a["gap_s"], os.path.basename(path)))


def redo(keys):
    m = load_manifest()
    for k in keys:
        for kind in ("sfx", "music"):
            m[kind].pop(k, None)
    save_manifest(m)


if __name__ == "__main__":
    cmd = sys.argv[1] if len(sys.argv) > 1 else ""
    rest = sys.argv[2:]
    if cmd == "make":
        kind = rest[0] if rest and rest[0] in ("sfx", "music") else None
        make(kind, tuple(rest[1:] if kind else rest))
    elif cmd == "fetch":
        fetch()
    elif cmd == "pick":
        pick(tuple(rest))
    elif cmd == "process":
        process()
    elif cmd == "report":
        report()
    elif cmd == "redo":
        redo(rest)
    else:
        print(__doc__)
