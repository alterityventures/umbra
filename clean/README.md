# Umbra — clean corpus README

Reorganization of 2026-09-20, session with Hermes. Everything here derives from
`../umbra_wp1.txt` (3,257-line LLM session transcript; preserved untouched as the
source of record).

## Directory map

    umbra/
    ├── umbra_wp1.txt          ORIGINAL — untouched transcript, source of record
    ├── tools/strip_wp.py      artifact stripper (chat scaffolding remover)
    └── clean/
        ├── README.md          this file (provenance + mapping)
        ├── review.md          in-depth RFC portfolio review: verdicts, F-1..F-23
        │                     findings, ratification path
        ├── suite/             THE LIVING WORK — temporal-integrity suite v0.2.1
        │   ├── umbra-temporal-suite.md   overview: model, params, lemma chain,
        │   │                            Phase-0 sim status (all criteria PASS)
        │   ├── rfc-mstf-006.md           multi-source time fusion (rewritten)
        │   ├── rfc-wtp-005.md            witnessed timestamp protocol (rewritten)
        │   ├── rfc-dqp-007.md            drift quarantine (rewritten)
        │   ├── rfc-cht-008.md            clock-free ordering/conformance (rewritten)
        │   └── rfc-creb-002.md           commit-reveal beacon (rewritten)
        ├── deferred/verdicts.md  why the other 10 RFCs are parked + unpark
        │                        conditions (PoE, ZK, VRF, ENT, DPRT, AJRF,
        │                        SENT, EMSEC, LRW, DEB)
        └── papers/            cleaned v0.1 record (content as written, chat
            ├── white-paper-I.md      artifacts stripped, review warnings appended)
            ├── white-paper-II.md
            └── master-doc.md
    └── sim/                   PHASE-0 VALIDATION (2026-09-20, all criteria PASS)
        ├── umbra_sim.py        deterministic sim (seed 20260920): WTP/DQP/CHT/
        │                       CREB/MSTF adversarial scenarios
        └── SIM-REPORT.md       full results: criteria verdicts, attack tables,
                                spec findings F-20/F-21/F-23, limitations
    └── paper/                PREPRINT DRAFT (2026-09-20, built with tectonic)
        ├── main.tex           "Byzantine-Robust Consensus Timestamping" — 9pp
        ├── main.pdf           built output, all content verified post-build
        └── README.md          build instructions + pre-submission checklist
    └── formal/                TLA+ MODELS (2026-09-20, TLC v1.8.0, all verified)
         ├── MSTF.tla/.cfg      fusion: pre-filter safety + corrected Lemma 1
        │                      (144k states exhaustive; InvSpecClaim deliberately
        │                      fails -> finding F-24, spec sentence corrected)
        ├── WTP.tla/.cfg       cluster rule: liveness + safety over ALL
        │                      timestamp assignments, any tie-break (3.9k states)
        ├── DQP.tla/.cfg       state machine: no-false-quarantine, containment,
        │                      re-entry (full state graph)
        └── tla2tools.jar      TLC v1.8.0 (repo is tlaplus/tlaplus, not tlapack)

## Provenance mapping (transcript -> clean corpus)

| Source lines (approx) | Content | Clean destination |
|-----------------------|---------|-------------------|
| 1–202 | White Paper I | papers/white-paper-I.md |
| 203–541 | White Paper II | papers/white-paper-II.md |
| 555–725 | CISO threat matrix appendix | papers/white-paper-II.md (Appendix A) |
| 735–1131 | Expansion addendum (team, gaps, scenarios, POC pricing) | papers/master-doc.md (H, I, J) + review §1 context |
| 1276–1413 | RFC-WTP-005 v0.1 full draft | superseded by suite/rfc-wtp-005.md |
| 1407–1497 | RFC-PoE-001 v0.1 full draft | deferred/verdicts.md (PoE) |
| 1498–1701 | Master Technical Document (collated) | papers/master-doc.md |
| 1706–1857 | RFC-CREB-002 v0.1 full draft | superseded by suite/rfc-creb-002.md |
| 1858–2026 | RFC-MSTF-006 v0.1 full draft | superseded by suite/rfc-mstf-006.md |
| 2041–2161 | RFC-DQP-007 v0.1 full draft | superseded by suite/rfc-dqp-007.md |
| 2163–2277 | RFC-CHT-008 v0.1 full draft | superseded by suite/rfc-cht-008.md |
| 2278–2472 | Protocol Suite collation v0.1 | superseded by suite/umbra-temporal-suite.md |
| 2481–2592 | RFC-ZK-015 v0.1 full draft | deferred/verdicts.md (ZK) |
| 2593–2729 | RFC-ENT-004 v0.1 full draft | deferred/verdicts.md (ENT) |
| 2730–2837 | Phase-0 roadmap + pitch outline | suite overview §7 (adapted) + papers/master-doc.md |
| 2839–3069 | Master Document v1.0 | papers/master-doc.md |
| 3088–3215 | Remaining 7 RFC stubs (VRF…DEB) | deferred/verdicts.md |
| 3219–3257 | Pitch-deck script | papers/master-doc.md (§N outline) |

## What changed and why (one-paragraph version)

The v0.1 material was one long LLM chat with duplicated collations, chat artifacts
("Thought for a moment", "1/edit"), and internal contradictions. The 2026-09-20
review (clean/review.md) found four critical defects in the temporal-integrity drafts
(a liveness bug in the WTP acceptance rule, an internally inconsistent parameter
table, unaddressed grinding and last-revealer bias in CREB, an aggregator trust
hole) plus a dozen major ones. The five hardware-free RFCs were rewritten as the
v0.2 suite in clean/suite/, with the lemma chain, consistent parameters, honest
novelty scoping, and prior art cited. The ten hardware/market/token RFCs are parked
with written unpark conditions (clean/deferred/verdicts.md). The white papers and
master doc are preserved as cleaned historical records with standing warnings
attached — they are not endorsed for external distribution in their current form.

## Tooling

tools/strip_wp.py — reusable stripper for future transcript cleanups
(never modifies the original). Consolidation itself was done editorially, not by
regex, because deduplication requires judgment about which collation supersedes
which.

## Next steps (from review §3)

1. ~~Phase-0 simulation against suite overview §7 exit criteria~~ **DONE 2026-09-20
   — all five criteria PASS** (sim/umbra_sim.py, deterministic seed 20260920; full
   results in sim/SIM-REPORT.md). The sim surfaced and validated three spec
   refinements now folded into the suite: F-20 (cluster quorum), F-21 (Marzullo
   selection policy + streak flagging), F-23 (shadow revalidation).
2. ~~TLA+ models: MSTF fusion invariants, WTP cluster rule, DQP state machine~~
   **DONE 2026-09-20 — all verified** (formal/*.tla, TLC v1.8.0 exhaustive):
   MSTF pre-filter safety + corrected Lemma 1 (144k states); WTP liveness +
   safety over every timestamp assignment and tie-break; DQP no-false-quarantine,
   containment, re-entry. The model checker also refuted the v0.2 Lemma-1
   sentence (finding F-24, spec corrected to ε_src-containment form).
3. ~~arXiv/ePrint preprint of suite + simulation results~~ **DRAFTED 2026-09-20 —
   paper/main.pdf** ("Byzantine-Robust Consensus Timestamping: A Composable
   Temporal-Integrity Suite for Distributed Ledgers", 9pp, tectonic-built).
   Awaiting Curtis's full read; pre-submission checklist in paper/README.md
   (author line, Theorem-3 softening decision, drand citation check).
4. Then, and only then, standards conversation / any hardware thinking.