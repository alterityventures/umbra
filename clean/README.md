# Umbra — clean corpus README

Reorganization of 2026-09-20, session with Hermes (updated for v0.5.0 provenance).
Everything in `clean/` derives from `../umbra_wp1.txt` (3,257-line LLM session
transcript; preserved untouched as the v0.1 source of record).

> **Authoritative v0.5.0 Specification:** `clean/suite/` preserves the Phase-0
> (v0.2 / v0.2.1) markdown RFCs referenced by `review.md` (F-1–F-24) and
> `../sim/umbra_sim.py`, each annotated with a v0.5.0 supersession header. For
> normative formulas, proofs, and parameter bounds, see **`../paper/main.tex`**
> (v0.5.0) and **`../CHANGELOG.md`**.

## Directory map

    umbra/
    ├── umbra_wp1.txt          ORIGINAL — untouched transcript, source of record
    ├── CHANGELOG.md           v0.1 → v0.5.0 audit trail and repair log
    ├── tools/
    │   ├── strip_wp.py        artifact stripper (chat scaffolding remover)
    │   └── package_submission.py  deterministic ePrint / arXiv bundle builder
    └── clean/
        ├── README.md          this file (provenance + mapping)
        ├── review.md          in-depth RFC portfolio review: verdicts, F-1..F-24
        │                     findings, ratification path
        ├── suite/             ARCHIVED PHASE-0 SUITE (v0.2.1 + v0.5.0 delta headers)
        │   ├── umbra-temporal-suite.md   overview: model, params, lemma chain
        │   ├── rfc-mstf-006.md           multi-source time fusion
        │   ├── rfc-wtp-005.md            witnessed timestamp protocol
        │   ├── rfc-dqp-007.md            drift quarantine
        │   ├── rfc-cht-008.md            clock-free ordering/conformance
        │   └── rfc-creb-002.md           commit-reveal beacon
        ├── deferred/verdicts.md  why the other 10 RFCs are parked + unpark
        │                        conditions (PoE, ZK, VRF, ENT, DPRT, AJRF,
        │                        SENT, EMSEC, LRW, DEB)
        └── papers/            cleaned v0.1 record (content as written, chat
            ├── white-paper-I.md      artifacts stripped, review warnings appended)
            ├── white-paper-II.md
            └── master-doc.md
    └── sim/                   SIMULATION SUITE (deterministic seed 20260920, all PASS)
        ├── umbra_sim.py        Phase-0 C1–C5 baseline → SIM-REPORT.md
        ├── umbra_sim_pinned.py Seat census + pinned worst case → SIM-REPORT-PINNED.md
        └── umbra_sim_v05.py    v0.5.0 hull(R)/holdover, tie-break, DQP → SIM-REPORT-V05.md
    └── paper/                 AUTHORITATIVE v0.5.0 PREPRINT (built with tectonic)
        ├── main.tex           "Byzantine-Robust Consensus Timestamping" (v0.5.0)
        ├── main.pdf           built output, verified post-build
        └── README.md          build instructions + pre-submission checklist
    └── formal/                TLA+ MODELS (9 modules, 16 TLC configs incl. 7 controls)
        ├── MSTF.tla/.cfg      fusion pre-filter + corrected Lemma 1 (144k states)
        ├── MSTF_HOLD.tla/.cfg holdover widening Δ_src(τ) (69k states + control)
        ├── WTP.tla/.cfg       cluster safety + liveness (3.9k states)
        ├── WTP_LIVE.tla/.cfg  height liveness + premise-drop control
        ├── DQP.tla/.cfg       v0.2.1 state machine
        ├── DQP_LIVE.tla/.cfg  quarantine/re-entry temporal properties + control
        ├── DQP_V05.tla/.cfg   v0.5.0 9-transition WARNED + rolling q-counter + control
        ├── CHT.tla/.cfg       partial-synchrony leader ladder + control (CHT_V02.tla)
        ├── CHT_CERT.tla/.cfg  q_w-quorum timeout certificates + control
        ├── LIVENESS-GATE.md   16/16 formal property & negative-control inventory
        ├── tlc-logs/          recorded TLC output logs for all 16 runs
        └── tla2tools.jar      TLC2 2026.09.17.032053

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

1. ~~Phase-0 simulation against suite overview §7 exit criteria~~ **DONE — all
   suites PASS** (`sim/umbra_sim.py`, `sim/umbra_sim_pinned.py`, `sim/umbra_sim_v05.py`,
   deterministic seed 20260920; reports in `sim/SIM-REPORT*.md`).
2. ~~TLA+ models: MSTF fusion invariants, WTP cluster rule, DQP state machine~~
   **DONE — 9 modules / 16 TLC configs verified** (`formal/*.tla`, TLC2
   2026.09.17.032053 exhaustive; inventory in `formal/LIVENESS-GATE.md`).
3. ~~arXiv/ePrint preprint of suite + simulation results~~ **READY FOR SUBMISSION
   (v0.5.0) — `paper/main.pdf` & `submission/`** ("Byzantine-Robust Consensus
   Timestamping: A Composable Temporal-Integrity Suite for Distributed Ledgers",
   tectonic-built; submission bundles built by `tools/package_submission.py`).
4. Then, and only then, standards conversation / any hardware thinking.