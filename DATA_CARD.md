# Dataset Card: Industrial-PLC-Bench v1.0

## Dataset Summary

**Industrial-PLC-Bench** contains 260 IEC 61131-3 Structured Text (`ST`) industrial supervisory control tasks:
- **Core Set (`tasks/main/`)**: 250 verified ST programs covering **101 base manufacturing processes** and **149 behavioral variants** across **92 discrete manufacturing processes** (241 programs) and **9 process-manufacturing processes** (9 programs). Of the 250 programs, 245 follow cyclic control regimes and 5 follow continuous-operation regimes with sustained states.
- **Extended Suite (`tasks/extended/`)**: 10 additional industrial processes disjoint from the 101 base families in `tasks/main/`.

Each task includes natural-language process requirements, an executable JSON control contract (`contract.json`), a verified IEC 61131-3 ST reference implementation (`reference.st`), compressed multi-scan test vectors (`vectors.txt.gz`), a Lean-verified finite-state temporal model (`model.smv`), and structural metadata (`metadata.json`).

## Origin and Scope

- **Engineering Simulation**: Every controller is modeled from publicly documented industrial automation, CNC, material-handling, and process-equipment operating manuals (cited in `contract.json -> provenance.sources`). No proprietary factory source code or plant telemetry is included.
- **Language Convention**: ST identifiers, data types (`BOOL`, `DINT`, `REAL`), JSON keys, and contract expressions are in English. Process titles (`title`) and narrative specifications (`requirements`, `public_spec.md`) use Chinese industrial automation terminology alongside English port names.
- **Verification Criteria**: Every reference implementation compiles under MATIEC (`iec2c`), passes all functional scan-cycle simulation scenarios bit-for-bit (including IEEE-754 binary32 special values and 32-bit signed integer wrap-around), and satisfies formal trace-equivalence, safety-invariant, and CTL temporal checks.

## Benchmark Splits

- `splits/nl_33.json` (`NL-33`): 33 natural-language specification tasks (1,209 scenarios, 464,238 scan cycles); each task directory includes `public_spec.md`.
- `splits/contract40_pool.json`: 40 single-per-process tasks (32 discrete, 8 process manufacturing) sampled via deterministic SHA-256 hash ordering.
- `splits/core_21.json` (`Core-21`): 21 tasks from `contract40_pool.json` (19 discrete, 2 cyclic process) forming the main contract-guided verification suite.
- `splits/ext_10.json` (`Ext-10`): 10 additional processes under `tasks/extended/` outside the 101 base families; these tasks were inspected while refining variable matching and invariant inference.
- `splits/heldout_10.json` (`Heldout-10`): 10 post-freeze held-out discrete families selected from the 60 remaining discrete core families outside `contract40_pool.json`.
- `splits/upgrade_15.json` (`Upgrade-15`): 15 cross-variant parent-to-child industrial upgrade tasks within `tasks/main/`.

## Intended Use and Limitations

- **Intended Use**: Evaluating PLC ST code generation, verified in-place repair and upgrade, contract-to-ST compilation, IEC 61131-3 static verification, and temporal model checking.
- **Limitations**: Actuators, interlocks, and timeouts reflect documented equipment specifications instead of hardware-in-the-loop commissioning (`physical_hardware_validated: false`). Reference implementations are intended for offline research evaluation and must not be deployed to safety-critical plant equipment without standard safety certification (such as IEC 61508 or ISO 13849).

## Authors

Developed by **Nan Zhou**, **Peng Tang**, **Xiaojun Liang**, and **Weihua Gui** (Pengcheng Laboratory; School of Automation, Central South University).
