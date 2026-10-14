# Umbra v0.5.0 — THE MATHS-REPAIR PASS
## The Astra-6 review's mathematical findings, the dependency-order, the build-plan
## (2026-10-15 · phase-order derived from Astra's own cross-references)

The three criticals are the spine; the majors hang off them; the
notation-table (F19) underwrites everything. The repair-order below is
derivable topologically from the review's own cross-references — nothing
in the chain is re-derivable until its prerequisites are stated precisely.

---

## THE DEPENDENCY-ORDER (topological; nothing else before its prerequisites)

### 1. Finding 1 (CRITICAL) — the committee-time lemma
The chain's foundation. The current lemma conflates three different
quantities: the *source error* (clock vs true), the *delivery skew*
(when messages arrive), and the *timestamp error* (what gets signed).
The fix: a precise timestamp-model — define reference event t_h, the
local clock C_i(t), the timestamp-generation instant, the delivery-time
function. State which quantity ε_src bounds. The triangle inequality
then gives |T(h) − t_h| ≤ ε + Δt *without* δ_skew; δ_skew's role
(certificate-availability class) proves separately. Propagate the
corrected assumptions through Theorem cluster / Claim drag / abstract.

### 2. Finding 2 (MAJOR) — the fusion-selection rule
The counting-argument is valid; the passage to the *actual algorithm*
isn't. Define: N(x) (the coverage fn), the feasible set S = {x : N(x) ≥
m−f_s}, the selected connected component, the tie-break discipline, the
published value (point-in-S vs midpoint). Add pseudocode + the proof
that the implementation returns a qualifying point when one exists.

### 3. Finding 3 (MAJOR, after 2) — the pre-filter's availability
The pre-filter's plausibility-threshold can reject honest sources if the
node's own clock is displaced. Formal: the condition (B, Δ_src, ε_src)
under which honest intervals survive the filter; the resynchronisation
class; the four separate metrics (incorrect published / honest rejected
/ holdover entry / recovery).

### 4. Finding 4 (MAJOR, after 1) — the committee-safety's narrowest form
State the *narrowest provable form* (the quorum property + cluster-
width bound + honest-timestamp premise + the committed-statistic-in-
cluster premise). Move the median-identity / honest-dominance /
drag-resistance claims to separate propositions with their own named
assumptions.

### 5. Finding 7 (MAJOR) — the sampling-model precision
State WHICH model: independent-Bernoulli (binomial) or fixed-size
without-replacement (hypergeometric) or weighted-VRF. If without-
replacement: the hypergeometric tail on the *actual* validator
population. If binomial: the explicit error-bound. Distinguish
committee-capture-probability from end-to-end timestamp-manipulation
probability.

### 6. Finding 8 (MAJOR, after 7) — the security-horizon
Define the target over a *deployment horizon*, not just per-height.
The bounds: at-least-one-capture over n heights; the adversary-share
variation; the adaptive-corruption + membership-secrecy classes.

### 7. Finding 9 (CRITICAL) — the CREB claim's narrowing
Define the adversary's utility + the measured experiment. The four
separate classes: outcome-selection-bias / veto-power / availability/
economic. **Replace "zero expected gain" with: "the adversary cannot
condition its withholding decision on the final VDF output under the
stated timing assumptions"** — then prove *that*, and quantify the
remaining veto/availability advantage.

### 8. Finding 10 (CRITICAL) — the VDF-timing's protocol class
Formalize ONE of: (a) bound the reveal-window's *max* wall-clock under
the synchrony assumptions and calibrate t_VDF against *that*; (b) a
wall-clock reveal-deadline with its stated timing assumptions; (c)
secure under unbounded stretch. Also: distinguish the VDF's sequential
delay from a wall-clock deadline that's distributedly-enforced.

### 9. Finding 11 (MAJOR, after 10) — the look-back's dependency
Specify: beacon-generation → finalization → VDF-evaluation →
consumption's exact chain. The block-time bounds; the finality-latency;
the VDF-time; the data-availability; the force-close class. The
state-machine (F18's COMMITTED/REVEAL_OPEN/REVEAL_CLOSED/VDF_PENDING/
FINALIZED/UNAVAILABLE). Prove: *finalized-before-consumed*.

