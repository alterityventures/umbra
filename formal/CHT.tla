---- MODULE CHT ----
\* Liveness-gate model of RFC-CHT-008 (v0.2 draft) leader selection.
\* Task: kanban t_a9296cd1 (carbon's exit-gate order #2).  This is a NEW
\* model: formal/ had no ladder model at all, so finding #5 of the maths
\* review ("the fallback-ladder design is impossible as written": a ladder
\* that advances only on accepted blocks cannot depose a crashed or
\* withholding lead; FLP -- no deterministic liveness without a timing
\* assumption -- barred by CHT normative invariant 2.1's "no rule reads a
\* local clock") had nothing to be checked against.
\*
\* Model scope (stated): ONE chain height's production episode.  The
\* ranked ladder is 1..lMax; 'adv' is the ladder index currently charged
\* with producing.  Per the review's RESTATED rule, local timeouts are
\* allowed FOR LIVENESS ONLY: they depose a silent leader and advance the
\* ladder, and ultimately close the height with an EMPTY block (skip);
\* they are never inputs to block validity -- acceptance requires a
\* FINALIZED beacon (selection reads E_(h-k); finding #6's "the beacon
\* output must be ready before it's used" is InvBeaconBeforeUse here).
\* The multi-height production pipeline (finding #6's
\* k >= Delta_R + ceil(t_VDF / min-block-time) bound as a cross-height
\* constraint) is FUTURE WORK -- recorded in LIVENESS-GATE.md.
\* Timing: 'tickT' counts LOCAL elapsed ticks on the charged producer's
\* timer (liveness only); 'rounds' counts silent network rounds -- an
\* adversary-stretchable quantity that NO guard may read as a deadline;
\* structurally, only BeaconArrive's readiness gate mentions it.
\* FINITENESS: rounds saturates at kDelay (post-saturation network rounds
\* are stuttering-equivalent), so the state space is finite and <>-style
\* liveness checking is exact, not approximated by bounds.
\*
\* Checked properties (each with its stated liveness assumption):
\*   PropLadderAdvances - under <>[]~blockAccepted (every ranked proposer
\*       withholds forever) the ladder still advances past the lead
\*       (<>(adv >= 2)).  Assumption: fair local scheduling --
\*       WF_vars(LocalTick) etc.  THE PROPERTY THE v0.2 TIMEOUT-FREE RULE
\*       CANNOT SATISFY: see CHT_V02.tla, where the same premise refutes
\*       <>blockAccepted outright (finding #5 mechanically reproduced).
\*   PropChainProgress  - under the same premise the height CLOSES
\*       (<>skipDone): chain progress at the pace of the slowest honest
\*       path, not of any adversary-stretchable timer.
\*   PropNoDeadWait  - under <>[]~blockAccepted (universal withholding)
\*       the episode TERMINATES either with the beacon ready or with a
\*       clean skip: <>(beaconReady \/ skipDone).  "Never stuck waiting
\*       for the beacon" -- finding #6's availability gap closed at this
\*       scope: either the beacon network finalizes in time (use it) or
\*       the local-timeout force-close ends the height (finding #6's fix
\*       bullet "force-closing the reveal window on a liveness timeout").
\*       Beacon-before-use stays as the invariant InvBeaconBeforeUse.
\*   (Former BeaconBecomesReady (<>= beaconReady under the premise) was
\*   WRONG-HEADED and TLC refuted it live: a fair behavior may exhaust
\*   the ladder and skip the height BEFORE the beacon arrives, after
\*   which skipDone absorbs and no beacon is needed -- the skip made the
\*   beacon irrelevant.  Log: tlc-logs/CHT-positive-run.log.)
\* Fairness stance (load-bearing): ProposeLive, LocalTick, LadderAdvance,
\*   SkipHeight, BeaconArrive carry WF; NetworkTick deliberately does
\*   NOT -- it is adversary-stretchable, and the three properties above
\*   PASS WITHOUT ANY fairness on it (no timing assumption at all beyond
\*   local-timer fairness; granting none is the stronger result).  FLP
\*   note (review #5's reason, for the record): total abolition of every
\*   timing assumption kills liveness -- here the irreducible timing
\*   assumptions are exactly the WF set: local timers fire (fair
\*   scheduling of the node's own processing) and the beacon network
\*   finalizes if and when it is going to (no guarantee is claimed for
\*   it in the withhold scenario -- the skip absorbs its failure).
\* k-interpretation (stated): mid-episode BeaconArrive models the
\*   finding-#6 availability window (selection reads E_(h-k) with k too
\*   small for the output to exist yet).  With the restated bound
\*   k >= Delta_R + ceil(t_VDF / min-block-time), the beacon would be
\*   ready at Init (beaconReady = TRUE), and every property here holds a
\*   fortiori; the cross-height pipeline check is future work.
EXTENDS Integers, TLC

CONSTANTS lMax, TimeoutTicks, kDelay

VARIABLES adv, tickT, rounds, blockAccepted, beaconReady, skipDone
vars == <<adv, tickT, rounds, blockAccepted, beaconReady, skipDone>>

NoRanked == adv = lMax + 1

Init ==
  /\ adv = 1
  /\ tickT = 0
  /\ rounds = 0
  /\ blockAccepted = FALSE
  /\ beaconReady = FALSE
  /\ skipDone = FALSE

\* a silent network round passes (adversary-stretchable; saturates)
NetworkTick ==
  /\ ~blockAccepted /\ ~skipDone
  /\ rounds' = IF rounds < kDelay THEN rounds + 1 ELSE rounds
  /\ UNCHANGED <<adv, tickT, blockAccepted, beaconReady, skipDone>>

\* the beacon output for this height finalizes after kDelay silent
\* rounds (the k-availability delay of finding #6)
BeaconArrive ==
  /\ ~blockAccepted /\ ~skipDone
  /\ ~beaconReady
  /\ rounds >= kDelay
  /\ rounds' = rounds
  /\ beaconReady' = TRUE
  /\ UNCHANGED <<adv, tickT, blockAccepted, skipDone>>

\* a local liveness tick on the charged producer's timer
LocalTick ==
  /\ ~blockAccepted /\ ~skipDone
  /\ tickT < TimeoutTicks
  /\ tickT' = tickT + 1
  /\ UNCHANGED <<adv, rounds, blockAccepted, beaconReady, skipDone>>

\* the LIVE case: the charged ranked producer has the finalized beacon
\* and produces -- the block is accepted.  Validity = (charged rank,
\* finalized beacon); no clock input: the restated "no safety decision
\* reads a clock".
ProposeLive ==
  /\ ~blockAccepted /\ ~skipDone
  /\ beaconReady
  /\ adv <= lMax
  /\ blockAccepted' = TRUE
  /\ UNCHANGED <<adv, tickT, rounds, beaconReady, skipDone>>

\* the liveness case finding #5 demanded: a silent lead is DEPOSED on its
\* local timeout and the ladder advances to the next rank
LadderAdvance ==
  /\ ~blockAccepted /\ ~skipDone
  /\ adv < lMax + 1
  /\ tickT >= TimeoutTicks
  /\ adv' = adv + 1
  /\ tickT' = 0
  /\ UNCHANGED <<rounds, blockAccepted, beaconReady, skipDone>>

\* ladder exhausted and still no block: the height closes EMPTY (skip)
\* on a local liveness timeout -- the chain progresses without a block
SkipHeight ==
  /\ ~blockAccepted /\ ~skipDone
  /\ NoRanked
  /\ tickT >= TimeoutTicks
  /\ skipDone' = TRUE
  /\ UNCHANGED <<adv, tickT, rounds, blockAccepted, beaconReady>>

\* terminal states stutter explicitly (blockAccepted / skipDone are
\* absorbing): without this edge TLC reports a benign sink deadlock and
\* aborts BEFORE temporal-property checking.  This is composition
\* hygiene, not protocol behavior.
Terminal ==
  /\ blockAccepted \/ skipDone
  /\ UNCHANGED vars

Next ==
  \/ NetworkTick
  \/ BeaconArrive
  \/ LocalTick
  \/ ProposeLive
  \/ LadderAdvance
  \/ SkipHeight
  \/ Terminal

\* fair local scheduling + beacon-network finality: the stated liveness
\* assumptions (review #5's "standard partial-synchrony approach").
\* NetworkTick carries NO fairness: it is adversary-stretchable by
\* design; nothing may depend on it firing.
Spec ==
  Init /\ [][Next]_vars
  /\ WF_vars(LocalTick)
  /\ WF_vars(LadderAdvance)
  /\ WF_vars(SkipHeight)
  /\ WF_vars(BeaconArrive)
  /\ WF_vars(ProposeLive)

TypeOK ==
  /\ adv \in 1..(lMax + 1)
  /\ tickT \in 0..TimeoutTicks
  /\ rounds \in 0..kDelay
  /\ blockAccepted \in BOOLEAN
  /\ beaconReady \in BOOLEAN
  /\ skipDone \in BOOLEAN

\* finding #6's "the beacon output must be ready before it's used"
InvBeaconBeforeUse == blockAccepted => beaconReady

PropLadderAdvances == <>[]~blockAccepted => <>(adv >= 2)

PropChainProgress == <>[]~blockAccepted => <>skipDone

PropNoDeadWait == <>[]~blockAccepted => <>(beaconReady \/ skipDone)

====