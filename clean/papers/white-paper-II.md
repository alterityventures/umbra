# Project Umbra XX — White Paper II (cleaned v0.1 record)

Technical Architecture & Cyber-Defense Specification — The Detailed Edition
Source: umbra_wp1.txt lines 203–541 + Appendix A threat matrix (555–725), artifacts
stripped. Historical record of the v0.1 technical claims. Known defects are listed
in the review notes at the end (added 2026-09-20); the superseding protocol work is
in ../suite/.

## 0. Document Scope & Notation

Formalizes the Umbra XX architecture: a decentralized probabilistic compute network
(DePIN) built on room-temperature thermodynamic compute, a three-tier node
architecture, an immutable witnessed-timestamp ledger, and a defense-in-depth
electromagnetic and temporal security model.

Notation: N nodes with quorum threshold K; T = consensus time (median of witnessed
timestamps); H = collision-resistant hash; σ_x = threshold signature over x;
E = true physical entropy source; PoE = Proof-of-Entropy.

## 1. System Model & Trust Assumptions

### 1.1 Nodes
Each node is an autonomous, off-grid, EM-shielded compute unit:
- Sampler tier: room-temperature thermodynamic compute (Normal CN101-class, digital
  CMOS) for probabilistic sampling.
- Enforcer tier: dual-redundant custom FPGAs for deterministic validation, crypto,
  networking, timing.
- Sentinel tier: neuromorphic co-processor for always-on anomaly/EMI/tamper
  detection.
- Power: solar + LiFePO4 battery + green hydrogen fuel cell.
- Cooling: closed-loop liquid; waste heat drives desalination.
- Comms: dual redundant paths — fiber (PTP) + LEO/GEO satellite.

### 1.2 Trust assumptions
Semi-honest majority, byzantine minority: consensus secure against f < (N−K)
byzantine nodes. Adaptive adversary: GNSS spoofing, RF jamming, EM injection,
delay/replay (temporal drag), clock manipulation, physical/EMP attacks. Core
assumption: the adversary cannot compromise a quorum of geographically-separated,
independently-clocked, EM-hardened nodes simultaneously without detection.

### 1.3 Security goals
1. Entropy integrity: E outputs are pure, unbiased, unmanipulable.
2. Temporal integrity: consensus time cannot be dragged, replayed, or reordered.
3. Immutability: ledger history cannot be rewritten, reordered, inserted, deleted.
4. Availability: survives node loss, link loss, jamming, grid denial.

## 2. Hardware Substrate

### 2.1 Thermodynamic compute (Sampler)
Selected: Normal CN101-class, digital CMOS, room temperature. Rationale: avoids
cryogenics; manufacturable; EMP-tolerant; supply-chain-viable (Samsung Catalyst
backing). Implements equilibration-style thermodynamic computing (time-averaged
stationary expectation of an ergodic Markov chain, stochastic computing bitstreams);
Lattice Random Walk discretization for SDE/Langevin sampling. **Critical caveat**:
CN101's on-chip randomness is currently pseudo-random (65-bit LFSR); true physical
entropy requires the planned modular noise-source interface or an external TRNG.

### 2.2 FPGA Enforcer (dual-redundant)
Bit-exact validation (statistical tests, ZK circuits), network fabric (fiber↔
satellite failover <50 ms), crypto, hardware PTP timestamping; dual lockstep so a
single FPGA failure can't bias or halt.

### 2.3 Neuromorphic Sentinel
Event-driven, near-zero-idle-power anomaly detection: EMI/jamming/spoofing
signatures, Faraday integrity, environmental/tamper monitoring.

## 3. Proof-of-Entropy (PoE) Consensus

Protocol: challenge (network emits distribution D_t parameterized by previous block)
→ sample (s ∼ D_t from E/sampler) → commit (c = H(s, block_t, nonce), early) →
reveal ((s, nonce) in reveal window) → verify (chi-squared / KL / KS tests against
D_t; confirm commitment) → reward ($ENTRO).

