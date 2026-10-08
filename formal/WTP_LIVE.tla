---- MODULE WTP_LIVE ----
\* Liveness-gate companion to WTP.tla (RFC-WTP-005 v0.2.1 cluster rule).
\* Task: kanban t_a9296cd1 (carbon's exit-gate order #2) -- add liveness
\* property checks to the owned Umbra TLA+ models.  WTP.tla is a one-shot
\* assignment model (Next stutters); its liveness invariant is checked per
\* assignment.  THIS module adds the DYNAMIC layer the gate asks for:
\* eventual cluster-acceptance under fair-loss delivery of non-drifted
\* honest witnesses, checked as a temporal property (<> form) under
\* stuttering equivalence.
\*
\* Liveness assumptions (stated, per the gate):
\*   A1 fair-loss / fair scheduling: every PRESENT honest witness is
\*      eventually delivered -- encoded as WF_vars2(DeliverStep(j)) per
\*      honest node j (if continuously enabled, eventually taken).
\*   A2 non-drifted witnesses: honest readings in the honest band are
\*      non-drifted and stay so (ts is constant -- readings do not drift
\*      during delivery).  Out-of-band honest values (drifted) and
\*      withheld readings (NoData) are in the domain but never count as
\*      eligible.
\*   A3 band fits one window: 2*eHon <= DeltaT, so the honest band is a
\*      valid Delta_t-bounded cluster window (checked: InvBandFit).
\* Property: LiveGate -- when >= qW honest witnesses are non-drifted and
\*   present (EligCount >= qW), the cluster ACCEPTS at some height
\*   (MaxVisibleCl >= qW eventually).
\* Domain (stated): HONEST nodes range over HonestDomain = band ∪
\*   {±(eHon+1)} ∪ {NoData} -- generalized vs WTP.tla (where honest = in
\*   band) so the gate premise ">= qW non-drifted present" is NON-VACUOUS
\*   (drifted/withheld honest states exist in the domain).  ADVERSARIAL
\*   nodes retain WTP.tla's full value domain DataVals (-AdRange..AdRange
\*   plus NoData) -- no collapse on the adversarial side.  The static
\*   Safety claim stays with WTP.cfg's full original domains --
\*   WTP.tla/WTP.cfg are UNTOUCHED.
\* Control run (expected TLC violation, separate cfg): SpecLiveNoFair
\*   drops A1 -- witnesses that fair-loss is load-bearing (undelivered
\*   honest readings can hold acceptance off forever).
EXTENDS WTP

\* generalized domain: honest nodes may also be drifted or withheld
DriftedVals == {T - eHon - 1, T + eHon + 1}
HonestDomain == (T - eHon)..(T + eHon) \cup DriftedVals \cup {NoData}

VARIABLE D
vars2 == <<ts, D>>

InitGen ==
  /\ ts \in {f \in [Nodes -> DataVals] :
               \A j \in HonestNodes : f[j] \in HonestDomain}

InitLive == InitGen /\ D = {}

\* delivery of one honest witness's reading into the cluster view
DeliverStep(j) ==
  /\ j \in HonestNodes \ D
  /\ Present(j)
  /\ D' = D \cup {j}
  /\ UNCHANGED ts

NextLive ==
  \/ \E j \in HonestNodes : DeliverStep(j)
  \/ UNCHANGED vars2   \* stuttering tail (termination is not modeled)

SpecLive == InitLive /\ [][NextLive]_vars2
            /\ \A j \in HonestNodes : WF_vars2(DeliverStep(j))
SpecLiveNoFair == InitLive /\ [][NextLive]_vars2

\* cluster view: adversarial readings are visible from the start (their
\* content is in ts -- the delivery model only schedules honest readings);
\* honest readings are visible once delivered.
Visible(j) == \/ ~j \in HonestNodes
              \/ j \in D

VisibleClusterSize(lo, hi) ==
  Cardinality({j \in Nodes :
                 Visible(j) /\ Present(j) /\ lo <= ts[j] /\ ts[j] <= hi})

MaxVisibleCl == MaxSet({VisibleClusterSize(p[1], p[2]) : p \in Intervals})

Accepted == MaxVisibleCl >= qW

\* eligible = honest, present, non-drifted (reading inside the honest band)
EligCount == Cardinality({j \in HonestNodes : ts[j] \in (T - eHon)..(T + eHon)})

LiveGate == (EligCount >= qW) => <> Accepted

\* companion assumptions as checkable invariants
InvBandFit == 2 * eHon <= DeltaT
TypeOKLive == D \subseteq HonestNodes

====