# Preprint draft — Byzantine-Robust Consensus Timestamping

`main.tex` → `main.pdf` (9 pages, tectonic, builds clean apart from two
cosmetic hbox warnings).

## Build

    tectonic main.tex     # ~10 s after first run (package cache warm)

## Status of this draft

- v0.2.1 suite, Phase-0 sim numbers, TLA+ verification results — all pulled
  from the actual artifacts (sim/SIM-REPORT.md, formal/ runs), not re-derived.
- Author line is an anonymous placeholder (``Project Umbra working paper'').
  Decide before submission: real names + affiliations, or a proper
  anonymization pass for double-blind.
- Intended venues (in order of fit): ePrint (IACR) first for timestamping;
  arXiv cs.DC in parallel; realistic conference targets are security/distributed
  venues that value artifacts (e.g. IEEE S&P / CCS artifact tracks, AFT,
  DISC) — but expect the honest Limitations section to be the make-or-break.

## Before submitting (Curtis's review checklist)

1. Read the Limitations section critically — every item there is real and
   will be probed by reviewers.
2. Theorem 3 (drag cost) is an argued committee-sampling statement, NOT
   machine-checked — decide whether to soften the claim further or add the
   probabilistic argument as an appendix.
3. The drand citation (Gailly et al., CT-RSA 2022) should be double-checked
   against the actual paper.
4. Add real author info or anonymize properly.
5. Consider pulling Table 1 (parameters) and the C1 numbers into an
   artifacts/ repo if the venue wants reproducibility bundles.

## Known nits

- Two TeX hbox warnings (overfull 6.4pt in Related Work paragraph, underfull
  badness 2573 near the bibliography) — cosmetic.
- The F-numbering references (F-20/21/23/24) are defined in Appendix A for
  self-containment; the actual review doc ships in the artifact bundle.