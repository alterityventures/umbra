# RFC-WTP-005 (v0.2 / v0.2.1 Archive) — Witnessed Timestamp Protocol

Status: archived Phase-0 draft (v0.2.1) · Supersedes v0.1 (see review F-1, F-2, F-13, F-15, F-16) · **Superseded by v0.5.0 (`../../paper/main.tex` §4)**
Suite: Umbra Temporal-Integrity Suite · Parameter table: overview §3 (v0.5.0 Table 1 in `../../paper/main.tex`)

> **v0.5.0 Supersession Deltas (`../../paper/main.tex` §4, `formal/WTP.tla`, `sim/umbra_sim_v05.py`)**
> - **Scheduled height-boundary heartbeat `t_h`:** Witnesses timestamp the deterministic boundary instant `t_h` rather than arbitrary packet-arrival instants, cleanly separating honest delivery skew `δ_skew` (a certificate-availability condition) from the consensus timestamp error bound `|T(h) − t_h| ≤ ε_src + Δ_t`.
> - **Minimal-occupied-width tie-break:** Tie-breaking among maximum-cardinality `Δ_t`-clusters selects minimal occupied width (`max − min` of cluster members) before earliest midpoint, defeating the `w = 7, f = 3` planted-cluster bias (`−2001.95 ms` → `−0.03 ms` in `sim/umbra_sim_v05.py`).
> - **Equivocation slashing & sound witness definition:** Enforces at most one signed timestamp per witness seat per height (with equivocation slashing) and defines a *sound witness* explicitly; notes the algebraically exact identity `q_w = w − f_max = ⌊w/2⌋ + 1` for all `w` (`f_max = ⌈w/2⌉ − 1`).

## 1. Abstract

WTP establishes **network consensus time** T(h) as a chain artifact: witness
committees, selected by VRF sortition from beacon output, timestamp canonical
heartbeat events; each block commits the accepted cluster median of the previous
block's heartbeat. Consensus time is byzantine-robust (dragging it requires
corrupting a majority of a randomly-selected committee) and liveness-safe (a single
wild witness cannot veto an event — the v0.1 spread rule is replaced). Block
timestamps carry audit meaning only; validity and ordering never consult wall-clock
time (CHT-008).

## 2. Objects

- **Event e**: any record needing temporal anchoring (heartbeat, commitment, beacon
  reveal). Events are content-addressed: e = (type, height, payload, H(payload)).
- **Heartbeat event**: the per-height canonical event every committee timestamps;
  the ledger's metronome.
- **Witness committee W_h**: nodes selected to timestamp the heartbeat at height h.
- **Consensus time T(h)**: accepted cluster median for the heartbeat at h (§6.4).

## 3. Committee selection (fixes review F-15)

W_h is selected by **VRF sortition** over beacon output from an earlier height:
role_key_j(h) = VRF(sk_j, H("witness", h)) with membership determined by comparing
role_key weight against the target committee size w (Algorand-style). Properties:
deterministic verifiability (anyone can check a membership proof), unpredictability
(committee for h unknown until beacon E_{h−k} is final, k ≥ 1 — breaking the v0.1
circularity of selecting from the value being finalized at the same position), and
secrecy until action (membership proofs are revealed with the signature itself).
Identity/stake weighting is an integration dependency (overview §6).

## 4. Per-witness timestamping

On observing heartbeat event e_h, each j ∈ W_h emits σ_j = Sig_j(e_h, t_j, holdover_j)
where t_j is the node's fused clock reading (MSTF-006 §4) at signature time and
holdover_j its holdover flag. Timestamps are **broadcast over gossip to the whole
network, never privately to any aggregator** (review F-13): assembly is open, so
withholding or selective disclosure is detectable by third parties rather than a
quiet attack.

## 5. Assembly (anyone may assemble)

A **timestamp certificate** for e_h at height h is any set C of ≥ q_w valid
signatures, where **q_w = w − f_max** and f_max = ⌈w/2⌉−1 is the worst byzantine
count the safety bound permits (w=7 ⇒ q_w=4; w=5 ⇒ q_w=3). Rationale (sim finding
F-20, 2026-09-20): the earlier ⌊w/2⌋+1 quorum over-constrained liveness — under a
full coordinated drag by f_max witnesses only w−f_max honest timestamps exist, and
the rule NACKed instead of accepting the honest cluster. Safety is not weakened:
a pure-adversary cluster has ≤ f_max < q_w members, so any accepted cluster
contains at least one honest witness, bounding T within Δ_t/2 of true; and
whenever ≥ q_w honest witnesses assemble, they form the largest cluster and the
median is honest.

