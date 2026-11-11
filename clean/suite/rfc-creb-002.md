# RFC-CREB-002 (v0.2 / v0.2.1 Archive) — Commit-Reveal Entropy Beacon (drag-proof network randomness)

Status: archived Phase-0 draft (v0.2.1) · Supersedes v0.1 "Commit-Reveal Entropy Binding"
(see review F-3, F-4, F-12: grinding, last-revealer bias, enforcement split) · **Superseded by v0.5.0 (`../../paper/main.tex` §6)**
Suite: Umbra Temporal-Integrity Suite · Parameter table: overview §3 (v0.5.0 Table 1 in `../../paper/main.tex`)

> **v0.5.0 Supersession Deltas (`../../paper/main.tex` §6)**
> - **Self-certifying VRF shares (`RANDAO + VDF`):** Replaces two-phase commit-reveal of `H(sk_j ‖ Block_{t−1})` (whose `pk_j → sk_j` link lacked non-interactive public verification without revealing `sk_j`) with single-phase VRF-verifiable reveals `share_j(t) = VRF(sk_j, H("creb", t, Block_{t−1}))`, eliminating the commit phase.
> - **Explicit wall-clock VDF & sortition look-back bounds:** Replaces unitless `t_VDF ≥ 2·Δ_R` with wall-clock `t_VDF ≥ 2Δ_R · t_block` and explicit committee look-back `k ≥ Δ_R + ⌈t_VDF / t_block⌉` heights so `E_{h−k}` is finalized before height `h`.
> - **Scoped withholding claim:** States precisely that the VDF makes withholding *blind* (adversaries cannot condition reveal/withhold decisions on the post-VDF beacon output), while multi-seat skipping/resetting remains bounded only in combination with slashing.

## 1. Abstract and scope correction

CREB defines the network's **randomness beacon** E_t: the collective randomness that
drives committee and leader selection (WTP-005 §3, CHT-008 §3). v0.1 conflated two
different objects: (a) a *beacon* — public, unpredictable, unbiasable-at-the-margin
randomness — and (b) *workload samples* from probabilistic hardware (the deferred
PoE-001). This document specifies (a) only. Workload sampling is out of scope, and
grinding is acceptable there (choosing your best sample out of many *is* the work);
it is fatal here (review F-3). The v0.1 title's "binding" work survives as the
position-binding construction in §4.

## 2. Requirements on a beacon

Unpredictable before finality; unbiasable up to a bounded, priced withholding attack;
position-bound (replay/drag-proof); available (liveness under f < N/3 for the
threshold variant); grind-resistant (no validator can improve its expected
committee/leader outcomes by strategic behavior beyond the withholding bound).

## 3. Share construction (grinding eliminated — review F-3)

v0.1 let validators commit an arbitrary sample s, which permits offline grinding:
draw many, commit the favorable one. v0.2 removes the choice entirely:

    share_j(t) = H(sk_j ‖ Block_{t−1})

deterministic per (key, position). A validator cannot grind without rotating sk_j —
and key rotation is rate-limited and slashable-for-cause (identity-layer dependency,
overview §6). Physical entropy can seed sk_j at enrollment; per-position randomness
is purely a function of the key and the chain, so there is nothing to select among.
Unpredictability to an outsider holds as long as ≥ 1 committee share is unrevealed
(standard for beacon compositions; the VDF in §5 bounds the last-revealer's leverage
even then).

## 4. Position binding (survives from v0.1, tightened)

Commitment c_j = H(share_j(t) ‖ Block_{t−1}) is embedded in block t−1's commitment
set; the reveal must satisfy it at exactly position t. A share validates only at its
own position: replay at t′ ≠ t fails the binding (H includes Block_{t−1}); drag
across windows fails the same way. This is the drag/replay immunity of v0.1, kept
with the notation fixed to actually type-check (v0.1's LaTeX mangled H(s |n| Block_t)
into a table row — cosmetic casualty of the strip).

