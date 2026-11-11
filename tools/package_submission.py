#!/usr/bin/env python3
"""Deterministic submission bundle builder for Umbra v0.5.0 (IACR ePrint & arXiv).

Produces under ``submission/``:
  1. umbra-v0.5.0-eprint.pdf             — PDF manuscript for IACR ePrint upload
  2. umbra-v0.5.0-arxiv-src.tar.gz       — Self-contained ASCII LaTeX source for arXiv
  3. umbra-v0.5.0-artifacts.zip          — Full offline reproducibility archive (with tla2tools.jar) for IACR ePrint auxiliary material
  4. umbra-v0.5.0-artifacts-lite.tar.gz  — Lightweight source-only artifact archive (no binary JAR)
  5. SHA256SUMS.txt                      — Deterministic SHA-256 checksums

Stdlib only; normalizes timestamps, permissions, and file order so repeated
invocations over unchanged inputs produce byte-identical archives.
"""

from __future__ import annotations

import gzip
import hashlib
import io
import shutil
import tarfile
import zipfile
from pathlib import Path

VERSION = "v0.5.0"
FIXED_MTIME = 1726790400  # 2024-09-20T00:00:00Z for deterministic tar/gzip headers
FIXED_ZIP_DT = (2024, 9, 20, 0, 0, 0)

REPO_ROOT = Path(__file__).resolve().parent.parent
SUBMISSION_DIR = REPO_ROOT / "submission"
PREFIX = f"umbra-{VERSION}-artifacts"


README_ARTIFACTS = """# Umbra Temporal-Integrity Suite (v0.5.0) — Reproducibility Artifact Bundle

This archive accompanies the manuscript:

> **Byzantine-Robust Consensus Timestamping: A Composable Temporal-Integrity Suite for Distributed Ledgers** (v0.5.0)
> Author: Curtis Fox

## Contents

- `run_all.sh` — Single-command verification runner (3 Python discrete-event simulators + 16 TLC model-checking configurations).
- `paper/` — Authoritative v0.5.0 manuscript source (`main.tex`), compiled PDF (`main.pdf`), and build notes (`README.md`).
- `sim/` — Deterministic Python 3 simulation suites (stdlib only, seed `20260920`) and generated Markdown reports:
  - `umbra_sim.py` → `SIM-REPORT.md` (Phase-0 criteria C1–C5 across WTP, DQP, CHT, CREB, MSTF)
  - `umbra_sim_pinned.py` → `SIM-REPORT-PINNED.md` (committee seat census + pinned worst-case `f = f_max` runs)
  - `umbra_sim_v05.py` → `SIM-REPORT-V05.md` (`hull(R)` fusion + 2 h holdover starvation control, WTP occupied-width tie-break + 2x2 quorum/form ablation, DQP 9-transition `WARNED` table + alternating-node test)
- `formal/` — Nine TLA+ modules and 16 TLC configurations (9 positive safety/liveness checks + 7 premise-drop negative controls):
  - `LIVENESS-GATE.md` — Complete 16/16 property & control outcome matrix
  - `tlc-logs/*.log` — Recorded TLC2 (`2026.09.17.032053`) verification logs
  - `tla2tools.jar` — Included in `umbra-v0.5.0-artifacts.zip` (omitted in `-lite.tar.gz`; override via `TLA2TOOLS_JAR=/path/to/tla2tools.jar`)
- `clean/` — Phase-0 design review (`clean/review.md`, findings F-1–F-24) and archived v0.2.1 protocol specifications (`clean/suite/*.md`, annotated with v0.5.0 supersession headers).
- `CHANGELOG.md` — Full v0.1 → v0.5.0 audit and mathematical repair log.

## Quick Start

Requirements:
- **Simulations (~25 s):** Python 3.9+ (standard library only; zero `pip` packages).
- **TLA+ Model Checking (~3 min):** Java 11+ (`java` on `PATH`) and `formal/tla2tools.jar` (bundled in `.zip`, or set `TLA2TOOLS_JAR`).

```sh
# Run both simulation suites and all 16 TLC model checks:
./run_all.sh

# Or run only the Python simulation suites (~25 s):
./run_all.sh --sims-only
```
"""