Certificates are order-independent: the protocol prescribes one canonical
assembly (sorted by signer id), so all honest nodes compute the same result.

## 6. Cluster-quorum acceptance (replaces the v0.1 spread rule — review F-1)

Given a certificate's timestamp multiset {t_j}:

1. Sort timestamps; find the **largest cluster** — a maximal run of timestamps
   within width Δ_t (window parameter, s-class; overview §3 formula).
2. Accept iff the largest cluster contains ≥ q_w timestamps (out-of-cluster
   signatures remain valid as certificate mass; out-of-cluster timestamps are
   dropped from the median and recorded as DQP-007 evidence).
3. **T(h) := median of the accepted cluster.**
4. If no cluster of width Δ_t contains q_w timestamps, the heartbeat is
   **NACKed**: T is not updated for that height; the NACK and the timestamp set are
   committed as evidence. Two consecutive NACKs raise a network-wide time-fault
   alert (this is the honest signal that something is wrong — liveness of time itself
   must be observable, not silently forced).

Liveness theorem: if ≥ w−f committee members are honest and pairwise delivery skew
is within Δ_t, a valid certificate always exists (the honest majority's timestamps
form a Δ_t-cluster). The v0.1 max−min spread rule made one byzantine witness a veto;
this rule restores majority-quorum semantics consistent with the safety bound
f < ⌈w/2⌉ (review F-2: w=7/f=3 and w=5/f=2 are the only consistent pairs).
Simulated (Phase-0, 2000 heights × 5 attack profiles): 100% accept under wild,
coordinated +3 s drag, +1.5 s sub-Δ_t drag, and f-of-w withholding, with T error
≤ honest witness spread throughout; the v0.1 rule collapsed to 27–31% under the
same attacks. Assembly-window guidance (sim finding): the delivery window must
comfortably exceed p99 latency; at w=7/f=3 the honest count equals q_w exactly under
full drag, so liveness under that attack is the latency-tail-sensitive quantity.

## 7. Commit

Each block header carries: T(h−1), the certificate commitment (BLS aggregate or
Merkle root over σ_j), and the NACK/evidence stream. Replaying any certificate at a
different height fails: signatures bind (e_h, h).

## 8. Security properties

- **Drag resistance:** moving T(h) beyond max(ε_src, Δ_t/2) requires a majority of
  W_h faulty or dragged (Lemma 2 + Theorem, overview §5).
- **Liveness under attack:** f < ⌈w/2⌉ adversarial witnesses cannot force a NACK
  (§6 liveness theorem) and cannot veto an honest majority cluster.
- **Withholding visibility:** open assembly converts signature suppression from a
  quiet bias into observable protocol misbehavior (slashing table, DQP-008 §7 —
  errata note: see DQP-007 for the enforcement split).
- **Replay/exchange resistance:** certificates are position-bound; heartbeats are
  content-addressed.

## 9. Parameters

Inherits overview §3: w=7/f=3 (light 5/2), Δ_t = max(2·p99 delivery skew, 1 s),
q_w = ⌊w/2⌋+1. Committee size vs heartbeat cadence trade-off is the main tunable:
larger w raises drag cost quadratically-ish but adds assembly latency.

## 10. Open questions

1. Optimal Δ_t estimation from live delivery-skew measurement (EWMA vs quantile).
2. Aggregation choice: BLS threshold (compact, threshold assumption) vs Merkle-of-sigs
   (transparent, larger).
3. Partial-partition behavior: cluster rule under k-split reachability (ties to DQP
   OFFLINE handling).
4. TLA+ model of §6 (invariant: accepted cluster ⊆ honest cluster when premises hold).

## 11. References

Algorand sortition (Gilad et al., SOSP 2017); approximate agreement (Dolev et al.
1986); authenticated byzantine clock sync (Srikanth–Toueg 1987); RFC 3161 /
OpenTimestamps (timestamping prior art); drand threshold beacon (aggregate
construction); Cachin–Vukolić (2017) BFT survey.