# PSO Power Allocation in MATLAB

This repository contains a reproducible MATLAB study of particle swarm optimization (PSO) for a simplified ten-user downlink power-allocation model. It grew out of a July 2025 communications-laboratory internship. The code and 30-run validation here were revised and executed after the internship, in November 2026; they are not a copy of the original internship submission.

## Model

Each user is assigned nonnegative power under a total 20 W budget. Users occupy orthogonal, equal-bandwidth resources. The objective is the sum of log2(1 + p_k*g_k/noise) across users. Channel gains are normalized synthetic values; this is not an operational cellular-network model.

## Run

Tested with MATLAB R2020a. From the repository directory, run:

```matlab
results = PSO_power_allocation_revised();
verify_matlab_results;
```

The first command executes 30 seeded PSO runs on one fixed channel and writes PSO_revised_results.mat. The second computes an analytical water-filling reference and writes a text summary and CSV. The optional fmincon comparison is skipped if Optimization Toolbox is unavailable.

## Results and interpretation

Mean objective: 342.3424229455; sample standard deviation: 0.0063072092; best objective: 342.3479064989. Equal allocation and the analytical reference both have objective 342.3479236387 for this fixed channel. All reported allocations satisfy the nonnegativity and total-power checks in the code.

Under these high-SNR assumptions, equal allocation is already near the analytical optimum. These results support feasibility and reproducibility of the revised implementation; they do not show that PSO improves on equal allocation or predicts real-network performance.

## Files

- PSO_power_allocation_revised.m: revised PSO implementation and seeded runs.
- verify_matlab_results.m: analytical reference and result export.
- [30_runs.csv](30_runs.csv): archived 30-run output with column names.
