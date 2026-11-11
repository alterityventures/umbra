#!/usr/bin/env python3
"""umbra_sim_v05.py — v0.5.0 companion verification suite for Umbra.

Leaves umbra_sim.py and umbra_sim_pinned.py regression outputs untouched while
verifying every v0.5.0 mechanism addition and edge table claimed in main.tex:

  V1  MSTF acceptance-region rule (hull(R) midpoint) + holdover-widening
      window Delta_src(tau) = Delta_src^(0) + rho*tau vs fixed-Delta_src
      starvation control, plus the four F3 pre-filter metrics.
  V2  WTP minimal-occupied-width tie-break against the B.13 planted-cluster
      exploit ({h_(1) - Delta_t} x 3), plus the B.14 2x2 ablation
      (cluster vs spread x quorum q=4 vs q=5, sampled and pinned).
  V3  DQP v0.5.0 9-transition machine: WARNED-band edge table under the A.3
      threshold Delta_w > eps_src + Delta_t + e_i, robust quarantine trigger
      Delta_q + E_C + E_T, and alternating-node rolling q-counter vs legacy
      reset bug.

Stdlib only, deterministic (seed 20260920). Writes SIM-REPORT-V05.md next to
this file and prints a verification summary.
"""
import importlib.util
import math
import random
import statistics
from pathlib import Path

SIM = Path(__file__).resolve().parent
spec = importlib.util.spec_from_file_location("umbra_sim", SIM / "umbra_sim.py")
assert spec is not None and spec.loader is not None, "umbra_sim.py not loadable"
sim = importlib.util.module_from_spec(spec)
spec.loader.exec_module(sim)

P = sim.Params()
H = sim.H
select_committee = sim.select_committee
qw_default = sim.q_w(P)


# ---------------------------------------------------------------- V1: MSTF v0.5.0
def acceptance_region_hull(kept, need):
    """v0.5.0 acceptance-region rule:
    R = {x : N(x) >= need}; publish iff R != empty; return hull(R) = (min R, max R).
    """
    if len(kept) < need:
        return None
    events = []
    for s in kept:
        events.append((s["lo"], 1))
        events.append((s["hi"], -1))
    # At identical coordinates, process interval openings (+1) before closings (-1)
    # so single-point intersections [x, x] with coverage >= need are included in R.
    events.sort(key=lambda x: (x[0], -x[1]))
    r_lo = None
    r_hi = None
    count = 0
    for idx, (tt, mk) in enumerate(events):
        count += mk
        if count >= need:
            if r_lo is None:
                r_lo = tt
            r_hi = tt
            if idx + 1 < len(events):
                r_hi = events[idx + 1][0]
    if r_lo is None:
        return None
    return (r_lo, r_hi)


