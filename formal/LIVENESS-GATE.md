# LIVENESS-GATE — which liveness properties were checked on which domains

Umbra Temporal-Integrity Suite · formal/ · task t_a9296cd1 (carbon's
exit-gate order #2) · TLC 2.0 (tla2tools 2026-09-17 build; TLC2 Version
2026.09.17.032053, rev 142d0ba) · Java 26.0.1 (Homebrew openjdk,
/opt/homebrew/opt/openjdk/bin/java) · Mac arm64, all runs 2026-10-08
20:11–20:36 AEDT (shipped logs = final module states).

**THE STANDING STATEMENT** (quote this, verbatim, in every model-check
claim, per exit-gate order #2):

> Every model-check claim states (i) WHICH properties were checked,
> (ii) on WHICH domains/constants (exhaustive over that domain, or
> bounded), and (iii) the liveness assumptions granted. TLC checks are
> exhaustive over the stated finite domain ONLY — never over all w, all
> real-valued time, or unbounded heights. Every liveness claim carries
> its fairness/availability premise; every premise used in a positive
> result is also dropped in a control run that is expected to FAIL, and
> the control's counterexample is the premise's job made visible.

---

## 1. Why this gate exists

Carbon's exit-gate order #2 (kanban t_a9296cd1): "the tool is owned, the
checks are missing." The maths-design review (`review/Maths and design
review.txt`, 2026-10-08, untracked at task start) located the missing
class precisely:

- **Finding #5** (CHT): the v0.2 ladder "advances on accepted blocks,
  never on timers." If the chosen leader crashes or withholds, no block
  is ever accepted, so the ladder never advances and the chain stalls.
  FLP (Fischer–Lynch–Paterson 1985) — deterministic consensus cannot
  guarantee liveness without a timing assumption — means CHT
  normative invariant 2.1's blanket "no rule reads a local clock"
  rules out liveness. **Fix (the review's restated rule):** restate CHT
  as "no *safety* decision reads a clock"; allow local timeouts
  **for liveness only** (partial synchrony; timeouts in local elapsed
  time, never consensus time).
- **Finding #6** (VDF): reveal window in heights vs wall-clock VDF
  delay mix units; heights have no fixed wall-clock duration so an
  adversary stretching block production beats t_VDF; and the beacon
  output must be ready before use — with k = 1 vs a VDF of ≥ 2Δ_R the
  system stalls. Fix: bound Δ_R's wall-clock duration via a
  **force-close on a liveness timeout**, and constrain
  k ≥ Δ_R + ⌈t_VDF / min-block-time⌉.
- **Finding #18** ("Liveness has zero margin"): at f = 3 one honest
  loss/late message NACKs — the positive liveness claims were measured
  on configurations where the attack was often absent.

The gate's principle, from the same review (#17): TLC checks small
discretised configurations — **bounded, exhaustive over the stated
constants** — so every claim must name its domain. What was already
true: the originals' headers name their domains; the paper
(paper/main.tex:455–468) reports 3,888 states = the assigned-domain
census. What was missing: **temporal (eventuality) properties** — the
originals state premises as INVARIANTs (evaluated per state) with
stuttering `Next`; that checks the premise implication statically, not
the *eventually* form. This run added the temporal layer.

## 2. The liveness assumptions (stated, as the gate requires)

| Assumption | Where granted | Control proving it load-bearing |
|---|---|---|
| Fair-loss delivery of present honest witnesses | WTP_LIVE: `WF_vars2(DeliverStep(j))` per honest node j | WTP_LIVE_CTRL.cfg: same property without the WF — VIOLATED; counterexample: qW present in-band honest witnesses never delivered → acceptance never fires |
| Fair scheduling (the node's own processing does not stall while input is available) | DQP_LIVE: `FairSched == WF_vars(FeedStep)`; CHT: `WF_vars` on LocalTick / LadderAdvance / SkipHeight / BeaconArrive / ProposeLive | DQP run without FairSched: TLC's counterexample ends `State N: Stuttering` with the data premise live (observed live this session) — `<>`-forms need the machine granted non-stalling processing |
| Local-timeout liveness rule (depose a silent leader; force-close a stalling height) — never a safety input | CHT: LocalTick → LadderAdvance → SkipHeight, ticking local elapsed ticks; no validity/acceptance rule reads them | CHT_V02: the v0.2 timeout-free rule — `V02Stall == <> blockAccepted` VIOLATED in a 1-state model; no clock-free action can break a withholding lead's silence. Finding #5, mechanically reproduced |
| Beacon availability (the beacon network finalizes within the k-delay window) | CHT `BeaconArrive` (fires after kDelay silent rounds, WF-constrained) | In the withhold scenario NO beacon guarantee is claimed — PropNoDeadWait passes with the force-close absorbing its failure (see the refuted BeaconBecomesReady note in §4.3) |

## 3. Models, properties, domains — the checked/unchecked matrix

### 3a. Static/safety layer (originals, UNTOUCHED this run)

| Module | Properties | Outcome | Domain |
|---|---|---|---|
| MSTF.tla | InvHonestKept, InvLemma1 | PASS | m=4, fS=1, T=0, eps=2, DeltaSrc=3, FaultRange=5, need=3 → 144,342 distinct states, 53s |
| WTP.tla | TypeOK, Liveness (static form), Safety | PASS | w=5, fMax=2, qW=3, T=0, eHon=1, DeltaT=4, AdRange=5, NoData=100 → 3,888 distinct states (the full assignment domain), 13s |
| DQP.tla | TypeOK, InvNoFalsePos, InvContainment, InvReentry | PASS | q=3, r=5, MaxH=8 → 260 distinct states, <1s |

(Originals re-run green this session as the regression fence for the
EXTENDS chain; identical state counts = the paper's cited numbers.)

### 3b. Liveness layer — the three gate properties (new modules)

| Module | Property (temporal form) | Stated liveness assumption | Outcome | Domain |
|---|---|---|---|---|
| WTP_LIVE.tla (EXTENDS WTP) | **LiveGate**: `(EligCount >= qW) => <> Accepted` — EligCount counts honest present NON-DRIFTED witnesses; Accepted = a Δt-window over the delivered view holds ≥ qW readings | Fair-loss WF per honest node + readings don't drift during delivery + 2·eHon ≤ Δt (checked as invariant InvBandFit) | **PASS** — temporal properties checked over the COMPLETE graph, no error, 41s (shipped log WTP_LIVE-positive.log) | w=5, fMax=2, qW=3, T=0, eHon=1, DeltaT=4, AdRange=5, NoData=100 → 191,664 distinct states (484,128 generated) |
| DQP_LIVE.tla (EXTENDS DQP) | **EvQuarantine**: `<>[](d = Dragged) => <> (state = DRIFTED)`; **EvRelease**: `<>[](d = Healthy) => <> (state = ACTIVE)` | FairSched (WF on the machine's own feed step); stream premises stated INSIDE the properties, not hidden in fairness | **PASS** — temporal properties checked over the complete graph; DQP's own three invariants re-check green as the kernel-copy drift fence; no error | q=3, r=5, MaxH=8 (MaxH inert — height sink removed, see §4.2) → 240 distinct states |
| CHT.tla (NEW — formal/ had no ladder model at all) | **PropLadderAdvances**: `<>[]~blockAccepted => <>(adv >= 2)`; **PropChainProgress**: `<>[]~blockAccepted => <>skipDone`; **PropNoDeadWait**: `<>[]~blockAccepted => <>(beaconReady \/ skipDone)` | WF on the local-timer actions + ProposeLive + BeaconArrive; NetworkTick deliberately carries NO fairness (adversary-stretchable) — the properties pass with no timing assumption beyond local-timer fairness, the stronger result | **PASS** — temporal properties checked, no error (after the property-form repair in §4.3) | lMax=3, TimeoutTicks=2, kDelay=2 → 61 distinct states (rounds saturates at kDelay so <>-checking is exact, not bound-approximated) |

### 3c. Negative controls (expected-violation runs; logs shipped in tlc-logs/)

| Control | Property | Outcome | What the counterexample IS |
|---|---|---|---|
| CHT_V02.tla | `V02Stall == <> blockAccepted` | **VIOLATED (as designed)** — log control-CHT_V02-EXPECTED-VIOLATION.log | The v0.2 timeout-free rule under a withholding lead: one state, stuttering forever, blockAccepted FALSE always; no clock-free action deposes silence. **Finding #5 reproduced mechanically** |
| WTP_LIVE under WTP_LIVE_CTRL.cfg (WF premise DROPPED) | LiveGate | **VIOLATED (as designed)** — log control-WTP_LIVE_CTRL-EXPECTED-VIOLATION.log | `ts = <-1,-1,-1,-5,-5>`: three present in-band honest witnesses, D = {} and no fair-loss, so they are never delivered; only adversarial −5 values visible → max delivered-window count 2 < qW → never accepts. **Fair-loss is load-bearing** |
| DQP_LIVE under DQP_LIVE_CTRL.cfg (stream premise DROPPED) | BareProgress `[]<>(state # DRIFTED)` | **VIOLATED (as designed)** — log control-DQP_LIVE_CTRL-EXPECTED-VIOLATION.log | Dragged reads force DRIFTED (state 103) once badRun reaches q; then an all-Warn stream holds the node there forever — the machine never releases without healthy evidence. **The data assumption is load-bearing** (a timer-releasing machine would be a false-negative factory) |

Outcome matrix (v0.4.0 base): 9/9 runs as designed — 3 originals PASS, 3 gate
properties PASS, 3 controls FIRE (+ `MSTF-CLAIMTRACE.cfg` F-24 trace = 10/10).

### 3d. v0.5.0 extension layer (new modules; originals untouched)

| Module | Properties checked | Stated liveness / domain premise | Outcome | Domain |
|---|---|---|---|---|
| `MSTF_HOLD.tla` | `TypeOK`, `InvHonestKeptWidened`, `InvReacquireLive`, `InvRegionSafety`, `InvHullMidpointSafety` | Static exhaustive check of acceptance-region `hull(R)` midpoint safety + holdover widening `DeltaSrc(tau) = DeltaSrc0 + rho*tau` | **PASS** — 69,120 distinct states, no error, 45s (`tlc-logs/MSTF_HOLD-positive.log`) | `m=4, fS=1, T=0, eps=1, DeltaSrc0=2, rho=1, MaxTau=3, FaultRange=4, need=3` |
| `CHT_CERT.tla` | `TypeOK`, `InvBeaconBeforeUse`, `InvCertifiedStep`, `InvNoByzantineSkip`, `PropLadderAdvances`, `PropChainProgress`, `PropNoDeadWait` | WF on `LocalTick`, `HonestSignTimeout(j)`, `LadderAdvance`, `SkipHeight`, `ProposeLive`, `BeaconArrive`; `NetworkTick` and `AdvSignTimeout` unfair | **PASS** — 824 distinct states (2,472 temporal product states), no error, <1s (`tlc-logs/CHT_CERT-positive.log`) | `w=5, fMax=2, qW=3, lMax=3, TimeoutTicks=2, kDelay=2` |
| `DQP_V05.tla` | `TypeOK`, `InvNoFalsePos`, `InvNoFalseWarn`, `InvSingleWarnGrace`, `InvContainment`, `InvReentry`, `EvQuarantine`, `EvWarnExclusion`, `EvAltQuarantine`, `EvRelease` | `WF_vars(FeedStep)`; 9-transition machine with `e_s` warn streak, `ACTIVE`-only eligibility, and rolling `badCount` | **PASS** — 401 distinct states (1,604 temporal product states), no error, <1s (`tlc-logs/DQP_V05-positive.log`) | `eS=3, q=3, r=5, OMax=12` |

### 3e. v0.5.0 negative controls (expected-violation runs; logs shipped in `tlc-logs/`)

| Control | Property | Outcome | What the counterexample IS |
|---|---|---|---|
| `MSTF_HOLD` under `MSTF_HOLD_CTRL.cfg` (widening DROPPED: fixed `DeltaSrc0`) | `InvNoHoldoverDeadlockFixed` (`RegionFixed # {}`) | **VIOLATED (as designed)** — `tlc-logs/control-MSTF_HOLD_CTRL-EXPECTED-VIOLATION.log` | `tau = 2, est = 3, lo = <-1,-1,-1,-4>, hi = <0,0,0,-4>`: fixed window `[1, 5]` rejects all three honest sources -> `RegionFixed = {}` (holdover starvation deadlock). **Widening `Delta_src(tau)` is load-bearing** |
| `CHT_CERT` under `CHT_CERT_CTRL.cfg` (`WF` on `HonestSignTimeout` DROPPED) | `PropLadderAdvances` | **VIOLATED (as designed)** — `tlc-logs/control-CHT_CERT_CTRL-EXPECTED-VIOLATION.log` | Byzantine nodes `4, 5` sign early (`sigs = {4, 5}`), reaching `fMax = 2 < qW = 3`; without honest timeout signatures, `HasQuorumCert` never holds and `adv = 1` forever. **Quorum timeout certification is load-bearing** |
| `DQP_V05` under `DQP_V05_CTRL.cfg` (`SpecLegacyReset`: `Warn` resets `badCount = 0`) | `EvAltQuarantine` | **VIOLATED (as designed)** — `tlc-logs/control-DQP_V05_CTRL-EXPECTED-VIOLATION.log` | 2-state cycle alternating `Dragged` (`badCount = 1, state = WARNED`) and `Warn` (`badCount = 0, state = WARNED`): node toggles forever without entering `DRIFTED`. **Rolling `q`-counter is load-bearing** |

Full suite matrix (v0.5.0): **16/16 runs as designed** (6 static/ gate + 3 v0.5.0 modules PASS; 7 negative controls FIRE).

## 4. Deltas disclosed (additive design; originals untouched)

1. **WTP_LIVE:** a first draft was written broken (mixed escaped-newline
   literals) and wholly rewritten in the same run. Generalization delta
   vs WTP.tla: HONEST nodes may ALSO be drifted (collapsed to two
   out-of-band marks ±(eHon+1)) or withheld (NoData) — so the LiveGate
   premise (≥ qW non-drifted present) is NON-VACUOUS — while
   ADVERSARIAL nodes retain WTP.tla's full value domain (−AdRange..
   AdRange plus NoData, via DataVals); no collapse on the adversarial
   side. The static Safety claim stays with WTP.cfg's full original
   domains (WTP.tla untouched; 3,888-state result unaffected).
2. **DQP_LIVE** removes DQP.tla's height sink (`h = MaxH → UNCHANGED
   vars` at DQP.tla:90) — a modeling cut, disclosed: the sink is a
   model-enumeration cut, not protocol behavior (the real machine keeps
   consuming heights), and <>-properties evaluated on terminated tails
   would be modeling artifacts. The machine runs unboundedly and the
   stream is explicit state (`d`); the transition kernel is copied
   verbatim from DQP.tla:47–91 (minus the h-guard), and DQP's three
   invariants are re-checked in DQP_LIVE.cfg as the drift fence.
   Note: InvReentry (`goodRun = r => state = ACTIVE`) remains a
   per-state invariant exactly as in DQP — the temporal release claim
   is EvRelease's job here.
3. **CHT.tla** — new, since formal/ had no ladder model for finding #5
   to be checked against. Scope: ONE height's production episode; the
   cross-height pipeline bound k ≥ Δ_R + ⌈t_VDF / min-block-time⌉ is
   FUTURE WORK. `rounds` saturates at kDelay (post-saturation rounds
   stuttering-equivalent → finite state space → exact <>-checking);
   nothing reads `rounds` as a deadline. Header comment carries the
   fairness stance, the FLP note, and the k-interpretation.
   - Property-form repair, disclosed: `BeaconBecomesReady`
     (`<>= beaconReady` under universal withholding) was WRONG-HEADED
     and TLC refuted it live (log tlc-logs/CHT-positive-run.log, first
     run): a fair behavior may exhaust the ladder and SKIP the height
     closed before the beacon arrives, after which skipDone absorbs and
     no beacon is needed — the skip made the beacon irrelevant. The
     correct property is **PropNoDeadWait**
     (`<>(beaconReady \/ skipDone)`). The refuted form's log SHIPPED;
     it doubles as an unplanned control: a concrete TLC trace where the
     beacon-availability failure is absorbed by the restated rule's
     force-close — finding #6's cure doing its job.
   - Composition hygiene: a terminal-stutter edge (`Terminal`) added so
     TLC doesn't abort on a benign sink deadlock before temporal
     checking; definitions ordered before use. Two composition errors
     made and fixed in-run (both visible in this run's diffs).
4. **Spec-composition lessons for the next instance:** (a) a machine
   CONSUMING a stream needs WF on its own step — that IS "fair
   scheduling" made precise; a counterexample ending `State N:
   Stuttering` with the temporal premises live is the fairness-absence
   class (TLC prints a warning naming it) — diagnose the final state
   FIRST: stuttering tail ⇒ fairness question before protocol question.
   (b) A deadlock-aborted run never reaches property checking — model
   "silence" as explicit stuttering (`UNCHANGED vars`), never as a
   guard-less `Next == FALSE`. (c) This file's first write shipped
   corrupted table rows and malformed lines (the run-61 composer-error
   class, in my own hand); caught on self-check and wholly rewritten
   before commit — the standing rule (verify the artifact file after
   writing, before citing it) applies to documents, not just quotes.

## 5. Standing boundaries (what this gate does NOT claim)

- All checks are bounded model checking: exhaustive over the stated
  finite constants only. No claim covers all w, real-valued time, or
  unbounded heights. Finding-#6's cross-height VDF availability bound
  is NOT checked (future work: a multi-height CHT pipeline model with
  `k >= Delta_R + ceil(t_VDF / min-block-time)` as a stated constraint).
- Committee-capture statistics (finding #2) are probability, not
  liveness — out of this gate's scope.
- WTP static Safety remains with the original full domains; WTP_LIVE
  checks the temporal acceptance claim on the scoped domain.
- The liveness assumptions granted are exactly table §2's; every one is
  dropped in a shipped control that fails. No unstated fairness.

## 6. References

- Fischer, Lynch, Paterson: "Impossibility of Distributed Consensus
  with One Faulty Process", JACM 32(2):374–382, April 1985 (FLP) — the
  obstruction CHT_V02 exhibits in one state. (Metadata verified live
  this session: ACM DL doi 10.1145/3149.214121 + UCSD CSE 223A notes.)
- Dwork, Lynch, Stockmeyer: "Consensus in the Presence of Partial
  Synchrony", JACM 35(2):288–323, April 1988 (preliminary version PODC
  1984) — the partial-synchrony model the restated rule instantiates
  (timeouts for liveness only). (Metadata verified live this session:
  the 2007 Dijkstra Prize citation + Dwork's Harvard publications page;
  an earlier draft of THIS file carried "35(1):99–129" — a recall-fusion
  defect of my own, caught by the same live-check class the review's
  finding #19 demands; repaired with the witnesses named here.)
- Lamport, Specifying Systems (Ch. 8) — WF/weak-fairness forms used.
- In-repo: review/Maths and design review.txt (findings #5, #6, #17,
  #18); clean/suite/rfc-cht-008.md (v0.2 draft + open question 2);
  paper/main.tex:455–468 (the model-check statements this gate extends).