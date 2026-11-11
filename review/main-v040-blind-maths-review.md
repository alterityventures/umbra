# Mathematics and Design Review of `main-v040-blind.tex`

**Paper.** *Byzantine-Robust Consensus Timestamping: A Composable Temporal-Integrity Suite for Distributed Ledgers*, working paper (v0.4.0 text; the `\date` field still reads v0.3.0).
**File reviewed.** `main-v040-blind.tex`, 975 lines, 55,801 bytes, SHA-256 `c46cb7833b0c3dcd39bc1893946272d42cfac4a854faf4a63b512a95418cf752`.
**Review date.** 2026-10-15.
**Scope.** Accuracy, rigor and correctness of the mathematics, the protocol design, and the simulation and model-checking methodology as described in the paper. The artifacts (`sim/*.py`, `formal/*.tla`, `CHANGELOG.md`) were not available; statements about them are checked for internal consistency with the paper's text only.
**Reproduction.** `alarms_check.py` in this folder (Python 3, standard library only, deterministic) recomputes every number cited below. Its output is saved as `alarms_check-output.txt`.
**Line numbers** below refer to `main-v040-blind.tex` as read (975 lines; `wc -l` reports 974 because the last line has no trailing newline).

---

## 0. Verdict

The load-bearing mathematics holds. Lemma 1 in its ε_src-containment form, Theorem 1's safety and liveness, the quorum identity, the w=7 capture tails, and the deployment committee sizes 108 / 416 / 1208 all reproduce exactly.

Found:

