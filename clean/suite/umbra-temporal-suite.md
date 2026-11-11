# Umbra Temporal-Integrity Suite — Overview (v0.2 / v0.2.1 Archive)

Status: archived Phase-0 draft (v0.2.1) · Hardware-agnostic by design · Supersedes the v0.1 drafts embedded in `~/umbra/umbra_wp1.txt` · **Superseded for normative definitions and proofs by v0.5.0 (`../../paper/main.tex`)**.

> **v0.5.0 Supersession Note (Authoritative Spec: `../../paper/main.tex`; Audit Trail: `../../CHANGELOG.md`)**
> This document is preserved as the Phase-0 specification record referenced by `sim/umbra_sim.py` and `clean/review.md` (F-1–F-24). Later formal verification and mathematical reviews (v0.3.0–v0.5.0) refined the suite as follows:
> - **Parameter table (§3):** Adds `ε_src` (per-source error bound), `δ_skew` (honest height-boundary availability skew), `o_max` (offline grace heights), and `k ≥ Δ_R + ⌈t_VDF / t_block⌉` (sortition look-back); tightens `Δ_w > ε_src + Δ_t + e_i` (replacing the unguarded `Δ_w = 1 s`); states `t_VDF ≥ 2Δ_R · t_block` in wall-clock units; clarifies `q_w = w − f_max = ⌊w/2⌋ + 1` (resolving v0.1's `⌈w/2⌉ + 1` F-20 stall).
> - **Composition chain (§5):** Lemma 1 uses acceptance-region coverage `R = {x : N(x) ≥ m − f_s}` (`midpoint(hull(R))`) with holdover widening `Δ_src(τ) = Δ_src^(0) + ρτ` (`formal/MSTF_HOLD.tla`); Lemma 2 anchors WTP on the scheduled height-boundary instant `t_h` to give `|T(h) − t_h| ≤ ε_src + Δ_t` (separating `δ_skew` availability from timestamp error, replacing `max(ε_src, Δ_t/2)`); Claim 3 replaces the informal "superlinear drag" wording with exact hypergeometric/binomial capture tails and closed-form Chernoff sizing `w ≥ 40 ln 2 / D(1/2 ‖ φ)`.
> - **Sub-protocols:** See the v0.5.0 supersession headers in `rfc-mstf-006.md`, `rfc-wtp-005.md`, `rfc-dqp-007.md`, `rfc-cht-008.md`, and `rfc-creb-002.md`.

## 1. What this suite is

A composable set of five protocol specifications that give a distributed ledger
**temporal integrity under an adversary who can spoof time sources, jam links,
inject latency, and corrupt a minority of nodes**:

    RFC-MSTF-006  per-node clock      trustworthy local time from fused sources
    RFC-WTP-005   network time        consensus timestamps from witness committees
    RFC-DQP-007   containment         deterministic quarantine of drifted nodes
    RFC-CHT-008   ordering            clock-free validity, ordering, leadership
    RFC-CREB-002  randomness          drag-proof, grind-resistant network beacon

Design rule: **no component trusts a single clock, a single time source, or wall-clock
time for any security-relevant decision.** Ordering is chain position; time is a
consensus artifact used for audit, freshness bounds, and drift detection — never for
ordering or leader selection.

The suite assumes nothing about Umbra-style nodes: any deployment with
GNSS/PTP/CSAC-class timing hardware and an append-only hash-chained ledger can run
it. Thermodynamic samplers, EM shielding, and node economics are explicitly out of
scope (see `../deferred/`).

## 2. Unified adversary model

- The adversary controls < ⌈N/2⌉ of validator nodes (by stake-weighted count; the
  identity layer is an integration dependency, not defined here).
- Per witness committee of size w, corrupts f < ⌈w/2⌉ members.
- Per time-source set of size m, spoofs/jams f_s with m ≥ 2f_s+1.
- Capabilities: GNSS spoofing and meaconing (delayed replay of authentic signals),
  RF jamming, selective latency injection on any subset of links, message replay,
  physical capture of individual nodes. Cannot break H (SHA-256 or PQ-agile
  successor), signatures, or VDFs.
- Adaptive: may corrupt after seeing committee selections, within the VRF-sortition
  secrecy window.

## 3. Parameters (locked, consistent)

| Parameter | Meaning | Default | Notes |
|-----------|---------|---------|-------|
| m / f_s | sources / tolerated faulty sources | 4 / 1 | hardened profile 6 / 2 |
| Δ_src | per-source plausibility window | 50 ms | calibrate to deployment; ms-class |
| w / f | witness committee / byzantine bound | 7 / 3 | light profile 5 / 2; always f < ⌈w/2⌉ |
| Δ_t | witness cluster width | max(2·p99 delivery skew, 1 s) | s-class; formula, not magic |
| q_w | cluster quorum | w − f_max (v0.2.1, F-20) | = 4 of 7; honest-count floor |
| Δ_w / Δ_q | DQP warn / quarantine thresholds | 1 s / 5 s | vs consensus time T |
| q / r | quarantine confirmations / re-entry blocks | 3 / 5 | hysteresis + backoff |
| e_s | MSTF flag/revalidation streak | 3 ticks | F-21/F-23 semantics |
| Δ_R | beacon reveal window | 8 blocks | chain units, never seconds |
| t_VDF | VDF delay | ≥ 2·Δ_R | prevents reveal-grinding of E |

One δ no longer serves three unrelated jobs (v0.1 defect, see review F-6).

**Phase-0 status (2026-09-20): all five exit criteria below PASS under the v0.2.1
semantics — see sim/umbra_sim.py and sim/SIM-REPORT.md** (C1 worst-case accept
100% vs v0.1 rule 27%; C2 drag byte-identical, 50/50 replays rejected; C3 zero
false quarantines, dragged node quarantined h22 re-entered h44; C4 with-VDF bias
within 2σ while no-VDF shows +13.8 pp; C5 all attack windows 100% flag-correct,
fused error ≤ 0.033 ms). Simulation also surfaced three spec changes now folded
in: F-20 (q_w), F-21 (Marzullo selection policy + streak flagging), F-23 (shadow
revalidation).

## 4. What T actually is

Network consensus time **T(h)** = accepted cluster-median of the heartbeat event
for block h−1 (WTP §6.4). This is the single drift reference DQP consumes. Block
timestamps carry audit meaning; they never gate validity (CHT §5).

## 5. Composition (the lemma chain the v0.1 drafts implied but never wrote)

- **Lemma 1 (fusion, MSTF-006).** If at most f_s of m sources are faulty
  (m ≥ 2f_s+1) and honest sources report UTC within ε_src, then any point
  covered by ≥ m−f_s sources is covered by ≥ m−2f_s honest sources and hence
  lies within ε_src of UTC — and so do the accepted interval and the node's
  fused clock. Shifting the fused clock by more than ε_src requires corrupting
  f_s+1 sources. (F-24-corrected form; machine-checked — the stronger
  "accepted interval ⊆ honest mutual intersection" reading is false.)
  Formal: formal/MSTF.tla (exhaustive, 144k states).
- **Lemma 2 (committee time, WTP-005).** If ≥ w−f honest witnesses satisfy Lemma 1
  and inter-witness delivery skew is within Δ_t, then the accepted cluster median
  is within max(ε_src, Δ_t/2) of UTC, and dragging it further requires making ≥
  ⌊w/2⌋+1 committee members faulty or dragged.
  Formal: formal/WTP.tla (exhaustive over all timestamp assignments, liveness +
  safety under any tie-break).
- **Theorem (drag cost).** Because committees are selected by VRF sortition from
  beacon randomness, dragging T(h) beyond bounds requires corrupting a majority of a
  randomly selected committee after its selection becomes known — cost grows with
  committee count and selection secrecy, i.e., superlinear in N (committee-sampling
  analysis à la Algorand; see Cachin–Vukolić BFT survey for the framing).
- **Corollary (containment, DQP-007).** Nodes failing Lemma 1 enter chain-derived
  quarantine; their exclusion preserves Lemmas 2–3's premises. A dragged node is a
  spectator. Formal: formal/DQP.tla (full state graph: no-false-quarantine,
  containment, re-entry invariants verified).
- **Corollary (ordering, CHT-008).** Chain-position ordering is unaffected by any
  of the above; drag attacks degrade audit metadata, never validity or order.
- **Corollary (beacon, CREB-002).** E_t is position-bound, grind-resistant, and
  VDF-delayed, so committee/leader selection inherits only the bounded withholding
  bias of §6 there.

Proof obligations for ratification: formalize Lemmas 1–2 in TLA+; the theorem's cost
model needs a written probabilistic argument (committee-sampling literature), not a
sketch.

## 6. Dependencies and versioning

- Suite-external integration points (flagged, not specified): validator identity and
  stake (for sortition weights and slashing), gossip transport (DPRT-style multipath
  is a deployment practice, not a suite dependency), and post-quantum agility of H
  and signatures.
- Each RFC is independently versioned; this overview pins the cross-references and
  the shared parameter table. Changes to §3 require a suite version bump.

## 7. Phase-0 simulation exit criteria (adapted from the original roadmap)

A discrete-event simulation must demonstrate, with adversarial clock/delay/withhold
injection:
1. Cluster-accept rate ≥ 99% of heartbeat events with f of w committee members
   adversarial (WTP liveness under F-1 fix).
2. Zero order changes under any pure drag attack (CHT conformance).
3. Drift false-positive rate ≈ 0 for honest nodes behind simulated partitions
   (DQP OFFLINE vs DRIFTED separation).
4. Measured beacon withholding bias within the bound predicted by CREB §6, with and
   without VDF delay.
5. Fusion correctly discards a spoofed GNSS source and a meaconed (delayed authentic)
   source in m=4/f_s=1 profile.

Cost at simulation scale: a laptop and a few weeks, not $80–120k — that budget was
for a hardware-adjacent Phase 0 that is no longer in scope.

## 8. Reading order

MSTF-006 → WTP-005 → DQP-007 → CHT-008 → CREB-002, then `../review.md` findings
F-1…F-23 for the audit trail of every change from v0.1.