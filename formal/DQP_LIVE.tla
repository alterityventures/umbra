---- MODULE DQP_LIVE ----
\* Liveness-gate companion to DQP.tla (RFC-DQP-007 v0.2.1 per-node machine).
\* EXTENDS DQP: state constants, counters, OMax, and the three invariants
\* are single-sourced from DQP.tla.  Deltas (documented honestly):
\*   - the height sink (h = MaxH -> stutter) is REMOVED: the machine runs
\*     unboundedly.  h is kept as an inert variable (Init/TypeOK reused
\*     untouched) -- the sink is a model-enumeration cut, and evaluating
\*     <>-properties on terminated tails would be a modeling artifact,
\*     not a protocol fact.
\*   - a variable d (the reading consumed at the current step) makes the
\*     DATA STREAM explicit state, so the liveness ASSUMPTIONS can be
\*     stated as property premises instead of hidden fairness.
\*   - the transition kernel is copied from DQP.tla:47-91 arms verbatim
\*     (minus the h-guard/h-update); DQP's InvNoFalsePos / InvContainment
\*     / InvReentry are re-checked here by TLC as a regression fence
\*     against kernel-copy drift.
\*
\* Properties (each with its stated liveness assumption, per the gate):
\*   EvQuarantine - <>[] (d = Dragged) => <> (state = DRIFTED)
\*       assumption: the node's witnessed stream eventually becomes
\*       persistently quarantine-worthy (persistent drift is detected).
\*   EvRelease    - <>[] (d = Healthy) => <> (state = ACTIVE)
\*       assumption: the drift event is transient -- the stream
\*       eventually becomes persistently healthy; release completes
\*       within r healthy readings.
\*   "No node stuck DRIFTED forever" is exactly what these two give on a
\*   settling stream: stuck-DRIFTED is correct protocol behavior iff the
\*   drags persist -- the machine answers evidence, it never times out.
\* Control run (expected TLC violation, separate cfg): BareProgress
\*   = <> (state # DRIFTED) with NO stream assumption -- witnesses that
\*   the data assumption is load-bearing (an all-Warn stream holds
\*   DRIFTED forever; the machine never releases on its own).

EXTENDS DQP

VARIABLE d
dvar == <<state, h, missRun, badRun, goodRun, everBad, d>>

InitLive == Init /\ d = Healthy

\* one height's reading d0 is consumed by the machine (kernel copied
\* verbatim from DQP.tla; h inert)
Feed(d0) ==
  /\ h' = h
  /\ d' = d0
  /\ IF d0 = Absent THEN
       /\ everBad' = everBad
       /\ missRun' = IF missRun < OMax THEN missRun + 1 ELSE missRun
       /\ badRun' = 0
       /\ goodRun' = 0
       /\ state' = IF state = ACTIVE /\ missRun' >= OMax
                   THEN OFFLINE
                   ELSE IF state = OFFLINE THEN OFFLINE
                   ELSE state
     ELSE IF d0 = Healthy THEN
       /\ everBad' = everBad
       /\ missRun' = 0
       /\ badRun' = 0
       /\ goodRun' = IF goodRun < r THEN goodRun + 1 ELSE goodRun
       /\ state' = IF state = ACTIVE \/ state = OFFLINE \/ state = WARNED
                   THEN ACTIVE
                   ELSE IF state = DRIFTED THEN REENTRY
                   ELSE IF goodRun' >= r THEN ACTIVE
                   ELSE REENTRY
     ELSE IF d0 = Warn THEN
       /\ everBad' = everBad
       /\ missRun' = 0
       /\ badRun' = 0
       /\ goodRun' = 0
       /\ state' = IF state = OFFLINE THEN OFFLINE
                   ELSE IF state = DRIFTED \/ state = REENTRY
                        THEN state
                   ELSE WARNED
     ELSE    \* d0 = Dragged
       /\ everBad' = TRUE
       /\ missRun' = 0
       /\ goodRun' = 0
       /\ badRun' = IF badRun < q THEN badRun + 1 ELSE badRun
       /\ state' = IF state = OFFLINE THEN DRIFTED
                   ELSE IF badRun' >= q THEN DRIFTED
                   ELSE IF state = REENTRY THEN DRIFTED
                   ELSE IF state = DRIFTED THEN DRIFTED
                   ELSE WARNED

NextLive == \E d0 \in DataVals : Feed(d0)

\* fair scheduling of the node's own processing (the gate's stated
\* "fair scheduling" assumption): the machine does not stall forever
\* while a reading is available.  Without WF, stuttering-forever breaks
\* EvQuarantine/EvRelease while the data premise holds -- TLC flags
\* exactly that as a fairness-absence counterexample (observed live
\* this session, trace class "State N: Stuttering").
FeedStep == \E d0 \in DataVals : Feed(d0)
FairSched == WF_vars(FeedStep)

SpecLive == InitLive /\ [][NextLive]_dvar /\ FairSched

TypeOKLive == d \in DataVals

EvQuarantine == <>[] (d = Dragged) => <> (state = DRIFTED)

EvRelease == <>[] (d = Healthy) => <> (state = ACTIVE)

\* control: no node stuck DRIFTED forever, with NO stream assumption
\* (expected violation: an all-Warn stream after a drag holds DRIFTED
\* forever; the machine never releases on its own)
BareProgress == []<> (state # DRIFTED)

====