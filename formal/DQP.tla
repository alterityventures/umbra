---- MODULE DQP ----
\* Model of RFC-DQP-007 v0.2.1 per-node state machine.
\* Abstract data stream per height: the node's witnessed drift is
\* Absent (partition/offline), Healthy (|d| <= DeltaW), Warn (band), or
\* Dragged (|d| > DeltaQ). Nondeterministic data; deterministic machine.
\* Checks:
\*   TypeOK         - state/counters well-formed
\*   InvNoFalsePos  - a node with NO dragged reading in its entire history
\*                    can never be quarantined (absence/warn never punish)
\*   InvContainment - q consecutive dragged readings force DRIFTED
\*   InvReentry     - r consecutive healthy readings after quarantine mean
\*                    the node is back ACTIVE (re-entry completes)
\* Note: spec §4 semantics - an OFFLINE node whose first delivered data is
\* dragged transitions to DRIFTED (it was offline AND dragged).

EXTENDS Integers, TLC

CONSTANTS q, r, MaxH

\* data values
Absent == 0
Healthy == 1
Warn == 2
Dragged == 3
DataVals == {Absent, Healthy, Warn, Dragged}

\* states
ACTIVE == 100
OFFLINE == 101
WARNED == 102
DRIFTED == 103
REENTRY == 104
States == {ACTIVE, OFFLINE, WARNED, DRIFTED, REENTRY}

OMax == 12    \* o_max: consecutive absent heights -> OFFLINE

VARIABLES state, h, missRun, badRun, goodRun, everBad
vars == <<state, h, missRun, badRun, goodRun, everBad>>

Init == /\ state = ACTIVE
        /\ h = 0
        /\ missRun = 0
        /\ badRun = 0
        /\ goodRun = 0
        /\ everBad = FALSE

Next ==
  \/ /\ h < MaxH
     /\ \E d \in DataVals :
        /\ h' = h + 1
       /\ IF d = Absent THEN
            /\ everBad' = everBad
            /\ missRun' = IF missRun < OMax THEN missRun + 1 ELSE missRun
            /\ badRun' = 0
            /\ goodRun' = 0
            /\ state' = IF state = ACTIVE /\ missRun' >= OMax
                        THEN OFFLINE
                        ELSE IF state = OFFLINE THEN OFFLINE
                        ELSE state
         ELSE IF d = Healthy THEN
            /\ everBad' = everBad
            /\ missRun' = 0
            /\ badRun' = 0
            /\ goodRun' = IF goodRun < r THEN goodRun + 1 ELSE goodRun
            /\ state' = IF state = ACTIVE \/ state = OFFLINE \/ state = WARNED
                        THEN ACTIVE
                        ELSE IF state = DRIFTED THEN REENTRY
                        ELSE IF goodRun' >= r THEN ACTIVE
                        ELSE REENTRY
         ELSE IF d = Warn THEN
            /\ everBad' = everBad
            /\ missRun' = 0
            /\ badRun' = 0
            /\ goodRun' = 0
            /\ state' = IF state = OFFLINE THEN OFFLINE
                        ELSE IF state = DRIFTED \/ state = REENTRY
                        THEN state     \* evidence band: no progress, no penalty
                        ELSE IF state = ACTIVE THEN WARNED
                        ELSE WARNED
         ELSE    \* d = Dragged
            /\ everBad' = TRUE
            /\ missRun' = 0
            /\ goodRun' = 0
            /\ badRun' = IF badRun < q THEN badRun + 1 ELSE badRun
            /\ state' = IF state = OFFLINE THEN DRIFTED
                        ELSE IF badRun' >= q THEN DRIFTED
                        ELSE IF state = REENTRY THEN DRIFTED   \* relapse
                        ELSE IF state = DRIFTED THEN DRIFTED
                        ELSE WARNED
  \/ /\ h = MaxH
     /\ UNCHANGED vars
Spec == Init /\ [][Next]_vars

TypeOK == /\ state \in States
          /\ h \in 0..MaxH
          /\ missRun \in 0..OMax
          /\ badRun \in 0..q
          /\ goodRun \in 0..r
          /\ everBad \in {TRUE, FALSE}

\* absence and warn bands never quarantine a clean node
InvNoFalsePos == ~everBad => (state # DRIFTED /\ state # REENTRY)

\* q consecutive dragged readings force quarantine
InvContainment == badRun = q => state = DRIFTED

\* re-entry completes after r consistent healthy readings
InvReentry == goodRun = r => state = ACTIVE

====