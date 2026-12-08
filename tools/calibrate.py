# -*- coding: utf-8 -*-
"""
Node seviyelerinin hedef katlarini (tf) GUC KATKISINA gore otomatik dagitir.

Fikir: "F katina kadar planlanan tum Node seviyeleri alinmis" bir oyuncunun F katindaki
gucu / ihtiyaci (S = tek hedef DPS / o kattaki On Sira HP'si) her katta ~S_TARGET olmalidir.
Boylece agac gucu kat kat duzgun dagilir; ne duvar ne kacak (runaway) olusur.

Cikti: content_levels.json -> {node_id: [tf_L1, tf_L2, ...]}
content.py bunu okuyup her seviyenin fiyatini node_cost_from_tf(tf_L) ile uretir.
"""
import sys, os, json
sys.path.insert(0, os.path.dirname(__file__))
import content
import sim
from content import NODES, NODE_BY_ID, PARAMS as P

S_TARGET = float(os.environ.get("S_TARGET", "3.0"))
ACT1_MAX_TF = 100


def mc_unlocks(prof, n_mc):
    """MC_PRIORITY sirasiyla, parent'i acik olanlari ac."""
    left = n_mc
    changed = True
    while changed and left > 0:
        changed = False
        for nid in sim.MC_PRIORITY:
            n = NODE_BY_ID[nid]
            if prof.lv(nid) == 0 and (not n["parent"] or prof.lv(n["parent"]) > 0):
                prof.nodes[nid] = 1
                left -= 1
                changed = True
                break


def surplus(prof, T, rebirths=0):
    prof.rebirths = rebirths
    run = sim.RunState(T)
    st = sim.build_stats(prof, run)
    mcm = st.mult("moncoin_pct") * sim.rebirth_mc_mult(prof)
    dens = int(st.a("wave_density"))
    coins = sum(sim.moncoin_base(F) * sim.floor_coin_units(dens, F) for F in range(1, T)) * mcm
    run.moncoin = coins
    sim.spend(prof, run, st, T)
    st = sim.build_stats(prof, run)
    pw = sim.compute_power(prof, run, st, T)
    dps = pw["mouse_st"] + pw["maj_st"]
    return dps / sim.hp_base(T), pw


def level_order(max_tf):
    """Mevcut NODE_TF'e gore (seviye fiyati / sim_w) sirali seviye listesi."""
    items = []
    for n in NODES:
        if n["currency"] != "nc" or n["id"] == "awakening":
            continue
        if n.get("tf") is None or n["tf"] > max_tf:
            continue
        for L in range(1, n["max_lv"] + 1):
            c = content.node_cost_from_tf(n["tf"]) * (n["r"] ** (L - 1))
            items.append((c / n["sim_w"], n["id"], L))
    items.sort()
    return [(nid, L) for _, nid, L in items]


def calibrate(verbose=True):
    order = level_order(ACT1_MAX_TF + 20)
    prof = sim.Profile()
    prof.nodes = {"awakening": 1}
    tfs = {}
    i = 0
    rows = []
    for T in range(1, ACT1_MAX_TF + 1):
        # MC: T'den onceki boss'lar (her 10 katta 1)
        base_nodes = dict(prof.nodes)
        while True:
            p2 = sim.Profile()
            p2.nodes = dict(prof.nodes)
            mc_unlocks(p2, (T - 1) // 10)
            S, pw = surplus(p2, T)
            nb = (T + 9) // 10 * 10           # bu bolgenin boss kati
            tgt = S_TARGET * (1.5 if nb % P["milestone_every"] == 0 else (1.2 if nb in (30, 40) else 1.0))
            if S >= tgt or i >= len(order) or T < 5:
                break
            nid, L = order[i]
            n = NODE_BY_ID[nid]
            if n["parent"] and prof.lv(n["parent"]) == 0 and NODE_BY_ID[n["parent"]]["currency"] == "mc":
                # MC parent'i henuz yoksa siradakini dene (kisa ileri bakis)
                j = i + 1
                while j < len(order) and NODE_BY_ID[order[j][0]]["parent"] and \
                        prof.lv(NODE_BY_ID[order[j][0]]["parent"]) == 0 and \
                        NODE_BY_ID[NODE_BY_ID[order[j][0]]["parent"]]["currency"] == "mc":
                    j += 1
                if j >= len(order):
                    break
                order.insert(i, order.pop(j))
                nid, L = order[i]
                n = NODE_BY_ID[nid]
            prof.nodes[nid] = L
            tfs.setdefault(nid, []).append(T)
            i += 1
        rows.append((T, round(S, 2), i))
    # kalan seviyeler: Act 1 sonu (agac %100 dolmasin diye 100'den sonra +1 kat arayla)
    T = ACT1_MAX_TF
    while i < len(order):
        nid, L = order[i]
        T += 1
        tfs.setdefault(nid, []).append(T)
        i += 1
    if verbose:
        for r in rows[::5]:
            print("T", r[0], "S", r[1], "levels", r[2])
        print("unscheduled after F100:", sum(1 for v in tfs.values() for t in v if t > 100))
    return tfs


if __name__ == "__main__":
    tfs = calibrate()
    out = os.path.join(os.path.dirname(__file__), "content_levels.json")
    json.dump(tfs, open(out, "w"), indent=1)
    print("written", out)
