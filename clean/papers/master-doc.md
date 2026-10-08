# Project Umbra XX — Master Document (cleaned v0.1 record)

Consolidated reference as generated in the original session: executive summary
through team, gaps, POC pricing, roadmap, tokenomics, and investment narrative.
Source: umbra_wp1.txt (collated master document + supporting sections), artifacts
stripped. Historical record; standing review warnings inline at the end.

## A. Executive Summary & Vision

Project Umbra XX builds the physical infrastructure for next-generation AI: a
global network of autonomous, off-grid, EM-shielded computers generating AI compute
and clean drinking water, powered by sunlight, connected by fiber + satellite, and
secured by an immutable, witnessed-timestamped ledger. Thesis: compute where the
sun shines; each node a self-contained micro-ecosystem (sunlight in → compute +
clean water out).

## B. The Problem

1. AI drains the power grid.
2. AI compute is centralized (single points of control/failure).
3. GPUs are wastefully inefficient at probabilistic tasks.

## C. Core Technology

Thermodynamic computing (thermal noise as resource; ~1000× more efficient for
sampling); Proof-of-Entropy consensus; DePIN framing.

## D. Three-Tier Architecture

Sampler (thermodynamic chip) / Enforcer (dual-redundant FPGA) / Sentinel
(neuromorphic co-processor).

## E. Off-Grid Node & Sustainability

3 kW solar + ~10 kWh LiFePO4 + H2 fuel cell (~400 W sustained); closed-loop liquid
cooling; waste heat → desalination → clean water + district heat; dual-path fiber +
LEO/GEO comms.

## F. Security Architecture

1. EM: Faraday + mu-metal; TEMPEST; EMP/HEMP hardening; anti-jam RF.
2. Temporal (WTP/MSTF/DQP): multi-source time fusion; witnessed-timestamp
   consensus; drift quarantine; chain-position ordering.
3. Ledger integrity: immutable hash-chained replicated ledger; commit-reveal
   binding; replay protection.
4. Redundancy: K-of-N quorum; self-healing mesh.

## G. Use Cases

Provably-fair randomness (p-VRF); decentralized Bayesian AI marketplace (DeBayes);
green logistics; disaster-resilient AI; clean water as byproduct.

## H. Core Team & Skills (6 roles)

1. Systems Architect/CEO — distributed systems, integration, leadership.
2. Analog/Hardware Lead — thermo/probabilistic hardware, entropy, shielding.
3. FPGA/RTL Engineer — Enforcer: entropy bridge, statistical verifier, time
   fusion, crypto, routing.
4. Protocol & Cryptography Lead — PoE, WTP, CREB, ZK, adversarial analysis.
5. AI/ML & Statistical Lead — sampler stack, Bayesian/MCMC, validation.
6. Energy & Infrastructure Lead — micro-grid, cooling, desalination.
Plus specialists: neuromorphic, RF/EW, TEMPEST/EMC, PQ crypto, tokenomics,
red-team auditor.

## I. Technology & Research Gaps

Critical: (1) true physical entropy on sampler (CN101 ships LFSR PRNG); (2) ZK
statistical verification; (3) witnessed-timestamp consensus formalization.
Significant: fault-tolerant time fusion; anti-jam LEO/GEO; neuromorphic EMI
training data; PQ agility; desalination thermal optimization; mixing-time
improvement.
Not gaps: room-temp CMOS thermodynamic compute (CN101 taped out, Samsung-backed);
dual-FPGA architecture; off-grid micro-grids; shielding/TEMPEST disciplines; fiber+
satellite mesh.

## J. POC Pricing (as estimated in the original session)

| Scenario | Low | High |
|----------|-----|------|
| A — Normal partnership (one physical node) | ~$690k | ~$1.41M |
| B — Quantum Dice-led | ~$580k | ~$1.05M |
| Phase 0 — simulation | ~$80k | ~$120k |

## K. RFC Portfolio (original numbering, v0.1)

Consensus & randomness: PoE-001, CREB-002, VRF-003, ENT-004.
Temporal integrity: WTP-005, MSTF-006, DQP-007, CHT-008.
Comms & physical: DPRT-009, AJRF-010, SENT-011, EMSEC-012.
Compute & market: LRW-013, DEB-014, ZK-015.

## L. Roadmap (as written)

| Phase | Scope | Cost | Duration |
|-------|-------|------|-----------|
| 0 | Software + FPGA sim; protocol suite proof; ZK prototype | $80–120k | 3–4 mo |
| 1 | One physical off-grid shielded node; testnet | $580k–1.41M | 6–9 mo |
| 2 | ~10 nodes; mainnet prep | $2–5M | 9–12 mo |
| 3 | Marketplace SDK; DeBayes launch | — | — |
| 4 | Global grid | — | — |

## M. Tokenomics (as written)

$ENTRO roles: compute pricing, validator rewards, staking, governance,
infrastructure funding. Solar-arbitrage reward model: R_v = R_base × η(t);
compute price P = P_base / η(t), where η(t) reflects renewable abundance. Supply:
1B initial; 60% validator rewards, 20% infrastructure treasury, 15% team/DAO, 5%
ecosystem; halving ~4 years.

## N. Investment Narrative & Pitch (as written)

"We are not building a blockchain. We are building the physical infrastructure for
the next generation of AI — powered by the sun, cooled by water, secured by physics,
and connected by space. No single government, grid, or corporation can switch it
off, drag its timeline, or corrupt its truth. The defense scales with the network
itself."

The Ask: seed ~$3–5M for Phase 0, physical POC, and the six-person team; strategic
anchor angle: Mike Cannon-Brookes / SunCable synergy ("the missing compute layer for
Australian sunlight").

10-slide pitch outline: 1 Title/Vision · 2 The Problem · 3 The Thesis · 4 The
Technology · 5 The Security Moonshot · 6 The Sustainability Loop · 7 The Market · 8
The Protocol Suite (IP moat) · 9 Team & Roadmap · 10 The Ask.

---

## Standing review warnings (2026-09-20)

1. **Do not raise on this document.** The market claim (DeBayes demand) is
   unevidenced, the water claim is thermodynamically oversold, the efficiency claim
   is workload-narrow, and the token carries securities risk the pitch ignores.
2. **The durable, near-term asset is the temporal-integrity suite** — rewritten,
   corrected, and hardware-agnostic in ../suite/ with review ../review.md and
   deferred verdicts ../deferred/verdicts.md. Ratification path: v0.2 specs →
   simulation → TLA+ formalization → preprint → standards conversation.
3. Phase-0 simulation cost above ($80–120k) was scoped for a hardware-adjacent
   program; the suite-only simulation is a laptop-scale exercise (suite overview §7).