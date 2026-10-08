---- MODULE MSTF ----
\* Model of RFC-MSTF-006 v0.2.1 fusion (Marzullo + pre-filter + flag streaks).
\* One-shot assignment model: Init enumerates ALL source-interval assignments
\* (adversary = any faulty interval, honest = interval contains T and is
\* contained in [T +/- eps]); Next stutters, so TLC checks every assignment.
\* Checks:
\*   InvHonestKept - the plausibility pre-filter never drops an honest source
\*   InvLemma1     - corrected Lemma 1: any point covered by >= need sources
\*                   lies within eps of true time (so the accepted interval
\*                   and fused clock are too)
\*   InvSpecClaim   - v0.2.1 spec sentence "accepted interval is contained in
\*                   the honest sources' mutual intersection" (expected to
\*                   FAIL; see finding F-24)

EXTENDS Integers, FiniteSets, TLC

CONSTANTS m, fS, T, eps, DeltaSrc, FaultRange, need

Sources == 1..m
HonestSources == 1..(m - fS)
Range == (T - FaultRange)..(T + FaultRange)

VARIABLES lo, hi, est
vars == <<lo, hi, est>>

Init ==
  /\ lo \in [Sources -> Range]
  /\ hi \in [Sources -> Range]
  /\ \A j \in Sources : lo[j] <= hi[j]
  \* honest sources: interval contains T AND is contained in [T-eps, T+eps]
  /\ \A j \in HonestSources :
       /\ lo[j] >= T - eps /\ lo[j] <= T
       /\ hi[j] >= T /\ hi[j] <= T + eps
  \* node's live clock estimate, mildly miscalibrated at boot
  /\ est \in (T-1)..(T+1)

Next == UNCHANGED vars
Spec == Init /\ [][Next]_vars

Abs(x) == IF x < 0 THEN -x ELSE x
MaxSet(S) == CHOOSE x \in S : \A y \in S : y <= x
MinSet(S) == CHOOSE x \in S : \A y \in S : y >= x

\* plausibility pre-filter: interval overlaps [est - DeltaSrc, est + DeltaSrc]
Kept(j) == /\ lo[j] <= est + DeltaSrc
           /\ hi[j] >= est - DeltaSrc

\* coverage: number of kept sources whose interval contains point x
Count(x) == Cardinality({j \in Sources : Kept(j) /\ lo[j] <= x /\ x <= hi[j]})

AllCounts == {Count(x) : x \in Range}
MaxCount == MaxSet(AllCounts)
MaxPts == {x \in Range : Count(x) = MaxCount}

\* leftmost max-count point = start of the leftmost max-count run
\* (matches the reference simulator's tie-break)
LeftmostMax == MinSet(MaxPts)

\* honest sources' mutual intersection
HLo == MaxSet({lo[j] : j \in HonestSources})
HHi == MinSet({hi[j] : j \in HonestSources})

\* (1) the pre-filter never starves fusion of honest sources
InvHonestKept == \A j \in HonestSources : Kept(j)

\* (2) corrected Lemma 1: every point covered by >= need kept sources is
\*     within eps of true time, hence so is the accepted interval and the
\*     fused clock. Premise: honest contained in [T +/- eps], f_s faults,
\*     m >= 2*f_s+1  =>  any need-covered point is covered by >= m-2*f_s
\*     honest sources, and each of those intervals lies within [T +/- eps].
InvLemma1 == \A x \in Range : Count(x) >= need => Abs(x - T) <= eps

\* (3) the v0.2.1 spec's literal Lemma-1 sentence. Expected FALSE.
InvSpecClaim == MaxCount >= need => (LeftmostMax >= HLo /\ LeftmostMax <= HHi)

TypeOK == /\ lo \in [Sources -> Range]
          /\ hi \in [Sources -> Range]
          /\ est \in (T-1)..(T+1)
          /\ \A j \in Sources : lo[j] <= hi[j]
====