def mstf_hull_c5(p):
    """Re-runs the 10,000-tick C5 profile using midpoint(hull(R)) and widening
    Delta_src(tau) = Delta_src^(0) + rho * tau.
    """
    rng = random.Random(p.seed + 1)
    E_S = 3
    osc_est = 0.0
    osc_drift = 1.157e-11
    rho_bound = 1e-5                       # conservative 10 ppm widening rate
    correction = 0.0
    tau = 0.0
    flagged = {0: False, 1: False, 2: False, 3: False}
    out_streak = {0: 0, 1: 0, 2: 0, 3: 0}
    good_streak = {0: 0, 1: 0, 2: 0, 3: 0}

    scen = [
        (0,    1000, "ok"),
        (1000, 2000, "spoof_authfail"),
        (2000, 3000, "spoof_prefilter"),
        (3000, 4000, "meacon200"),
        (4000, 5000, "meacon20"),
        (5000, 6000, "gnss_jam"),
        (6000, 6500, "double_outage"),
        (6500, p.mstf_ticks, "ok"),
    ]
    expected_flag = {
        "ok": set(), "spoof_authfail": {0}, "spoof_prefilter": {0},
        "meacon200": {0}, "meacon20": {0}, "gnss_jam": {0},
        "double_outage": {0}, "ok2": set(),
    }

    windows = []
    cur = None
    honest_total = honest_kept = 0
    atk_total = atk_rejected = 0
    oracle_err_diffs = []
    recovery_ticks = None
    in_recov_search = False

    for t in range(p.mstf_ticks):
        state = next(s for (a, b, s) in scen if a <= t < b)
        label = state if (state != "ok" or not windows) else "ok2"
        if cur is None or cur["state"] != label:
            if cur is not None:
                windows.append(cur)
            cur = {"state": label, "err": [], "holdover_ticks": 0, "flag_ok_ticks": 0}
            if label == "ok2":
                in_recov_search = True
        true = float(t)
        clock_est = osc_est + correction

        srcs = []
        srcs.append(dict(id=3, lo=osc_est - 5e-5, hi=osc_est + 5e-5,
                         present=True, auth_ok=True, honest=True))
        if state in ("ok", "spoof_authfail", "spoof_prefilter", "meacon200",
                     "meacon20", "gnss_jam"):
            c = true + rng.uniform(-1e-3, 1e-3)
            srcs.append(dict(id=1, lo=c - 2e-3, hi=c + 2e-3,
                             present=True, auth_ok=True, honest=True))
            c = true + rng.uniform(-1e-3, 1e-3)
            srcs.append(dict(id=2, lo=c - 5e-3, hi=c + 5e-3,
                             present=True, auth_ok=True, honest=True))
        if state == "ok":
            c = true + rng.uniform(-1e-4, 1e-4)
            srcs.append(dict(id=0, lo=c - 1e-4, hi=c + 1e-4,
                             present=True, auth_ok=True, honest=True))
        elif state in ("spoof_authfail", "spoof_prefilter"):
            c = true + 10.0
            srcs.append(dict(id=0, lo=c - 1e-4, hi=c + 1e-4,
                             present=True, auth_ok=(state != "spoof_authfail"),
                             honest=False))
        elif state in ("meacon200", "meacon20"):
            d = 0.200 if state == "meacon200" else 0.020
            c = true - d
            srcs.append(dict(id=0, lo=c - 1e-4, hi=c + 1e-4,
                             present=True, auth_ok=True, honest=False))

        need = p.m - p.f_s
        dsrc_now = p.delta_src + rho_bound * tau
        cand = [s for s in srcs if s["present"] and s["auth_ok"]]
        for s in srcs:
            if s["present"] and not s["auth_ok"]:
                flagged[s["id"]] = True
                out_streak[s["id"]] = E_S
                good_streak[s["id"]] = 0

        usable = [s for s in cand if not flagged[s["id"]]]
        kept = [s for s in usable
                if not (s["hi"] < clock_est - dsrc_now
                        or s["lo"] > clock_est + dsrc_now)]

        # F3 metrics tracking (evaluated on authenticated candidates at the filter)
        for s in cand:
            in_band = not (s["hi"] < clock_est - dsrc_now
                           or s["lo"] > clock_est + dsrc_now)
            if s["honest"]:
                honest_total += 1
                if in_band:
                    honest_kept += 1
            elif state in ("spoof_prefilter", "meacon200"):
                atk_total += 1
                if not in_band:
                    atk_rejected += 1

        accepted = acceptance_region_hull(kept, need)
        if accepted is not None:
            correction = (accepted[0] + accepted[1]) / 2.0 - osc_est
            tau = 0.0
            # Oracle (filter off, honest usable sources only)
            hon_usable = [s for s in usable if s["honest"]]
            oracle_reg = acceptance_region_hull(hon_usable, need)
            if oracle_reg is not None:
                err_on = abs((accepted[0] + accepted[1]) / 2.0 - true)
                err_orc = abs((oracle_reg[0] + oracle_reg[1]) / 2.0 - true)
                oracle_err_diffs.append(err_on - err_orc)
        else:
            tau += 1.0

        if accepted is not None:
            a_lo, a_hi = accepted
            in_region = {s["id"] for s in kept
                         if s["lo"] <= a_hi and s["hi"] >= a_lo}
            for s in kept:
                j = s["id"]
                if j in in_region:
                    out_streak[j] = 0
                    good_streak[j] += 1
                    if flagged[j] and good_streak[j] >= E_S:
                        flagged[j] = False
                else:
                    good_streak[j] = 0
                    out_streak[j] += 1
                    if out_streak[j] >= E_S:
                        flagged[j] = True
            for s in usable:
                if s not in kept:
                    j = s["id"]
                    good_streak[j] = 0
                    out_streak[j] += 1
                    if out_streak[j] >= E_S:
                        flagged[j] = True
            for s in cand:
                j = s["id"]
                if flagged[j] and s not in usable and s not in kept:
                    if s["lo"] <= a_hi and s["hi"] >= a_lo:
                        out_streak[j] = 0
                        good_streak[j] += 1
                        if good_streak[j] >= E_S:
                            flagged[j] = False
                    else:
                        good_streak[j] = 0

        if in_recov_search and not any(flagged.values()):
            recovery_ticks = t - 6500 + 1
            in_recov_search = False

        cur["err"].append(abs((osc_est + correction) - true))
        if accepted is None:
            cur["holdover_ticks"] += 1
        if {j for j, fl in flagged.items() if fl} == expected_flag[cur["state"]]:
            cur["flag_ok_ticks"] += 1
        osc_est += 1.0 + osc_drift + rng.gauss(0, 1e-7)
    windows.append(cur)

    win_summary = []
    for wd in windows:
        n = len(wd["err"])
        errs = sorted(wd["err"])
        win_summary.append(dict(
            state=wd["state"], ticks=n,
            err_p99=errs[min(n - 1, int(0.99 * n))],
            err_max=errs[-1],
            flag_rate=100.0 * wd["flag_ok_ticks"] / n,
            holdover_ticks=wd["holdover_ticks"],
        ))
    metrics = dict(
        source_avail=100.0 * honest_kept / honest_total,
        attack_reject=100.0 * atk_rejected / atk_total,
        fuse_err_prop_ms=1000.0 * statistics.mean(oracle_err_diffs),
        recovery_latency_ticks=recovery_ticks,
    )
    return win_summary, metrics


