# CHANGELOG — Umbra Temporal-Integrity Suite

All notable changes to the suite are recorded here. The paper
(`paper/main.tex`) carries the repaired claims plus the review
acknowledgment; the per-finding repair record lives in this file (layer
separation: the paper is the read artifact, the ledger is the work record).

## v0.5.0 — the two-review repair pass (2026-10-15)

Applied from the merged repair-order over TWO external reviews: the
v0.3.0 review (Astra, 20 findings, repaired in v0.4.0) and the second
blind review of v0.4.0 (Fable 5.1, `review/fable-5.1-review-2026-10-15.md`,
28 corrections in classes A/B/C). The two reviews' critical findings
converged on the same wounds from independent readings. The merged
order's 28 classes were audit-verified green against the final text.

Structural (the elegance class):
- **The acceptance-region form** — MSTF and WTP now share ONE mechanism:
  R = {x : coverage ≥ threshold}, publish iff R ≠ ∅, output = the
  midpoint of hull(R). No tie-break class, no sliver degeneracy,
  refinement-monotone. The Marzullo-collapse stated: WTP = Lemma 1
  under the substitution (m, f_s, ε_src) → (w, f_max, Δt/2).
- **The quorum identity proven one-line** (w = ⌊w/2⌋ + ⌈w/2⌉), retiring
  the w = 4..13 enumeration.
- **The Chernoff closed-form sizing rule** w ≥ 40·ln2 / D(½‖φ) added
  next to the exact table; the deployed w is odd (111/423/1217).
- The composition table (assume–guarantee, 5 layers) added.

Criticals closed:
- **The heartbeat defined** (the scheduled instant t_h): delivery gates
  arrival, not value; δ_skew drops from the committee-time error-bound
  (bounded separately as certificate-availability); Δt re-derived ≈
  2ε_src + guard (ms-class achievable; the 2 s profile = conservative
  guard).
- **The Δ_w/WARNED contradiction fixed**: Δ_w > ε_src + Δt + e_i — an
  in-cluster honest witness never warns; sortition eligibility =
  ACTIVE-class only, resampled not empty-seated; the e_s streak gates
  the flip; the WARNED→ACTIVE transition stated.
- **The sound-witness class** defined (honest ∧ Lemma 1's premise
  holds); one-timestamp-per-seat ENFORCED (conflicting certificates =
  chain-visible equivocation evidence).
- **The cluster tie-break fixed**: minimal occupied width, then
  earliest (defeats the 3-seats-at-h₁−Δt plant).
- **Lemma 1's budget-split corrected**: safety survives m − f_s − 1
  corrupt sources, liveness f_s; the m = 2f_s+2 asymmetry stated as
  the design choice.
- **The holdover deadlock removed**: Δsrc(τ) = Δsrc⁽⁰⁾ + ρτ widening;
  the availability constraint in Table 1.
- **CHT timeout-certificates**: every ladder step = a quorum-signed,
  height-scoped consensus artifact (the ladder inherits the committee
  fault model).
- **CREB shares VRF-verifiable**, the commit phase removed (reveal =
  commitment); the VDF factor-2 derived; the zero-gain claim narrowed
  to cannot-condition-on-output.
- **The DQP transition table** (9 transitions, deterministic,
  alternating-node case resolved) + the robust thresholds
  (|Cᵢ − T| > Δq + E_C + E_T).
- **The census corrected** (exact hypergeometric 27.4/47.9/22.1/2.6;
  two prior analytic cells were miscomputed).
- The F-24 counterexample dissolved by the region-form; the B.8
  adaptive-adversary caveat, B.18's strategy-space, B.20's
  pinned-vs-eligibility relationship, B.19's odd-w rule all stated;
  the C.22 mid-range alternative noted; C.27's fused-error compared
  against ε_src; the A.6 metadata (v0.5.0 date) closed; F23's
  author-block verified intact.

