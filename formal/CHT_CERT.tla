---- MODULE CHT_CERT ----
\* v0.5.0 certified-ladder extension of CHT.tla (CHT.tla UNTOUCHED).
\* Models the timeout-certificate discipline of Section CHT (v0.5.0):
\*   Every rung advancement (and the terminal empty-block force-close) is a
\*   consensus artifact requiring >= qW = w - fMax height-and-rung-scoped
\*   timeout signatures from the witness/validator committee of size w.
\*
\* Fault model:
\*   - HonestNodes = 1..(w - fMax): sign a timeout claim ONLY after their
\*     local elapsed timer reaches TimeoutTicks (liveness-only local clock;
\*     never read by block validity).
\*   - AdvNodes = (w - fMax + 1)..w (size fMax < qW): may sign premature or
\*     spurious timeout claims at ANY state (including tickT = 0), or withhold.
\*
\* Checked safety invariants:
\*   TypeOK             - well-formed state variables
\*   InvBeaconBeforeUse - block acceptance still requires a finalized beacon
\*   InvCertifiedStep   - every completed rung transition (and skipDone)
\*                        carried a quorum timeout certificate in certRungs
\*   InvNoByzantineSkip - while honest timers have not expired (tickT < TimeoutTicks),
\*                        colluding Byzantine nodes alone reach at most
\*                        fMax < qW signatures and CANNOT advance or skip
\*
\* Checked temporal liveness properties (CHT_CERT.cfg):
\*   PropLadderAdvances - <>[]~blockAccepted => <>(adv >= 2)
\*   PropChainProgress  - <>[]~blockAccepted => <>skipDone
\*   PropNoDeadWait     - <>[]~blockAccepted => <>(beaconReady \/ skipDone)
\*   Liveness assumptions granted: WF on LocalTick, HonestSignTimeout(j),
\*   LadderAdvance, SkipHeight, ProposeLive, BeaconArrive.  NetworkTick and
\*   AdvSignTimeout carry NO fairness.
\*
\* Negative control (CHT_CERT_CTRL.cfg, EXPECTED TLC VIOLATION):
\*   SpecNoHonestCert drops WF on HonestSignTimeout(j) -- with only Byzantine
\*   timeout signatures (at most fMax < qW), no quorum certificate can form
\*   and PropLadderAdvances fails, proving quorum certification is load-bearing.

EXTENDS Integers, FiniteSets, TLC

CONSTANTS w, fMax, qW, lMax, TimeoutTicks, kDelay

Nodes == 1..w
HonestNodes == 1..(w - fMax)
AdvNodes == (w - fMax + 1)..w
Rungs == 1..(lMax + 1)

VARIABLES adv, tickT, rounds, blockAccepted, beaconReady, skipDone, sigs, certRungs
vars == <<adv, tickT, rounds, blockAccepted, beaconReady, skipDone, sigs, certRungs>>

NoRanked == adv = lMax + 1
HasQuorumCert == Cardinality(sigs) >= qW

Init ==
  /\ adv = 1
  /\ tickT = 0
  /\ rounds = 0
  /\ blockAccepted = FALSE
  /\ beaconReady = FALSE
  /\ skipDone = FALSE
  /\ sigs = {}
  /\ certRungs = {}

\* Adversary-stretchable silent network round (saturates at kDelay; unfair)
NetworkTick ==
  /\ ~blockAccepted /\ ~skipDone
  /\ rounds' = IF rounds < kDelay THEN rounds + 1 ELSE rounds
  /\ UNCHANGED <<adv, tickT, blockAccepted, beaconReady, skipDone, sigs, certRungs>>

\* Beacon finalizes after kDelay rounds
BeaconArrive ==
  /\ ~blockAccepted /\ ~skipDone
  /\ ~beaconReady
  /\ rounds >= kDelay
  /\ beaconReady' = TRUE
  /\ UNCHANGED <<adv, tickT, rounds, blockAccepted, skipDone, sigs, certRungs>>

\* Honest local elapsed timer tick (liveness only)
LocalTick ==
  /\ ~blockAccepted /\ ~skipDone
  /\ tickT < TimeoutTicks
  /\ tickT' = tickT + 1
  /\ UNCHANGED <<adv, rounds, blockAccepted, beaconReady, skipDone, sigs, certRungs>>