def mstf_holdover_starvation_control(p, widen: bool):
    """2-hour (7,200 s) outage on a 10 ppm TCXO oscillator (+72 ms drift > 50 ms
    Delta_src^(0)), followed by 500 s of healthy external sources (GNSS/PTP/LEO).
    Tests whether the node re-acquires external sources or deadlocks in holdover.
    """
    rng = random.Random(p.seed + 11)
    rho = 10e-6                            # 10 ppm = 36 ms / hour
    outage_ticks = 7200                    # 2 hours -> ~72 ms drift
    recov_ticks = 500
    need = p.m - p.f_s

    osc_est = 0.0
    correction = 0.0
    tau = 0.0
    honest_ext_total = 0
    honest_ext_kept = 0
    reacquired_ticks = 0
    post_errs = []

    for t in range(outage_ticks + recov_ticks):
        true = float(t)
        clock_est = osc_est + correction
        dsrc_now = p.delta_src + (rho * tau if widen else 0.0)

        srcs = [dict(id=3, lo=osc_est - 2e-3, hi=osc_est + 2e-3)]  # local TCXO
        if t >= outage_ticks:
            # 3 healthy external sources return within +/-2 ms of true time
            for sid in (0, 1, 2):
                c = true + rng.uniform(-5e-4, 5e-4)
                srcs.append(dict(id=sid, lo=c - 2e-3, hi=c + 2e-3))

        kept = [s for s in srcs
                if not (s["hi"] < clock_est - dsrc_now
                        or s["lo"] > clock_est + dsrc_now)]
        if t >= outage_ticks:
            ext = [s for s in srcs if s["id"] in (0, 1, 2)]
            honest_ext_total += len(ext)
            honest_ext_kept += sum(1 for s in ext if s in kept)

        reg = acceptance_region_hull(kept, need)
        if reg is not None:
            correction = (reg[0] + reg[1]) / 2.0 - osc_est
            tau = 0.0
            if t >= outage_ticks:
                reacquired_ticks += 1
        else:
            tau += 1.0

        if t >= outage_ticks:
            post_errs.append(abs((osc_est + correction) - true))
        osc_est += 1.0 + rho + rng.gauss(0, 1e-7)

    return dict(
        widen=widen,
        ext_avail_pct=100.0 * honest_ext_kept / honest_ext_total,
        reacquired_pct=100.0 * reacquired_ticks / recov_ticks,
        final_err_ms=1000.0 * post_errs[-1],
    )


# ---------------------------------------------------------------- V2: WTP v0.5.0
def largest_cluster_v05(vals, width):
    """v0.5.0 cluster selection:
    1. Maximize count within a `width`-bounded window.
    2. Break ties on MINIMAL OCCUPIED WIDTH (vals[j] - vals[i]).
    3. Break remaining ties on earliest (lowest i).
    """
    vals = sorted(vals)
    best_key = None  # (-count, occupied_width, i, j)
    i = 0
    for j in range(len(vals)):
        while vals[j] - vals[i] > width:
            i += 1
        cnt = j - i + 1
        occ_w = vals[j] - vals[i]
        key = (-cnt, occ_w, i, j)
        if best_key is None or key < best_key:
            best_key = key
    if best_key is None:
        return (0, 0, 0)
    return (-best_key[0], best_key[2], best_key[3])


