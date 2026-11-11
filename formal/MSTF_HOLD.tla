---- MODULE MSTF_HOLD ----
\* v0.5.0 companion to MSTF.tla (MSTF.tla UNTOUCHED as regression baseline).
\* Checks the two v0.5.0 MSTF structural additions:
\*   (1) Acceptance-region rule:
\*         N(x) = |{j : Kept(j) /\ x \in I_j}|
\*         R    = {x \in Range : N(x) >= need}
\*       Publish iff R # {}; fused clock C_i = midpoint(hull(R))
\*       = (MinSet(R) + MaxSet(R)) / 2.  No tie-break, no sliver degeneracy.
\*   (2) Holdover-widening pre-filter window:
\*         DeltaSrcTau = DeltaSrc0 + rho * tau
\*       During holdover of duration tau \in 0..MaxTau, the local oscillator
\*       drifts up to rho * tau from its initial boot offset (<= DeltaSrc0 - eps).
\*       With widening, eps + |est - T| <= DeltaSrcTau holds at every tau, so
\*       honest intervals always survive filtering and re-acquisition succeeds.
\*
\* Positive checks (MSTF_HOLD.cfg):
\*   InvHonestKeptWidened  - widened pre-filter keeps every honest source at all tau
\*   InvReacquireLive      - R # {} whenever all (m - fS) honest sources are present
\*   InvRegionSafety       - every point x \in R satisfies |x - T| <= eps
\*   InvHullMidpointSafety - hull(R) midpoint C_i satisfies |C_i - T| <= eps
\*                           (checked integer-exact as |min(R) + max(R) - 2T| <= 2*eps)
\*
\* Negative control (MSTF_HOLD_CTRL.cfg, EXPECTED TLC VIOLATION):
\*   InvNoHoldoverDeadlockFixed - under a FIXED window DeltaSrc0 (no +rho*tau),
\*       once oscillator drift exceeds DeltaSrc0, all honest sources are
\*       rejected by the pre-filter and RegionFixed = {} (holdover deadlock).

EXTENDS Integers, FiniteSets, TLC

CONSTANTS m, fS, T, eps, DeltaSrc0, rho, MaxTau, FaultRange, need

Sources == 1..m
HonestSources == 1..(m - fS)
Range == (T - FaultRange)..(T + FaultRange)

VARIABLES tau, lo, hi, est
vars == <<tau, lo, hi, est>>

\* At holdover duration tau, live estimate drift is bounded by initial offset
\* (DeltaSrc0 - eps) plus oscillator holdover drift (rho * tau).
MaxEstOffset(t) == (DeltaSrc0 - eps) + rho * t

Init ==
  /\ tau \in 0..MaxTau
  /\ lo \in [Sources -> Range]
  /\ hi \in [Sources -> Range]
  /\ \A j \in Sources : lo[j] <= hi[j]
  \* honest sources: eps-boxes containing true time T
  /\ \A j \in HonestSources :
       /\ lo[j] >= T - eps /\ lo[j] <= T
       /\ hi[j] >= T /\ hi[j] <= T + eps
  /\ est \in (T - MaxEstOffset(tau))..(T + MaxEstOffset(tau))

Next == UNCHANGED vars
Spec == Init /\ [][Next]_vars

Abs(x) == IF x < 0 THEN -x ELSE x
MaxSet(S) == CHOOSE x \in S : \A y \in S : y <= x
MinSet(S) == CHOOSE x \in S : \A y \in S : y >= x

\* v0.5.0 widening plausibility window: Delta_src(tau) = Delta_src^(0) + rho * tau
DeltaSrcTau == DeltaSrc0 + rho * tau

KeptWidened(j) == /\ lo[j] <= est + DeltaSrcTau
                  /\ hi[j] >= est - DeltaSrcTau

CountWidened(x) ==
  Cardinality({j \in Sources : KeptWidened(j) /\ lo[j] <= x /\ x <= hi[j]})

\* Acceptance region R = {x : N(x) >= m - f_s}
Region == {x \in Range : CountWidened(x) >= need}

\* Fixed-window baseline (negative control: lacks +rho*tau widening)
KeptFixed(j) == /\ lo[j] <= est + DeltaSrc0
                /\ hi[j] >= est - DeltaSrc0

CountFixed(x) ==
  Cardinality({j \in Sources : KeptFixed(j) /\ lo[j] <= x /\ x <= hi[j]})

RegionFixed == {x \in Range : CountFixed(x) >= need}

\* --- Positive invariants ---
TypeOK ==
  /\ tau \in 0..MaxTau
  /\ lo \in [Sources -> Range]
  /\ hi \in [Sources -> Range]
  /\ est \in (T - MaxEstOffset(MaxTau))..(T + MaxEstOffset(MaxTau))

\* (1) Widened pre-filter never drops an honest source during holdover
InvHonestKeptWidened == \A j \in HonestSources : KeptWidened(j)

\* (2) Re-acquisition liveness: with (m - fS) >= need honest sources present, R # {}
InvReacquireLive == Region # {}

\* (3) Every point of the acceptance region R lies within eps of T
InvRegionSafety == \A x \in Region : Abs(x - T) <= eps

\* (4) Midpoint of hull(R) lies within eps of T:
\*     |(min(R) + max(R))/2 - T| <= eps  <=>  |min(R) + max(R) - 2*T| <= 2*eps
InvHullMidpointSafety ==
  Region # {} => Abs(MinSet(Region) + MaxSet(Region) - 2 * T) <= 2 * eps

\* --- Negative control invariant (EXPECTED VIOLATION in MSTF_HOLD_CTRL.cfg) ---
InvNoHoldoverDeadlockFixed == RegionFixed # {}

====
