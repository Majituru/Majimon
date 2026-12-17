# -*- coding: utf-8 -*-
"""
Node seviyelerinin hedef katlarini (tf) GUC KATKISINA gore otomatik dagitir.

Fikir: "F katina kadar planlanan tum Node seviyeleri alinmis" bir oyuncunun F katindaki
gucu / ihtiyaci (S = tek hedef DPS / o kattaki On Sira HP'si) her katta ~S_TARGET olmalidir.
Boylece agac gucu kat kat duzgun dagilir; ne duvar ne kacak (runaway) olusur.

Stamina Node'lari ayri planlanir: F katina ulasmak icin gereken Stamina
(StaminaDrain(F) x bolgedeki kat sirasi x T_FLOOR) o kata kadar alinmis olmalidir.

Cikti: content_levels.json -> {node_id: [tf_L1, tf_L2, ...]}
content.py bunu okuyup her seviyenin fiyatini node_cost_from_tf(tf_L) ile uretir.

Kullanim:
  python3 calibrate.py          -> content_levels.json yazar
  python3 calibrate.py --fit    -> Node fiyat dayanaklarini (node_cost_anchors) sim gelirine gore yineleyerek bulur ve yazdirir
"""
import sys, os, json
sys.path.insert(0, os.path.dirname(__file__))
import content
import sim
from content import NODES, NODE_BY_ID, PARAMS as P

S_TARGET = float(os.environ.get("S_TARGET", "1.2"))
ACT1_MAX_TF = 100
MILESTONE_S = float(os.environ.get("MILESTONE_S", "1.25"))   # Milestone Boss bolgelerinde hedef guc carpani
S_EARLY = float(os.environ.get("S_EARLY", "0.5"))        # F1'deki hedef guc orani; kat basina S_EARLY_STEP artar, S_TARGET'ta durur
S_EARLY_STEP = float(os.environ.get("S_EARLY_STEP", "0.1"))
T_FLOOR = float(os.environ.get("T_FLOOR", "24.0"))     # yeni bir katin nominal suresi (sn); sim olcumu (new_s / kat)
COST_FRACTION = float(os.environ.get("COST_FRACTION", "0.14"))   # Node seviye fiyati = o kata ulasan run'in NC gelirinin bu orani
LAST_FLOOR_SHARE = 0.3        # run'in bittigi katin gelirinden sayilan pay
ANCHOR_TFS = [1, 2, 3, 4, 5, 6, 8, 10, 12, 14, 17, 20, 25, 30, 35, 40, 50, 60, 70, 80, 90, 100]


def stamina_levels():
    """Stamina Node seviyeleri, alinma sirasiyla (NODE_TF, sonra seviye)."""
    ns = sorted((n for n in NODES if n["branch"] == "stamina"), key=lambda n: content.NODE_TF[n["id"]])
    return [(n["id"], L) for n in ns for L in range(1, n["max_lv"] + 1)]


def stamina_seconds(prof):
    """Profilin 1 Stamina/sn tuketimde dayandigi sure (Max Stamina / tuketim carpani)."""
    st = sim.build_stats(prof, sim.RunState(1))
    return sim.max_stamina(st.a("stamina_add"), st.mult("stamina_pct"), 0) / sim.stamina_drain_mult(st.mult("stamina_drain_pct"))


def stamina_need(T):
    """T katini bitirmek icin gereken Stamina (1/sn olcekli): bolge tuketimi x bolgedeki kat sirasi x T_FLOOR."""
    k = (T - 1) % P["boss_every"] + 1
    return sim.stamina_drain(T) * k * T_FLOOR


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
    sim.start_army(prof, run)
    st = sim.build_stats(prof, run)
    mcm = st.mult("moncoin_pct") * sim.rebirth_mc_mult(prof)
    dens = int(st.a("wave_density"))
    coins = sum(sim.moncoin_base(F) * sim.floor_coin_units(dens, F) for F in range(1, T)) * mcm
    run.moncoin = coins
    sim.spend(prof, run, st, T)
    st = sim.build_stats(prof, run)
    pw = sim.compute_power(prof, run, st, T)
    dps = pw["mouse_st"] + pw["maj_st"]
    ok_boss = True
    if sim.is_boss_floor(T):      # Boss kati: planlanan Node'larla Boss kesilebilmeli (can dahil)
        run.hero_hp = pw["max_hp"]
        ok_boss = sim.boss_fight(prof, run, st, T)[0] == "win"
    capped = run.upg.get("mouse_attack", 0) >= sim.upgrade_cap(st, prof)   # Upgrade tavanina dayandi
    return dps / sim.hp_base(T), pw, ok_boss, capped