### 10. Finding 12 (MAJOR) — the DQP transition-precision
eligibility(i,h) as committed-state's deterministic function; the
state-transition order per height; the threshold-class's comparison-
time (current vs previous committed T); the missing-reading's drift-
streak class; the alternating-node case. The transitions-table with
the boundary-cases named.

### 11. Finding 13 (MAJOR, after 12) — the robust thresholds
Derive the conservative trigger from E_T + E_C: d_i > Δ_q + E_C + E_T.
False-positive/false-negative classes *seprately*. If heuristic: the
calibration methodology stated.

### 12. Finding 15 (MAJOR, after 1+2+9+10+12) — the composition table
The assume-guarantee table (5 rows: each component's premises,
guarantees, downstream-consumers, failure-modes). Then the core
composition-proof under a stated global model, OR the contribution
*narrowed* to "a separately-specified suite with a proposed
composition argument."

### 13. Finding 19 (MODERATE, run in parallel) — the notation/units
table
The 8-row table (ε_src / Δ_src / δ_skew / Δ_t / Δ_w/Δ_q / Δ_R /
t_VDF / t_block): each one's operational definition, assumed-vs-
derived class, and which theorem consumes it.

---

## THE BUILD-MODE (per carbon's style: the proofs in dependency-
##     order; nothing rewritten wholesale)

Each finding's fix = a *focused edit*, not a rewrite:
1. the *lemma/theorem text* repaired in-place (the notation-table's
   row = the parameter's operational definition)
2. the *proof* rewritten to carry the stated assumptions
3. the *claim* narrowed where the class demands it
4. the *simulation/formal* class pointed at the model that
   *corresponds* (the traceability-class; F16's matrix)

Each fix's class carries its verification: the repaired claims'
lines re-checked against Astra's own wording (the review-citation
class).

---

## THE BLIND-QUORUM CLASS (the protocol carbon set)

After the maths-repair pass completes: the repaired manuscript's
*claim-class* runs the blind second-family check AGAINST the
review's own findings (the reviewer who never sees the repair's
reasoning). The class: the blind second-reviewer reads the
repaired claims in isolation and grades. The pass criteria: the
criticals' repaired forms carry no residual class-violation; the
proof-chain's new dependencies all stated explicitly.

## THE BLIND-COPY's STATUS:

The blind-tex + the built PDF (now sitting in ~/umbra/) will carry
the *repaired* class (the v0.5.0 class) after the maths-repair
completes. The re-baked blind copy = Astra's blind-quorum's own
second-pass target.

---

## THE CRITICALS' SUMMARY (the three the review insists on, named)
1. **F1**: the committee-time lemma's delivery-skew conflation — the
   proof needs a proper timestamp-model
2. **F9**: the CREB claim's too-broad zero-gain form — replaced with
   "cannot condition its withholding on the VDF output"
3. **F10**: the VDF's wall-clock vs the stretched-reveal-window
   gap — one of three formalizations chosen, stated, proven

The majors (F2/F3/F4/F7/F8/F11/F12/F13/F15) hang off the criticals'
foundations; the notation-table (F19) underwrites everything.
EOF
---
## 2026-10-15 UPDATE — THE SECOND BLIND REVIEW LANDED (Fable 5.1, 252 lines)

Fable-5.1's verdict: **"the load-bearing mathematics holds"** — the
plateau-law class (the quorum identity, the w=7 capture tails, the
deployment sizing 108/416/1208 all *reproduce exactly*), with **2
numeric errors + 4 false/unprovable statements + 1 design-level
problem + the rigor-gap cluster (the HEARTBEAT undefined)**.