RUN_ALL_SH = """#!/usr/bin/env sh
# End-to-end verification runner for Umbra Temporal-Integrity Suite (v0.5.0)
set -eu

ROOT_DIR="$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)"
SIMS_ONLY=0
if [ "${1:-}" = "--sims-only" ]; then
  SIMS_ONLY=1
fi

PYTHON_BIN="${PYTHON:-python3}"
JAVA_BIN="${JAVA:-java}"
TLA_JAR="${TLA2TOOLS_JAR:-$ROOT_DIR/formal/tla2tools.jar}"

echo "================================================================"
echo " Umbra v0.5.0 Reproducibility Suite"
echo "================================================================"
echo "[1/2] Running deterministic Python simulations (seed 20260920)..."

(cd "$ROOT_DIR/sim" && "$PYTHON_BIN" umbra_sim.py)
(cd "$ROOT_DIR/sim" && "$PYTHON_BIN" umbra_sim_pinned.py)
(cd "$ROOT_DIR/sim" && "$PYTHON_BIN" umbra_sim_v05.py)

echo "  -> All 3 Python simulation suites completed cleanly."

if [ "$SIMS_ONLY" -eq 1 ]; then
  echo "[2/2] Skipping TLC checks (--sims-only)."
  exit 0
fi

echo ""
echo "[2/2] Running 16 TLA+ / TLC configurations (9 positive + 7 negative controls)..."

if ! command -v "$JAVA_BIN" >/dev/null 2>&1; then
  echo "SKIP: '$JAVA_BIN' not found on PATH. Install Java 11+ to run TLC checks." >&2
  exit 1
fi

if [ ! -f "$TLA_JAR" ]; then
  echo "SKIP: tla2tools.jar not found at $TLA_JAR" >&2
  echo "Download from https://github.com/tlaplus/tlaplus/releases and set TLA2TOOLS_JAR=/path/to/tla2tools.jar" >&2
  exit 1
fi

TMP_LOG="$(mktemp "${TMPDIR:-/tmp}/umbra-tlc.XXXXXX")"
cleanup() {
  rm -f "$TMP_LOG"
  rm -rf "$ROOT_DIR/formal/states" "$ROOT_DIR"/formal/*_TTrace_* "$ROOT_DIR/formal/Trace.dump"
}
trap cleanup EXIT

run_positive() {
  mod="$1"
  cfg="$2"
  printf "  [PASS-CHECK] %-16s (%-22s) ... " "$mod" "$cfg"
  if (cd "$ROOT_DIR/formal" && "$JAVA_BIN" -XX:+UseParallelGC -cp "$TLA_JAR" tlc2.TLC -cleanup -workers auto -config "$cfg" "$mod" >"$TMP_LOG" 2>&1); then
    if grep -q "No error has been found" "$TMP_LOG"; then
      echo "PASS"
      return 0
    fi
  fi
  echo "FAIL"
  cat "$TMP_LOG" >&2
  exit 1
}

run_control() {
  mod="$1"
  cfg="$2"
  printf "  [CTRL-CHECK] %-16s (%-22s) ... " "$mod" "$cfg"
  set +e
  (cd "$ROOT_DIR/formal" && "$JAVA_BIN" -XX:+UseParallelGC -cp "$TLA_JAR" tlc2.TLC -cleanup -workers 1 -config "$cfg" "$mod" >"$TMP_LOG" 2>&1)
  rc=$?
  set -e
  if [ "$rc" -ne 0 ] && grep -Eq "Error: (Invariant|Temporal propert)" "$TMP_LOG"; then
    echo "EXPECTED VIOLATION (rc=$rc)"
    rm -f "$ROOT_DIR"/formal/*_TTrace_* "$ROOT_DIR/formal/Trace.dump"
    return 0
  fi
  echo "UNEXPECTED OUTCOME (rc=$rc)"
  cat "$TMP_LOG" >&2
  exit 1
}

# 9 Positive Specifications
run_positive MSTF.tla      MSTF.cfg
run_positive MSTF_HOLD.tla MSTF_HOLD.cfg
run_positive WTP.tla       WTP.cfg
run_positive WTP_LIVE.tla  WTP_LIVE.cfg
run_positive DQP.tla       DQP.cfg
run_positive DQP_LIVE.tla  DQP_LIVE.cfg
run_positive DQP_V05.tla   DQP_V05.cfg
run_positive CHT.tla       CHT.cfg
run_positive CHT_CERT.tla  CHT_CERT.cfg

# 7 Premise-Drop / Regression Negative Controls
run_control MSTF.tla       MSTF-CLAIMTRACE.cfg
run_control MSTF_HOLD.tla  MSTF_HOLD_CTRL.cfg
run_control WTP_LIVE.tla   WTP_LIVE_CTRL.cfg
run_control DQP_LIVE.tla   DQP_LIVE_CTRL.cfg
run_control DQP_V05.tla    DQP_V05_CTRL.cfg
run_control CHT_V02.tla    CHT_V02.cfg
run_control CHT_CERT.tla   CHT_CERT_CTRL.cfg

echo ""
echo "================================================================"
echo " ALL CHECKS VERIFIED: 3/3 Sim Suites + 16/16 TLC Configurations"
echo "================================================================"
"""


