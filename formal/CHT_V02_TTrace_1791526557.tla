---- MODULE CHT_V02_TTrace_1791526557 ----
EXTENDS Sequences, CHT_V02, TLCExt, Toolbox, Naturals, TLC

_expression ==
    LET CHT_V02_TEExpression == INSTANCE CHT_V02_TEExpression
    IN CHT_V02_TEExpression!expression
----

_trace ==
    LET CHT_V02_TETrace == INSTANCE CHT_V02_TETrace
    IN CHT_V02_TETrace!trace
----

_prop ==
    ~<>[](
        blockAccepted = (FALSE)
    )
----

_init ==
    /\ blockAccepted = _TETrace[1].blockAccepted
----

_next ==
    /\ \E i,j \in DOMAIN _TETrace:
        /\ \/ /\ j = i + 1
              /\ i = TLCGet("level")
        /\ blockAccepted  = _TETrace[i].blockAccepted
        /\ blockAccepted' = _TETrace[j].blockAccepted

\* Uncomment the ASSUME below to write the states of the error trace
\* to the given file in Json format. Note that you can pass any tuple
\* to `JsonSerialize`. For example, a sub-sequence of _TETrace.
    \* ASSUME
    \*     LET J == INSTANCE Json
    \*         IN J!JsonSerialize("CHT_V02_TTrace_1791526557.json", _TETrace)

=============================================================================

 Note that you can extract this module `CHT_V02_TEExpression`
  to a dedicated file to reuse `expression` (the module in the 
  dedicated `CHT_V02_TEExpression.tla` file takes precedence 
  over the module `CHT_V02_TEExpression` below).

---- MODULE CHT_V02_TEExpression ----
EXTENDS Sequences, CHT_V02, TLCExt, Toolbox, Naturals, TLC

expression == 
    [
        \* To hide variables of the `CHT_V02` spec from the error trace,
        \* remove the variables below.  The trace will be written in the order
        \* of the fields of this record.
        blockAccepted |-> blockAccepted
        
        \* Put additional constant-, state-, and action-level expressions here:
        \* ,_stateNumber |-> _TEPosition
        \* ,_blockAcceptedUnchanged |-> blockAccepted = blockAccepted'
        
        \* Format the `blockAccepted` variable as Json value.
        \* ,_blockAcceptedJson |->
        \*     LET J == INSTANCE Json
        \*     IN J!ToJson(blockAccepted)
        
        \* Lastly, you may build expressions over arbitrary sets of states by
        \* leveraging the _TETrace operator.  For example, this is how to
        \* count the number of times a spec variable changed up to the current
        \* state in the trace.
        \* ,_blockAcceptedModCount |->
        \*     LET F[s \in DOMAIN _TETrace] ==
        \*         IF s = 1 THEN 0
        \*         ELSE IF _TETrace[s].blockAccepted # _TETrace[s-1].blockAccepted
        \*             THEN 1 + F[s-1] ELSE F[s-1]
        \*     IN F[_TEPosition - 1]
    ]

=============================================================================



Parsing and semantic processing can take forever if the trace below is long.
 In this case, it is advised to uncomment the module below to deserialize the
 trace from a generated binary file.

\*
\*---- MODULE CHT_V02_TETrace ----
\*EXTENDS IOUtils, CHT_V02, TLC
\*
\*trace == IODeserialize("CHT_V02_TTrace_1791526557.bin", TRUE)
\*
\*=============================================================================
\*

---- MODULE CHT_V02_TETrace ----
EXTENDS CHT_V02, TLC

trace == 
    <<
    ([blockAccepted |-> FALSE])
    >>
----


=============================================================================

---- CONFIG CHT_V02_TTrace_1791526557 ----
CONSTANTS
    lMax = 3
    TimeoutTicks = 2
    kDelay = 2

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
\* Generated on Fri Oct 09 17:15:57 AEDT 2026