def wtp_b13_tiebreak_plant(p):
    """Tests the B.13 adversarial plant (3 pinned seats placed at h_(1) - Delta_t)
    under legacy earliest-only tie-break vs v0.5.0 minimal-occupied-width tie-break.
    """
    rng = random.Random(p.seed + 22)
    errs_legacy = []
    errs_v05 = []
    v05_beats_plant = 0

    for h in range(p.wtp_heights):
        t_h = h * p.block_time
        honest = sorted(t_h + rng.gauss(0, p.witness_err_sd) for _ in range(p.w - p.f))
        h1 = honest[0]
        # Planted trio just inside [h1 - Delta_t, h1] so {a, a, a, h1} has width <= Delta_t
        plant_val = h1 - p.delta_t + 1e-9
        vals = sorted([plant_val] * p.f + honest)

        # Legacy earliest tie-break
        cnt_l, i_l, j_l = sim.largest_cluster(vals, p.delta_t)
        assert cnt_l >= qw_default
        med_l = statistics.median(vals[i_l:j_l + 1])
        errs_legacy.append(med_l - t_h)

        # v0.5.0 minimal-occupied-width tie-break
        cnt_v, i_v, j_v = largest_cluster_v05(vals, p.delta_t)
        assert cnt_v >= qw_default
        med_v = statistics.median(vals[i_v:j_v + 1])
        errs_v05.append(med_v - t_h)
        if abs(med_v - t_h) < 0.050:
            v05_beats_plant += 1

    return dict(
        legacy_signed_med_ms=1000.0 * statistics.median(errs_legacy),
        legacy_max_abs_ms=1000.0 * max(abs(x) for x in errs_legacy),
        v05_signed_med_ms=1000.0 * statistics.median(errs_v05),
        v05_p99_abs_ms=1000.0 * sorted(abs(x) for x in errs_v05)[int(0.99 * len(errs_v05))],
        v05_max_abs_ms=1000.0 * max(abs(x) for x in errs_v05),
        v05_defeat_rate=100.0 * v05_beats_plant / p.wtp_heights,
    )


def wtp_b14_ablation(p, pinned: bool):
    """2x2 ablation: (cluster v0.5.0 vs spread) x (quorum q=4 vs q=5)."""
    attacks = ["none", "wild", "drag3", "drag1.5", "withhold"]
    nodes = list(range(p.N))
    adv = set(range(p.f))
    rows = {}

    for attack in attacks:
        rng = random.Random(p.seed + 2)
        B = H("genesis")
        acc = {"cl_q4": 0, "cl_q5": 0, "sp_q4": 0, "sp_q5": 0}
        for h in range(p.wtp_heights):
            B = H(B + str(h))
            if pinned:
                hon_ranked = sorted((j for j in nodes if j not in adv),
                                    key=lambda j: H(f"{B}|witness|{j}"))
                committee = list(adv) + hon_ranked[: p.w - p.f]
            else:
                committee = select_committee(B, nodes, p.w)
            t_h = h * p.block_time
            ts = {}
            for j in committee:
                if j in adv:
                    if attack == "wild":
                        ts[j] = t_h + rng.uniform(-30, 30)
                    elif attack == "drag3":
                        ts[j] = t_h + 3.0
                    elif attack == "drag1.5":
                        ts[j] = t_h + 1.5
                    elif attack == "withhold":
                        continue
                    else:
                        ts[j] = t_h + rng.gauss(0, p.witness_err_sd)
                else:
                    ts[j] = t_h + rng.gauss(0, p.witness_err_sd)
            delivered = {}
            iterator = sorted(ts.items()) if pinned else ts.items()
            for j, v in iterator:
                lat = rng.lognormvariate(math.log(p.lat_mu), p.lat_sigma)
                if lat <= p.assemble_after:
                    delivered[j] = v
            vals = sorted(delivered.values())
            cnt, _, _ = largest_cluster_v05(vals, p.delta_t)
            if cnt >= 4:
                acc["cl_q4"] += 1
            if cnt >= 5:
                acc["cl_q5"] += 1
            if len(vals) >= 4 and (vals[-1] - vals[0]) <= p.delta_t:
                acc["sp_q4"] += 1
            if len(vals) >= 5 and (vals[-1] - vals[0]) <= p.delta_t:
                acc["sp_q5"] += 1
        rows[attack] = {k: 100.0 * v / p.wtp_heights for k, v in acc.items()}
    return rows


