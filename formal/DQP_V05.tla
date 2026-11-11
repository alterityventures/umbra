---- MODULE DQP_V05 ----
\* v0.5.0 companion to DQP.tla and DQP_LIVE.tla (originals UNTOUCHED).
\* Models the complete 9-transition DQP machine of Section DQP (v0.5.0):
\*   - Sortition eligibility is strictly ACTIVE-only: Eligible == (state = ACTIVE).
\*   - WARNED requires a streak of eS consecutive warn-band readings from ACTIVE
\*     (single noisy warn reading does not flip eligibility), OR 1 reading > Dq
\*     (WARNED-urgent: warnStreak = eS, badCount = 1).
\*   - WARNED -> ACTIVE on 1 consistent in-band (Healthy) reading.
\*   - WARNED -> OFFLINE on OMax consecutive absent heights (same as ACTIVE).
\*   - Alternating-node resolution: badCount increments on every Dragged (> Dq)
\*     reading and resets ONLY when entering ACTIVE (via Healthy); toggling
\*     between Warn and Dragged never resets badCount, so q over-Dq heights
\*     force DRIFTED regardless of intervening Warn/Absent reads.
\*
\* Checked safety invariants (DQP_V05.cfg):
\*   TypeOK             - well-formed state and counters
\*   InvNoFalsePos      - no Dragged reading => never DRIFTED or REENTRY
\*   InvNoFalseWarn     - no Warn or Dragged reading => always ACTIVE or OFFLINE
\*   InvSingleWarnGrace - reaching WARNED without a Dragged read requires warnStreak = eS
\*   InvContainment     - badCount = q forces quarantine (DRIFTED, or REENTRY
\*                        while serving the r-height probation; never ACTIVE/WARNED)
\*   InvReentry         - goodRun = r => (state = ACTIVE /\ Eligible)
\*
\* Checked temporal liveness properties (DQP_V05.cfg, under FairSched):
\*   EvQuarantine       - <>[](d = Dragged) => <>(state = DRIFTED)
\*   EvWarnExclusion    - <>[](d = Warn) => <>~Eligible
\*   EvAltQuarantine    - (<>[](d \in {Warn, Dragged}) /\ []<>(d = Dragged))
\*                          => <>(state = DRIFTED)
\*   EvRelease          - <>[](d = Healthy) => <>(state = ACTIVE /\ Eligible)
\*
\* Negative control (DQP_V05_CTRL.cfg, EXPECTED TLC VIOLATION):
\*   SpecLegacyReset resets badCount to 0 on Warn (the v0.2.1 DQP.tla rule) --
\*   TLC violates EvAltQuarantine via an alternating Dragged/Warn cycle that
\*   evades DRIFTED forever, proving the rolling badCount rule is load-bearing.

EXTENDS Integers, TLC

CONSTANTS eS, q, r, OMax

Absent == 0
Healthy == 1
Warn == 2
Dragged == 3
DataVals == {Absent, Healthy, Warn, Dragged}

ACTIVE == 100
OFFLINE == 101
WARNED == 102
DRIFTED == 103
REENTRY == 104
States == {ACTIVE, OFFLINE, WARNED, DRIFTED, REENTRY}

VARIABLES state, missRun, warnStreak, badCount, goodRun, everBad, everWarnOrBad, d
vars == <<state, missRun, warnStreak, badCount, goodRun, everBad, everWarnOrBad, d>>

Eligible == state = ACTIVE

Init ==
  /\ state = ACTIVE
  /\ missRun = 0
  /\ warnStreak = 0
  /\ badCount = 0
  /\ goodRun = 0
  /\ everBad = FALSE
  /\ everWarnOrBad = FALSE
  /\ d = Healthy

