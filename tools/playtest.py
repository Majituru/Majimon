# -*- coding: utf-8 -*-
"""
Oyuncu tipi testi ("tester" raporu): ayni oyunu farkli Node alim aliskanliklariyla oynatir ve nerede tikandigini olcer.

Kullanim:  python3 playtest.py [tohum sayisi=4] [politika ...]      (politikalar: sim.NODE_POLICIES)
           python3 playtest.py 4 planned random --runs               (--runs: ilk tohumun run dokumu)

Olctukleri (oyuncu tipi basina, tohum ortalamasi):
  ilk Boss / F50 / Act 1 / Crown suresi ve run sayisi (ulasilamadiysa "-" ve MAX_HOURS sonunda varilan kat),
  en uzun tikanma (rekor kat ilerlemeden gecen run ve saat; hangi katta),
  Node alinamayan run orani, run icinde ALIMSIZ gecen sureler (>= IDLE_S sn: adet, toplam, en uzun, hangi kat).
"""
import sys, os, statistics
from multiprocessing import Pool
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import sim

MAX_HOURS = 40.0
MAX_RUNS = 2500         # bu kadar run'da bitiremeyen oyuncu tipi takilmis sayilir (rapor suresini de sinirlar)
IDLE_S = 120.0          # kullanici kurali: oyuncu 2-3 dk boyunca hicbir sey satin almadan kalmamali


def play(args):
    """Bir (politika, tohum) oyununu oynatir ve olcumleri dondurur."""
    policy, seed = args
    prof = sim.simulate(seed=seed, max_hours=MAX_HOURS, policy=policy, max_runs=MAX_RUNS)
    log = prof.log
    out = dict(policy=policy, seed=seed, runs=len(log), hours=prof.time / 3600.0, crown=prof.crown,
               rebirths=prof.rebirths)
    b = prof.boss_kill_time
    out["boss10_min"] = b[(0, 10)] / 60.0 if (0, 10) in b else None
    out["boss10_run"] = prof.boss_kill_run.get((0, 10), -1) + 1 if (0, 10) in b else None
    out["boss50_h"] = b[(0, 50)] / 3600.0 if (0, 50) in b else None
    act1 = next((r for r in log if r["reason"] == "gate" and r["rb"] == 0), None)
    out["act1_h"] = act1["total_h"] if act1 else None
    out["act1_runs"] = act1["run"] if act1 else None
    crown = next((r for r in log if r["reason"] == "crown"), None)
    out["crown_h"] = crown["total_h"] if crown else None
    # sure siniri bir Rebirth'ten hemen sonra dolarsa yeni dongude run yoktur: son run'in kati yazilir
    out["best_floor"] = max((r["end"] for r in log if r["rb"] == prof.rebirths), default=log[-1]["end"] if log else 0)
    out["best_rb"] = prof.rebirths
    # tikanma: dongu icinde rekor kat ilerlemeden gecen ardisik run'lar
    best, streak, t0, worst = {}, 0, 0.0, (0, 0.0, 0, 0)
    prev_h = 0.0
    for r in log:
        k = r["rb"]
        if r["end"] > best.get(k, 0):
            best[k] = r["end"]
            streak, t0 = 0, r["total_h"]
        else:
            streak += 1
            if streak > worst[0]:
                worst = (streak, r["total_h"] - t0, best[k], k)
        prev_h = r["total_h"]
    out["stuck_runs"], out["stuck_h"], out["stuck_floor"], out["stuck_rb"] = worst
    deaths = [r for r in log if r["reason"] not in ("gate", "crown") and r["open_levels"] > 0]
    out["zero_node_pct"] = 100.0 * sum(1 for r in deaths if r["nodes"] == 0) / max(1, len(deaths))
    gaps = [(g, f, r["rb"], r["run"]) for r in log for g, f in r["idle_gaps"] if g >= IDLE_S]
    out["idle_n"] = len(gaps)
    out["idle_n_act1"] = sum(1 for g in gaps if g[2] == 0)
    out["idle_h"] = sum(g[0] for g in gaps) / 3600.0
    out["idle_max"] = max(gaps)[:3] if gaps else (0.0, 0, 0)
    out["run_min_median"] = statistics.median(r["t"] for r in log) / 60.0
    out["run_min_max"] = max(r["t"] for r in log) / 60.0
    out["log"] = log if seed == 1 else None
    return out


