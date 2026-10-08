---- MODULE WTP ----
\* Model of RFC-WTP-005 v0.2.1 cluster-quorum acceptance rule.
\* Committee of w nodes: 1..(w-fMax) honest (values within eHon of T, or
\* absent = offline), the rest adversarial (any value in range, or absent =
\* withholding). One-shot assignment model (Init enumerates all timestamp
\* assignments; Next stutters).
\* Checks:
\*   Liveness - all honest present => a q_w-sized cluster exists (accept)
\*   Safety   - every max-size Delta_t-bounded cluster's median is within
\*              eHon + DeltaT of T (covers ANY tie-break choice)
EXTENDS Integers, FiniteSets, TLC

CONSTANTS w, fMax, qW, T, eHon, DeltaT, AdRange, NoData

Nodes == 1..w
HonestNodes == 1..(w - fMax)
Values == (T - AdRange)..(T + AdRange)
DataVals == Values \union {NoData}

VARIABLE ts
vars == <<ts>>

Init == ts \in {f \in [Nodes -> DataVals] :
                  \A j \in HonestNodes : f[j] \in (T-eHon)..(T+eHon)}

Next == UNCHANGED ts
Spec == Init /\ [][Next]_vars

Abs(x) == IF x < 0 THEN -x ELSE x
MaxSet(S) == CHOOSE x \in S : \A y \in S : y <= x

Present(j) == ts[j] # NoData

\* all Delta_t-bounded integer windows
Intervals == {p \in (Values \X Values) :
               p[1] <= p[2] /\ p[2] - p[1] <= DeltaT}

ClusterNodes(lo, hi) ==
  {j \in Nodes : Present(j) /\ lo <= ts[j] /\ ts[j] <= hi}

ClusterSize(lo, hi) == Cardinality(ClusterNodes(lo, hi))

AllSizes == {ClusterSize(p[1], p[2]) : p \in Intervals}
MaxCl == MaxSet(AllSizes)

\* rank in the total order (value, node id) - unique per node
Rank(j, C) == Cardinality({j2 \in C :
                             (ts[j2] < ts[j]) \/
                             ((ts[j2] = ts[j]) /\ (j2 < j))})
KthNode(C, k) == CHOOSE j \in C : Rank(j, C) = k
KthVal(C, k) == ts[KthNode(C, k)]

\* twice the |median - T| distance (integer-safe for even-sized clusters:
\* median = (v_{k/2-1} + v_{k/2}) / 2, so 2|median - T| = |sum - 2T|)
DblMedianDist(C) ==
  LET k == Cardinality(C)
  IN IF k = 0
     THEN 0   \* never used: guarded by ClusterSize >= qW >= 1
     ELSE IF k % 2 = 1
          THEN Abs(2 * KthVal(C, (k-1) \div 2) - 2 * T)
          ELSE Abs(KthVal(C, k \div 2 - 1) + KthVal(C, k \div 2) - 2 * T)

\* Liveness: honest majority present => acceptance (cluster >= q_w exists)
Liveness == (\A j \in HonestNodes : Present(j)) => MaxCl >= qW

\* Safety: for EVERY max-size window (any tie-break), median within bound
Safety ==
  MaxCl >= qW =>
    \A p \in Intervals :
      (ClusterSize(p[1], p[2]) = MaxCl) =>
        DblMedianDist(ClusterNodes(p[1], p[2])) <= 2 * (eHon + DeltaT)

TypeOK == ts \in [Nodes -> DataVals]
====
