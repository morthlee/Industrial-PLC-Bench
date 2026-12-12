#!/usr/bin/env python3
"""Compile and evaluate an IEC 61131-3 ST program against an Industrial-PLC-Bench task.

Performs:
1. MATIEC (iec2c) compilation of the candidate ST program and benchmark reference ST.
2. Deterministic GCC scan-cycle harness execution over vectors.txt.gz with IEEE-754 RNE
   and wrapping 32-bit DINT semantics, comparing outputs bit-for-bit against reference.st.
3. Optional NuSMV CTL model checking on the task's Lean-verified model.smv (--check-ctl).
"""

from __future__ import annotations

import argparse
import gzip
import json
import os
import pathlib
import re
import shutil
import subprocess
import sys
import tempfile


GCC_FLAGS = [
    "-std=gnu11",
    "-O0",
    "-fwrapv",
    "-fno-fast-math",
    "-ffp-contract=off",
    "-frounding-math",
]


def run_cmd(args: list[str], cwd: pathlib.Path, timeout: int = 120) -> str:
    proc = subprocess.run(args, cwd=cwd, capture_output=True, text=True, timeout=timeout)
    if proc.returncode != 0:
        tail = (proc.stdout + "\n" + proc.stderr).strip()[-4000:]
        raise RuntimeError(f"Command {' '.join(args[:2])} failed (rc={proc.returncode}): {tail}")
    return proc.stdout


def build_harness_c(inputs: dict[str, str], outputs: dict[str, str], vectors_filename: str) -> str:
    lines = [
        "#include <stdio.h>",
        "#include <stdint.h>",
        "#include <string.h>",
        "#include <fenv.h>",
        '#include "iec_std_lib.h"',
        '#include "accessor.h"',
        "TIME __CURRENT_TIME;",
        "BOOL __DEBUG = 0;",
        '#include "POUS.h"',
        '#include "POUS.c"',
        '_Static_assert(sizeof(REAL) == 4 && sizeof(DINT) == 4, "scalar width");',
        "int main(void) {",
        "  DUT_data__ data = {0};",
        f'  FILE *f = fopen("{vectors_filename}", "r");',
        "  if (!f) return 2;",
        "  int reset, dt; uint64_t elapsed = 0; uint32_t w;",
        "  fesetround(FE_TONEAREST);",
        '  while (fscanf(f, "%d %d", &reset, &dt) == 2) {',
        "    if (reset) { DUT_init__(&data, 0); elapsed = 0; }",
        "    elapsed += (unsigned)dt;",
        "    __CURRENT_TIME.tv_sec = elapsed / 1000;",
        "    __CURRENT_TIME.tv_nsec = (elapsed % 1000) * 1000000;",
    ]
    for name, kind in inputs.items():
        lines.append('    if (fscanf(f, "%x", &w) != 1) return 3;')
        if kind == "BOOL":
            lines.append(f"    __SET_VAR(data.,{name.upper()},,(BOOL)(w != 0));")
        else:
            lines.append(f"    {{ {kind} x; memcpy(&x, &w, 4); __SET_VAR(data.,{name.upper()},,x); }}")
    lines.append("    DUT_body__(&data);")
    for name, kind in outputs.items():
        if kind == "BOOL":
            lines.append(f"    w = (uint32_t)__GET_VAR(data.{name.upper()});")
        else:
            lines.append(f"    {{ {kind} x = __GET_VAR(data.{name.upper()}); memcpy(&w, &x, 4); }}")
        lines.append('    printf("%08x ", w);')
    lines.extend([
        '    puts("");',
        "  }",
        "  fclose(f);",
        "  return 0;",
        "}",
    ])
    return "\n".join(lines) + "\n"


def compile_and_replay(
    st_path: pathlib.Path,
    contract: dict,
    vectors_path: pathlib.Path,
    iec2c_bin: str,
    matiec_lib: str,
    workdir: pathlib.Path,
) -> list[str]:
    workdir.mkdir(parents=True, exist_ok=True)
    gen_dir = workdir / "generated"
    gen_dir.mkdir(exist_ok=True)
    local_st = workdir / "program.st"
    shutil.copy2(st_path, local_st)
    shutil.copy2(vectors_path, workdir / "vectors.txt")

    run_cmd([iec2c_bin, "-I", matiec_lib, "-T", str(gen_dir), str(local_st)], cwd=workdir)
    harness_src = build_harness_c(contract["inputs"], contract["outputs"], "vectors.txt")
    (workdir / "harness.c").write_text(harness_src, encoding="utf-8")

    matiec_c_inc = str(pathlib.Path(matiec_lib) / "C")
    run_cmd(
        ["gcc", *GCC_FLAGS, "-I", matiec_c_inc, "-I", str(gen_dir), "harness.c", "-lm", "-o", "scan-test"],
        cwd=workdir,
    )
    return run_cmd([str(workdir / "scan-test")], cwd=workdir, timeout=180).splitlines()