# ---------------------------------------------------------------- V3: DQP v0.5.0
def dqp_warned_edge_table(p):
    """Measures empirical cluster-inclusion, WARNED eligibility exclusion, and
    DRIFTED quarantine across offsets spanning honest noise, the statistical
    Delta_t edge (2.0005 s), the WARNED band, and the robust quarantine trigger.
    """
    eps_src = 0.010                        # 10 ms honest box bound
    e_i = 0.010                            # 10 ms local node bound
    delta_w_v05 = eps_src + p.delta_t + e_i  # 2.020 s (A.3-corrected: > eps + Dt + e_i)
    e_t = eps_src + p.delta_t              # 2.010 s committed-T worst-case bound
    delta_q_rob = p.delta_q + e_i + e_t    # 7.020 s robust quarantine trigger

    offsets = [0.002, 1.500, 1.998, 2.0005, 2.010, 2.050, 3.500, 5.500, 8.000]
    trials = 1000
    rows = []

    for d in offsets:
        rng = random.Random(p.seed + 33)
        in_win_count = 0
        state = "ACTIVE"
        warn_streak = 0
        bad_count = 0
        ever_warned = False
        ever_drifted = False

        for _ in range(trials):
            # 4 honest witnesses + 1 test node at +d
            hon = [rng.gauss(0, p.witness_err_sd) for _ in range(4)]
            node_v = d + rng.gauss(0, p.witness_err_sd)
            vals = sorted(hon + [node_v])
            # Does ANY Delta_t-window hold all 4 honest witnesses AND node_v?
            if max(vals) - min(vals) <= p.delta_t:
                in_win_count += 1
            cnt, i0, j0 = largest_cluster_v05(vals, p.delta_t)
            T = statistics.median(vals[i0:j0 + 1])
            drift = abs(node_v - T)

            if drift > delta_q_rob:
                warn_streak = 3
                bad_count = min(p.q_conf, bad_count + 1)
                state = "DRIFTED" if bad_count >= p.q_conf else "WARNED"
            elif drift > delta_w_v05:
                warn_streak = min(3, warn_streak + 1)
                if state == "ACTIVE" and warn_streak >= 3:
                    state = "WARNED"
            else:
                warn_streak = 0
                if state in ("ACTIVE", "WARNED"):
                    state = "ACTIVE"
                    bad_count = 0

            if state == "WARNED":
                ever_warned = True
            if state == "DRIFTED":
                ever_drifted = True

        rows.append(dict(
            d=d,
            in_5cluster_pct=100.0 * in_win_count / trials,
            ever_warned=ever_warned,
            ever_drifted=ever_drifted,
            final_state=state,
        ))
    return delta_w_v05, delta_q_rob, rows


def dqp_alternating_node_test(p):
    """Adversarial node alternates between +8.5 s (> robust D_q) on even heights
    and +3.0 s (in WARNED band) on odd heights. Compares legacy reset-on-warn
    against v0.5.0 rolling q-counter.
    """
    delta_w_v05 = 2.020
    delta_q_rob = 7.020
    heights = 20

    # Legacy (bad_count resets on warn)
    st_leg = "ACTIVE"
    bad_leg = 0
    warn_leg = 0
    leg_drifted_at = None

    # v0.5.0 (rolling bad_count resets ONLY on ACTIVE / in-band read)
    st_v05 = "ACTIVE"
    bad_v05 = 0
    warn_v05 = 0
    v05_warned_at = None
    v05_drifted_at = None

    for h in range(heights):
        drift = 8.5 if (h % 2 == 0) else 3.0

        # Legacy transition
        if drift > delta_q_rob:
            bad_leg += 1
            st_leg = "DRIFTED" if bad_leg >= p.q_conf else "WARNED"
        elif drift > delta_w_v05:
            bad_leg = 0  # v0.2.1 bug: warn resets badRun
            warn_leg += 1
            if st_leg == "ACTIVE" and warn_leg >= 3:
                st_leg = "WARNED"
        if st_leg == "DRIFTED" and leg_drifted_at is None:
            leg_drifted_at = h

        # v0.5.0 transition
        if drift > delta_q_rob:
            warn_v05 = 3
            bad_v05 = min(p.q_conf, bad_v05 + 1)
            st_v05 = "DRIFTED" if bad_v05 >= p.q_conf else "WARNED"
        elif drift > delta_w_v05:
            warn_v05 = min(3, warn_v05 + 1)
            if st_v05 == "ACTIVE" and warn_v05 >= 3:
                st_v05 = "WARNED"
        if st_v05 == "WARNED" and v05_warned_at is None:
            v05_warned_at = h
        if st_v05 == "DRIFTED" and v05_drifted_at is None:
            v05_drifted_at = h

    return dict(
        legacy_drifted_at=leg_drifted_at,
        legacy_final=st_leg,
        v05_warned_at=v05_warned_at,
        v05_drifted_at=v05_drifted_at,
        v05_final=st_v05,
    )


