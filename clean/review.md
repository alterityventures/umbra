# Project Umbra — RFC Portfolio Review (in-depth)

Review of the protocol/RFC portfolio contained in `~/umbra/umbra_wp1.txt` (LLM session
transcript, 2026-09-20). Scope decision driving this review: the temporal-integrity
suite is extracted and rewritten as hardware-agnostic protocol research (see
`suite/`); everything depending on thermodynamic silicon, node hardware, tokens or
markets is deferred (see `deferred/` and `review.md` verdicts below).

The original transcript is preserved untouched. All cleaned/rewritten material lives
under `clean/`. Provenance and mapping are documented in `clean/README.md`.

---

## 1. Verdict table (all 15 proposed RFCs)

| RFC | Title (as proposed) | Verdict | Disposition |
|-----|---------------------|---------|-------------|
| MSTF-006 | Multi-Source Time Fusion | **Keep — real, fixable flaws** | Rewritten v0.2 → v0.2.1 in `suite/`; sim-validated |
| WTP-005 | Witnessed Timestamp Protocol | **Keep — core novelty, one protocol bug** | Rewritten v0.2 → v0.2.1 in `suite/`; sim-validated |
| DQP-007 | Drift Quarantine Protocol | **Keep — needs state-model rewrite** | Rewritten v0.2 in `suite/`; sim-validated |
| CHT-008 | Chain-Position Ordering | **Keep, but novelty is thin** | Rewritten v0.2 in `suite/`; sim-validated |
| CREB-002 | Commit-Reveal Entropy Binding | **Keep — grinding/bias gaps** | Rewritten v0.2 in `suite/`; sim-validated |
| PoE-001 | Proof-of-Entropy consensus | **Defer** — depends on sampler hardware + ZK verification; both unproven | `deferred/` |
| ZK-015 | ZK statistical verification | **Defer, keep as research agenda** — genuine open problem (ZK for statistical tests); zkML adjacent | `deferred/` |
| VRF-003 | Physical-entropy VRF | **Drop as spec** — a standard VRF (RFC 9381) over a good beacon achieves the same properties; "physical entropy" adds marketing, not security | `deferred/` |
| ENT-004 | $ENTRO tokenomics | **Defer entirely** — token adds Howey/ASIC exposure; solar-arbitrage works as plain pricing; revisit only if a network exists | `deferred/` |
| DPRT-009 | Dual-path transport | **Fold into deployment practice** — sound engineering, not a protocol; multipath + first-valid is standard | `deferred/` |
| AJRF-010 | Anti-jam RF diversity | **Defer with hardware** — engineering, not protocol | `deferred/` |
| SENT-011 | Sentinel signature schema | **Defer** — it is a JSON event schema; trivial once hardware exists | `deferred/` |
| EMSEC-012 | EM defense envelope | **Drop as spec, cite standards** — MIL-STD-461G, IEC 61000, TEMPEST/EMSEC, IEEE 1588 security profiles already exist; writing a parallel spec reinvents compliance regimes | `deferred/` |
| LRW-013 | Sampling interface API | **Premature** — an API before the hardware it abstracts exists solves nothing | `deferred/` |
| DEB-014 | DeBayes marketplace | **Defer** — demand for distributed Bayesian sampling compute is a research-niche assumption, unvalidated; this is the program's existential market risk, not a protocol problem | `deferred/` |

Bottom line: five of fifteen survive as protocol work, and they are exactly the five
that need no exotic hardware: MSTF, WTP, DQP, CHT, CREB. That is the temporal-integrity
suite. Everything else is either premature (LRW, DEB, PoE), marketing over standard
primitives (VRF-003), engineering practice (DPRT, AJRF, EMSEC), or economics/regulatory
risk better avoided at this stage (ENT).

---

## 2. Deep findings — temporal-integrity suite

Numbered findings. Each lists: the problem, why it matters, and the fix applied in the
v0.2 rewrites. Severity: CRITICAL (breaks a claimed guarantee), MAJOR (wrong or
overclaiming), MINOR (precision/hygiene).

