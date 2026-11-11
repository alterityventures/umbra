# RFC-DQP-007 (v0.2 / v0.2.1 Archive) — Drift Quarantine Protocol

Status: archived Phase-0 draft (v0.2.1) · Supersedes v0.1 (see review F-10, F-11, F-12) · **Superseded by v0.5.0 (`../../paper/main.tex` §5)**
Suite: Umbra Temporal-Integrity Suite · Parameter table: overview §3 (v0.5.0 Table 1 in `../../paper/main.tex`)

> **v0.5.0 Supersession Deltas (`../../paper/main.tex` §5, `formal/DQP_V05.tla`, `sim/umbra_sim_v05.py`)**
> - **Guarded warn threshold & eligibility exclusion:** Sets `Δ_w > ε_src + Δ_t + e_i` (replacing the unguarded `Δ_w = 1 s`, which lay inside the `±2 s` WTP adversarial shift envelope) and renames `WARN` → `WARNED` (entered after `e_s` consecutive warn-band readings), excluding `WARNED` nodes from committee sortition eligibility.
> - **Nine-transition deterministic state machine & rolling `q`-counter:** Replaces consecutive-only `badRun` (which an alternating adversary could reset via single warn-band or offline steps) with a rolling `q`-counter that quarantines alternating drifters while preserving zero false quarantines for honest nodes (`formal/DQP_V05.tla`).
> - **Robust quarantine trigger:** Evaluates drift against combined uncertainty bounds `|C_i − T| > Δ_q + E_C + E_T` when per-reading uncertainty bounds are carried.

## 1. Abstract

DQP deterministically excludes nodes whose clocks disagree with network consensus
time T from integrity-critical roles, using **only chain-committed data**: every
honest node computes the identical quarantine set at identical heights, with no
voting, gossip-based reputation, or trusted aggregator (fix for the v0.1
undefined-quarantine-authority defect, review F-10). It separates **unreachability**
(OFFLINE — not a fault) from **clock drag** (DRIFTED — containment applies), so
honest nodes behind partitions are not punished as adversaries (review F-11). Rule
violations (late reveals, withholds) are slashing matters, explicitly not quarantine
matters (review F-12).

## 2. State definitions (deterministic, chain-derived)

For node n_i at height h, computed identically by every honest node from block
headers and certificates:

- **ACTIVE** — heartbeat data fresh and within tolerance.
- **OFFLINE** — no accepted heartbeat data for ≥ o_max consecutive heights
  (default 12). *Not a fault state.* The node is excluded from committee selection
  simply because liveness data is absent; no evidence record is created.
- **WARN** — |C_i − T| ∈ (Δ_w, Δ_q] at ≥ 1 of the last q heights.
- **DRIFTED (quarantined)** — |C_i − T| > Δ_q at ≥ q consecutive heights
  (Δ_w=1 s, Δ_q=5 s, q=3).
- **RE-ENTRY** — resync proof accepted; consistency window pending (§5).

Exclusion semantics while DRIFTED or RE-ENTRY: the node cannot be selected into
committees (sortition input excludes non-ACTIVE nodes), cannot have its samples or
proofs accepted, and its witness signatures are invalid for WTP certificates. The
chain continues to be delivered to it read-only.

## 3. Drift evidence source

Per-node clock estimates come from WTP-005 artifacts: a node's own timestamps in
accepted certificates and heartbeat records. T(h) is WTP §6.3's cluster median. No
node is ever judged by another node's local opinion — the evidence is what the chain
commits (review F-10's fix).

## 4. OFFLINE vs DRIFTED (review F-11)

An honest node behind a partition produces no data: state OFFLINE, no penalty, no
slash. It re-enters as ACTIVE automatically once its heartbeats appear in accepted
certificates again — no resync proof needed, because absence of evidence is not
evidence of drag. A node that *does* produce data, and whose data is consistently
offset beyond Δ_q, is DRIFTED: someone or something is moving its clock, and it must
re-prove itself. This separation is the difference between a protocol that survives
partitions and one that excommunicates its own honest members.

## 5. Re-entry (DRIFTED → RE-ENTRY → ACTIVE)

1. The node re-disciplines its fusion stack (MSTF-006 §6: sources, auth, holdover).
2. It posts a **resync proof**: a fresh heartbeat whose timestamp lands within Δ_w of
   the network's current T estimate, signed, plus its source-health report.
3. The node sits in RE-ENTRY for r consecutive heights (default 5) with |C_i − T| ≤
   Δ_w.
4. Automatic transition to ACTIVE; the DRIFTED episode and its length are permanent
   chain record (audit, not punishment).

Sybil-style re-entry gaming (re-sync to a malicious local majority) is bounded by the
fact that T is defined network-wide by WTP certificates (§3): there is no local
majority to re-sync to short of the drag attack itself.

## 6. What quarantine is NOT

- Not a response to protocol violations: late beacon reveals, withheld signatures,
  invalid samples → **slashing table** (CREB-002 §7), never quarantine (F-12).
- Not a reputation system: no scores, no gossip, no subjective weights.
- Not a safety mechanism: safety under f < ⌈w/2⌉ holds regardless; quarantine is
  *containment and hygiene* — it removes dragged noise from committees and evidence
  streams, keeping Δ_t clusters tight and alerts meaningful.

## 7. Enforcement split (normative table)

| Condition | Mechanism | Authority |
|-----------|-----------|-----------|
| Clock beyond Δ_q for q heights | quarantine (this RFC) | chain-derived, deterministic |
| Clock beyond Δ_w (warn) | evidence record only | chain-derived |
| Unreachable for o_max heights | OFFLINE, no penalty | chain-derived |
| Late/withheld reveal, bad sample | slash (CREB-002 §7) | consensus verdict on violation |

## 8. Security properties

- **Containment corollary (overview §5):** quarantined nodes are excluded from the
  selection universe, preserving the premises of WTP's Lemma 2 and the drag-cost
  theorem. A dragged node becomes a spectator.
- **No weaponization:** an adversary gains nothing by dragging one node — the node
  is removed from evidence streams, and its misbehavior is recorded as data.
- **Partition tolerance:** honest isolated nodes are OFFLINE, unsanctioned, and
  re-enter without ceremony.
- **Determinism:** identical quarantine sets at identical heights on all honest
  nodes; no new trust assumptions introduced.

## 9. Parameters

o_max=12 heights, Δ_w=1 s, Δ_q=5 s, q=3, r=5. Cadence dependence: with 30 s
heartbeats, quarantine triggers in ~90 s of sustained >5 s drift; re-entry ~150 s
after proof. These are profile tunables (overview §3), not protocol constants.

## 10. Open questions

1. Δ_q vs Δ_t coupling: should quarantine tolerance track the live cluster width?
2. Height-based vs wall-clock-based o_max under long partitions (prefer height —
   clock-freedom applies here too).
3. TLA+ model: state machine over certificate streams (invariants: monotonic state
   transitions; ACTIVE ⊆ within-Δ_w set when premises hold).

## 11. References

Dolev et al. (1986); Srikanth–Toueg (1987); Algorand committee hygiene practices;
BFT partition literature (Cachin–Vukolić 2017 survey).