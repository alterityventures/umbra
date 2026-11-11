# RFC-CHT-008 (v0.2 / v0.2.1 Archive) — Clock-Free Ordering & Conformance (Chain-Position Ordering)

Status: archived Phase-0 draft (v0.2.1) · Supersedes v0.1 (see review F-14: novelty claims rescoped) · **Superseded by v0.5.0 (`../../paper/main.tex` §4.1 & Appendix B)**
Suite: Umbra Temporal-Integrity Suite · Parameter table: overview §3 (v0.5.0 Table 1 in `../../paper/main.tex`)

> **v0.5.0 Supersession Deltas (`../../paper/main.tex` §4.1 & App. B, `formal/CHT_V02.tla`, `formal/CHT_CERT.tla`)**
> - **FLP reconciliation (safety vs. liveness clocks):** Refutes the blanket v0.2 claim that consensus proceeds "with no time-based timeouts at all" (`formal/CHT_V02.tla` exhibits the 1-state silent-leader stall). Restates the conformance rule cleanly: **no *safety* decision (block validity, acceptance, ordering) reads a clock**, while **liveness-only local elapsed-time timers** depose silent leaders under standard partial synchrony (DLS88).
> - **Quorum timeout certificates & empty-block force-close:** Specifies `q_w`-quorum timeout certificates (`formal/CHT_CERT.tla`) to advance the ranked-leader ladder and force-close stalled heights with an empty block without consulting consensus or wall-clock timestamps for safety.

## 1. Abstract

CHT is two things. First, a **conformance specification**: the invariant that no
security-relevant decision in the stack consults wall-clock time — ordering is chain
position, validity windows are expressed in chain units, leadership is sortition.
Second, the mechanism that realizes it: **ranked-leader VRF sortition** with
fallback, so consensus proceeds with no time-based timeouts at all. v0.1 claimed
novelty for "ordering by chain position" — that is what every blockchain already
does (review F-14); the genuine content is the systematic exclusion of clocks from
every decision surface and the timeout-free fallback ladder.

## 2. Normative conformance invariants (the actual contribution)

A conforming protocol MUST NOT:

1. Use local or consensus wall-clock time to order events, select leaders, or
   validate records. Chain position is the only ordering authority.
2. Express validity windows (reveal windows, challenge windows, heartbeat
   intervals) in seconds. All windows are **heights** (blocks). (Cadence
   recommendations may be stated in seconds for human planning; conformance means
   the protocol logic never reads a clock for enforcement.)
3. Use arrival time or first-heard-of-time as an input to any deterministic rule.
   (Gossip ordering is transport detail; canonicalization is by content + position.)
4. Treat block timestamps (WTP-005 T(h)) as anything but audit metadata and drift
   evidence.

A conforming protocol SHOULD provide a static argument (audit or proof) that each of
these holds for every rule it defines. CHT is the checklist the rest of the suite
was audited against.

## 3. Leader selection — ranked sortition, no timeouts

For height h+1, every node computes leader rank from beacon randomness:

    rank_j(h+1) = H(E_{h−k} ‖ "leader" ‖ j)   (or VRF over the same, for secrecy until action)

Leadership ladder: node with the smallest rank produces; if the block does not
arrive by the point the chain has advanced past a **height threshold** (e.g., the
ladder advances when the network accepts any of the next l_max ranked proposals for
h+1), selection falls to rank 2, then rank 3, … — no node ever waits on a timer to
decide anything. Fork-choice resolves simultaneous valid proposals by the ladder
rank, then by tie-break hash, both chain-derived.

Properties: deterministic; unpredictable before E_{h−k} final; ungrindable beyond the
beacon's own bounds (CREB-002); adaptive-corruption resistance inherited from VRF
secrecy until action. This is standard sortition composition (Algorand et al.); the
suite's delta is the **timeout-free fallback**: patience is measured in heights, so
a time attack has nothing to attack.

## 4. Event ordering

Events are ordered by (chain position, intra-block canonical order). Canonical
order is deterministic serialization of the block's event set (e.g., Merkle-tree
lexicographic order). Delay attacks can push a submission to a later position at
worst — they can never reorder committed history nor jump a delayed submission ahead.

## 5. Where time is allowed

T(h) (WTP-005) serves: audit trails, freshness *heuristics* (a UI may display "this
looks stale"), drift detection (DQP-007's input), and nothing else. This document is
the normative boundary: time informs observers, never rules.

## 6. Security properties

- **Order-immunity:** reordering committed events requires breaking H or the
  signature chain; clocks are not an attack surface because they are not an input.
- **Selection-immunity:** leader/committee selection is a function of beacon
  output only; drag attacks on clocks cannot touch it.
- **Liveness without clocks:** the ladder guarantees progress at the pace of the
  slowest honest path, not of any timer an adversary can stretch.

## 7. Conformance audit of the suite (v0.2)

| Spec | Clock inputs in rules? | Verdict |
|------|------------------------|----------|
| MSTF-006 | builds a clock; consumes no consensus time in its logic | conformant (clock *source*) |
| WTP-005 | produces T(h) as audit/evidence artifact; acceptance rule uses only timestamp *values within a certificate*, not local clocks | conformant |
| DQP-007 | consumes T(h) — as evidence for state transitions, not ordering/selection | conformant (audited: quarantine is role-exclusion, not history rewrite) |
| CREB-002 | reveal window in heights; beacon output position-bound | conformant |

## 8. Open questions

1. Ladder depth l_max vs finality latency under leader outages (sim parameter).
2. Should the ladder advance on height threshold alone, or also on NACK evidence
   (WTP §6.4) to avoid deadlock pathological cases?
3. Interaction with DAG-structured ledgers (position partial order) — future scope.

## 9. References

Algorand (Gilad et al. 2017); Hashgraph/other leaderless orderings (for the
position-ordering landscape); Bitcoin/ethereum block ordering (standard practice
this spec formalizes the clock-free subset of); Boneh et al. (2018) VDFs.