Entropy sourcing: because CN101's randomness is pseudo-random, true entropy must
come from an external TRNG (Quantum Dice photonic p-bits or MTJ-based), gated and
conditioned by the Enforcer. Design rule: sampling workload and entropy source are
decoupled; the Enforcer is sole arbiter of both.

## 4. Temporal Integrity — Witnessed Timestamped Ledger

Per-node: four independent references — GNSS (multi-constellation + Galileo OSNMA),
fiber PTP/IEEE-1588, LEO satellite timing, chip-scale atomic clock (CSAC) holdover —
fused fault-tolerantly; a source disagreeing with the fusion beyond tolerance is
discarded.

Network: for each event, a witness set W_e (deterministically selected by hash of
prior block) independently timestamps; consensus time T_e = median of witness
timestamps; accepted only if spread ≤ tolerance. Dragging an event requires
corrupting a majority of independent clocks.

Ledger: append-only chain Block_t = (data, T_t, E_t, H(Block_{t−1}), σ_witnesses).
Reorder/insertion/deletion/replay all break the chain or the binding. Proposer
selection: proposer_{t+1} = H(Block_t, E_t) mod N — ordering by chain position, not
wall-clock.

## 5. Cryptographic Mechanisms

| Mechanism | Purpose |
|-----------|---------|
| Commit-reveal | Bind samples to fixed chain position; drag-proof |
| Hash chaining | Immutability, ordering, replay protection |
| Threshold/multi-signatures | Witness attestation |
| Freshness nonces + monotonic sequence numbers | Defeat temporal drag / replay |
| ZK-proofs for statistical verification | Prove distribution-match without revealing data |
| Authenticated GNSS (OSNMA) | Spoof detection/rejection |
| Post-quantum signatures (optional) | Forward security |

Drift quarantine: a node whose fused time drifts beyond tolerance is quarantined —
its proofs and randomness are rejected until re-sync from ≥ K peers + atomic
holdover.

## 6. Electromagnetic Defense

Passive: outer Faraday cage (RF/EMI/EMP); inner mu-metal (low-frequency magnetic,
protects analog entropy); shielded filtered penetrations; fiber-only data paths.
Emission security (TEMPEST): suppressed emanations, filtered power/cabling,
LPI/LPD. EMP/HEMP: TVS/surge suppression, hardened grounding, fiber isolation.
Active RF: spread-spectrum, frequency-hopping, directional/steered antennas,
null-steering; path diversity LEO+GEO+terrestrial; continuous attack sensing with
automatic failover.

## 7. Adversarial Bounds

- Temporal drag: requires corrupting a majority of the witness set's independent
  clocks; cost scales as C(w, ⌈w/2⌉) geographic compromises.
- Ledger rewrite: requires compromising > N−K redundant chain copies
  simultaneously.
- Entropy bias: requires EM injection into a majority of shielded nodes' entropy
  paths — defeated by Faraday-integrity monitoring + statistical verification.
- Eclipse: isolation fools only the isolated node; quorum witness requirement +
  quarantine contain it.

## 8. Redundancy & Availability

| Subsystem | Primary | Redundant | Tertiary |
|-----------|---------|-----------|----------|
| Power | Solar (A/B) | LiFePO4 battery (A/B) | H2 fuel cell |
| Compute | Thermo sampler | 2× FPGA lockstep | FPGA-only safe mode |
| Cooling | Liquid loop A | Liquid loop B | Passive sink |
| Comms | Fiber | LEO | GEO |
| Security | Faraday | mu-metal | HW watchdog |

K-of-N quorum; self-healing mesh re-distribution on node loss.

## 9. Off-Grid Power & Thermodynamic Loop

Sampler ~50–150 W; full node sustained ~400 W. 2–3 kW solar peak + ~10 kWh LiFePO4 +
1–2 kW H2 fuel cell → 24/7 autonomy. Waste heat drives thermal desalination;
output = clean water + district heat.

## 10. Threat Taxonomy (summary)

