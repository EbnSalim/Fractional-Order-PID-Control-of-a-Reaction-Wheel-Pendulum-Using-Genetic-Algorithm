# RWP MATLAB & Simulink — Comprehensive Implementation Guide

Purpose: a reproducibility-oriented explanation of the supplied source codes and the internal blocks of both supplied Simulink models. The original source files are preserved without unverified modifications.

# 1. Project scope and source inventory

This repository currently covers two explicitly supplied optimization experiments: PID with three adjustable parameters and fractional PID (FOPID) with five adjustable parameters, both optimized using a genetic algorithm. It does not yet establish a separate, fixed-parameter nonoptimized FOPID experiment or a complete three-way numerical comparison.

| File | Role / contents |
| --- | --- |
| GA_PID_Only.m | PID GA driver; evaluates PID output and plots response |
| RWP_PID_Only.m | Uploaded PID objective function; internal function is RWP000001 |
| GAnonlinearRWP_PID_Only.slx | PID Simulink plant and feedback loop |
| FOPID/GA_FOPID_Only.m | FOPID GA driver; five variables; performance report |
| FOPID/RWP_FOPID_Only.m | Uploaded FOPID objective function; internal function is testnonlinearRWP2 |
| FOPID/GAnonlinearRWP2_FOPID_Only.slx | Fractional-order PID Simulink plant and feedback loop |

# 2. Physical control objective

The measured output is pendulum angle θ (radians). The source models use a constant reference r = 0.1 rad and a negative-feedback error e(t) = r(t) − y(t). The controllers seek to reduce angle tracking error while stabilizing the reaction-wheel pendulum through the nonlinear plant.

The supplied objective functions use the model constants a = 78, bp = 1.08, br = 198. These constants appear in the Simulink plant as gains −a, −bp, and br. Their underlying physical dimensional derivation and a one-to-one identification with mass/inertia/motor data must be established from the thesis physical model; the available files alone do not substantiate additional physical parameter values.

# 3. Control architecture and Simulink block inspection

Both .slx files were inspected as Simulink XML archives, including block names, stored parameters, and referenced libraries. The following thumbnail images are internal previews embedded in the original models; they are not MATLAB-generated simulation results.

**Figure 1. Embedded preview of the PID Simulink model.**

**Figure 2. Embedded preview of the fractional PID Simulink model.**

## 3.1 Common closed-loop signal flow

Constant (0.1 rad) → error Sum block (reference minus feedback) → controller → Saturation block → Gain (−1) → nonlinear RWP Subsystem → measured pendulum-angle output → feedback to the Sum block. A Mux and Scope display the reference and actual response. The model includes an additional 0.001 Constant branch, extra Scope, and To Workspace logging; its exact role in each branch should be checked against the live diagram signal connections when reproducing the experiment.

Inside the nonlinear subsystem, inputs U and F enter summations and gains; blocks labelled Gain_-bp and Gain_br apply −bp and br. A gain −a and a trigonometric block represent gravity-related nonlinear dependence. Integrator pairs labelled int_theta_d / int_theta and int_thetar_d / int_thetar integrate accelerations to velocities and angles for pendulum and wheel coordinates. Two subsystem Outports are named teta_out and tetar_out1.

## 3.2 PID controller: actual stored parameters

| Property | Stored model value |
| --- | --- |
| Block name | PID Controller |
| Source library | simulink/Continuous/PID Controller |
| Type / form | PID 1dof / Parallel |
| Time domain | Continuous-time |
| Proportional P | kp |
| Integral I | ki |
| Derivative D | kd |
| Derivative-filter coefficient N | 100 |
| Internal integrator and filter initial conditions | 0 |

The continuous PID can be represented conceptually as C_PID(s) = Kp + Ki/s + Kd·s (the actual Simulink PID reference block includes derivative filtering with N=100). In a control report, the real filtered form should be documented instead of treating the derivative as an ideal differentiator.

## 3.3 FOPID controller: actual stored parameters

| Property | Stored model value |
| --- | --- |
| Block name | Fractional PID controller |
| Source library | fod/Fractional PID controller |
| Kp | kp |
| Ki | ki |
| Fractional integral order λ | lam2 |
| Kd | kd |
| Fractional derivative order μ | mu2 |
| Approximation frequency range | [0.001, 1000] rad/s |
| Approximation parameter N | 5 |