\* Byzantine committee members may sign a false timeout claim at ANY time
AdvSignTimeout(j) ==
  /\ ~blockAccepted /\ ~skipDone
  /\ j \in AdvNodes \ sigs
  /\ sigs' = sigs \cup {j}
  /\ UNCHANGED <<adv, tickT, rounds, blockAccepted, beaconReady, skipDone, certRungs>>

\* Honest committee members sign a rung-scoped timeout claim ONLY after TimeoutTicks
HonestSignTimeout(j) ==
  /\ ~blockAccepted /\ ~skipDone
  /\ tickT >= TimeoutTicks
  /\ j \in HonestNodes \ sigs
  /\ sigs' = sigs \cup {j}
  /\ UNCHANGED <<adv, tickT, rounds, blockAccepted, beaconReady, skipDone, certRungs>>

\* Live block proposal by the charged ranked leader (clock-free validity)
ProposeLive ==
  /\ ~blockAccepted /\ ~skipDone
  /\ beaconReady
  /\ adv <= lMax
  /\ blockAccepted' = TRUE
  /\ UNCHANGED <<adv, tickT, rounds, beaconReady, skipDone, sigs, certRungs>>

\* Certified ladder advancement: requires >= qW signatures on the current rung;
\* resets sigs because timeout claims are height-and-rung-scoped.
LadderAdvance ==
  /\ ~blockAccepted /\ ~skipDone
  /\ adv < lMax + 1
  /\ HasQuorumCert
  /\ certRungs' = certRungs \cup {adv}
  /\ adv' = adv + 1
  /\ tickT' = 0
  /\ sigs' = {}
  /\ UNCHANGED <<rounds, blockAccepted, beaconReady, skipDone>>

\* Certified height force-close (empty block) once all ranked rungs exhausted
SkipHeight ==
  /\ ~blockAccepted /\ ~skipDone
  /\ NoRanked
  /\ HasQuorumCert
  /\ certRungs' = certRungs \cup {adv}
  /\ skipDone' = TRUE
  /\ UNCHANGED <<adv, tickT, rounds, blockAccepted, beaconReady, sigs>>

Terminal ==
  /\ blockAccepted \/ skipDone
  /\ UNCHANGED vars

Next ==
  \/ NetworkTick
  \/ BeaconArrive
  \/ LocalTick
  \/ \E j \in AdvNodes : AdvSignTimeout(j)
  \/ \E j \in HonestNodes : HonestSignTimeout(j)
  \/ ProposeLive
  \/ LadderAdvance
  \/ SkipHeight
  \/ Terminal

Spec ==
  Init /\ [][Next]_vars
  /\ WF_vars(LocalTick)
  /\ \A j \in HonestNodes : WF_vars(HonestSignTimeout(j))
  /\ WF_vars(LadderAdvance)
  /\ WF_vars(SkipHeight)
  /\ WF_vars(BeaconArrive)
  /\ WF_vars(ProposeLive)

\* Negative control spec: drops honest timeout-signature delivery fairness
SpecNoHonestCert ==
  Init /\ [][Next]_vars
  /\ WF_vars(LocalTick)
  /\ WF_vars(LadderAdvance)
  /\ WF_vars(SkipHeight)
  /\ WF_vars(BeaconArrive)
  /\ WF_vars(ProposeLive)

TypeOK ==
  /\ adv \in Rungs
  /\ tickT \in 0..TimeoutTicks
  /\ rounds \in 0..kDelay
  /\ blockAccepted \in BOOLEAN
  /\ beaconReady \in BOOLEAN
  /\ skipDone \in BOOLEAN
  /\ sigs \subseteq Nodes
  /\ certRungs \subseteq Rungs

InvBeaconBeforeUse == blockAccepted => beaconReady

\* Every prior rung step and any skip carried a quorum certificate
InvCertifiedStep ==
  /\ \A r \in 1..(adv - 1) : r \in certRungs
  /\ (skipDone => (lMax + 1) \in certRungs)

\* Colluding Byzantine nodes (<= fMax < qW) cannot assemble a timeout
\* certificate before honest local timers expire
InvNoByzantineSkip ==
  (tickT < TimeoutTicks) => ~HasQuorumCert

PropLadderAdvances == <>[]~blockAccepted => <>(adv >= 2)
PropChainProgress == <>[]~blockAccepted => <>skipDone
PropNoDeadWait == <>[]~blockAccepted => <>(beaconReady \/ skipDone)

====
