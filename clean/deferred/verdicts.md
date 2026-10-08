# Deferred RFC Verdicts — why each is parked, and unpark conditions

Companion to `../review.md` §1. These ten stay in the drawer until the
temporal-integrity suite has external review; most should never come back as
written.

## PoE-001 — Proof-of-Entropy consensus
Premise: consensus security purchased by "useful" probabilistic work, verified by
statistical tests + ZK. Two unproven dependencies (sampler hardware economics; ZK
statistical verification), one unexamined assumption (that statistical tests
constitute *work proportional to security* — an adversary with a fast sampler
trivially outruns honest nodes, so the difficulty story collapses into "whoever has
the most sampling throughput", i.e., PoW with extra steps and unpriced advantages).
Unpark only if: someone demonstrates a workload whose verification is
cost-asymmetric (hard to fake, cheap to check) *and* the hardware story holds.

## ZK-015 — Zero-knowledge statistical verification
The one genuine research problem in the deferred pile: efficient proofs that a
committed sample passes a distribution test (chi-squared/KS as circuits) without
revealing the sample. zkML-adjacent, plausibly publishable on its own. Unpark
condition: none needed for the suite — it can be pursued independently as pure
crypto research, and if it lands, it becomes PoE's missing verification layer.

## VRF-003 — "Physical-entropy" VRF
A standard VRF (RFC 9381) over the CREB beacon gives identical properties
(uniqueness, pseudorandomness, proof-verifiability). "Physical entropy" as a VRF
input is marketing; unpredictability at the VRF layer comes from keys and the beacon
construction, not from where the bits were born. Verdict: drop; cite RFC 9381 +
CREB wherever the v0.1 doc said p-VRF.

## ENT-004 — $ENTRO tokenomics
Defer entirely. A token adds securities-law exposure (Howey; ASIC in AU) to a
project whose value is currently protocol research, not network operation. The one
interesting idea inside — energy-following rewards (compute priced inversely to
local renewable abundance) — works identically as plain contract pricing without a
token. Revisit only if a real network with real operators exists and demand
demonstrates a native-asset need.

## DPRT-009 — Dual-path redundant transport
Sound engineering (send both paths, take first valid), standard practice
(multipath TCP-class thinking); nothing protocol-novel and nothing ratifiable.
Fold into deployment guidance: one sentence in any future deployment spec.

## AJRF-010 — Anti-jam RF diversity
Spread-spectrum, null-steering, multi-orbit diversity: engineering with hardware
consequences and vendor dependencies. Belongs to the (parked) node program, not the
protocol suite.

## SENT-011 — Sentinel anomaly signature schema
A JSON event schema with a timestamp field; trivially writable the day hardware
exists that emits the events. Note for that day: make the timestamp field consume
WTP T(h) — the suite already defines what a trustworthy event time is.

## EMSEC-012 — Electromagnetic defense envelope
Reinvents compliance regimes that exist: MIL-STD-461G (conducted/radiated
emissions & susceptibility), IEC 61000-4-x (surge/EMP classes), NATO/SDIP-27 and
national TEMPEST/EMSEC baselines. Writing a parallel spec adds a document, not
defense. Verdict: cite the standards in any deployment doc; drop the RFC.

## LRW-013 — Lattice random-walk sampling interface
An API abstraction for hardware that does not exist at deployment scale. APIs
crystallize around working implementations, not ahead of them. Premature by
construction; unpark when there is a second sampler to port between.

## DEB-014 — DeBayes marketplace
The program's largest unexamined risk wearing a protocol hat. The demand side
(distributed Bayesian sampling compute as a paid product) is asserted, never
evidenced; every revenue projection upstream depends on it. This is a
market-validation problem (customer discovery, one pilot buyer) — sequencing it as
"RFC-14" is exactly backwards. Unpark condition: a named customer for a sampling
workload, at a price, on any hardware.

---

Sequencing note: none of these blocks the suite. The suite (MSTF/WTP/DQP/CHT/CREB)
is publishable and simulable with zero exotic hardware, and its fate should not be
coupled to any of the above.