The conceptual fractional-order controller is C_FOPID(s) = Kp + Ki/s^λ + Kd·s^μ, where λ and μ are additional optimization variables. The parameters N=5 and [0.001, 1000] are read from the fractional controller reference block. Confirm the precise meaning of N and the approximation realization in the installed “fod” library; describing it as an Oustaloup approximation requires validation of that specific implementation.

Dependency: the FOPID model references a nonbuilt-in library block from “fod”. MATLAB may report an unresolved library block if the original fractional-order toolbox/library is not installed and on the MATLAB path.

## 3.4 Logging and extraction

Each model contains a To Workspace block with variable name yout and SaveFormat = Structure With Time. Another is named yyout; the GA scripts do not directly read yyout for their current objective. Code extracts yout.time and the second signal column: yout.signals.values(:,2). Confirm at runtime that the second column truly corresponds to pendulum angle and not another measured signal; the exact assignment depends on the Mux arrangement and signal wiring.

```matlab
t = yout.time;
y = yout.signals.values(:,2);
r = 0.1*ones(size(y));
e = r-y;
```

# 4. Genetic algorithm — conventional PID

The PID GA decision vector is x = [Kp, Ki, Kd], nvars=3. Lower bounds are [0.1, 0.001, 0.1] and upper bounds [100, 200, 100]. PopulationSize=100 and Generations=100. The script requests crossover 0.8, Gaussian mutation, fmincon hybrid optimization, best-fitness plotting, and iterative progress display.

```matlab
nvars = 3;
lb = [0.1 0.001 0.1];
ub = [100 200 100];
[x_best,j_best] = ga(@RWP000001,nvars,[],[],[],[],lb,ub,[],options);
```

Caution: the original PID script spells the option “CrossoverFractio” (missing the final n). It should be “CrossoverFraction” for correct recognition; verify in the exact MATLAB GA version before running. The source is preserved unchanged in GitHub.

The PID objective function takes one candidate vector x, assigns global kp/ki/kd, declares model constants a/bp/br, runs sim("GAnonlinearRWP"), retrieves the output angle, computes error, and integrates absolute error over time. The body of the file uploaded as RWP_PID_Only.m has first line “function j=RWP000001(x)”: the MATLAB function-file name therefore does not match its primary function name. This mismatch must be resolved before a clean, reproducible run.

# 5. Genetic algorithm — fractional-order PID

The FOPID GA vector is x = [Kp, Ki, Kd, λ, μ]; nvars=5, lower bounds [0.1, 0.001, 0.1, 0.1, 0.1], upper bounds [200, 250, 250, 2, 2]. Options: population size 100, 100 generations, crossover fraction 0.8, adaptive feasible mutation, fmincon hybrid search, best-fitness plot, and population initialization over [lb;ub].

```matlab
[x_best,j_best] = ga(@testnonlinearRWP2,5,[],[],[],[],lb,ub,[],options);
kp=x_best(1); ki=x_best(2); kd=x_best(3);
lam2=x_best(4); mu2=x_best(5);
```

The objective routine (in uploaded RWP_FOPID_Only.m) is named testnonlinearRWP2. It sets shared controller variables; λ=abs(x(4)), μ=abs(x(5)), although lower bounds are already positive; sets a=78, bp=1.08, br=198; runs sim("GAnonlinearRWP2"); then evaluates IAE. The primary function name and file name differ: a same-named function file testnonlinearRWP2.m is required for reliable MATLAB discovery.

# 6. Optimization criterion and performance indices

Both objective functions minimize the integral of absolute tracking error, IAE = ∫₀ᵀ |r(t) − y(t)| dt. The final reporting code separately calculates ISE = ∫₀ᵀ [r(t) − y(t)]² dt. No overshoot, crossing-count, or settling-time penalty is present in these particular uploaded objective functions: thus their GA objective is IAE alone, not a multi-index penalty objective.

| Index | Implementation / interpretation |
| --- | --- |
| IAE | trapz(t,abs(e)); smaller is better |
| ISE | trapz(t,e.^2); penalizes large errors more |
| Steady-state error | abs(0.1-y(end)); final sampled tracking error |
| Peak | max(y); maximum observed angle |
| Overshoot (%) | max(0,(peak−0.1)/0.1×100); assuming positive constant setpoint |
| Settling time (2%) | time of sample after final out-of-band sample, or NaN if not settled by simulation end |
| Reference crossings | count of strict sign changes across 0.1; exact touches not counted |
| stepinfo | MATLAB response statistics with explicit final value 0.1 |

