# Industrial-PLC-Bench

An open-source benchmark of **260 IEC 61131-3 Structured Text (`ST`)** industrial supervisory control tasks (**250 core tasks** across **101 base manufacturing processes** and **10 extended processes**), developed by **Nan Zhou, Peng Tang, Xiaojun Liang, and Weihua Gui**.

Each task provides natural-language process requirements, an executable JSON control contract (`contract.json`), a verified IEC 61131-3 ST reference implementation (`reference.st`), compressed multi-scan functional test vectors (`vectors.txt.gz`), and a bounded finite-state temporal model (`model.smv`) for NuSMV CTL model checking.

## Overview

Industrial PLC control programs coordinate multi-actuator interlocks, multi-phase state machines, prioritized fault handlers, watchdog timers, retained counters, and IEEE-754 floating-point sensor checks across thousands of scan cycles. `Industrial-PLC-Bench` is organized around four properties:

1. **Process-Family Grouping**: Every behavioral variant is linked to its base process family (`root_family`), supporting stratified single-per-process sampling (`splits/contract40_pool.json`, `splits/core_21.json`), post-freeze held-out evaluation (`splits/heldout_10.json`), and cross-variant upgrade testing (`splits/upgrade_15.json`).
2. **Discrete and Process Manufacturing**: The 250-task core set covers **92 discrete manufacturing processes** (241 tasks: assembly, CNC machining, material handling, fastening, inspection, packaging, welding) and **9 process-manufacturing processes** (9 tasks: filtration, neutralization, dosing, metallurgy, cooling regulation), spanning 245 cyclic tasks and 5 continuous-operation tasks.
3. **Behavioral Variants**: The 149 variants in the core set modify control sequences, sensor checks, fault handling, or operating recipes.
4. **Functional and Formal Verification**: Every reference ST program compiles under MATIEC (`iec2c`), matches multi-scan `DINT`/`REAL` execution vectors bit-for-bit, and satisfies Lean trace-equivalence, safety-invariant, and NuSMV CTL properties.

## Benchmark Statistics

### Core Set (`tasks/main/`: 250 Programs, 101 Base Processes, 149 Variants)

| Metric | Minimum | Median | Maximum |
| :--- | :---: | :---: | :---: |
| Non-comment lines (LOC) | 192 | 433.0 | 922 |
| Declared control states | 6 | 18.0 | 41 |
| Declared state transitions | 10 | 37.0 | 90 |
| Retained process latches | 0 | 7.0 | 31 |
| Input scalars (all / `REAL`) | 12 / 0 | 38.0 / 4.0 | 96 / 21 |
| Output scalars | 12 | 24.0 | 35 |
| Global fault guards | 10 | 34.0 | 64 |

- **Verification Assets (250 Core Tasks)**: **17,358** functional test scenarios, **2,269,337** scan cycles, **29,981** Lean proof obligations, and **5,879** CTL temporal checks.
- **Domain and Regime Counts**: 241 discrete tasks (92 base processes) and 9 process-manufacturing tasks (9 base processes); 245 cyclic and 5 continuous-operation tasks.

### Evaluation Splits (`splits/`)

| Split File | Count | Paper Name | Description |
| :--- | :---: | :---: | :--- |
| `splits/nl_33.json` | 33 | `NL-33` | Natural-language specification subset (1,209 scenarios, 464,238 scans; `public_spec.md` included per task). |
| `splits/contract40_pool.json` | 40 | 40-task sample | Stratified single-per-process pool (32 discrete, 8 process manufacturing). |
| `splits/core_21.json` | 21 | `Core-21` | Core formal synthesis suite from `contract40_pool` (19 discrete, 2 cyclic process). |
| `splits/ext_10.json` | 10 | `Ext-10` | Extended manufacturing processes (`tasks/extended/`) outside the 101 base families (inspected during verifier refinement). |
| `splits/heldout_10.json` | 10 | `Heldout-10` | Post-freeze held-out discrete families sampled from the 60 remaining discrete core families outside `contract40_pool`. |
| `splits/upgrade_15.json` | 15 | `Upgrade-15` | Cross-variant parent-to-child industrial upgrade pairs within `tasks/main/`. |

## Repository Structure