### F-1 [CRITICAL] WTP-005 spread rule is a liveness bug — one bad witness vetoes any event
v0.1 acceptance: "spread max−min ≤ δ_t". A single byzantine witness (or one honest
witness with a skewed clock) can submit a wild timestamp, blow the spread, and force
rejection of any event it dislikes. The median is byzantine-robust; the max−min spread
test is the opposite — maximally fragile to a single outlier.
Fix (WTP v0.2 §6): replace spread with a **cluster-quorum rule** — sort witness
timestamps, accept the largest cluster of width δ_t containing ≥ ⌊w/2⌋+1 timestamps;
consensus time = median of that cluster; out-of-cluster signatures are dropped and
reported as DQP evidence. Liveness now requires only an honest majority to agree
within δ_t, which is exactly the assumption the safety proof already makes.

### F-2 [CRITICAL] Parameter table is internally inconsistent (w=5, f=3 breaks the median)
v0.1 recommends w=5–7 and f=2–3 as if independent. With w=5, f=3 is majority capture:
3 of 5 witness timestamps fully control the median. Approximate agreement with
authenticated messages tolerates f < w/2 (Dolev–Lynch–Pinter–Stark–Weihl 1986), so
the only consistent pairs are (w=5, f≤2), (w=7, f≤3).
Fix: parameter table locked to consistent pairs; the composition lemma (suite overview
§5) states bounds in terms of f < ⌈w/2⌉ everywhere.

### F-3 [CRITICAL] CREB-002 ignores sample-selection grinding
A validator can draw many samples from D_t offline, inspect them, and commit only the
favorable one. Commit-reveal binds *which* sample is revealed, not *how the candidate
set was produced*. For a randomness beacon this is the classic grinding attack and it
defeats the claimed unpredictability/unbiasability at the margin.
Fix (CREB v0.2 §5): beacon shares are made **deterministic functions of validator key
and chain position** (share = H(sk, Block_t)) so there is no choice to grind; physical
entropy may seed sk but adds no per-block choice. For PoE-style workload sampling
(deferred anyway) grinding is acceptable — it is "work done" — but the document must
not conflate workload sampling with beacon randomness. This separation is now explicit.

### F-4 [CRITICAL] Last-revealer bias (RANDAO problem) is unaddressed
Even with mandatory reveal + slashing, the last validator to reveal sees all other
shares and can withhold to bias the aggregate. v0.1 neither mentions nor bounds this.
Fix (CREB v0.2 §6): E_t = VDF(seed_t), seed_t = combined revealed shares, VDF delay ≥
reveal window; withholding bias becomes a bounded, priced discoragement attack
(standard analysis); appendix gives the threshold-BLS alternative (drand-style) where
no single revealer can bias at all.

### F-5 [MAJOR] "Median of 4 ignores up to half the sources" — false
Median fusion over m sources tolerates f_s with m ≥ 2f_s+1 under authentication;
m=4 gives f_s=1, not 2. The theorem in the same document ("3 of 4 honest") is
correct; the prose overclaims.
Fix (MSTF v0.2 §4): bounds stated as m ≥ 2f_s+1; default profile m=4/f_s=1,
hardened profile m=6/f_s=2.

### F-6 [MAJOR] Tolerance conflation: one δ_t used for per-source fusion AND witness clustering
Per-source agreement (PTP ~µs, GNSS ~100 ns, LEO ~ms) and witness-cluster width
(network delivery skew, ~seconds) are different quantities two orders of magnitude
apart. v0.1 reuses the symbol δ_t=1–5 s for both, which would either false-flag every
good PTP source or accept wildly spread witness sets.
Fix: distinct parameters — Δ_src (per-source plausibility, ms-class) for MSTF;
Δ_t (witness cluster width, s-class, formula-tied to p99 delivery skew) for WTP;
Δ_w/Δ_q for DQP warn/quarantine. All renamed consistently across the suite.

