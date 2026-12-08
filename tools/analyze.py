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
    deaths = [r for r in log if r["reason"] not in ("gate", "crown")]
    out["zero_node_deaths"] = sum(1 for r in deaths if r["nodes"] == 0)
    out["zero_node_pct"] = round(100 * out["zero_node_deaths"] / max(1, len(deaths)), 1)
    out["run_len_min_median"] = round(statistics.median(r["t"] for r in log) / 60, 1)
    out["floors_per_run_median"] = statistics.median((r["end"] - r["start"] + 1) for r in log)
    rc = [r["reclimb_s"] for r in log if r.get("reclimb_s")]
    out["reclimb_min_median"] = round(statistics.median(rc) / 60, 1) if rc else 0.0   # Momentum Climb: Rekor Boss ustune cikis
    rr = region_report(prof)
    normal = [r["runs"] for r in rr if r["boss"] % 50 != 0]
    mile = [r["runs"] for r in rr if r["boss"] % 50 == 0]
    out["normal_boss_runs_mean"] = round(statistics.mean(normal), 2) if normal else None
    out["normal_boss_runs_max"] = max(normal) if normal else None
    out["normal_boss_over3"] = sum(1 for x in normal if x > 3)
    out["milestone_runs"] = mile
    cyc = {}
    for r in log:
        cyc.setdefault(r["rb"], []).append(r)
    out["cycle_hours"] = {k: round((v[-1]["total_h"] - (cyc[k - 1][-1]["total_h"] if k - 1 in cyc else 0)), 2) for k, v in cyc.items()}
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
