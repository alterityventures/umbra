# Umbra v0.5.0 — Submission Bundle Guide (IACR ePrint & arXiv)

All upload-ready bundles in this directory are deterministically generated from
the verified repository state by [`../tools/package_submission.py`](../tools/package_submission.py).

## Generated Artifacts

| File | Target Venue | Description |
|------|--------------|-------------|
| `umbra-v0.5.0-eprint.pdf` | **IACR ePrint** (Main Paper) | Compiled v0.5.0 manuscript (`paper/main.pdf`), including the IACR *Substantial AI Contribution* disclosure section. |
| `umbra-v0.5.0-artifacts.zip` | **IACR ePrint** (Auxiliary Material) | Self-contained offline reproducibility package (includes `formal/tla2tools.jar`, all 9 `.tla` modules + 16 `.cfg` files + TLC logs, all 3 Python simulators + reports, `clean/review.md` F-1–F-24, archived v0.2.1 RFCs with v0.5.0 delta headers, `CHANGELOG.md`, and `run_all.sh`). |
| `umbra-v0.5.0-arxiv-src.tar.gz` | **arXiv** (`cs.DC` / `cs.CR` Source) | Flat, 100% ASCII self-contained `main.tex` with inline `\begin{thebibliography}{12}` and standard TeX Live packages (`article`, `geometry`, `amsmath`, `amssymb`, `amsthm`, `booktabs`, `graphicx`, `xcolor`, `hyperref`, `enumitem`). |
| `umbra-v0.5.0-artifacts-lite.tar.gz` | **arXiv / GitHub** (Source-Only Companion) | Identical to `umbra-v0.5.0-artifacts.zip` except omitting the 4.3 MB `tla2tools.jar` binary (arXiv rejects binary JARs in ancillary uploads). |
| `SHA256SUMS.txt` | Integrity Check | Deterministic SHA-256 digests of the four generated files above. |

> **Git tracking note:** Generated binary archives (`*.pdf`, `*.tar.gz`, `*.zip`) are
> listed in `.gitignore` to keep git history compact, while `submission/README.md`,
> `submission/SHA256SUMS.txt`, and `tools/package_submission.py` are tracked. Run
> `python3 tools/package_submission.py` at any time to regenerate byte-identical
> archives matching `SHA256SUMS.txt`.

## Upload Walkthrough

### 1. IACR Cryptology ePrint Archive (`https://eprint.iacr.org/`)
1. **Title:** `Byzantine-Robust Consensus Timestamping: A Composable Temporal-Integrity Suite for Distributed Ledgers`
2. **Author:** Curtis Fox
3. **Category:** Cryptographic Protocols / Distributed Systems & Consensus
4. **AI Policy Disclosure:** Select the IACR *Substantial AI contribution* checkbox if prompted by the submission form; the required disclosure statement is embedded in `main.pdf` ("AI Contribution Disclosure", p. 11).
5. **PDF Upload:** Upload `umbra-v0.5.0-eprint.pdf`.
6. **Auxiliary Material:** Upload `umbra-v0.5.0-artifacts.zip`.

### 2. arXiv (`cs.DC` primary, `cs.CR` cross-list)
1. **Source Upload:** Upload `umbra-v0.5.0-arxiv-src.tar.gz` (`pdflatex` / AutoTeX). No `.bib` or custom `.sty` files are needed.
2. **Metadata:**
   - **Primary Category:** `cs.DC` (Distributed, Parallel, and Cluster Computing)
   - **Cross-list:** `cs.CR` (Cryptography and Security)
   - **Comments:** `12 pages, 4 tables; accompanied by Python discrete-event simulations and 16 TLA+/TLC model-checking configurations`

## Rebuild & Local Verification

```sh
# Regenerate all bundles and verify deterministic checksums:
python3 tools/package_submission.py
(cd submission && shasum -a 256 -c SHA256SUMS.txt)
```