A settling time equal to NaN means the response did not enter and remain in the 2% band within the simulated interval; it does not mean the system is mathematically unstable. Reference crossing count can be sensitive to solver step sizes and isolated samples that hit the reference exactly.

# 7. Driver scripts after optimization

The GA scripts receive x_best and j_best, copy optimal controller parameters to global variables, run a final Simulink simulation, extract yout, calculate IAE/ISE/overshoot/settling time/steady-state error/peak/crossings, call stepinfo, print the results, and plot response against the horizontal 0.1-rad reference.

The value j_best is the GA objective value (best IAE under the current objective function). It is not ISE and should not be interpreted as a composite performance score. The files contain code to print values but do not contain actual executed numerical results; this guide does not fabricate them.

# 8. Reproducibility checks and necessary run fixes

| Check | What to do / why |
| --- | --- |
| Function names | Keep originals archived, but make function discoverable under RWP000001.m and testnonlinearRWP2.m; or rename function+calls consistently |
| Model names | Original driver calls GAnonlinearRWP and GAnonlinearRWP2, while supplied uploaded models use suffixes _PID_Only / _FOPID_Only; use matching copies/names or update the script and objective call in tandem |
| PID GA spelling | Change CrossoverFractio → CrossoverFraction after testing on selected MATLAB version |
| Source library | Ensure “fod” fractional PID controller library is installed, resolvable and version-compatible |
| Globals versus model variables | Confirm a, bp, br are visible to Simulink model workspace/base workspace; local assignments inside a MATLAB function alone do not guarantee model parameter resolution |
| Outputs | Check yout.signals.values has at least 2 columns and that column 2 is θ |
| Repeatability | Record rng seed, GA best vector, fitness, MATLAB/library versions and simulation solver settings |
| Independent comparison | Use the same input, sampling/solver, time horizon, model constants and definitions for PID and FOPID |
| Third experiment | A separate nonoptimized FOPID case is not included in the 3 newly supplied files |

Suggested minimum test (do not overwrite originals): open each Simulink model, check blocks and variable resolution, perform one ordinary simulation using known controller parameters, inspect logged yout, then run GA. This avoids wasting a full population/generation run on a missing toolbox or name mismatch.

# 9. Step-by-step MATLAB workflow

1. Unzip repository in one local working folder and set MATLAB Current Folder to it.

2. Add the folder and any required fractional-order controller toolbox to MATLAB path.

3. Maintain original files; create working-compatible copies with matching function/model names.

4. For PID: confirm gains kp,ki,kd and physical coefficients a,bp,br resolve; open the PID model and test sim once.

5. Run GA_PID_Only.m only after fixing the documented option typo and name inconsistencies.

6. For FOPID: confirm the “fod” reference block resolves and verify N, range, gains and orders.

7. Run GA_FOPID_Only.m after correcting function/model path and names consistently.

8. Export numerical indices and the response/GA convergence plots with clear axis labels and units.

9. Run independent replicates with explicit rng seeds and report mean/standard deviation if drawing statistical conclusions.

10. Add result files and outputs under results/ and reference them in the thesis chapter.

# 10. Interpreting the three-way thesis comparison

To compare a conventional PID, a baseline FOPID, and a GA-optimized FOPID fairly, define the baseline FOPID gains/orders and tuning method independently; do not relabel the present GA-optimized five-variable FOPID script as an unoptimized controller. Include quantitative IAE, ISE, rise time, overshoot, settling time, final error, crossings, and optionally actuator/control effort if that signal is logged. Report different GA limits/algorithms as experimental design differences rather than attributing all gains to fractional control alone.

# 11. GitHub usage and integrity

Repository: https://github.com/EbnSalim/Fractional-Order-PID-Control-of-a-Reaction-Wheel-Pendulum-Using-Genetic-Algorithm. The current repository is private; collaborators must have permission to view its files. The first three PID files remain at repository root, and the newly uploaded FOPID files are under FOPID/. Source files should be cited with permanent commit links or a reproducible release tag in the final thesis.

# 12. Boundaries of this review

The analysis here is based on the original supplied MATLAB text and the block metadata embedded in the two .slx models, not on execution in MATLAB or screenshots of runtime plots. The exact Oustaloup internal transfer implementation, numerical optimization outcomes, and actual solver success remain unverified until reproduced in the correct MATLAB environment. Do not use the embedded block previews as evidence of a successful simulation.