\* v0.5.0 deterministic transition kernel (rolling badCount resets only on ACTIVE)
Feed(d0) ==
  /\ d' = d0
  /\ IF d0 = Absent THEN
       /\ everBad' = everBad
       /\ everWarnOrBad' = everWarnOrBad
       /\ missRun' = IF missRun < OMax THEN missRun + 1 ELSE missRun
       /\ warnStreak' = warnStreak
       /\ badCount' = badCount
       /\ goodRun' = 0
       /\ state' = IF (state = ACTIVE \/ state = WARNED) /\ missRun' >= OMax
                   THEN OFFLINE
                   ELSE state
     ELSE IF d0 = Healthy THEN
       /\ everBad' = everBad
       /\ everWarnOrBad' = everWarnOrBad
       /\ missRun' = 0
       /\ warnStreak' = 0
       /\ IF state \in {ACTIVE, OFFLINE, WARNED} THEN
            /\ state' = ACTIVE
            /\ badCount' = 0
            /\ goodRun' = 0
          ELSE IF state = DRIFTED THEN
            /\ goodRun' = 1
            /\ state' = IF 1 >= r THEN ACTIVE ELSE REENTRY
            /\ badCount' = IF 1 >= r THEN 0 ELSE badCount
          ELSE \* state = REENTRY
            /\ goodRun' = IF goodRun < r THEN goodRun + 1 ELSE goodRun
            /\ state' = IF goodRun' >= r THEN ACTIVE ELSE REENTRY
            /\ badCount' = IF goodRun' >= r THEN 0 ELSE badCount
     ELSE IF d0 = Warn THEN
       /\ everBad' = everBad
       /\ everWarnOrBad' = TRUE
       /\ missRun' = 0
       /\ goodRun' = 0
       /\ badCount' = badCount
       /\ warnStreak' = IF warnStreak < eS THEN warnStreak + 1 ELSE warnStreak
       /\ state' = IF state = ACTIVE THEN
                     (IF warnStreak' >= eS THEN WARNED ELSE ACTIVE)
                   ELSE IF state = OFFLINE THEN
                     (IF warnStreak' >= eS THEN WARNED ELSE OFFLINE)
                   ELSE state
     ELSE \* d0 = Dragged
       /\ everBad' = TRUE
       /\ everWarnOrBad' = TRUE
       /\ missRun' = 0
       /\ goodRun' = 0
       /\ warnStreak' = eS
       /\ badCount' = IF badCount < q THEN badCount + 1 ELSE badCount
       /\ state' = IF state = OFFLINE THEN DRIFTED
                   ELSE IF state = REENTRY THEN DRIFTED
                   ELSE IF state = DRIFTED THEN DRIFTED
                   ELSE IF badCount' >= q THEN DRIFTED
                   ELSE WARNED

\* Legacy control arm: identical except Warn resets badCount' = 0 (v0.2.1 bug)
FeedLegacy(d0) ==
  IF d0 = Warn THEN
    /\ d' = d0
    /\ everBad' = everBad
    /\ everWarnOrBad' = TRUE
    /\ missRun' = 0
    /\ goodRun' = 0
    /\ badCount' = 0
    /\ warnStreak' = IF warnStreak < eS THEN warnStreak + 1 ELSE warnStreak
    /\ state' = IF state = ACTIVE THEN
                  (IF warnStreak' >= eS THEN WARNED ELSE ACTIVE)
                ELSE IF state = OFFLINE THEN
                  (IF warnStreak' >= eS THEN WARNED ELSE OFFLINE)
                ELSE state
  ELSE Feed(d0)

FeedStep == \E d0 \in DataVals : Feed(d0)
FeedLegacyStep == \E d0 \in DataVals : FeedLegacy(d0)

Spec == Init /\ [][FeedStep]_vars /\ WF_vars(FeedStep)
SpecLegacyReset == Init /\ [][FeedLegacyStep]_vars /\ WF_vars(FeedLegacyStep)

TypeOK ==
  /\ state \in States
  /\ missRun \in 0..OMax
  /\ warnStreak \in 0..eS
  /\ badCount \in 0..q
  /\ goodRun \in 0..r
  /\ everBad \in BOOLEAN
  /\ everWarnOrBad \in BOOLEAN
  /\ d \in DataVals

InvNoFalsePos == ~everBad => (state # DRIFTED /\ state # REENTRY)
InvNoFalseWarn == ~everWarnOrBad => (state \in {ACTIVE, OFFLINE})
InvSingleWarnGrace == (state = WARNED /\ ~everBad) => warnStreak = eS
InvContainment ==
  /\ badCount = q => state \in {DRIFTED, REENTRY}
  /\ (badCount = q /\ d = Dragged) => state = DRIFTED
InvReentry == goodRun = r => (state = ACTIVE /\ Eligible)

EvQuarantine == <>[](d = Dragged) => <>(state = DRIFTED)
EvWarnExclusion == <>[](d = Warn) => <>~Eligible
EvAltQuarantine ==
  (<>[](d \in {Warn, Dragged}) /\ []<>(d = Dragged)) => <>(state = DRIFTED)
EvRelease == <>[](d = Healthy) => <>(state = ACTIVE /\ Eligible)

====