def run_income(prof, T):
    """T katinda biten bir run'in beklenen NodeCoin geliri: onceki katlarin tamami + T katinin LAST_FLOOR_SHARE'i +
    gecilen Boss'larin coin'i; profilin NodeCoin carpanlari (Node Harvester, Lucky Drop) ve Wave Density ile."""
    st = sim.build_stats(prof, sim.RunState(T))
    ncm = st.mult("nodecoin_pct") * (1 + st.a("lucky_drop"))
    dens = int(st.a("wave_density"))
    tot = 0.0
    for F in range(1, T + 1):
        share = 1.0 if F < T else LAST_FLOOR_SHARE
        tot += sim.nodecoin_base(F) * sim.floor_coin_units(dens, F) * share
        if F < T and sim.is_boss_floor(F):
            tot += sim.nodecoin_base(F) * sim.boss_coin_mult(F)
    return tot * ncm


def level_order(max_tf):
    """Mevcut NODE_TF'e gore (seviye fiyati / sim_w) sirali seviye listesi."""
    items = []
    for n in NODES:
        if n["currency"] != "nc" or n["id"] == "awakening":
            continue
        if n.get("tf") is None or n["tf"] > max_tf or n["branch"] == "stamina":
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
    stam = stamina_levels()
    si = 0
    income = {}
    for T in range(1, ACT1_MAX_TF + 1):
        # Stamina: T katini bitirecek kadar Stamina bu kata kadar planlanir
        while si < len(stam) and stamina_seconds(prof) < stamina_need(T):
            nid, L = stam[si]
            prof.nodes[nid] = L
            tfs.setdefault(nid, []).append(T)
            si += 1
        # MC: T'den onceki boss'lar (her 10 katta 1)
        base_nodes = dict(prof.nodes)
        while True:
            p2 = sim.Profile()
            p2.nodes = dict(prof.nodes)
            mc_unlocks(p2, (T - 1) // 10)
            S, pw, ok_boss, capped = surplus(p2, T)
            nb = (T + 9) // 10 * 10           # bu bolgenin boss kati
            tgt = S_TARGET * (MILESTONE_S if nb % P["milestone_every"] == 0 else 1.0)
            tgt = min(tgt, S_EARLY + S_EARLY_STEP * (T - 1))   # ilk katlar: dusmanlar birkac vurusta olur, oyun zorlar
            if (S >= tgt and ok_boss) or i >= len(order):
                break
            if capped:
                # guc Upgrade tavanina takildiysa siradaki Upgrade Cap seviyesi one alinir (yoksa onlarca seviye bosa harcanir)
                j = next((j for j in range(i, len(order)) if order[j][0].startswith("upgrade_cap")), None)
                if j is not None:
                    order.insert(i, order.pop(j))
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
        income[T] = run_income(p2, T)
    # kalan seviyeler: Act 1 sonu (agac %100 dolmasin diye 100'den sonra +1 kat arayla)
    T = ACT1_MAX_TF
    while si < len(stam):
        nid, L = stam[si]
        T += 1
        tfs.setdefault(nid, []).append(T)
        si += 1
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
    calibrate.income = income
    calibrate.rows = rows
    return tfs


OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "content_levels.json")


def write_levels(verbose=False):
    """Seviye hedef katlarini yeniden dagitir, dosyaya yazar ve content fiyatlarini yeniler."""
    tfs = calibrate(verbose)
    calibrate.tfs = tfs
    json.dump(tfs, open(OUT, "w"), indent=1)
    content.apply_node_tf()
    content.apply_level_costs()
    return tfs


def act1(seed=1, max_hours=30.0):
    """Act 1 simulasyonu (ilk Rebirth'e ya da sure sinirina kadar)."""
    import random
    rng = random.Random(seed)
    random.seed(seed)
    prof = sim.Profile()
    while prof.time < max_hours * 3600 and prof.rebirths == 0:
        sim.do_run(prof, rng)
    return prof


def fit_anchors(rounds=3, verbose=True):
    """Fiyat dayanaklarini hesaplar: fiyat(tf) = COST_FRACTION x run_income(tf). Seviye sirasi fiyata bagli oldugu icin
    birkac tur yinelenir; sonuc P["node_cost_anchors"] icine konur ve content_levels.json yazilir."""
    import math
    for it in range(rounds):
        write_levels()
        inc = calibrate.income
        new = []
        last = -9.0
        for tf in ANCHOR_TFS:
            y = math.log10(max(1.0, COST_FRACTION * inc[tf])) - P["node_cost_scale"]
            y = max(y, last + 0.02)
            last = y
            new.append([tf, round(y, 3)])
        old = dict((a, b) for a, b in P["node_cost_anchors"])
        diff = max(abs(old.get(tf, 0) - y) for tf, y in new)
        P["node_cost_anchors"] = new
        if verbose:
            print("round %d: max anchor change %.3f, unscheduled after F100: %d" % (
                it, diff, sum(1 for v in calibrate.tfs.values() for t in v if t > 100)))
    write_levels()
    return P["node_cost_anchors"]


if __name__ == "__main__":
    if "--fit" in sys.argv:
        a = fit_anchors()
        print('"node_cost_anchors":', json.dumps(a))
    else:
        write_levels(verbose=True)
        print("written", OUT)
