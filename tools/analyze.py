# -*- coding: utf-8 -*-
"""Simulasyon raporu: pacing hedeflerini kontrol eder. Kullanim: python analyze.py [seed ...]"""
import sys, os, statistics, json
sys.path.insert(0, os.path.dirname(__file__))
import sim
from content import TARGETS


def region_report(prof):
    """Her (rebirth, boss katı) icin: bolgeye ilk giristen boss kesimine kadar kac run (o bolgede biten run sayisi)."""
    rows = []
    log = prof.log
    for (rb, f), t in sorted(prof.boss_kill_time.items()):
        kill_run = prof.boss_kill_run[(rb, f)]  # 0-index profile.runs degeri (run baslamadan once)
        # o dongude, bu boss'tan once bu bolgede biten run'lar
        attempts = 0
        for r in log:
            if r["rb"] != rb:
                continue
            if r["run"] - 1 > kill_run:
                break
            end = r["end"] or 0
            if (f - 9 <= end <= f) or (r["run"] - 1 == kill_run):
                attempts += 1
        rows.append(dict(rb=rb, boss=f, runs=attempts, hours=round(t / 3600, 2)))
    return rows


def summary(prof, print_runs=False):
    log = prof.log
    out = {}
    act1_end = next((r["total_h"] for r in log if r["reason"] == "gate" and r["rb"] == 0), None)
    crown = next((r["total_h"] for r in log if r["reason"] == "crown"), None)
    out["act1_h"] = act1_end
    out["f200_h"] = crown
    out["runs"] = len(log)
    # Node alinamayan run: agacta alinacak NodeCoin seviyesi varken biten ve hic seviye alinamayan run
    deaths = [r for r in log if r["reason"] not in ("gate", "crown") and r["open_levels"] > 0]
    out["zero_node_deaths"] = sum(1 for r in deaths if r["nodes"] == 0)
    out["zero_node_pct"] = round(100 * out["zero_node_deaths"] / max(1, len(deaths)), 1)
    out["first_run_s"] = log[0]["t"]
    out["first_node_cost_runs"] = next((r["run"] for r in log if r["nodes"] > 0), None)
    b10 = prof.boss_kill_time.get((0, 10))
    out["first_boss_min"] = round(b10 / 60, 1) if b10 else None
    out["first_boss_run"] = prof.boss_kill_run.get((0, 10), -1) + 1
    act1 = [r for r in log if r["rb"] == 0]
    out["act1_runs"] = len(act1)
    out["exhausted_pct"] = round(100 * sum(1 for r in log if r["reason"] == "exhausted") / len(log), 1)
    out["act1_run_len_min_median"] = round(statistics.median(r["t"] for r in act1) / 60, 1)
    out["run_len_min_median"] = round(statistics.median(r["t"] for r in log) / 60, 1)
    out["run_len_min_max"] = round(max(r["t"] for r in log) / 60, 1)
    out["run_len_min_max_act1"] = round(max(r["t"] for r in log if r["rb"] == 0) / 60, 1)
    # kullanici kurali: run icinde uzun sure hicbir sey satin alinamayan donem olmamali
    out["idle_max_s"] = round(max(r["idle_max"] for r in log), 1)
    out["idle_over_n"] = sum(1 for r in log for g in r["idle_gaps"] if g[0] >= TARGETS["idle_seconds_max"])
    out["floors_per_run_median"] = statistics.median((r["end"] - r["start"] + 1) for r in log)
    rc = [r["reclimb_s"] for r in log if r.get("reclimb_s")]
    out["reclimb_min_median"] = round(statistics.median(rc) / 60, 1) if rc else 0.0   # Momentum Climb: Rekor Boss ustune cikis
    rr = region_report(prof)
    normal = [r["runs"] for r in rr if r["boss"] % 50 != 0]
    mile = [r["runs"] for r in rr if r["boss"] % 50 == 0]
    a1n = [r["runs"] for r in rr if r["boss"] % 50 != 0 and r["rb"] == 0]
    out["act1_normal_boss_runs_mean"] = round(statistics.mean(a1n), 2) if a1n else None
    out["normal_boss_runs_mean"] = round(statistics.mean(normal), 2) if normal else None
    out["normal_boss_runs_max"] = max(normal) if normal else None
    out["milestone_runs"] = mile
    cyc = {}
    for r in log:
        cyc.setdefault(r["rb"], []).append(r)
    # Act 2'de Rebirth basamaklari atlanabilir (R1 -> R3 ...): bir dongunun suresi, bir onceki DURULAN dongunun bitisinden olculur
    keys = sorted(cyc)
    ends = {k: (cyc[keys[i - 1]][-1]["total_h"] if i else 0) for i, k in enumerate(keys)}
    out["cycle_hours"] = {k: round(v[-1]["total_h"] - ends[k], 2) for k, v in cyc.items()}
    out["cycle_runs"] = {k: len(v) for k, v in cyc.items()}
    return out, rr


if __name__ == "__main__":
    seeds = [int(x) for x in sys.argv[1:]] or [1]
    for sd in seeds:
        prof = sim.simulate(seed=sd, max_hours=40)
        out, rr = summary(prof)
        print("=== seed", sd)
        for k, v in out.items():
            print(" ", k, v)
        if len(seeds) == 1:
            print(" region runs:", [(r["rb"], r["boss"], r["runs"]) for r in rr])
            for r in prof.log:
                print("   ", {k: (round(v, 1) if isinstance(v, float) else v) for k, v in r.items() if k != "nc"})