### F-7 [MAJOR] Naive median replaced: Marzullo-style interval intersection
Point-median discards the *uncertainty interval* each time source actually reports
(PTP and GNSS give offset + confidence). Marzullo's algorithm (used by NTP for
decades) computes the smallest interval intersecting ≥ m−f_s source intervals —
strictly more information, battle-tested.
Fix (MSTF v0.2 §4): interval-intersection fusion, midpoint output, with monotonic
slew-only corrections (never step the clock backward — a step is itself a spoof
signature) and holdover hysteresis.

### F-8 [MAJOR] Correlated-source independence is asserted, not specified
"Four independent sources" — but LEO timing services are often themselves
GNSS-disciplined upstream; a regional GNSS spoof can drag s_1 and s_3 *together*,
and then fusion has f_s=2 against m=4. Independence of radio path ≠ independence of
reference.
Fix (MSTF v0.2 §3): explicit *traceability independence* requirement (no shared
stratum-1 upstream within a source set, declared per deployment profile), plus the
m=6 hardened profile for contested environments.

### F-9 [MAJOR] Authenticated ≠ undelayed: meaconing
OSNMA authenticates Galileo nav messages, but a record-and-replay (meaconing)
attack rebroadcasts *authentic* signals delayed. Authentication does not bound delay.
Fix (MSTF v0.2 §4.4): step-size anomaly detection, DoA plausibility on the GNSS
front-end, and the note that delay attacks are detected by fusion disagreement, not
by signatures.

### F-10 [MAJOR] DQP quarantine state has no defined home
"Quarantined nodes are rejected" — by whom, on whose say-so? If quarantine is local
opinion, honest nodes diverge on committee membership; if it is gossip, it is
forgeable.
Fix (DQP v0.2 §4): quarantine is a **deterministic function of chain data** — each
block carries per-node heartbeat data (from WTP heartbeats); every honest node
computes the identical quarantine set at identical heights. No new trust, no voting.

### F-11 [MAJOR] Partition ≠ drag: v0.1 punishes honest isolated nodes as adversaries
An honest node behind a network partition produces no recent heartbeats —
indistinguishable from a "dragged" node in v0.1's rule, and it gets quarantined.
Fix (DQP v0.2 §5): two distinct states — OFFLINE (no data: not a fault, auto re-enter
on catch-up) vs DRIFTED (data present but consistently offset: quarantine + resync
proof + r-block re-entry window). Also fixes the CREB mislink: late reveal is a
protocol violation → **slash**, not quarantine (F-12).

### F-12 [MAJOR] CREB v0.1 mislinks late reveal to DQP-007
"Reveal outside R → quarantined under drift rules" — a rule-breaker is not a
clock-victim; conflating them punishes honest-offline nodes as adversaries and lets
adversaries claim clock-trouble. Split enforcement: violations → slashing table;
clock anomalies → quarantine path.

### F-13 [MAJOR] Aggregator trust hole in WTP
v0.1 has the *originator* collect witness signatures. The originator can withhold
unfavorable signatures and retry with a different event/nonce (grinding), or
selectively reveal.
Fix (WTP v0.2 §6): witnesses **broadcast** signed timestamps to the network (gossip),
never privately to the originator; anyone may assemble the certificate; blocks commit
an aggregate (BLS threshold or Merkle-of-sigs). Withholding becomes detectable by
third parties.

### F-14 [MAJOR] CHT-008's novelty claim is a strawman
"Most blockchains order events by wall-clock" — false; every blockchain orders by
chain position (block height) already. Proposer selection from randomness is standard
(Algorand sortition, PoW hash, PoS VRF). What CHT actually contributes: (a) freshness
windows expressed in *chain units* (never seconds) so validity is clock-free, (b)
ranked leader fallback with no time-based timeouts, (c) explicit no-clock validity
as an invariant to check other specs against.
Fix: CHT v0.2 rescoped and renamed in effect to a **clock-freedom conformance spec**
with ranked sortition; novelty claims rewritten honestly.