Artifacts: the sim re-run green post-repair (C1–C5 identical to the
paper's tables, byte-identical C2, quarantines = 0); the A.3/Δt
annotations carried into `sim/umbra_sim.py`'s profile comments; dead
shadowed `mstf_run` removed from `sim/umbra_sim.py` (`SIM-REPORT.md`
verified byte-identical).
v0.5.0 artifact & manuscript verification pass (2026-11-11):
- **New TLA+ modules & controls (`formal/`, 16/16 runs as designed)**:
  - `MSTF_HOLD.tla` (69,120 states) + `MSTF_HOLD_CTRL.cfg`: checks
    acceptance-region `hull(R)` midpoint safety, re-acquisition liveness
    under `Delta_src(tau) = Delta_src^(0) + rho*tau`, and the fixed-window
    holdover starvation deadlock (`RegionFixed = {}`).
  - `CHT_CERT.tla` (824 states / 2,472 temporal product states) +
    `CHT_CERT_CTRL.cfg`: checks `q_w`-quorum timeout certificates on CHT
    ladder steps (`InvNoByzantineSkip`, `InvCertifiedStep`, plus all three
    temporal liveness properties; dropping honest signature fairness stalls
    at `f_max < q_w`).
  - `DQP_V05.tla` (401 states / 1,604 temporal product states) +
    `DQP_V05_CTRL.cfg`: checks the 9-transition `WARNED` eligibility machine
    with `e_s` streak and rolling `badCount` (`EvAltQuarantine` catches
    alternating `Warn`/`Dragged` toggles; legacy reset control exhibits the
    2-state evasion cycle).
- **New companion simulation (`sim/umbra_sim_v05.py` → `sim/SIM-REPORT-V05.md`)**:
  verifies `hull(R)` C5 accuracy + 4 pre-filter metrics + 2-hour 10 ppm TCXO
  holdover starvation control (0.0% vs 100.0% re-acquisition), WTP
  minimal-occupied-width tie-break vs planted cluster (-2001.95 ms vs -0.03 ms,
  100% defeat) + 2x2 form/quorum ablation, and DQP `WARNED`-band edge table
  (16.1% 5-cluster overlap at +2.0005 s; 0% false warnings) + alternating-node
  containment.
- **Manuscript polish (`paper/main.tex` → `paper/main.pdf`)**: repaired all
  tag-strip punctuation/parenthesis scars and leaked reviewer codenames,
  fixed Table 1's 465 pt page overflow (wrapping `p{}` columns; 0 page-boundary
  warnings), reconciled all formal/simulation citations with the checked
  artifacts, and rebuilt `main.pdf` cleanly via `tectonic`.

## v0.4.0 — the repair pass (2026-10-09; kanban t_2be4fa53)

Applied from the external mathematics-and-design review of v0.3.0
(`review/Maths and design review.txt`, 2026-10-08, 20 numbered findings).
Every repaired claim was re-derived mechanically in-session and re-checked
against the review's own wording (claims verified: quorum identity w=4..13
by script; capture probabilities 3.33%/16.82%/28.98% by exact binomial on
7-seat committees; hypergeometric seat census 26.10/48.40/22.25/3.25% vs
analytic 27.37/47.93/22.11/2.63%; worst-case straddle geometry by
construction; DQP drag-band table). The repaired set passed a blind
second-model review before the version bump (protocol: heterogeneous
second-family reviewer, blind to the repair reasoning; see the run record
in the agentworld log). Itemized:

### Critical repairs