| Vector | Countermeasure |
|--------|----------------|
| GPS spoofing | multi-constellation + OSNMA + cross-validation + atomic holdover |
| GPS jamming | multi-source fusion; LEO + fiber timing |
| Temporal drag | witnessed timestamps; chain-position ordering; commit-reveal; quarantine |
| Replay | freshness nonces; monotonic sequence numbers; chain binding |
| EM injection / entropy bias | Faraday + mu-metal; Sentinel EMI detection; statistical verification |
| EMP / physical | surge suppression; fiber-only paths; hardened grounding |
| Side-channel / detection | TEMPEST suppression; LPI/LPD |
| Jamming / link cut | dual-path fiber+satellite; anti-jam RF; failover |
| Eclipse / long-range | quorum consensus; multi-witness; fork rejection |
| Ledger rewrite | immutable hash chain; K-of-N replication |
| Supply-chain / chip maturity | substrate-agnostic; room-temp CMOS |

## 11. Implementation Considerations

1. Entropy source integration is the #1 technical risk.
2. Statistical ZK-proofs — novel research area.
3. Witness-timestamp consensus — tolerance tuning, deterministic selection.
4. Post-quantum transition — PQ-agile signatures.
5. Physical security — detection exists; human response/legal frameworks needed.

## 12. Open Research Problems

1. Efficient ZK-proofs for statistical distributions.
2. Optimal witness-selection and fault-tolerant time-fusion under adversarial clocks.
3. Hardware-efficient anti-jam RF for LEO/GEO diversity.
4. Learned non-equilibrium thermodynamic protocols (mixing time).
5. Formal proof of the supermajority temporal-drag bound under adaptive adversaries.

## 13. References

Aifer et al. (2024) thermodynamic linear algebra; Melanson et al. (2025) Nature
Comms; Holdijk et al. (2026) CN101; Coles et al. (2023/2025); Camsari/Datta p-bit
literature; IEEE 1588; Galileo OSNMA; TEMPEST/EMSEC standards.

## Appendix A — Executive Threat Matrix (CISO / defense review)

| # | Threat | Likelihood | Impact | Mitigation | Residual |
|---|--------|-----------|--------|------------|----------|
| 1 | GPS spoofing | Med | High | multi-constellation + OSNMA + cross-validation + CSAC | Low |
| 2 | Temporal drag | Med | Critical | witnessed consensus; chain-position ordering; commit-reveal; quarantine | Low |
| 3 | Replay | Med | High | freshness nonces; sequence numbers; chain binding | Low |
| 4 | EM injection / entropy bias | Med | Critical | Faraday + mu-metal; Sentinel; statistical verification | Low |
| 5 | GPS/RF jamming | Med-High | High | multi-source time; holdover; dual-path; anti-jam | Low-Med (availability) |
| 6 | Link cut / eclipse | Med | High | redundant paths; K-of-N quorum; self-healing | Low |
| 7 | EMP / physical | Low-Med | High | surge suppression; fiber-only; grounding; distribution | Low-Med |
| 8 | Side-channel / detection | Med | Med | TEMPEST; LPI/LPD; shielded penetrations | Low |
| 9 | Ledger rewrite | Low | Critical | immutable chain; K-of-N replication | Low |
| 10 | 51% supermajority | Low | Critical | geographic + EM + clock independence | Low-Med |
| 11 | Supply-chain / chip maturity | Med-High | Med | room-temp CMOS; substrate-agnostic; FPGA-only mode | Med |
| 12 | Physical tamper | Low-Med | Med | integrity monitoring; Sentinel; watchdog | Low-Med |

Risk summary: all critical-*integrity* threats mitigated to Low residual under the
stated architecture; primary residual exposure is *availability*; highest open
engineering risks are true-entropy integration and statistical ZK verification.

---

## Review notes added 2026-09-20 (not part of the original)

The architecture-level temporal-security sections (§4–§7) are superseded by the
v0.2 suite in ../suite/ — which fixes the v0.1 acceptance-rule liveness bug, the
parameter inconsistency (w/f), the missing grinding/withholding analysis, and the
aggregator trust hole. The hardware sections describe a parked program. Residual-risk
entries above marked "Low" should be read as *conditional on the v0.2 fixes*.