```text
.
├── README.md
├── DATA_CARD.md
├── LICENSE
├── CITATION.cff
├── CITATION.bib
├── metadata/
│   ├── benchmark_index.json     # Index of all 260 tasks (metrics, splits, SHA-256 digests)
│   ├── benchmark_index.csv      # Tabular summary of all 260 tasks
│   └── summary.json             # Aggregate corpus statistics
├── splits/
│   ├── nl_33.json
│   ├── contract40_pool.json
│   ├── core_21.json
│   ├── ext_10.json
│   ├── heldout_10.json
│   └── upgrade_15.json
├── scripts/
│   ├── validate_benchmark.py    # Integrity, SHA-256, split consistency, and statistics validator
│   └── evaluate_st.py           # MATIEC + GCC scan-replay and NuSMV CTL evaluator
└── tasks/
    ├── main/<task_id>/          # 250 core benchmark tasks
    │   ├── contract.json        # Executable control contract, requirements, and source metadata
    │   ├── reference.st         # Verified IEC 61131-3 Structured Text controller
    │   ├── vectors.txt.gz       # Gzip-compressed multi-scan input test vectors
    │   ├── model.smv            # Lean-verified bounded NuSMV CTL model
    │   ├── metadata.json        # Domain, regime, structural metrics, splits, and checksums
    │   └── public_spec.md       # Included for the 33 tasks in splits/nl_33.json
    └── extended/<task_id>/      # 10 extended industrial processes (Ext-10)
        ├── contract.json
        ├── reference.st
        ├── vectors.txt.gz
        ├── model.smv
        └── metadata.json
```

## Task Format

### `contract.json`
Defines the supervisory control contract for `FUNCTION_BLOCK DUT`:
- `title`, `family`, `root_family`, `requirements`: Process title, family identifier, and engineering requirement summary.
- `inputs` and `outputs`: Interface port names and IEC 61131-3 scalar types (`BOOL`, `DINT`, `REAL`).
- `industrial_contract`: Executable state-machine specification (`recipe`, `initial_latches`, `global_faults`, `states`, `output_expressions`, `reset_guard`, `recovery`, `invariants`, `numeric_semantics`).
- `provenance`: Simulation classification (`physical_hardware_validated: false`), public technical documentation links, and engineering assumptions.

### `vectors.txt.gz`
Each decompressed line represents one PLC scan cycle with space-delimited fields:
```text
<reset_flag:0|1> <dt_ms:int> <in_1:hex32> <in_2:hex32> ... <in_N:hex32>
```
- `<reset_flag>`: `1` initializes a new scenario (`DUT_init__(&data, 0)` and resets elapsed simulation time); `0` advances the current state.
- `<dt_ms>`: Scan period in milliseconds assigned to `__CURRENT_TIME` and `CycleMs`.
- `<in_k>`: 32-bit hexadecimal bit pattern (`%08x`) ordered by `contract.json -> inputs` (`00000000`/`00000001` for `BOOL`, two's-complement 32-bit for `DINT`, and IEEE-754 `binary32` for `REAL` including `NaN`, infinities, and signed zero).

## Quick Start

### 1. Validate Benchmark Integrity and Statistics
Requires Python 3.8+ (standard library only):
```bash
python3 scripts/validate_benchmark.py --root .
```

### 2. Evaluate an ST Program Against Reference Execution and CTL Model
Requires `gcc`, MATIEC (`iec2c` and its `lib/C` headers), and optionally `NuSMV`:
```bash
# Self-check a reference program (defaults to <task_dir>/reference.st)
python3 scripts/evaluate_st.py \
  --task tasks/main/loading-303f1f3ae2b9 \
  --iec2c /path/to/iec2c \
  --matiec-lib /path/to/matiec/lib

# Evaluate a candidate ST program and run NuSMV CTL checks on model.smv
python3 scripts/evaluate_st.py \
  --task tasks/main/tapping-cd588ea5e883 \
  --candidate /path/to/candidate.st \
  --iec2c /path/to/iec2c \
  --matiec-lib /path/to/matiec/lib \
  --check-ctl \
  --nusmv /path/to/NuSMV
```
Tool paths can also be set via `IEC2C_BIN`, `MATIEC_LIB`, and `NUSMV_BIN`.

## Citation

If you use `Industrial-PLC-Bench` in your research, please cite:
```bibtex
@article{zhou2026leanplc,
  title   = {LeanPLC: Closed-Loop Formal Verification for PLC Code Generation with Small Language Models},
  author  = {Zhou, Nan and Tang, Peng and Liang, Xiaojun and Gui, Weihua},
  year    = {2026},
  note    = {Industrial-PLC-Bench v1.0},
}
```

## License

Released under the [MIT License](LICENSE) (`Copyright (c) 2026 Nan Zhou, Peng Tang, Xiaojun Liang, and Weihua Gui`).