def check_ascii_tex(tex_path: Path) -> None:
    data = tex_path.read_bytes()
    non_ascii = [b for b in data if b > 127]
    if non_ascii:
        raise ValueError(f"{tex_path} contains {len(non_ascii)} non-ASCII bytes; arXiv expects pure ASCII/UTF-8 clean source.")


def collect_artifact_files(include_jar: bool) -> list[tuple[str, bytes, int]]:
    """Return sorted list of (arcname_without_prefix, content_bytes, unix_mode)."""
    entries: list[tuple[str, bytes, int]] = [
        ("README-ARTIFACTS.md", README_ARTIFACTS.encode("utf-8"), 0o644),
        ("run_all.sh", RUN_ALL_SH.encode("utf-8"), 0o755),
    ]

    rel_paths: list[str] = [
        "CHANGELOG.md",
        "paper/main.tex",
        "paper/main.pdf",
        "paper/README.md",
        "sim/umbra_sim.py",
        "sim/umbra_sim_pinned.py",
        "sim/umbra_sim_v05.py",
        "sim/SIM-REPORT.md",
        "sim/SIM-REPORT-PINNED.md",
        "sim/SIM-REPORT-V05.md",
        "clean/README.md",
        "clean/review.md",
        "clean/suite/umbra-temporal-suite.md",
        "clean/suite/rfc-mstf-006.md",
        "clean/suite/rfc-wtp-005.md",
        "clean/suite/rfc-dqp-007.md",
        "clean/suite/rfc-cht-008.md",
        "clean/suite/rfc-creb-002.md",
        "formal/LIVENESS-GATE.md",
    ]

    formal_dir = REPO_ROOT / "formal"
    for p in sorted(formal_dir.glob("*.tla")):
        if "_TTrace_" not in p.name:
            rel_paths.append(f"formal/{p.name}")
    for p in sorted(formal_dir.glob("*.cfg")):
        rel_paths.append(f"formal/{p.name}")
    for p in sorted((formal_dir / "tlc-logs").glob("*.log")):
        rel_paths.append(f"formal/tlc-logs/{p.name}")

    if include_jar:
        jar_path = formal_dir / "tla2tools.jar"
        if not jar_path.exists():
            raise FileNotFoundError(f"Missing {jar_path}")
        rel_paths.append("formal/tla2tools.jar")

    for rel in sorted(set(rel_paths)):
        full = REPO_ROOT / rel
        if not full.exists():
            raise FileNotFoundError(f"Required artifact file missing: {full}")
        mode = 0o755 if rel.endswith(".py") else 0o644
        entries.append((rel, full.read_bytes(), mode))

    entries.sort(key=lambda item: item[0])
    return entries


