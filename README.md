# Fractional-Order PID Control of a Reaction Wheel Pendulum Using Genetic Algorithm

MATLAB/Simulink sources for a Master's thesis in Automatic Control. This repository preserves the **original uploaded scripts and models**, with documentation of known integration issues. Files have not been executed or validated in MATLAB during this upload.

## Project files

### Conventional PID — repository root
- `GA_PID_Only.m` — GA optimizer (3 variables) and performance indicators.
- `RWP_PID_Only.m` — uploaded PID fitness-function source (function inside: `RWP000001`).
- `GAnonlinearRWP_PID_Only.slx` — PID Simulink diagram.

### Fractional-order PID — `FOPID/`
- `GA_FOPID_Only.m` — 5-variable GA optimizer and metrics.
- `RWP_FOPID_Only.m` — uploaded fractional PID fitness-function source (function inside: `testnonlinearRWP2`).
- `GAnonlinearRWP2_FOPID_Only.slx` — fractional PID Simulink diagram (requires the `fod` controller library).

## Detailed documentation

**[MATLAB & Simulink implementation guide](docs/IMPLEMENTATION_GUIDE.md)** explains file purposes, actual embedded controller parameters, feedback signal flow, IAE fitness criterion, numerical metrics, and reproducibility caveats.

## Key experimentally stored settings

| | PID | Fractional-order PID |
|---|---|---|
| Tuned parameters | Kp, Ki, Kd | Kp, Ki, Kd, lambda, mu |
| GA population | 100 | 100 |
| GA generations | 100 | 100 |
| Fitness | IAE | IAE |
| Input reference | 0.1 rad | 0.1 rad |
| Fractional block approximation | N/A | N=5, frequency range [0.001,1000] |

## Important before running

1. The driver functions call `RWP000001` and `testnonlinearRWP2`, but their original uploaded files have different filenames. Make copies under matching primary function filenames before running.
2. Scripts call `GAnonlinearRWP` and `GAnonlinearRWP2`, while uploaded models have `_PID_Only` / `_FOPID_Only` filename suffixes. Either use consistently renamed working copies or change corresponding model references in both driver and objective scripts.
3. The PID optimizer source has a typo `CrossoverFractio`; check / correct to `CrossoverFraction` in a tested working copy.
4. Ensure parameters `a=78`, `bp=1.08`, `br=198` are visible to Simulink, and verify that `yout.signals.values(:,2)` is the actual pendulum angle.
5. The fractional controller block references the `fod` library. Verify library and MATLAB-version compatibility.
6. No additional overshoot/settling/crossings penalty is implemented in the supplied IAE fitness functions. The reporting scripts compute these metrics after GA.
7. The included GA-FOPID case is already optimized, so it does not constitute a separately validated nonoptimized FOPID baseline.

**Repository is private** unless the owner changes visibility or grants collaborator access. For a thesis citation, use a stable GitHub commit / tagged release once validated.