### F-15 [MAJOR] Committee selection ↔ beacon circularity and adaptive exposure
Witness selection W_e = H(Block_t, E_t, ·) uses the beacon value being finalized at
the same position, and reveals the committee before it acts (adaptive adversary
window).
Fix (WTP v0.2 §5): committee derived from E_{t−k} (beacon revealed k ≥ 1 positions
earlier), and VRF-based private sortition (Algorand-style) so membership is unknown
until acted — noted as an identity-layer integration dependency, out of suite scope.

### F-16 [MINOR] The suite never defines network consensus time T, but DQP depends on it
DQP compares node clocks to "network consensus time T" — never defined as an object.
Fix (WTP v0.2 §6.4): T at height h = accepted cluster median of the heartbeat event
for block h−1; that is the drift reference DQP consumes. Stated once, referenced
everywhere.

### F-17 [MINOR] Proofs are sketches; the composition chain is implied, never stated
Drag-resistance is proven locally (WTP) assuming honest clocks within δ — which is
what MSTF must supply — but the MSTF⇒WTP⇒DQP composition is never one written lemma
chain. Ratification needs it.
Fix: suite overview §5 states Lemma 1 (fusion bound) → Lemma 2 (cluster bound) →
Theorem (drag cost = majority capture of a randomly-selected committee) → Corollary
(DQP containment). Each RFC references the chain node it implements.

### F-18 [MINOR] Related work entirely missing
A standards reviewer will reject the suite for ignoring: NTS (RFC 8915, secure NTP),
PTP security (IEEE 1588-2019 Annex P / RFC 8575 ecosystem), RFC 3161 + OpenTimestamps
(timestamping), Marzullo 1984, approximate agreement (Dolev et al. 1986), byzantine
clock synchronization bounds (Srikanth–Toueg 1987: n ≥ 3f+1 unauthenticated; f < n/2
with authentication), Algorand sortition (Gilad et al. 2017), VDFs (Boneh et al.
2018), drand/threshold-BLS beacons, RANDAO bias literature. All now cited in the
v0.2 docs where relevant.

### F-19 [MINOR] Honest novelty scoping
What is genuinely defensible after the fixes: **byzantine-robust consensus
timestamping as a composable, clock-free-ordering-compatible suite** — witness
committees over fused multi-source clocks with cluster-quorum acceptance,
chain-derived quarantine state, and a VDF-hardened beacon. Each ingredient has prior
art; the composition and the drag-cost analysis (supermajority capture of a random
committee, cost scaling with N) is the contribution. Position it that way, and the
suite is publishable. Position it as "nobody has done time security before" and it
dies in review.

### F-20 [MAJOR] WTP-005 cluster quorum over-constrains liveness (found building the C1 sim test)
v0.2's q_w = ⌊w/2⌋+1 (= 5 of 7) means that under a full coordinated far-drag by
f_max = 3, only 4 honest timestamps exist — below quorum — so the rule NACKs the
honest cluster: safety holds, liveness needlessly stalls. Fix (now WTP §5 / suite
overview §3): q_w = w − f_max = 4 of 7. Safety strengthens rather than weakens: a
pure-adversary cluster can never reach q_w (f_max < q_w), so every accepted cluster
contains an honest witness; T stays within Δ_t/2 of true.
Sim: accept rate 100% in all five attack profiles where the v0.2 rule would have
NACKed the drag scenario.

### F-21 [MINOR/spec-refinement] Marzullo selection policy and flag semantics underspecified (found building the C5 sim test)
Classic smallest-interval-only Marzullo can return a sliver interval that drops a
healthy source from the accepted set for a tick; treating that as "excluded" then
conflates benign interval geometry with faults, and a per-tick exclusion flag
randomly marks healthy sources. Fix (now MSTF §4): selection prefers the highest
source count, tie-break minimal width; "absent from accepted interval" ≠ faulty;
flagging requires e_s consecutive persistent-disagreement ticks; revalidation
requires e_s consecutive in-region observations.