def write_deterministic_targz(out_path: Path, items: list[tuple[str, bytes, int]]) -> None:
    raw_tar = io.BytesIO()
    with tarfile.open(fileobj=raw_tar, mode="w", format=tarfile.PAX_FORMAT) as tf:
        for arcname, payload, mode in items:
            ti = tarfile.TarInfo(name=arcname)
            ti.size = len(payload)
            ti.mtime = FIXED_MTIME
            ti.mode = mode
            ti.uid = 0
            ti.gid = 0
            ti.uname = "root"
            ti.gname = "root"
            tf.addfile(ti, io.BytesIO(payload))
    with out_path.open("wb") as raw_out:
        with gzip.GzipFile(filename="", mode="wb", fileobj=raw_out, compresslevel=9, mtime=FIXED_MTIME) as gz:
            gz.write(raw_tar.getvalue())


def write_deterministic_zip(out_path: Path, items: list[tuple[str, bytes, int]]) -> None:
    with zipfile.ZipFile(out_path, mode="w", compression=zipfile.ZIP_DEFLATED, compresslevel=9) as zf:
        for arcname, payload, mode in items:
            zi = zipfile.ZipInfo(filename=arcname, date_time=FIXED_ZIP_DT)
            zi.compress_type = zipfile.ZIP_DEFLATED
            zi.create_system = 3  # Unix
            zi.external_attr = (0o100000 | mode) << 16
            zf.writestr(zi, payload)


def sha256_hex(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def main() -> None:
    SUBMISSION_DIR.mkdir(parents=True, exist_ok=True)

    main_tex = REPO_ROOT / "paper" / "main.tex"
    main_pdf = REPO_ROOT / "paper" / "main.pdf"
    check_ascii_tex(main_tex)

    # 1. IACR ePrint PDF
    eprint_pdf = SUBMISSION_DIR / f"umbra-{VERSION}-eprint.pdf"
    shutil.copyfile(main_pdf, eprint_pdf)

    # 2. arXiv LaTeX source bundle (flat main.tex)
    arxiv_tar = SUBMISSION_DIR / f"umbra-{VERSION}-arxiv-src.tar.gz"
    write_deterministic_targz(
        arxiv_tar,
        [("main.tex", main_tex.read_bytes(), 0o644)],
    )

    # 3. Full IACR ePrint auxiliary material ZIP (includes tla2tools.jar)
    full_items = [(f"{PREFIX}/{rel}", data, mode) for rel, data, mode in collect_artifact_files(include_jar=True)]
    artifacts_zip = SUBMISSION_DIR / f"{PREFIX}.zip"
    write_deterministic_zip(artifacts_zip, full_items)

    # 4. Lightweight source-only artifact TAR.GZ (omits tla2tools.jar)
    lite_items = [(f"{PREFIX}/{rel}", data, mode) for rel, data, mode in collect_artifact_files(include_jar=False)]
    artifacts_lite = SUBMISSION_DIR / f"{PREFIX}-lite.tar.gz"
    write_deterministic_targz(artifacts_lite, lite_items)

    outputs = [eprint_pdf, arxiv_tar, artifacts_zip, artifacts_lite]
    sums_lines = [f"{sha256_hex(p)}  {p.name}" for p in outputs]
    sums_path = SUBMISSION_DIR / "SHA256SUMS.txt"
    sums_path.write_text("\n".join(sums_lines) + "\n", encoding="utf-8")

    print("Built deterministic submission bundles in:", SUBMISSION_DIR)
    for p in outputs:
        kb = p.stat().st_size / 1024.0
        print(f"  {p.name:<38s} {kb:8.1f} KB  sha256={sha256_hex(p)[:16]}...")
    print(f"  {sums_path.name:<38s} written.")


if __name__ == "__main__":
    main()
