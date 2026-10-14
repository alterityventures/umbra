---- MODULE WTP_LIVE_TTrace_1791526606 ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, WTP_LIVE

_expression ==
    LET WTP_LIVE_TEExpression == INSTANCE WTP_LIVE_TEExpression
    IN WTP_LIVE_TEExpression!expression
----

_trace ==
    LET WTP_LIVE_TETrace == INSTANCE WTP_LIVE_TETrace
    IN WTP_LIVE_TETrace!trace
----

_prop ==
    ~<>[](
        D = ({})
        /\
        ts = (<<-1, -1, -1, -5, -5>>)
    )
----

_init ==
    /\ D = _TETrace[1].D
    /\ ts = _TETrace[1].ts
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ D  = _TETrace[i].D
        /\ D' = _TETrace[j].D
        /\ ts  = _TETrace[i].ts
        /\ ts' = _TETrace[j].ts

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("WTP_LIVE_TTrace_1791526606.json", _TETrace)

=============================================================================

 Note that you can extract this module `WTP_LIVE_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `WTP_LIVE_TEExpression.tla` file takes precedence 
  over the module `WTP_LIVE_TEExpression` below).

---- MODULE WTP_LIVE_TEExpression ----
EXTENDS Sequences, TLCExt, Toolbox, Naturals, TLC, WTP_LIVE

expression == 
    [
        \* To hide variables of the `WTP_LIVE` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        D |-> D
        ,ts |-> ts
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_DUnchanged |-> D = D'
        
        \* Format the `D` variable as Json value.
        \* ,_DJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(D)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_DModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].D # _TETrace[s-1].D
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE WTP_LIVE_TETrace ----
\*EXTENDS IOUtils, TLC, WTP_LIVE
\*
\*trace == IODeserialize("WTP_LIVE_TTrace_1791526606.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE WTP_LIVE_TETrace ----
EXTENDS TLC, WTP_LIVE

trace == 
    <<
    ([D |-> {},ts |-> <<-1, -1, -1, -5, -5>>])
    >>
----


=============================================================================

---- CONFIG WTP_LIVE_TTrace_1791526606 ----
CONSTANTS
    w = 5
    fMax = 2
    qW = 3
    T = 0
    eHon = 1
    DeltaT = 4
    AdRange = 5
    NoData = 100

PROPERTY
    _prop

CHECK_DEADLOCK
    \* CHECK_DEADLOCK off because of PROPERTY or INVARIANT above.
    FALSE

INIT
    _init

NEXT
    _next

CONSTANT
    _TETrace <- _trace

ALIAS
    _expression
=============================================================================
\* Generated on Fri Oct 09 17:16:49 AEDT 2026