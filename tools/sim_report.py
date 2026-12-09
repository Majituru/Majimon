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
import playtest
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
                         idle_max=prof.log[-1]["idle_max"],
                         hours_after_crown=round((prof.time - t0) / 3600, 2)))
        if prof.log[-1]["end"] >= content.PARAMS["endless_last_floor"] and prof.log[-1]["reason"] == "cap":
            break   # F999 Final Boss kesildi
    final = rows[-1]["end"] >= content.PARAMS["endless_last_floor"] and rows[-1]["reason"] == "cap"
    return dict(runs=len(rows), best_floor=max(r["end"] for r in rows), final_boss_killed=final,
                hours_to_best=rows[-1]["hours_after_crown"],
                ascension=prof.asc, eternal_power=prof.eternal, rc_earned=prof.rc_earned,
                run_minutes_median=sorted(r["minutes"] for r in rows)[len(rows) // 2],
                run_minutes_max=max(r["minutes"] for r in rows), idle_max_s=max(r["idle_max"] for r in rows),
                reclimb_minutes_median=statistics.median([r["reclimb_min"] for r in rows if r["reclimb_min"] is not None] or [0]),
                all_runs=rows)


CLIMB_BANDS = [(1, 50), (51, 100), (101, 150), (151, 200)]
PLAYTEST_SEEDS = 3


def playtest_rows(pool):
    """Oyuncu tipi testi (playtest.py): her Node alim aliskanligi icin ozet satir."""
    jobs = [(p, sd) for p in sim.NODE_POLICIES for sd in range(1, PLAYTEST_SEEDS + 1)]
    res = pool.map(playtest.play, jobs)
    rows = []
    for p in sim.NODE_POLICIES:
        rs = [r for r in res if r["policy"] == p]
        mean = lambda k: (round(statistics.mean([r[k] for r in rs if r[k] is not None]), 2)
                          if any(r[k] is not None for r in rs) else None)
        worst = max(rs, key=lambda r: r["stuck_h"])
        rows.append(dict(policy=p, seeds=len(rs), boss10_min=mean("boss10_min"), act1_h=mean("act1_h"), act1_runs=mean("act1_runs"),
                         crown_h=mean("crown_h"), crown_n=sum(1 for r in rs if r["crown"]), runs=mean("runs"),
                         end_rb=max(r["best_rb"] for r in rs), end_floor=max(r["best_floor"] for r in rs if r["best_rb"] == max(x["best_rb"] for x in rs)),
                         stuck_runs=worst["stuck_runs"], stuck_h=round(worst["stuck_h"], 1), stuck_floor=worst["stuck_floor"],
                         stuck_rb=worst["stuck_rb"], zero_node_pct=mean("zero_node_pct"), idle_n=mean("idle_n"),
                         run_min_median=mean("run_min_median"), run_min_max=round(max(r["run_min_max"] for r in rs), 1)))
    return rows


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
        ptest = playtest_rows(p)
    seeds = {}
    for seed, out, rr, log in res:
        seeds[seed] = dict(summary=out, boss_runs=rr, log=log)
    agg = {}
    for k in ("act1_h", "f200_h", "runs", "zero_node_pct", "run_len_min_median", "floors_per_run_median",
              "normal_boss_runs_mean", "normal_boss_runs_max", "reclimb_min_median", "first_run_s", "first_boss_min",
              "first_boss_run", "act1_runs", "exhausted_pct", "act1_run_len_min_median", "act1_normal_boss_runs_mean",
              "run_len_min_max", "run_len_min_max_act1", "idle_max_s", "idle_over_n"):
        vals = [s["summary"][k] for s in seeds.values() if s["summary"][k] is not None]
        agg[k] = dict(min=min(vals), max=max(vals), mean=round(statistics.mean(vals), 2))
    mile = [x for s in seeds.values() for x in s["summary"]["milestone_runs"]]
    agg["milestone_runs"] = dict(min=min(mile), max=max(mile), mean=round(statistics.mean(mile), 2))
    out = dict(version=content.VERSION, seeds=SEEDS, aggregate=agg, per_seed=seeds, endless_probe=endless,
               climb=climb_stats(seeds), playtest=ptest, targets=content.TARGETS)
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "sim_results.json")
    json.dump(out, open(path, "w"), indent=1, default=str)
    print(json.dumps(agg, indent=1))
    print("endless:", {k: v for k, v in endless.items() if k != "all_runs"})
    for r in out["climb"]:
        print(r)
    for r in ptest:
        print(r)
    print("written", path)