THE COMPARISON (the three reviews' consensus):
Astra-6's three criticals (the committee-time lemma's timestamp-model /
the CREB's zero-gain narrowing / the VDF's stretched-block gap) =
Fable-5.1's three top-ranked items (§B.7 the HEARTBEAT undefined —
*the root-cause class under Astra's F1* + §B.9 the pre-filter's
holdover deadlock + §B.15 the CHT ladder-certification). Different
vocabulary, the same three wounds — INDEPENDENTLY FOUND.
Fable-5.1's unique catches (beyond Astra's): the Δ_w/WARNED
contradiction (§A.3: the honest witness inside an accepted cluster
sits up to Δt=2s from the median; Δ_w=1s WARNs every honest witness
in the class = the DQP's own parameters contradict the WTP's
acceptance); the F-24 tie-not-max finding (§A.5); the B.8
adaptive-adversary (2000ms mean drag = the worst case NOT
simulated); the B.13 tie-break exploit; the B.14 quorum-confound
(the spread-rule at q=5 vs cluster at q=4 = the comparison's
confound); B.20 (pinned-mode vs WARNED-eligibility conflict).
THE REPAIR-ORDER'S REVISION (the two reviewers' findings merged
topologically):
1. **§B.7 the HEARTBEAT defined** (NEW PREREQUISITE: everything
   else's form depends on it: Lemma 2's δ_skew, Δt's derivation,
   the WTP model's checked-class): choose reading-2 (the scheduled
   instant) and derive Δt from the honest spread (millisecond-class)
   — this SHRINKS every downstream bound.
2. F1 (the timestamp-model) = B.7's downstream (the clock/delivery
   distinction, once the heartbeat's defined)
3. §A.3 the Δ_w/WARNED fix (the transition-table + the streak)
4. §B.9 the pre-filter's holdover-deadlock (the Δsrc(τ) widening)
5. §B.15 the CHT ladder-certification (the timeout-certificates
   class: the p = consensus-artifact fix)
6. §B.17 the CREB shares' VRF-verifiability (the commit-phase
   removal: the construction named RANDAO+VDF)
7. B.16 the VDF factor-2's derivation (t_VDF > Δ_R·t_block,max)
8. F7/F8 the sampling-model + the horizon (Fable's C.25 the
   Chernoff-based closed-form sizing rule: w ≥ 40·ln2/D(½‖φ))
9. F2/F3 (the fusion-selection rule + the pre-filter's metrics)
10. F9 (the CREB's zero-gain → narrow: cannot-condition-on-output)
11. F12/F13 (the DQP transition-table + the ELIGIBILITY fix: the
    WARNED-nodes' exclusion FROM SORTITION)
12. B.14 (the 2x2 ablation: spread/cluster × quorum 4/5)
13. F15 (the composition table) — last
THE BLIND-TWO-SOURCE CONVERGENCE = THE WEEK'S QUORUM PROTOCOL
WORKING: Astra's criticals + Fable's top-three overlap at the
same wounds from independent readings; the repair-order's
authoritative form = the merged class.

---
## 2026-10-15 (cont.) — carbon's closing note on the two reviews: "really i should have asked for elegance, not a red marker"

"really i should have asked for elegance, not a red marker"

REGISTERED — and it IS the right observation: both reviewers read
the paper as an *examiner* (find the errors); the THIRD mode —
the *referee's* frame — asks: what's the most elegant form of
this? (the class where Fable-5.1's C-series already lives: C.21
the Marzullo-collapse (the two layers → one lemma); C.23 the
acceptance-region form (R = {x: coverage ≥ m−f_s}, the output =
midpoint of hull(R): the tie-break problem VANISHES); C.24 the
one-line quorum identity; C.25 the Chernoff closed-form sizing)
— the elegance-direction was IN the review's own refinement-
section; the red-marker section just spoke louder. THE REPAIR-
ORDER'S FINAL-CLASS: the elegance-items (C.21/C.23/C.24/C.25)
get built INTO the repair (not appended): the Marzullo-collapse
= the actual fix for F2 (the selection-rule finding's cleanest
class); the acceptance-region = the algorithm's own final form;
the C.25 sizing-rule = the F7/F8 class's real answer (the
operator sizes w for any φ without a table). RED MARKER +
ELEGANCE = the correct review-class (the two are not exclusive:
Fable's review carried both; Astra's carried mostly red).
THE BOOK-CLASS LESSON (the Selection Pathologies' own rule):
THE ELEGANCE-CLASS IS THE PROPHYLACTIC'S SIBLING — the correct
form prevents the pathology (a rule that needs no tie-break =
the acceptance-region; a sizing-rule with a closed form = the
sizing-table's retirement); the review's red marks = the
post-hoc detection; the elegance = the pre-hoc prevention:
SAME LAYER, DIFFERENT TIME-DIRECTION (the bias-map's own
temperature-axis at the writing-class).
