# Umbra Temporal-Integrity Suite — Phase-0 Simulation Report

Run: 2026-09-20 · seed 20260920 · suite spec v0.2.1 (q_w revision, F-20) ·
parameters: m=4/f_s=1, w=7/f=3, delta_src=50 ms, delta_t=2 s,
delta_w=1 s (legacy band; v0.5.0 paper carries the A.3-corrected delta_w > eps_src + dt + e_i), delta_q=5 s, q=3, r=5, o_max=12, Delta_R=8 heights.

## Exit criteria verdicts (suite overview §7)

| # | Criterion | Result | Verdict |
|---|-----------|--------|---------|
| C1 | Cluster-accept ≥ 99% with f of w adversarial | worst attack accept rate 100.000% (all attacks) | **PASS** |
| C2 | Zero order changes under pure drag | drag run byte-identical: True; replays rejected 50/50 | **PASS** |
| C3 | Drift false-positives ≈ 0 for partitioned honest nodes | 0 false quarantines across 23 always-connected honest nodes | **PASS** |
| C4 | Beacon withholding bias within CREB §6 bound | no-VDF bias +13.8 pp (measured), with-VDF bias +1.3 pp (≈ fair), stalls 0 | **PASS** |
| C5 | Fusion discards spoof/meacon in m=4/f_s=1 | all 8 windows: flag sets match expected ≥ 90% of ticks, holdover exactly in double-outage | **PASS** |

## C1 detail — WTP cluster rule (v0.2.1) vs v0.1 spread rule (2000 heights/attack)

| Attack | v0.2.1 accept | v0.1 accept | T err p50 | T err p99 | T err max | evidence sigs dropped |
|--------|---------------|-------------|-----------|------------|-----------|-----------------------|
| none | 100.000% | 100.000% | 0.00 ms | 2.08 ms | 3.09 ms | 0 |
| wild | 100.000% | 30.600% | 0.04 ms | 2.17 ms | 4.27 ms | 1877 |
| drag3 | 100.000% | 27.000% | 0.02 ms | 2.25 ms | 3.51 ms | 2021 |
| drag1.5 | 100.000% | 100.000% | 0.36 ms | 3.40 ms | 5.07 ms | 0 |
| withhold | 100.000% | 97.150% | -0.00 ms | 2.27 ms | 3.40 ms | 0 |

Reading: v0.1's max−min spread rule lets a single wild witness veto the
event (review F-1) and its ⌈w/2⌉+1 quorum fails outright when f=3 of 7
withhold. The v0.2.1 cluster rule accepts the honest cluster (q_w = w−f = 4)
in every attack; T never moves beyond honest spread — the 3 s coordinated
drag is contained because the dragged trio can never form the largest
cluster. The 1.5 s sub-Δ_t drag merges into one cluster but the median
lands on an honest witness (honest majority ⇒ median honest).

## C2 detail — CHT conformance

- Clock-drag run (all node clocks offset): committed chain byte-identical to baseline — **True** (commit path reads no clock; verified structurally).
- Latency injection (0–5 heights): True events lost, none committed earlier than its no-attack height (True); committed history itself is immutable.
- Note: 176 submission-intent inversions occur under latency — expected and allowed: CHT guarantees committed-position immutability and no jumping ahead, not preservation of submission intent (a delayed earlier event may land after a later one; that is the 'later position only' freedom).
- Replay of old (event, binding) at new position: 50/50 rejected by position binding; chain state unchanged (True).

## C3 detail — DQP OFFLINE vs DRIFTED (30 nodes, 70 heights)

- False-positive quarantines among 23 always-connected honest nodes: **0**.
- T(h) NACKs during the run: 0 (max |T err| 2.55 ms).
- Partitioned honest nodes (5): n10 OFFLINE@h26 → ACTIVE@h35, quarantined=False; n11 OFFLINE@h26 → ACTIVE@h35, quarantined=False; n12 OFFLINE@h26 → ACTIVE@h35, quarantined=False; n13 OFFLINE@h26 → ACTIVE@h35, quarantined=False; n14 OFFLINE@h26 → ACTIVE@h35, quarantined=False
- Dragged nodes (clock +8 s, fixed at h=40): n28 DRIFTED@h22 → ACTIVE@h44; n29 DRIFTED@h22 → ACTIVE@h44

Absence of data (partition) is treated as OFFLINE — no penalty, automatic
re-entry on first consistent heartbeat. Present-but-offset data (+8 s > Δ_q=5 s
sustained q=3 heights) quarantines; re-entry after r=5 consistent heights
post-fix. No honest node was ever quarantined. Exactly the DQP §4 split.

## C4 detail — CREB withholding bias (2000 rounds, adversary 3 of 21 nodes)

- Fair leader probability: 14.29% (adversary stake share).
- Adversary holds ≥1 committee seat in 73.2% of rounds.
- **Without VDF** (adversary evaluates candidate seeds instantly): leader-in-adversary **28.05%** — bias **+13.8 pp**, ≈1.96× fair share, via best-of-(1+seats) candidate selection (250 strategic withholds).
- **With VDF** (t_VDF ≥ 2·Δ_R — adversary blind at decision time): leader-in-adversary **15.55%** — within 2σ of fair (14.29% ± 1.56 pp). Rational strategy collapses to reveal.
- Beacon stalls: 0 (seed always proceeds with the revealed set — availability
  over completeness, CREB §5). Grinding: shares are deterministic in (key, block), so there
  is no candidate set to grind (asserted in-run).