- **[review #1 — the quorum "revision" is mathematically a no-op]** The
  v0.3.0 framing (Contribution 2, Theorem-2 discussion, "raises the
  adversarial bar") was mathematically false-as-claimed: for every w
  (verified for w = 4..13), with f_max = ⌈w/2⌉ − 1, w − f_max equals
  ⌊w/2⌋ + 1 — the strict majority. `paper/main.tex` Contribution (2)
  and the Theorem-2 discussion rewritten: the rule is stated as the
  majority quorum it is; the false "raises the bar" sentence removed;
  capture defense located in committee sizing, not the formula; the review
  thanked in the Acknowledgment (Conclusion). What actually changed at
  v0.2.1 (F-20): the v0.1 quorum was ⌈w/2⌉ + 1 (majority + 1; the sim's
  `need01 = (w+1)//2 + 1`), liveness-fatal under a full coordinated
  drag/withhold by f_max witnesses — the F-20 repair lowered the quorum to
  majority. Both the old formula value and this history are now stated in
  the paper. (F-20's own prose "⌊w/2⌋+1 (= 5 of 7)" carried the same
  conflation — noted here; `clean/review.md` is the archive and is NOT
  edited in place.)
- **[review #2 — committee of 7 cannot meet the adversary model]** The
  paper's adversary model said "within any committee of size w it corrupts
  f < ⌈w/2⌉" as if implied by the < 50% overall bound; it is not (random
  sampling). Fix: adversary model corrected (corrupts at most
  f_max = ⌊w/2⌋ per committee as the REQUIRED premise); NEW paragraph
  "Committee sizes are honest here" states w = 7 as a TOY PROFILE, NOT a
  security parameter, with the exact capture tail
  P_cap(φ) = Σ_{k≥4} C(7,k) φ^k (1−φ)^(7−k) = 3.3% / 16.8% / 29.0% at
  φ = 0.20 / 1/3 / 0.40 (expected heights to first capture 30.0 / 5.9 /
  3.5 — tool-verified); deployment sizing target (P_cap ≲ 2^−40,
  Algorand-scale committees) referenced in Section 2 (Adversary) and
  Limitations. Theorem 1 retitled **Claim** [review #13] with the concrete
  per-height capture-rate form (the "superlinear in selection secrecy"
  formulation retired).
- **[review #3 — the safety bound: wrong Δt/2 and wrong max() combination]**
  Lemma 2 / Lemma 1 (committee time) restated ADDITIVELY:
  |T(h) − true| ≤ ε_src + δ_skew + Δ_t, with δ_skew (witness delivery
  skew) added to the parameter set (Table 1). The max(ε_src, Δ_t/2) form
  removed everywhere (grep-verified). The Δt/2-of-honest-witness clause
  replaced by the true claim (T is within Δt of the in-cluster honest
  timestamp); the "median is honest" claim stated ONLY under the extra
  honest-spread ≪ Δt condition (both named straddle counterexamples
  reproduced and verified in-session: the review's 5-value table and the
  mixed-window worst case; in both, the ADDITIVE bound holds and the
  Δt/2/median-identity claims fail). Even-n median and the equal-size
  tie-break now defined in WTP §Cluster-quorum acceptance
  [review #3(c)-tail]. WTP.tla's model-checked Safety property was already
  the additive class (eHon + Δt) — the paper now cites it faithfully.
- **[review #5 — CHT ladder impossible as written / FLP]** Section CHT
  rewritten around the NOW-VERIFIED models: `formal/CHT.tla` (61-state
  liveness model: PropLadderAdvances, PropChainProgress, PropNoDeadWait —
  all PASS with fairness only on local processing + beacon finality;
  NetworkTick deliberately unfair) and the negative control
  `formal/CHT_V02.tla` reproducing the v0.2 timeout-free stall as a
  1-state counterexample. Restated rule adopted in the
  checklist (Appendix C item 1): "no SAFETY decision reads a clock;
  liveness-only local timeouts counted in local elapsed time, never inputs
  to validity/acceptance/ordering." DLS 1988 (partial synchrony) cited.
- **[review #6 — VDF units / availability]** CREB: t_VDF restated in
  wall-clock (t_VDF ≥ 2Δ_R·t_block); the reveal window's stretchability
  named; the availability bound k ≥ Δ_R + ⌈t_VDF/t_block⌉ added to
  Table 1; force-close on liveness timeout wired as the availability
  fallback (Sections CHT/CREB); the cross-height pipeline model explicitly
  future work (`formal/LIVENESS-GATE.md` §5).

### Significant repairs

- **[review #7 — Lemma 1 missing acceptance threshold]** MSTF section: the
  acceptance threshold rule added — fused clock published only when the
  accepted interval's coverage ≥ m − f_s; otherwise holdover, publish
  nothing. Honest interval defined as the box I_j ⊆ [t − ε_src, t + ε_src]
  (ε_src CONTAINMENT, not intersection-containment) — the reading the
  TLA+ model already checks.
- **[review #8 — the published counterexample misdescribed]** The true TLC
  trace is now published (`formal/tlc-logs/control-MSTF-CLAIMTRACE-EXPECTED-VIOLATION.log`,
  produced this pass against `formal/MSTF-CLAIMTRACE.cfg`): the actual
  counterexample (lo = ⟨−2,−2,−1,−5⟩, hi = ⟨0,0,0,−2⟩, est = −1) is
  SHARPER than the text's version — all three honest intervals contain
  true time and DO mutually intersect; joint honest+faulty coverage still
  carries the max-count point (−2) outside the honest intersection.
  The paper's Lemma-1 discussion and formal section replaced with the
  trace-accurate description (the old wording's "need not intersect..."
  attribution retired; the faultiness of the "miscalibrated estimate"
  interaction is est = −1 in the state).
- **[review #9 — DQP quarantine gap (Δ_q = 5 s ≫ Δ_t = 2 s)]** The review's
  alternative adopted: WARNED is DEFINED (formally: sustained
  out-of-cluster evidence in the band 1 s < |C_i − T| ≤ 5 s) and carries
  committee-eligibility exclusion (not pool exclusion; DRIFTED remains
  pool-excluded). Δ_q stays 5 s (raising quarantine at q=3/r=5 on a
  hysteresis machine would quarantine partitioned honest nodes; the sim's
  C3 numbers and the DQP model are calibrated to 5 s). Table 1's Δ_q row
  states the WARNED exclusion. The gap itself is MEASURED: the drag-band
  table in `sim/SIM-REPORT-PINNED.md` (drags 1.0–8.0 s: which fall
  out-of-cluster, which quarantine). o_max added to Table 1 [review #9
  final bullet].
- **[review #10 — slew-only vs re-entry times]** MSTF section: the resync
  proof is specified — an authenticated re-establishment of the source set
  authorises a one-off bounded step from the slew path under
  chain-visible evidence; other backward steps remain attack signatures.
  (C3's +8 s re-entry at r = 5 heights is thereby consistent.)
- **[review #4 — the sim didn't test the worst case]** The sampling
  confound is now measured and priced IN THE PAPER: seats-per-height
  census (sampled 26.10% / 48.40% / 22.25% / 3.25% vs analytic
  27.37 / 47.93 / 22.11 / 2.63 — `sim/umbra_sim_pinned.py` S0); the
  spread rule's 27.0% / 2.85% rows are named as the SAMPLING ARTIFACT
  they are (matching the no-seats and all-seats rates); Table 2 relabeled
  ("cluster rule"/"spread rule", sampled-seats caption); NEW pinned
  worst-case table (Table 3): adversary pinned at f_max = 3 seats in
  every height — cluster rule 100% in ALL five attacks; spread rule
  0.000% in wild/drag3/withhold; withhold-pinned = the F-20 stall
  deterministically (v0.1 NACKs every height); sub-Δt drag biases the
  median +1.95 ms signed (measured, within bound, stated). NEW pinned
  CREB leg: no-VDF bias at max seats 48.7% (+34.4 pp) vs VDF-blind
  14.35% ≈ fair — the claim's ordering robust to the sampling confound.
  adversary-seats-per-height reporting added per the review.
- **[review #14 — "T err" metric]** Error metric stated in the simulation
  section: T error = T(h) − t_h against TRUE time; table quantiles are of
  the SIGNED error (median of ~7 symmetric N(0,2ms) errors ≈ 0.00 — the
  table's p50 semantics decoded in-session by recomputation, matching the
  committed sim byte-identically), max is absolute. Table headers
  relabeled ($T − t_h$ err). (Verdict: measured correctly against true
  time all along; the header was the defect.)
- **[review #15 — Δt formula vs sim]** Verified in-session: Table 1's
  max(2·p99 skew, 1 s) with p99 latency 0.76 s gives 1.52 s, the sim uses
  Δt = 2 s (a profile choice, not derivable from the formula). Table 1's
  Δ_t default cell amended from a formula to "(profile) 2 s".
- **[review #16 — who found the bugs]** The three-way contradiction
  (conclusion: "two of four" / §formal: "three by models+sim, one by the
  checker" / appendix: "produced by the artifacts") repaired to the
  RECONCILED TRUE account (verified against `clean/review.md` F-20/F-21/
  F-23/F-23 sources): all four (F-20, F-21, F-23, F-24) were produced by
  the validation artifacts — three while building the corresponding
  simulation tests (C1, C5, C5-recovery), one (F-24) by the model checker
  itself; the v0.3.0 conclusion's "two of the four" was wrong, and the
  external review of v0.3.0 supplied the three additional mathematics
  corrections carried here. Conclusion + §formal now state exactly this,
  consistently.

### Data/presentation

- **[review #17]** "Exhaustive" model checking renamed: bounded, exhaustive
  over each model's stated finite domain (the standing statement lives in
  `formal/LIVENESS-GATE.md` and is cited in the formal section; WTP's
  3,888 corrected to "the full assignment domain" phrasing).
- **[review #18]** Zero-margin liveness at f = f_max stated in Theorem 2
  (liveness clause) + Limitations (new item): one additional honest loss
  NACKs the height; margin via larger committees is future work.
- **[review #19 — citations]** RFC 8915 authorship corrected
  (D. Franke, D. Sibold, K. Teichel, M. Dansarie, R. Sundblad — verified
  directly against the RFC editor text; "K. Deutsch" was wrong);
  Srikanth–Toueg corrected to "Optimal Clock Synchronization", JACM
  34(3):626–645, 1987 (verified: ACM DL, DBLP, the paper's own printed
  header); Dolev et al. 1986 enriched with pages 499–516 and de-tangled
  from "consensus with authenticated messages" (it is approximate
  agreement) in the intro; DLS 1988 (JACM 35(2):288–323) and FLP 1985
  (JACM 32(2):374–382) added — metadata verified live in the liveness-gate
  work (the DLS volume was corrected there by the same live-check class);
  Marzullo: OSR 19(3):44–54, **1985** (1984 in v0.3.0; per_ntp.org
  bibliography; Stanford CSL-TR-83-247 1983 is the underlying report);
  drand: the "CT-RSA, 2022" venue could NOT be verified (the paper that
  exists under that title is Gailly et al.'s PLRS 2020) — the citation is
  repaired to the verifiable form (Protocol Labs research artifact +
  repository) rather than an unverifiable venue; Bhatti–Humphreys
  corrected to NAVIGATION 64(1):51–66, 2017 (v0.3.0's "IEEE/ION PLANS,
  2014" was the wrong paper/venue — the PLANS 2014 ship-control
  demonstration is a different paper) and retitled to the full published
  title.
- **[review #20]** "vetto" → "veto"; table-2 labels de-versioned
  (cluster/spread rule; the profile row "v0.2.1" removed); the symbol f
  disambiguated: f (adversary bound) vs adversarial seats/k (actual seats
  — the census reports seats, never "f of w" for achieved counts);
  "Figure-row" → "Table" in the WTP discussion.

### Blind second-family review (the quorum protocol; pre-bump gate)

The repaired claim set was sent, BLIND (claims only, no repair reasoning,
no repo access), to an independent reviewer on a different model-family
arrangement. Verdicts: **10 SOUND / 1 DEFECT / 1 UNCERTAIN** — with every
numeric verified by the reviewer's own scripts (min-w committee sizing for
the 2^-40 capture tail computed exactly: **108 at phi=0.20, 416 at
phi=1/3, 1208 at phi=0.40** — re-verified here by exact rational
arithmetic). The three required edits were applied BEFORE the version
bump:

1. **C9 DEFECT (fixed)**: the review-pass text had claimed a node at
   2 s < d <= 5 s is "ALWAYS out of every cluster" — false at the band's
   lower edge (counterexample d = 2.0005 s with ~3 ms honest spread: a
   2 s-window anchored at the node holds all 4 honest timestamps plus the
   node, n=5 >= q_w). Repair: the WARNED band's lower edge restated as
   statistical (beyond Dt by more than the honest spread), not a hard 2 s;
   the DQP section's WARNED item cross-references the caveat.
2. **C4 UNCERTAIN (fixed)**: Lemma 2's premises made explicit — one
   timestamp per witness signature (two from one seat is not protocol
   behavior) and delta_skew binding exactly that transmitted timestamp.
3. **C2 wording (fixed)**: the capture tail at phi = 1/3 is 17.33% exact;
   the decimal-0.33 read (16.8%) named as such in the text. (Verify-the-
   verifier datum: the external review's own "~17%" table value was
   correct, and our in-session check that "confirmed" its 16.8% had
   plugged the decimal — the blind pass caught what the shared-frame
   session check could not.)

Also adopted from the reviewer: "reduces to the sampling-noise floor" for
the VDF's effect (not "eliminates"), and the C13 provenance-plausibility
note (F-21's mapping to the C5-recovery test is documented in the design
review archive, not re-derivable from claims alone — acceptable under the
packet protocol). Reviewer's closing: with the three edits, "the suite is
internally consistent and I would sign it."

### Version, tools, verification

- TLC version in the formal artifacts: TLC 1.8.0 (paper) → TLC2
  2026.09.17.032053 (the checked version — verified live this pass).
- The formal suite re-ran GREEN this pass as the regression fence: MSTF
  144,342 / WTP 3,888 / DQP 260 distinct states (identical to the paper's
  numbers), plus the liveness layer WTP_LIVE 191,664 / DQP_LIVE 120
  (temporal-dup 240) / CHT 61, plus controls firing as designed
  (CHT_V02, WTP_LIVE_CTRL, DQP_LIVE_CTRL) — 10/10 runs as designed.
- NEW artifact: `formal/MSTF-CLAIMTRACE.cfg` +
  `formal/tlc-logs/control-MSTF-CLAIMTRACE-EXPECTED-VIOLATION.log`
  (review #8's published trace).
- NEW artifact: `sim/umbra_sim_pinned.py` → `sim/SIM-REPORT-PINNED.md`
  (review #4's census + pinned re-runs incl. the CREB leg;
  `sim/umbra_sim.py` UNTOUCHED — the committed report regenerates
  byte-identically from it, verified this pass).
- Paper builds clean (2→4 cosmetic hbox warnings: none errors; v0.3.0
  shipped with 2).

## v0.3.0 — 2026-10-08

- Author line, AI Contribution Disclosure section (IACR "Substantial AI
  contribution"), disclosure ledger pointer, responsibility statement.
- Builds 9pp clean. (Superseded by v0.4.0's repairs; see above.)

## v0.2.1 — 2026-09-20 (snapshot)

- Quorum revision per F-20 (q_w = w − f_max), Marzullo selection policy per
  F-21, shadow revalidation per F-23, fusion-lemma ε-containment per F-24;
  the v0.1 spread-rule contrast in the simulation.

## v0.1 / v0.2 — 2026-09-20 (pre-history)

- Original white-paper drafts; the design review (24 findings, F-1..F-24)
  in `clean/review.md`.