- **2 numeric errors** (hypergeometric census; Lemma 1's "f_s+1 sources" sentence).
- **4 statements that are false or unprovable as written** (Δ_w vs. the WARNED definition; a dangling "drag-band table"; the F-24 counterexample described as a strict maximum when it is a tie; an acceptance rule conditioned on an unobservable).
- **1 design-level problem the simulation masks.** An adversary holding f_max seats obtains the full Δt drag at every height with acceptance still at 100%. The simulated adversary (+3 s, +1.5 s) is far from worst case. With the paper's own Δ_w = 1 s, that drag would WARN every honest node.
- **A cluster of rigor gaps** whose common root is that the paper never defines what the "canonical heartbeat" is. Lemma 2's δ_skew term, the Δt "formula", the TLC WTP bound, and the simulation's error metric are mutually consistent only under one reading of the heartbeat and inconsistent under the other.

### Priority order for repair

| Rank | Item | Why first |
|---|---|---|
| 1 | §B.8 adaptive drag + §A.3 Δ_w | Headline "contained / within noise" claim is strategy-specific; parameters then mis-classify honest nodes |
| 2 | §B.7 heartbeat semantics | Determines Δt, Lemma 2's form, and what the WTP model actually checked |
| 3 | §B.9 pre-filter holdover deadlock | Liveness defect of exactly the kind the paper says it hunts for |
| 4 | §B.15 CHT ladder certification | The "no safety decision reads a clock" contract is not self-consistent as stated |
| 5 | §B.17 CREB share verifiability | "Nothing to grind" is unenforceable with a plain hash |
| 6 | §A.1, §A.2 numeric errors | Quick fixes, but digits in a paper should be right |

---

## A. Errors in the stated mathematics

### A.1 Hypergeometric census: two of four cells are wrong (line 604)

With 3 adversarial validators among 21 and committees of 7, the exact distribution of adversarial seats is:

| adversarial seats | correct (hypergeometric) | paper "analytic" | paper sampled |
|---|---|---|---|
| 0 | 27.37% | 27.4% | 26.1% |
| 1 | **47.89%** | **47.6%** | 48.4% |
| 2 | **22.11%** | **22.4%** | 22.3% |
| 3 | 2.63% | 2.6% | 3.3% |

Exact values: 31824/116280, 55692/116280, 25704/116280, 3060/116280. The sampled values are in fact closer to the correct analytic than to the printed analytic. P(≥1 seat) = 72.6%, consistent with the 73.2% quoted in C4 (line 696).

**Also:** under the +3 s coordinated drag the spread rule can accept *only* zero-seat heights, so the 27.0% acceptance in Table 2 (line 622) cannot come from the same committee draws as the 26.1% zero-seat census (line 602). The caption (line 632) compares 27.0% to the *analytic* 27.4% instead.

**Resolution.** Replace with 27.4 / 47.9 / 22.1 / 2.6. Report the seat census per scenario, or state that each scenario consumes its own RNG stream.

### A.2 Lemma 1's last sentence is false for the default profile (line 253)

> "Moving the fused clock beyond ε_src requires corrupting f_s+1 sources."

At m=4, f_s=1 the acceptance threshold is m − f_s = 3. With only 2 corrupt sources, any point reaching coverage 3 still includes an honest interval and is therefore inside the ε_src-box. Two corrupt sources can only deny publication (force holdover). Exhaustive enumeration over integer intervals (2 honest inside the box, 2 faulty arbitrary; 6,084 configurations):

- accepted point outside the box (safety break): **0**
- no point reaches the threshold (holdover / liveness loss): **1,905**
- with 1 honest + 3 faulty, a safety break exists: **yes**

**Correct statement.** With threshold τ = m − f_s:
- *Safety* (every published clock is within ε_src of true time) survives up to **m − f_s − 1** corrupt sources.
- *Liveness* (an honest-only point reaches τ, so the node publishes) survives up to **f_s** corrupt sources.

These coincide only when m = 2f_s + 1. For the default m = 2f_s + 2 the safety budget is one larger than the liveness budget. This is a *stronger* safety claim than the paper makes, and it separates the two fault budgets cleanly (see §C.26).

### A.3 Δ_w = 1 s contradicts the WARNED definition (lines 227, 329–331, 495)

- Table 1 (line 227): Δ_w = 1 s, Δt = 2 s.
- Corollary 1 (lines 329–331): WARNED = "|C_i − T| beyond Δt by more than the honest spread".
- DQP (line 495): WARNED = Δ_w < |C_i − T| ≤ Δ_q.

An honest member of an *accepted* cluster may legitimately sit up to Δt = 2 s from the cluster median. With Δ_w = 1 s such a witness is WARNED and loses committee eligibility while being in the certificate. Combined with §B.8, an adversary with f_max seats can push T by ≈Δt and WARN every honest node in one height.

**Resolution.** Δ_w must exceed the Lemma 2 bound plus the node's own clock error:

    Δ_w  >  2·ε_src + δ_skew + Δt      (≈ Δt + honest spread)

Give WARNED a streak (like DRIFTED's q) so a single noisy reading does not flip eligibility, and define the WARNED → ACTIVE transition, which the paper never states. The prose lists five states but not the transition relation; include the transition table from the TLA+ model.

### A.4 The WARNED band cites measurements that do not exist (lines 352–353, 501–502)

"Both effects are measured in Section 6's drag-band table" and "(measured in Section 6)": Section 6 contains Tables 2, 3, 4 and paragraphs C1–C5. There is no drag-band table and no WARNED measurement. The DQP model paragraph (lines 780–789) lists no-false-quarantine, containment and re-entry, and no WARNED property. Table 1's caption says WARNED is new in v0.4.0. The band is therefore validated by neither artifact.

**Resolution.** Add the table and the WARNED transitions to `DQP.tla`, or list WARNED as unvalidated in Limitations.

### A.5 The F-24 counterexample is a tie, not a strict maximum (line 262)

Atomic-interval census for honest [−2,0], [−2,0], [−1,0] and faulty [−5,−2]:

| atom | width | coverage |
|---|---|---|
| point −5 | 0 | 1 |
| open (−5,−2) | 3 | 1 |
| **point −2** | **0** | **3** |
| open (−2,−1) | 1 | 2 |
| **closed [−1,0]** | **1** | **3** |

"The maximum-count point is −2" is imprecise: the count ties at 3, and the *minimal-width tie-break* ("ties: minimal width", line 360) is what selects the zero-width point. With three mutually intersecting honest intervals at m=4, f_s=1, the honest count already equals m − f_s = 3, so a strict out-count is impossible and every counterexample at this profile is a tie.

**Resolution.** State that the tie-break is load-bearing, and give a tie-free counterexample at m=5, f_s=2: honest [−2,0], [−2,0], [−1,0]; faulty [−5,−2], [−5,−2]. Coverage is 4 at −2 against 3 on [−1,0]. Note that "ties: minimal width" is precisely the sliver preference that refinement (i) on line 371 warns against; see §C.23 for a rule that needs no tie-break.

### A.6 Metadata and typography

| line | issue | fix |
|---|---|---|
| 29 | `\date{… working paper v0.3.0 …}` while file and text are v0.4.0 | update |
| 350–351 | "contains the honest honest spread" | delete duplicate |
| 333–334 | "dragged-but-not-yet-⏎quarantined" renders as "not-yet- quarantined" | end line with `%` or join |
| 13, 15 | `\theoremstyle{definition}` declared twice; `definition` environment never used | remove |
| 228 | "formula 1.52 s" with no formula anywhere in the paper; it is 2 × p99 latency = 2 × 0.76 s | state the formula |
| 895 / 151 | `Section~\ref{sec:artifacts}` resolves to "Section A" because the section is under `\appendix` | say "Appendix" |
| 361 | one unwrapped 180-character source line | cosmetic |

---

## B. Rigor and design gaps

### B.7 The heartbeat is never defined, and four things hinge on it

The paper says witnesses "sign the canonical heartbeat event with the node's fused clock" (line 404) but never says what the heartbeat *is*.

**Reading 1: a network event, stamped on arrival.** Then honest timestamps carry one-way delivery latency (p99 ≈ 0.76 s, line 590); the honest spread is latency-dominated at hundreds of milliseconds; Δt ≈ 2·p99 = 1.52 s is justified; but the simulation's σ ≈ 2 ms honest spread and millisecond-level T errors are then impossible, and Lemma 2's skew term must be the *one-way latency bound* (bias relative to t_h), not the *pairwise skew*.

**Reading 2: a scheduled instant** (e.g. the height boundary, known locally). Then latency only gates whether a signature arrives, the timestamp *values* carry no skew, δ_skew drops out of the error bound entirely, and Δt = 2 s is three orders of magnitude wider than the honest spread needs.

Evidence the artifacts use Reading 2: the WTP model (line 770) checks "median within ε_src + Δt", with **no δ_skew term**, yet the paper says this "checks the additive form, Lemma 2's class" (line 771). Lemma 2 (line 276) states ε_src + δ_skew + Δt. The δ_skew contribution is therefore unchecked, and under Reading 2 it is vacuous.

**Resolution.** Define the heartbeat. Under Reading 2, drop δ_skew from Lemma 2 (or state it as 0 with the reason), and derive Δt from the honest clock spread: Δt ≈ 2·ε_src + guard, millisecond-class. Every downstream bound, and the achievable drag in §B.8, shrinks by the same factor.

### B.8 The simulated adversary is not the worst case; "fails to move T beyond noise" (line 671) is strategy-specific

A rushing adversary with 3 seats waits for the honest broadcasts, then signs three timestamps at h₍₃₎ + Δt (third-lowest honest plus Δt). The closed window [h₍₃₎, h₍₃₎ + Δt] holds 2 honest + 3 adversarial = 5, which out-counts the 4 honest; the median (3rd of 5) is adversarial. Monte Carlo, 20,000 heights each, 4 honest ~ N(0, 2 ms), Δt = 2 s, rule exactly as specified (largest closed Δt-window, tie → earliest, accept iff ≥ 4, T = median):

| adversary placement, 3 seats | accept | median-rule drag p50 | mean | max | mid-range rule mean |
|---|---|---|---|---|---|
| +3 s coordinated (paper row) | 100% | 0.0 ms | 0.0 ms | 5.7 ms | 0.0 ms |
| +1.5 s sub-Δt (paper row) | 100% | +2.0 ms | +2.1 ms | 10.0 ms | +749 ms |
| blind at +Δt | 100% | +1001 ms | +1005 ms | 2000 ms | +691 ms |
| adaptive at h₍₃₎ + Δt | 100% | **+2001 ms** | +2001 ms | 2006 ms | +1001 ms |
| adaptive at h₍₂₎ − Δt | 100% | **−2001 ms** | −2001 ms | 2005 ms | −1001 ms |

The first two rows reproduce the paper, including the +1.95 ms bias of the sub-Δt row (the expected maximum of four N(0, 2 ms) draws is 2.06 ms). The Lemma 2 bound survives in every row and is **tight**: honest {0, 0.001, 0.002, 0.003} with adversarial {−1.999 ×3} yields T = −1.999.

**Resolution.** Add the edge-placement adversary (adaptive and blind) to Tables 2 and 3. State the bound is tight. Note that achievable drag scales linearly with Δt, which is the strongest argument for §B.7.

### B.9 The plausibility pre-filter has a holdover deadlock (lines 358–359, 388–396, 754)

The pre-filter rejects intervals disjoint from est ± Δsrc, Δsrc = 50 ms. The TLC claim "the pre-filter never drops an honest source" holds only under the unstated premise

    |est − t| + ε_src  ≤  Δsrc.

During holdover est drifts at the oscillator rate: 10 ppm is 36 ms per hour. Once the premise fails the pre-filter rejects *every* honest source and the node cannot re-acquire without a resync proof. This is the same deadlock shape the paper found in shadow revalidation (line 377). Table 1 also permits ε_src "≪ 1 s" while Δsrc is 50 ms; the constraint ε_src < Δsrc is missing, and the "double outage holds over … for exactly its window" (line 734) covers only a short window.

**Resolution.** Widen the window during holdover: Δsrc(τ) = Δsrc,0 + ρ·τ with ρ the oscillator drift bound and τ the holdover duration (standard in NTP-style clock models). Add ε_src + e_hold ≤ Δsrc to Table 1. Put the premise in `MSTF.tla` and add a holdover-drift negative control.

### B.10 An acceptance rule conditions on an unobservable (lines 392–395)

"The fused clock is published only when the accepted interval's coverage is ≥ m − f_s **with the selected interval's sources agreeing on its ε_src-box reading**." A node does not know true time and cannot evaluate the box reading. A protocol rule cannot condition on an unobservable premise.

**Resolution.** Publish iff maximum coverage ≥ m − f_s. The box reading is an assumption about honest sources and belongs in the Lemma's hypothesis, not in the rule.

### B.11 "Honest (hence satisfy Lemma 1)" is a non-sequitur (line 273); two related premise gaps

- An honest committee member whose sources are spoofed beyond f_s is honest *but dragged*; honesty does not imply Lemma 1's premise. The paper itself distinguishes "faulty or dragged" on line 287.
- Theorem 1's liveness premise (lines 446–447) requires only "pairwise delivery skew within Δt" and omits the clock-error contribution to the honest spread. The condition is 2·ε_src + δ_skew ≤ Δt.
- The adversary model (lines 158–160) bounds faulty sources at f_s *for every node*, yet DQP exists precisely for nodes where that bound fails.

**Resolution.** Define a *sound witness* as honest ∧ Lemma 1's premise holds, and state every committee premise as "at least q_w sound witnesses delivered".

### B.12 One timestamp per seat is assumed, not enforced (lines 282–285, 406)

A byzantine seat can sign two timestamps and send them to different assemblers. "Any node may assemble a certificate" plus "T(h) committed in block headers" means the leader chooses among valid certificates. Per-certificate safety survives (each certificate has one timestamp per seat, so Lemma 2 applies to each), but the premise should be a *certificate validity rule* (≤ 1 signature per seat; equivocation evidence slashable), and the leader's choice among certificates should be named as a bounded adversarial degree of freedom.

### B.13 The earliest-timestamp tie-break is adversarially exploitable (lines 412–415)

With 3 seats placed at h₍₁₎ − Δt the adversary forms a 4-cluster {a, a, a, h₍₁₎} that ties the honest 4-cluster and *wins the tie* (its cluster contains the earliest timestamp). T becomes ≈ a, a drag of nearly Δt. "Affects neither safety nor liveness" is true for the bound and false for achieved drag.

**Resolution.** Break ties on minimal *occupied* width (max − min of the cluster's members), then earliest. The honest cluster is millisecond-wide; a dragging cluster must span ≈Δt to reach the honest timestamp it borrows. A drag can therefore win a tie only by not dragging. (This does not fix §B.8, where the adversarial cluster strictly out-counts.)

### B.14 The spread-rule comparison is confounded (lines 659–660, "4 < 5")

The spread rule in the simulation runs at the v0.1 quorum of 5 while the cluster rule runs at 4. The withhold-row collapse (0% pinned, 97.15% sampled) is therefore a *quorum* effect, not a spread-versus-cluster effect.

**Resolution.** A 2 × 2 ablation: {spread, cluster} × {quorum 4, quorum 5}.

### B.15 CHT: the ladder position must be a consensus artifact, or validity reads local time (lines 521–527)

If a block is valid only when produced by the leader at ladder position p, and p advances on each node's *local* timer, two honest nodes with different local timers accept different leaders' blocks for the same height. Block validity then depends on local time, contradicting "no safety decision reads a clock". The single-episode, 61-state `CHT.tla` model cannot observe divergence between nodes.

**Resolution.** Certify ladder advances with a quorum of signed timeout messages (timeout certificates, as in HotStuff/Tendermint view changes), making p a consensus artifact. State this in the contract and in the conformance checklist, and add a two-node model or record the gap in Limitations.

### B.16 The VDF factor of two is unjustified (lines 562–568)

t_VDF ≥ 2·Δ_R·t_block(min) blinds the withholder only if the *realized* reveal window never exceeds 2·Δ_R·t_block(min). The paper notes the adversary can stretch block production but never bounds the stretch. CHT's force-close supplies the bound: t_block,max = (ladder depth) × (local timeout). The principled condition is

    t_VDF  >  Δ_R · t_block,max.

Derive it; the factor 2 either follows from the chosen ladder depth and timeout or it does not.

### B.17 CREB shares are not publicly verifiable (lines 558–560)

share_j(t) = H(sk_j ‖ Block_{t−1}) can be verified by nobody but j. "There is no candidate set to grind" is therefore unenforceable: the committer may commit to any value.

**Resolution.** share_j(t) = VRF_{sk_j}(Block_{t−1}) with proof π_j. The VRF is already in the stack for sortition; the reveal becomes self-verifying, so the commit phase is unnecessary (reveal-only is simpler and strictly stronger). The construction is then RANDAO + VDF and should be cited as such.

### B.18 The beacon rates have no analytic baseline and do not fit one adversary model (lines 695–710, Table 4)

With the leader drawn uniformly over 21 validators (3 adversarial) and k adversarial seats:

| regime | paper | withhold any subset (2^k candidates) | withhold one share / greedy (k+1 candidates) |
|---|---|---|---|
| sampled seats | 28.05% | 28.65% | 26.01% |
| pinned, k = 3 | 48.7% | 70.86% | 46.02% |

The sampled figure fits the subset model (0.6σ); the pinned figure sits nearer the one-share model but 2.4σ above it. No single simple model reproduces both.

**Resolution.** Specify the withholding strategy space (which shares, joint or sequential) and the leader draw population. If leaders are drawn from the *committee*, the pinned fair share is 3/7 = 42.9%, and the printed "+34.4 pp against the same fair share" is wrong. Print the analytic expectation beside each measured rate, and state the standard deviation (0.78 pp at n = 2000) behind "within 2σ" (15.55% is 1.6σ; 14.35% is 0.1σ).

### B.19 Deployment sizes are minimal only for the capture tail (lines 180–183)

All three printed sizes are even. For even w, liveness already fails at w/2 adversarial seats (honest < q_w = w/2 + 1), and that tail exceeds 2⁻⁴⁰ at the printed sizes:

| φ | capture tail (printed) | liveness-failure tail, any w | smallest odd w |
|---|---|---|---|
| 0.20 | 108 | 111 | 111 |
| 1/3 | 416 | 423 | 423 |
| 0.40 | 1208 | 1217 | 1217 |

Odd w gives both guarantees at once because the two thresholds coincide. Also: the binomial is an approximation to finite-pool sortition (hypergeometric), and at the simulation's own 3-in-21 population capture is *impossible by construction* (max 3 seats), whereas the binomial at φ = 1/7 gives 1.0% per height. The simulation never exercises the capture regime; the paper should say so.

### B.20 Pinned mode conflicts with the eligibility rules (lines 495–499, 649)

In the +3 s row the dragged trio sits at |C − T| = 3 s, inside the WARNED band (Δ_w = 1 s < 3 s ≤ Δ_q = 5 s), hence ineligible, yet it is pinned into every committee. Either pinned mode bypasses DQP or WARNED is not implemented in the simulator. State which.

Separately: WARNED nodes "remain in the sortition pool" but are "excluded from committee eligibility". If a WARNED node is selected and cannot serve, the seat is empty and the honest count toward q_w shrinks. At the toy profile's zero liveness margin, each WARNED honest node (e.g. one recovering from a partition) is a NACK. Define whether seats are refilled.

---

## C. Refinements and more elegant formulations

### C.21 Collapse the two layers into one lemma

A Δt-wide window holding n timestamps ⇔ the n intervals [ts_i − Δt/2, ts_i + Δt/2] share a point. The cluster rule is therefore Marzullo with threshold q_w, and WTP is Lemma 1 under the substitution (m, f_s, ε_src) → (w, f_max, Δt/2). Lemma 2 becomes a one-line corollary; the paper gains a single mechanism checked by a single model.

### C.22 State the median bound as tight; present the mid-range as the alternative

The cluster mid-range (max + min)/2, equivalently the midpoint of the Marzullo intersection, is within Δt/2 of *every* cluster member, so its worst case is ε_src + δ_skew + **Δt/2** against **Δt** for the median. The trade-off is real (table in §B.8): under the all-merge +1.5 s attack the median errs by 2 ms and the mid-range by 749 ms; under the adaptive attack, 2000 ms versus 1000 ms. Neither dominates. Keep the median, add the tightness example, and note that with a millisecond-class Δt (§B.7) the difference becomes immaterial.

### C.23 Replace the single atomic interval with the acceptance region

Define R = { x : coverage(x) ≥ m − f_s }. Publish iff R ≠ ∅; output C_i = midpoint of hull(R); call a source *in-region* if it intersects R; flag after e_s consecutive ticks disjoint from R. Lemma 1 covers every point of R, so no tie-break exists: §A.5 vanishes, and refinement (i)'s sliver problem (line 371) vanishes with it.

### C.24 Prove the quorum identity instead of checking w = 4..13 (lines 471–476)

Every integer satisfies w = ⌊w/2⌋ + ⌈w/2⌉, hence w − (⌈w/2⌉ − 1) = ⌊w/2⌋ + 1. One line, all w.

### C.25 Give a closed-form sizing rule for the deployment profile

The Chernoff bound in Kullback–Leibler form, P[Bin(w, φ) ≥ w/2] ≤ exp(−w·D(½‖φ)) for φ < ½, gives a sufficient committee size for any share:

    w  ≥  40 ln 2 / D(½ ‖ φ),    D(½ ‖ φ) = ½ ln(1/(2φ)) + ½ ln(1/(2(1−φ)))

| φ | D(½‖φ) | closed form | exact minimum |
|---|---|---|---|
| 0.20 | 0.2231 | 125 | 108 |
| 1/3 | 0.0589 | 471 | 416 |
| 0.40 | 0.0204 | 1359 | 1208 |

Always sufficient, within 16%, and it lets an operator size w for any φ without a table. Pair it with the per-year accumulated rate (heights per year × tail) so the 2⁻⁴⁰ target has an operational meaning.

### C.26 Make the two MSTF fault budgets a feature

Having corrected §A.2, state that m = 2f_s + 2 is *chosen* so that safety tolerates one more corrupt source than liveness does, with the holdover rule as the liveness boundary by design.

### C.27 Compare fused error to the right budget (line 738)

"Fused error never exceeds 0.033 ms against the 50 ms budget": Δsrc is a pre-filter width, not an accuracy budget. Compare with ε_src.

### C.28 Make the conditional structure of the capture analysis explicit (lines 158, 172–183, 301–316)

The adversary model asserts f ≤ f_max per committee, then the capture paragraph says the assertion fails routinely. State it as: all committee-level results are conditional on f ≤ f_max; per height that condition fails with probability P_cap(φ) (binomial approximation; hypergeometric for finite pools); the suite's security is the conjunction of the conditional theorem and the sizing rule of §C.25.

---

## D. Verified correct

- P_cap at w = 7: 3.334% (φ = 0.20), 17.330% (φ = 1/3), 16.821% (φ = 0.33), 28.979% (φ = 0.40).
- Minimum w for the capture tail below 2⁻⁴⁰: 108, 416, 1208 (exact rational arithmetic; the preceding w fails in each case).
- Theorem 1's example: honest {0, 0.5, 1.5, 2.0} + adversarial {2.5, 3.0, 3.5}, Δt = 2: largest window [1.5, 3.5], size 5, median 2.5.
- Quorum identity q_w = ⌊w/2⌋ + 1 for all w.
- 28.05 − 14.29 = 13.76 pp; 48.7 − 14.29 = 34.41 pp; "≈ 2×".
- "Within 2σ" for 15.55%: 1.6σ at n = 2000.
- Median absolute T error ≈ 0.6 ms with no attack: median of seven N(0, 2 ms) has sd ≈ 0.95 ms, median absolute ≈ 0.64 ms; p99 ≈ 2.2 ms and max ≈ 3.1 ms over 2000 heights are consistent.
- +1.95 ms pinned sub-Δt bias: expected maximum of four N(0, 2 ms) = 2.06 ms.
- C3 arithmetic: DRIFTED at h = 22 after q = 3 dragged heights from h = 20; ACTIVE at h = 44 after r = 5 consistent heights from the h = 40 fix; 23 = 30 − 5 − 2 always-connected honest nodes.
- Look-back k ≥ Δ_R + ⌈t_VDF / t_block⌉ with t_block the minimum block time is the correct availability bound (slower blocks only help).
- All twelve bibliography entries (venues, volumes, pages, years).

---

## E. Reproduction

    python3 alarms_check.py > alarms_check-output.txt

Sections of the script: (1) P_cap at w = 7; (2) minimum w for capture, odd-w and liveness tails, exact rational confirmation; (3) hypergeometric census; (4) beacon analytic baselines; (5) cluster-rule Monte Carlo including the paper's example, the tightness example and the adaptive adversary; (6) F-24 atomic-interval census; (7) Lemma 1 fault-budget enumeration; (8) quorum identity and the Δt "formula".
