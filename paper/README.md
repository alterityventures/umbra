# Preprint draft — Byzantine-Robust Consensus Timestamping

`main.tex` → `main.pdf` (tectonic; builds clean apart from a few cosmetic
hbox warnings).

## Build

    tectonic main.tex     # ~10 s after first run (package cache warm)

## Status of this draft

- **v0.4.0** (2026-10-09): the repair pass from the external maths review —
  additive safety bound, quorum rule stated as the majority it is, honest
  committee sizing (toy-profile labeling + exact deployment sizing numbers),
  CHT rewritten around the checked models, VDF constraints in Table 1,
  citation repairs, the pinned-adversary simulation
  (`../sim/umbra_sim_pinned.py` → `SIM-REPORT-PINNED.md`). Every fix is
  itemized per review finding in `../CHANGELOG.md`; the blind
  second-family review record lives there too.
- Suite specs remain v0.2.1 (`../clean/suite/`); Phase-0 sim numbers and
  TLA+ verification results are pulled from the actual artifacts
  (`../sim/SIM-REPORT.md`, `../formal/` runs), not re-derived.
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