## 5. Aggregation and the last-revealer (review F-4)

    seed_t = H(sort ∪ share_j(t) : revealed, valid)      (all-and-only canonical set)
    E_t     = VDF(seed_t)                                (delay t_VDF ≥ 2·Δ_R)

Properties, honestly stated:

- **Withholding bias (discouragement attack):** the last revealer sees all other
  shares and can withhold to veto a disliked seed_t. It cannot choose the outcome
  among outcomes it permits — one bit of influence at most, and only by paying the
  slashing penalty (§7) and losing rewards. With VDF delay ≥ 2·Δ_R the withholder
  cannot evaluate E_t before deciding, so the attack becomes untargeted and
  unprofitable at margin (RANDAO literature's standard result; this is bias
  *bounding*, not elimination — the doc claims only the bound).
  Measured (Phase-0 sim, 2000 rounds, adversary holding committee seats in 73% of
  rounds): without VDF delay the strictly-gain withholder lands the leader in the
  adversary set 28.1% of the time vs 14.3% fair share (+13.8 pp, ≈2×); with the
  VDF delay the same adversary is blind at decision time and the rate is 15.6% —
  within 2σ of fair. Rational strategy collapses to reveal; the beacon never
  stalled across 2000 rounds (availability over completeness, §5 liveness).
- **No selection grinding:** shares are deterministic (§3), so there is no commit-
  time choice at all.
- **Liveness:** mandatory-reveal-with-slack (§7) plus the height-based window keeps
  the beacon live under f < ⌊w/2⌋ faults per committee; the seed tolerates up to
  ⌊w/2⌋ withheld shares by construction (canonical set = revealed set, committed as
  "all revealed valid shares" — availability over completeness).

## 6. Reveal window

Δ_R = 8 heights (chain units, never seconds — CHT-008 §2 invariant 2). Windows
overlap: commitment for t+1 may occur before reveal of t completes; E_{t−k} for
committee/leader use is final k ≥ 1 positions before selection consumes it
(WTP §3 circularity fix).

## 7. Slashing table (enforcement split — review F-12)

| Violation | Penalty | Notes |
|-----------|---------|-------|
| No reveal by end of window | slash (fixed, e.g., participation bond fraction) | not quarantine |
| Invalid share (binding fail) | slash (larger) | also DQP evidence of *node compromise* worth auditing |
| Key rotation within cooldown | slash | grinding defense (§3) |
| Withholding (reveal omission with evidence of possession) | slash + seed proceeds without share | one-bit bias priced |

Clock trouble is never a slashing matter: a node that misses its window while
DRIFTED/OFFLINE under DQP-007 has its shares handled by the availability rule above;
the split keeps honest partition victims unslashed (DQP §4).

## 8. Alternative: threshold-BLS beacon (drand-style)

Where threshold setup is acceptable: committee runs distributed key generation;
partial BLS signatures on (Block_{t−1}) aggregate at t-of-w threshold — no commit,
no reveal, no withholding leverage at all, bias only at the f ≥ t compromise level.
Trade-off: setup ceremony complexity vs. one-bit withholding bound. Recommended as
the production target; commit-reveal (§3–§6) as the bootstrap and the
no-ceremony fallback. Both produce E_t through the same VDF position-binding tail.

## 9. Security properties summary

Unpredictable (≥1 unrevealed share + VDF); grind-resistant (no choice); position-
bound (drag/replay-proof); bias bounded and priced (withholding, §5); liveness
under ⌊w/2⌋ share loss; enforcement split from clock pathology (§7).

## 10. Open questions

1. VDF parameter migration (t_VDF as a function of Δ_R and future hardware).
2. Threshold setup for dynamic committees (proactive DKG refresh cadence).
3. Formal bias analysis of the height-overlapping windows (sim measure 4, overview
   §7.4).
4. PQ story: VDFs are hash-based (fine), BLS is not — track PQ-agile threshold
   signatures.

## 11. References

Boneh et al. (2018) VDFs; RANDAO bias literature; drand threshold beacon (BLS);
Algorand sortition; commit-reveal randomness prior art (including Lenstra–Wesolowski
for unbiasable beacon constructions).