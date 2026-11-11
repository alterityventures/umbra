# SIM-REPORT-V05 (v0.5.0 Mechanism & Edge-Table Verification)

Companion to `SIM-REPORT.md` and `SIM-REPORT-PINNED.md`. Produced by
`sim/umbra_sim_v05.py` (deterministic seed 20260920; stdlib only).
Verifies the v0.5.0 acceptance-region fusion + holdover widening, WTP
minimal-occupied-width tie-break + 2x2 quorum/form ablation, and DQP
WARNED-band edge table + alternating-node containment.

## V1: MSTF Acceptance-Region (`hull(R)`) & Holdover-Widening Control

| Window | Ticks | hull(R) err p99 | hull(R) err max | flags==expected | holdover |
|---|---|---|---|---|---|
| ok | 1000 | 0.075 ms | 0.076 ms | 100.0% | 0 ticks |
| spoof_authfail | 1000 | 0.002 ms | 0.002 ms | 100.0% | 0 ticks |
| spoof_prefilter | 1000 | 0.005 ms | 0.005 ms | 100.0% | 0 ticks |
| meacon200 | 1000 | 0.006 ms | 0.006 ms | 100.0% | 0 ticks |
| meacon20 | 1000 | 0.008 ms | 0.008 ms | 100.0% | 0 ticks |
| gnss_jam | 1000 | 0.007 ms | 0.007 ms | 100.0% | 0 ticks |
| double_outage | 500 | 0.009 ms | 0.009 ms | 100.0% | 500 ticks |
| ok2 | 3500 | 0.080 ms | 0.083 ms | 99.9% | 0 ticks |

### Four Pre-Filter Metrics (Section MSTF)

- **Source availability** (honest source-seconds passed): **100.00%**
- **Attack rejection** (+10 s spoof & 200 ms meacon rejected at filter): **100.00%**
- **Fuse-error propagation** (mean `err(filter on) - err(oracle)`): **+0.0000 ms**
- **State-recovery latency** (post-outage/spoof shadow revalidation): **3 ticks** (`= e_s`)

### Holdover-Drift Negative Control (2-hour 10 ppm TCXO outage -> +72 ms drift vs 50 ms base window)

| Pre-filter rule | Post-outage honest source availability | Re-acquisition rate (500 ticks) | Final clock error |
|---|---|---|---|
| Fixed `Delta_src = 50 ms` (control) | 0.0% | 0.0% | 76.999 ms |
| Widened `Delta_src(tau) = Delta_src^(0) + rho*tau` | 100.0% | 100.0% | 0.260 ms |

## V2: WTP Minimal-Occupied-Width Tie-Break & 2x2 Quorum Ablation

### B.13 Adversarial Cluster-Plant (`3 seats at h_(1) - Delta_t`, 2000 pinned heights)

| Tie-break rule | Signed median error | p99 |err| | Max |err| | Plant defeated |
|---|---|---|---|---|
| Legacy earliest-cluster | -2001.95 ms | — | 2007.10 ms | 0.0% (plant wins tie) |
| **v0.5.0 minimal occupied width** | **-0.03 ms** | **2.78 ms** | **3.43 ms** | **100.0%** |

### B.14 2x2 Ablation: Form (Cluster vs Spread) x Quorum (`q=4` vs `q=5`)

| Attack | Sampled: Cl(q=4) | Cl(q=5) | Sp(q=4) | Sp(q=5) | Pinned: Cl(q=4) | Cl(q=5) | Sp(q=4) | Sp(q=5) |
|---|---|---|---|---|---|---|---|---|
| none | 100.00% | 100.00% | 100.00% | 100.00% | 100.00% | 100.00% | 100.00% | 100.00% |
| wild | 100.00% | 97.40% | 30.40% | 30.40% | 100.00% | 18.25% | 0.00% | 0.00% |
| drag3 | 100.00% | 97.15% | 27.00% | 27.00% | 100.00% | 0.00% | 0.00% | 0.00% |
| drag1.5 | 100.00% | 100.00% | 100.00% | 100.00% | 100.00% | 100.00% | 100.00% | 100.00% |
| withhold | 100.00% | 97.15% | 100.00% | 97.15% | 100.00% | 0.00% | 100.00% | 0.00% |

## V3: DQP v0.5.0 `WARNED`-Band Edge Table & Alternating-Node Containment

Thresholds: `Delta_w = 2.020 s` (`> eps_src + Delta_t + e_i`), robust quarantine trigger `Delta_q + E_C + E_T = 7.020 s` (`q = 3`, `e_s = 3`).

| Node offset `+d` | Joins 5-cluster w/ 4 honest? | Enters `WARNED`? | Enters `DRIFTED`? | Steady state |
|---|---|---|---|---|
| +0.0020 s | 100.0% | no | no | `ACTIVE` |
| +1.5000 s | 100.0% | no | no | `ACTIVE` |
| +1.9980 s | 49.2% | no | no | `ACTIVE` |
| +2.0005 s | 16.1% | no | no | `ACTIVE` |
| +2.0100 s | 0.0% | no | no | `ACTIVE` |
| +2.0500 s | 0.0% | yes | no | `WARNED` |
| +3.5000 s | 0.0% | yes | no | `WARNED` |
| +5.5000 s | 0.0% | yes | no | `WARNED` |
| +8.0000 s | 0.0% | yes | yes | `DRIFTED` |

### Alternating-Node Test (`+8.5 s` even heights / `+3.0 s` odd heights, 20 heights)

- **Legacy reset-on-warn (`DQP` v0.2.1)**: quarantined = `False` (final state `WARNED` — toggles evade quarantine forever).
- **v0.5.0 rolling `q`-counter (`DQP_V05`)**: `WARNED-urgent` at `h=0`, `DRIFTED` at `h=4` (final state `DRIFTED`).

