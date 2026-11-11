# RFC-MSTF-006 (v0.2 / v0.2.1 Archive) — Multi-Source Time Fusion

Status: archived Phase-0 draft (v0.2.1) · Supersedes v0.1 (see review F-5, F-6, F-7, F-8, F-9) · **Superseded by v0.5.0 (`../../paper/main.tex` §3)**
Suite: Umbra Temporal-Integrity Suite · Parameter table: overview §3 (v0.5.0 Table 1 in `../../paper/main.tex`)

> **v0.5.0 Supersession Deltas (`../../paper/main.tex` §3, `formal/MSTF_HOLD.tla`, `sim/umbra_sim_v05.py`)**
> - **Acceptance-region fusion:** Replaces atomic-subinterval Marzullo selection with the full acceptance region `R = {x : N(x) ≥ m − f_s}` and output `C_i = midpoint(hull(R))`, `e_i = ε_src` (or half-width bound), collapsing MSTF and WTP onto one coverage rule.
> - **Holdover uncertainty widening:** Replaces static `±Δ_src` during oscillator holdover (`s_D`) with explicit linear drift widening `Δ_src(τ) = Δ_src^(0) + ρ·τ`, preventing pre-filter starvation when external references recover after prolonged jamming (`formal/MSTF_HOLD.tla`, 2 h starvation control in `sim/umbra_sim_v05.py`).
> - **Pre-filter budget at `m = 2f_s + 2`:** Clarifies the safety/liveness budget split when one source is jammed and `f_s` sources spoof near the pre-filter edge.

## 1. Abstract

Each node maintains a trustworthy local clock by fusing m ≥ 2f_s+1 independent,
authenticated time sources and computing a Marzullo-style interval intersection.
With at most f_s faulty (spoofed, jammed, or meaconed) sources, the fused clock stays
within the honest sources' error ε_src of true time, and shifting it further requires
defeating f_s+1 independent references. The output feeds WTP-005 (witness
timestamps) and DQP-007 (drift reference). This document specifies source classes,
independence requirements, the fusion algorithm, spoof/meacon handling, holdover,
and deployment profiles.

## 2. Source classes

| Class | Example | Auth / integrity | Nominal accuracy |
|-------|---------|------------------|-------------------|
| s_A — GNSS | GPS/Galileo/BeiDou multi-constellation | Galileo OSNMA (signed nav); no equivalent yet for GPS SIS — plan for NTS-class GNSS auth where available | ~100 ns |
| s_B — terrestrial network | PTP / IEEE 1588-2019 (Annex P security), or NTS (RFC 8915) over the data network | authenticated time exchange, hardware timestamping | ~µs–ms |
| s_C — non-GNSS radio | LEO timing service, eLoran | provider-dependent; **see §3 independence rule** | ~µs–ms |
| s_D — local oscillator | CSAC (chip-scale atomic clock) or disciplined OCXO | physical, tamper-evident | holdover: ~µs/day (CSAC) |

## 3. Independence rule (new in v0.2)

Independence is defined on the **stratum-1 upstream**, not the radio path: within one
fusion set, no two sources may share a declared primary reference. Notably, many LEO
timing services are themselves GNSS-disciplined upstream — such a service paired with
s_A provides path diversity against jamming but **no** independence against spoofing,
and must not be counted toward m for spoof-tolerance purposes (review F-8). Each
deployment profile declares the traceability tree; a shared upstream collapses the
pair to one effective source for f_s accounting.

## 4. Fusion algorithm

Inputs: per source j, an interval I_j = [a_j, b_j] (offset estimate with reported or
profile-assigned uncertainty) plus authentication state.

1. Reject any source failing authentication (OSNMA signature, PTP/NTS auth).
2. Plausibility pre-filter: discard sources whose interval excludes the node's
   current clock estimate ± Δ_src (protects the oscillator from a cold-start wild
   source and flags step-attacks; Δ_src is ms-class — see review F-6). The anchor
   is the node's live clock estimate (free-running oscillator + fusion
   correction), which advances between fusions.
3. Compute the **accepted interval**: among atomic intervals covered by ≥ m − f_s
   sources, select the one with the **highest source count**, tie-break minimal
   width (selection policy per sim finding F-21 — classic smallest-interval-only
   Marzullo can return slivers that spuriously "drop" healthy sources); output
   the interval midpoint as the fused clock C_i.
