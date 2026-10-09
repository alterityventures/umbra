# SIM-REPORT-PINNED (companion to SIM-REPORT.md)

Pinned-adversary worst case for WTP + the seats census + the DQP drag
band. Produced by `sim/umbra_sim_pinned.py` (umbra_sim.py untouched);
seed 20260920; parameters identical to SIM-REPORT.md. Written for the
v0.4.0 repair pass per the maths review's finding #4 (the v0.2.1
table's rows were mostly easier-than-advertised committee draws) and
#14 (the T-error metric is now stated: measured against TRUE time t_h).

## S0: adversarial seats per height -- the sampling census

| seats k | sampled count | expected (hypergeometric) |
|---|---|---|
| 0 | 522 | 27.4% = 547 |
| 1 | 968 | 47.9% = 958 |
| 2 | 445 | 22.1% = 442 |
| 3 | 65 | 2.6% = 53 |

| quantity | sampled | analytic |
|---|---|---|
| P(no adversary seated) | 26.10% | 27.37% |
| P(all 3 seated) | 3.25% | 2.63% |
| P(>= 1 seat) | 73.90% | 72.63% |

Reading: SIM-REPORT.md's Table under C1 was measured on THESE seat
distributions -- e.g. the coordinated-drag row's committee carried
three adversarial seats in only ~2.6% of its 2000 heights; the
pinned re-runs below supply the missing worst case.

## S1: WTP re-run, PINNED -- exactly 3 adversary seats in every committee

| Attack | v0.2.1 accept | v0.1 accept | T err vs true p50/p99/max (ms) | signed median (ms) |
|---|---|---|---|---|
| none | 100.000% | 100.000% | 0.63 / 2.33 / 3.49 | 0.00 |
| wild | 100.000% | 0.000% | 0.75 / 3.01 / 4.29 | -0.00 |
| drag3 | 100.000% | 0.000% | 0.72 / 2.82 / 4.64 | -0.01 |
| drag1.5 | 100.000% | 100.000% | 1.95 / 5.29 / 6.73 | 1.95 |
| withhold | 100.000% | 0.000% | 0.72 / 2.80 / 3.90 | 0.04 |

| Attack | honest sigs lost by delivery | quarantine evidence sigs (pooled) |
|---|---|---|
| none | 0 | 0 |
| wild | 0 | 5617 |
| drag3 | 0 | 6000 |
| drag1.5 | 0 | 0 |
| withhold | 0 | 0 |

### Withhold, pinned (the F-20 liveness floor under worst case)

- v0.2.1 accept = 100.00%: 4 honest witnesses remain and all
  four delivered; the honest cluster meets q_w = 4 exactly (no margin).
- v0.1 accept = 0.00%: with 3 of 7 withheld, 4 delivered < 5
  required -- the old rule NACKs EVERY height under a pinned full
  withhold: the F-20 liveness stall, at its deterministic extreme.
- Zero review-#18 margin: the pinned run's ~0 NACKs survive only
  because delivery loss on 4 messages never fired in 2000 heights
  (honest sigs lost: 0); one loss NACKs the height.

## S1b: CREB re-run, PINNED -- all 3 adversarial validators seated in
## every round (max-seats worst case; sampling baseline was 73.9%)

| Regime | leader-in-adversary rate | vs fair (14.29%) |
|---|---|---|
| no VDF, strictly-gain withholding | 48.70% | +34.4 pp |
| with VDF (blind) | 14.35% | vs fair +2s.e. band ±1.56 pp |

Withholds (strictly-gain): 687 of 2000 rounds.
Reading: pinning the adversary at MAX seats (f=3 in every round)
tightens the no-VDF bias (the adversary's veto power scales with
seats) and the VDF-blind rate still tracks its fair share -- the
CREB claim's ordering is robust to the committee-sampling confound;
the sampled C4 numbers remain the deployment-realistic read.

## S2: DQP drag band -- the quarantine gap (review #9's own fix item)

| drag offset | out of (T +- Dt/2)? | ever quarantined (Dq = 5 s)? |
|---|---|---|
| +1.0 s | no | NO -- stays in sortition pool |
| +1.5 s | yes | NO -- stays in sortition pool |
| +2.5 s | yes | NO -- stays in sortition pool |
| +4.0 s | yes | NO -- stays in sortition pool |
| +5.5 s | yes | yes |
| +8.0 s | yes | yes |

Reading: with Dt = 2 s and Dq = 5 s, any sustained drag in (1 s, 5 s]
keeps a node permanently out-of-cluster (its signatures never help a
certificate) yet never quarantined -- it remains in the sortition pool
indefinitely. This is the review's #9 gap measured; the repair sets
Dq <= Dt/2 or defines WARNED = excluded-from-committees.