This is the CREB §6 claim made empirical: the VDF does not eliminate the
withholding attack's existence, it removes the adversary's ability to *aim*
it — reducing a targeted best-of-N bias to an unpriced, blind, slashable
no-op. The residual with-VDF deviation is sampling noise.

## C5 detail — MSTF fusion (10 000 ticks, m=4/f_s=1)

| Window | Ticks | err p99 | err max | flags==expected | holdover |
|---------|-------|---------|---------|-----------------|----------|
| ok | 1000 | 0.025 ms | 0.026 ms | 100.0% (✓) | ✓ (0 ticks) |
| spoof_authfail | 1000 | 0.002 ms | 0.002 ms | 100.0% (✓) | ✓ (0 ticks) |
| spoof_prefilter | 1000 | 0.005 ms | 0.005 ms | 100.0% (✓) | ✓ (0 ticks) |
| meacon200 | 1000 | 0.006 ms | 0.006 ms | 100.0% (✓) | ✓ (0 ticks) |
| meacon20 | 1000 | 0.008 ms | 0.008 ms | 100.0% (✓) | ✓ (0 ticks) |
| gnss_jam | 1000 | 0.007 ms | 0.007 ms | 100.0% (✓) | ✓ (0 ticks) |
| double_outage | 500 | 0.009 ms | 0.009 ms | 100.0% (✓) | ✓ (500 ticks) |
| ok2 | 3500 | 0.030 ms | 0.033 ms | 99.9% (✓) | ✓ (0 ticks) |

Spoof (+10 s) is flagged on both paths — authentication (OSNMA) when
present, plausibility pre-filter when not. The 200 ms meacon exceeds
the 50 ms pre-filter budget and is flagged on streak; the subtle 20 ms
meacon passes the pre-filter but is Marzullo-excluded from the accepted
interval and flagged after the e_s=3-tick persistent-disagreement
streak — exactly the F-21 semantics (not-used is not faulty; persistent
not-used is). GNSS jam degrades to the honest trio with the GNSS flag
carried (absence is not revalidation); the double outage engages CSAC
holdover for exactly its window with streaks frozen; the final window
shows GNSS revalidating and un-flagging after 3 in-region ticks.
Fused error stays sub-millisecond against a 50 ms budget.

## Findings that changed the spec (v0.2 → v0.2.1)

1. **F-20 [MAJOR], found while building the C1 test**: v0.2's cluster quorum
   q_w = ⌊w/2⌋+1 (= 5 of 7) over-constrains liveness — under a full
   coordinated far-drag by f=3, only 4 honest timestamps exist, so the rule
   NACKed instead of accepting the honest cluster. Revised: q_w = w − f_max
   (= 4 of 7). Safety strengthens rather than weakens: an accepted cluster
   always contains an honest member (a pure-adversary cluster is ≤ f_max <
   q_w), so T is within Δ_t/2 of true — and within honest spread whenever
   q_w honest assemble (honest cluster majority ⇒ honest median).
2. **F-21 [MINOR/spec-refinement], found building the C5 test**: classic
   smallest-interval-only Marzullo can return a sliver interval that drops
   a healthy source from the accepted set for a tick. Refined semantics
   (now MSTF §4.4): interval selection prefers the highest source count,
   tie-break minimal width; a source merely absent from the accepted
   interval is NOT faulty — flagging requires e_s consecutive ticks of
   persistent disagreement (disjoint / pre-filtered / auth-fail), and
   revalidation requires e_s consecutive in-region ticks. Without this,
   healthy sources get spuriously flagged and meacon detection conflates
   with benign interval geometry.
3. **Assembly-window sensitivity (minor, now WTP §9 guidance)**: the delivery
   window must comfortably exceed p99 latency; at w=7/f=3 the honest count
   equals q_w exactly under full drag, so liveness under that attack is the
   latency-tail-sensitive quantity. With window 2.5 s vs p99 0.76 s the
   measured accept rate stays 100%.
4. **Sim-model notes (not spec changes)**: the node clock must be modeled
   as a free-running oscillator plus fusion correction (a frozen estimate
   starves the pre-filter once time advances), and the no-VDF beacon
   adversary must evaluate the true outcome function leader(H(seed)) —
   an adversary optimizing leader(seed) withholds at random (measured
   −1.3 pp before the fix vs +13.8 pp after). Both are recorded here so
   nobody re-derives them the hard way.

## Limitations (honest scope)

- VDF modeled as an evaluation-availability oracle (the adversary can or
  cannot compute E before deciding), not as a timed computation; the
  with/without contrast is the claim being tested, not VDF internals.
- Committee sortition is a hash-order proxy for VRF; incentive layer
  (slashing magnitudes, stake weights) is not modeled — the with-VDF
  adversary is assumed rational (blind withholding is slashable for zero
  expected gain).
- No adaptive adversary corrupting committees post-revelation (suite
  overview §5's cost model remains a written argument, not simulated).
- DQP evaluates a single canonical assembler; the determinism property
  (all honest nodes compute identical quarantine sets) is true by
  construction here and still wants its TLA+ model.
- Single-evaluator, no k-reachability partition topology; partition is
  all-or-nothing per node.

## Reproduce

    python3 umbra_sim.py            # writes SIM-REPORT.md, prints summary
    seed = 20260920 (deterministic)