4. A source merely absent from the accepted interval is **not faulty** (F-21).
   Flagging requires e_s consecutive ticks of persistent disagreement (disjoint
   from the accepted interval, pre-filtered, or auth-failure); revalidation
   requires e_s consecutive in-region **shadow observations** — flagged sources
   are held out of fusion but still observed against the accepted interval
   (F-23: without shadow observation, exclusion is permanent, because a held-out
   source can never earn the in-region ticks revalidation demands). Default
   e_s = 3.
5. **Slew, never step**: C_i adjusts via monotonic slew only. A backward step is
   itself an attack signature (review F-9); if the computed correction exceeds the
   slew limit, the node logs a time-fault event and enters holdover review (§6).

Marzullo bounds (corrected per review F-24, machine-checked by TLC over all
interval assignments): with m sources and at most f_s faulty (m ≥ 2f_s+1),
every point covered by ≥ m − f_s sources lies within ε_src of true time (any
such point is covered by ≥ m − 2f_s honest sources, whose intervals are within
ε_src of true time), hence so are the accepted interval and the fused clock.
The v0.2 sentence "the accepted interval is contained in the honest sources'
mutual intersection" is **false** — honest intervals need not intersect at all
(TLC counterexample: honest [−2,0] and [−1,0]... with est miscalibrated the
accepted max-count point can sit outside the honest mutual intersection);
the ε_src-containment form above is what the mechanism actually guarantees.
This replaces the v0.1 point-median (review F-7) and inherits four decades of
NTP operational history.
Simulated (Phase-0, 10 000 ticks, 8 windows): spoof rejected on both auth and
pre-filter paths; 200 ms meacon flagged via pre-filter; 20 ms meacon flagged via the
e_s-streak after Marzullo exclusion; GNSS jam degrades to the honest trio with the
flag carried; double outage holds over on CSAC for exactly its window; recovery
revalidates GNSS in e_s ticks. Fused error ≤ 0.033 ms throughout (Δ_src budget
50 ms). Formal: see formal/MSTF.tla (InvHonestKept, InvLemma1 verified).

## 5. Spoof and meacon handling

- **Spoof (false signal):** authentication rejects it outright where available
  (OSNMA). Where auth is unavailable, a spoof presents as a consistent outlier; §4
  step 3 excludes it provided m ≥ 2f_s+1 holds.
- **Meacon (delayed replay of authentic signal):** authentication passes — this is
  the point of the attack (review F-9). Detection is by disagreement: a meaconed
  source's interval sits offset from the remaining intersection and gets excluded by
  §4.3. Additional front-end checks (DoA plausibility, unexpected step in reported
  offset) are recommended practice, not protocol requirements.
- **Jam (denial):** the source simply vanishes; fusion continues over the rest.
  Sustained loss across all radio sources triggers holdover (§6).

## 6. Holdover

If fewer than m − f_s sources remain (e.g., GNSS jammed, fiber cut), the node enters
**holdover**: s_D disciplines the clock and a holdover flag is attached to every
timestamp the node emits. Holdover drift budget: CSAC-class ≈ 1 µs/day ⇒ a node can
witness for days; the flag lets WTP consumers weigh such timestamps. Exit holdover
when authentication-valid sources ≥ m − f_s resume agreeing within Δ_src.

## 7. Profiles

| Profile | m | f_s | Sources | Environment |
|---------|---|-----|---------|-------------|
| Default | 4 | 1 | GNSS + PTP/NTS + LEO + CSAC | benign |
| Hardened | 6 | 2 | + eLoran or second PTP domain, + OCXO | contested / GNSS-denied |

Contested-environment guidance: assume regional GNSS spoofing can hit s_A and any
GNSS-traceable s_C simultaneously; the independence rule (§3) is what keeps the
effective f_s honest.

## 8. Security properties

- **Spoof tolerance:** f_s faulty sources cannot move C_i outside the honest
  intersection (Lemma 1, overview §5).
- **Meacon detection:** via disagreement + slew-only discipline.
- **No single point of time-trust:** any one source, including the local oscillator,
  can be excluded without halting.
- **Tamper-resistant execution:** fusion is specified as fixed logic suitable for
  FPGA/ASIC implementation; the algorithm is deterministic given source intervals.

## 9. Open questions

1. Auto-calibration of per-source uncertainty intervals from observed stability.
2. OSNMA-equivalent authentication maturity per constellation (GPS SIS auth status).
3. Formal TLA+ model of §4 (invariant: accepted interval ⊆ honest intersection).

## 10. References

Marzullo & Owicki (1984); IEEE 1588-2019 incl. Annex P; RFC 8915 (NTS); RFC 5905
(NTP v4); Galileo OSNMA ICD; Dolev, Lynch, Pinter, Stark, Weihl (1986) approximate
agreement; CSAC holdover literature.