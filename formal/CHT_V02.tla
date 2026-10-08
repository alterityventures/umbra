---- MODULE CHT_V02 ----
\* NEGATIVE-CONTROL companion to CHT.tla: the RFC-CHT-008 v0.2 rule AS
\* WRITTEN ("the ladder advances on accepted blocks, never on timers";
\* normative invariant: no rule reads a local clock).
\* Scenario = maths-review finding #5's: the chosen leader has crashed
\* or is withholding.  In v0.2's action vocabulary the ONLY ladder
\* trigger is an accepted block; a withholding lead produces none; no
\* deposing action exists (that would be a local-timeout read); so no
\* block is ever accepted and the chain stalls.  Modeling the rule
\* faithfully = no productive successor from the initial state
\* (stuttering IS the withholding-lead silence; even granting the
\* ladder machinery, LadderAdvance-on-accept can never fire without a
\* first block -- see CHT.tla's header).
\* Checked property (EXPECTED TLC VIOLATION, see CHT_V02.cfg):
\*   V02Stall == <> blockAccepted
\* The counterexample is the withholding-lead behavior itself:
\* initial state, stuttering forever, blockAccepted = FALSE always --
\* finding #5, mechanically reproduced.
EXTENDS Integers, TLC

VARIABLES blockAccepted
vars == <<blockAccepted>>

Init == blockAccepted = FALSE

\* The withholding lead permits no productive action: its silence IS the
\* stuttering.  Modeled as an explicit stuttering tail (not Next = FALSE,
\* which TLC would flag as a deadlock error and never check the
\* temporal property).
Next == UNCHANGED vars

SpecV02 == Init /\ [][Next]_vars

V02Stall == <> blockAccepted

====