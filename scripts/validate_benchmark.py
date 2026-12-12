#!/usr/bin/env python3
"""Validate integrity, SHA-256 digests, split consistency, and summary statistics
for Industrial-PLC-Bench v1.0 using Python's standard library only.
"""

from __future__ import annotations

import argparse
import csv
import gzip
import hashlib
import json
import pathlib
import statistics
import sys
from collections import Counter


REQUIRED_TASK_FILES = (
    "contract.json",
    "reference.st",
    "vectors.txt.gz",
    "model.smv",
    "metadata.json",
)


def sha256_file(path: pathlib.Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as fh:
        for chunk in iter(lambda: fh.read(65536), b""):
            h.update(chunk)
    return h.hexdigest()


def min_med_max(values: list[int | float]) -> dict[str, int | float]:
    return {
        "min": min(values),
        "median": float(statistics.median(values)),
        "max": max(values),
    }


def validate_task_dir(task_dir: pathlib.Path, expect_public_spec: bool) -> dict:
    for fname in REQUIRED_TASK_FILES:
        fpath = task_dir / fname
        if not fpath.is_file() or fpath.stat().st_size == 0:
            raise ValueError(f"{task_dir}: missing or empty {fname}")

    pub_path = task_dir / "public_spec.md"
    if expect_public_spec and (not pub_path.is_file() or pub_path.stat().st_size == 0):
        raise ValueError(f"{task_dir}: expected public_spec.md for NL-33 split")

    contract = json.loads((task_dir / "contract.json").read_text(encoding="utf-8"))
    for key in ("id", "title", "family", "requirements", "inputs", "outputs", "industrial_contract"):
        if key not in contract:
            raise ValueError(f"{task_dir}/contract.json: missing key {key!r}")

    meta = json.loads((task_dir / "metadata.json").read_text(encoding="utf-8"))
    checksums = meta.get("sha256", {})
    for fname in REQUIRED_TASK_FILES:
        if fname == "metadata.json":
            continue
        actual = sha256_file(task_dir / fname)
        expected = checksums.get(fname)
        if expected != actual:
            raise ValueError(f"{task_dir}/{fname}: sha256 mismatch ({actual} != {expected})")
    if expect_public_spec:
        actual_pub = sha256_file(pub_path)
        expected_pub = checksums.get("public_spec.md")
        if expected_pub != actual_pub:
            raise ValueError(f"{task_dir}/public_spec.md: sha256 mismatch ({actual_pub} != {expected_pub})")

    n_inputs = len(contract["inputs"])
    with gzip.open(task_dir / "vectors.txt.gz", "rt", encoding="utf-8") as gz:
        first_line = gz.readline().strip()
    if not first_line:
        raise ValueError(f"{task_dir}/vectors.txt.gz: empty test vector stream")
    tokens = first_line.split()
    if len(tokens) != 2 + n_inputs:
        raise ValueError(
            f"{task_dir}/vectors.txt.gz: first row has {len(tokens)} tokens, expected {2 + n_inputs}"
        )

    return meta


def main() -> int:
    parser = argparse.ArgumentParser(description="Validate Industrial-PLC-Bench integrity and statistics.")
    parser.add_argument("--root", type=pathlib.Path, default=pathlib.Path(__file__).resolve().parents[1])
    parser.add_argument("--json", action="store_true", help="Print full verification summary as JSON.")
    args = parser.parse_args()

    root = args.root.resolve()
    index_path = root / "metadata" / "benchmark_index.json"
    csv_path = root / "metadata" / "benchmark_index.csv"
    summary_path = root / "metadata" / "summary.json"
    if not (index_path.is_file() and csv_path.is_file() and summary_path.is_file()):
        print(f"ERROR: missing metadata files under {root / 'metadata'}", file=sys.stderr)
        return 1

    index = json.loads(index_path.read_text(encoding="utf-8"))
    summary = json.loads(summary_path.read_text(encoding="utf-8"))

    split_names = ("nl_33", "contract40_pool", "core_21", "ext_10", "heldout_10", "upgrade_15")
    splits = {}
    for split_name in split_names:
        sp = root / "splits" / f"{split_name}.json"
        if not sp.is_file():
            print(f"ERROR: missing split file {sp}", file=sys.stderr)
            return 1
        splits[split_name] = json.loads(sp.read_text(encoding="utf-8"))

    nl33_ids = {t["id"] for t in splits["nl_33"]["tasks"]}
    c40_ids = {t["id"] for t in splits["contract40_pool"]["tasks"]}
    c21_ids = {t["id"] for t in splits["core_21"]["tasks"]}
    ext10_ids = {t["id"] for t in splits["ext_10"]["tasks"]}
    ho10_ids = {t["id"] for t in splits["heldout_10"]["tasks"]}
    upg_pairs = splits["upgrade_15"]["pairs"]

    main_entries = [t for t in index["tasks"] if t["cohort"] == "main"]
    ext_entries = [t for t in index["tasks"] if t["cohort"] == "extended"]
    if len(main_entries) != 250 or len(ext_entries) != 10:
        print(f"ERROR: expected 250 main + 10 extended tasks, got {len(main_entries)} + {len(ext_entries)}", file=sys.stderr)
        return 1

    main_id_set = {t["id"] for t in main_entries}
    ext_id_set = {t["id"] for t in ext_entries}
    assert nl33_ids.issubset(main_id_set), "nl_33 IDs not subset of main"
    assert c40_ids.issubset(main_id_set), "contract40_pool IDs not subset of main"
    assert c21_ids.issubset(c40_ids), "core_21 IDs not subset of contract40_pool"
    assert ho10_ids.issubset(main_id_set), "heldout_10 IDs not subset of main"
    assert ho10_ids.isdisjoint(c40_ids), "heldout_10 overlaps contract40_pool"
    assert ext10_ids == ext_id_set, "ext_10 split mismatch with extended tasks"
    assert len(nl33_ids) == 33 and len(c40_ids) == 40 and len(c21_ids) == 21
    assert len(ext10_ids) == 10 and len(ho10_ids) == 10 and len(upg_pairs) == 15

    for pair in upg_pairs:
        assert pair["parent_id"] in main_id_set, f"upgrade_15 parent missing: {pair['parent_id']}"
        assert pair["child_id"] in main_id_set, f"upgrade_15 child missing: {pair['child_id']}"

    main_roots = {t["root_family"] for t in main_entries}
    ext_roots = {t["root_family"] for t in ext_entries}
    assert main_roots.isdisjoint(ext_roots), "Root family overlap between main and extended"
    c40_roots = {t["root_family"] for t in splits["contract40_pool"]["tasks"]}
    ho10_roots = {t["root_family"] for t in splits["heldout_10"]["tasks"]}
    assert ho10_roots.isdisjoint(c40_roots), "Heldout-10 root family overlap with contract40_pool"

    all_metas = []
    for entry in index["tasks"]:
        task_dir = root / entry["task_dir"]
        meta = validate_task_dir(task_dir, expect_public_spec=(entry["id"] in nl33_ids))
        all_metas.append(meta)

    with csv_path.open("r", encoding="utf-8") as fh:
        csv_rows = list(csv.DictReader(fh))
    assert len(csv_rows) == 260, f"CSV row count {len(csv_rows)} != 260"

    main_metas = [m for m in all_metas if m["cohort"] == "main"]
    domain_counts = Counter(m["domain"] for m in main_metas)
    regime_counts = Counter(m["regime"] for m in main_metas)
    root_domain = {}
    for m in main_metas:
        root_domain.setdefault(m["root_family"], m["domain"])
    root_domain_counts = Counter(root_domain.values())

    stats = {
        "loc": min_med_max([m["metrics"]["loc_noncomment"] for m in main_metas]),
        "declared_states": min_med_max([m["metrics"]["declared_states"] for m in main_metas]),
        "declared_transitions": min_med_max([m["metrics"]["declared_transitions"] for m in main_metas]),
        "retained_process_latches": min_med_max([m["metrics"]["retained_process_latches"] for m in main_metas]),
        "input_scalars": min_med_max([m["metrics"]["input_scalars"] for m in main_metas]),
        "real_inputs": min_med_max([m["metrics"]["real_inputs"] for m in main_metas]),
        "output_scalars": min_med_max([m["metrics"]["output_scalars"] for m in main_metas]),
        "global_fault_guards": min_med_max([m["metrics"]["global_fault_guards"] for m in main_metas]),
    }

    report = {
        "valid": True,
        "main_tasks": len(main_metas),
        "root_families": len(main_roots),
        "substantive_variants": sum(1 for m in main_metas if m["is_variant"]),
        "extended_tasks": len(ext_entries),
        "domains": dict(domain_counts),
        "root_domains": dict(root_domain_counts),
        "regimes": dict(regime_counts),
        "totals": {
            "scenarios": sum(m["verification_counts"]["functional_scenarios"] for m in main_metas),
            "scans": sum(m["verification_counts"]["functional_scans"] for m in main_metas),
            "lean_checks": sum(
                m["verification_counts"]["lean_trace_theorems"]
                + m["verification_counts"]["lean_safety_theorems"]
                + m["verification_counts"]["lean_projection_theorems"]
                + m["verification_counts"].get("lean_persistence_theorems", 0)
                for m in main_metas
            ),
            "ctl_checks": sum(m["verification_counts"]["ctl_properties"] for m in main_metas),
        },
        "structural_stats": stats,
        "splits": {
            "nl_33": len(nl33_ids),
            "contract40_pool": len(c40_ids),
            "core_21": len(c21_ids),
            "ext_10": len(ext10_ids),
            "heldout_10": len(ho10_ids),
            "upgrade_15": len(upg_pairs),
        },
    }

    assert report["structural_stats"] == summary["main_benchmark"]["structural_stats"], "Summary stats mismatch"
    assert report["totals"] == summary["main_benchmark"]["verification_assets"], "Summary asset totals mismatch"

    if args.json:
        print(json.dumps(report, indent=2))
    else:
        print(f"Industrial-PLC-Bench validated successfully: {report['main_tasks']} core + {report['extended_tasks']} extended tasks")
        print(f"  Root processes: {report['root_families']} ({report['root_domains']}), Variants: {report['substantive_variants']}")
        print(f"  Regimes: {report['regimes']}")
        print(f"  Assets (core 250): {report['totals']}")
        print(f"  Splits: {report['splits']}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
