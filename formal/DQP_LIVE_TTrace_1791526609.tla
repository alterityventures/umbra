---- MODULE DQP_LIVE_TTrace_1791526609 ----
EXTENDS Sequences, DQP_LIVE, TLCExt, Toolbox, DQP_LIVE_TEConstants, Naturals, TLC

_expression ==
    LET DQP_LIVE_TEExpression == INSTANCE DQP_LIVE_TEExpression
    IN DQP_LIVE_TEExpression!expression
----

_trace ==
    LET DQP_LIVE_TETrace == INSTANCE DQP_LIVE_TETrace
    IN DQP_LIVE_TETrace!trace
----

_prop ==
    ~(([]<>(
            missRun = (0)
            /\
            everBad = (TRUE)
            /\
            d = (3)
            /\
            badRun = (2)
            /\
            h = (0)
            /\
            goodRun = (0)
            /\
            state = (103)
    ))/\([]<>(
            missRun = (0)
            /\
            everBad = (TRUE)
            /\
            d = (3)
            /\
            badRun = (3)
            /\
            h = (0)
            /\
            goodRun = (0)
            /\
            state = (103)
    )))
----

_init ==
    /\ everBad = _TETrace[1].everBad
    /\ state = _TETrace[1].state
    /\ d = _TETrace[1].d
    /\ badRun = _TETrace[1].badRun
    /\ h = _TETrace[1].h
    /\ goodRun = _TETrace[1].goodRun
    /\ missRun = _TETrace[1].missRun
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
           \/ /\ i = _TTraceLassoEnd
              /\ j = _TTraceLassoStart
        /\ everBad  = _TETrace[i].everBad
        /\ everBad' = _TETrace[j].everBad
        /\ state  = _TETrace[i].state
        /\ state' = _TETrace[j].state
        /\ d  = _TETrace[i].d
        /\ d' = _TETrace[j].d
        /\ badRun  = _TETrace[i].badRun
        /\ badRun' = _TETrace[j].badRun
        /\ h  = _TETrace[i].h
        /\ h' = _TETrace[j].h
        /\ goodRun  = _TETrace[i].goodRun
        /\ goodRun' = _TETrace[j].goodRun
        /\ missRun  = _TETrace[i].missRun
        /\ missRun' = _TETrace[j].missRun

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("DQP_LIVE_TTrace_1791526609.json", _TETrace)


_view ==
    <<everBad, state, d, badRun, h, goodRun, missRun, IF TLCGet("level") = _TTraceLassoEnd + 1 THEN _TTraceLassoStart ELSE TLCGet("level")>>
=============================================================================

 Note that you can extract this module `DQP_LIVE_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `DQP_LIVE_TEExpression.tla` file takes precedence 
  over the module `DQP_LIVE_TEExpression` below).

---- MODULE DQP_LIVE_TEExpression ----
EXTENDS Sequences, DQP_LIVE, TLCExt, Toolbox, DQP_LIVE_TEConstants, Naturals, TLC

expression == 
    [
        \* To hide variables of the `DQP_LIVE` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        everBad |-> everBad
        ,state |-> state
        ,d |-> d
        ,badRun |-> badRun
        ,h |-> h
        ,goodRun |-> goodRun
        ,missRun |-> missRun
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_everBadUnchanged |-> everBad = everBad'
        
        \* Format the `everBad` variable as Json value.
        \* ,_everBadJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(everBad)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_everBadModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].everBad # _TETrace[s-1].everBad
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE DQP_LIVE_TETrace ----
\*EXTENDS IOUtils, DQP_LIVE, DQP_LIVE_TEConstants, TLC
\*
\*trace == IODeserialize("DQP_LIVE_TTrace_1791526609.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE DQP_LIVE_TETrace ----
EXTENDS DQP_LIVE, DQP_LIVE_TEConstants, TLC

trace == 
    <<
    ([missRun |-> 0,everBad |-> FALSE,d |-> 1,badRun |-> 0,h |-> 0,goodRun |-> 0,state |-> 100]),
    ([missRun |-> 0,everBad |-> TRUE,d |-> 3,badRun |-> 1,h |-> 0,goodRun |-> 0,state |-> 102]),
    ([missRun |-> 0,everBad |-> TRUE,d |-> 3,badRun |-> 2,h |-> 0,goodRun |-> 0,state |-> 102]),
    ([missRun |-> 0,everBad |-> TRUE,d |-> 3,badRun |-> 3,h |-> 0,goodRun |-> 0,state |-> 103]),
    ([missRun |-> 1,everBad |-> TRUE,d |-> 0,badRun |-> 0,h |-> 0,goodRun |-> 0,state |-> 103]),
    ([missRun |-> 0,everBad |-> TRUE,d |-> 3,badRun |-> 1,h |-> 0,goodRun |-> 0,state |-> 103]),
    ([missRun |-> 0,everBad |-> TRUE,d |-> 3,badRun |-> 2,h |-> 0,goodRun |-> 0,state |-> 103])
    >>
----


=============================================================================

---- MODULE DQP_LIVE_TEConstants ----
EXTENDS DQP_LIVE

CONSTANTS _TTraceLassoStart, _TTraceLassoEnd

=============================================================================

---- CONFIG DQP_LIVE_TTrace_1791526609 ----
CONSTANTS
    q = 3
    r = 5
    MaxH = 8
_TTraceLassoStart = 4
_TTraceLassoEnd = 7

PROPERTY
    _prop

CHECK_DEADLOCK
    \* CHECK_DEADLOCK off because of PROPERTY or INVARIANT above.
    FALSE

INIT
    _init

NEXT
    _next

VIEW
    _view

CONSTANT
    _TETrace <- _trace

ALIAS
    _expression
=============================================================================
\* Generated on Fri Oct 09 17:16:50 AEDT 2026