def is_nan_u32(val: int) -> bool:
    return (val & 0x7FFFFFFF) > 0x7F800000


def run_nusmv(smv_path: pathlib.Path, nusmv_bin: str) -> tuple[bool, int, list[str]]:
    proc = subprocess.run(
        [nusmv_bin, "-coi", "-df", "-dynamic", str(smv_path)],
        capture_output=True,
        text=True,
        timeout=180,
    )
    if proc.returncode != 0:
        raise RuntimeError(f"NuSMV failed (rc={proc.returncode}): {(proc.stdout + proc.stderr)[-2000:]}")
    specs = re.findall(r"^-- specification .*? is (true|false)$", proc.stdout, flags=re.M)
    false_lines = [line for line in proc.stdout.splitlines() if line.startswith("-- specification") and line.endswith("is false")]
    return bool(specs) and not false_lines, len(specs), false_lines


def main() -> int:
    parser = argparse.ArgumentParser(description="Compile and verify an ST file against an Industrial-PLC-Bench task.")
    parser.add_argument("--task", type=pathlib.Path, required=True, help="Path to a task directory.")
    parser.add_argument("--candidate", type=pathlib.Path, default=None, help="Candidate ST file (defaults to task/reference.st).")
    parser.add_argument("--iec2c", default=os.environ.get("IEC2C_BIN", "iec2c"), help="Path to MATIEC iec2c compiler.")
    parser.add_argument("--matiec-lib", default=os.environ.get("MATIEC_LIB", "/opt/matiec/lib"), help="Path to MATIEC lib directory containing C/.")
    parser.add_argument("--check-ctl", action="store_true", help="Also run NuSMV on model.smv.")
    parser.add_argument("--nusmv", default=os.environ.get("NUSMV_BIN", "NuSMV"), help="Path to NuSMV binary.")
    args = parser.parse_args()

    task_dir = args.task.resolve()
    contract = json.loads((task_dir / "contract.json").read_text(encoding="utf-8"))
    ref_st = task_dir / "reference.st"
    cand_st = (args.candidate or ref_st).resolve()
    vec_gz = task_dir / "vectors.txt.gz"

    with tempfile.TemporaryDirectory(prefix="plc_bench_eval_") as tmp:
        tmp_path = pathlib.Path(tmp)
        vectors_txt = tmp_path / "vectors.txt"
        with gzip.open(vec_gz, "rb") as src, vectors_txt.open("wb") as dst:
            shutil.copyfileobj(src, dst)

        ref_lines = compile_and_replay(ref_st, contract, vectors_txt, args.iec2c, args.matiec_lib, tmp_path / "ref")
        cand_lines = compile_and_replay(cand_st, contract, vectors_txt, args.iec2c, args.matiec_lib, tmp_path / "cand")

    if len(ref_lines) != len(cand_lines):
        print(f"FAIL: scan count mismatch ({len(cand_lines)} != {len(ref_lines)})", file=sys.stderr)
        return 1

    output_names = list(contract["outputs"].keys())
    output_types = contract["outputs"]
    mismatches = []
    for scan_idx, (r_line, c_line) in enumerate(zip(ref_lines, cand_lines)):
        r_words = [int(x, 16) for x in r_line.split()]
        c_words = [int(x, 16) for x in c_line.split()]
        for out_name, rw, cw in zip(output_names, r_words, c_words):
            if rw != cw and not (output_types[out_name] == "REAL" and is_nan_u32(rw) and is_nan_u32(cw)):
                mismatches.append((scan_idx, out_name, f"{cw:08x}", f"{rw:08x}"))
                if len(mismatches) >= 10:
                    break
        if len(mismatches) >= 10:
            break

    result = {
        "task_id": contract["id"],
        "candidate": str(cand_st.name),
        "compiled": True,
        "scans_checked": len(ref_lines),
        "mismatch_count": len(mismatches),
        "mismatches": mismatches,
        "functional_passed": len(mismatches) == 0,
    }

    if args.check_ctl:
        ctl_ok, ctl_count, ctl_failed = run_nusmv(task_dir / "model.smv", args.nusmv)
        result["ctl_checked"] = True
        result["ctl_specs"] = ctl_count
        result["ctl_passed"] = ctl_ok
        result["ctl_failed"] = ctl_failed

    print(json.dumps(result, indent=2))
    passed = result["functional_passed"] and result.get("ctl_passed", True)
    return 0 if passed else 1


if __name__ == "__main__":
    raise SystemExit(main())