### F-23 [MAJOR] Flagged sources can never revalidate (found when the C5 recovery window failed)
Under v0.2.1-as-written, revalidation required in-region ticks — but a flagged
source is held out of fusion, so it can never earn them: exclusion is permanent,
and a jam-recovered GNSS stays dead forever. Fix (now MSTF §4.4): flagged sources
are **shadow-monitored** — observed against the accepted interval without
affecting it — and re-admitted after e_s consecutive in-region shadow
observations. Sim: GNSS revalidates 3 ticks into the recovery window; without
shadow observation the recovery window fails at 0% flag-correct.

### F-24 [MAJOR] Lemma 1 as written is false — the accepted interval need NOT lie in the honest sources' mutual intersection (found by TLC, formal/MSTF.tla counterexample)
Machine-checking the fusion rule refuted the v0.2 sentence: honest sources within
ε_src of true time do NOT necessarily intersect each other (an honest source may
report an interval touching only one edge of [T−ε_src, T]), and the max-count
accepted point can be carried jointly by honest and faulty sources outside the
honest mutual intersection. The correct, provable claim: any point covered by
≥ m−f_s sources is covered by ≥ m−2f_s honest sources, hence lies within ε_src
of true time — and therefore so do the accepted interval, the fused clock, and
everything downstream (WTP Lemma 2's premise). Fix: MSTF §4 bounds rewritten in
ε_src-containment form; suite overview Lemma 1 rewritten to match. Lesson: the
lemma everyone writes by analogy ("consensus of the honest") is not the lemma
this mechanism proves; the model checker found in 54 seconds what two readings
missed.

Sim-model corollaries (recorded so nobody re-derives them): a node clock must be
modeled as a free-running oscillator + fusion correction (a frozen estimate
starves the pre-filter as time advances); and a beacon adversary must be tested
against the true outcome function (leader(H(seed))) — an adversary optimizing the
wrong objective withholds at random and shows no bias.

---

## 3. Ratification path (what "polish → ratify" means here)

1. **v0.2 specs** (this cleanup): internally consistent, parameter-locked, prior-art
   cited. Done in `suite/`.
2. **Reference implementation + simulation** (their Phase 0, adapted): discrete-event
   sim with adversarial clock/delay injection; metrics: cluster-accept rate under f
   adversarial witnesses, drift false-positive rate under partition, beacon bias
   bounds under withholding. Exit criteria in suite overview §7.
3. **Formalization**: TLA+ specs of the fusion and cluster rules (the median/cluster
   invariants are exactly what model checkers are for); optionally Coq for the
   composition lemma.
4. **Publication**: arXiv/ePrint preprint of the suite + sim results; then IETF
   dispatch conversation in the time-security corner (NTS/PTP-security community) —
   realistic outcome is an individual-draft or RG document, not a WG immediately.
5. **Hardware independence is the point**: nothing in the v0.2 suite assumes Umbra
   nodes. Any deployment with GNSS+PTP+CSAC-class timing and a ledger can run it.

Estimated credible-v1 effort: one person part-time ~6–12 months including the sim and
the preprint. That is the whole program's near-term value; the white papers' hardware
and market claims are downstream and should not be pitched until the suite has
external review.

---

## 4. Source-document problems (outside the RFCs)

For the record, beyond the RFC portfolio:
- The water claim does not survive thermodynamics (~400 W node ⇒ at best a few
  hundred L/day of low-grade MED desalination — a bathtub, not a village). "Clean
  water as public good" should be cut from all investor-facing text or downgraded to
  "process-water-grade heat reuse, LCA-verified."
- LEO uplink opex ($100–300/node/month) is likely the dominant recurring cost and a
  single-corporate-dependency that contradicts the sovereignty pitch.
- The single-vendor silicon dependency (Normal CN101) contradicts the "no single
  actor" thesis.
- These are recorded in `papers/` headers as standing warnings; the papers themselves
  are preserved (cleaned, not rewritten) as the v0.1 record.