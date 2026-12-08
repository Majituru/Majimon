# -*- coding: utf-8 -*-
"""
Dondurulmus dengenin simulasyon raporu -> tools/sim_results.json
(build_excel.py 'Simulasyon' sayfasi ve build_gdd.py pacing tablosu bunu okur.)

Kullanim:  python sim_report.py            (tohumlar 1..6, paralel)
"""
import sys, os, json, statistics
from multiprocessing import Pool
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import content
import sim
import analyze
from content import PARAMS as P

SEEDS = [1, 2, 3, 4, 5, 6]
ENDLESS_EXTRA_H = 40.0


def one(seed):
    prof = sim.simulate(seed=seed, max_hours=40)
    out, rr = analyze.summary(prof)
    log = [dict(run=r["run"], rb=r["rb"], start=r["start"], end=r["end"], reason=r["reason"],
                minutes=round(r["t"] / 60, 1), nodes=r["nodes"], total_h=r["total_h"], cards=r["cards"],
                record_boss=r["record_boss"], blitz_floors=r["blitz_floors"], blitz_s=r["blitz_s"],
                blitz_off=r["blitz_off"], bosses_passed=r["bosses_passed"], reclimb_s=r["reclimb_s"])
           for r in prof.log]
    return seed, out, rr, log


def endless_probe(seed=1):
    """F200 sonrasi: Crown alindiktan sonra ENDLESS_EXTRA_H saat daha oyna; ulasilan kat ve RC."""
    prof = sim.simulate(seed=seed, max_hours=40)
    t0 = prof.time
    import random
    rng = random.Random(seed + 100)
    rows = []
    while prof.time < t0 + ENDLESS_EXTRA_H * 3600:
        run = sim.do_run(prof, rng)
        rows.append(dict(start=prof.log[-1]["start"], end=prof.log[-1]["end"], reason=prof.log[-1]["reason"],
                         minutes=round(prof.log[-1]["t"] / 60, 1), record_boss=prof.log[-1]["record_boss"],
                         reclimb_min=None if prof.log[-1]["reclimb_s"] is None else round(prof.log[-1]["reclimb_s"] / 60, 1),
                         ascension=prof.asc, eternal=prof.eternal, rc_earned=prof.rc_earned,
                         hours_after_crown=round((prof.time - t0) / 3600, 2)))
        if prof.log[-1]["end"] >= content.PARAMS["endless_last_floor"] and prof.log[-1]["reason"] == "cap":
            break   # F999 Final Boss kesildi
    final = rows[-1]["end"] >= content.PARAMS["endless_last_floor"] and rows[-1]["reason"] == "cap"
    return dict(runs=len(rows), best_floor=max(r["end"] for r in rows), final_boss_killed=final,
                hours_to_best=rows[-1]["hours_after_crown"],
                ascension=prof.asc, eternal_power=prof.eternal, rc_earned=prof.rc_earned,
                run_minutes_median=sorted(r["minutes"] for r in rows)[len(rows) // 2],
                reclimb_minutes_median=statistics.median([r["reclimb_min"] for r in rows if r["reclimb_min"] is not None] or [0]),
                all_runs=rows)


CLIMB_BANDS = [(1, 50), (51, 100), (101, 150), (151, 200)]


def climb_stats(seeds):
    """Momentum Climb: Rekor Boss bandina gore yeniden tirmanis (Rekor Boss'un ustune cikis) suresi ve Blitz payi.
    Kullanici kurali: her run F1'den baslar; gecilmis katlar hizli gecilmeli (GDD §2.4)."""
    rows = []
    for lo, hi in CLIMB_BANDS:
        runs = [r for s in seeds.values() for r in s["log"] if lo <= r["record_boss"] <= hi]
        done = [r for r in runs if r["reclimb_s"] is not None]
        if not runs:
            continue
        rows.append(dict(band="F%d–F%d" % (lo, hi), runs=len(runs),
                         reclimb_min_median=round(statistics.median([r["reclimb_s"] for r in done]) / 60, 1) if done else None,
                         reclimb_min_max=round(max(r["reclimb_s"] for r in done) / 60, 1) if done else None,
                         blitz_floors_median=statistics.median([r["blitz_floors"] for r in runs]),
                         blitz_s_per_floor=round(sum(r["blitz_s"] for r in runs) / max(1, sum(r["blitz_floors"] for r in runs)), 2),
                         guard_pct=round(100.0 * sum(1 for r in runs if r["blitz_off"]) / len(runs), 1),
                         passed_median=statistics.median([r["bosses_passed"] for r in runs]),
                         reached_pct=round(100.0 * len(done) / len(runs), 1)))
    return rows


if __name__ == "__main__":
    with Pool(len(SEEDS) + 1) as p:
        fut_end = p.apply_async(endless_probe, (1,))
        res = p.map(one, SEEDS)
        endless = fut_end.get()
    seeds = {}
    for seed, out, rr, log in res:
        seeds[seed] = dict(summary=out, boss_runs=rr, log=log)
    agg = {}
    for k in ("act1_h", "f200_h", "runs", "zero_node_pct", "run_len_min_median", "floors_per_run_median",
              "normal_boss_runs_mean", "normal_boss_runs_max", "normal_boss_over3", "reclimb_min_median"):
        vals = [s["summary"][k] for s in seeds.values() if s["summary"][k] is not None]
        agg[k] = dict(min=min(vals), max=max(vals), mean=round(statistics.mean(vals), 2))
    mile = [x for s in seeds.values() for x in s["summary"]["milestone_runs"]]
    agg["milestone_runs"] = dict(min=min(mile), max=max(mile), mean=round(statistics.mean(mile), 2))
    out = dict(version=content.VERSION, seeds=SEEDS, aggregate=agg, per_seed=seeds, endless_probe=endless,
               climb=climb_stats(seeds), targets=content.TARGETS)
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "sim_results.json")
    json.dump(out, open(path, "w"), indent=1, default=str)
    print(json.dumps(agg, indent=1))
    print("endless:", {k: v for k, v in endless.items() if k != "all_runs"})
    for r in out["climb"]:
        print(r)
    print("written", path)
