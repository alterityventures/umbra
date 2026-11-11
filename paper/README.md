# Preprint draft — Byzantine-Robust Consensus Timestamping

`main.tex` → `main.pdf` (tectonic; builds clean apart from a few cosmetic
hbox warnings).

## Build

    tectonic main.tex     # ~10 s after first run (package cache warm)

## Status of this draft

- **v0.5.0** (repaired + artifact-verified): incorporates both external
  mathematics-and-design reviews (v0.3.0 and v0.4.0), collapsing MSTF and WTP
  onto the shared acceptance-region coverage rule, separating certificate
  availability (`delta_skew`) from timestamp error (`eps_src + Delta_t`) via
  the scheduled height-boundary heartbeat `t_h`, adding holdover widening
  `Delta_src(tau)`, WTP minimal-occupied-width tie-breaking, DQP nine-transition
  `WARNED` eligibility exclusion + rolling `q`-counter, CHT quorum timeout
  certificates, and CREB VRF-verifiable shares (`RANDAO + VDF`).
- **Artifacts verified (16/16 TLC runs + 3 Python simulation suites)**:
  - `../sim/umbra_sim.py` → `SIM-REPORT.md` (Phase-0 C1–C5 baseline)
  - `../sim/umbra_sim_pinned.py` → `SIM-REPORT-PINNED.md` (seat census + pinned worst case)
  - `../sim/umbra_sim_v05.py` → `SIM-REPORT-V05.md` (`hull(R)` + 2h holdover starvation control, planted-cluster tie-break + 2x2 quorum/form ablation, `WARNED` edge table + alternating-node test)
  - `../formal/*.tla` (9 modules, 16 configs incl. 7 premise-drop negative controls; inventory in `../formal/LIVENESS-GATE.md`).
- Suite prose specs in `../clean/suite/` remain archived at v0.2.1; `main.tex`
  is the authoritative v0.5.0 specification.
- Author line: Curtis Fox + the AI Contribution Disclosure section
  (IACR "Substantial AI contribution" designation).
- Intended venues (in order of fit): ePrint (IACR) first for timestamping;
  arXiv cs.DC in parallel; realistic conference targets are security/
  distributed venues that value artifacts (IEEE S&P / CCS artifact tracks,
  AFT, DISC) — the honest Limitations section remains the make-or-break.

## Before submitting (Curtis's review checklist)

1. Read the Limitations section critically — every item there is real and
   will be probed by reviewers.
2. Claim 3 (drag cost) is an argued committee-sampling statement, NOT
   machine-checked — now with the concrete per-height capture-rate form;
   decide whether to soften further or add the probabilistic argument as
   an appendix.
3. The drand citation (Gailly et al.) is deliberately in research-artifact
   form: the "CT-RSA 2022" venue could NOT be verified and was retired
   (CHANGELOG, review #19).
4. The cross-height VDF-availability bound is stated but NOT
   machine-checked (future work: multi-height pipeline model —
   `../formal/LIVENESS-GATE.md` §5).
5. Consider pulling Table 1 (parameters) and the C1 numbers into an
   artifacts/ bundle if the venue wants reproducibility packages.

## Known nits

- A few TeX hbox warnings (overfull in the parameter-table row and the
  formal-section intro; underfull near the bibliography) — cosmetic.
- The F-numbering references (F-20/21/23/24) are defined in Appendix A for
  self-containment; the actual review doc ships in the artifact bundle.