def avg(rows, key):
    """Ulasilan tohumlarin ortalamasi ve kac tohumun ulastigi."""
    vals = [r[key] for r in rows if r[key] is not None]
    return (statistics.mean(vals) if vals else None), len(vals)


def fmt(v, n, total, unit=""):
    if v is None:
        return "-"
    s = ("%.1f" % v) + unit
    return s if n == total else s + " (%d/%d)" % (n, total)


if __name__ == "__main__":
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    n_seeds = int(args[0]) if args and args[0].isdigit() else 4
    policies = [a for a in args if a in sim.NODE_POLICIES] or list(sim.NODE_POLICIES)
    jobs = [(p, s) for p in policies for s in range(1, n_seeds + 1)]
    with Pool(min(8, len(jobs))) as pool:
        res = pool.map(play, jobs)
    print("Oyuncu tipi testi: %d tohum, sure siniri %.0f saat, alimsiz sure esigi %.0f sn" % (n_seeds, MAX_HOURS, IDLE_S))
    for p in policies:
        rows = [r for r in res if r["policy"] == p]
        t = len(rows)
        print("\n== %s" % p)
        print("   ilk Boss: %s dk, run %s | F50: %s sa | Act 1: %s sa, %s run | Crown: %s sa" % (
            fmt(*avg(rows, "boss10_min"), t), fmt(*avg(rows, "boss10_run"), t), fmt(*avg(rows, "boss50_h"), t),
            fmt(*avg(rows, "act1_h"), t), fmt(*avg(rows, "act1_runs"), t), fmt(*avg(rows, "crown_h"), t)))
        print("   bitis: " + ", ".join("tohum %d: %s%.1f sa / %d run" % (
            r["seed"], "Crown " if r["crown"] else "R%d F%d, " % (r["best_rb"], r["best_floor"]), r["hours"], r["runs"]) for r in rows))
        print("   en uzun tikanma: " + ", ".join("%d run / %.1f sa (R%d F%d)" % (r["stuck_runs"], r["stuck_h"], r["stuck_rb"], r["stuck_floor"]) for r in rows))
        print("   Node alinamayan run: %%%.1f | run suresi medyan %.1f dk, en uzun %.0f dk" % (
            statistics.mean(r["zero_node_pct"] for r in rows), statistics.mean(r["run_min_median"] for r in rows),
            max(r["run_min_max"] for r in rows)))
        print("   run ici alimsiz >= %.0f sn: ort. %.1f kez (Act 1: %.1f), toplam %.2f sa; en uzun %s" % (
            IDLE_S, statistics.mean(r["idle_n"] for r in rows), statistics.mean(r["idle_n_act1"] for r in rows),
            statistics.mean(r["idle_h"] for r in rows),
            ", ".join("%.0f sn (F%d R%d)" % r["idle_max"] for r in rows)))
    if "--runs" in sys.argv:
        for p in policies:
            rows = [r for r in res if r["policy"] == p and r["log"]]
            print("\n-- %s, tohum 1 run dokumu" % p)
            for r in rows[0]["log"]:
                print("   run %3d R%d F%3d %-10s %5.1f dk  NC %-9.3g node %3d  alim %4d  alimsiz %5.0f sn (F%d)  toplam %.2f sa" % (
                    r["run"], r["rb"], r["end"], r["reason"], r["t"] / 60, r["nc"], r["nodes"], r["buys"], r["idle_max"],
                    r["idle_floor"], r["total_h"]))