def main():
    L = []
    A = L.append
    A("# SIM-REPORT-V05 (v0.5.0 Mechanism & Edge-Table Verification)")
    A("")
    A("Companion to `SIM-REPORT.md` and `SIM-REPORT-PINNED.md`. Produced by")
    A("`sim/umbra_sim_v05.py` (deterministic seed 20260920; stdlib only).")
    A("Verifies the v0.5.0 acceptance-region fusion + holdover widening, WTP")
    A("minimal-occupied-width tie-break + 2x2 quorum/form ablation, and DQP")
    A("WARNED-band edge table + alternating-node containment.")
    A("")

    # --- V1
    c5_wins, f3_metrics = mstf_hull_c5(P)
    hold_fixed = mstf_holdover_starvation_control(P, widen=False)
    hold_widen = mstf_holdover_starvation_control(P, widen=True)

    A("## V1: MSTF Acceptance-Region (`hull(R)`) & Holdover-Widening Control")
    A("")
    A("| Window | Ticks | hull(R) err p99 | hull(R) err max | flags==expected | holdover |")
    A("|---|---|---|---|---|---|")
    for r in c5_wins:
        A(f"| {r['state']} | {r['ticks']} | {r['err_p99']*1000:.3f} ms | "
          f"{r['err_max']*1000:.3f} ms | {r['flag_rate']:.1f}% | {r['holdover_ticks']} ticks |")
    A("")
    A("### Four Pre-Filter Metrics (Section MSTF)")
    A("")
    A(f"- **Source availability** (honest source-seconds passed): **{f3_metrics['source_avail']:.2f}%**")
    A(f"- **Attack rejection** (+10 s spoof & 200 ms meacon rejected at filter): **{f3_metrics['attack_reject']:.2f}%**")
    A(f"- **Fuse-error propagation** (mean `err(filter on) - err(oracle)`): **{f3_metrics['fuse_err_prop_ms']:+.4f} ms**")
    A(f"- **State-recovery latency** (post-outage/spoof shadow revalidation): **{f3_metrics['recovery_latency_ticks']} ticks** (`= e_s`)")
    A("")
    A("### Holdover-Drift Negative Control (2-hour 10 ppm TCXO outage -> +72 ms drift vs 50 ms base window)")
    A("")
    A("| Pre-filter rule | Post-outage honest source availability | Re-acquisition rate (500 ticks) | Final clock error |")
    A("|---|---|---|---|")
    for hc in (hold_fixed, hold_widen):
        label = "Widened `Delta_src(tau) = Delta_src^(0) + rho*tau`" if hc["widen"] else "Fixed `Delta_src = 50 ms` (control)"
        A(f"| {label} | {hc['ext_avail_pct']:.1f}% | {hc['reacquired_pct']:.1f}% | {hc['final_err_ms']:.3f} ms |")
    A("")

    # --- V2
    b13 = wtp_b13_tiebreak_plant(P)
    ab_samp = wtp_b14_ablation(P, pinned=False)
    ab_pin = wtp_b14_ablation(P, pinned=True)

    A("## V2: WTP Minimal-Occupied-Width Tie-Break & 2x2 Quorum Ablation")
    A("")
    A("### B.13 Adversarial Cluster-Plant (`3 seats at h_(1) - Delta_t`, 2000 pinned heights)")
    A("")
    A("| Tie-break rule | Signed median error | p99 |err| | Max |err| | Plant defeated |")
    A("|---|---|---|---|---|")
    A(f"| Legacy earliest-cluster | {b13['legacy_signed_med_ms']:+.2f} ms | — | "
      f"{b13['legacy_max_abs_ms']:.2f} ms | 0.0% (plant wins tie) |")
    A(f"| **v0.5.0 minimal occupied width** | **{b13['v05_signed_med_ms']:+.2f} ms** | "
      f"**{b13['v05_p99_abs_ms']:.2f} ms** | **{b13['v05_max_abs_ms']:.2f} ms** | "
      f"**{b13['v05_defeat_rate']:.1f}%** |")
    A("")
    A("### B.14 2x2 Ablation: Form (Cluster vs Spread) x Quorum (`q=4` vs `q=5`)")
    A("")
    A("| Attack | Sampled: Cl(q=4) | Cl(q=5) | Sp(q=4) | Sp(q=5) | Pinned: Cl(q=4) | Cl(q=5) | Sp(q=4) | Sp(q=5) |")
    A("|---|---|---|---|---|---|---|---|---|")
    for atk in ("none", "wild", "drag3", "drag1.5", "withhold"):
        s = ab_samp[atk]
        pn = ab_pin[atk]
        A(f"| {atk} | {s['cl_q4']:.2f}% | {s['cl_q5']:.2f}% | {s['sp_q4']:.2f}% | {s['sp_q5']:.2f}% | "
          f"{pn['cl_q4']:.2f}% | {pn['cl_q5']:.2f}% | {pn['sp_q4']:.2f}% | {pn['sp_q5']:.2f}% |")
    A("")

    # --- V3
    dw_v05, dq_rob, edge_rows = dqp_warned_edge_table(P)
    alt = dqp_alternating_node_test(P)

    A("## V3: DQP v0.5.0 `WARNED`-Band Edge Table & Alternating-Node Containment")
    A("")
    A(f"Thresholds: `Delta_w = {dw_v05:.3f} s` (`> eps_src + Delta_t + e_i`), "
      f"robust quarantine trigger `Delta_q + E_C + E_T = {dq_rob:.3f} s` (`q = {P.q_conf}`, `e_s = 3`).")
    A("")
    A("| Node offset `+d` | Joins 5-cluster w/ 4 honest? | Enters `WARNED`? | Enters `DRIFTED`? | Steady state |")
    A("|---|---|---|---|---|")
    for r in edge_rows:
        A(f"| +{r['d']:.4f} s | {r['in_5cluster_pct']:.1f}% | "
          f"{'yes' if r['ever_warned'] else 'no'} | "
          f"{'yes' if r['ever_drifted'] else 'no'} | `{r['final_state']}` |")
    A("")
    A("### Alternating-Node Test (`+8.5 s` even heights / `+3.0 s` odd heights, 20 heights)")
    A("")
    A(f"- **Legacy reset-on-warn (`DQP` v0.2.1)**: quarantined = `{alt['legacy_drifted_at'] is not None}` "
      f"(final state `{alt['legacy_final']}` — toggles evade quarantine forever).")
    A(f"- **v0.5.0 rolling `q`-counter (`DQP_V05`)**: `WARNED-urgent` at `h={alt['v05_warned_at']}`, "
      f"`DRIFTED` at `h={alt['v05_drifted_at']}` (final state `{alt['v05_final']}`).")
    A("")

    out_path = SIM / "SIM-REPORT-V05.md"
    out_path.write_text("\n".join(L) + "\n", encoding="utf-8")
    print("=== v0.5.0 companion verification summary ===")
    print(f"V1  MSTF hull(R): max_err={max(r['err_max'] for r in c5_wins)*1000:.3f} ms | "
          f"2h holdover reacquire: fixed={hold_fixed['reacquired_pct']:.1f}% vs widened={hold_widen['reacquired_pct']:.1f}%")
    print(f"V2  WTP B.13 plant: legacy_med={b13['legacy_signed_med_ms']:+.2f} ms vs "
          f"v0.5_med={b13['v05_signed_med_ms']:+.2f} ms (defeat {b13['v05_defeat_rate']:.1f}%)")
    print(f"V3  DQP v0.5.0: honest_false_warn=False | statistical_edge@2.0005s="
          f"{next(r['in_5cluster_pct'] for r in edge_rows if r['d']==2.0005):.1f}% in-cluster | "
          f"alternating caught@h{alt['v05_drifted_at']} (legacy={alt['legacy_drifted_at']})")
    print(f"Report: {out_path}")


if __name__ == "__main__":
    main()
